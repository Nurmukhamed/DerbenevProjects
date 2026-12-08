; Routines for PIC18 family
; Modified: 2006-0125

        RADIX   DEC

; 24xxNNN
#define EE_TYPE D'256'
#if EE_TYPE !=D'256'
    ERROR   "Unsupported EEPROM type"
#endif

; hardware-specific bits
#define EE_DATA_PORT_RD         PORTC
#define EE_DATA_PORT_WR         LATC
#define EE_DATA_TRIS            TRISC
#define EE_DATA_BIT             _EE_SDA

#define EE_CLOCK_PORT_RD        PORTC
#define EE_CLOCK_PORT_WR        LATC
#define EE_CLOCK_PORT_TRIS      TRISC
#define EE_CLOCK_BIT            _EE_SCL

#define EE_WP_PORT_RD           PORTC
#define EE_WP_PORT_WR           LATC
#define EE_WP_PORT_TRIS         TRISC
#define EE_WP_BIT               _EE_WP

;--------------------------------------------------------------------
; Memory used:
; Flag,_Success
; EE_Command
; ByteCounter
; EE_AddressH, EE_AddressL
; EE_DataL
; EE_Verify
; const used:
; _EE_PollingError, _EE_NoAckError

;--------------------------------------------------------------------
; Routines used:
; EE_Init
; ReadByteFromEE
; WriteByteToEE
; IncEE_Address
; EnableEE_Write
; DisableEE_Write
; SetEE_Standby
; WriteByteToEE_Vfy

;--------------------------------------------------------------------
; External routines used:
; CriticalErrorReboot

;--------------------------------------------------------------------
; 24LC256 command set:
; Control byte format
_EE_WRITE               EQU     B'10100000'
_EE_READ                EQU     B'10100001'

_EE_MaxAddress  EQU     0x3FFF   ; actually used only 8 bytes

;--------------------------------------------------------------------
EE_Init:
                        BCF     EE_CLOCK_PORT_WR,EE_CLOCK_BIT
                        BCF     EE_CLOCK_PORT_TRIS,EE_CLOCK_BIT
                        CALL    DisableEE_Write
                        BCF     EE_WP_PORT_TRIS,EE_WP_BIT
;
                        BRA     SetEE_Standby
;--------------------------------------------------------------------
EnableEE_Write:
                        BCF     EE_WP_PORT_WR,EE_WP_BIT
                        RETURN
;--------------------------------------------------------------------
DisableEE_Write:
                        BSF     EE_WP_PORT_WR,EE_WP_BIT
                        RETURN

;--------------------------------------------------------------------
SetEE_Standby:
                        CALL    SetDataDirPICtoEE
                        CALL    EE_SetData
                        CALL    EE_SetClock
                        RETURN

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
                        BCF     EE_DATA_TRIS,EE_DATA_BIT
                        RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
                        BSF     EE_DATA_TRIS,EE_DATA_BIT
                        RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
                        CALL    SetDataDirPICtoEE
                        CALL    EE_SetData
                        CALL    EE_ResetClock

                        CALL    EE_SetClock
                        CALL    EE_ResetData            ; data line goes low
                                                        ; during high clock
                        CALL    EE_Delay
                        CALL    EE_ResetClock

                        RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
                        CALL    SetDataDirPICtoEE
                        CALL    EE_ResetData
                        CALL    EE_SetClock
                        CALL    EE_SetData              ; data line goes high
                                                        ; during high clock
                        CALL    EE_Delay
                        CALL    EE_ResetClock

                        RETURN
;--------------------------------------------------------------------
EE_Delay:
#if CLOCK<=D'4000000'
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
#else
; $$$
;        ERROR   "Unsupported clock"
#endif
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_DataL
; out: zero flag is set if Ok
ReadByteFromEE:
                        CALL    VerifyAddressRange
                        BTFSS   STATUS,Z
                        BRA     ReadByteFromEE_Err

                        CALL    EE_Start        ; start bit

                MOVLW   _EE_WRITE       ; "DUMMY WRITE"
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

; send bits 14..8 of address
                        MOVF    EE_AddressH,w
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

; send bits 7..0 of address
                        MOVF    EE_AddressL,w
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

                        CALL    EE_Start        ; start bit

                MOVLW   _EE_READ        ; READ
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

                        CALL    SetDataDirEEtoPIC
                        CALL    GetEE_Data8
                        CALL    CheckEE_Ack     ; there's no ACK this time
                        CALL    EE_Stop         ; stop bit
                        MOVF    EE_DataL,w
                        RETURN
ReadByteFromEE_Err:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
;     WREG:EE_DataL
WriteByteToEE:
                        MOVWF   EE_DataL
                        CALL    EE_Start        ; start bit

                MOVLW   _EE_WRITE       ; write
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

; send bits 14..8 of address
                        MOVF    EE_AddressH,w
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

; send bits 7..0 of address
                        MOVF    EE_AddressL,w
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

;                       CALL    EE_Start        ; start bit

; send data
                        MOVF    EE_DataL,w
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSS   STATUS,Z
                        GOTO    EE_NoAckError

                        CALL    SetDataDirEEtoPIC
                        CALL    EE_Stop         ; stop bit
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit

                        MOVLW   D'40'   ; for 4MHz resonator
                        MOVWF   PollCounter
Polling:
                        CALL    EE_Start        ; start bit

                    MOVLW   _EE_WRITE       ; "DUMMY WRITE"
                        CALL    SendByteToEE

                        CALL    CheckEE_Ack
                        BTFSC   STATUS,Z
                        GOTO    PollingOk

                        DECFSZ  PollCounter,f
                        GOTO    Polling
                        GOTO    EE_PollingError
PollingOk:
; Testing shows that PollCounter value is D'37' here

#endif
                        MOVF    EE_DataL,w
                        RETURN

;--------------------------------------------------------------------
EE_PollingError:
                        MOVLW   _EE_PollingError
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
EE_NoAckError:
                        MOVLW   _EE_NoAckError
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
                        BCF     Flag,_Success
                        CALL    SetDataDirEEtoPIC
                        CALL    EE_SetData

                        CALL    EE_SetClock
                        BTFSS   EE_DATA_PORT_RD,EE_DATA_BIT
                        BSF     Flag,_Success
                        CALL    EE_ResetClock
                        CALL    SetDataDirPICtoEE
                        BTFSC   Flag,_Success
                        GOTO    ReturnZero
CheckEE_AckNone:
                        MOVLW   0x01    ; reset zero flag
                        GOTO    UpdateZeroFlag

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendByteToEE:
                        MOVWF   EE_Command
                        MOVLW   0x08
                        MOVWF   ByteCounter
SendEE_Cmd01:
                        BTFSS   EE_Command,7
                        CALL    EE_ResetData
                        BTFSC   EE_Command,7
                        CALL    EE_SetData
                        RLCF     EE_Command,f
                        CALL    EE_SetClock
                        CALL    EE_ResetClock
                        DECFSZ  ByteCounter,f
                        GOTO    SendEE_Cmd01
                        RETURN

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
                        CALL    SetDataDirEEtoPIC
                        CALL    EE_SetData
; get bits 0..7
                        CLRF    EE_DataL
                        MOVLW   0x08
                        MOVWF   ByteCounter
GetEE_Data8a:
                        BCF     STATUS,C
                        RLCF     EE_DataL,f

                        CALL    EE_SetClock

                        BTFSC   EE_DATA_PORT_RD,EE_DATA_BIT     ; 
                        BSF     EE_DataL,0

                        CALL    EE_ResetClock

                        DECFSZ  ByteCounter,f
                        GOTO    GetEE_Data8a
                        GOTO    SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
                        BSF     EE_DATA_PORT_WR,EE_DATA_BIT
                        RETURN
;--------------------------------------------------------------------
EE_ResetData:
                        BCF     EE_DATA_PORT_WR,EE_DATA_BIT
                        RETURN
;--------------------------------------------------------------------
EE_SetClock:
                        BSF     EE_CLOCK_PORT_WR,EE_CLOCK_BIT
                        GOTO    EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
                        BCF     EE_CLOCK_PORT_WR,EE_CLOCK_BIT
                        GOTO    EE_Delay
;--------------------------------------------------------------------
ReturnZero:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
UpdateZeroFlag:
                        IORLW   0x00
                        RETURN
;--------------------------------------------------------------------
VerifyAddressRange:
#if EE_TYPE==256
                        MOVLW   0x80
                        ANDWF   EE_AddressH,w
                        BTFSC   STATUS,Z
                        GOTO    VerifyAddressRangeOk
#else
    Error   "Unsupported EEPROM type"
#endif

VerifyAddressRangeErr:
                        BCF     STATUS,Z
                        RETLW   0xFF
VerifyAddressRangeOk:
; Address is valid
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; out: zero flag is set if OK (address valid)
IncEE_Address:
                INCF    EE_AddressL,f
                BTFSC   STATUS,Z
                INCF    EE_AddressH,f
                BTFSC   STATUS,Z
                BRA     IncEE_AddressErr
;IncEE_AddressOk:
                BSF     STATUS,Z
                RETURN
IncEE_AddressErr:
                BCF     STATUS,Z
                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
WriteByteToEE_Vfy:
                MOVWF   EE_Verify
                CALL    WriteByteToEE
                CALL    ReadByteFromEE
                SUBWF   EE_Verify,f
                RETURN
