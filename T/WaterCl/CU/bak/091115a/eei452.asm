;--------------------------------------------------------------------
; PIC18F452 internal EEPROM support routines
; Date: 2006-0107
;--------------------------------------------------------------------
; PIC internal EEPROM (256 bytes)

; used routines:
; DisableInterrupts, EnableInterrupts

;--------------------------------------------------------------------
IntEE_Init:
; select data EEPROM memory
                                BCF     EECON1,EEPGD
; Access FLASH Program or Data EEPROM memory
                                BCF     EECON1,CFGS
; Inhibit write
                                BCF     EECON1,WREN
                                RETURN
;--------------------------------------------------------------------
IncIntEE_Address:
                INCF    iEE_AddressL,f
;                BTFSC   STATUS,Z
;                INCF    iEE_AddressH,f
                RETURN

;--------------------------------------------------------------------
; in: iEE_AddressH, iEE_AddressL
; W: data to write
; mod: EE_Data
IntEE_Write:
                MOVFF   WREG,EE_Data
#if 1
; internal EEPROM address range check
                MOVLW   HIGH    _EEi_Size
                SUBWF   iEE_AddressH,w
                BNC     IntEE_WriteCn
; out of range
                MOVLW   _EEi_AddressOutOfRange
		MOVWF	ErrorCode
                CALL    CriticalErrorHalt
IntEE_WriteCn:
#endif
;                        MOVFF   iEE_AddressH,WREG
;                        MOVWF   EEADRH
                        MOVF    iEE_AddressL,w
                        MOVWF   EEADR

                        MOVF    EE_Data,w
                        MOVWF   EEDATA
; write procedure
                        BCF     EECON1,EEPGD    ; select DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,WREN     ; enable write

                       CALL    DisableInterrupts       ; disable int
                        MOVLW   0x55
                        MOVWF   EECON2
                        MOVLW   0xAA
                        MOVWF   EECON2
                        BSF     EECON1,WR
                       CALL    EnableInterrupts        ; enable int

; wait for WRITE to complete
EE_WriteW:
                        CLRWDT
                        BTFSC   EECON1,WR       ; check if write complete
                        GOTO    EE_WriteW
;                       BTFSS   PIR2,EEIF
;                       GOTO    EE_WriteW
; clear interrupt flag
                        BCF     PIR2,EEIF
                        BCF     EECON1,WREN     ; disable write
                        MOVFF   EE_Data,WREG
                        RETURN

;--------------------------------------------------------------------
; in: iEE_Address,EE_Data
; out: EE_Data, w
IntEE_Read:
#if 0
; internal EEPROM address range check
                MOVLW   HIGH    _EEi_Size
                SUBWF   iEE_AddressH,w
                BNC     IntEE_ReadCn
; out of range
                MOVLW   _EEi_AddressOutOfRange
                GOTO    CriticalErrorReboot
IntEE_ReadCn:
#endif
                        MOVFF   iEE_AddressL,WREG
                        MOVWF   EEADR
;                        MOVFF   iEE_AddressH,WREG
;                        MOVWF   EEADRH

                        BCF     EECON1,EEPGD    ; point to DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,RD
                        MOVF    EEDATA,w
                        MOVFF   WREG,EE_Data
                        RETURN

;--------------------------------------------------------------------
IntEE_ReadInc:
                        RCALL   IntEE_Read
                        BRA     IncIntEE_Address

;--------------------------------------------------------------------
