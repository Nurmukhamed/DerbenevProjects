;--------------------------------------------------------------------
_EE_Checksum		EQU	0x5AA5
EE_ChecksumH		EQU	0x00
EE_ChecksumL		EQU	0x01
EE_StageTimeValues	EQU	0x02	; in EEPROM
EE_StageTimeValuesEnd	EQU	0x02+_NumberOfStages

;--------------------------------------------------------------------
#if 0
; used RAM locations:
EE_Address              EQU     BASERAM+0x00
EE_Data                 EQU     BASERAM+0x01
#endif

; EE_Write
; EE_Read

;--------------------------------------------------------------------
IntEE_Init:
                        CLRF    EE_Address
                        CLRF    EE_Data
                        RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data in WREG
IntEE_Write:
                        MOVWF   EE_Data

                        MOVF    EE_Address,w
                        BCF     STATUS,RP1      ; 
                        BSF     STATUS,RP0      ; bank 1
                        MOVWF   EEADR
                        BCF     STATUS,RP0
                        MOVF    EE_Data,w
                        BSF     STATUS,RP0      ; bank 1
                        MOVWF   EEDATA
;                        BSF     STATUS,RP0      ; bank 0
; write procedure
                        
                        BSF     EECON1,WREN      ; enable write

                        BCF     INTCON,GIE      ; disable int
                        MOVLW   0x55
                        MOVWF   EECON2
                        MOVLW   0xAA
                        MOVWF   EECON2
                        BSF     EECON1,WR
                        BSF     INTCON,GIE      ; enable int

; wait for WRITE to complete
EE_WriteW:
                        BSF     STATUS,RP0      ; bank 1
                        CLRWDT
                        BTFSC   EECON1,WR        ; check if write complete
                        GOTO    EE_WriteW
                        BCF     STATUS,RP0      ; bank 0
; clear interrupt flag
                        BCF     PIR1,EEIF
                        BCF     EECON1,WREN      ; disable write
                        RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; out: EE_Data, w
IntEE_Read:
                        MOVF    EE_Address,w
                        BCF     STATUS,RP1
                        BSF     STATUS,RP0      ; bank 1
                        MOVWF   EEADR
                        BSF     EECON1,RD
                        MOVF    EEDATA & 0x7F,w
                        BCF     STATUS,RP0      ; bank 0
                        MOVWF   EE_Data
                        RETURN
