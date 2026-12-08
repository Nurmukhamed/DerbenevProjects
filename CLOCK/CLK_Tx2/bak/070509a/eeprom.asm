#if 0
;--------------------------------------------------------------------
; Internal EEPROM configuration parameters

;_EEi_ChecksumValue             EQU     0x5AA5
_EEi_Password                   EQU     0x10
_EEi_NumberOfRings              EQU     0x20
_EEi_ReportNumber1              EQU     0x30    ; string
_EEi_ReportNumber2              EQU     0x40    ; string
_EEi_ReportNumber3              EQU     0x50    ; string
        
_NumberOfTimeTableEntries       EQU     D'24'
_EEi_NotifyTimeTable            EQU     0x60    ; size: _NumberOfTimeTableEntries*3


; used routines:
; DisableInterrupts, EnableInterrupts
;--------------------------------------------------------------------
; PIC internal EEPROM data map (256 bytes)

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
#endif
