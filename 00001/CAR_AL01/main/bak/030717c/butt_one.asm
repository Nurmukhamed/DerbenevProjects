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

ButtonMask			EQU	BASERAM+0x03

; define your button(s)
Button0_Stage			EQU	BASERAM+0x04
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x05
Button0_CounterL		EQU	BASERAM+0x06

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
			MOVFF	ArmDisarmButtonStage,ButtonStage
			MOVFF	ArmDisarmButtonCounterH,ButtonCounterH
			MOVFF	ArmDisarmButtonCounterL,ButtonCounterL
			MOVLW	1<<_Button0
			MOVWF	ButtonMask

			CALL	CheckButton
			MOVFF	ButtonStage,ArmDisarmButtonStage
			MOVFF	ButtonCounterH,ArmDisarmButtonCounterH
			MOVFF	ButtonCounterL,ArmDisarmButtonCounterL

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
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

			CALL	GetButtonStage
			MOVWF	temp
			MOVLW	_NumberOfStatesB
			SUBWF	temp,w			; W:=ButtonState-nn
			BTFSC	STATUS,C
			GOTO	BranchErrorB		; C=0 if (-)
			MOVF	temp,w
#if _NEXT_CMD_REL==2
			ADDWF	temp,w
#else
	ERROR
#endif
			MOVWF	Offset

			MOVLW	LOW Branch_TableB		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_TableB
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_TableB:
_Wait			EQU	0x00
			BRA	WaitState		; 0
_JitterSuppress_P	EQU	0x01
			BRA	JitterSuppress_P	; 1
_Pressed		EQU	0x02
			BRA	Pressed			; 2
_JitterSuppress_R	EQU	0x03
			BRA	JitterSuppress_R	; 3
_Released		EQU	0x04
			BRA	Released		; 4
BranchTableB_End	EQU	$
_NumberOfStatesB	EQU	BranchTableB_End-Branch_TableB
BranchErrorB:
; System error
			MOVLW	_BranchErrorB	; error code
			GOTO	CriticalError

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
			CALL	DelayN21
; initialize status flags
			BCF	ButtonFlags,_ButtonPressed
			BCF	ButtonFlags,_ButtonCurrentlyPressed
			BCF	ButtonFlags,_ButtonReleased
			BCF	ButtonFlags,_ButtonTimeout

			CALL	HW_ButtonCheck			; 8
			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	WaitRet01		; not pressed
; pressed
			CALL	ClearButtonCount		; 6
			MOVLW	_JitterSuppress_P
			CALL	SetButtonStage			; 10
			BRA	WaitRet
WaitRet01:
			CALL	DelayN17
WaitRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 57+1
JitterSuppress_P:
			NOP
			CALL	HW_ButtonCheck			; 8
			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	JitterSuppress_P01		; not pressed
; pressed
			CALL	IncButtonCount			; 7
			CALL	JitterSuppressCheck		; 14
			BTFSS	STATUS,Z
			BRA	JitterSuppress_P_Ret01		; Count did not reach its limit
; 
			CALL	ClearButtonCount		; 6
; change state
			MOVLW	_Pressed
			CALL	SetButtonStage			; 10
			BRA	JitterSuppress_P_Ret

JitterSuppress_P01:
			BTFSS	ButtonFlags,_ButtonReleased
			BRA	JitterSuppress_P01a
; return to 'Released' state
			NOP
			MOVLW	_Released
			CALL	SetButtonStage			; 10
			CALL	DelayN26
			BRA	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
			MOVLW	_Wait
			CALL	SetButtonStage			; 10
			CALL	DelayN26
			BRA	JitterSuppress_P_Ret
JitterSuppress_P_Ret01:
			CALL	DelayN17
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
			CALL	DelayN06
; update status flags
			BSF	ButtonFlags,_ButtonPressed
			BSF	ButtonFlags,_ButtonCurrentlyPressed
			BCF	ButtonFlags,_ButtonReleased

			CALL	HW_ButtonCheck		; 8
			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			BRA	Pressed01		; not pressed
; pressed
			CALL	IncButtonCount		; 7
			CALL	LongPressCheck		; 14
			BTFSS	STATUS,Z
			BRA	PressedRet01		; Count did not reach its limit

			BSF	ButtonFlags,_ButtonTimeout
			CALL	ClearButtonCount		; 6
			BRA	PressedRet02	;*
Pressed01:
; change state
			MOVLW	_JitterSuppress_R
			CALL	SetButtonStage			; 10
			CALL	ClearButtonCount		; 6
			GOTO	PressedRet03
PressedRet01:
			CALL	DelayN08
			BRA	PressedRet
PressedRet02:
			BRA	PressedRet	;*
PressedRet03:
			CALL	DelayN14
			BRA	PressedRet	;
PressedRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 58+0
JitterSuppress_R:
			CALL	HW_ButtonCheck			; 8
			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			GOTO	JitterSuppress_R01		; not pressed
; pressed
; change state
			MOVLW	_Pressed
			CALL	SetButtonStage			; 10
			CALL	ClearButtonCount		; 6
			GOTO	JitterSuppress_R_Ret01
JitterSuppress_R01:
			CALL	IncButtonCount			; 7
			CALL	JitterSuppressCheck		; 14
			BTFSS	STATUS,Z
			GOTO	JitterSuppress_R_Ret02		; Count did not reach its limit
; change state
			MOVLW	_Released
			CALL	SetButtonStage			; 10
			CALL	ClearButtonCount		; 6
			GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret02:
			CALL	DelayN16
			GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret01:
			CALL	DelayN22
			GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret:
			RETURN

;--------------------------------------------------------------------
; Timing: 37+21
Released:
			CALL	DelayN21
; update status flags
			BCF	ButtonFlags,_ButtonCurrentlyPressed
			BSF	ButtonFlags,_ButtonReleased
			BCF	ButtonFlags,_ButtonTimeout

			CALL	HW_ButtonCheck			; 8
			ANDWF	ButtonMask,w
			BTFSC	STATUS,Z
			GOTO	ReleasedRet01		; not pressed
; pressed
; change state
			MOVLW	_JitterSuppress_P
			CALL	SetButtonStage			; 10
			CALL	ClearButtonCount		; 6
			GOTO	ReleasedRet
ReleasedRet01:
			CALL	DelayN16
			GOTO	ReleasedRet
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
			GOTO	IncButtonCountRet
			INCF	ButtonCounterH,f
IncButtonCountRet:
			RETURN

;--------------------------------------------------------------------
; Timing: 8
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
			MOVF	BUTTON_PORT,w
			ANDLW	(1<<_Button0)	;|(1<<_Button1)|(1<<_Button2)
			XORLW	(1<<_Button0)	;|(1<<_Button1)|(1<<_Button2)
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
