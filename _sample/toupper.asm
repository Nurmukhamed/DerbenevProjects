;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W [a..z]
; out:W [A..Z]
ToUpper:
			MOVWF	temp
			MOVLW	'a'
			SUBWF	temp,w
			BNC	ToUpperErr
			MOVLW	'z'+1
			SUBWF	temp,w
			BC	ToUpperErr
			MOVLW	'a'-'A'
			SUBWF	temp,w
			RETURN
ToUpperErr:
; do nothing if source char is out of valid range
			MOVF	temp,w
			RETURN
