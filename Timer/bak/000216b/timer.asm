; Date: 16-Feb-2000 23:00 Rev. A
;------------------- Project 'SIMPLE TIMER' --------------------
#define	CLOCK_Freq	(.9216000/4)	; OSC/4
#include <p16F84.inc>        ; processor specific variable definitions
; Status: finished OK
	 __CONFIG   _CP_ON & _WDT_ON & _PWRTE_OFF & _HS_OSC

;		TITLE	""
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

#define DEBUG	0
#define COUNTDOWN	1

Start:
		CALL	DisableInterrupts
		CALL	PowerOnInit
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
_WaitStartState		EQU	1
			GOTO	WaitStartState
_ProcessState		EQU	2
			GOTO	ProcessState
_AutoStopState		EQU	3
			GOTO	AutoStopState
_ManualStopState	EQU	4
			GOTO	ManualStopState
_MaxNumberOfStates	EQU	5

;Set the state specified in W register
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
Init:
			CALL	DisableOutput
			CALL	SetTimeTimeout
			CALL	ClearElapsedTime
			CALL	GetDefaultSetting
			CALL	Convert
			MOVLW	_WaitStartState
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
DisableOutput:
		BCF	RAMportA,_OutputSignal
		GOTO	UpdatePortA

;--------------------------------------------------------------------
EnableOutput:
		BSF	RAMportA,_OutputSignal
		GOTO	UpdatePortA

;--------------------------------------------------------------------
WaitStartState:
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
		CALL	ShowDelay
		CALL	SelectNone
		MOVF	DisplayDigit1,w
;	movlw 5bh
		MOVWF	_LED_Data
		CALL	Select1
		CALL	ShowDelay
		CALL	SelectNone

	CALL	CheckButtons
	BTFSC	Flag,_StartButtonPressed
	GOTO	ExitWaitStartState

	BTFSC	Flag,_PlusButtonPressed
	CALL	IncMinute
	BTFSC	Flag,_MinusButtonPressed
	CALL	DecMinute

; if inc/dec setting then update display info
	BTFSC	Flag,_PlusButtonPressed
	CALL	Convert
	BTFSC	Flag,_MinusButtonPressed
	CALL	Convert

	BTFSC	Flag,_PlusButtonPressed
	CALL	ClearElapsedTime
	BTFSC	Flag,_MinusButtonPressed
	CALL	ClearElapsedTime

	BTFSS	Flag,_EnableEEPROM
	GOTO	WaitStartStateRet

		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	WaitStartStateRet
; if timeout
; compare current time value with EEPROM contents
; if different then update data in EEPROM
		CALL	ClearElapsedTime
	
	CALL	EEPROMread
	SUBWF	TimeSetting,w
	BTFSC	STATUS,Z
	GOTO	WaitStartStateRet
; if data is different
	MOVLW	0x5A		; 
	MOVWF	EnableFlag
	MOVF	TimeSetting,w
	CALL	EEPROMwrite
	CLRF	EnableFlag
WaitStartStateRet:
	RETURN

ExitWaitStartState:
; start button pressed
; change state 
		MOVLW	_ProcessState
		CALL	SetState

		CALL	SetInterruptValues
		CALL	EnableInterrupts
		CLRF	RT_Minute
		CLRF	RT_Second

		CALL	EnableOutput
		CALL	SetTimeTimeout
		CALL	ClearElapsedTime
		RETURN

;--------------------------------------------------------------------
Convert:
; Convert Result (Low byte) to BCD [00.99]
		MOVF	TimeSetting,w
		CALL	Bin2BCD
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
		CALL	DisableOutput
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
		CALL	DisableOutput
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
		MOVLW	0x0E	;'E'
		CALL	LED_DisplayDigit
		CALL	SelectNone
		MOVWF	_LED_Data
		CALL	Select0
		MOVLW	0x00	;'0'
		CALL	LED_DisplayDigit
		CALL	SelectNone
		MOVWF	_LED_Data
		CALL	Select1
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
		MOVWF	PORTB

		BCF	Flag,_StartButtonPressed
		BTFSS	Port_A,_StartButton
		BSF	Flag,_StartButtonPressed
		
		BCF	Flag,_StopButtonPressed
		BTFSS	Port_A,_StopButton
		BSF	Flag,_StopButtonPressed

; Reprogram port A for Input
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	TRISA		;Set data direction for Port_A
		BCF	STATUS,RP0

		BCF	Flag,_PlusButtonPressed
		BTFSC	Port_A,_PlusButton
		BSF	Flag,_PlusButtonPressed

		BCF	Flag,_MinusButtonPressed
		BTFSC	Port_A,_MinusButton
		BSF	Flag,_MinusButtonPressed

; Reprogram port A for Output
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	TRISA		;Set data direction for Port_A
		BCF	STATUS,RP0
	MOVF	RAMportB,w
	MOVWF	Port_B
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
	CLRWDT

		BTFSC	INTCON,RTI_Flag	;	1 if timer overflow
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
		BCF	PORTA,_SelectH
		BCF	PORTA,_SelectL
		CALL	UpdatePortA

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
		BCF	INTCON,RTI_Flag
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
		CLRF	RAMportA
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

; if 'Stop' pressed while powered on then EEPROM update enabled
;;		CALL	CheckButtons
;;		BCF	Flag,_EnableEEPROM
;;		BTFSC	Flag,_StopButtonPressed
		BSF	Flag,_EnableEEPROM

		RETURN

;--------------------------------------------------------------------
SelectNone:
		BCF	RAMportA,_SelectH
		BCF	RAMportA,_SelectL
		CALL	UpdatePortA
		RETURN
Select0:
		BSF	RAMportA,_SelectH
		BCF	RAMportA,_SelectL
		CALL	UpdatePortA
		RETURN
Select1:
		BCF	RAMportA,_SelectH
		BSF	RAMportA,_SelectL
		CALL	UpdatePortA
		RETURN

;--------------------------------------------------------------------
IntSelectNone:
		BCF	RAMportA,_SelectH
		BCF	RAMportA,_SelectL
		CALL	UpdatePortA
		RETURN
IntSelect0:
		BSF	RAMportA,_SelectH
		BCF	RAMportA,_SelectL
		CALL	UpdatePortA
		RETURN
IntSelect1:
		BCF	RAMportA,_SelectH
		BSF	RAMportA,_SelectL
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

