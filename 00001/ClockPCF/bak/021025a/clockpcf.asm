; Date: 25-Oct-2002
;------- Project 'Real-time clock using IC PCF8583(Philips)' -------
; Status: partly operational

#define DEBUG	0
#define CLOCK	D'4194304'
#define COMMON_ANODE	1

			TITLE	"PROJECT"
			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init

			CALL	StartupDelay

			CALL	ReadNVRAM
; check configuration
			MOVF	TimeIndicationTime,w
			IORWF	DateIndicationTime,w
			IORWF	TemperatureIndicationTime,w
			BTFSC	STATUS,Z
			GOTO	InvalidConfigError

; check buttons to enter configuration mode
			CALL	HW_ButtonCheck
			ANDLW	(1<<_SelectButton)|(1<<_CorrectionButton)
			SUBLW	(1<<_SelectButton)|(1<<_CorrectionButton)
			BTFSC	STATUS,Z
			CALL	ProgrammingMode

#if 0
		MOVLW	0x0A
		MOVWF	TimeIndicationTime

		MOVLW	0x00
		MOVWF	DateIndicationTime
		MOVLW	0x0A
		MOVWF	TemperatureIndicationTime
#endif

#if 0
; TEST
		MOVLW	_PCF_Hours
		MOVWF	PCF_Address
		MOVLW	0x05
		MOVWF	PCF_Data
		CALL	WriteByteToPCF
;		CALL	IncMinutesBCD
;		GOTO	$-1
#endif

; Set initial state
			MOVLW	_InitState
			CALL	SetState
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
;			GOTO	Test
			CALL	Branch
			GOTO	MainCycle

;--------------------------------------------------------------------
; Fixed Timing: 16 cycles (including CALL)
Branch:
				MOVLW	_NumberOfStates
				SUBWF	State,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	BranchError		; C=0 if (-)
				MOVF	State,w
				MOVWF	Offset

				MOVLW	LOW Branch_Table1		;
				ADDWF	Offset,f		; Offset is [00..10h]
				MOVLW	HIGH Branch_Table1
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	Offset,w		
				MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_InitState			EQU	0x00
				GOTO	InitState		; 0
_ClockModeState			EQU	0x01
				GOTO	ClockModeState		; 1
_ClockModeSetupState		EQU	0x02
				GOTO	ClockModeSetupState	; 2
_DateModeState			EQU	0x03
				GOTO	DateModeState		; 3
_DateModeSetupState		EQU	0x04
				GOTO	DateModeSetupState	; 4
_MinutesModeState		EQU	0x05
				GOTO	MinutesModeState	; 5
_AlarmModeState			EQU	0x06
				GOTO	AlarmModeState		; 6
_MeasureTemperatureState	EQU	0x07
				GOTO	MeasureTemperatureState		; 3
_ShowTemperatureState		EQU	0x08
				GOTO	ShowTemperatureState		; 3
BranchTable1_End		EQU	$
_NumberOfStates			EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
				MOVLW	_BranchError	; error code
				GOTO	CriticalError
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN

;--------------------------------------------------------------------
MeasureTemperatureState:
; check indication time for temperature
			MOVF	TemperatureIndicationTime,f
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureState00
; if zero time then there's nothing to do for temperature
			MOVLW	_ClockModeState
			CALL	SetState
			GOTO	MeasureTemperatureStateRet
MeasureTemperatureState00:

; Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone
		CALL	GetTemperature

		BTFSS	DSSIGN,7	; check the sign
		GOTO	MeasureTempPlus
; Negative temperarture
		RRF	DSMAG,w
		XORLW	0xFF
		ANDLW	0x7F
		ADDLW	0x01
MeasureTempPlus:
		CALL	Bin2BCD

		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	Digit0
		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	Digit1

		MOVLW	0Ch			; 'C' sign
		CALL	LED_DisplayDigit
		MOVWF	Digit2

		MOVLW	12h			; 'o' sign
		CALL	LED_DisplayDigit
		MOVWF	Digit3


			MOVLW	_ShowTemperatureState
			CALL	SetState

		MOVLW	0xFF
		MOVWF	T_Counter
MeasureTemperatureStateRet:
			RETURN

;--------------------------------------------------------------------
GetTemperature:
			CALL	NEWTEMP
			ADDLW	0
			BTFSC	STATUS,Z
			GOTO	GetTemperature	; NotReady
			RRF	DSMAG,w
			ANDLW	7fh	
			MOVWF	CurrentTemperature
			RETURN

;--------------------------------------------------------------------
ShowTemperatureState:
			MOVF	TemperatureIndicationTime,w
			MOVWF	CurrentIndicationTime
ShowTemperatureStateLoop:
			CALL	SetTemprIndicTimeout
			CALL	ClearElapsedTime
ShowTemperatureStateLoop1:
			CALL	RefreshScreen
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ShowTemperatureStateLoop1

			DECFSZ	CurrentIndicationTime,f
			GOTO	ShowTemperatureStateLoop

			MOVLW	_ClockModeState
			CALL	SetState
ShowTemperatureStateRet:
			RETURN

;--------------------------------------------------------------------
InitState:
			CALL	CheckTimeValidity
			BTFSS	STATUS,Z
			GOTO	InitState01
			MOVLW	_ClockModeState
			CALL	SetState
			GOTO	InitStateRet
InitState01:
; invalid time - initialize it
			CLRF	Seconds
			CLRF	Minutes
			CLRF	Hours
			CLRF	AlarmHours
			CLRF	AlarmMinutes
			CLRF	AlarmSeconds

		MOVF	TimeIndicationTime,f
		BTFSS	STATUS,Z
		GOTO	InitState01a
; if zero indication time then go ahead without setting correct time
		MOVLW	_ClockModeState
		CALL	SetState
		GOTO	InitStateRet
	
InitState01a:

; Show '----' until any button is pressed
			CALL	GetSym_Minus
			CALL	FillScreen
InitState02:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	InitState02a
; Select
InitState02x:
			CALL	CopyRAMtoPCF
;
			BSF	Flag,_SelectButtonFlag
			BCF	Flag,_CorrectionButtonFlag
			MOVLW	_ClockModeSetupState
			CALL	SetState
			GOTO	InitStateRet
InitState02a:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	InitState02b
; Select
			GOTO	InitState02x
InitState02b:
			CALL	RefreshScreen
			GOTO	InitState02
InitStateRet:
			RETURN

;--------------------------------------------------------------------
FillScreen:
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
CopyRAMtoPCF:
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			MOVF	Seconds,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			MOVF	Minutes,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			MOVF	Hours,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_AlarmSeconds
			MOVWF	PCF_Address
			MOVF	AlarmSeconds,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_AlarmMinutes
			MOVWF	PCF_Address
			MOVF	AlarmMinutes,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_AlarmHours
			MOVWF	PCF_Address
			MOVF	AlarmHours,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF
			RETURN

;--------------------------------------------------------------------
; out: Z=1 if time valid
CheckTimeValidity:
			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Hours

			MOVLW	0x24
			SUBWF	Hours,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Minutes

			MOVLW	0x60
			SUBWF	Minutes,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

			MOVLW	0x60
			SUBWF	Seconds,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

; check alarm registers
			MOVLW	_PCF_AlarmSeconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	AlarmSeconds

			MOVLW	0x60
			SUBWF	AlarmSeconds,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

			MOVLW	_PCF_AlarmMinutes
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	AlarmMinutes

			MOVLW	0x60
			SUBWF	AlarmMinutes,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

			MOVLW	_PCF_AlarmHours
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	AlarmHours

			MOVLW	0x24
			SUBWF	AlarmHours,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

			MOVLW	_PCF_Days
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			ANDLW	0x3F			; *
			MOVWF	Days

			MOVLW	0x31+1
			SUBWF	Days,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr

			MOVLW	_PCF_Months
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			ANDLW	0x1F			; *
			MOVWF	Months

			MOVLW	0x12+1
			SUBWF	Months,w
			BTFSC	STATUS,C
			GOTO	CheckTimeValidityErr


			GOTO	ReturnZero
CheckTimeValidityErr:
			MOVLW	0x01
			GOTO	UpdateZeroFlag

;--------------------------------------------------------------------
ClockModeState:
; check indication time for HH:MM mode
			MOVF	TimeIndicationTime,f
			BTFSS	STATUS,Z
			GOTO	ClockModeState00
ClockModeStateExit:
			MOVLW	_DateModeState
			CALL	SetState
			GOTO	ClockModeStateRet
ClockModeState00:
			MOVF	TimeIndicationTime,w
			MOVWF	CurrentIndicationTime
ClockModeStateLoop:
			CALL	SetTimeIndicTimeout
			CALL	ClearElapsedTime
ClockModeStateLoop1:

; check buttons
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeState01
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	ClockModeState02
			BSF	Flag,_SelectButtonFlag
; change state
			MOVLW	_MinutesModeState
			CALL	SetState
			GOTO	ClockModeStateRet
ClockModeState01:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeState01a

			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ClockModeState02
			BSF	Flag,_CorrectionButtonFlag
; Correction
;			CALL	GetSym_n
;			CALL	FillScreen
			BCF	Flag,_CorrectionButtonFlag
; change state
			MOVLW	_ClockModeSetupState
			CALL	SetState
			GOTO	ClockModeStateRet
ClockModeState01a:
			BCF	Flag,_CorrectionButtonFlag
			BCF	Flag,_SelectButtonFlag
			GOTO	ClockModeState03
ClockModeState02:
			BTFSS	Flag,_SelectButtonFlag
			GOTO	ClockModeState03
; Show current mode while "Select" button is pressed
			CALL	GetSym_C
			MOVWF	Digit3
			CALL	GetSym_L
			MOVWF	Digit2
			CALL	GetSym_Space
			MOVWF	Digit1
			MOVWF	Digit0
			CALL	RefreshScreen
			GOTO	ClockModeStateRet
ClockModeState03:

			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Hours

			MOVF	Hours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Hours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			CALL	RefreshScreen

			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Minutes

			MOVF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			CALL	RefreshScreen

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash least significant decimal point
			BTFSS	Seconds,0
			BSF	Digit2,_SegmentH
			BTFSC	Seconds,0
			BCF	Digit2,_SegmentH

			CALL	RefreshScreen
;ClockModeStateFin:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ClockModeStateLoop1

			DECFSZ	CurrentIndicationTime,f
			GOTO	ClockModeStateLoop

			GOTO	ClockModeStateExit
ClockModeStateRet:
			RETURN

;--------------------------------------------------------------------
DateModeState:
; check indication time for dd:mm mode
			MOVF	DateIndicationTime,f
			BTFSS	STATUS,Z
			GOTO	DateModeState00
DateModeStateExit:
			MOVLW	_MeasureTemperatureState
			CALL	SetState
			GOTO	DateModeStateRet
DateModeState00:
			MOVF	DateIndicationTime,w
			MOVWF	CurrentIndicationTime
DateModeStateLoop:
			CALL	SetTimeIndicTimeout
			CALL	ClearElapsedTime
DateModeStateLoop1:

; check buttons
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeState01
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	DateModeState02
			BSF	Flag,_SelectButtonFlag
; change state
			MOVLW	_AlarmModeState
			CALL	SetState
			GOTO	DateModeStateRet
DateModeState01:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeState01a

			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	DateModeState02
			BSF	Flag,_CorrectionButtonFlag
; Correction
;			CALL	GetSym_n
;			CALL	FillScreen
			BCF	Flag,_CorrectionButtonFlag
; change state
			MOVLW	_DateModeSetupState
			CALL	SetState
			GOTO	DateModeStateRet
DateModeState01a:
			BCF	Flag,_CorrectionButtonFlag
			BCF	Flag,_SelectButtonFlag
			GOTO	DateModeState03
DateModeState02:
			BTFSS	Flag,_SelectButtonFlag
			GOTO	DateModeState03
; Show current mode while "Select" button is pressed
			CALL	GetSym_d
			MOVWF	Digit3
			MOVWF	Digit2
			CALL	GetSym_Space
			MOVWF	Digit1
			MOVWF	Digit0
			CALL	RefreshScreen
			GOTO	DateModeStateRet
DateModeState03:

			MOVLW	_PCF_Days
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Days

			MOVF	Days,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Days,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			CALL	RefreshScreen

			MOVLW	_PCF_Months
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			ANDLW	0x1F			; *
			MOVWF	Months

			MOVF	Months,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Months,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			CALL	RefreshScreen

; reading seconds can be removed later (with timing correction)
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

			CALL	RefreshScreen
;DateModeStateFin:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	DateModeStateLoop1

			DECFSZ	CurrentIndicationTime,f
			GOTO	DateModeStateLoop

			GOTO	DateModeStateExit
DateModeStateRet:
			RETURN

;--------------------------------------------------------------------
ClockModeSetupState:
			BCF	Flag,_TimeUpdated
; check buttons
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeSetupState01
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ClockModeSetupState03
; Show current mode while "Select" button is pressed
			CALL	RefreshScreen
			GOTO	ClockModeSetupStateRet
ClockModeSetupState01:
;			BCF	Flag,_CorrectionButtonFlag
			GOTO	ClockModeSetupState03
ClockModeSetupState02:
			GOTO	ClockModeSetupState03
; Correction of minutes
ClockModeSetupState03:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeSetupState03c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ClockModeSetupState03d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	ClockModeSetupState04
ClockModeSetupState03c:
			BCF	Flag,_CorrectionButtonFlag
ClockModeSetupState03d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeSetupState03b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	ClockModeSetupState03a
			BSF	Flag,_SelectButtonFlag

			CALL	IncMinutesBCD
			BSF	Flag,_TimeUpdated

			GOTO	ClockModeSetupState03a
ClockModeSetupState03b:
			BCF	Flag,_SelectButtonFlag
ClockModeSetupState03a:

			MOVF	Hours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Hours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			MOVF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit0
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit1

			CALL	RefreshScreen
			GOTO	ClockModeSetupState03
; Correction of hours
ClockModeSetupState04:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeSetupState04c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ClockModeSetupState04d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	ClockModeSetupState05
ClockModeSetupState04c:
			BCF	Flag,_CorrectionButtonFlag
ClockModeSetupState04d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ClockModeSetupState04b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	ClockModeSetupState04a
			BSF	Flag,_SelectButtonFlag

			CALL	IncHoursBCD
			BSF	Flag,_TimeUpdated

			GOTO	ClockModeSetupState04a
ClockModeSetupState04b:
			BCF	Flag,_SelectButtonFlag
ClockModeSetupState04a:

			MOVF	Hours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Hours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			MOVF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit2
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit3

			CALL	RefreshScreen
			GOTO	ClockModeSetupState04
ClockModeSetupState05:
			CALL	SelectNone	; turn off the LEDs
; if time is not updated then do nothing
			BTFSS	Flag,_TimeUpdated
			GOTO	ClockModeSetupState05a
; clear current seconds
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			MOVLW	0x00
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

; write updated values to RTC
			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			MOVF	Hours,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			MOVF	Minutes,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

ClockModeSetupState05a:
			BSF	Flag,_CorrectionButtonFlag
			MOVLW	_ClockModeState
			CALL	SetState
ClockModeSetupStateRet:
			RETURN

;--------------------------------------------------------------------
DateModeSetupState:
			BCF	Flag,_TimeUpdated
; check buttons
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeSetupState01
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	DateModeSetupState03
; Show current mode while "Select" button is pressed
			CALL	RefreshScreen
			GOTO	DateModeSetupStateRet
DateModeSetupState01:
;			BCF	Flag,_CorrectionButtonFlag
			GOTO	DateModeSetupState03
DateModeSetupState02:
			GOTO	DateModeSetupState03
; Correction of days
DateModeSetupState03:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeSetupState03c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	DateModeSetupState03d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	DateModeSetupState04
DateModeSetupState03c:
			BCF	Flag,_CorrectionButtonFlag
DateModeSetupState03d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeSetupState03b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	DateModeSetupState03a
			BSF	Flag,_SelectButtonFlag

			CALL	IncMonthsBCD
			BSF	Flag,_TimeUpdated

			GOTO	DateModeSetupState03a
DateModeSetupState03b:
			BCF	Flag,_SelectButtonFlag
DateModeSetupState03a:

			MOVF	Days,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Days,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			MOVF	Months,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Months,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit0
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit1

			CALL	RefreshScreen
			GOTO	DateModeSetupState03
; Correction of months
DateModeSetupState04:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeSetupState04c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	DateModeSetupState04d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	DateModeSetupState05
DateModeSetupState04c:
			BCF	Flag,_CorrectionButtonFlag
DateModeSetupState04d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	DateModeSetupState04b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	DateModeSetupState04a
			BSF	Flag,_SelectButtonFlag

			CALL	IncDaysBCD
			BSF	Flag,_TimeUpdated

			GOTO	DateModeSetupState04a
DateModeSetupState04b:
			BCF	Flag,_SelectButtonFlag
DateModeSetupState04a:

			MOVF	Days,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Days,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			MOVF	Months,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Months,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit2
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit3

			CALL	RefreshScreen
			GOTO	DateModeSetupState04
DateModeSetupState05:
			CALL	SelectNone	; turn off the LEDs
; if time is not updated then do nothing
			BTFSS	Flag,_TimeUpdated
			GOTO	DateModeSetupState05a
; write updated values to RTC
			MOVLW	_PCF_Days
			MOVWF	PCF_Address
			MOVF	Days,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_Months
			MOVWF	PCF_Address
			MOVF	Months,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

DateModeSetupState05a:
			BSF	Flag,_CorrectionButtonFlag
			MOVLW	_DateModeState
			CALL	SetState
DateModeSetupStateRet:
			RETURN

;--------------------------------------------------------------------
ProgrammingMode:
			CALL	GetSym_P
			CALL	FillScreen
;
			CALL	ClearElapsedTime
			CALL	SetShowP_Timeout
ProgrammingMode01:
			CALL	RefreshScreen
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ProgrammingMode01
#if 0
			CALL	GetSym_Space
			CALL	FillScreen
;
			CALL	ClearElapsedTime
			CALL	SetShowP_Timeout
ProgrammingMode02:
			CALL	RefreshScreen
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ProgrammingMode02
		GOTO	ProgrammingMode
#endif
#if 1
; check buttons
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState01
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState03
; Show current mode while "Select" button is pressed
			CALL	RefreshScreen
			GOTO	ProgModeSetupStateRet
ProgModeSetupState01:
;			BCF	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState03
ProgModeSetupState02:
			GOTO	ProgModeSetupState03
; Correction of TimeIndicationTime
ProgModeSetupState03:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState03c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState03d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState04
ProgModeSetupState03c:
			BCF	Flag,_CorrectionButtonFlag
ProgModeSetupState03d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState03b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	ProgModeSetupState03a
			BSF	Flag,_SelectButtonFlag

			CALL	IncTimeIndicationTime
			BSF	Flag,_TimeUpdated

			GOTO	ProgModeSetupState03a
ProgModeSetupState03b:
			BCF	Flag,_SelectButtonFlag
ProgModeSetupState03a:

			CALL	GetSym_n
			MOVWF	Digit3

			MOVLW	0x01
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			MOVF	TimeIndicationTime,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	TimeIndicationTime,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit0
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit1

			CALL	RefreshScreen
			GOTO	ProgModeSetupState03
; Correction of DateIndicationTime
ProgModeSetupState04:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState04c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState04d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState05
ProgModeSetupState04c:
			BCF	Flag,_CorrectionButtonFlag
ProgModeSetupState04d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState04b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	ProgModeSetupState04a
			BSF	Flag,_SelectButtonFlag

			CALL	IncDateIndicationTime
			BSF	Flag,_TimeUpdated

			GOTO	ProgModeSetupState04a
ProgModeSetupState04b:
			BCF	Flag,_SelectButtonFlag
ProgModeSetupState04a:

			CALL	GetSym_n
			MOVWF	Digit3

			MOVLW	0x02
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			MOVF	DateIndicationTime,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	DateIndicationTime,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit0
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit1

			CALL	RefreshScreen
			GOTO	ProgModeSetupState04
; Correction of TemprIndicationTime
ProgModeSetupState05:
			CALL	CheckCorrectionButton
			BTFSS	CorrectionButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState05c
; Correction
			BTFSC	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState05d
			BSF	Flag,_CorrectionButtonFlag
			GOTO	ProgModeSetupState06
ProgModeSetupState05c:
			BCF	Flag,_CorrectionButtonFlag
ProgModeSetupState05d:
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ProgModeSetupState05b
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	ProgModeSetupState05a
			BSF	Flag,_SelectButtonFlag

			CALL	IncTemprIndicationTime
			BSF	Flag,_TimeUpdated

			GOTO	ProgModeSetupState05a
ProgModeSetupState05b:
			BCF	Flag,_SelectButtonFlag
ProgModeSetupState05a:

			CALL	GetSym_n
			MOVWF	Digit3

			MOVLW	0x03
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			MOVF	TemperatureIndicationTime,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	TemperatureIndicationTime,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

; Flash the value to be corrected
			CALL	GetSym_Space
		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit0
 		BTFSS	PORTA,_PCF_NotInt
;			BTFSS	Seconds,0
			MOVWF	Digit1

			CALL	RefreshScreen
			GOTO	ProgModeSetupState05
ProgModeSetupState06:
			CALL	SelectNone	; turn off the LEDs
; if time is not updated then do nothing
			BTFSS	Flag,_TimeUpdated
			GOTO	ProgModeSetupState06a
; write updated values to EEPROM
			CALL	WriteNVRAM
ProgModeSetupState06a:
			BSF	Flag,_CorrectionButtonFlag
			MOVLW	_ClockModeState
			CALL	SetState
ProgModeSetupStateRet:
#endif
			RETURN

;--------------------------------------------------------------------
_MaxTimeIndicationTime	EQU	D'30'
IncTimeIndicationTime:
			INCF	TimeIndicationTime,f
			MOVLW	_MaxTimeIndicationTime+1
			SUBWF	TimeIndicationTime,w
			BTFSC	STATUS,C
			CLRF	TimeIndicationTime
			RETURN

;--------------------------------------------------------------------
_MaxDateIndicationTime	EQU	D'30'
IncDateIndicationTime:
			INCF	DateIndicationTime,f
			MOVLW	_MaxDateIndicationTime+1
			SUBWF	DateIndicationTime,w
			BTFSC	STATUS,C
			CLRF	DateIndicationTime
			RETURN

;--------------------------------------------------------------------
_MaxTemprIndicationTime	EQU	D'30'
IncTemprIndicationTime:
			INCF	TemperatureIndicationTime,f
			MOVLW	_MaxTemprIndicationTime+1
			SUBWF	TemperatureIndicationTime,w
			BTFSC	STATUS,C
			CLRF	TemperatureIndicationTime
			RETURN

;--------------------------------------------------------------------
IncMonthsBCD:
			INCF	Months,f
			MOVLW	0x0F
			ANDWF	Months,w
			SUBLW	0x09
			BTFSC	STATUS,C
			GOTO	IncMonthsBCD01
			MOVLW	0x1<<4
			ADDWF	Months,f
			MOVLW	0xF0
			ANDWF	Months,f
IncMonthsBCD01:
			MOVLW	0x12+1
			SUBWF	Months,w
		MOVLW	0x01
			BTFSC	STATUS,C
			MOVWF	Months
			RETURN

;--------------------------------------------------------------------
IncDaysBCD:
			INCF	Days,f
			MOVLW	0x0F
			ANDWF	Days,w
			SUBLW	0x09
			BTFSC	STATUS,C
			GOTO	IncDaysBCD01
			MOVLW	0x1<<4
			ADDWF	Days,f
			MOVLW	0xF0
			ANDWF	Days,f
IncDaysBCD01:
			MOVLW	0x31+1
			SUBWF	Days,w
		MOVLW	0x01
			BTFSC	STATUS,C
			MOVWF	Days
			RETURN

;--------------------------------------------------------------------
IncHoursBCD:
			INCF	Hours,f
			MOVLW	0x0F
			ANDWF	Hours,w
			SUBLW	0x09
			BTFSC	STATUS,C
			GOTO	IncHoursBCD01
			MOVLW	0x1<<4
			ADDWF	Hours,f
			MOVLW	0xF0
			ANDWF	Hours,f
IncHoursBCD01:
			MOVLW	0x24
			SUBWF	Hours,w
			BTFSC	STATUS,C
			CLRF	Hours
			RETURN

;--------------------------------------------------------------------
IncMinutesBCD:
			INCF	Minutes,f
			MOVLW	0x0F
			ANDWF	Minutes,w
			SUBLW	0x09
			BTFSC	STATUS,C
			GOTO	IncMinutesBCD01
			MOVLW	0x1<<4
			ADDWF	Minutes,f
			MOVLW	0xF0
			ANDWF	Minutes,f
IncMinutesBCD01:
			MOVLW	0x60
			SUBWF	Minutes,w
			BTFSC	STATUS,C
			CLRF	Minutes
			RETURN

;--------------------------------------------------------------------
MinutesModeState:
; check buttons
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	MinutesModeState01
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	MinutesModeState02
			BSF	Flag,_SelectButtonFlag
; change state
			MOVLW	_DateModeState
			CALL	SetState
			GOTO	MinutesModeStateRet
MinutesModeState01:
			BCF	Flag,_SelectButtonFlag
MinutesModeState02:
			BTFSS	Flag,_SelectButtonFlag
			GOTO	MinutesModeState03
; Show current mode while "Select" button is pressed
			CALL	GetSym_C
			MOVWF	Digit3
			CALL	GetSym_c
			MOVWF	Digit2
			CALL	GetSym_Space
			MOVWF	Digit1
			MOVWF	Digit0
			CALL	RefreshScreen
			GOTO	MinutesModeStateRet
MinutesModeState03:
			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Minutes

			MOVF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			CALL	RefreshScreen

			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

			MOVF	Seconds,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Seconds,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			CALL	RefreshScreen
MinutesModeStateRet:
			RETURN

;--------------------------------------------------------------------
AlarmModeState:
; check buttons
			CALL	CheckSelectButton
			BTFSS	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	AlarmModeState01
; Select
			BTFSC	Flag,_SelectButtonFlag
			GOTO	AlarmModeState02
			BSF	Flag,_SelectButtonFlag
; change state
			MOVLW	_ClockModeState
			CALL	SetState
			GOTO	AlarmModeStateRet
AlarmModeState01:
			BCF	Flag,_SelectButtonFlag
AlarmModeState02:
; 
			BTFSS	Flag,_SelectButtonFlag
			GOTO	AlarmModeState03
; Show current mode while "Select" button is pressed
			CALL	GetSym_A
			MOVWF	Digit3
			CALL	GetSym_L
			MOVWF	Digit2
			CALL	GetSym_Space
			MOVWF	Digit1
			MOVWF	Digit0
			CALL	RefreshScreen
			GOTO	AlarmModeStateRet
AlarmModeState03:
			MOVF	AlarmHours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	AlarmHours,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

;			CALL	RefreshScreen

			MOVF	AlarmMinutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	AlarmMinutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			CALL	RefreshScreen
AlarmModeStateRet:
			RETURN

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0008	; prevent false detection
_LongPressCount		SET	0x0C00

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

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
		MOVLW	0xFF
		XORWF	PORTB,w
		ANDLW	(1<<_SelectButton)|(1<<_CorrectionButton)
; 1 if a button is pressed
		RETURN

;--------------------------------------------------------------------
Test:
			CLRWDT
		MOVLW	_PCF_Minutes
		MOVWF	PCF_Address
		CALL	ReadByteFromPCF
		MOVWF	Minutes

		MOVLW	_PCF_Seconds
		MOVWF	PCF_Address
		CALL	ReadByteFromPCF
		MOVWF	Seconds

			MOVF	Seconds,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	Seconds,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2

			SWAPF	Minutes,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3

			CALL	RefreshScreen
			GOTO	Test
#if 0
			MOVLW	0x01
			CALL	LED_DisplayDigit
			MOVWF	Digit0
			MOVLW	0x02
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVLW	0x03
			CALL	LED_DisplayDigit
			MOVWF	Digit2
			MOVLW	0x04
			CALL	LED_DisplayDigit
			MOVWF	Digit3
Test1:
			CLRWDT
			CALL	RefreshScreen
			GOTO	Test1
#endif			
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

InvalidConfigError:
			MOVLW	_InvalidConfigError
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	Digit3
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit2
; Display ErrorCode as hex
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0
CriticalError1:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError1

;--------------------------------------------------------------------
RefreshScreen:
			INCF	RefreshCounter,f
			MOVLW	D'4'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'3'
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
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
Refresh0:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	PORTC
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	PORTC
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	PORTC
			CALL	Select2
			RETURN
Refresh3:
			CALL	SelectNone
			MOVF	Digit3,w
			MOVWF	PORTC
			CALL	Select3
			RETURN

SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			CALL	UpdatePortB
			RETURN
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			CALL	UpdatePortB
			RETURN
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			CALL	UpdatePortB
			RETURN
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			CALL	UpdatePortB
			RETURN
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			CALL	UpdatePortB
			RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
				SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
;			BTFSS	ElapsedTimeL,0
;			IORLW	80h		; Set segment H
;			MOVWF	_LED_Data
			RETURN	

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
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
			RETLW	B'00111111'^0xFF		; 0	00
			RETLW	B'00000110'^0xFF		; 1	01
			RETLW	B'01011011'^0xFF		; 2	02
			RETLW	B'01001111'^0xFF		; 3	03
			RETLW	B'01100110'^0xFF		; 4	04
			RETLW	B'01101101'^0xFF		; 5	05
			RETLW	B'01111101'^0xFF		; 6	06
			RETLW	B'00100111'^0xFF		; 7	07
			RETLW	B'01111111'^0xFF		; 8	08
			RETLW	B'01101111'^0xFF		; 9	09
GetSym_A:		RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
GetSym_C:		RETLW	B'00111001'^0xFF		; C	0C
GetSym_d:		RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
GetSym_Space:		RETLW	B'00000000'^0xFF		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^0xFF		; '-'	11
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

GetSym_L:		RETLW	B'00111000'^0xFF		; L
GetSym_n:		RETLW	B'01010100'^0xFF		; n
GetSym_c:		RETLW	B'01011000'^0xFF		; c
GetSym_P:		RETLW	B'01110011'^0xFF		; 'P'

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN


;--------------------------------------------------------------------
; PCF8583 registers description
_PCF_ControlReg		EQU	0x00	; initialized by 0x00
_Reg0_TimerFlag		EQU	0x0
_Reg0_AlarmFlag		EQU	0x1
_Reg0_AlarmEnable	EQU	0x2
_Reg0_MaskFlag		EQU	0x3
_Reg0_FuncMode		EQU	0x4

_PCF_SecondsRT		EQU	0x01	; 1/10, 1/100th sec
_PCF_Seconds		EQU	0x02
_PCF_Minutes		EQU	0x03
_PCF_Hours		EQU	0x04
_PCF_Days		EQU	0x05
_PCF_Months		EQU	0x06
_PCF_AlarmSeconds	EQU	0x0A
_PCF_AlarmMinutes	EQU	0x0B
_PCF_AlarmHours		EQU	0x0C

; COMMANDS
_PCF_READ		EQU	B'10100001'	; SLAVE address (bit1=A0=0)
_PCF_WRITE		EQU	B'10100000'	; SLAVE address (bit1=A0=0)

;--------------------------------------------------------------------
; in: PCF_Address
; out: PCF_Data
ReadByteFromPCF:
			CALL	PCF_Start	; start bit

			MOVLW	_PCF_WRITE
			CALL	SendPCF_Command

			CALL	CheckPCF_Ack
			BTFSS	STATUS,Z
			GOTO	PCF_NoAckError

; send address
			MOVF	PCF_Address,w
			CALL	SendPCF_Command
			CALL	CheckPCF_Ack
			BTFSS	STATUS,Z
			GOTO	PCF_NoAckError

			CALL	PCF_Start	; start bit

			MOVLW	_PCF_READ
			CALL	SendPCF_Command

			CALL	CheckPCF_Ack
			BTFSS	STATUS,Z
			GOTO	PCF_NoAckError

;			CALL	SetDataDirPCFtoPIC
			CALL	GetPCF_Data8
			CALL	CheckPCF_Ack	; there's no ACK this time
			CALL	PCF_Stop		; stop bit
			MOVF	PCF_Data,w
			RETURN

;--------------------------------------------------------------------
; in: PCF_Address
; in: PCF_Data
WriteByteToPCF:
			CALL	PCF_Start	; start bit

			MOVLW	_PCF_WRITE
			CALL	SendPCF_Command

			CALL	CheckPCF_Ack
			BTFSS	STATUS,Z
			GOTO	PCF_NoAckError

; send address
			MOVF	PCF_Address,w
			CALL	SendPCF_Command
			CALL	CheckPCF_Ack
			BTFSS	STATUS,Z
			GOTO	PCF_NoAckError

; send data
			MOVF	PCF_Data,w
			CALL	SendPCF_Command
			CALL	CheckPCF_Ack
			BTFSS	STATUS,Z
			GOTO	PCF_NoAckError

			CALL	CheckPCF_Ack
			CALL	PCF_Stop		; stop bit
			MOVF	PCF_Data,w
			RETURN

;--------------------------------------------------------------------
PCF_NoAckError:
			MOVLW	_PCF_NoAckError
			GOTO	CriticalError

;--------------------------------------------------------------------
; out: PCF_Data
GetPCF_Data8:
			CALL	SetDataDirPCFtoPIC
			CALL	PCF_SetData
; get bits 0..7
			CLRF	PCF_Data
			MOVLW	0x08
			MOVWF	ByteCounter
GetPCF_Data8a:
			BCF	STATUS,C
			RLF	PCF_Data,f

			CALL	PCF_SetClock

			BTFSC	PORTA,_PCF_SDA	; 
			BSF	PCF_Data,0

			CALL	PCF_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetPCF_Data8a
			GOTO	SetDataDirPICtoPCF

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendPCF_Command:
			MOVWF	PCF_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendPCF_Cmd01:
			BTFSS	PCF_Command,7
			CALL	PCF_ResetData
			BTFSC	PCF_Command,7
			CALL	PCF_SetData
			RLF	PCF_Command,f
			CALL	PCF_SetClock
			CALL	PCF_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendPCF_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckPCF_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirPCFtoPIC
			CALL	PCF_SetData

			CALL	PCF_SetClock
			BTFSS	PORTA,_PCF_SDA
			BSF	Flag,_Success
			CALL	PCF_ResetClock
			CALL	SetDataDirPICtoPCF
			BTFSC	Flag,_Success
			GOTO	ReturnZero
;CheckPCF_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag
ReturnZero:
			ANDLW	0x00
			RETURN
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN
;--------------------------------------------------------------------
SetDataDirPICtoPCF:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirPCFtoPIC:
; set data bit for IN (from the PCF)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
PCF_Start:
			CALL	SetDataDirPICtoPCF
			CALL	PCF_SetData
;;			CALL	PCF_ResetClock

			CALL	PCF_SetClock
			CALL	PCF_ResetData		; data line goes low
							; during high clock
			CALL	PCF_Delay
			CALL	PCF_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
PCF_Stop:
			CALL	SetDataDirPICtoPCF
			CALL	PCF_ResetData
			CALL	PCF_SetClock
			CALL	PCF_SetData		; data line goes high
							; during high clock
			CALL	PCF_Delay
			CALL	PCF_ResetClock

			RETURN

;--------------------------------------------------------------------
PCF_SetData:
			BSF	RAMportA,_PCF_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
PCF_ResetData:
			BCF	RAMportA,_PCF_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
PCF_SetClock:
			BSF	RAMportA,_PCF_SCL
			CALL	UpdatePortA
			GOTO	PCF_Delay

;--------------------------------------------------------------------
PCF_ResetClock:
			BCF	RAMportA,_PCF_SCL
			CALL	UpdatePortA
			GOTO	PCF_Delay

;--------------------------------------------------------------------
PCF_Delay:
#if CLOCK<D'6400000'
; 16 clocks to reduce max. frequency to 100KHz
#else
	ERROR	"Unsupported clock value"
#endif
;			GOTO	$+1
;			GOTO	$+1
;			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
Init:
; initialize variables for buttons checking routines

			MOVLW	(((1<<_ButtonPressed)|(1<<_ButtonCurrentlyPressed)|(1<<_ButtonReleased)|(1<<_ButtonTimeout))^0xFF)&0xF0
			MOVWF	SelectButtonStage
			MOVWF	CorrectionButtonStage

			CALL	ClearSelectButtonCounter
			CALL	ClearCorrectionButtonCounter
; other variables
			BCF	Flag,_SelectButtonFlag
			RETURN

;--------------------------------------------------------------------
; Delay about 1 sec (about 1048576 commands = 256*256*16)
StartupDelay:
			MOVLW	0x00
			MOVWF	DelayVal01
StartupDelay00:
			MOVLW	0x00
			MOVWF	DelayVal02
StartupDelay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	StartupDelay01	; *16
			DECFSZ	DelayVal01,f
			GOTO	StartupDelay00
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1

; initialize ports
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables
			CLRF	RefreshCounter
			RETURN

;--------------------------------------------------------------------
_ShowP_Timeout		EQU	D'11111'*2	; about 1*2 sec
SetShowP_Timeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_ShowP_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ShowP_Timeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_TimeIndicTimeout		EQU	D'133'	; about 1 sec
SetDateIndicTimeout:
SetTimeIndicTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_TimeIndicTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_TimeIndicTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_TemprIndicTimeout		EQU	D'11370'	; about 1 sec
SetTemprIndicTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_TemprIndicTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_TemprIndicTimeout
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
ReadNVRAM:
#if 1
			MOVLW	EE_Buffer
			MOVWF	FSR
			CLRF	EE_Address
; check for signature
			CALL	EE_Read
			MOVWF	INDF
			SUBLW	0x55
			BTFSS	STATUS,Z
			GOTO	SignatureError
			INCF	FSR,f
			INCF	EE_Address,f
			CALL	EE_Read
			MOVWF	INDF
			SUBLW	0xAA
			BTFSS	STATUS,Z
			GOTO	SignatureError
			INCF	FSR,f
			INCF	EE_Address,f
ReadNVRAM_01:
			CALL	EE_Read
			MOVF	EE_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	EE_Address,f
			MOVLW	_EE_BufferLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	ReadNVRAM_01
			RETURN
SignatureError:
; reinitialize EEPROM with default settings
; prepare buffer
			MOVLW	EE_Buffer
			MOVWF	FSR
; set signature
			MOVLW	0x55
			MOVWF	INDF
			INCF	FSR,f

			MOVLW	0xAA
			MOVWF	INDF
;
			MOVLW	TimeIndicationTime
			MOVWF	FSR
			MOVLW	_DefaultTimeIndicationTime
			MOVWF	INDF
;
			MOVLW	DateIndicationTime
			MOVWF	FSR
			MOVLW	_DefaultDateIndicationTime
			MOVWF	INDF
;
			MOVLW	TemperatureIndicationTime
			MOVWF	FSR
			MOVLW	_DefaultTemprIndicationTime
			MOVWF	INDF

			CALL	WriteNVRAM
#endif
			RETURN

;--------------------------------------------------------------------
WriteNVRAM:
#if 1
; for visual confirmation
;;			CALL	RedLEDon
;			CALL	Delay40ms
#endif
;			CALL	RedLEDoff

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
			MOVLW	_EE_BufferLength
			SUBWF	EE_Address,w
			BTFSS	STATUS,Z
			GOTO	WriteNVRAM_01

			GOTO	WriteNVRAM_Ret
WriteNVRAM_Error:
			MOVLW	_EE_WriteError
			GOTO	CriticalError
WriteNVRAM_Ret:
			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC16F873
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP1	; bank 2
			MOVWF	EEADR
			BCF	STATUS,RP0
			BCF	STATUS,RP1	; bank 0
			MOVF	EE_Data,w
			BSF	STATUS,RP1	; bank2
			MOVWF	EEDATA
			BSF	STATUS,RP0	; bank 3
; write procedure
			BCF	EECON1,EEPGD	; select data memory
			BSF	EECON1,WREN	; enable write

;			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1,WR	; check if write complete
			GOTO	EE_WriteW
;			BTFSS	PIR2,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP1	; set bank 
			BCF	STATUS,RP0	; set bank 0
			BCF	PIR2,EEIF
			BSF	STATUS,RP1	; bank2
			BCF	EECON1,WREN	; disable write
			BCF	STATUS,RP1	; bank0
			RETURN

;--------------------------------------------------------------------
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP1
			BCF	STATUS,RP0	; bank 2
			MOVWF	EEADR
			BSF	STATUS,RP0	; bank 3
			BCF	EECON1,EEPGD	; point to data memory
			BSF	EECON1,RD
			BCF	STATUS,RP0	; bank 2
			MOVF	EEDATA,w
			BCF	STATUS,RP1	; bank 0
			MOVWF	EE_Data		;
			RETURN

#if 0
;--------------------------------------------------------------------
; out: Z=0 if error
DS1820_Reset:
			CALL	SetDataDirPICtoDS
; 			
			BCF	RAMportB,_DS1820
			CALL	UpdatePortB
			CALL	Delay720mks	; min 480, max 960

			CALL	SetDataDirDStoPIC
; wait 15..60mks [60]
; Presense pulse 60..240mks [150]
			CALL	Delay210mks
; should be low
			BTFSC	PORTB,_DS1820
			GOTO	DS1820_ResetErr
			CALL	Delay180mks

			GOTO	ReturnZero
DS1820_ResetErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
SetDataDirDStoPIC:
; set data bit for IN (from the DS1820)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoDS:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_B1
			MOVWF	PORTB		; TRISB
			BCF	STATUS,RP0	; select bank 0
			RETURN
#endif

;--------------------------------------------------------------------
DSBIT			EQU	_DS1820
;++++++++++++++++++++++++++++++++++++++++++++++++++++++
; The following code was modified a little from the original
; (see below)

;http://www.thepicarchive.cwc.net/ds1820.asm
;--------------------------------------------------------------------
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
;--------------------------------------------------------------------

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
	

;--------------------------------------------------------------------

	;	DS1820 MACROS

DQLOW:	MACRO
	BCF	PORTB,DSBIT	; DQ BIT READY LO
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


;--------------------------------------------------------------------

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
		MOVF	PORTB,W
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
		BSF	PORTB,DSBIT	; DQ HI IF BIT WAS 1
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
		MOVF	PORTB,W
;		CALL	EnableInterrupts
		ANDLW	1 << DSBIT	; ->0 IF DATA BIT LOW
		ADDLW	.255		; C IF W > 0
		RRF	TMP2,f
		PAUSE	.60
		DECFSZ	TMP1,f
		GOTO	DSRXLP
		MOVF	TMP2,W
		RETURN
;--------------------------------------------------------------------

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

			END
