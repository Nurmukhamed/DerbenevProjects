; Date: 2003-0620

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0008	; prevent false detection
_LongPressCount		SET	D'300'

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

;--------------------------------------------------------------------
InitButtonMinus:
			MOVLW	_Wait
			MOVWF	ButtonMinus_State
			CLRF	ButtonMinus_CounterH
			CLRF	ButtonMinus_CounterL
			RETURN

;--------------------------------------------------------------------
CheckButtonMinus:
		MOVLW	ButtonMinus_State
		CALL	Preprocess
		MOVLW	(1<<_PB_ButtonMinus)
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	ButtonMinus_State
		GOTO	Postprocess

;--------------------------------------------------------------------
ClearButtonMinus_Counter:
			CLRF	ButtonMinus_CounterH
			CLRF	ButtonMinus_CounterL
			RETURN

;--------------------------------------------------------------------
InitButtonPlus:
			MOVLW	_Wait
			MOVWF	ButtonPlus_State
			CLRF	ButtonPlus_CounterH
			CLRF	ButtonPlus_CounterL
			RETURN

;--------------------------------------------------------------------
CheckButtonPlus:
		MOVLW	ButtonPlus_State
		CALL	Preprocess
		MOVLW	(1<<_PB_ButtonPlus)
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	ButtonPlus_State
		GOTO	Postprocess

;--------------------------------------------------------------------
ClearButtonPlus_Counter:
			CLRF	ButtonPlus_CounterH
			CLRF	ButtonPlus_CounterL
			RETURN

;--------------------------------------------------------------------
; copy RAM locations of the specified  button to work area
Preprocess:
		MOVWF	FSR	; got start address
		MOVF	INDF,w
		MOVWF	ButtonState
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterH
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterL
		RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
Postprocess:
		MOVWF	FSR	; got destination address
		MOVF	ButtonState,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterH,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterL,w
		MOVWF	INDF
		RETURN

;--------------------------------------------------------------------
CheckButton:
		CALL	GetState
		SUBLW	_Wait
		BTFSC	STATUS,Z
		GOTO	Wait

		CALL	GetState
		SUBLW	_JitterSuppress_P
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P

		CALL	GetState
		SUBLW	_Pressed
		BTFSC	STATUS,Z
		GOTO	Pressed

		CALL	GetState
		SUBLW	_JitterSuppress_R
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R

		CALL	GetState
		SUBLW	_Released
		BTFSC	STATUS,Z
		GOTO	Released

; this should not normally happen
#if 1
		MOVLW	_ButtonProcError
		GOTO	CriticalError
#else
		MOVLW	_Wait
		CALL	SetButtonState
		GOTO	Wait
#endif
;--------------------------------------------------------------------
GetState:
		MOVF	ButtonState,w
		ANDLW	0x0F
		RETURN
;--------------------------------------------------------------------
SetButtonState:
		BCF	ButtonState,0
		BCF	ButtonState,1
		BCF	ButtonState,2
		BCF	ButtonState,3
		ANDLW	0x0F
		IORWF	ButtonState,f
		RETURN
;--------------------------------------------------------------------
Wait:
; initialize status flags
		BCF	ButtonFlags,_ButtonPressed
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	WaitRet		; not pressed
; pressed
		CALL	ClearButtonCount
		MOVLW	_JitterSuppress_P
		CALL	SetButtonState
WaitRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_P:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P01		; not pressed
; pressed
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_P_Ret		; Count did not reach its limit
; 
		CALL	ClearButtonCount
; change state
		MOVLW	_Pressed
		CALL	SetButtonState
		GOTO	JitterSuppress_P_Ret

JitterSuppress_P01:
		BTFSS	ButtonFlags,_ButtonReleased
		GOTO	JitterSuppress_P01a
; return to 'Released' state
		MOVLW	_Released
		CALL	SetButtonState
		GOTO	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
		MOVLW	_Wait
		CALL	SetButtonState

JitterSuppress_P_Ret:
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_JitterSuppressCount
JitterSuppressCheck:
; Compare higher bytes
		MOVLW	HIGH _JitterSuppressCount	;
		SUBWF	ButtonCounterH,w		;
		BTFSS	STATUS,Z
		GOTO	Jitter_notz
; Compare lower bytes
		MOVLW	LOW _JitterSuppressCount	;
		SUBWF	ButtonCounterL,w		;
Jitter_notz:
		BTFSS	STATUS,C		;
		GOTO	Jitter_Exit
; If ButtonCount>_JitterSuppressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Jitter_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_LongPressCount
LongPressCheck:
; Compare higher bytes
		MOVLW	HIGH _LongPressCount	;
		SUBWF	ButtonCounterH,w	;
		BTFSS	STATUS,Z
		GOTO	Check_notz
; Compare lower bytes
		MOVLW	LOW _LongPressCount	;
		SUBWF	ButtonCounterL,w	;
Check_notz:
		BTFSS	STATUS,C		;
		GOTO	Check_Exit
; If ButtonCount>_LongPressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Check_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
Pressed:
; update status flags
		BSF	ButtonFlags,_ButtonPressed
		BSF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	Pressed01		; not pressed
; pressed
		CALL	IncButtonCount
		CALL	LongPressCheck
		BTFSS	STATUS,Z
		GOTO	PressedRet		; Count did not reach its limit

		BSF	ButtonFlags,_ButtonTimeout
		CALL	ClearButtonCount
		GOTO	PressedRet
Pressed01:
; change state
		MOVLW	_JitterSuppress_R
		CALL	SetButtonState
		CALL	ClearButtonCount
		GOTO	PressedRet
PressedRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_R:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R01		; not pressed
; pressed
; change state
		MOVLW	_Pressed
		CALL	SetButtonState
		CALL	ClearButtonCount
		GOTO	JitterSuppress_R_Ret
JitterSuppress_R01:
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_R_Ret	; Count did not reach its limit
; change state
		MOVLW	_Released
		CALL	SetButtonState
		CALL	ClearButtonCount
;		GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret:
		RETURN

;--------------------------------------------------------------------
Released:
; update status flags
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BSF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	ReleasedRet		; not pressed
; pressed
; change state
		MOVLW	_JitterSuppress_P
		CALL	SetButtonState
		CALL	ClearButtonCount
ReleasedRet:
		RETURN

;--------------------------------------------------------------------
ClearButtonCount:
		CLRF	ButtonCounterL
		CLRF	ButtonCounterH
		RETURN

;--------------------------------------------------------------------
IncButtonCount:
		INCFSZ	ButtonCounterL,f
		GOTO	IncButtonCountRet
		INCF	ButtonCounterH,f
IncButtonCountRet:
		RETURN

;--------------------------------------------------------------------
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
;CheckButtons:
			MOVF	PORTB,w
			ANDLW	(1<<_PB_ButtonMinus)|((1<<_PB_ButtonPlus))
			XORLW	(1<<_PB_ButtonMinus)|((1<<_PB_ButtonPlus))
			RETURN

