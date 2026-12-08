; Date: 15-Jan-2000 23:00 Rev. A
;------------------- Project 'REAL TIME CLOCK' --------------------
; F=4MHz
#define	CLOCK_Freq	.1000000	; OSC/4
#include <p16F84.inc>        ; processor specific variable definitions
#define COMMON_ANODE 1
	 __CONFIG   _CP_ON & _WDT_OFF & _PWRTE_ON & _XT_OSC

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

#define DEBUG	1	; 0==FALSE

Start:
		CALL	PowerOnInit
		MOVLW	_Init
		CALL	SetState
Begin:
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
ShowDelay:
		MOVWF	DelayTemp
		MOVLW	.100
		MOVWF	DelayValue
Dly1:		DECFSZ	DelayValue,f
		GOTO	Dly1
		MOVF	DelayTemp,w
		RETURN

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
_ShowTime		EQU	1
			GOTO	ShowTime
_WaitState		EQU	2
			GOTO	WaitState
_MaxNumberOfStates	EQU	3

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		CALL	SetInterruptValues
		CALL	EnableInterrupts
		CLRF	TempCounter
		MOVLW	_WaitState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
WaitState:
; wait until any key is pressed
; this is to avoid displaying incorrect time after power failures
;Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2

		MOVLW	_MinusSign		; '-'
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3

WaitState1:
		CALL	SelectNone

;--------------------------------------------
		CALL	SelectNone
		MOVF	DisplayDigit0,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select3
		CALL	ShowDelay
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;	movlw 5bh
		MOVWF	_LED_Data
		CALL	Select2
		CALL	ShowDelay
		CALL	SelectNone
		MOVF	DisplayDigit2,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select1
		CALL	ShowDelay
		CALL	SelectNone
		MOVF	DisplayDigit3,w
;	movlw 0ffh
		MOVWF	_LED_Data
		CALL	Select0
		CALL	ShowDelay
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

		RETURN

;--------------------------------------------------------------------
ShowTime:
		BTFSS	Flag,_TimeUpdated	; measure every 5 seconds
		GOTO	ShowTime1
; clear flag
		BCF	Flag,_TimeUpdated

; Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone

#if !DEBUG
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

#if !DEBUG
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


; change state
#if DEBUG
#else
#endif
ShowTimeRet:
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
; Hours overflow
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
#if COMMON_ANODE
		BTFSS	Port_A,_Button0
#else
		BTFSC	Port_A,_Button0
#endif
		BSF	Flag,_Button0_Pressed

		BCF	Flag,_Button1_Pressed
#if COMMON_ANODE
		BTFSS	Port_A,_Button1
#else
		BTFSC	Port_A,_Button1
#endif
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
		CALL	SelectNone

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
		INCF	RT_Hour,f
		MOVLW	.24
		SUBWF	RT_Hour,w
		BTFSS	STATUS,C
		GOTO	HandleIntTimerOverflow0
; hours overflow
		CLRF	RT_Hour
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
SelectNone:
#if COMMON_ANODE
		MOVLW	0x00
#else
		MOVLW	0FFh
#endif
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select0:
#if COMMON_ANODE
		MOVLW	0x01
#else
		MOVLW	0xFE
#endif
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select1:
#if COMMON_ANODE
		MOVLW	0x02
#else
		MOVLW	0FDh
#endif
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select2:
#if COMMON_ANODE
		MOVLW	0x04
#else
		MOVLW	0xFB
#endif
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select3:
#if COMMON_ANODE
		MOVLW	0x08
#else
		MOVLW	0F7h
#endif
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN

Select4:
#if COMMON_ANODE
		MOVLW	0x10
#else
		MOVLW	0EFh
#endif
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


		END

