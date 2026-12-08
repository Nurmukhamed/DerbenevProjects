; used routines:
; DisableInterrupts, EnableInterrupts
;--------------------------------------------------------------------
; PIC internal EEPROM data map (256 bytes)

;--------------------------------------------------------------------
IntEE_Init:
; select data EEPROM memory
; set bank 3
	BSF	STATUS,RP1
	BSF	STATUS,RP0
			BCF	EECON1 & 0x7F,EEPGD
; Inhibit write
			BCF	EECON1 & 0x7F,WREN
; set bank 0
	BCF	STATUS,RP1
	BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
; in: iEE_Address, iEE_Data
; for PIC16F876
IntEE_Write:
; bank 0
	BCF	STATUS,RP1
	BCF	STATUS,RP0
			MOVF	iEE_Address,w
; bank 2
	BSF	STATUS,RP1
			MOVWF	EEADR & 0x7F
; bank 0
	BCF	STATUS,RP1
			MOVF	iEE_Data,w
; bank 2
	BSF	STATUS,RP1
			MOVWF	EEDATA & 0x7F
; bank 0
;	BCF	STATUS,RP1
; write procedure
; bank 3
;	BSF	STATUS,RP1
	BSF	STATUS,RP0
			BCF	EECON1 & 0x7F,EEPGD	; select DATA memory
			BSF	EECON1 & 0x7F,WREN	; enable write
;	BCF	STATUS,RP1
;	BCF	STATUS,RP0

			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
; bank 3
			MOVWF	EECON2 & 0x7F
			MOVLW	0xAA
			MOVWF	EECON2 & 0x7F
; bank 3
			BSF	EECON1 & 0x7F,WR
			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
;			CLRWDT
			BTFSC	EECON1 & 0x7F,WR	; check if write complete
			GOTO	EE_WriteW
;			BTFSS	PIR2,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
; bank 0
	BCF	STATUS,RP1
	BCF	STATUS,RP0
			BCF	PIR2 & 0x7F,EEIF
; bank 3
	BSF	STATUS,RP1
	BSF	STATUS,RP0
			BCF	EECON1 & 0x7F,WREN	; disable write
; bank 0
	BCF	STATUS,RP1
	BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
; in: iEE_Address,iEE_Data
; out: EE_Data, w
IntEE_Read:
			MOVF	iEE_Address,w
; bank 3
	BSF	STATUS,RP1
	BSF	STATUS,RP0
			MOVWF	EEADR & 0x7F
			BCF	EECON1 & 0x7F,EEPGD	; point to DATA memory
			BSF	EECON1 & 0x7F,RD
; bank 2
	BCF	STATUS,RP0
			MOVF	EEDATA & 0x7F,w
; bank 0
	BCF	STATUS,RP0
			MOVWF	iEE_Data
			RETURN
;--------------------------------------------------------------------
