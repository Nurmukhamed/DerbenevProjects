;--------------------------------------------------------------------
; used RAM locations:
; iEE_Address		EQU	BASERAM+0x00
; iEE_Data			EQU	BASERAM+0x01

; EE_Write
; EE_Read

;--------------------------------------------------------------------
; in: EE_Address, W: data
; for PIC16F873, looks like works on 16f870 as well
; mod: iEE_Data
IntEE_Write:
; keep W
			MOVWF	iEE_Data
			BCF	STATUS,RP0
			MOVF	iEE_Address,w
			BSF	STATUS,RP1	; bank 2
			MOVWF	EEADR
			BCF	STATUS,RP0
			BCF	STATUS,RP1	; bank 0
			MOVF	iEE_Data,w
			BSF	STATUS,RP1	; bank2
			MOVWF	EEDATA
			BSF	STATUS,RP0	; bank 3
; write procedure
			BCF	EECON1,EEPGD	; select data memory
			BSF	EECON1,WREN	; enable write

;			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
IntEE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	IntEE_WriteW
;			BTFSS	PIR2,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP1	; set bank 
			BCF	STATUS,RP0	; set bank 0
			BCF	PIR2,EEIF
			BSF	STATUS,RP1	; bank2
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP1	; bank0
; restore W
			MOVF	iEE_Data,w
			RETURN

;--------------------------------------------------------------------
; in: iEE_Address, iEE_Data
; out: iEE_Data, w
IntEE_Read:
			MOVF	iEE_Address,w
			BSF	STATUS,RP1
			BCF	STATUS,RP0	; bank 2
			MOVWF	EEADR
			BSF	STATUS,RP0	; bank 3
			BCF	EECON1,EEPGD	; point to data memory
			BSF	EECON1,RD
			BCF	STATUS,RP0	; bank 2
			MOVF	EEDATA,w
			BCF	STATUS,RP1	; bank 0
			MOVWF	iEE_Data
			RETURN
