; Date: 15-May-2000 Rev. A
;
;------------------- Project '10-stage timer' ---------------

; Status: 
;
; F=6.4 MHz
;

#define	CLOCK_Freq	(.6400000/4)	; OSC/4

TRUE	equ	1
FALSE	equ	0

;

#define DEBUG	FALSE
#define COUNTDOWN	1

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
; goto CriticalError
		CLRWDT
		CALL	Branch
		GOTO	Begin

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
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_BeginState		EQU	1
			GOTO	BeginState
_SetStageNumberState	EQU	2
			GOTO	SetStageNumberState
_SetStageValueState	EQU	3
			GOTO	SetStageValueState
_ProcessState		EQU	4
			GOTO	ProcessState
_AutoStopState		EQU	5
			GOTO	AutoStopState
_ManualStopState	EQU	6
			GOTO	ManualStopState
_MaxNumberOfStates	EQU	7

;Set the state specified in W register
SetState:
			MOVWF	State
			RETURN

;-------------- Interrupts Handle -------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS
		CLRWDT

		BTFSC	INTCON,T0IF	;	1 if timer overflow
		CALL	HandleIntTimerOverflow

		MOVF	KeepSTATUS,w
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

; turn everything off
		CALL	SelectNone

		INCF	RT_Second,f
		MOVLW	.60
		SUBWF	RT_Second,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0a
; seconds overflow
		CLRF	RT_Second
		INCF	RT_Minute,f
		MOVLW	.60
		SUBWF	RT_Minute,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0a
; minutes overflow
		CLRF	RT_Minute

HandleIntTimerOverflow0a:
		BSF	Flag,_TimeUpdated
HandleIntTimerOverflow0:
; Clear timer interrupt flag
		BCF	INTCON,T0IF
		RETURN
		
;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		MOVWF	int_temp1
DisableInterrupts1:
		CLRF	INTCON
;		MOVF	INTCON,f		; check for zero
;		BTFSS	STATUS,Z
;		GOTO	DisableInterrupts1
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
		MOVWF	TRISA		;Set data direction for PORTA
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG

		BCF	Flag,_Timeout
		CLRF	RT_Counter0
		CLRF	RT_Counter1
		CLRF	RT_Second
		CLRF	RT_Minute
		BSF	Flag,_TimeUpdated

		CLRF	PORTB		;	turn off everything
		CALL	SelectNone

		RETURN

;--------------------------------------------------------------------
Init:
;			CALL	SetTimeTimeout
;			CALL	ClearElapsedTime
;			CALL	GetDefaultSetting
;			CALL	Convert

; initialize time values to zero for all stages
			MOVLW	StageTimeValues
			MOVWF	FSR
			MOVLW	StageTimeValuesEnd-StageTimeValues+1
			MOVWF	temp
Init01:			CLRF	INDF
			INCF	FSR,f
			DECFSZ	temp,f
			GOTO	Init01

; set initial stage
			MOVLW	0x01
			MOVWF	CurrentStage

			BCF	Flag1,_StageNumberFlash
			BCF	Flag1,_StageValueFlash
			BSF	Flag1,_StageNumberUpdated

			MOVLW	_BeginState
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
; Get time setting from last valid state in EEPROM
GetDefaultSetting:
		MOVLW	0x55
		SUBWF	ChecksumH,w
		BTFSS	STATUS,Z
		GOTO	InvalidChecksum
		MOVLW	0xAA
		SUBWF	ChecksumL,w
		BTFSS	STATUS,Z
		GOTO	InvalidChecksum
		GOTO	GetDefaultSetting1
InvalidChecksum:
; initialize checksum
		MOVLW	0x55
		MOVWF	ChecksumH
		MOVLW	0xAA
		MOVWF	ChecksumL

		MOVLW	.20
		MOVWF	TimeSetting
		CALL	EEPROMwrite

GetDefaultSetting1:
		CALL	EEPROMread
		MOVWF	TimeSetting
		SUBLW	.60
		BTFSC	STATUS,C
		GOTO	ValueIsOk
; if there is an invalid value in EEPROM, set the default value to 30
		MOVLW	.20
		MOVWF	TimeSetting

	MOVLW	0x5A		; 
	MOVWF	EnableFlag
	MOVF	TimeSetting,w
	CALL	EEPROMwrite
	CLRF	EnableFlag

ValueIsOk:
		RETURN

;--------------------------------------------------------------------
BeginState:
; movlw 0x12
; movwf CurrentStage
; movlw 0x34
; movwf StageTimeValues+0
		MOVF	StageTimeValues+0,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		SWAPF	StageTimeValues+0,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVF	CurrentStage,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2
		SWAPF	CurrentStage,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

;--------------------------------------------------------------------
		CALL	LED_DisplayAll

		CALL	CheckButtons
		BTFSS	Flag,_SetButtonPressed
		GOTO	BeginStateRet
; ExitBeginState:
; 'SET' button pressed
; change state 
		MOVLW	_SetStageNumberState
		CALL	SetState

		BSF	Flag1,_StageNumberFlash
		BCF	Flag1,_StageValueFlash

		CLRF	RT_Minute
		CLRF	RT_Second

		CALL	SetInterruptValues
		CALL	EnableInterrupts

		CALL	SetStageNumberTimeout
		CALL	ClearElapsedTime
BeginStateRet:
		RETURN

;--------------------------------------------------------------------
SetStageValueState:
		RETURN
;--------------------------------------------------------------------
SetStageNumberState:
; clear current timer time
		CLRF	RT_Minute
		CLRF	RT_Second

; movlw 0x54
; movwf CurrentStage
; movlw 0x32
; movwf StageTimeValues+0

		BTFSS	Flag1,_StageValueUpdated
		GOTO	SetStageNumberState01

		MOVF	StageTimeValues+0,w
		CALL	Bin2BCD
		MOVWF	CurrentValueDecimal
		BCF	Flag1,_StageValueUpdated

SetStageNumberState01:
		MOVF	CurrentValueDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		SWAPF	CurrentValueDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		BTFSS	Flag1,_StageNumberUpdated
		GOTO	SetStageNumberState02

		MOVF	CurrentStage,w
		CALL	Bin2BCD
		MOVWF	CurrentStageDecimal
		BCF	Flag1,_StageNumberUpdated

SetStageNumberState02:
		MOVF	CurrentStageDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2
		SWAPF	CurrentStageDecimal,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

;--------------------------------------------------------------------
		CALL	LED_DisplayAll

; update stage number if necessary
	CALL	CheckButtons
;;	BTFSC	Flag,_StartButtonPressed
;;	GOTO	ExitWaitStartState

	BTFSC	Flag,_PlusButtonPressed
	CALL	IncStageNumber
	BTFSC	Flag,_MinusButtonPressed
	CALL	DecStageNumber

; if inc/dec setting then update display info
	BTFSC	Flag,_PlusButtonPressed
	BSF	Flag1,_StageNumberUpdated
	BTFSC	Flag,_MinusButtonPressed
	BSF	Flag1,_StageNumberUpdated

	BTFSC	Flag,_PlusButtonPressed
	CALL	ClearElapsedTime
	BTFSC	Flag,_MinusButtonPressed
	CALL	ClearElapsedTime

		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	SetStageNumberStateRet
; if timeout
		BCF	Flag1,_StageNumberFlash
		BCF	Flag1,_StageValueFlash

		CALL	DisableInterrupts
		MOVLW	_BeginState
		CALL	SetState

		GOTO	SetStageNumberStateRet
SetStageNumberStateRet:
		RETURN

;--------------------------------------------------------------------
LED_DisplayAll:
; Check flash flag
		BTFSS	Flag1,_StageValueFlash
		GOTO	LED_DisplayAll_R0

		BTFSS	Flag,_HalfSecond
		GOTO	LED_DisplayAll_L
LED_DisplayAll_R0:

		MOVF	LED_DigitsCounter,w
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	LED_DisplayAll01

		CALL	SelectNone
		MOVF	DisplayDigit0,w
		MOVWF	_LED_Data
		CALL	Select0
		GOTO	LED_DisplayAllRet

LED_DisplayAll01:
		MOVF	LED_DigitsCounter,w
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	LED_DisplayAll02

		CALL	SelectNone
		MOVF	DisplayDigit1,w
		MOVWF	_LED_Data
		CALL	Select1
		GOTO	LED_DisplayAllRet

LED_DisplayAll_L:
LED_DisplayAll02:
; Check flash flag
		BTFSS	Flag1,_StageNumberFlash
		GOTO	LED_DisplayAll_R1

		BTFSS	Flag,_HalfSecond
		GOTO	LED_DisplayAll_R
LED_DisplayAll_R1:

		MOVF	LED_DigitsCounter,w
		SUBLW	0x02
		BTFSS	STATUS,Z
		GOTO	LED_DisplayAll03

		CALL	SelectNone
		MOVF	DisplayDigit2,w
		MOVWF	_LED_Data
		CALL	Select2
		GOTO	LED_DisplayAllRet

LED_DisplayAll03:
		MOVF	LED_DigitsCounter,w
		SUBLW	0x03
		BTFSS	STATUS,Z
		GOTO	LED_DisplayAll04

		CALL	SelectNone
		MOVF	DisplayDigit3,w
		MOVWF	_LED_Data
		CALL	Select3
		GOTO	LED_DisplayAllRet

LED_DisplayAll_R:
LED_DisplayAll04:
		
LED_DisplayAllRet:
		INCF	LED_DigitsCounter,f
		MOVF	LED_DigitsCounter,w
		SUBLW	0x03
		BTFSS	STATUS,C
		CLRF	LED_DigitsCounter
		
		CALL	ShowDelay
LED_DisplayAllRet1:
		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
IncStageNumber:
		INCF	Button0_CounterL,f
		MOVF	Button0_CounterL,f
		BTFSS	STATUS,Z
		GOTO	IncStageNumberRet
		INCF	Button0_CounterH,f
		MOVF	Button0_CounterH,w
		SUBLW	.10		; max value
		BTFSC	STATUS,C
		GOTO	IncStageNumberRet
		CLRF	Button0_CounterL
		CLRF	Button0_CounterH
		INCF	CurrentStage,f
		MOVLW	.10
		SUBWF	CurrentStage,w
		BTFSS	STATUS,C
		GOTO	IncStageNumberRet
		MOVLW	.10
		MOVWF	CurrentStage
; overflow
IncStageNumberRet:
		RETURN

;--------------------------------------------------------------------
DecStageNumber:
		INCF	Button1_CounterL,f
		MOVF	Button1_CounterL,f
		BTFSS	STATUS,Z
		GOTO	DecStageNumberRet
		INCF	Button1_CounterH,f
		MOVF	Button1_CounterH,w
		SUBLW	.10		; max value
		BTFSC	STATUS,C
		GOTO	DecStageNumberRet
		CLRF	Button1_CounterL
		CLRF	Button1_CounterH
		DECF	CurrentStage,f	;xxx
		MOVLW	.1		; min.value
		SUBWF	CurrentStage,w	;xxx
		BTFSC	STATUS,C
		GOTO	DecStageNumberRet
		MOVLW	1
		MOVWF	CurrentStage
DecStageNumberRet:
		RETURN

;--------------------------------------------------------------------
ProcessState:
		BTFSS	Flag,_TimeUpdated	; update LED every 1 sec
		GOTO	ProcessTime1
; clear flag
		BCF	Flag,_TimeUpdated

		CALL	SelectNone

#if COUNTDOWN
		MOVF	RT_Minute,w
		SUBWF	TimeSetting,w
#else
; count up to timer value
#if DEBUG
		MOVF	RT_Second,w
#else
		MOVF	RT_Minute,w

#endif

#endif
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

ProcessTime1:
		CALL	CheckButtons
		BTFSS	Flag,_StopButtonPressed
		GOTO	ProcessTime2
; change state
		CALL	DisableInterrupts
		MOVLW	_ManualStopState
		CALL	SetState
		GOTO	ProcessTimeRet
ProcessTime2:
		CALL	LED_Refresh

		MOVF	TimeSetting,w
		SUBWF	RT_Minute,w
		BTFSS	STATUS,C
		GOTO	ProcessTimeRet

; change state
#if DEBUG
#else
		CALL	DisableInterrupts
		MOVLW	_AutoStopState
		CALL	SetState
#endif
		CALL	ClearElapsedTime
ProcessTimeRet:
		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
LED_Refresh:	;
		MOVF	DisplayDigit0,w	;  1
;
		CALL	SelectNone	; 14
		MOVWF	_LED_Data	;  1
		CALL	Select0		; 14
		CALL	ShowDelay
		CALL	SelectNone	; 14
		MOVF	DisplayDigit1,w	;  1
;
		MOVWF	_LED_Data	;  1
		BTFSS	Flag,_HalfSecond	;RT_Second,0	;  1
		BCF	_LED_Data,7	;  1   ; set segment h to On

		CALL	Select1		; 14
		CALL	ShowDelay
		CALL	SelectNone	; 14
		RETURN			;  2

;--------------------------------------------------------------------
AutoStopState:
		CALL	SelectNone

#if COUNTDOWN
		MOVF	RT_Minute,w
		SUBWF	TimeSetting,w
#else
; count up to timer value
		MOVF	RT_Minute,w
#endif
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

AutoStopState1:
		MOVF	DisplayDigit0,w
;
		CALL	SelectNone
		MOVWF	_LED_Data
		CALL	Select0
		CALL	ShowDelay
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;
		MOVWF	_LED_Data
		BCF	_LED_Data,7	; set segment h to On

		CALL	Select1
		CALL	ShowDelay
		CALL	SelectNone

		MOVF	TimeSetting,w
		SUBWF	RT_Minute,w
		BTFSS	STATUS,C
		GOTO	AutoStopStateRet

; change state
		CALL	CheckButtons
		BTFSC	Flag,_StopButtonPressed
		GOTO	ExitAutoStopState
		GOTO	AutoStopStateRet
ExitAutoStopState:
#if DEBUG
#else
		MOVLW	_Init
		CALL	SetState
#endif
AutoStopStateRet:
		CALL	SelectNone
		RETURN

;--------------------------------------------------------------------
ManualStopState:
		MOVLW	_Init
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
IncMinute:
		INCF	Button0_CounterL,f
		MOVF	Button0_CounterL,f
		BTFSS	STATUS,Z
		GOTO	IncMinuteRet
		INCF	Button0_CounterH,f
		MOVF	Button0_CounterH,w
		SUBLW	.10		; max value
		BTFSC	STATUS,C
		GOTO	IncMinuteRet
		CLRF	Button0_CounterL
		CLRF	Button0_CounterH
		INCF	TimeSetting,f
		MOVLW	.60
		SUBWF	TimeSetting,w
		BTFSS	STATUS,C
		GOTO	IncMinuteRet
		MOVLW	.60
		MOVWF	TimeSetting
; Minutes overflow
IncMinuteRet:
		RETURN

;--------------------------------------------------------------------
DecMinute:
		INCF	Button1_CounterL,f
		MOVF	Button1_CounterL,f
		BTFSS	STATUS,Z
		GOTO	DecMinuteRet
		INCF	Button1_CounterH,f
		MOVF	Button1_CounterH,w
		SUBLW	.10		; max value
		BTFSC	STATUS,C
		GOTO	DecMinuteRet
		CLRF	Button1_CounterL
		CLRF	Button1_CounterH
		DECF	TimeSetting,f	;xxx
		MOVLW	.1		; min.value
		SUBWF	TimeSetting,w	;xxx
		BTFSC	STATUS,C
		GOTO	DecMinuteRet
		MOVLW	1
		MOVWF	TimeSetting
DecMinuteRet:
		RETURN

;---------- EEPROM Data Read -----------------
; in:	EEADR=address
EEPROMread:
#if 0
		BCF	STATUS,RP0
		MOVLW	0x01		; Addr
		MOVWF	EEADR
		BSF	STATUS,RP0	; bank 1
		BSF	EECON1,RD	; EE Read
		BCF	STATUS,RP0	; Bank 0
		MOVF	EEDATA,w	;
#else
		MOVF	Memory,w
#endif
		RETURN

;---------- EEPROM Data Write ----------------
; in:	EEADR=address
;	EEDATA=data to be written
EEPROMwrite:
#if 0
		MOVWF	EE_Data		;
; check enable flag
	MOVF	EnableFlag,w
	SUBLW	0x5A
	BTFSS	STATUS,Z
	RETURN
		MOVLW	0x01		; Set Addr
		MOVWF	EEADR
		MOVF	EE_Data,w		; Set Data
		MOVWF	EEDATA		;
		MOVF	EE_Data,w

		BSF	STATUS,RP0	; bank 1
	BCF	EECON1,EEIF
		BCF	INTCON,GIE	; Disable interrupts
		BSF	EECON1,WREN	; enable write
		MOVLW	55h
		MOVWF	EECON2
		MOVLW	0AAh
		MOVWF	EECON2
		BSF	EECON1,WR
; waiting write to finish
WaitWr:
	BTFSS	EECON1,EEIF
	GOTO	WaitWr

		BSF	INTCON,GIE	; Enable Interrupts
;- Write Verify -
		BCF	STATUS,RP0
		MOVF	EEDATA,w
		BSF	STATUS,RP0	; bank 1
		BSF	EECON1,RD	; Read the value written
		BCF	STATUS,RP0	; bank 0
; compare values in WREG and in EEDATA
		SUBWF	EEDATA,w
		BTFSS	STATUS,Z
		GOTO	WriteError
#else
		MOVWF	Memory
#endif
		RETURN

WriteError:
CriticalError:
		CLRWDT
;		MOVLW	0x0E	;'E'
;		CALL	LED_DisplayDigit
		CALL	SelectNone
		MOVLW	B'01111001'		; 'E'
		MOVWF	_LED_Data
		CALL	Select1
;		MOVLW	0x00	;'0'
;		CALL	LED_DisplayDigit
		CALL	SelectNone
		MOVLW	B'00111111'		; '0'
		MOVWF	_LED_Data
		CALL	Select0
		GOTO	CriticalError

;--------------------------------------------------------------------
ShowDelay:
		MOVWF	DelayTemp
		MOVLW	.20
		MOVWF	DelayValue
		CLRWDT
Dly1:		DECFSZ	DelayValue,f
		GOTO	Dly1
		MOVF	DelayTemp,w
		RETURN

;--------------------------------------------------------------------
CheckButtons:
		MOVLW	0FFh
		MOVWF	PORTA	; deselect all

; Reprogram port B for Input
		BSF	STATUS,RP0
		MOVLW	_Init_B2
		MOVWF	TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0

		NOP
		MOVF	PORTB,w
		MOVWF	temp

		BCF	Flag,_SetButtonPressed
		BTFSS	temp,_SetButton
		BSF	Flag,_SetButtonPressed

		BCF	Flag,_PlusButtonPressed
		BTFSS	temp,_PlusButton
		BSF	Flag,_PlusButtonPressed

		BCF	Flag,_MinusButtonPressed
		BTFSS	temp,_MinusButton
		BSF	Flag,_MinusButtonPressed

		BCF	Flag,_StartButtonPressed
		BTFSS	temp,_StartButton
		BSF	Flag,_StartButtonPressed

		BCF	Flag,_StopButtonPressed
		BTFSS	temp,_StopButton
		BSF	Flag,_StopButtonPressed

; Reprogram port B for Output
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for PORTB
		BCF	STATUS,RP0

; restore port states
		MOVF	RAMportB,w
		MOVWF	PORTB

		MOVF	RAMportA,w
		MOVWF	PORTA

		RETURN
		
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
SetStageNumberTimeout:
		MOVLW	_SetStageNumberTimeoutG
		MOVWF	TimeoutG
		MOVLW	_SetStageNumberTimeoutH
		MOVWF	TimeoutH
		MOVLW	_SetStageNumberTimeoutL
		MOVWF	TimeoutL
		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;------------------ Increment Elapsed Time --------------------------
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;--------------------- Timeout Check --------------------------
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,W		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		ANDLW	0
		RETURN			; Timeout has been reached
TE_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
SelectNone:
		BSF	RAMportA,_Select0
		BSF	RAMportA,_Select1
		BSF	RAMportA,_Select2
		BSF	RAMportA,_Select3
		MOVF	RAMportA,w
		MOVWF	PORTA
		RETURN
Select0:
		BCF	RAMportA,_Select0
		MOVF	RAMportA,w
		MOVWF	PORTA
		RETURN
Select1:
		BCF	RAMportA,_Select1
		MOVF	RAMportA,w
		MOVWF	PORTA
		RETURN

Select2:
		BCF	RAMportA,_Select2
		MOVF	RAMportA,w
		MOVWF	PORTA
		RETURN

Select3:
		BCF	RAMportA,_Select3
		MOVF	RAMportA,w
		MOVWF	PORTA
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
;		XORLW	0FFh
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

