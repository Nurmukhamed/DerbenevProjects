;--------------------------------------------------------------------
; used RAM locations:
;EE_Address              EQU     BASERAM+0x00
;EE_Data                 EQU     BASERAM+0x01

; EE_Write
; EE_Read

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC16F873, looks like works on 16f870 as well
EE_Write:
                        BCF     STATUS,RP0
                        MOVF    EE_Address,w
                        BSF     STATUS,RP1      ; bank 2
                        MOVWF   EEADR
                        BCF     STATUS,RP0
                        BCF     STATUS,RP1      ; bank 0
                        MOVF    EE_Data,w
                        BSF     STATUS,RP1      ; bank2
                        MOVWF   EEDATA
                        BSF     STATUS,RP0      ; bank 3
; write procedure
                        BCF     EECON1,EEPGD    ; select data memory
                        BSF     EECON1,WREN     ; enable write

                        BCF     INTCON,GIE      ; disable int
                        MOVLW   0x55
                        MOVWF   EECON2
                        MOVLW   0xAA
                        MOVWF   EECON2
                        BSF     EECON1,WR
                        BSF     INTCON,GIE      ; enable int

; wait for WRITE to complete
EE_WriteW:
                        CLRWDT
                        BTFSC   EECON1,WR       ; check if write complete
                        GOTO    EE_WriteW
;                       BTFSS   PIR2,EEIF
;                       GOTO    EE_WriteW
; clear interrupt flag
                        BCF     STATUS,RP1      ; set bank 
                        BCF     STATUS,RP0      ; set bank 0
                        BCF     PIR2,EEIF
                        BSF     STATUS,RP1      ; bank2
                        BCF     EECON1,WREN     ; disable write
                        BCF     STATUS,RP1      ; bank0
                        RETURN

;--------------------------------------------------------------------
; in: EE_AddressEE_Data
; out: EE_Data, w
EE_Read:
                        MOVF    EE_Address,w
                        BSF     STATUS,RP1
                        BCF     STATUS,RP0      ; bank 2
                        MOVWF   EEADR
                        BSF     STATUS,RP0      ; bank 3
                        BCF     EECON1,EEPGD    ; point to data memory
                        BSF     EECON1,RD
                        BCF     STATUS,RP0      ; bank 2
                        MOVF    EEDATA,w
                        BCF     STATUS,RP1      ; bank 0
                        MOVWF   EE_Data
                        RETURN
