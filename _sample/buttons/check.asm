;--------------------------------------------------------------------
HW_ButtonCheck:
		MOVLW	0xFF
		XORWF	PORTB,w
		ANDLW	(1<<_SelectButton)|(1<<_CorrectionButton)
; 1 if a button is pressed
		RETURN
