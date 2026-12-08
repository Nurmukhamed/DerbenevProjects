; Date: 07-Sep-1999 20:00 Rev. A
;------------------- Project 'REAL TIME CLOCK' --------------------
; F=4MHz
#define	CLOCK_Freq	.1000000
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

		TITLE	"Project 'REAL TIME CLOCK'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004

#define DEBUG	1

Start:
		CALL	PowerOnInit
;	CALL	Test
		MOVLW	_Init
		CALL	SetState
Begin:
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
Test:
		MOVLW	0ffh
		MOVWF	Port_B
		MOVLW	000h
		MOVWF	Port_A
Test1:
		GOTO	Test1
		
;--------------------------------------------------------------------
Delay:
		MOVWF	DelayTemp
		MOVLW	.220
		MoVWF	DelayValue
Dly:		DECF	DelayValue,f
		BTFSS	STATUS,Z
		GOTO	Dly
		MOVF	DelayTemp,w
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
;		MOVLW	_StateError
CriticalError:
		INCF	Port_B,f
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_IdleState		EQU	1
			GOTO	IdleState
_ShowTemperature	EQU	2
			GOTO	ShowTemperature
_ShowTime		EQU	3
			GOTO	ShowTime
_WaitState		EQU	4
			GOTO	WaitState
_Pause1			EQU	5
			GOTO	Pause1
_Pause2			EQU	6
			GOTO	Pause2
_MaxNumberOfStates	EQU	7

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		CALL	SetInterruptValues
		CALL	EnableInterrupts
		CALL	ClearElapsedTime
		CLRF	TempCounter
		MOVLW	_WaitState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
WaitState:
; wait until any key is pressed
; show temperature only at this time
; this is to avoid displaying incorrect time after power failures
		BTFSS	Flag,_TimeUpdated	; measure every 5 seconds
		GOTO	WaitState1
		INCF	TempCounter,f
; clear flag
		BCF	Flag,_TimeUpdated
		MOVF	TempCounter,w
		SUBLW	.5
		BTFSS	STATUS,C
		GOTO	WaitState1

;Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone
		CALL	GetTemperature
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVLW	12h			; 'o' sign
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2

		MOVLW	0Ch
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

WaitState1:
		CALL	SelectNone
		MOVF	DSSIGN,f	; check the sign
		MOVLW	B'000000101'	; '-' sign
		BTFSC	STATUS,Z
		IORLW	B'000001010'	; '+' sign
		MOVWF	_LED_Data
		CALL	Select4

;--------------------------------------------
		CALL	SelectNone
		MOVF	DisplayDigit0,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select3
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;	movlw 5bh
		MOVWF	_LED_Data
		CALL	Select2
		CALL	SelectNone
		MOVF	DisplayDigit2,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone
		MOVF	DisplayDigit3,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone

	CALL	CheckButtons
	BTFSS	Flag,_Button0_Pressed
	GOTO	ExitWaitState
	BTFSS	Flag,_Button1_Pressed
	GOTO	ExitWaitState
		RETURN
ExitWaitState:
; change state
		MOVLW	_ShowTime
		CALL	SetState
; Clear current time
		CLRF	RT_Hour
		CLRF	RT_Minute
		CLRF	RT_Second

		CALL	SetTimeTimeout
		CALL	ClearElapsedTime
		RETURN

;--------------------------------------------------------------------
ShowTime:
		BTFSS	Flag,_TimeUpdated	; measure every 5 seconds
		GOTO	ShowTime1
; clear flag
		BCF	Flag,_TimeUpdated

; Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone

#if DEBUG
		MOVF	RT_Minute,w
#else
		MOVF	RT_Hour,w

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

#if DEBUG
		MOVF	RT_Second,w
#else
		MOVF	RT_Minute,w
#endif
		CALL	Bin2BCD
		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2

		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

ShowTime1:
		CALL	SelectNone
	MOVLW	0
	BTFSC	RT_Second,0
	IORLW B'01100000'
		MOVWF	_LED_Data
		CALL	Select4

;--------------------------------------------
		CALL	SelectNone
		MOVF	DisplayDigit0,w
;
		MOVWF	_LED_Data
		CALL	Select3
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;
		MOVWF	_LED_Data
		CALL	Select2
		CALL	SelectNone
		MOVF	DisplayDigit2,w
;
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone
		MOVF	DisplayDigit3,w
;
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone

	CALL	CheckButtons
	BTFSS	Flag,_Button0_Pressed
	CALL	IncMinute
	BTFSS	Flag,_Button1_Pressed
	CALL	IncHour

		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	ShowTimeRet

; change state
#if DEBUG
#else
		CALL	SetPauseTimeout
		MOVLW	_Pause1
		CALL	SetState
#endif
		CALL	ClearElapsedTime
ShowTimeRet:
		RETURN

;--------------------------------------------------------------------
Pause1:
		CALL	SelectNone
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	Pause1Ret

; change state to ShowTempereture
		CALL	SetTemperatureTimeout
		CALL	MeasureTemperature
		MOVLW	_ShowTemperature
		CALL	SetState
		CALL	ClearElapsedTime
Pause1Ret:
		RETURN

;--------------------------------------------------------------------
Pause2:
		CALL	SelectNone
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	Pause2Ret

; change state
		CALL	SetTimeTimeout
		MOVLW	_ShowTime
		CALL	SetState
		CALL	ClearElapsedTime
Pause2Ret:
		RETURN

;--------------------------------------------------------------------
IdleState:
		BTFSS	Flag,_TimeUpdated
		GOTO	IdleState1
;Convert Result (Low byte) to BCD [00.99]

		MOVF	RT_Minute,w

		CALL	GetTemperature
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVF	RT_Second,w
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2
		MOVF	BCD_Result,w
		ANDLW	0Fh

		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

; clear flag
		BCF	Flag,_TimeUpdated
IdleState1:
; test1:
		CALL	SelectNone
	MOVLW	0
	BTFSC	RT_Second,0
	IORLW B'01000000'
		MOVWF	_LED_Data
		CALL	Select4

;--------------------------------------------
		CALL	SelectNone
		MOVF	DisplayDigit0,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select3
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;	movlw 5bh
		MOVWF	_LED_Data
		CALL	Select2
		CALL	SelectNone
		MOVF	DisplayDigit2,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone
		MOVF	DisplayDigit3,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone

	CALL	CheckButtons
	BTFSS	Flag,_Button0_Pressed
	CALL	IncMinute
	BTFSS	Flag,_Button1_Pressed
	CALL	IncHour
	
; goto test1
		RETURN
		
;--------------------------------------------------------------------
MeasureTemperature:
;Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone
		CALL	GetTemperature
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVLW	12h			; 'o' sign
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2

		MOVLW	0Ch
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3
		RETURN

;--------------------------------------------------------------------
ShowTemperature:
		CALL	SelectNone
		MOVF	DSSIGN,f	; check the sign
		MOVLW	B'000000101'	; '-' sign
		BTFSC	STATUS,Z
		IORLW	B'000001010'	; '+' sign
		MOVWF	_LED_Data
		CALL	Select4

;--------------------------------------------
		CALL	SelectNone
		MOVF	DisplayDigit0,w
;
		MOVWF	_LED_Data
		CALL	Select3
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;
		MOVWF	_LED_Data
		CALL	Select2
		CALL	SelectNone
		MOVF	DisplayDigit2,w
;
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone
		MOVF	DisplayDigit3,w
;
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone

;xxx
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	ShowTemperatureRet
; change state
		MOVLW	_Pause2
		CALL	SetState

		CALL	SetPauseTimeout
		CALL	ClearElapsedTime

ShowTemperatureRet:
		RETURN

;--------------------------------------------------------------------
GetTemperature:
;	CALL	DisableInterrupts
	CALL	NEWTEMP
;	CALL	EnableInterrupts
	ADDLW	0
	BTFSC	STATUS,Z
	GOTO	NotReady
	RRF	DSMAG,w
	ANDLW	7fh	
	GOTO	Ready
	GOTO	NotReady
Ready:
	MOVWF	CurrentTemperature
NotReady:
;----------------
	MOVF	CurrentTemperature,w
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
		INCF	RT_Minute,f
		MOVLW	.60
		SUBWF	RT_Minute,w
		BTFSS	STATUS,C
		GOTO	IncMinuteRet
		CLRF	RT_Minute
; Minutes overflow
IncMinuteRet:
		RETURN

;--------------------------------------------------------------------
IncHour:
		INCF	Button1_CounterL,f
		MOVF	Button1_CounterL,f
		BTFSS	STATUS,Z
		GOTO	IncHourRet
		INCF	Button1_CounterH,f
		MOVF	Button1_CounterH,w
		SUBLW	.10		; max value
		BTFSC	STATUS,C
		GOTO	IncHourRet
		CLRF	Button1_CounterL
		CLRF	Button1_CounterH
		INCF	RT_Hour,f	;xxx
		MOVLW	.24
		SUBWF	RT_Hour,w	;xxx
		BTFSS	STATUS,C
		GOTO	IncHourRet
		CLRF	RT_Hour
; Minutes overflow
IncHourRet:
		RETURN

;--------------------------------------------------------------------
CheckButtons:
		CLRF	Port_B

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	TRISA		;Set data direction for Port_A
		BCF	STATUS,RP0

		BCF	Flag,_Button0_Pressed
		BTFSC	Port_A,_Button0
		BSF	Flag,_Button0_Pressed

		BCF	Flag,_Button1_Pressed
		BTFSC	Port_A,_Button1
		BSF	Flag,_Button1_Pressed
		
; Reprogram port A for Output
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	TRISA		;Set data direction for Port_A
		BCF	STATUS,RP0
;	MOVF	RAMportB,w
;	MOVWF	Port_B
	MOVF	RAMportA,w
	MOVWF	Port_A

		RETURN
		
;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN
;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportBtemp,w
		RETURN

;--------------------------------------------------------------------
SetTimeTimeout:
		MOVLW	_TimeTimeoutG
		MOVWF	TimeoutG
		MOVLW	_TimeTimeoutH
		MOVWF	TimeoutH
		MOVLW	_TimeTimeoutL
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
SetTemperatureTimeout:
		MOVLW	_TemperatureTimeoutG
		MOVWF	TimeoutG
		MOVLW	_TemperatureTimeoutH
		MOVWF	TimeoutH
		MOVLW	_TemperatureTimeoutL
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
SetPauseTimeout:
		MOVLW	_PauseTimeoutG
		MOVWF	TimeoutG
		MOVLW	_PauseTimeoutH
		MOVWF	TimeoutH
		MOVLW	_PauseTimeoutL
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


;-------------- Interrupts Handle -------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS

		BTFSC	INTCON,RTI_Flag	;	1 if timer overflow
		CALL	HandleIntTimerOverflow

IntRet:
		MOVF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
		RETFIE

HandleIntTimerOverflow:
		INCF	RT_Counter0,f
		MOVF	RT_Counter0,f
		BTFSC	STATUS,Z
		INCF	RT_Counter1,f
; compare for
; 1000000/256/64
_RT_Value	EQU	(CLOCK_Freq/.256/.64)+1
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

; 1000000-256*64*61=576
; skip 576 OSC/4 pulses

; halt timer (change input to external pin temporarily)
		BSF	STATUS,RP0	; Bank 1
		BSF	OPTIONREG,5
		BCF	STATUS,RP0	; Bank 1

		MOVLW	.36		; 
		MOVWF	int_temp
Skip64:
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		NOP			; 1
		DECFSZ	int_temp,f	; 1
		GOTO	Skip64		; 2
		NOP

; continue counting
		BSF	STATUS,RP0	; Bank 1
		BCF	OPTIONREG,5
		BCF	STATUS,RP0	; Bank 0

		INCF	RT_Second,f
		MOVLW	.60
		SUBWF	RT_Second,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0
; seconds overflow
		CLRF	RT_Second
		INCF	RT_Minute,f
		MOVLW	.60
		SUBWF	RT_Minute,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0
; minutes overflow
		CLRF	RT_Minute
		INCF	RT_Hour,f
		MOVLW	.60
		SUBWF	RT_Hour,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0
; minutes overflow

HandleIntTimerOverflow0:
; Clear timer interrupt flag
		BCF	INTCON,RTI_Flag
		BSF	Flag,_TimeUpdated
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

; 1000000 Hz/256/64
		MOVLW	B'11000101'
;		IORWF	PrescalerValue,w
		MOVWF	OPTIONREG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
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
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;

		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG

		BCF	Flag,_Timeout
		CLRF	RT_Counter0
		CLRF	RT_Counter1
		CLRF	RT_Second
		CLRF	RT_Minute
		CLRF	RT_Hour
		CLRF	RT_Day
		CLRF	RT_Month
		BSF	Flag,_TimeUpdated
		RETURN

;--------------------------------------------------------------------
SelectDigit:
		MOVWF	select_temp
		SUBLW	.4
		BTFSS	STATUS,C
		GOTO	SelectNone
		MOVLW	LOW Select_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Select_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
Select_Table1:
		GOTO	Select0
		GOTO	Select1
		GOTO	Select2
		GOTO	Select3
SelectNone:
		MOVLW	0FFh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select0:
		MOVLW	0FEh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select1:
		MOVLW	0FDh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select2:
		MOVLW	0FBh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select3:
		MOVLW	0F7h
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN

Select4:
		MOVLW	0EFh
		MOVWF	RAMportA
		CALL	UpdatePortA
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
Display_10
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
;		BTFSS	ElapsedTimeL,0
;		IORLW	80h		; Set segment H
;		MOVWF	_LED_Data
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


;++++++++++++++++++++++++++++++++++++++++++++++++++++++
; The following code was modified a little from the original
; (see below)

;http://www.thepicarchive.cwc.net/ds1820.asm
; --------------------------------------------------------
;
; The Dallas Semi DS1820 digital Thermometer
;
; This part is *the* answer for 90% of all temperature
; measurement problems.  It comes in a 3 pin transistor
; style package (that's Vcc, Gnd & DataI/O), it's very low
; power, accurate, has half a degree C resolution, is easy
; to use, reads out directly in 9 bit binary degrees C
; and is extendable to any number of sensors on a
; 2 or 3-wire bus.  Its not a cheap part but then it isn't
; expensive either and if you talk nicely to Dallas they'll
; give you a sample.
;
; The interface is half-duplex serial and uses only *one*
; of your PIC's valuable IO pins.  The code that follows
; is a minimal implementation for just reading the temp-
; erature from a single DS1820 device.  More complex code
; would be required to read from multiple devices on a
; 2/3 wire bus, but this will get you started.
;
; BTW the chip also includes a little dollup of EEPROM.
;
; The part's data sheet is available from the Dallas web
; page: http://www.dalsemi.com
;
; Enjoy.  (As they say)
;
; Steve.Marchant@Nottingham.ac.uk
;
; --------------------------------------------------------

	;	DS1820 support for PIC16C84

	;	Requires DS1820 DQ pin connected to PORTB
	;	on pin DSBIT (DSBIT may be in the range 0..4)
	;	My hardware runs with DSBIT EQU 3
	;	Requires TMP0,1 & 2 temporary working files.
	;	Results are stored in DSSIGN and DSMAG files.
	;	DSSIGN is 0 if temp is +ve, FF if temp -ve.
	;	DSMAG contains the 8 bit temperature reading
	;	LSB = .5 degrees C, see Dallas Data Sheet.
	;	Just call NEWTEMP every time round in your
	;	main loop and test the W reg to see if
	;	new data is available.
	;	NOTE parts of this code are timing critical
	;	and must be run with INTERRUPTS turned OFF!
	;	see the INTSON and INTSOFF macros below.

NEWTEMP:

	;	Returns W<>0 if no new data ready yet
	;	or W=0 if a new measurement has been made
	;	Data will be saved to DSSIGN & DSMAG
	;	TMP0..2 will be destroyed
	;	Return W=0 if reading is OK
	;	or W=1 if an error is encountered.
	;	NOTE in this case DSMAG and DSSIGN will
	;	     be in an undefined state
	;
	CALL	DSRX8		; CHECK DS1820 STATUS
	ADDLW	.1		; 255=READY => 0=READY
	BTFSS	STATUS,Z	; Z set = READY
	RETURN			; W non zero = not ready

	;	Get current temperature reading
	;	and start the next conversion

GETEMP:	CALL	DSRESET
	BTFSS	STATUS,Z	; Z BIT SET MEANS RESP. OK
	GOTO	BADTMP
	MOVLW	H'CC'		; SKIP PROM
	CALL	DSTX8
	MOVLW	H'BE'		; READ SCRATCH PAD
	CALL	DSTX8
	CALL	DSRX8		; MAGNITUDE
	MOVWF	DSMAG
	CALL	DSRX8		; SIGN (FF=-VE, 00=+VE)
	MOVWF	DSSIGN
	CALL	DSRESET		; SEEN ENOUGH, RESTART
	MOVLW	H'CC'		; SKIP PROM
	CALL	DSTX8
	MOVLW	H'44'		; START CONVERT
	CALL	DSTX8

	;
	;	IF DSSIGN NOT 255 OR 0 THEN ERROR
	;

	MOVF	DSSIGN,W
	BTFSC	STATUS,Z
	GOTO	OKTMP
	ADDLW	.1
	BTFSS	STATUS,Z
	GOTO	BADTMP
OKTMP:
	CLRW			; W = 0 : DATA READY
	RETURN
BADTMP:
	MOVLW	.1		; W <> 0 : ERROR
	RETURN
	

; ---------------------------------------------------------

	;	DS1820 MACROS

DQLOW:	MACRO
	BCF	Port_B,DSBIT	; DQ BIT READY LO
	BSF	STATUS,RP0
	BCF	TRISB,DSBIT	; DQ BIT NOW O/P
	BCF	STATUS,RP0
	ENDM


DQHIZ:	MACRO
	BSF	STATUS,RP0
	BSF	TRISB,DSBIT	; DQ BIT NOW I/P
	BCF	STATUS,RP0
	ENDM


PAUSE:	MACRO	DLYF
	MOVLW	(DLYF / .5) - .1
	MOVWF	TMP0
	CALL	DLY5N
	ENDM


; ------------------------------------------------------------

	;	DS1820 SUBROUTINES


DLY5N:		NOP
		NOP
		DECFSZ	TMP0,f
		GOTO	DLY5N
		RETURN



DSRESET:
;	DESTROYS TMP0,1
;	RETURNS 0 IN W IF VALID RESPONSE
;
		DQLOW
		PAUSE	.600
;		CALL	DisableInterrupts
		DQHIZ
		PAUSE	.65		; WAIT 67us FOR RESP BIT
		NOP
		NOP
		MOVF	Port_B,W
;		CALL	EnableInterrupts
		ANDLW	1 << DSBIT
		MOVWF	TMP1
		PAUSE	.300
		MOVF	TMP1,W		; RESPONSE IN W
		RETURN



DSTX8:
		MOVWF	TMP2		; DATA TO TX
		MOVLW	.8
		MOVWF	TMP1		; LOOP COUNTER
DSTXLP:	
		DQLOW
		PAUSE	.10
		RRF	TMP2,f
		BTFSC	STATUS,C
		BSF	Port_B,DSBIT	; DQ HI IF BIT WAS 1
		PAUSE	.70
		DQHIZ
		NOP
		DECFSZ	TMP1,f
		GOTO	DSTXLP
		RETURN


DSRX8:		MOVLW	.8
		MOVWF	TMP1
DSRXLP:	
;		CALL	DisableInterrupts
		DQLOW
		PAUSE	.10
		DQHIZ
		NOP
		NOP
		MOVF	Port_B,W
;		CALL	EnableInterrupts
		ANDLW	1 << DSBIT	; ->0 IF DATA BIT LOW
		ADDLW	.255		; C IF W > 0
		RRF	TMP2,f
		PAUSE	.60
		DECFSZ	TMP1,f
		GOTO	DSRXLP
		MOVF	TMP2,W
		RETURN


;---------------------------------------------------------

		END

