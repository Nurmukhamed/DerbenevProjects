; Date: 18-June-2002 Rev.A
;
;------------------- Project '' -------------------

; Status: OK
;

#define	CLOCK_Freq	(D'20000000'/4)	; OSC/4
#define COMMON_ANODE	1
#define COUNTDOWN	1
#define DEBUG		1

			TITLE	"Project"

			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"


			ORG	0000h


			GOTO	Start		; 0000
			NOP			; 0002
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	DisableOutSignal
			CALL	Init

			BCF	Flag,_ProgrammingMode
; check if both buttons pressed to enable programming mode
			CALL	HW_ButtonCheck
			ANDLW	(1<<_SelectButton)|(1<<_CorrectionButton)
			SUBLW	(1<<_SelectButton)|(1<<_CorrectionButton)
			BTFSC	STATUS,Z
			BSF	Flag,_ProgrammingMode

			BTFSC	Flag,_ProgrammingMode
			CALL	ShowProgrammingMode
			BTFSS	Flag,_ProgrammingMode
			CALL	ShowNormalMode

#if 0
; TEST
;	movlw	0xA3
;	CALL	CriticalError
test02:
		MOVF	RT_Second,w
		CALL	Bin2BCD_All
		CALL	LED_DisplayAll
		GOTO	test02
#endif
; set initial state
			BTFSC	Flag,_ProgrammingMode
			MOVLW	_P_Init
			BTFSS	Flag,_ProgrammingMode
			MOVLW	_Init

			CALL	SetState

;--------------------------------------------------------------------
Begin:
			CLRWDT
			CALL	Branch	
			GOTO	Begin

;--------------------------------------------------------------------
ShowProgrammingMode:
; reset LED flash flags

; set LED data to 'PPPP'
			MOVLW	_P_Sign
			CALL	FillAll
			CALL	Display500ms
			CALL	Display500ms
			RETURN
;--------------------------------------------------------------------
ShowNormalMode:
; reset LED flash flags

; set LED data to '----'
			MOVLW	_MinusSign
			CALL	FillAll
			CALL	Display500ms
			RETURN

;--------------------------------------------------------------------
;--------------- Branch - go to specified state ---------------------
Branch:
			MOVLW	_MaxNumberOfStates+1	;number of states
			SUBWF	State,w			;W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

	 		MOVLW	LOW Branch_Table1	;
			ADDWF	Offset,f		;
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	0x01
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
BranchError:
			MOVLW	_BranchError
			GOTO	CriticalError
Branch_Table1:

_Init			EQU	D'0'
			GOTO	InitState
_WaitStart		EQU	D'1'
			GOTO	WaitStartState
_ProcessPause		EQU	D'2'
			GOTO	ProcessPauseState
_ProcessActive		EQU	D'3'
			GOTO	ProcessActiveState
_AutoStopped		EQU	D'4'
			GOTO	AutoStoppedState
_Stopped		EQU	D'5'
			GOTO	StoppedState
_P_Init			EQU	D'6'
			GOTO	P_InitState
_P_Pause		EQU	D'7'
			GOTO	P_PauseState
_P_Active		EQU	D'8'
			GOTO	P_ActiveState
_P_Cycle		EQU	D'9'
			GOTO	P_CycleState
_P_EE_Write		EQU	D'10'
			GOTO	P_EE_WriteState
_MaxNumberOfStates	EQU	D'11'

;--------------------------------------------------------------------
; Set the state specified in W register
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
P_InitState:
; initialize variables for buttons checking routines
			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
;			MOVWF	SensorButtonStage
			MOVWF	SelectButtonStage
			MOVWF	CorrectionButtonStage

;			CALL	ClearSensorButtonCounter
			CALL	ClearSelectButtonCounter
			CALL	ClearCorrectionButtonCounter

; read current parameters
			CALL	ReadNVRAM

			BCF	Flag1,_EnableTimeCount
			BCF	Flag1,_ShowTicking
			CALL	EnableInterrupts
; prepare screen
			CALL	SetScreenP

			BCF	Flag1,_StageNumberFlash
			BSF	Flag1,_StageValueFlash

			CALL	SetWaitChangeTimeout
			CALL	ClearElapsedTime
			BCF	Flags,_SelectButtonPressed
			BCF	Flags,_CorrectionButtonPressed
; turn output off
			CALL	DisableOutSignal
; change state
			MOVLW	_P_Pause
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
P_PauseState:
; prepare screen
			MOVF	PauseValue,w
			CALL	Bin2BCD
			MOVWF	CurrentValueDecimal
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			SWAPF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1
; update screen
			CALL	LED_DisplayAll

			CALL	CheckSelectButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	P_PauseState02		; pressed
			BCF	Flags,_SelectButtonPressed

			CALL	CheckCorrectionButton
			BTFSC	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	P_PauseState03		; pressed
			BCF	Flags,_CorrectionButtonPressed
; not pressed
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		;
			GOTO	P_PauseStateRet
; if timeout
			MOVLW	_P_EE_Write
			CALL	SetState
P_PauseStateRet:
			RETURN
;--------------------------------------------------------------------
P_PauseState02:
			CALL	ClearElapsedTime
			BTFSC	Flags,_SelectButtonPressed
			GOTO	P_PauseState02a
			BSF	Flags,_SelectButtonPressed
; prepare screen
			CALL	SetScreenA
; change state
			MOVLW	_P_Active
			CALL	SetState
P_PauseState02a:
			GOTO	P_PauseStateRet

;--------------------------------------------------------------------
P_PauseState03:
			CALL	ClearElapsedTime
; check for long press
			BTFSS	CorrectionButtonFlags,_ButtonTimeout
			GOTO	P_PauseState03b
; handle long press
			BCF	CorrectionButtonFlags,_ButtonTimeout
			CALL	ClearCorrectionButtonCounter
			GOTO	P_PauseState03c
P_PauseState03b:
			BTFSC	Flags,_CorrectionButtonPressed
			GOTO	P_PauseState03a
			BSF	Flags,_CorrectionButtonPressed
P_PauseState03c:
			CALL	IncPauseValue
; if inc/dec setting then update display info
;			BSF	Flag1,_StageUpdated
P_PauseState03a:
			GOTO	P_PauseStateRet

;--------------------------------------------------------------------
IncPauseValue:
			MOVF	PauseValue,w
			MOVWF	temp

			INCF	temp,f
			MOVLW	_MaxPauseValue+1
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	IncPauseValueRet
			MOVLW	_MinPauseValue			; reset to 00 in overflow
			MOVWF	temp
; overflow
IncPauseValueRet:
			MOVF	temp,w
			MOVWF	PauseValue
			RETURN

;--------------------------------------------------------------------
P_ActiveState:
; prepare screen
			MOVF	ActiveValue,w
			CALL	Bin2BCD
			MOVWF	CurrentValueDecimal
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			SWAPF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1
; update screen
			CALL	LED_DisplayAll

			CALL	CheckSelectButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	P_ActiveState02		; pressed
			BCF	Flags,_SelectButtonPressed

			CALL	CheckCorrectionButton
			BTFSC	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	P_ActiveState03		; pressed
			BCF	Flags,_CorrectionButtonPressed
; not pressed
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		;
			GOTO	P_ActiveStateRet
; if timeout
			MOVLW	_P_EE_Write
			CALL	SetState
P_ActiveStateRet:
			RETURN
;--------------------------------------------------------------------
P_ActiveState02:
			CALL	ClearElapsedTime
			BTFSC	Flags,_SelectButtonPressed
			GOTO	P_ActiveState02a
			BSF	Flags,_SelectButtonPressed
; prepare screen
			CALL	SetScreenC
; change state
			MOVLW	_P_Cycle
			CALL	SetState
P_ActiveState02a:
			GOTO	P_ActiveStateRet
;--------------------------------------------------------------------
P_ActiveState03:
			CALL	ClearElapsedTime
; check for long press
			BTFSS	CorrectionButtonFlags,_ButtonTimeout
			GOTO	P_ActiveState03b
; handle long press
			BCF	CorrectionButtonFlags,_ButtonTimeout
			CALL	ClearCorrectionButtonCounter
			GOTO	P_ActiveState03c
P_ActiveState03b:
			BTFSC	Flags,_CorrectionButtonPressed
			GOTO	P_ActiveState03a
			BSF	Flags,_CorrectionButtonPressed
P_ActiveState03c:
			CALL	IncActiveValue
; if inc/dec setting then update display info
;			BSF	Flag1,_StageUpdated
P_ActiveState03a:
			GOTO	P_ActiveStateRet

;--------------------------------------------------------------------
IncActiveValue:
			MOVF	ActiveValue,w
			MOVWF	temp

			INCF	temp,f
			MOVLW	_MaxActiveValue+1
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	IncActiveValueRet
			MOVLW	_MinActiveValue		; if overflow
			MOVWF	temp
; overflow
IncActiveValueRet:
			MOVF	temp,w
			MOVWF	ActiveValue
			RETURN

;--------------------------------------------------------------------
SetScreenA:
			MOVLW	0x0A	; 'A'
			GOTO	SetScreenP1
;--------------------------------------------------------------------
P_CycleState:
; prepare screen
			MOVF	CycleValue,w
			CALL	Bin2BCD
			MOVWF	CurrentValueDecimal
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			SWAPF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1
; update screen
			CALL	LED_DisplayAll

			CALL	CheckSelectButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	P_CycleState02		; pressed
			BCF	Flags,_SelectButtonPressed

			CALL	CheckCorrectionButton
			BTFSC	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	P_CycleState03		; pressed
			BCF	Flags,_CorrectionButtonPressed
; not pressed
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		;
			GOTO	P_CycleStateRet
; if timeout
			MOVLW	_P_EE_Write
			CALL	SetState
P_CycleStateRet:
			RETURN
;--------------------------------------------------------------------
P_CycleState02:
			CALL	ClearElapsedTime
			BTFSC	Flags,_SelectButtonPressed
			GOTO	P_CycleState02a
			BSF	Flags,_SelectButtonPressed
; prepare screen
			CALL	SetScreenP
; change state
			MOVLW	_P_Pause
			CALL	SetState
P_CycleState02a:
			GOTO	P_CycleStateRet
;--------------------------------------------------------------------
P_CycleState03:
			CALL	ClearElapsedTime
; check for long press
			BTFSS	CorrectionButtonFlags,_ButtonTimeout
			GOTO	P_CycleState03b
; handle long press
			BCF	CorrectionButtonFlags,_ButtonTimeout
			CALL	ClearCorrectionButtonCounter
			GOTO	P_CycleState03c
P_CycleState03b:
			BTFSC	Flags,_CorrectionButtonPressed
			GOTO	P_CycleState03a
			BSF	Flags,_CorrectionButtonPressed
P_CycleState03c:
			CALL	IncCycleValue
; if inc/dec setting then update display info
;			BSF	Flag1,_StageUpdated
P_CycleState03a:
			GOTO	P_CycleStateRet

;--------------------------------------------------------------------
IncCycleValue:
			MOVF	CycleValue,w
			MOVWF	temp

			INCF	temp,f
			MOVLW	_MaxCycleValue+1
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	IncCycleValueRet
			MOVLW	_MinCycleValue			; if overflow
			MOVWF	temp
; overflow
IncCycleValueRet:
			MOVF	temp,w
			MOVWF	CycleValue
			RETURN

;--------------------------------------------------------------------
SetScreenC:
			MOVLW	0x0C	; 'C'
			GOTO	SetScreenP1
;--------------------------------------------------------------------
SetScreenP:
; prepare screen
			MOVLW	_P_Sign
SetScreenP1:
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit2
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit3
			RETURN

;--------------------------------------------------------------------
P_EE_WriteState:
			BCF	Flag,_ProgrammingMode
			BCF	Flag1,_EnableTimeCount
			BCF	Flag1,_StageNumberFlash
			BCF	Flag1,_StageValueFlash
; set screen to 'nnnn'
			MOVLW	_n_Sign
			CALL	FillAll
			CALL	Display500ms
			CALL	Display500ms

			MOVLW	_SpaceSign
			CALL	FillAll
			CALL	Display500ms
; write active configuration
			CALL	WriteCurrentConfigToEE
; change state
			MOVLW	_Init
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
InitState:
; turn output off
			CALL	DisableOutSignal
; initialize variables for buttons checking routines

			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
			MOVWF	SensorButtonStage

			CALL	ClearSensorButtonCounter
; read current parameters
			CALL	ReadNVRAM
; change state
			MOVLW	_WaitStart
			CALL	SetState
			RETURN
;--------------------------------------------------------------------
WaitStartState:
			CALL	LED_DisplayAll			

			CALL	CheckSensorButton
			BTFSC	SensorButtonFlags,_ButtonCurrentlyPressed
			GOTO	WaitStartState03		; pressed
;			BCF	Flags,_SensorButtonPressed
			GOTO	WaitStartStateRet
WaitStartState03:
; initialize variables
			CLRF	CycleCounter

			BCF	Flag1,_StageNumberFlash
			BCF	Flag1,_StageValueFlash

			CALL	ClearRT_Time
			BSF	Flag1,_EnableTimeCount
			BSF	Flag1,_ShowTicking

			MOVF	PauseValue,w
			MOVWF	CurrentValue

			CALL	SetScreenP
; change state
			MOVLW	_ProcessPause
			CALL	SetState

WaitStartStateRet:
			RETURN
;--------------------------------------------------------------------
ProcessPauseState:
			CALL	CheckSensorButton
			BTFSS	SensorButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProcessPauseState01		; not pressed

			CALL	Bin2BCD_All_P
			CALL	LED_DisplayAll
; Check if timeout occured
#if DEBUG
			INCF	RT_Second,w
#else
			INCF	RT_Minute,w
#endif
			SUBWF	CurrentValue,w
			BTFSC	STATUS,C
			GOTO	ProcessPauseStateRet
; current time >=selected

			CALL	ClearRT_Time
			MOVF	ActiveValue,w
			MOVWF	CurrentValue
; turn output on
			CALL	EnableOutSignal
; change state
			CALL	SetScreenA
			MOVLW	_ProcessActive
			CALL	SetState
			GOTO	ProcessPauseStateRet
; Sensor deactivated - switch to Stopped State
ProcessPauseState01:
; turn output off
			CALL	DisableOutSignal

			BCF	Flag1,_EnableTimeCount
			BCF	Flag1,_ShowTicking

			MOVLW	_Stopped
			CALL	SetState
ProcessPauseStateRet:
			RETURN

;--------------------------------------------------------------------
ProcessActiveState:
			CALL	CheckSensorButton
			BTFSS	SensorButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProcessPauseState01		; not pressed

			CALL	Bin2BCD_All_P
			CALL	LED_DisplayAll
; Check if timeout occured
#if DEBUG
			INCF	RT_Second,w
#else
			INCF	RT_Minute,w
#endif
			SUBWF	CurrentValue,w
			BTFSC	STATUS,C
			GOTO	ProcessActiveStateRet
; current time >=selected
; update counter
			INCF	CycleCounter,f
			MOVF	CycleValue,w
			SUBWF	CycleCounter,w
			BTFSC	STATUS,C
			GOTO	ProcessActiveState02	; done all cycles

			CALL	ClearRT_Time
			MOVF	PauseValue,w
			MOVWF	CurrentValue
; turn output off
			CALL	DisableOutSignal
; change state
			CALL	SetScreenP
			MOVLW	_ProcessPause
			CALL	SetState
ProcessActiveStateRet:
			RETURN
ProcessActiveState02:
			CALL	DisableOutSignal

			BCF	Flag1,_EnableTimeCount
			BCF	Flag1,_ShowTicking

			BSF	Flag1,_StageNumberFlash
			BSF	Flag1,_StageValueFlash

; set screen to 'xxFF'
			MOVLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			MOVWF	DisplayDigit1

			MOVLW	_AutoStopped
			CALL	SetState
			GOTO	ProcessActiveStateRet

;--------------------------------------------------------------------
StoppedState:
			CALL	CheckSensorButton
			BTFSC	SensorButtonFlags,_ButtonCurrentlyPressed
			GOTO	StoppedState01		; pressed

			CALL	LED_DisplayAll
			GOTO	StoppedStateRet
; change state to ProcessPause
StoppedState01:
			GOTO	WaitStartState03
StoppedStateRet:
			RETURN

;--------------------------------------------------------------------
AutoStoppedState:
			CALL	CheckSensorButton
			BTFSS	SensorButtonFlags,_ButtonCurrentlyPressed
			GOTO	AutoStoppedState01		; pressed

			CALL	LED_DisplayAll
			GOTO	AutoStoppedStateRet
; change state to ProcessPause
AutoStoppedState01:
			GOTO	WaitStartState03
AutoStoppedStateRet:
			RETURN

;--------------------------------------------------------------------
Display500ms:
			CALL	SetLED_DisplayTimeout
			CALL	ClearElapsedTime
Display500ms01:
			CALL	LED_DisplayAll
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		;
			GOTO	Display500ms01
; if timeout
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
; set LED data to '----' (initial value)
			MOVLW	_MinusSign
			CALL	FillAll

; disable time counter
			BCF	Flag1,_EnableTimeCount
			BCF	Flag1,_ShowTicking

			CALL	SetInterruptValues

			CALL	ClearRT_Time
			CALL	EnableInterrupts

			RETURN

;--------------------------------------------------------------------
ClearSensorButtonCounter:
			CLRF	SensorButtonCounterH
			CLRF	SensorButtonCounterL
			RETURN
;--------------------------------------------------------------------
ClearSelectButtonCounter:
			CLRF	SelectButtonCounterH
			CLRF	SelectButtonCounterL
			RETURN
;--------------------------------------------------------------------
ClearCorrectionButtonCounter:
			CLRF	CorrectionButtonCounterH
			CLRF	CorrectionButtonCounterL
			RETURN

;--------------------------------------------------------------------
EnableOutSignal:
			BSF	RAMportA,_OutSignal
			GOTO	UpdatePortA

;--------------------------------------------------------------------
DisableOutSignal:
			BCF	RAMportA,_OutSignal
			GOTO	UpdatePortA

;--------------------------------------------------------------------
HW_ButtonCheck:
; turn off LEDs
			MOVLW	(1<<_NotEnableSelect)
			IORWF	RAMportA,w
			MOVWF	PORTA
; Reprogram port A for Input
			BSF	STATUS,RP0
			MOVLW	_Init_A2
			MOVWF	PORTA	; TRISA		; Set data direction
			BCF	STATUS,RP0

; small delay - the higher pull-up resistor & clock frequency - the longer delay needed
			GOTO	$+1
			GOTO	$+1

; check port state (buttons)
			MOVF	PORTA,w
			MOVWF	temp

; Reprogram port A for Output
			BSF	STATUS,RP0
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		; Set data direction
			BCF	STATUS,RP0

; restore port states
			MOVF	RAMportA,w
			MOVWF	PORTA

			MOVF	temp,w
			XORLW	0xFF
; 1 if a button is pressed
			RETURN

;--------------------------------------------------------------------
FillAll:
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			MOVWF	DisplayDigit1
			MOVWF	DisplayDigit2
			MOVWF	DisplayDigit3
			RETURN
;--------------------------------------------------------------------
#if 1
Bin2BCD_All:
			MOVWF	temp
			SUBLW	D'99'	; maximum allowable value
			BTFSS	STATUS,C
			GOTO	Bin2BCD_All00
			MOVLW	_BCD_OutOfRange
			GOTO	CriticalError
Bin2BCD_All00:
			MOVF	temp,w
			CALL	Bin2BCD
			MOVWF	CurrentValueDecimal
Bin2BCD_All01:
			MOVF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0
			SWAPF	CurrentValueDecimal,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1

			MOVF	CycleCounter,w
			ANDLW	0Fh
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit3

			RETURN
#endif
;--------------------------------------------------------------------
Bin2BCD_All_P:
; count up to timer value
#if COUNTDOWN
#if DEBUG
		MOVF	RT_Second,w
#else
		MOVF	RT_Minute,w
#endif
 		SUBWF	CurrentValue,w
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
; in: DisplayDigit0, DisplayDigit1, DisplayDigit2, DisplayDigit3
LED_DisplayAll:
		MOVF	LED_DigitsCounter,w
		SUBLW	0x03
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
		GOTO	LED_Display02
		GOTO	LED_Display03

LED_Display00:
; Check flash flag
		BTFSS	Flag1,_StageValueFlash
		GOTO	LED_DisplayAll_R0

		BTFSC	Flag,_HalfSecond
		GOTO	LED_DisplayAll_R0z
LED_DisplayAll_R0:
		CALL	SelectNone
; check if ProcessState then flash segment H
;;		MOVLW	_ProcessState
;;		SUBWF	State,w
;;		BTFSS	STATUS,Z
;;		GOTO	LED_DisplayAll_R0x
	BTFSS	Flag1,_ShowTicking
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
LED_DisplayAll_R0z:
		CALL	SelectNone
		CLRW
		GOTO	LED_DisplayAll_R0a
LED_Display01:
; Check flash flag
		BTFSS	Flag1,_StageValueFlash
		GOTO	LED_DisplayAll_R1

		BTFSC	Flag,_HalfSecond
		GOTO	LED_DisplayAll_R1z
LED_DisplayAll_R1:
		CALL	SelectNone
		MOVF	DisplayDigit1,w
LED_DisplayAll_R1a:
		CALL	UpdateLedData
		CALL	Select1
		GOTO	LED_DisplayAllRet
LED_DisplayAll_R1z:
		CALL	SelectNone
		CLRW
		GOTO	LED_DisplayAll_R1a

LED_Display02:
; Check flash flag
		BTFSS	Flag1,_StageNumberFlash
		GOTO	LED_DisplayAll_R2

		BTFSC	Flag,_HalfSecond
		GOTO	LED_DisplayAll_R2z
LED_DisplayAll_R2:

		CALL	SelectNone
		MOVF	DisplayDigit2,w
LED_DisplayAll_R2a:
		CALL	UpdateLedData
		CALL	Select2
		GOTO	LED_DisplayAllRet
LED_DisplayAll_R2z:
		CALL	SelectNone
		CLRW
		GOTO	LED_DisplayAll_R2a

LED_Display03:
; Check flash flag
		BTFSS	Flag1,_StageNumberFlash
		GOTO	LED_DisplayAll_R3

		BTFSC	Flag,_HalfSecond
		GOTO	LED_DisplayAll_R3z
LED_DisplayAll_R3:
		CALL	SelectNone
		MOVF	DisplayDigit3,w
LED_DisplayAll_R3a:
		CALL	UpdateLedData
		CALL	Select3
		GOTO	LED_DisplayAllRet
LED_DisplayAll_R3z:
		CALL	SelectNone
		CLRW
		GOTO	LED_DisplayAll_R3a

LED_DisplayAllRet:
		INCF	LED_DigitsCounter,f
		MOVF	LED_DigitsCounter,w
		SUBLW	0x03
		BTFSS	STATUS,C
		CLRF	LED_DigitsCounter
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

; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		;Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for PORTB
			BCF	STATUS,RP0
; initialize variables
			CLRF	RT_Counter0
			CLRF	RT_Counter1
			CLRF	RT_Second
			CLRF	RT_Minute
			BCF	Flag1,_EnableTimeCount

			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode

			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit3

			MOVLW	_r_Sign
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit2

			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit1

			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	DisplayDigit0

		BCF	Flag1,_EnableTimeCount
		BCF	Flag1,_ShowTicking
		CALL	DisableInterrupts
			BCF	Flag1,_StageNumberFlash
			BCF	Flag1,_StageValueFlash
CriticalError01:
			CALL	LED_DisplayAll			
			GOTO	CriticalError01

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
		BSF	RAMportA,_NotEnableSelect
		GOTO	UpdatePortA
;--------------------------------------------------------------------
Select0:
		BCF	RAMportA,_Select0
		BCF	RAMportA,_Select1
		BCF	RAMportA,_NotEnableSelect
		GOTO	UpdatePortA
;--------------------------------------------------------------------
Select1:
		BSF	RAMportA,_Select0
		BCF	RAMportA,_Select1
		BCF	RAMportA,_NotEnableSelect
		GOTO	UpdatePortA

;--------------------------------------------------------------------
Select2:
		BCF	RAMportA,_Select0
		BSF	RAMportA,_Select1
		BCF	RAMportA,_NotEnableSelect
		GOTO	UpdatePortA

;--------------------------------------------------------------------
Select3:
		BSF	RAMportA,_Select0
		BSF	RAMportA,_Select1
		BCF	RAMportA,_NotEnableSelect
		GOTO	UpdatePortA

;--------------------------------------------------------------------
UpdateLedData:
#if COMMON_ANODE
		XORLW	0xFF
#endif
		MOVWF	RAMportB
		MOVWF	PORTB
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
			RETLW	B'01010100'		; 'n' (lower)	13
			RETLW	B'01110011'		; 'P'		14
			RETLW	B'01010000'		; 'r'		15
			RETLW	B'01110110'		; 'H'		16
			RETLW	B'00111110'		; 'U'	17 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_o_Sign			EQU	12h			; 'o'
_n_Sign			EQU	13h			; 'n'
_P_Sign			EQU	14h			; 'U'
_r_Sign			EQU	15h			; 'o'
_H_Sign			EQU	16h			; 'H'
_U_Sign			EQU	17h			; 'U'

;--------------------------------------------------------------------
_LED_DisplayTimeout	EQU	D'60000'		;
SetLED_DisplayTimeout:
			MOVLW	D'00'
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_DisplayTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_DisplayTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_WaitChangeTimeout	EQU	0xBF20		; about 15 sec
SetWaitChangeTimeout:
			MOVLW	D'2'
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitChangeTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitChangeTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+1
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+1
TE_ExitG:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
TE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN
;--------------------------------------------------------------------
#if  1 ; EEPROM
;--------------------------------------------------------------------
ReadNVRAM:
			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	EE_Address
			CLRF	Checksum
; check for signature
			CALL	EE_Read
			SUBLW	0x55
			BTFSS	STATUS,Z
			GOTO	ChecksumError
ReadNVRAM_01:
			CALL	EE_Read
			MOVF	EE_Data,w
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
			INCF	EE_Address,f
			MOVLW	_EE_BufferLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	ReadNVRAM_01
; verify checksum
			MOVF	Checksum,f
			BTFSS	STATUS,Z
			GOTO	ChecksumError
			CALL	GetCurrentConfigFromEE_Buffer
			RETURN
ChecksumError:
; reinitialize EEPROM with default settings
; prepare buffer
			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	Checksum
; set signature
			MOVLW	0x55
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set default pause time
			MOVLW	_DefaultPauseValue
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set default active time
			MOVLW	_DefaultActiveValue
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set default cycle counter value
			MOVLW	_DefaultCycleValue
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set checksum
			MOVF	Checksum,w
			MOVWF	INDF
			CALL	WriteNVRAM
			CALL	GetCurrentConfigFromEE_Buffer
			RETURN

;--------------------------------------------------------------------
GetCurrentConfigFromEE_Buffer:
; get current config from EE_Buffer
			MOVLW	EE_Buffer+1
			MOVWF	FSR
; get pause time
			MOVF	INDF,w
			MOVWF	PauseValue
			INCF	FSR,f
; get active time
			MOVF	INDF,w
			MOVWF	ActiveValue
			INCF	FSR,f
; get cycle value
			MOVF	INDF,w
			MOVWF	CycleValue
			INCF	FSR,f
			RETURN

;--------------------------------------------------------------------
WriteCurrentConfigToEE:
; prepare buffer
			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	Checksum
; set signature
			MOVLW	0x55
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set pause time
			MOVF	PauseValue,w
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set active time
			MOVF	ActiveValue,w
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set cycle counter
			MOVF	CycleValue,w
			MOVWF	INDF
			XORWF	Checksum,f
			INCF	FSR,f
; set checksum
			MOVF	Checksum,w
			MOVWF	INDF

			GOTO	WriteNVRAM

;--------------------------------------------------------------------
WriteNVRAM:
			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	EE_Address
WriteNVRAM_01:
			MOVF	INDF,w
			MOVWF	EE_Data
			CALL	EE_Write
; verify written data
			CALL	EE_Read
			MOVF	EE_Data,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	WriteNVRAM_Error

			INCF	FSR,f
			INCF	EE_Address,f
			MOVLW	EE_Buffer+_EE_BufferLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	WriteNVRAM_01

			GOTO	WriteNVRAM_Ret
WriteNVRAM_Error:
			MOVLW	_EE_WriteError
			GOTO	CriticalError
WriteNVRAM_Ret:
			RETURN

;--------------------------------------------------------------------
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			MOVF	EE_Data,w
			BSF	STATUS,RP0
			MOVWF	EEDATA
			BCF	STATUS,RP0
; write procedure
			BSF	STATUS,RP0
			BSF	EECON1,WREN
;			BCF	INTCON,GIE
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
			BCF	STATUS,RP0	; set bank 0

;			BSF	INTCON,GIE
; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSS	PIR1,EEIF
			GOTO	EE_WriteW
; clear flag
			BCF	PIR1,EEIF
			RETURN

;--------------------------------------------------------------------
EE_Read:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			BSF	STATUS,RP0
			BSF	EECON1,RD
			NOP
			MOVF	EEDATA,w
			BCF	STATUS,RP0
			MOVWF	EE_Data
			RETURN
#endif	; EEPROM

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0030	; prevent false detection
_LongPressCount		SET	D'6000'

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

#if 1
;--------------------------------------------------------------------
CheckSelectButton:
		MOVLW	SelectButtonStage
		CALL	Preprocess
		MOVLW	1<<_SelectButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	SelectButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckCorrectionButton:
		MOVLW	CorrectionButtonStage
		CALL	Preprocess
		MOVLW	1<<_CorrectionButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	CorrectionButtonStage
		GOTO	Postprocess

;--------------------------------------------------------------------
CheckSensorButton:
		MOVLW	SensorButtonStage
		CALL	Preprocess
		MOVLW	1<<_SensorButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	SensorButtonStage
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
#if 1
		MOVLW	_ButtonProcError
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
		CALL	ModeButtonCount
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
		CALL	ModeButtonCount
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
		CALL	ModeButtonCount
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
ModeButtonCount:
		INCFSZ	ButtonCounterL,f
		GOTO	ModeButtonCountRet
		INCF	ButtonCounterH,f
ModeButtonCountRet:
		RETURN
#endif

;--------------------------------------------------------------------

			END

