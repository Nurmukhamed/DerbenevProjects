;--------------------------------------------------------------------
; 0x10 used for BASE years
_NVRAM_MainProcessState		EQU	0x11	; PCF8583 free memory location to use
_NVRAM_PumpSelection		EQU	0x12	; PCF8583 free memory location to use
_NVRAM_SourceReservoirLevel	EQU	0x13	; PCF8583 free memory location to use
_NVRAM_DestReservoirLevel	EQU	0x14	; PCF8583 free memory location to use

; SAMPLE
; PCF8583 RTC clock chip routines
; updated 2003-0604
; modified 2004-0315, 2006-1119 for PIC18

;#define CLOCK  D'11059200'

                                
#define                 PCF_SCL_PORT_RD     PORTC
#define                 PCF_SCL_PORT_WR     LATC
#define                 PCF_SCL_PORT_TRIS   TRISC
#define                 _PCF_SCL_BIT        _PC_PCF_SCL

#define                 PCF_SDA_PORT_RD     PORTC
#define                 PCF_SDA_PORT_WR     LATC
#define                 PCF_SDA_PORT_TRIS   TRISC
#define                 _PCF_SDA_BIT        _PC_PCF_SDA

#if 0
;--------------------------------------------------------------------
; constants
;_PCF_NoAckError        EQU 0x01

;--------------------------------------------------------------------
; used RAM locations:
PCF_Address             EQU BASERAM+0x00
PCF_Data                EQU BASERAM+0x01
PCF_Command             EQU BASERAM+0x02
ByteCounter             EQU BASERAM+0x03

SecondsRT               EQU BASERAM+0x04
Seconds                 EQU BASERAM+0x05
Minutes                 EQU BASERAM+0x06
Hours                   EQU BASERAM+0x07
Days                    EQU BASERAM+0x08
Months                  EQU BASERAM+0x09
PCF_Years               EQU BASERAM+0x0A

OldSeconds              EQU BASERAM+0x0B
OldMinutes              EQU BASERAM+0x0C

ClockFlag               EQU BASERAM+0x0D
_SecondsChanged         EQU 0x0
_MinutesChanged         EQU 0x1

PCF_Retries             EQU BASERAM+0x0E
PCF_KeepWreg            EQU BASERAM+0x0F
WDT_Counter             EQU BASERAM+0x10
#endif

;--------------------------------------------------------------------
; Used external routines
; CriticalErrorReboot
; T_DisplayHexValue
; T_SendChar

;--------------------------------------------------------------------
PCF_Init:
                GOTO    PCF_EnableDirectDateRead

;--------------------------------------------------------------------
; Current time is: Hours, Minutes, Seconds
ReadCurrentTime:
                MOVLW   0x02
                MOVWF   WDT_Counter
ReadCurrentTime01:
                CLRWDT
                    CALL    GetPCF_Hours
                    CALL    GetPCF_Minutes
                    CALL    GetPCF_Seconds  ; 1
                    CALL    GetPCF_Seconds  ; 2nd time to compare
                BTFSC   ClockFlag,_SecondsChanged
                GOTO    ReadCurrentTimeRet
ReadCurrentTimeRet:
                DECF    WDT_Counter,f
                BZ      ReadCurrentTimeErr
                RETURN
ReadCurrentTimeErr:
; $$$ to be done
                CLRF    Hours
                CLRF    Minutes
                CLRF    Seconds
                RETURN

;--------------------------------------------------------------------
ReadCurrentDate:
                CALL    GetPCF_Years
                CALL    GetPCF_Months
                CALL    GetPCF_Days
                RETURN

;--------------------------------------------------------------------
#if 0
DisplayCurrentTime:
                MOVF    Hours,w
                CALL    T_DisplayHexValue
                MOVLW   ':'
                CALL    T_SendChar
                MOVF    Minutes,w
                CALL    T_DisplayHexValue
                MOVLW   ':'
                CALL    T_SendChar
                MOVF    Seconds,w
                CALL    T_DisplayHexValue
                MOVLW   ' '
                CALL    T_SendChar
                RETURN
#endif

;--------------------------------------------------------------------
; set CONTROL Register
PCF_EnableDirectDateRead:
                MOVWF   PCF_KeepWreg
                MOVLW   (1<<_Reg0_MaskFlag)
                MOVWF   PCF_Data
                MOVLW   _PCF_ControlReg
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
                MOVF    PCF_KeepWreg,w
                RETURN
;--------------------------------------------------------------------
; set CONTROL Register
PCF_DisableDirectDateRead:
                MOVLW   0x00;   (1<<_Reg0_MaskFlag)
                MOVWF   PCF_Data
                MOVLW   _PCF_ControlReg
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
                RETURN

;--------------------------------------------------------------------
; in: W: years (BCD): 0x00..0x99
SetPCF_Years:
                MOVWF   PCF_Data
; range check
                MOVLW   0x99
                SUBWF   PCF_Data,w
                BC      SetPCF_YearsErr
; write BASE year to free location
                MOVLW   _PCF_RAM_0x10
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
; clear year in PCF
; READ/modify/write
                MOVLW   _PCF_Days
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                ANDLW   0x3F        ; clear year (0x0 - range 0x0..0x3, bits 7,6)
                MOVWF   PCF_Data
                MOVLW   _PCF_Days
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
SetPCF_YearsOk:
                RETURN
SetPCF_YearsErr:
                RETURN
;--------------------------------------------------------------------
GetPCF_Years:
; read "base" year
                MOVLW   _PCF_RAM_0x10
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                MOVWF   PCF_Years

                MOVLW   _PCF_Days
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                SWAPF   WREG,W
                RRNCF   WREG,W
                RRNCF   WREG,W
                ANDLW   0x03

; calculate final result
                ADDWF   PCF_Years,f
                MOVF    PCF_Years,w
                MOVWF   Years
                RETURN

;--------------------------------------------------------------------
; in: W: months (BCD)
SetPCF_Months:
                CALL    PCF_Init
                MOVWF   PCF_Data
                MOVLW   _PCF_Months
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
                RETURN

;--------------------------------------------------------------------
GetPCF_Months:
                CALL    PCF_Init
                MOVLW   _PCF_Months
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                MOVWF   Months
                RETURN


;--------------------------------------------------------------------
; in: W: days (BCD): 0x00..0x31
SetPCF_Days:
                MOVWF   temp
; range check
                MOVLW   0x31+1
                SUBWF   PCF_Data,w
                BC      SetPCF_DaysErr
; READ/modify/write
                MOVLW   _PCF_Days
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF

                ANDLW   0xC0        ;
                IORWF   temp,w
                MOVWF   PCF_Data

                MOVLW   _PCF_Days
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
SetPCF_DaysOk:
                RETURN
SetPCF_DaysErr:
                RETURN

;--------------------------------------------------------------------
GetPCF_Days:
                MOVLW   _PCF_Days
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                ANDLW   0x3F
                MOVWF   Days
                RETURN

;--------------------------------------------------------------------
; in: W: hours (BCD)
SetPCF_Hours:
                MOVWF   PCF_Data
                MOVLW   _PCF_Hours
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
                RETURN

;--------------------------------------------------------------------
; in: W: minutes (BCD)
SetPCF_Minutes:
                MOVWF   PCF_Data
                MOVLW   _PCF_Minutes
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
                RETURN

;--------------------------------------------------------------------
; in: W: seconds (BCD)
SetPCF_Seconds:
                MOVWF   PCF_Data
                MOVLW   _PCF_Seconds
                MOVWF   PCF_Address
                CALL    WriteByteToPCF
                RETURN

;--------------------------------------------------------------------
GetPCF_Hours:
                MOVLW   _PCF_Hours
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                MOVWF   Hours
                ANDLW   0x3F        ; for 24-hour format
                RETURN

;--------------------------------------------------------------------
GetPCF_Minutes:
; remember current minutes value
            MOVF    Minutes,w
            MOVWF   OldMinutes
            BCF ClockFlag,_MinutesChanged
                MOVLW   _PCF_Minutes
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                MOVWF   Minutes
            SUBWF   OldMinutes,w
            BTFSS   STATUS,Z
            BSF ClockFlag,_MinutesChanged
            RETURN
;--------------------------------------------------------------------
GetPCF_Seconds:
; remember current seconds value
            MOVF    Seconds,w
            MOVWF   OldSeconds
            BCF ClockFlag,_SecondsChanged
                MOVLW   _PCF_Seconds
                MOVWF   PCF_Address
                CALL    ReadByteFromPCF
                MOVWF   Seconds
            SUBWF   OldSeconds,w
            BTFSS   STATUS,Z
            BSF ClockFlag,_SecondsChanged
            RETURN

;--------------------------------------------------------------------
; PCF8583 registers description
_PCF_ControlReg     EQU 0x00    ; initialized by 0x00
_PCF_StatusReg      EQU _PCF_ControlReg
; control/Status register

_Reg0_TimerFlag     EQU 0x0
_Reg0_AlarmFlag     EQU 0x1
_Reg0_AlarmEnable   EQU 0x2
_Reg0_MaskFlag      EQU 0x3
_Reg0_FuncMode      EQU 0x4

_PCF_SecondsRT      EQU 0x01    ; 1/10, 1/100th sec
_PCF_Seconds        EQU 0x02
; 7654 3210
; 7654 - ten seconds
; 3210 - seconds

_PCF_Minutes        EQU 0x03
; 7654 3210
; 7654 - ten minutes BCD (0x00..0x59)
; 3210 - minutes BCD (0x00..0x59)

_PCF_Hours      EQU 0x04
; 7 6 54 3210
; 7 - format (0=24h, 1=12h - AM/PM flag updated)
; 6 - AM/PM flag: 0-AM, 1-PM
; 54 - ten hours (0 to 2 binary)
; 3210 unit hours BCD

_PCF_Days       EQU 0x05
; 76 54 3210
; 76 - year (0 to 3 binary)
; 54 - ten days (0 to 3) binary
; 3210 - unit days BCD

_PCF_Months         EQU 0x06
_PCF_AlarmSeconds   EQU 0x0A
_PCF_AlarmMinutes   EQU 0x0B
_PCF_AlarmHours     EQU 0x0C

; COMMANDS
_PCF_READ       EQU B'10100001' ; SLAVE address (bit1=A0=0)
_PCF_WRITE      EQU B'10100000' ; SLAVE address (bit1=A0=0)

_PCF_RAM_0x10           EQU     0x10    ; free memory-used for Year (BASE)

;--------------------------------------------------------------------
; in: PCF_Address
; out: PCF_Data
ReadByteFromPCF:
                CALL    PCF_Start   ; start bit
                MOVLW   _PCF_WRITE
                CALL    SendPCF_Command

                CALL    CheckPCF_Ack
                BTFSS   STATUS,Z
                GOTO    PCF_NoAckErrorR

; send address
                MOVF    PCF_Address,w
                CALL    SendPCF_Command
                CALL    CheckPCF_Ack
                BTFSS   STATUS,Z
                GOTO    PCF_NoAckErrorR

                CALL    PCF_Start   ; start bit

                MOVLW   _PCF_READ
                CALL    SendPCF_Command

                CALL    CheckPCF_Ack
                BTFSS   STATUS,Z
                GOTO    PCF_NoAckErrorR

               CALL    SetDataDirPCFtoPIC
                CALL    GetPCF_Data8
                CALL    CheckPCF_Ack    ; there's no ACK this time
                CALL    PCF_Stop        ; stop bit
                MOVF    PCF_Data,w
                RETURN

PCF_NoAckErrorR:
                MOVLW   _PCF_NoAckErrorR
                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
; in: PCF_Address
; in: PCF_Data
WriteByteToPCF:
                MOVLW   D'2'
                MOVWF   PCF_Retries
WriteByteToPCF_01:
                CALL    PCF_Start   ; start bit

                MOVLW   _PCF_WRITE
                CALL    SendPCF_Command

                CALL    CheckPCF_Ack
                BTFSS   STATUS,Z
                GOTO    PCF_NoAckErrorW

; send address
                MOVF    PCF_Address,w
                CALL    SendPCF_Command
                CALL    CheckPCF_Ack
                BTFSS   STATUS,Z
                GOTO    PCF_NoAckErrorW

; send data
                MOVF    PCF_Data,w
                CALL    SendPCF_Command
                CALL    CheckPCF_Ack
                BTFSS   STATUS,Z
                GOTO    PCF_NoAckErrorW

                CALL    CheckPCF_Ack
                CALL    PCF_Stop        ; stop bit
                MOVF    PCF_Data,w
                RETURN
PCF_NoAckErrorW:
                CALL    PCF_Stop
                DECFSZ  PCF_Retries,f
                BRA     WriteByteToPCF_01
; out of attempts
                MOVLW   _PCF_NoAckErrorW
                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
; out: PCF_Data
GetPCF_Data8:
                CALL    SetDataDirPCFtoPIC
                CALL    PCF_SetData
; get bits 0..7
                CLRF    PCF_Data
                MOVLW   0x08
                MOVWF   ByteCounter
GetPCF_Data8a:
                BCF     STATUS,C
                RLCF    PCF_Data,f

                CALL    PCF_SetClock

                BTFSC   PCF_SDA_PORT_RD,_PCF_SDA_BIT   ;
                BSF     PCF_Data,0

                CALL    PCF_ResetClock

                DECFSZ  ByteCounter,f
                GOTO    GetPCF_Data8a
                GOTO    SetDataDirPICtoPCF

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendPCF_Command:
                MOVWF   PCF_Command
                MOVLW   0x08
                MOVWF   ByteCounter
SendPCF_Cmd01:
                BTFSS   PCF_Command,7
                CALL    PCF_ResetData
                BTFSC   PCF_Command,7
                CALL    PCF_SetData
                RLCF    PCF_Command,f
                CALL    PCF_SetClock
                CALL    PCF_ResetClock
                DECFSZ  ByteCounter,f
                GOTO    SendPCF_Cmd01
                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckPCF_Ack:
                BCF     ClockFlag,_Success
                CALL    SetDataDirPCFtoPIC
                CALL    PCF_SetData

                CALL    PCF_SetClock
                BTFSS   PCF_SDA_PORT_RD,_PCF_SDA_BIT   ;
                BSF     ClockFlag,_Success
                CALL    PCF_ResetClock
                CALL    SetDataDirPICtoPCF
                BTFSC   ClockFlag,_Success
                GOTO    CheckPCF_AckOK
;CheckPCF_AckNone:
                GOTO    CheckPCF_AckErr
CheckPCF_AckOK:
                BSF     STATUS,Z
                RETLW   0x00
CheckPCF_AckErr:
                BCF     STATUS,Z
                RETLW   0x01
;--------------------------------------------------------------------
SetDataDirPICtoPCF:
; set data bit for OUT (from the PIC)
                BCF     PCF_SDA_PORT_TRIS,_PCF_SDA_BIT   ; TRIS
                RETURN

;--------------------------------------------------------------------
SetDataDirPCFtoPIC:
; set data bit for IN (from the PCF)
                BSF     PCF_SDA_PORT_TRIS,_PCF_SDA_BIT   ; TRIS
                RETURN

;--------------------------------------------------------------------
; Generate START bit
PCF_Start:
                CALL    SetDataDirPICtoPCF
                CALL    PCF_SetData

                CALL    PCF_SetClock
                CALL    PCF_ResetData       ; data line goes low
                                        ; during high clock
                CALL    PCF_Delay
                CALL    PCF_ResetClock

                RETURN

;--------------------------------------------------------------------
; Generate STOP bit
PCF_Stop:
                CALL    SetDataDirPICtoPCF
                CALL    PCF_ResetData
                CALL    PCF_SetClock
                CALL    PCF_SetData     ; data line goes high
                                    ; during high clock
                CALL    PCF_Delay
                CALL    PCF_ResetClock

                RETURN

;--------------------------------------------------------------------
PCF_SetData:
                BSF     PCF_SDA_PORT_WR,_PCF_SDA_BIT
                RETURN
;--------------------------------------------------------------------
PCF_ResetData:
                BCF     PCF_SDA_PORT_WR,_PCF_SDA_BIT
                RETURN
;--------------------------------------------------------------------
PCF_SetClock:
                BSF     PCF_SCL_PORT_WR,_PCF_SCL_BIT
                GOTO    PCF_Delay

;--------------------------------------------------------------------
PCF_ResetClock:
                BCF     PCF_SCL_PORT_WR,_PCF_SCL_BIT
                GOTO    PCF_Delay

;--------------------------------------------------------------------
PCF_Delay:
;#if CLOCK<=D'11059200'
; 16 clocks to reduce max. frequency to 100KHz
;#else
;    ERROR   "Unsupported clock value"
;#endif
                BRA     $+_NEXT_CMD_REL
                BRA     $+_NEXT_CMD_REL
                BRA     $+_NEXT_CMD_REL

                BRA     $+_NEXT_CMD_REL
                BRA     $+_NEXT_CMD_REL
;                BRA     $+_NEXT_CMD_REL

;                BRA     $+_NEXT_CMD_REL
;                BRA     $+_NEXT_CMD_REL
;                BRA     $+_NEXT_CMD_REL
                RETURN
