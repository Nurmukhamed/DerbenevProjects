;--------------------------------------------------------------------
; Internal EEPROM configuration parameters

_EE_ChecksumValue             EQU     0x5AA5

_EE_Checksum	              EQU     0x00
_EE_BrightnessTable           EQU     0x10	; 24 bytes


; used routines:
; DisableInterrupts, EnableInterrupts
;--------------------------------------------------------------------
; PIC internal EEPROM data map (256 bytes)

;--------------------------------------------------------------------
EE_Init:
; select data EEPROM memory
                                BCF     EECON1,EEPGD
; Access FLASH Program or Data EEPROM memory
                                BCF     EECON1,CFGS
; Inhibit write
                                BCF     EECON1,WREN
                                RETURN
;--------------------------------------------------------------------
; in: EE_Address, 
; W: data to write
EE_Write:
                MOVFF   WREG,EE_Data
                        MOVFF   EE_Address,WREG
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
; clear interrupt flag
                        BCF     PIR2,EEIF
                        BCF     EECON1,WREN     ; disable write
                        MOVFF   EE_Data,WREG
                        RETURN

;--------------------------------------------------------------------
; in: EE_Address,EE_Data
; out: EE_Data, w
EE_Read:
                        MOVFF   EE_Address,WREG
                        MOVWF   EEADR
                        BCF     EECON1,EEPGD    ; point to DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,RD
                        MOVF    EEDATA,w
                        MOVFF   WREG,EE_Data
                        RETURN
;--------------------------------------------------------------------
