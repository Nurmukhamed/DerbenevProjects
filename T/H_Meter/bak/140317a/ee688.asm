;#if !PIC16F684
;	ERROR	"Tested only on PIC16F684"
;#endif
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
			BSF	STATUS,RP0	; bank 1
			MOVWF	EEADR
			BCF	STATUS,RP0	; bank 0
			MOVF	EE_Data,w
			BSF	STATUS,RP0	; bank 1
			MOVWF	EEDATA
; write procedure
			BSF	EECON1,WREN	; enable write

;			BCF	INTCON,GIE	; disable int
; here is the required sequence
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR

;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	EE_WriteW
; write verify
			BSF	STATUS,RP0
			MOVF	EEDATA,W
			BSF	EECON1,RD
			XORWF	EEDATA,W
			BSF	STATUS,RP0
			BTFSS	STATUS,Z
			GOTO	EE_WriteError
; clear interrupt flag
			BCF	STATUS,RP0	; set bank 0
			BCF	PIR1,EEIF
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP0	; bank0
			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; out: EE_Data, w
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP0	; bank 1
			MOVWF	EEADR
			BSF	EECON1,RD
			MOVF	EEDATA,w
			BCF	STATUS,RP0	; bank 0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
EE_WriteError:
			MOVLW	_EE_WriteError
			GOTO	CriticalError
