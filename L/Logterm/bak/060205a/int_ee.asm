;--------------------------------------------------------------------
; PIC18F252
;--------------------------------------------------------------------
; Internal EEPROM configuration parameters

; used routines:
; DisableInterrupts, EnableInterrupts
;--------------------------------------------------------------------
; PIC internal EEPROM data map (256 bytes)

;--------------------------------------------------------------------
; used RAM:
;iEE_Address
;EE_Data
;iEE_AddressH
;iEE_AddressL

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
                INCF    iEE_Address,f
                BTFSS   STATUS,Z
                RETURN
                MOVLW   _IntEE_AddressOverflow
                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
; in: iEE_Address, 
; W: data to write
IntEE_Write:
                MOVFF   WREG,EE_Data
                        MOVFF   iEE_Address,WREG
                        MOVWF   EEADR
                        MOVFF   EE_Data,WREG
                        MOVWF   EEDATA
; write procedure
                        BCF     EECON1,EEPGD    ; select DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,WREN     ; enable write

;                       CALL    DisableInterrupts       ; disable int
                        MOVLW   0x55
                        MOVWF   EECON2
                        MOVLW   0xAA
                        MOVWF   EECON2
                        BSF     EECON1,WR
;                       CALL    EnableInterrupts        ; enable int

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
                        MOVFF   iEE_Address,WREG
                        MOVWF   EEADR
                        BCF     EECON1,EEPGD    ; point to DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,RD
                        MOVF    EEDATA,w
                        MOVFF   WREG,EE_Data
                        RETURN
;--------------------------------------------------------------------
