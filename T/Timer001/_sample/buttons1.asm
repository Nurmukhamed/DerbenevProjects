; Button check routines
; Optimized for constant execution time
;--------------------------------------------------------------------
; memory used:

#if 0
Buttons			EQU	BASERAM+0x00

_PlusButton		EQU	0x0		; hw port

; constants
_ButtonCounter		EQU	0x10	; slowdown

#endif
;
;--------------------------------------------------------------------
			CALL	HW_ButtonCheck	; 7
			MOVWF	Buttons
			CALL	ProcessButtonsSpl	; single button, +/- correction type
; 
; Timing: 
ProcessButtonsAdj:
; Process _PlusButtons and _MinusButton here

			BTFSS	Buttons,_PlusButton
			GOTO	ChkPlusButtonRet02
			NOP
			DECFSZ	PlusButtonCounter,f
			GOTO	ChkPlusButtonRet01
			NOP
; reload PlusButtonCounter
			MOVLW	_ButtonCounter
			MOVWF	PlusButtonCounter
; '+'
			INCFSZ	PauseIntervalL_400,f
			GOTO	$+2
			INCF	PauseIntervalH_400,f
; check for maximum allowed
			MOVLW	HIGH	_PauseInterval400_Max
; Compare higher bytes
			SUBWF	PauseIntervalH_400,w
			BTFSS	STATUS,Z
			GOTO	ChkButtonsMaxNZ1
			NOP
; Compare lower bytes
			MOVLW	LOW	_PauseInterval400_Max
			SUBWF	PauseIntervalL_400,w
ChkButtonsMaxNZ:
			BTFSS	STATUS,C
			GOTO	ChkButtonsMaxOK
; param >=max
			MOVLW	HIGH	_PauseInterval400_Max
			MOVWF	PauseIntervalH_400
			MOVLW	LOW	_PauseInterval400_Max
			MOVWF	PauseIntervalL_400

			GOTO	ChkPlusButtonRet
ChkButtonsMaxNZ1:
			GOTO	ChkButtonsMaxNZ
ChkButtonsMaxOK:
			GOTO	$+1
			NOP
			GOTO	ChkPlusButtonRet
ChkPlusButtonRet02:
			GOTO	$+1
			NOP
ChkPlusButtonRet01:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	ChkButtonsMaxOK
ChkPlusButtonRet:

