;--------------------------------------------------------------------
; in: w='0'..'9', 'A'..'F' (valid range)
; out:	w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToHex:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSC	STATUS,C
			GOTO	ConvertCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			GOTO	ConvertCharToDigitErr
			MOVLW	'0'
			SUBWF	temp,w
ConvertCharToDigitRet:
			BCF	STATUS,Z
			RETURN
ConvertCharToDigitErr:
			MOVF	temp,w
			SUBLW	'A'-1
			BTFSC	STATUS,C
			GOTO	ConvertCharToDigitErr1
			MOVF	temp,w

			SUBLW	'F'
			BTFSS	STATUS,C
			GOTO	ConvertCharToDigitErr1
			MOVLW	'A'
			SUBWF	temp,w
			ADDLW	0x0A
			GOTO	ConvertCharToDigitRet
ConvertCharToDigitErr1:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; in: W [0x00..0x09]
; out: zero flag is set if error (W is out of range)
ConvertDigitToChar:
			MOVWF	temp
; check for allowable '0'..'9'
			MOVLW	0x09+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ConvertDigitToCharErr
			MOVLW	'0'
			ADDWF	temp,w
; number char verified ok
			BCF	STATUS,Z
			RETURN
ConvertDigitToCharErr:
			BSF	STATUS,Z
			RETLW	0x00
