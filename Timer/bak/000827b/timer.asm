; Date: 27-Aug-2000 Rev. A
;
;------------------- Project '10-stage timer' -------------------

; Status: seems OK
; Only common cathode LED tested
; F=9.6 MHz
;

#define	CLOCK_Freq	(.9600000/4)	; OSC/4

TRUE	equ	1
FALSE	equ	0

#define COMMON_ANODE	TRUE
#define DEBUG	FALSE
#define COUNTDOWN	TRUE

		TITLE	"Project"

		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h


		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		CALL	DisableInterrupts

		MOVLW	_Init
		CALL	SetState
Begin:
		CLRWDT
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0010	; prevent false detection
_LongPressCount		SET	0x0900

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

;--------------------------------------------------------------------
CheckStopButton:
		MOVLW	StopButtonStage
		CALL	Preprocess
		MOVLW	1<<_StopButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	StopButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckStartButton:
		MOVLW	StartButtonStage
		CALL	Preprocess
		MOVLW	1<<_StartButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	StartButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckIncButton:
		MOVLW	IncButtonStage
		CALL	Preprocess
		MOVLW	1<<_IncButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	IncButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckDecButton:
		MOVLW	DecButtonStage
		CALL	Preprocess
		MOVLW	1<<_DecButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	DecButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
; copy RAM locations of the specified  button to work area
Preprocess:
		MOVWF	FSR	; got start address
		MOVF	INDF,w
		MOVWF	ButtonStage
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
		MOVF	ButtonStage,w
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
		CALL	GetStage
		SUBLW	_Wait
		BTFSC	STATUS,Z
		GOTO	Wait

		CALL	GetStage
		SUBLW	_JitterSuppress_P
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P

		CALL	GetStage
		SUBLW	_Pressed
		BTFSC	STATUS,Z
		GOTO	Pressed

		CALL	GetStage
		SUBLW	_JitterSuppress_R
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R

		CALL	GetStage
		SUBLW	_Released
		BTFSC	STATUS,Z
		GOTO	Released

; this should not normally happen
#if TRUE
		MOVLW	0xE3		; 'E3' error code
		GOTO	CriticalError
#else
		MOVLW	_Wait
		CALL	SetStage
		GOTO	Wait
#endif
;--------------------------------------------------------------------
GetStage:
		MOVF	ButtonStage,w
		ANDLW	0x0F
		RETURN
;--------------------------------------------------------------------
SetStage:
		BCF	ButtonStage,0
		BCF	ButtonStage,1
		BCF	ButtonStage,2
		BCF	ButtonStage,3
		ANDLW	0x0F
		IORWF	ButtonStage,f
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
		CALL	SetStage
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
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret

JitterSuppress_P01:
		BTFSS	ButtonFlags,_ButtonReleased
		GOTO	JitterSuppress_P01a
; return to 'Released' state
		MOVLW	_Released
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
		MOVLW	_Wait
		CALL	SetStage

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
		CALL	SetStage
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
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	JitterSuppress_R_Ret
JitterSuppress_R01:
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_R_Ret	; Count did not reach its limit
; change state
		MOVLW	_Released
		CALL	SetStage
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
		CALL	SetStage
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
#if COMMON_ANODE
		MOVLW	((1<<_Select0)|(1<<_Select1))^0xFF
#else
		MOVLW	((1<<_Select0)|(1<<_Select1))
#endif
		MOVWF	PORTA	; deselect all LEDs
#if COMMON_ANODE
		MOVLW	0xFF
#else
		CLRW
#endif
		MOVWF	PORTB	; clear LED data

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	PORTA	; TRISA		;
		BCF	STATUS,RP0

; small delay - the higher pull-up resistor & clock frequency - the longer delay needed
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
; check port state (buttons)
		MOVF	PORTA,w
		MOVWF	temp

; Reprogram port A for Output
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	PORTA	; TRISA		;Set data direction for PORTA
		BCF	STATUS,RP0

; restore port states
		MOVF	RAMportB,w
		MOVWF	PORTB

		MOVF	RAMportA,w
		MOVWF	PORTA

		MOVF	temp,w
		XORLW	0xFF

; 1 if a button is pressed
		RETURN

;-------------- Branch - go to specified state ---------------------
Branch:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

 		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
		MOVLW	0xE1		; 'E1' error code
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_BeginState		EQU	1
			GOTO	BeginState
_ReadyState		EQU	.2
			GOTO	ReadyState
_ProcessState		EQU	.3
			GOTO	ProcessState
_PausedState		EQU	.4
			GOTO	PausedState
_AutoStopState		EQU	.5
			GOTO	AutoStopState
_ManualStopState	EQU	.6
			GOTO	ManualStopState
_MaxNumberOfStates	EQU	.7

; Set the state specified in W register
SetState:
			MOVWF	State
			RETURN

;-------------- Interrupts Handle -------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		SWAPF	STATUS,w
		MOVWF	KeepSTATUS
		CLRWDT

		BTFSC	INTCON,T0IF	;	1 if timer overflow
		CALL	HandleIntTimerOverflow

		SWAPF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
		RETFIE

HandleIntTimerOverflow:
		INCFSZ	RT_Counter0,f
		GOTO	$+2
		INCF	RT_Counter1,f

; compare for
_RT_Value	EQU	(CLOCK_Freq/D'256'/D'8')
; compare higher bytes
		MOVLW	HIGH _RT_Value
		SUBWF	RT_Counter1,w
		BTFSS	STATUS,Z
		GOTO	HandleIntTimerOverflow0
; compare lower bytes
		MOVLW	LOW _RT_Value
		SUBWF	RT_Counter0,w
		BTFSS	STATUS,Z
		GOTO	HandleIntTimerOverflow0

		CLRF	RT_Counter0
		CLRF	RT_Counter1

		MOVLW	1<<_HalfSecond
		XORWF	Flag,f
		BTFSS	Flag,_HalfSecond
		GOTO	HandleTime

		GOTO	HandleIntTimerOverflow0
HandleTime:

; check flag
		BTFSS	Flag1,_EnableTimeCount
		GOTO	SkipTimeCount

		INCF	RT_Second,f
		MOVLW	.60
		SUBWF	RT_Second,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0a
; seconds overflow
		CLRF	RT_Second
		INCF	RT_Minute,f
		MOVLW	.99		;.60	- max. value
		SUBWF	RT_Minute,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0a
; minutes overflow
; normally it should not happen
;		CLRF	RT_Minute
		MOVLW	0xE2		; 'E2' error code
		GOTO	CriticalError
HandleIntTimerOverflow0a:
SkipTimeCount:

HandleIntTimerOverflow0:
; Clear timer interrupt flag
		BCF	INTCON,T0IF
		RETURN
		
;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		MOVWF	int_temp1
DisableInterrupts1:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts1
		MOVF	int_temp1,w
		RETURN

SetInterruptValues:
		BCF	INTCON,GIE	;Disable interrupts
		CLRWDT
		BSF	STATUS,RP0	; Bank 1
; OPTION reg:
; bit 7 - PORTB Pull-up Enable bit (1 - pull-ups are disabled)
; bit 6 - INTEDG - Interrrupt Edge Select Bit
;  1 = Interrupt on rising edge of RB0/INT
;  0 = Interrupt on falling edge of RB0/INT
; bit 5 T0CS: TMR0 Clock Source Select bit
;  1 = Transition on RA4/T0CKI pin
;  0 = Internal Instruction cycle clock (CLKOUT)
; bits 0,1,2 - Set prescaler for TMR0

; CLK/256/8
		MOVLW	B'11000000'+0x01	;0x02	;
		MOVWF	OPTION_REG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,T0IF	; Clear timer interrupt flag
		RETURN

EnableInterrupts:
; Set GIE - Global interrupt Enable bit
; Set T0IE - TMR0 overflow Interrupt Enable bit
		MOVWF	int_temp1
		MOVLW	B'10100000'
		MOVWF	INTCON
		MOVF	int_temp1,w
		RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	PORTA	; TRISA		;Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	RT_Counter0
		CLRF	RT_Counter1
		CLRF	RT_Second
		CLRF	RT_Minute
		BCF	Flag1,_EnableTimeCount

#if COMMON_ANODE
		MOVLW	0xFF
#else
		MOVLW	0x00
#endif
		CALL	UpdateLedData		; turn off everything
		CALL	SelectNone

		RETURN

;--------------------------------------------------------------------
ClearRT_Time:
		CALL	DisableInterrupts
		CLRF	RT_Counter0
		CLRF	RT_Counter1
		CLRF	RT_Second
		CLRF	RT_Minute
		GOTO	EnableInterrupts

;--------------------------------------------------------------------
Init:
; initialize time values to zero for all stages
			MOVLW	.20
			MOVWF	StageTimeValues+0

;			MOVF	StageTimeValues+0,w

			CALL	SetInterruptValues
			CALL	EnableInterrupts

; initialize variables for buttons checking routines

			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
			MOVWF	IncButtonStage
			MOVWF	DecButtonStage
			MOVWF	StartButtonStage
			MOVWF	StopButtonStage

			CALL	ClearIncButtonCounter
			CALL	ClearDecButtonCounter
;			CALL	ClearSetButtonCounter

; set LED data to '--' (initial value)
			MOVLW	_MinusSign
			CALL	FillAll

			MOVLW	_BeginState
			CALL	SetState
; for testing only
#if FALSE
 CALL SetInitialStage
 movlw 0x00

 movwf StageTimeValues+0
 movlw 0x06
 movwf StageTimeValues+1
 movlw 0x07
 movwf StageTimeValues+2
 movlw 0x00
 movwf StageTimeValues+3
 movlw 0x05
 movwf StageTimeValues+4
#endif
			RETURN

;--------------------------------------------------------------------
FillAll:
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			MOVWF	DisplayDigit1
			RETURN
;--------------------------------------------------------------------
ClearIncButtonCounter:
			CLRF	IncButtonCounterH
			CLRF	IncButtonCounterL
			RETURN

;--------------------------------------------------------------------
ClearDecButtonCounter:
			CLRF	DecButtonCounterH
			CLRF	DecButtonCounterL
			RETURN
;--------------------------------------------------------------------
BeginState:
			CALL	LED_DisplayAll

			CALL	CheckStartButton
			BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
			GOTO	ExitBeginState

			CALL	CheckStopButton
			BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
			GOTO	ExitBeginState

			CALL	CheckIncButton
			BTFSC	IncButtonFlags,_ButtonCurrentlyPressed
			GOTO	ExitBeginState

			CALL	CheckDecButton
			BTFSC	DecButtonFlags,_ButtonCurrentlyPressed
			GOTO	ExitBeginState

			GOTO	BeginStateRet

ExitBeginState:
; change state 
			MOVLW	_ReadyState
			CALL	SetState

;
			BCF	Flag1,_IncButtonPressed
			BCF	Flag1,_DecButtonPressed
			BCF	Flag1,_StartButtonPressed
			BCF	Flag,_StopButtonPressed

			BSF	Flag1,_StageUpdated
BeginStateRet:
			RETURN

;--------------------------------------------------------------------
Bin2BCD_All:
		BTFSS	Flag1,_StageUpdated
		GOTO	Bin2BCD_All01

		MOVF	StageTimeValues+0,w
		CALL	Bin2BCD
		MOVWF	CurrentValueDecimal

		BCF	Flag1,_StageUpdated

Bin2BCD_All01:
		MOVF	CurrentValueDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		SWAPF	CurrentValueDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		RETURN

;--------------------------------------------------------------------
Bin2BCD_All_P:
; count up to timer value
#if COUNTDOWN
#if DEBUG
		MOVF	RT_Second,w
#else
		MOVF	RT_Minute,w
#endif
		SUBWF	CurrentStageValue,w
#else
#if DEBUG
		MOVF	RT_Second,w
#else
		MOVF	RT_Minute,w
#endif
#endif
		CALL	Bin2BCD
		MOVWF	CurrentValueDecimal

		GOTO	Bin2BCD_All01

;--------------------------------------------------------------------
SetInitialStage:
		MOVLW	0x01
		MOVWF	CurrentStage
		RETURN

;--------------------------------------------------------------------
ReadyState:
		CALL	Bin2BCD_All
		CALL	LED_DisplayAll

		CALL	CheckStartButton
		BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
		GOTO	ReadyState02
		BCF	Flag,_StartButtonPressed

#if 1
		CALL	CheckIncButton
		BTFSC	IncButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState03
		BCF	Flag1,_IncButtonPressed
#endif

#if 1
		CALL	CheckDecButton
		BTFSC	DecButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState04
		BCF	Flag1,_DecButtonPressed
#endif
;		GOTO	ReadyStateRet
ReadyStateRet:
		RETURN

;--------------------------------------------------------------------
SetStageValueState03:
; check for long press
		BTFSS	IncButtonFlags,_ButtonTimeout
		GOTO	SetStageValueState03b
; handle long press
		BCF	IncButtonFlags,_ButtonTimeout
		CALL	ClearIncButtonCounter
		GOTO	SetStageValueState03c
SetStageValueState03b:
		BTFSC	Flag1,_IncButtonPressed
		GOTO	SetStageValueState03a
		BSF	Flag1,_IncButtonPressed

SetStageValueState03c:
		CALL	IncStageValue
; if inc/dec setting then update display info
		BSF	Flag1,_StageUpdated
SetStageValueState03a:
		GOTO	SetStageValueStateRet

SetStageValueState04:
; check for long press
		BTFSS	DecButtonFlags,_ButtonTimeout
		GOTO	SetStageValueState04b
; handle long press
		BCF	DecButtonFlags,_ButtonTimeout
		CALL	ClearDecButtonCounter
		GOTO	SetStageValueState04c
SetStageValueState04b:
		BTFSC	Flag1,_DecButtonPressed
		GOTO	SetStageValueState04a
		BSF	Flag1,_DecButtonPressed

SetStageValueState04c:
		CALL	DecStageValue
		BSF	Flag1,_StageUpdated
SetStageValueState04a:
		GOTO	SetStageValueStateRet

SetStageValueStateRet:
		RETURN

;--------------------------------------------------------------------
; START button is pressed
ReadyState02:
		BTFSC	Flag,_StartButtonPressed
		GOTO	ReadyState02a
		BSF	Flag,_StartButtonPressed

; begin processing from the first stage
		CALL SetInitialStage

		MOVF	StageTimeValues+0,w
		MOVWF	CurrentStageValue

		CALL	ClearRT_Time
		MOVLW	_ProcessState
		CALL	SetState
		BSF	Flag1,_EnableTimeCount
ReadyState02a:
		GOTO	ReadyStateRet

;--------------------------------------------------------------------
LED_DisplayAll:
		MOVF	LED_DigitsCounter,w
		SUBLW	0x01
		BTFSS	STATUS,C
		CLRF	LED_DigitsCounter

		MOVF	LED_DigitsCounter,w
		MOVWF	Offset

		MOVLW	LOW LED_DispTable1	;
		ADDWF	Offset,f		;
		MOVLW	HIGH LED_DispTable1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LED_DispTable1:
		GOTO	LED_Display00
		GOTO	LED_Display01

LED_Display00:
;LED_DisplayAll_R0:
		CALL	SelectNone
; check if ProcessState then flash segment H
		MOVLW	_ProcessState
		SUBWF	State,w
		BTFSS	STATUS,Z
		GOTO	LED_DisplayAll_R0x
		BTFSC	Flag,_HalfSecond
		GOTO	LED_DisplayAll_R0x
		MOVF	DisplayDigit0,w
		IORLW	(1<<_SegmentH)
		GOTO	LED_DisplayAll_R0a
LED_DisplayAll_R0x:
		MOVF	DisplayDigit0,w
LED_DisplayAll_R0a:
		CALL	UpdateLedData
		CALL	Select0
		GOTO	LED_DisplayAllRet
;LED_DisplayAll_R0z:
		CALL	SelectNone
		CLRW
		GOTO	LED_DisplayAll_R0a
LED_Display01:
;LED_DisplayAll_R1:
		CALL	SelectNone
		MOVF	DisplayDigit1,w
LED_DisplayAll_R1a:
		CALL	UpdateLedData
		CALL	Select1
		GOTO	LED_DisplayAllRet
;LED_DisplayAll_R1z:
		CALL	SelectNone
		CLRW
		GOTO	LED_DisplayAll_R1a
LED_DisplayAllRet:
		INCF	LED_DigitsCounter,f
		RETURN

;--------------------------------------------------------------------
IncStageValue:
		MOVF	StageTimeValues+0,w
		MOVWF	CurrentStageValue

		INCF	CurrentStageValue,f
		MOVLW	.99
		SUBWF	CurrentStageValue,w
		BTFSS	STATUS,C
		GOTO	IncStageValueRet
		MOVLW	.99
		MOVWF	CurrentStageValue
; overflow
IncStageValueRet:
		MOVF	CurrentStageValue,w
		MOVWF	StageTimeValues+0
		RETURN

;--------------------------------------------------------------------
DecStageValue:
		MOVF	StageTimeValues+0,w
		MOVWF	CurrentStageValue

; min. value is 00
		MOVLW	0x01
		SUBWF	CurrentStageValue,f
		BTFSC	STATUS,C
		GOTO	DecStageValueRet
		MOVLW	0
		MOVWF	CurrentStageValue
DecStageValueRet:
		MOVF	CurrentStageValue,w
		MOVWF	StageTimeValues+0
		RETURN

;--------------------------------------------------------------------
ProcessState:
		CALL	Bin2BCD_All_P

		CALL	LED_DisplayAll

		CALL	ProcessState02

		CALL	CheckStopButton
		BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
		GOTO	ProcessState01

		CALL	CheckIncButton
		BTFSC	IncButtonFlags,_ButtonCurrentlyPressed
		GOTO	ProcessState03
		BCF	Flag1,_IncButtonPressed

		CALL	CheckDecButton
		BTFSC	DecButtonFlags,_ButtonCurrentlyPressed
		GOTO	ProcessState04
		BCF	Flag1,_DecButtonPressed

ProcessStateRet:
		RETURN

;--------------------------------------------------------------------
ProcessState01:
; 'Stop' button pressed

		BCF	Flag1,_EnableTimeCount
; change state 
		BSF	Flag,_StopButtonPressed
		MOVLW	_PausedState
		CALL	SetState
		GOTO	ProcessStateRet

;--------------------------------------------------------------------
ProcessState02:
; check if current stage value is zero (then skip to the next stage)
		MOVF	CurrentStageValue,f
		BTFSC	STATUS,Z
		GOTO	ProcessState02a
; Check if timeout occured (for current stage)
#if DEBUG
		INCF	RT_Second,w
#else
		INCF	RT_Minute,w
#endif
		SUBWF	CurrentStageValue,w
		BTFSC	STATUS,C
		GOTO	ProcessState02_Ret
; current time >=selected
; go to the next stage
ProcessState02a:
; check if stage number is the last one
		MOVLW	_NumberOfStages
		SUBWF	CurrentStage,w
		BTFSC	STATUS,Z
		GOTO	ProcessState02b		; finish
		CALL	IncStageValue

		CALL	ClearRT_Time
; update display info
		BSF	Flag1,_StageUpdated
		GOTO	ProcessState02_Ret
ProcessState02b:
; finished processing - all states has been processed
; set LED data to 'FFFF'
		MOVLW	0x0F
		CALL	FillAll

		BCF	Flag1,_EnableTimeCount
		MOVLW	_AutoStopState
		CALL	SetState
ProcessState02_Ret:
		RETURN

;--------------------------------------------------------------------
ProcessState03:
		BTFSC	Flag1,_IncButtonPressed
		GOTO	ProcessStateRet
		BSF	Flag1,_IncButtonPressed

; check if stage number is the last one
		MOVLW	_NumberOfStages
		SUBWF	CurrentStage,w
		BTFSC	STATUS,Z
		GOTO	ProcessState03b		; finish

		CALL	IncStageValue
		CALL	ClearRT_Time

		GOTO	ProcessStateRet
; finished processing - all states has been processed
ProcessState03b:
		BCF	Flag1,_EnableTimeCount
		MOVLW	_ManualStopState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
ProcessState04:
		BTFSC	Flag1,_DecButtonPressed
		GOTO	ProcessStateRet
		BSF	Flag1,_DecButtonPressed

ProcessState04a:
		CALL	DecStageValue

		MOVF	CurrentStageValue,f
		BTFSS	STATUS,Z
		GOTO	ProcessState04b
; previous state has zero value - skip it
; check if the first one has been reached
		MOVF	CurrentStage,w
		SUBLW	.1
		BTFSS	STATUS,Z
		GOTO	ProcessState04a
ProcessState04b:
		CALL	ClearRT_Time

		GOTO	ProcessStateRet
		RETURN

;--------------------------------------------------------------------
PausedState:
		CALL	Bin2BCD_All_P

;--------------------------------------------------------------------
		CALL	LED_DisplayAll
		BSF	Flag1,_StageUpdated

		CALL	CheckStartButton
		BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
		GOTO	PausedState01

		CALL	CheckStopButton
		BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
		GOTO	PausedState02
		BCF	Flag,_StopButtonPressed
PausedStateRet:
		RETURN
;--------------------------------------------------------------------
PausedState01:
; 'START' button pressed
		BSF	Flag1,_EnableTimeCount
; change state 
		MOVLW	_ProcessState
		CALL	SetState
		GOTO	PausedStateRet

;--------------------------------------------------------------------
PausedState02:
; 'STOP' button pressed
; if 'STOP' button pressed second time then change state
		BTFSC	Flag,_StopButtonPressed
		GOTO	PausedStateRet

		BCF	Flag1,_EnableTimeCount

; change state 
		MOVLW	_ManualStopState
		CALL	SetState
		GOTO	PausedStateRet

;--------------------------------------------------------------------
AutoStopState:
		CALL	LED_DisplayAll

		CALL	CheckStartButton
		BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
		GOTO	AutoStopState01
		BCF	Flag,_StartButtonPressed

		CALL	CheckStopButton
		BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
		GOTO	AutoStopState02
		BCF	Flag,_StopButtonPressed

AutoStopStateRet:
		RETURN
;--------------------------------------------------------------------
AutoStopState01:
		BTFSC	Flag,_StartButtonPressed
		GOTO	AutoStopState01a
		BSF	Flag,_StartButtonPressed

		CALL SetInitialStage

		MOVF	StageTimeValues+0,w
		MOVWF	CurrentStageValue

		MOVLW	_ReadyState
		CALL	SetState
AutoStopState01a:
		GOTO	AutoStopStateRet

;--------------------------------------------------------------------
AutoStopState02:
		BTFSC	Flag,_StopButtonPressed
		GOTO	AutoStopState02a
		BSF	Flag,_StopButtonPressed

		CALL SetInitialStage

		MOVF	StageTimeValues+0,w
		MOVWF	CurrentStageValue


		MOVLW	_ReadyState
		CALL	SetState
AutoStopState02a:
		GOTO	AutoStopStateRet

;--------------------------------------------------------------------
ManualStopState:
		CALL SetInitialStage

		MOVF	StageTimeValues+0,w
		MOVWF	CurrentStageValue

		MOVLW	_ReadyState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
CriticalError:
		MOVWF	temp
CriticalError1:
		CLRWDT
		MOVLW	0x0E	;'E'
		CALL	LED_DisplayDigit
		CALL	SelectNone
		CALL	UpdateLedData
		CALL	Select1
; get error code
		MOVF	temp,w
		ANDLW	0x0F
		CALL	LED_DisplayDigit
		CALL	SelectNone
		CALL	UpdateLedData
		CALL	Select0
		GOTO	CriticalError1

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	PORTA
		MOVF	RAMportAtemp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	PORTB
		MOVF	RAMportBtemp,w
		RETURN

;--------------------------------------------------------------------
SelectNone:
#if COMMON_ANODE
		BCF	RAMportA,_Select0
		BCF	RAMportA,_Select1
#else
		BSF	RAMportA,_Select0
		BSF	RAMportA,_Select1
#endif
		GOTO	UpdatePortA

;--------------------------------------------------------------------
Select0:
#if COMMON_ANODE
		BSF	RAMportA,_Select0
#else
		BCF	RAMportA,_Select0
#endif
		GOTO	UpdatePortA
;--------------------------------------------------------------------
Select1:
#if COMMON_ANODE
		BSF	RAMportA,_Select1
#else
		BCF	RAMportA,_Select1
#endif
		GOTO	UpdatePortA

;--------------------------------------------------------------------
UpdateLedData:
#if COMMON_ANODE
		XORLW	0xFF
#endif
		MOVWF	RAMportB
		MOVWF	_LED_Data
		RETURN

;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
		call	Display_100
		return
Display_100
		incf	BCD_temp,f
		addlw	.156		; == -100
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
		addlw	.100
; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10:
		incf	BCD_temp,f
		addlw	.246		; == -10
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
		addlw	.10
		call	OutHighNibble		
		MOVWF	BCD_temp
		call	OutLowNibble		
		MOVF	BCD_Result,w
		return
OutHighNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		MOVWF	BCD_Result
		ADDLW	0	; clear carry
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		MOVF	temp,w
		RETURN
OutLowNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
		MOVWF	LED_Digit
;		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED1
		RETURN	

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		CALL	LED2
		RETURN
LED2:
		MOVWF	PCL			; load computed offset in PCL
LED_Table1:
		RETLW	B'00111111'		; 0	00
		RETLW	B'00000110'		; 1	01
		RETLW	B'01011011'		; 2	02
		RETLW	B'01001111'		; 3	03
		RETLW	B'01100110'		; 4	04
		RETLW	B'01101101'		; 5	05
		RETLW	B'01111101'		; 6	06
		RETLW	B'00100111'		; 7	07
		RETLW	B'01111111'		; 8	08
		RETLW	B'01101111'		; 9	09
		RETLW	B'01110111'		; A	0A
		RETLW	B'01111100'		; b	0B
		RETLW	B'00111001'		; c	0C
		RETLW	B'01011110'		; d	0D
		RETLW	B'01111001'		; e	0E
		RETLW	B'01110001'		; f	0F
		RETLW	B'00000000'		; ' '	10
		RETLW	B'01000000'		; '-'	11
		RETLW	B'01100011'		; 'o' (upper)	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'
_U_Sign		EQU	13h			; 'U'


;---------------------------------------------------------

		END

