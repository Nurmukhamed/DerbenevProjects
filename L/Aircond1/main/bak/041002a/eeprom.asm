; for PIC16F819
#if !PIC16F819
	ERROR	"Tested only on PIC16F819"
#endif
;--------------------------------------------------------------------
#if 0
; used RAM locations:
EE_Address		EQU	BASERAM+0x00
EE_Data			EQU	BASERAM+0x01
#endif

; EE_Write
; EE_Read

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP1	; bank 2
			MOVWF	EEADR & 0x7F
			BCF	STATUS,RP0
			BCF	STATUS,RP1	; bank 0
			MOVF	EE_Data,w
			BSF	STATUS,RP1	; bank2
			MOVWF	EEDATA & 0x7F
			BSF	STATUS,RP0	; bank 3
; write procedure
			BCF	EECON1 & 0x7F,EEPGD	; select data memory
			BSF	EECON1 & 0x7F,WREN	; enable write

			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2 & 0x7F
			MOVLW	0xAA
			MOVWF	EECON2 & 0x7F
			BSF	EECON1 & 0x7F,WR
			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1 & 0x7F,WR	; check if write complete
			GOTO	EE_WriteW
;			BTFSS	PIR2 & 0x7F,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP1	; set bank 
			BCF	STATUS,RP0	; set bank 0
			BCF	PIR2,EEIF
			BSF	STATUS,RP1	; bank2
			BCF	EECON1 & 0x7F,WREN	; disable write
			BCF	STATUS,RP1	; bank0
			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; out: EE_Data, w
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP1
			BCF	STATUS,RP0	; bank 2
			MOVWF	EEADR & 0x7F
			BSF	STATUS,RP0	; bank 3
			BCF	EECON1 & 0x7F,EEPGD	; point to data memory
			BSF	EECON1 & 0x7F,RD
			BCF	STATUS,RP0	; bank 2
			MOVF	EEDATA & 0x7F,w
			BCF	STATUS,RP1	; bank 0
			MOVWF	EE_Data
			RETURN
