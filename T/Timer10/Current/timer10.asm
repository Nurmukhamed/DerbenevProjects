; Date: 2010-0802 Rev. A
;
;------------------- Project '10-stage timer' -------------------

; Status: some errors corrected - not \checked
; Only common cathode LED tested
; F=6.4 MHz
;

#define	CLOCK_Freq	(D'6400000'/4)	; OSC/4

#define PIC16F628A	1

#define COMMON_ANODE	1
#define DEBUG		0
#define COUNTDOWN	1

		TITLE	"Project"

		LIST P=16F628A

#include <p16f628a.inc>        ; processor specific variable definitions
        __CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_ON & _LVP_OFF

#include	"Ram.asm"
#include	"Pins.asm"
#include	"Const.asm"


		ORG	0000h


		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

#include "ee628a.asm"

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		CALL	IntEE_Init
		CALL	PowerupDelay
		CALL	DisableInterrupts
		CALL	VerifyEE_Data
#if 0
; TESTING ONLY
	MOVLW	0x00
	MOVWF	EE_Address
	MOVLW	0xA1
	MOVWF	EE_Data
	CALL	IntEE_Write
	MOVLW	0x01
	MOVWF	EE_Address
	MOVLW	0xB2
	MOVWF	EE_Data
	CALL	IntEE_Write

	MOVLW	0x00
	MOVWF	EE_Address
	CALL	IntEE_Read
Loop:
	CLRWDT
	GOTO	Loop
#endif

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
ClearLatch:
		CLRW
;--------------------------------------------------------------------
; update external register to display current state on LEDs
UpdateLatch:
		MOVWF	temp

		BCF	RAMportA,_SelectLatch
		CALL	UpdatePortA

;#if COMMON_ANODE
;		MOVLW	((1<<_SelectLatch)^0xFF)&(((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF)
;#else
		MOVLW	((1<<_SelectLatch)^0xFF)&((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))
;#endif
		MOVWF	PORTA	; deselect all LEDs

#if !DEBUG
		MOVF	temp,w
		SUBLW	_NumberOfStages
		BTFSC	STATUS,C
		GOTO	UpdateLatch1
		MOVLW	0xE0		; 'E0' error code
		GOTO	CriticalError
UpdateLatch1:
#endif

		MOVF	temp,w
		MOVWF	PORTB
		
		BSF	RAMportA,_SelectLatch
		CALL	UpdatePortA
		BCF	RAMportA,_SelectLatch
		CALL	UpdatePortA

; restore port states
		MOVF	RAMportB,w
		MOVWF	PORTB

		MOVF	RAMportA,w
		MOVWF	PORTA
		RETURN		

;--------------------------------------------------------------------
CheckSetButton:
		MOVLW	SetButtonStage
		CALL	Preprocess
		MOVLW	1<<_SetButton
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	SetButtonStage
		GOTO	Postprocess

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
#if 1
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
;#if COMMON_ANODE
;		MOVLW	((1<<_SelectLatch)^0xFF)&(((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF)
;#else
		MOVLW	((1<<_SelectLatch)^0xFF)&((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))
;#endif
		MOVWF	PORTA	; deselect all LEDs
; Reprogram port B for Input
		BSF	STATUS,RP0
		MOVLW	_Init_B2
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0

; small delay - the higher pull-up resistor & clock frequency - the longer delay needed
		GOTO	$+1
		GOTO	$+1
; check port state (buttons)
		MOVF	PORTB,w
		MOVWF	temp

; Reprogram port B for Output
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	PORTB	; TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0

; restore port states
		MOVF	RAMportB,w
		MOVWF	PORTB

		MOVF	RAMportA,w
		MOVWF	PORTA

		MOVF	temp,w
;#if COMMON_ANODE
		XORLW	0xFF
;#endif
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
_SetStageNumberState	EQU	.2
			GOTO	SetStageNumberState
_SetStageValueState	EQU	.3
			GOTO	SetStageValueState
_ReadyState		EQU	.4
			GOTO	ReadyState
_ProcessState		EQU	.5
			GOTO	ProcessState
_PausedState		EQU	.6
			GOTO	PausedState
_AutoStopState		EQU	.7
			GOTO	AutoStopState
_ManualStopState	EQU	.8
			GOTO	ManualStopState
_MaxNumberOfStates	EQU	.9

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
#if PIC16F628A
                                CLRF    PORTA
; turn off comparators
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON
#endif
; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0
; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
                        MOVLW   _Init_A1
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                        MOVLW   _Init_B1
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        BCF     STATUS,RP0

                        CLRF    PORTA           ;
                        CLRF    PORTB           ;
                        CLRF    RAMportA
                        CLRF    RAMportB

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
; clear output register
			CALL	ClearLatch

; set initial stage
			CALL	SetInitialStage
; get initial stage value
			CALL	CalculateRamLoc
			CALL	ReadEE_Value
			MOVWF	CurrentStageValue

			CALL	ClearFlashFlags

			CALL	SetInterruptValues
			CALL	EnableInterrupts

; initialize variables for buttons checking routines

			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
			MOVWF	SetButtonStage
			MOVWF	IncButtonStage
			MOVWF	DecButtonStage
			MOVWF	StartButtonStage
			MOVWF	StopButtonStage

			CALL	ClearIncButtonCounter
			CALL	ClearDecButtonCounter
;			CALL	ClearSetButtonCounter

; set LED data to '----' (initial value)
			MOVLW	_MinusSign
			CALL	FillAll

			MOVLW	_BeginState
			CALL	SetState
; for testing only
#if 0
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
			MOVWF	DisplayDigit2
			MOVWF	DisplayDigit3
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
			MOVLW	_ReadyState
			CALL	SetState

; necessary for SetStageNumberState
			BCF	Flag1,_IncButtonPressed
			BCF	Flag1,_DecButtonPressed
			BCF	Flag1,_SelButtonPressed
			BCF	Flag,_StopButtonPressed

			BCF	Flag1,_StageNumberFlash
			BCF	Flag1,_StageValueFlash
			BSF	Flag1,_StageUpdated

			RETURN
#if 0
			CALL	LED_DisplayAll

			CALL	CheckSetButton

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	BeginStateRet

; ExitBeginState:
; 'SET' button pressed
; change state 
			MOVLW	_SetStageNumberState
			CALL	SetState

; necessary for SetStageNumberState
			BCF	Flag1,_IncButtonPressed
			BCF	Flag1,_DecButtonPressed
			BCF	Flag1,_SelButtonPressed
			BCF	Flag,_StopButtonPressed

			BSF	Flag1,_StageNumberFlash
			BCF	Flag1,_StageValueFlash
			BSF	Flag1,_StageUpdated
BeginStateRet:
			RETURN
#endif
;--------------------------------------------------------------------
Bin2BCD_All:
		BTFSS	Flag1,_StageUpdated
		GOTO	Bin2BCD_All01

; calculate memory location for time setting of current state
		CALL	CalculateRamLoc
		CALL	ReadEE_Value

		CALL	Bin2BCD
		MOVWF	CurrentValueDecimal

		MOVF	CurrentStage,w
		CALL	Bin2BCD
		MOVWF	CurrentStageDecimal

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


		MOVF	CurrentStageDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2
		SWAPF	CurrentStageDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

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

		MOVF	CurrentStage,w
		CALL	Bin2BCD
		MOVWF	CurrentStageDecimal

		GOTO	Bin2BCD_All01

;--------------------------------------------------------------------
SetInitialStage:
		MOVLW	0x01
		MOVWF	CurrentStage
		RETURN

;--------------------------------------------------------------------
SetStageNumberState:
		CALL	Bin2BCD_All
		CALL	LED_DisplayAll

		CALL	CheckStopButton
		BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageNumberState05
		BCF	Flag,_StopButtonPressed

		CALL	CheckSetButton
		BTFSC	SetButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageNumberState01
		BCF	Flag1,_SelButtonPressed

		CALL	CheckStartButton
		BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageNumberState02

		CALL	CheckIncButton
		BTFSC	IncButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageNumberState03
		BCF	Flag1,_IncButtonPressed

		CALL	CheckDecButton
		BTFSC	DecButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageNumberState04
		BCF	Flag1,_DecButtonPressed

		GOTO	SetStageNumberStateRet

SetStageNumberState01:
		BTFSC	Flag1,_SelButtonPressed
		GOTO	SetStageNumberStateRet
		BSF	Flag1,_SelButtonPressed

		BCF	Flag1,_StageNumberFlash
		BSF	Flag1,_StageValueFlash
		BSF	Flag1,_StageUpdated

		MOVLW	_SetStageValueState
		CALL	SetState
		GOTO	SetStageNumberStateRet

SetStageNumberState02:
		CALL	ClearFlashFlags

		CALL SetInitialStage

		MOVF	CurrentStage,w
		CALL	UpdateLatch

		MOVLW	_ReadyState
		CALL	SetState
		GOTO	SetStageNumberStateRet
SetStageNumberState03:
; update stage number if necessary
		BTFSC	Flag1,_IncButtonPressed
		GOTO	SetStageNumberState03a
		BSF	Flag1,_IncButtonPressed

		CALL	IncStageNumber
; if inc/dec setting then update display info
		BSF	Flag1,_StageUpdated
SetStageNumberState03a:
		GOTO	SetStageNumberStateRet

SetStageNumberState04:
		BTFSC	Flag1,_DecButtonPressed
		GOTO	SetStageNumberState04a
		BSF	Flag1,_DecButtonPressed

		CALL	DecStageNumber
		BSF	Flag1,_StageUpdated
SetStageNumberState04a:
		GOTO	SetStageNumberStateRet

SetStageNumberStateRet:
		RETURN

SetStageNumberState05:
		BTFSC	Flag,_StopButtonPressed
		GOTO	SetStageNumberStateRet
		BSF	Flag,_StopButtonPressed

		CALL	ClearFlashFlags

		MOVLW	_ReadyState
		CALL	SetState
		GOTO	SetStageNumberStateRet

;--------------------------------------------------------------------
SetStageValueState:
		CALL	Bin2BCD_All
		CALL	LED_DisplayAll

		CALL	CheckStopButton
		BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState05
		BCF	Flag,_StopButtonPressed

		CALL	CheckSetButton
		BTFSC	SetButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState01
		BCF	Flag1,_SelButtonPressed

		CALL	CheckStartButton
		BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState02

		CALL	CheckIncButton
		BTFSC	IncButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState03
		BCF	Flag1,_IncButtonPressed

		CALL	CheckDecButton
		BTFSC	DecButtonFlags,_ButtonCurrentlyPressed
		GOTO	SetStageValueState04
		BCF	Flag1,_DecButtonPressed

		GOTO	SetStageValueStateRet

SetStageValueState05:
SetStageValueState01:
		BTFSC	Flag1,_SelButtonPressed
		GOTO	SetStageValueStateRet
		BSF	Flag1,_SelButtonPressed

		CALL	ClearFlashFlags

		MOVLW	_ReadyState
		CALL	SetState
		GOTO	SetStageValueStateRet
SetStageValueState02:
		CALL	ClearFlashFlags

		CALL SetInitialStage

		MOVLW	_ReadyState
		CALL	SetState
		GOTO	SetStageValueStateRet
SetStageValueState03:
; update stage number if necessary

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
ReadyState:
		CALL	Bin2BCD_All
		CALL	LED_DisplayAll

		CALL	CheckSetButton
		BTFSC	SetButtonFlags,_ButtonCurrentlyPressed
		GOTO	ReadyState01
		BCF	Flag1,_SelButtonPressed

		CALL	CheckStartButton
		BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
		GOTO	ReadyState02
		BCF	Flag,_StartButtonPressed
;		GOTO	ReadyStateRet
ReadyStateRet:
		RETURN
;--------------------------------------------------------------------
; SET button is pressed
ReadyState01:
		BTFSC	Flag1,_SelButtonPressed
		GOTO	ReadyState01a
		BSF	Flag1,_SelButtonPressed

		BSF	Flag1,_StageNumberFlash
		BCF	Flag1,_StageValueFlash
		BSF	Flag1,_StageUpdated
		MOVLW	_SetStageNumberState
		CALL	SetState

ReadyState01a:
		GOTO	ReadyStateRet
;--------------------------------------------------------------------
; START button is pressed
ReadyState02:
		BTFSC	Flag,_StartButtonPressed
		GOTO	ReadyState02a
		BSF	Flag,_StartButtonPressed

		CALL	ClearFlashFlags

; begin processing from the first stage
		CALL SetInitialStage

		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue

		MOVF	CurrentStage,w
		CALL	UpdateLatch

		CALL	ClearRT_Time
		MOVLW	_ProcessState
		CALL	SetState
		BSF	Flag1,_EnableTimeCount
ReadyState02a:
		GOTO	ReadyStateRet

;--------------------------------------------------------------------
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

;--------------------------------------------------------------------
IncStageNumber:
		INCF	CurrentStage,f
		MOVLW	_NumberOfStages
		SUBWF	CurrentStage,w
		BTFSS	STATUS,C
		GOTO	IncStageNumberRet
		MOVLW	_NumberOfStages
		MOVWF	CurrentStage
; overflow
IncStageNumberRet:
		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue
; $$$
		MOVF	CurrentStage,w
		CALL	UpdateLatch
		RETURN

;--------------------------------------------------------------------
DecStageNumber:
		DECF	CurrentStage,f	;
		MOVLW	D'1'		; min.value
		SUBWF	CurrentStage,w	;
		BTFSC	STATUS,C
		GOTO	DecStageNumberRet
		CALL SetInitialStage
DecStageNumberRet:
		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue
; $$$
		MOVF	CurrentStage,w
		CALL	UpdateLatch
		RETURN

;--------------------------------------------------------------------
IncStageValue:
		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue

		INCF	CurrentStageValue,f
		MOVLW	D'99'
		SUBWF	CurrentStageValue,w
		BTFSS	STATUS,C
		GOTO	IncStageValueRet
		MOVLW	D'99'
		MOVWF	CurrentStageValue
; overflow
IncStageValueRet:
		MOVF	CurrentStageValue,w
		CALL	WriteEE_Value
		RETURN

;--------------------------------------------------------------------
DecStageValue:
		CALL	CalculateRamLoc
		CALL	ReadEE_Value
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
		CALL	WriteEE_Value
		RETURN

;--------------------------------------------------------------------
CalculateRamLoc:
; calculate EE location for time setting of current state
		DECF	CurrentStage,w
		ADDLW	EE_StageTimeValues
		RETURN

;--------------------------------------------------------------------
ReadEE_Value:
		MOVWF	EE_Address
		CALL	IntEE_Read
		RETURN
;--------------------------------------------------------------------
WriteEE_Value:
		MOVWF	EE_Data
		CALL	IntEE_Write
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

		CALL	ClearFlashFlags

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
		CALL	IncStageNumber
		MOVF	CurrentStage,w
		CALL	UpdateLatch

		CALL	ClearRT_Time
; update display info
		BSF	Flag1,_StageUpdated
		GOTO	ProcessState02_Ret
ProcessState02b:
; finished processing - all states has been processed
		CALL	ClearFlashFlags

; clear the latch
		CALL	ClearLatch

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

		CALL	IncStageNumber
		MOVF	CurrentStage,w
		CALL	UpdateLatch

		CALL	ClearRT_Time

		GOTO	ProcessStateRet
; finished processing - all states has been processed
		CALL	ClearFlashFlags

ProcessState03b:
; clear the latch
		CALL	ClearLatch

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
		CALL	DecStageNumber
		MOVF	CurrentStage,w
		CALL	UpdateLatch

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
		BSF	Flag1,_StageNumberFlash
		BSF	Flag1,_StageValueFlash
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
		CALL	ClearFlashFlags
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

		CALL	ClearFlashFlags

; clear the latch
		CALL	ClearLatch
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

		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue

		CALL	ClearFlashFlags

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

		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue

		CALL	ClearFlashFlags
		MOVLW	_ReadyState
		CALL	SetState
AutoStopState02a:
		GOTO	AutoStopStateRet

;--------------------------------------------------------------------
ClearFlashFlags:
		BCF	Flag1,_StageNumberFlash
		BCF	Flag1,_StageValueFlash
		BSF	Flag1,_StageUpdated
		RETURN

;--------------------------------------------------------------------
ManualStopState:
		CALL SetInitialStage

		CALL	CalculateRamLoc
		CALL	ReadEE_Value
		MOVWF	CurrentStageValue

		CALL	ClearFlashFlags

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
#if 0 ;COMMON_ANODE
		BCF	RAMportA,_Select0
		BCF	RAMportA,_Select1
		BCF	RAMportA,_Select2
		BCF	RAMportA,_Select3
#else
		BSF	RAMportA,_Select0
		BSF	RAMportA,_Select1
		BSF	RAMportA,_Select2
		BSF	RAMportA,_Select3
#endif
		GOTO	UpdatePortA

;--------------------------------------------------------------------
Select0:
#if 0 ;COMMON_ANODE
		BSF	RAMportA,_Select0
#else
		BCF	RAMportA,_Select0
#endif
		GOTO	UpdatePortA
;--------------------------------------------------------------------
Select1:
#if 0; COMMON_ANODE
		BSF	RAMportA,_Select1
#else
		BCF	RAMportA,_Select1
#endif
		GOTO	UpdatePortA

;--------------------------------------------------------------------
Select2:
#if 0;COMMON_ANODE
		BSF	RAMportA,_Select2
#else
		BCF	RAMportA,_Select2
#endif
		GOTO	UpdatePortA

;--------------------------------------------------------------------
Select3:
#if 0;COMMON_ANODE
		BSF	RAMportA,_Select3
#else
		BCF	RAMportA,_Select3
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
VerifyEE_Data:
; verify checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			CALL	IntEE_Read
			SUBLW	HIGH	_EE_Checksum
			BTFSS	STATUS,Z
			GOTO	VerifyEE_DataErr

			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			CALL	IntEE_Read
			SUBLW	LOW	_EE_Checksum
			BTFSS	STATUS,Z
			GOTO	VerifyEE_DataErr
			GOTO	VerifyEE_DataOk

VerifyEE_DataErr:
; initialize time values to zero for all stages (if needed)
			MOVLW	EE_StageTimeValues
			MOVWF	EE_Address
VerifyEE_Data01:
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	IntEE_Write

			INCF	EE_Address,f
			MOVLW	EE_StageTimeValuesEnd
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	VerifyEE_Data01
; update checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			MOVLW	HIGH	_EE_Checksum
			CALL	IntEE_Write

			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			MOVLW	LOW	_EE_Checksum
			CALL	IntEE_Write

VerifyEE_DataOk:

		RETURN

;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	0xFF
			MOVWF	temp
PowerupDelayLoop:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	temp,f
			BTFSS	STATUS,Z
			GOTO	PowerupDelayLoop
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

