; Date: 16-Nov-1999 10:00 Rev. A
;------------------- Project 'SIMPLE TIMER' --------------------
; F=4MHz
#define	CLOCK_Freq	.1000000	; OSC/4
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _XT_OSC

		TITLE	"Project 'SIMPLE TIMER'"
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

#define DEBUG	0	; 0==FALSE

Start:
		CALL	PowerOnInit
;	CALL	Test
		MOVLW	_Init
		CALL	SetState
Begin:
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
#if 0
Test:
		MOVLW	0ffh
		MOVWF	Port_B
		MOVLW	000h
		MOVWF	Port_A
Test1:
		GOTO	Test1
#endif		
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
_WaitStartState		EQU	1
			GOTO	WaitStartState
_ProcessState		EQU	2
			GOTO	ProcessState
_WaitNextState		EQU	3
			GOTO	WaitNextState
_MaxNumberOfStates	EQU	4

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		CALL	SetInterruptValues
		CALL	EnableInterrupts
		CALL	ClearElapsedTime
		CALL	GetDefaultSetting
		MOVLW	_WaitStartState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
; Get time setting from last valid state in EEPROM
GetDefaultSetting:
		MOVLW	.17		; for testing
		MOVWF	TimeSetting
		RETURN

;--------------------------------------------------------------------
WaitStartState:
; wait until any key is pressed
; show temperature only at this time
;Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone
		MOVF	TimeSetting,w
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

WaitState1:

;--------------------------------------------
		CALL	SelectNone
		MOVF	DisplayDigit0,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;	movlw 5bh
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone

#if 0
	CALL	CheckButtons
	BTFSS	Flag,_Button0_Pressed
	GOTO	ExitWaitStartState
	BTFSS	Flag,_Button1_Pressed
	GOTO	ExitWaitStartState
#endif
	CALL	CheckButtons
	BTFSS	Flag,_Button0_Pressed
	CALL	IncMinute
	BTFSS	Flag,_Button1_Pressed
	CALL	DecMinute

	BTFSS	Flag,_Button0_Pressed
	CALL	ClearElapsedTime
	BTFSS	Flag,_Button1_Pressed
	CALL	ClearElapsedTime

		RETURN
ExitWaitStartState:
; change state
;		MOVLW	_ProcessTime
;		CALL	SetState
; Clear current time
		CLRF	RT_Minute
		CLRF	RT_Second

		CALL	SetTimeTimeout
		CALL	ClearElapsedTime
		RETURN

;--------------------------------------------------------------------
ProcessState:
		BTFSS	Flag,_TimeUpdated	; measure every 5 seconds
		GOTO	ProcessTime1
; clear flag
		BCF	Flag,_TimeUpdated

; Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone

#if DEBUG
		MOVF	RT_Second,w
#else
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

ProcessTime1:
		CALL	SelectNone

		MOVF	DisplayDigit0,w
;
		MOVWF	_LED_Data
		CALL	Select1
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;
		MOVWF	_LED_Data
		CALL	Select0
		CALL	SelectNone

		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	ProcessTimeRet

; change state
#if DEBUG
#else
;		CALL	SetPauseTimeout
;		MOVLW	_Pause1
;		CALL	SetState
#endif
		CALL	ClearElapsedTime
ProcessTimeRet:
		RETURN

;--------------------------------------------------------------------
WaitNextState:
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
		CLRF	TimeSetting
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
		MOVLW	0FFh		; -1
		SUBWF	TimeSetting,w	;xxx
		BTFSS	STATUS,C
		GOTO	DecMinuteRet
		CLRF	TimeSetting
DecMinuteRet:
		RETURN

;--------------------------------------------------------------------
CheckButtons:
		MOVLW	0FFh
		MOVWF	PORTB

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	PORTA		;Set data direction for Port_A
		BCF	STATUS,RP0

		BCF	Flag,_Button0_Pressed
		BTFSS	Port_A,_Button0
		BSF	Flag,_Button0_Pressed

		BCF	Flag,_Button1_Pressed
		BTFSS	Port_A,_Button1
		BSF	Flag,_Button1_Pressed
		
; Reprogram port A for Output
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	PORTA		;Set data direction for Port_A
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
		INCFSZ	RT_Counter0,f
		GOTO	$+2
		INCF	RT_Counter1,f

; 1000000mks=(256*64+9)*61+27
; skip 9 OSC/4 pulses

; halt timer (change input to external pin temporarily)
		BSF	STATUS,RP0	; Bank 1
		BSF	OPTIONREG,5
		BCF	STATUS,RP0	; Bank 1

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1

; enable timer
		BSF	STATUS,RP0	; Bank 1
		BCF	OPTIONREG,5
		BCF	STATUS,RP0	; Bank 0


; compare for
; 1000000/256/64 =61
_RT_Value	EQU	(CLOCK_Freq/D'256'/D'64')
; compare higher bytes
;		MOVLW	HIGH _RT_Value
;		SUBWF	RT_Counter1,w
;		BTFSS	STATUS,Z
;		GOTO	HandleIntTimerOverflow0
; compare lower bytes
		MOVLW	LOW _RT_Value
		SUBWF	RT_Counter0,w
		BTFSS	STATUS,Z
		GOTO	HandleIntTimerOverflow0

		CLRF	RT_Counter0
		CLRF	RT_Counter1

; turn everything off
		MOVLW	0FFh
		MOVWF	PORTA

; skip 27 OSC/4 pulses

; halt timer (change input to external pin temporarily)
		BSF	STATUS,RP0	; Bank 1
		BSF	OPTIONREG,5
		BCF	STATUS,RP0	; Bank 1

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1

;------ additional delay ------
		MOVLW	D'198'		; 185
		MOVWF	int_temp
Skip64:
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		GOTO	$+1		; 2
		NOP			; 1
		DECFSZ	int_temp,f	; 1
		GOTO	Skip64		; 2 =20 mks total
		NOP
;------------------------------
	
; enable timer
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
		BSF	Flag,_TimeUpdated
		RETURN

;--------------------------------------------------------------------
SelectDigit:
		MOVWF	select_temp
		SUBLW	.2		; number of states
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
SelectNone:
		MOVLW	00h
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select0:
		MOVLW	01h
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select1:
		MOVLW	02h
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
		CALL	LED2
		XORLW	0FFh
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

