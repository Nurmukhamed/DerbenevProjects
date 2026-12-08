;--------------------------------------------------------------------
; Button checking routines
; Optimized for constant execution time
; Modified: 2003-0711

;--------------------------------------------------------------------
#define BUTTON_PORT	PORTB
#define	_Button0	_ArmDisarmButton

; Constants:
_JitterSuppressCount	SET	0x0008	; prevent false detection
_LongPressCount		SET	D'2000'

;--------------------------------------------------------------------
; define your button(s)
Button0_Stage			EQU	ArmDisarmButtonStage
Button0_Flags			EQU	ArmDisarmButtonFlags
Button0_CounterH		EQU	ArmDisarmButtonCounterH
Button0_CounterL		EQU	ArmDisarmButtonCounterL
#if 0
; MEMORY USED
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x00	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x01	;
ButtonCounterL			EQU	BASERAM+0x02	;

; not used here since we have single button
;ButtonMask			EQU	BASERAM+0x03

; define your button(s)
Button0_Stage			EQU	BASERAM+0x04
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x05
Button0_CounterL		EQU	BASERAM+0x06
ButtonOffsetL			EQU	BASERAM+0x07

ButtonCheckSample:
			CALL	InitButton0
		CALL	GreenLEDoff
		CALL	RedLEDoff
; wait for button 0 to be pressed
ButtonCheckLoop01:
			CALL	CheckButton0
			BTFSS	Button0Flags,_ButtonPressed
			GOTO	ButtonCheckLoop01
		CALL	GreenLEDon
; wait for button 0 to be released
ButtonCheckLoop02:
			CALL	CheckButton0
			BTFSC	Button0Flags,_ButtonReleased
			GOTO	ButtonCheckLoop03	
; light Red if long press
			BTFSC	Button0Flags,_ButtonTimeout
		CALL	RedLEDon
			GOTO	ButtonCheckLoop02
ButtonCheckLoop03:
; continue
#endif

;--------------------------------------------------------------------
; Timing: 8
InitArmDisarmButton:
;InitButton0:
			MOVLW	_Wait
			MOVWF	Button0_Stage
			CLRF	Button0_CounterH
			CLRF	Button0_CounterL
			RETURN

;--------------------------------------------------------------------
; Timing: 115+2+2
CheckArmDisarmButton:
;CheckButton0:
;			MOVFF	ArmDisarmButtonStage,ButtonStage
;			MOVFF	ArmDisarmButtonCounterH,ButtonCounterH
;			MOVFF	ArmDisarmButtonCounterL,ButtonCounterL
;			MOVLW	1<<_Button0
;			MOVWF	ButtonMask

			RCALL	CheckButton
;			MOVFF	ButtonStage,ArmDisarmButtonStage
;			MOVFF	ButtonCounterH,ArmDisarmButtonCounterH
;			MOVFF	ButtonCounterL,ArmDisarmButtonCounterL

			RETURN
;--------------------------------------------------------------------
; Timing: 6
ClearArmDisarmButtonCounter:
;ClearButton0_Counter:
			CLRF	Button0_CounterH
			CLRF	Button0_CounterL
			RETURN

;--------------------------------------------------------------------
CheckButton:
; Button states:
			RCALL	GetButtonStage
			MOVWF	ButtonOffsetL
			MOVLW	_NumberOfStatesB
			SUBWF	ButtonOffsetL,w			; W:=ButtonState-nn
			BTFSC	STATUS,C
			BRA	BranchErrorB		; C=0 if (-)
			MOVF	ButtonOffsetL,w
#if _NEXT_CMD_REL==2
			ADDWF	ButtonOffsetL,w
#else
	ERROR
#endif
			MOVWF	ButtonOffsetL

			MOVLW	LOW Branch_TableB		;
			ADDWF	ButtonOffsetL,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_TableB
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	ButtonOffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_TableB:
_Wait			EQU	($-Branch_TableB)/_NEXT_CMD_REL
			BRA	WaitState		; 0
_JitterSuppress_P	EQU	($-Branch_TableB)/_NEXT_CMD_REL
			BRA	JitterSuppress_P	; 1
_Pressed		EQU	($-Branch_TableB)/_NEXT_CMD_REL
			BRA	Pressed			; 2
_JitterSuppress_R	EQU	($-Branch_TableB)/_NEXT_CMD_REL
			BRA	JitterSuppress_R	; 3
_Released		EQU	($-Branch_TableB)/_NEXT_CMD_REL
			BRA	Released		; 4
BranchTableB_End	EQU	$
_NumberOfStatesB	EQU	(BranchTableB_End-Branch_TableB)/_NEXT_CMD_REL
BranchErrorB:
; System error
			MOVLW	_BranchErrorB	; error code
			GOTO	CriticalErrorReboot
;			MOVLW	_Wait
;			RCALL	SetButtonStage
;			RETURN

;--------------------------------------------------------------------
; Timing: 6
GetButtonStage:
			MOVF	ButtonStage,w
			ANDLW	0x0F
			RETURN
;--------------------------------------------------------------------
; Timing: 10
SetButtonStage:
			BCF	ButtonStage,0
			BCF	ButtonStage,1
			BCF	ButtonStage,2
			BCF	ButtonStage,3
			ANDLW	0x0F
			IORWF	ButtonStage,f
			RETURN
;--------------------------------------------------------------------
; Timing: 37+21
WaitState:
			RCALL	DelayN21
; initialize status flags
			BCF	ButtonFlags,_ButtonPressed
			BCF	ButtonFlags,_ButtonCurrentlyPressed
			BCF	ButtonFlags,_ButtonReleased
			BCF	ButtonFlags,_ButtonTimeout

			CALL	HW_ButtonCheck			; 8
;			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	WaitRet01		; not pressed
; pressed
			RCALL	ClearButtonCount		; 6
			MOVLW	_JitterSuppress_P
			RCALL	SetButtonStage			; 10
			BRA	WaitRet
WaitRet01:
			RCALL	DelayN17
WaitRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 57+1
JitterSuppress_P:
			NOP
			CALL	HW_ButtonCheck			; 8
;			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	JitterSuppress_P01		; not pressed
; pressed
			RCALL	IncButtonCount			; 7
			RCALL	JitterSuppressCheck		; 14
			BTFSS	STATUS,Z
			BRA	JitterSuppress_P_Ret01		; Count did not reach its limit
; 
			RCALL	ClearButtonCount		; 6
; change state
			MOVLW	_Pressed
			RCALL	SetButtonStage			; 10
			BRA	JitterSuppress_P_Ret

JitterSuppress_P01:
			BTFSS	ButtonFlags,_ButtonReleased
			BRA	JitterSuppress_P01a
; return to 'Released' state
			NOP
			MOVLW	_Released
			RCALL	SetButtonStage			; 10
			RCALL	DelayN26
			BRA	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
			MOVLW	_Wait
			RCALL	SetButtonStage			; 10
			RCALL	DelayN26
			BRA	JitterSuppress_P_Ret
JitterSuppress_P_Ret01:
			RCALL	DelayN17
			BRA	JitterSuppress_P_Ret		; *
JitterSuppress_P_Ret:
			RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_JitterSuppressCount
; out: zero flag is set if true
; Timing: 14
JitterSuppressCheck:
; Compare higher bytes
			MOVLW	HIGH _JitterSuppressCount	;
			SUBWF	ButtonCounterH,w		;
		MOVLW	LOW _JitterSuppressCount	;
			BTFSS	STATUS,Z
			BRA	Jitter_notz
; Compare lower bytes
			SUBWF	ButtonCounterL,w		;
Jitter_notz:
			BTFSS	STATUS,C		;
			BRA	Jitter_Exit
; If ButtonCount>_JitterSuppressCount then we're here
			NOP
			BSF	STATUS,Z
			RETLW	0x00
Jitter_Exit:
			BCF	STATUS,Z
			RETLW	0x01

;--------------------------------------------------------------------
; Check if ButtonCount>_LongPressCount
; out: zero flag is set if true
; Timing: 14
LongPressCheck:
; Compare higher bytes
			MOVLW	HIGH _LongPressCount	;
			SUBWF	ButtonCounterH,w	;
		MOVLW	LOW _LongPressCount	;
			BTFSS	STATUS,Z
			BRA	Check_notz
; Compare lower bytes
		SUBWF	ButtonCounterL,w	;
Check_notz:
			BTFSS	STATUS,C		;
			BRA	Check_Exit
; If ButtonCount>_LongPressCount then we're here
			NOP
			BSF	STATUS,Z
			RETLW	0x00
Check_Exit:
			BCF	STATUS,Z
			RETLW	0x01

;--------------------------------------------------------------------
; Timing: 52+6
Pressed:
			RCALL	DelayN06
; update status flags
			BSF	ButtonFlags,_ButtonPressed
			BSF	ButtonFlags,_ButtonCurrentlyPressed
			BCF	ButtonFlags,_ButtonReleased

			RCALL	HW_ButtonCheck		; 8
;			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	Pressed01		; not pressed
; pressed
			RCALL	IncButtonCount		; 7
			RCALL	LongPressCheck		; 14
			BTFSS	STATUS,Z
			BRA	PressedRet01		; Count did not reach its limit

			BSF	ButtonFlags,_ButtonTimeout
			CALL	ClearButtonCount		; 6
			BRA	PressedRet02	;*
Pressed01:
; change state
			MOVLW	_JitterSuppress_R
			RCALL	SetButtonStage			; 10
			RCALL	ClearButtonCount		; 6
			BRA	PressedRet03
PressedRet01:
			RCALL	DelayN08
			BRA	PressedRet
PressedRet02:
			BRA	PressedRet	;*
PressedRet03:
			RCALL	DelayN14
			BRA	PressedRet	;
PressedRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 58+0
JitterSuppress_R:
			RCALL	HW_ButtonCheck			; 8
;			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	JitterSuppress_R01		; not pressed
; pressed
; change state
			MOVLW	_Pressed
			RCALL	SetButtonStage			; 10
			RCALL	ClearButtonCount		; 6
			BRA	JitterSuppress_R_Ret01
JitterSuppress_R01:
			RCALL	IncButtonCount			; 7
			RCALL	JitterSuppressCheck		; 14
			BTFSS	STATUS,Z
			BRA	JitterSuppress_R_Ret02		; Count did not reach its limit
; change state
			MOVLW	_Released
			RCALL	SetButtonStage			; 10
			RCALL	ClearButtonCount		; 6
			BRA	JitterSuppress_R_Ret
JitterSuppress_R_Ret02:
			RCALL	DelayN16
			BRA	JitterSuppress_R_Ret
JitterSuppress_R_Ret01:
			RCALL	DelayN22
			BRA	JitterSuppress_R_Ret
JitterSuppress_R_Ret:
			RETURN

;--------------------------------------------------------------------
; Timing: 37+21
Released:
			RCALL	DelayN21
; update status flags
			BCF	ButtonFlags,_ButtonCurrentlyPressed
			BSF	ButtonFlags,_ButtonReleased
			BCF	ButtonFlags,_ButtonTimeout

			RCALL	HW_ButtonCheck			; 8
;			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	ReleasedRet01		; not pressed
; pressed
; change state
			MOVLW	_JitterSuppress_P
			RCALL	SetButtonStage			; 10
			RCALL	ClearButtonCount		; 6
			BRA	ReleasedRet
ReleasedRet01:
			RCALL	DelayN16
			BRA	ReleasedRet
ReleasedRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 6
ClearButtonCount:
			CLRF	ButtonCounterL
			CLRF	ButtonCounterH
			RETURN

;--------------------------------------------------------------------
; Timing: 7
IncButtonCount:
			INCFSZ	ButtonCounterL,f
			BRA	IncButtonCountRet
			INCF	ButtonCounterH,f
IncButtonCountRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 8
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
; reprogram port for input
	BSF	TRISB,_Button0
	NOP
	NOP
	NOP
	NOP
			MOVF	BUTTON_PORT,w
			ANDLW	(1<<_Button0)	;|(1<<_Button1)|(1<<_Button2)
			XORLW	(1<<_Button0)	;|(1<<_Button1)|(1<<_Button2)
; reprogram port back to output
	BCF	TRISB,_Button0
			NOP	;			MOVWF	ButtonState
			RETURN

;--------------------------------------------------------------------
DelayN53:					; other use
			BRA	$+_NEXT_CMD_REL
DelayN51:					; other use
			NOP
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
DelayN46:					; other use
			NOP
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
DelayN39:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
DelayN33:					; other use
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
DelayN26:
			NOP
			BRA	$+_NEXT_CMD_REL
			NOP
DelayN22:
			NOP
DelayN21:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
DelayN17:
			NOP
DelayN16:
			BRA	$+_NEXT_CMD_REL
DelayN14:
			BRA	$+_NEXT_CMD_REL
;DelayN12:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
DelayN08:
			BRA	$+_NEXT_CMD_REL
DelayN06:
			NOP
DelayN05:					; other use
			NOP
			RETURN
