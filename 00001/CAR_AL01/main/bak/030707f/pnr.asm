;--------------------------------------------------------------------
ParseNetworkRegInit:
			CLRF	PNR_Status
			MOVLW	0x00
			MOVWF	CurrentLAC+0
			MOVWF	CurrentLAC+1
			MOVWF	CurrentCID+0
			MOVWF	CurrentCID+1
			BCF	PNR_Flag,_Finished
			BCF	PNR_Flag,_SuccessReg
			BCF	PNR_Flag,_ValidCID
		MOVLW	_NetworkReg
		CALL	ME_VerifyAnswerInit
			RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: CurrentLAC, CurrentCID
; out: PNR_Flag (_ValidCID)
; out: zero flag is set if ME is successfully registered
ParseNetworkReg:
; in: current char from RX buffer
; in: StringNumber
; out: zero flag is set if specified char string is detected
			MOVWF	PNR_TempChar
			BTFSS	PNR_Flag,_Finished
			BRA	ParseNetworkReg00
ParseNetworkRegExit:
		BTFSS	PNR_Flag,_SuccessReg
		BCF	STATUS,Z
		BTFSC	PNR_Flag,_SuccessReg
		BSF	STATUS,Z
		RETURN
ParseNetworkReg00:
; verify Status
			MOVF	StringLength,w
			SUBWF	CharOffset,w
			BTFSC	STATUS,C
			BRA	ParseNetworkRegOk	; OK_DetectStatus>=_OK_DataLength

			RCALL	GetVerifyChar
			SUBLW	'*'
			BZ	ParseNetworkRegDigit
			SUBLW	'*'
			SUBWF	PNR_TempChar,w
			BTFSS	STATUS,Z
			BRA	ParseNetworkRegNoneC
; 
ParseNetworkReg01:
			INCF	CharOffset,f
; check if we have verified all buffer
			MOVF	StringLength,w
			SUBWF	CharOffset,w
			BTFSC	STATUS,C
			BRA	ParseNetworkRegOk

			BRA	ParseNetworkRegNone
ParseNetworkRegOk:
			BSF	PNR_Flag,_Finished
			BSF	PNR_Flag,_ValidCID
; string detected
			MOVF	PNR_TempChar,w
			BSF	STATUS,Z
			RETURN
ParseNetworkRegNoneC:
			CLRF	CharOffset
; try to verify as the first char
			RCALL	GetVerifyChar
			SUBWF	PNR_TempChar,w
			BTFSC	STATUS,Z
			BRA	ParseNetworkReg01
;			CLRF	CharOffset
ParseNetworkRegNone:
			MOVF	PNR_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseNetworkRegDigit:
			MOVLW	D'9'		; first param offset
			SUBWF	CharOffset,w
			BNZ	ParseNetworkRegDigit01
; 
			MOVF	PNR_TempChar,w
			RCALL	ConvertCharToHex
			BZ	ParseNetworkRegDigitErr
; place result to bits 7..4
			MOVWF	temp
			SWAPF	temp,w
			IORWF	PNR_Status,f
			BRA	ParseNetworkRegDigitRet
ParseNetworkRegDigit01:
			MOVLW	D'11'		; second param offset
			SUBWF	CharOffset,w
			BNZ	ParseNetworkRegDigit02
; 
			MOVF	PNR_TempChar,w
			RCALL	ConvertCharToHex
			BZ	ParseNetworkRegDigitErr
; place result to bits 3..0
			IORWF	PNR_Status,f
			MOVLW	0x0F
			ANDWF	PNR_Status,w
			SUBLW	0x01		; 'Checked in'
			BNZ	ParseNetworkRegDigitRet
; success ME registration in GSM network
			BSF	PNR_Flag,_SuccessReg
			BRA	ParseNetworkRegDigitRet
ParseNetworkRegDigit02:
			MOVLW	D'12'		; optional param offset
			SUBWF	CharOffset,w
			BNZ	ParseNetworkRegDigit03
; 
			MOVLW	CR
			SUBWF	PNR_TempChar,w
			BNZ	ParseNetworkRegDigitErr
; we have no LAC or CID
			BSF	PNR_Flag,_Finished
			BCF	PNR_Flag,_ValidCID
			BRA	ParseNetworkRegExit
ParseNetworkRegDigit03:
ParseNetworkRegDigitRet:
			BRA	ParseNetworkReg01
ParseNetworkRegDigitErr:
			BSF	PNR_Flag,_Finished
			BRA	ParseNetworkRegNone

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
			BRA	ConvertDialCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			BRA	ConvertDialCharToDigitErr
			MOVLW	'0'
			SUBWF	temp,w
ConvertDialCharToDigitRet:
			BCF	STATUS,Z
			RETURN
ConvertDialCharToDigitErr:
			MOVF	temp,w
			SUBLW	'A'-1
			BTFSC	STATUS,C
			BRA	ConvertDialCharToDigitErr1
			MOVF	temp,w

			SUBLW	'F'
			BTFSS	STATUS,C
			BRA	ConvertDialCharToDigitErr1
			MOVLW	'A'
			SUBWF	temp,w
			ADDLW	0x0A
			BRA	ConvertDialCharToDigitRet
ConvertDialCharToDigitErr1:
			BSF	STATUS,Z
			RETLW	0x00


