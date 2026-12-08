;--------------------------------------------------------------------
; increment word
			INCFSZ	DataL,f
			GOTO	Inc01
			INCF	DataH,f
Inc01:

;--------------------------------------------------------------------
; increment byte. if byte>max then clear
	INCF	byte,f
	MOVF	byte,w
	SUBLW	_max
	BTFSS	STATUS,C
	CLRF	byte
