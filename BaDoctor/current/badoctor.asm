; Date: 2003-0331a
;------- Project 'ClimaAnlage' -------
; Status: in progress

#define CLOCK	D'8000000'
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F870
#include <p16F870.inc>        ; processor specific variable definitions
		__CONFIG _CP_ALL & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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
			CALL	PowerOnDelay

			CALL	Init

			CALL	ReadTimeBufferFromPCF
			CALL	ReadFlagsFromPCF

			MOVLW	_InitState
			CALL	SetState
;--------------------------------------------------------------------
MainCycle:

			CLRWDT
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
_InitState		EQU	0x00
			GOTO	InitState		; 0
_WaitState		EQU	0x01
			GOTO	WaitState		; 1
_MainState		EQU	0x02
			GOTO	MainState		; 2
_SetTimeState		EQU	0x03
			GOTO	SetTimeState		; 3
_SetAlarmTimeState	EQU	0x04
			GOTO	SetAlarmTimeState		; 3
_AlarmActivatedState	EQU	0x05
			GOTO	AlarmActivatedState		; 3
_ProgramModeState	EQU	0x06
			GOTO	ProgramModeState		; 3
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
ReadTimeBufferFromPCF:
			MOVLW	TimeBuffer
			MOVWF	FSR
			MOVLW	_NumberOfStages
			MOVWF	Offset

			MOVLW	_PCF_TimeBuffer
			MOVWF	PCF_Address
ReadTimeBuffer01:
			CALL	ReadByteFromPCF
			MOVF	PCF_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	PCF_Address,f

			CALL	ReadByteFromPCF
			MOVF	PCF_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	PCF_Address,f

			CALL	ReadByteFromPCF
			MOVF	PCF_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	PCF_Address,f

			CALL	ReadByteFromPCF
			MOVF	PCF_Data,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	PCF_Address,f

			DECFSZ	Offset,f
			GOTO	ReadTimeBuffer01
; verify data
			MOVLW	TimeBuffer
			MOVWF	FSR
			MOVLW	_NumberOfStages
			MOVWF	Offset
ReadTimeBuffer02:
			CALL	IsIntervalSet
			DECFSZ	Offset,f
			GOTO	ReadTimeBuffer02

			RETURN

;--------------------------------------------------------------------
InitState:
			BCF	Flag,_PowerOn
			BCF	Flag,_PowerOnAuto
			CALL	DisableOut

			CLRF	CurrentStageNumber

			CALL	GetPCF_Hours
			CALL	GetPCF_Minutes
			MOVF	Hours,w
			IORWF	Minutes,w
			BTFSS	STATUS,Z
			GOTO	InitState01

			MOVLW	_WaitState
			CALL	SetState
			GOTO	InitStateRet
InitState01:
			MOVLW	_MainState
			CALL	SetState
;			GOTO	InitStateRet
InitStateRet:
			CALL	ClearInterruptCondition
			RETURN

;--------------------------------------------------------------------
WaitState:
			BTFSS 	Flag,_IntComplete
			GOTO	WaitState01
; check for _TV_Video
			MOVLW	_TV_Video
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	WaitState01R0

			CALL	CheckStdButton
			GOTO	WaitState01R
WaitState01R0:
; reset time
			CLRF	TempHours
			CLRF	TempMinutes
			CALL	CopyTempTimeToPCF
; change state
			MOVLW	_SetTimeState
			CALL	SetState
WaitState01R:
			CALL	ClearInterruptCondition
WaitState01:
; show '--.--'
			MOVLW	_MinusSign
			CALL	LED_DisplayDigit
			MOVWF	Digit0
			MOVWF	Digit1
			MOVWF	Digit2
			MOVWF	Digit3

			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit4
			MOVWF	Digit5

			CALL	GetPCF_Seconds

; Flash least significant decimal point
			BTFSS	Seconds,0
			BSF	Digit2,_SegmentH
			BTFSC	Seconds,0
			BCF	Digit2,_SegmentH

			CALL	RefreshScreen
WaitStateRet:
			RETURN

;--------------------------------------------------------------------
ClearInterruptCondition:
			BCF 	Flag,_IntComplete	; reset flag
			GOTO	EnableInterrupts

;--------------------------------------------------------------------
MainState:
			BTFSS 	Flag,_IntComplete
			GOTO	MainState01
; check for P_MODE
			MOVLW	_P_Mode
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	MainState01b
; check for _Sleep
			MOVLW	_Sleep
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	MainState01c
; check for _ChannelPlus10
			MOVLW	_ChannelPlus10
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	MainState01d
; check for _Recall
			MOVLW	_Recall
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	MainState01e
; check for _TV_Video
			MOVLW	_TV_Video
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	MainState01R0

			CALL	CheckPowerButton
			CALL	CheckMuteButton
			CALL	CheckStdButton
			GOTO	MainState01R
; program mode
MainState01b:
; change state
			MOVLW	_ProgramModeState
			CALL	SetState
			GOTO	MainState01R
MainState01c:
			MOVLW	(1<<_ShowSeconds)
			XORWF	Flag1,f
			CALL	WriteFlagsToPCF
			GOTO	MainState01R
MainState01d:
			MOVLW	_SetAlarmTimeState
			CALL	SetState
			GOTO	MainState01R
MainState01e:
			CALL	ToggleAlarmOnFlag
			GOTO	MainState01R
MainState01R0:
			MOVLW	_SetTimeState
			CALL	SetState
			GOTO	MainState01R
MainState01R:
			CALL	ClearInterruptCondition
MainState01:
			BTFSC	Flag1,_ShowSeconds
			GOTO	MainState01x
; normal mode
			CALL	ShowOperatingMode
; show current time
			CALL	GetPCF_Hours

			MOVF	Hours,w
			CALL	DataToLED_32

; Flash least significant decimal point
			BTFSS	Seconds,0
			BSF	Digit2,_SegmentH
			BTFSC	Seconds,0
			BCF	Digit2,_SegmentH

			CALL	RefreshScreen

			CALL	GetPCF_Minutes

			MOVF	Minutes,w
			CALL	DataToLED_10
			GOTO	MainState01y
; show seconds mode
; hh.mm.ss
MainState01x:
; show current time
			CALL	GetPCF_Hours

			MOVF	Hours,w
			CALL	DataToLED_54

; Flash least significant decimal point
			BTFSS	Seconds,0
			BSF	Digit4,_SegmentH
			BTFSC	Seconds,0
			BCF	Digit4,_SegmentH
			CALL	RefreshScreen

			CALL	GetPCF_Minutes

			MOVF	Minutes,w
			CALL	DataToLED_32
			BCF	Digit2,_SegmentH

			MOVF	Seconds,w
			CALL	DataToLED_10

			GOTO	MainState01y
MainState01y:
			CALL	CheckAlarmTime
			BTFSS	Flag1,_AlarmOccured
			GOTO	MainState01z
			MOVLW	_AlarmActivatedState
			CALL	SetState
MainState01z:

			CALL	RefreshScreen

			CALL	CheckOnOffTime		; updates relay also

			CALL	GetPCF_Seconds

			CALL	RefreshScreen
			RETURN

;--------------------------------------------------------------------
; out: Flag1,_AlarmOccured
CheckAlarmTime:
			BCF	Flag1,_AlarmOccured

			BTFSC	Flag1,_AlarmOn
			GOTO	CheckAlarmTime01
; Alarm not activated
			GOTO	CheckAlarmTimeRet
CheckAlarmTime01:
; verify event only once on time change
		BTFSS	Flag,_MinutesChanged
		GOTO	CheckAlarmTimeRet
; compare real time and alarm time
			MOVF	AlarmHours,w
			SUBWF	Hours,w
			BTFSS	STATUS,Z
			GOTO	CheckAlarmTimeRet
			MOVF	AlarmMinutes,w
			SUBWF	Minutes,w
			BTFSS	STATUS,Z
			GOTO	CheckAlarmTimeRet
; got alarm condition
			BSF	Flag1,_AlarmOccured
CheckAlarmTimeRet:
			RETURN

;--------------------------------------------------------------------
AlarmActivatedState:
			MOVLW	D'200'
			MOVWF	LoopCounter
; remember LED brightness
		BCF	Flag1,_HalfBrightKeep
		BTFSC	Flag1,_HalfBright
		BSF	Flag1,_HalfBrightKeep
; set brightness
		BCF	Flag1,_HalfBright

AlarmActivatedStateB:
			BTFSS 	Flag,_IntComplete
			GOTO	AlarmActivatedState01
; check for any valid key (not 0xFF)
			MOVLW	0xFF
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	AlarmActivatedState01R
; return to main mode
			MOVLW	_MainState
			CALL	SetState
AlarmActivatedState01R:
			CALL	ClearInterruptCondition
			GOTO	AlarmActivatedStateRet
AlarmActivatedState01:
			CALL	GetPCF_Seconds
			CALL	RefreshScreen
		CALL	AlarmSub01

			CALL	GetPCF_Minutes
			CALL	RefreshScreen
		CALL	AlarmSub01

		BTFSS	Flag,_MinutesChanged
		GOTO	AlarmActivatedStateB
; return to main mode upon timeout
			MOVLW	_MainState
			CALL	SetState
AlarmActivatedStateRet:
; restore LED brightness
		BCF	Flag1,_HalfBright
		BTFSC	Flag1,_HalfBrightKeep
		BSF	Flag1,_HalfBright
			RETURN

;--------------------------------------------------------------------
AlarmSub01:
		BTFSS	Seconds,0
		GOTO	AlarmActivatedState02
		MOVLW	_SpaceSign
		CALL	LED_DisplayDigit
		MOVWF	Digit0
		MOVWF	Digit1
		MOVWF	Digit2
		MOVWF	Digit3
		MOVWF	Digit4
		MOVWF	Digit5
		GOTO	AlarmActivatedState02a
AlarmActivatedState02:
		MOVLW	0x0A
		CALL	LED_DisplayDigit
		MOVWF	Digit5
		MOVLW	_L_Sign
		CALL	LED_DisplayDigit
		MOVWF	Digit4
		MOVF	Hours,w
		CALL	DataToLED_32
		MOVF	Minutes,w
		CALL	DataToLED_10
AlarmActivatedState02a:

			MOVLW	D'100'
			SUBWF	LoopCounter,w
			BTFSS	STATUS,C
			CALL	UpdateSpeaker

			MOVLW	D'200'
			DECF	LoopCounter,f
			BTFSC	STATUS,Z
			MOVWF	LoopCounter
			RETURN

;--------------------------------------------------------------------
UpdateSpeaker:
			MOVLW	(1<<_Speaker)
			XORWF	Flag1,f
			BTFSS	Flag1,_Speaker
			GOTO	UpdateSpeaker01
			BCF	RAMportA,_Spk0
			BSF	RAMportA,_Spk1
			GOTO	UpdateSpeaker02
UpdateSpeaker01:
			BSF	RAMportA,_Spk0
			BCF	RAMportA,_Spk1
			NOP
UpdateSpeaker02:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
; in: Hours, Minutes
; in: Buffer[(2+2)*_NumberOfStages]
; out: Flag,_PowerOnAuto
CheckOnOffTime:
			BTFSC	Flag,_ProgramOperatingMode
			GOTO	CheckOnOffTime01
; program mode not activated
;			BCF	Flag,_PowerOnAuto
			GOTO	CheckOnOffTimeRet
CheckOnOffTime01:
; program mode is active
; reset result by default
;			BCF	Flag,_PowerOnAuto

		BTFSS	Flag,_MinutesChanged
		GOTO	CheckOnOffTimeRet
		BCF	Flag,_MinutesChanged
			CLRF	ByteCounter	; interval number
CheckOnOffTime02:
			MOVLW	TimeBuffer
			MOVWF	FSR
			MOVF	ByteCounter,w
			ADDWF	ByteCounter,w
			ADDWF	ByteCounter,w
			ADDWF	ByteCounter,w
			ADDWF	FSR,f		; we have begin addr of current interval
; verify if current interval is inactive (00:00-00:00)
			MOVF	INDF,w
			INCF	FSR,f
			IORWF	INDF,w
			INCF	FSR,f
			IORWF	INDF,w
			INCF	FSR,f
			IORWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	CheckOnOffTime02a	; inactive interval
			DECF	FSR,f
			DECF	FSR,f
			DECF	FSR,f
; check ON time
			MOVF	Hours,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckOnOffTime02_NE1
			INCF	FSR,f
			MOVF	Minutes,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckOnOffTime02_NE2
; ON time verified OK
			BSF	Flag,_PowerOnAuto
			GOTO	CheckOnOffTime02_NE2
CheckOnOffTime02_NE1:
			INCF	FSR,f
CheckOnOffTime02_NE2:
			INCF	FSR,f
; check OFF time
			MOVF	Hours,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckOnOffTime03_NE1
			INCF	FSR,f
			MOVF	Minutes,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckOnOffTime03_NE2
; OFF time verified OK
			BCF	Flag,_PowerOnAuto
			GOTO	CheckOnOffTime03_NE2
CheckOnOffTime03_NE1:
			INCF	FSR,f
CheckOnOffTime03_NE2:
			INCF	FSR,f
CheckOnOffTime02a:
			INCF	ByteCounter,f
			MOVLW	_NumberOfStages
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	CheckOnOffTime02
; update relay according to Flag,_PowerOnAuto
			BTFSC	Flag,_PowerOnAuto
			CALL	EnableOut
			BTFSS	Flag,_PowerOnAuto
			CALL	DisableOut
; set _PowerOn flag equal to _PowerOnAuto Flag
			BTFSC	Flag,_PowerOnAuto
			BSF	Flag,_PowerOn
			BTFSS	Flag,_PowerOnAuto
			BCF	Flag,_PowerOn
CheckOnOffTimeRet:
			RETURN

;--------------------------------------------------------------------
SetTimeState:
; read current time to TempHours, TempMinutes
			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	TempHours

			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	TempMinutes

			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit4
			MOVWF	Digit5

			MOVLW	_TV_Video
			MOVWF	ExitCode
			CALL	ReadTempTime
			BTFSC	Flag1,_TimeModified
			CALL	CopyTempTimeToPCF
			MOVLW	_MainState
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
SetAlarmTimeState:
; read current time to TempHours, TempMinutes
			MOVF	AlarmHours,w
			MOVWF	TempHours

			MOVF	AlarmMinutes,w
			MOVWF	TempMinutes

			MOVLW	0x0A
			CALL	LED_DisplayDigit
			MOVWF	Digit5
			MOVLW	_L_Sign
			CALL	LED_DisplayDigit
			MOVWF	Digit4

			MOVLW	_ChannelPlus10
			MOVWF	ExitCode
			CALL	ReadTempTime
			BTFSS	Flag1,_TimeModified
			GOTO	SetAlarmTimeState01
; copy TempTime to AlarmTime
			MOVF	TempHours,w
			MOVWF	AlarmHours
			MOVF	TempMinutes,w
			MOVWF	AlarmMinutes
			CALL	WriteAlarmTimeToPCF
SetAlarmTimeState01:
			MOVLW	_MainState
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
ToggleAlarmOnFlag:
			MOVLW	(1<<_AlarmOn)
			XORWF	Flag1,f

			MOVLW	D'02'
			MOVWF	LoopCounter
ToggleAlarmOnFlag01:
			MOVLW	_MinusSign
			BTFSC	Flag1,_AlarmOn
			MOVLW	0x0A
			CALL	LED_DisplayDigit
			MOVWF	Digit5
			MOVLW	_MinusSign
			BTFSC	Flag1,_AlarmOn
			MOVLW	_L_Sign
			CALL	LED_DisplayDigit
			MOVWF	Digit4

			CALL	GetPCF_Seconds

			MOVF	AlarmHours,w
			CALL	DataToLED_32

			MOVF	AlarmMinutes,w
			CALL	DataToLED_10

			CALL	RefreshScreen

			BTFSS	Flag,_SecondsChanged
			GOTO	ToggleAlarmOnFlag01
			DECFSZ	LoopCounter,f
			GOTO	ToggleAlarmOnFlag01

			CALL	WriteFlagsToPCF

			RETURN

;--------------------------------------------------------------------
; out: TempHours, TempMinutes
; out: Flag1,_TimeModified
ReadTempTime:
			BCF	Flag,_Return
			BCF	Flag1,_TimeModified
SetTimeState02:
; Set START TIME interval number BEGIN 0
			BTFSS 	Flag,_IntComplete
			GOTO	SetTimeState02m
; check for Exit
			MOVF	ExitCode,w
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState02R0
; check for _VolumeUp
			MOVLW	_VolumeUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState02bm
; check for _VolumeDown
			MOVLW	_VolumeDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState02bn
; check for _ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState02_03
; check for _ChannelDown
			MOVLW	_ChannelDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState02_01
; check for _Recall
			MOVLW	_Recall
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState02bx
; check for '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	SetTimeState02S
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	SetTimeState02S
		BSF	Flag1,_TimeModified
; '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			ANDLW	0x0F
			MOVWF	temp1
			SWAPF	temp1,f

		MOVLW	TempHours
		MOVWF	FSR
			MOVLW	0x0F
			ANDWF	INDF,w
			IORWF	temp1,w
			CALL	CheckHoursValidity
		BTFSS	STATUS,Z
		GOTO	SetTimeState02S
			MOVWF	INDF
		GOTO	SetTimeState02_03
SetTimeState02S:
			CALL	CheckPowerButton
			CALL	CheckStdButton
			GOTO	SetTimeState02Rm
; select next digit
SetTimeState02bm:
		MOVLW	TempHours
		MOVWF	FSR
			SWAPF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			INCF	temp,f
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp
SetTimePM02bm:
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	INDF,w
			IORWF	temp,w
		CALL	CheckHoursValidity
		BTFSC	STATUS,Z
			MOVWF	INDF
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState02Rm
; select previous digit
SetTimeState02bn:
		MOVLW	TempHours
		MOVWF	FSR
			SWAPF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			DECF	temp,f
			MOVLW	0xFF
			SUBWF	temp,w
			MOVLW	0x09
			BTFSC	STATUS,Z
			MOVWF	temp
			GOTO	SetTimePM02bm		; ProgramModeState02Rm
SetTimeState02_01:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState05	; 01
SetTimeState02bx:
			CLRF	TempHours
			CLRF	TempMinutes
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState02Rm
SetTimeState02_03:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState03
SetTimeState02R0:
			BSF	Flag,_Return
SetTimeState02Rm:
			CALL	ClearInterruptCondition
SetTimeState02m:
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

		MOVLW	TempHours
		MOVWF	FSR
			MOVF	INDF,w
			CALL	DataToLED_32

			INCF	FSR,f
			MOVF	INDF,w
			CALL	DataToLED_10
; Flash the value to be corrected
			CALL	GetSym_Space
; 		BTFSS	PORTA,_PCF_NotInt
			BTFSS	Seconds,0
			MOVWF	Digit3
			CALL	RefreshScreen

; check if we need to exit
			BTFSC	Flag,_Return
			GOTO	SetTimeStateRet
			GOTO	SetTimeState02
; Set START TIME interval number END 0
SetTimeState03:
; Set START TIME interval number BEGIN 1
			BTFSS 	Flag,_IntComplete
			GOTO	SetTimeState03m
; check for Exit
			MOVF	ExitCode,w
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState03R0
; check for _VolumeUp
			MOVLW	_VolumeUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState03bm
; check for _VolumeDown
			MOVLW	_VolumeDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState03bn
; check for _ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState03_04
; check for _ChannelDown
			MOVLW	_ChannelDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState03_02
; check for _Recall
			MOVLW	_Recall
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState03bx
; check for '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	SetTimeState03S
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	SetTimeState03S
		BSF	Flag1,_TimeModified
; '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			ANDLW	0x0F
			MOVWF	temp1

		MOVLW	TempHours
		MOVWF	FSR
			MOVLW	0xF0
			ANDWF	INDF,w
			IORWF	temp1,w
		CALL	CheckHoursValidity
		BTFSS	STATUS,Z
		GOTO	SetTimeState03S
			MOVWF	INDF
		GOTO	SetTimeState03_04
SetTimeState03S:
			CALL	CheckPowerButton
			CALL	CheckStdButton
			GOTO	SetTimeState03Rm
; select next digit

SetTimeState03bm:
		MOVLW	TempHours
		MOVWF	FSR
			MOVF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			INCF	temp,f
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp
SetTimePM03bm:
			MOVLW	0xF0
			ANDWF	INDF,w
			IORWF	temp,w
		CALL	CheckHoursValidity
		BTFSC	STATUS,Z
			MOVWF	INDF
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState03Rm
; select previous stage
SetTimeState03bn:
		MOVLW	TempHours
		MOVWF	FSR
			MOVF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			DECF	temp,f
			MOVLW	0xFF
			SUBWF	temp,w
			MOVLW	0x09
			BTFSC	STATUS,Z
			MOVWF	temp
			GOTO	SetTimePM03bm		; ProgramModeState02Rm
SetTimeState03bx:
			CLRF	TempHours
			CLRF	TempMinutes
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState03Rm
SetTimeState03_02:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState02
SetTimeState03_04:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState04
SetTimeState03R0:
			BSF	Flag,_Return
SetTimeState03Rm:
			CALL	ClearInterruptCondition
SetTimeState03m:
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

		MOVLW	TempHours
		MOVWF	FSR
			MOVF	INDF,w
			CALL	DataToLED_32
			INCF	FSR,f
			MOVF	INDF,w
			CALL	DataToLED_10
; Flash the value to be corrected
			CALL	GetSym_Space
; 		BTFSS	PORTA,_PCF_NotInt
			BTFSS	Seconds,0
			MOVWF	Digit2
			CALL	RefreshScreen

; check if we need to exit
			BTFSC	Flag,_Return
			GOTO	SetTimeStateRet
			GOTO	SetTimeState03
; Set START TIME interval number END 1
SetTimeState04:
; Set START TIME interval number BEGIN 2
			BTFSS 	Flag,_IntComplete
			GOTO	SetTimeState04m
; check for Exit
			MOVF	ExitCode,w
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState04R0
; check for _VolumeUp
			MOVLW	_VolumeUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState04bm
; check for _VolumeDown
			MOVLW	_VolumeDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState04bn
; check for _ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState04_05

; check for _ChannelDown
			MOVLW	_ChannelDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState04_03
; check for _Recall
			MOVLW	_Recall
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState04bx
; check for '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	SetTimeState04S
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	SetTimeState04S
; '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			ANDLW	0x0F
			MOVWF	temp1
			SWAPF	temp1,f

		MOVLW	TempHours
		MOVWF	FSR
			INCF	FSR,F
			MOVLW	0x0F
			ANDWF	INDF,w
			IORWF	temp1,w
		CALL	CheckMinutesValidity
		BTFSS	STATUS,Z
		GOTO	SetTimeState04S
			MOVWF	INDF
		BSF	Flag1,_TimeModified
		GOTO	SetTimeState04_05
SetTimeState04S:
			CALL	CheckPowerButton
			CALL	CheckStdButton
			GOTO	SetTimeState04Rm
; select next digit
SetTimeState04bm:
		MOVLW	TempHours
		MOVWF	FSR
			INCF	FSR,F
			SWAPF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			INCF	temp,f
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp
SetTimePM04bm:
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	INDF,w
			IORWF	temp,w
		CALL	CheckMinutesValidity
		BTFSC	STATUS,Z
			MOVWF	INDF
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState04Rm
; select previous digit
SetTimeState04bn:
		MOVLW	TempHours
		MOVWF	FSR
			INCF	FSR,F
			SWAPF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			DECF	temp,f
			MOVLW	0xFF
			SUBWF	temp,w
			MOVLW	0x09
			BTFSC	STATUS,Z
			MOVWF	temp
			GOTO	SetTimePM04bm		; ProgramModeState02Rm
SetTimeState04_03:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState03
SetTimeState04_05:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState05
SetTimeState04bx:
			CLRF	TempHours
			CLRF	TempMinutes
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState04Rm
SetTimeState04R0:
			BSF	Flag,_Return
SetTimeState04Rm:
			CALL	ClearInterruptCondition
SetTimeState04m:
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

		MOVLW	TempHours
		MOVWF	FSR
			MOVF	INDF,w
			CALL	DataToLED_32
			INCF	FSR,f
			MOVF	INDF,w
			CALL	DataToLED_10
; Flash the value to be corrected
			CALL	GetSym_Space
; 		BTFSS	PORTA,_PCF_NotInt
			BTFSS	Seconds,0
			MOVWF	Digit1
			CALL	RefreshScreen

; check if we need to exit
			BTFSC	Flag,_Return
			GOTO	SetTimeStateRet
			GOTO	SetTimeState04
; Set START TIME interval number END 2
SetTimeState05:
; Set START TIME interval number BEGIN 3
			BTFSS 	Flag,_IntComplete
			GOTO	SetTimeState05m
; check for Exit
			MOVF	ExitCode,w
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState05R0
; check for _VolumeUp
			MOVLW	_VolumeUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState05bm
; check for _VolumeDown
			MOVLW	_VolumeDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState05bn
; check for _ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState05_06
; check for _ChannelDown
			MOVLW	_ChannelDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState05_04
; check for _Recall
			MOVLW	_Recall
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	SetTimeState05bx
; check for '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	SetTimeState05S
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	SetTimeState05S
; '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			ANDLW	0x0F
			MOVWF	temp1

		MOVLW	TempHours
		MOVWF	FSR
			INCF	FSR,f
			MOVLW	0xF0
			ANDWF	INDF,w
			IORWF	temp1,w
		CALL	CheckMinutesValidity
		BTFSS	STATUS,Z
		GOTO	SetTimeState05S
			MOVWF	INDF
		BSF	Flag1,_TimeModified
		GOTO	SetTimeState05_02
SetTimeState05S:
			CALL	CheckPowerButton
			CALL	CheckStdButton
			GOTO	SetTimeState05Rm
; select next digit
SetTimeState05bm:
		MOVLW	TempHours
		MOVWF	FSR
			INCF	FSR,f
			MOVF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			INCF	temp,f
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp
SetTimePM05bm:
			MOVLW	0xF0
			ANDWF	INDF,w
			IORWF	temp,w
		CALL	CheckMinutesValidity
		BTFSC	STATUS,Z
			MOVWF	INDF
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState05Rm
; select previous digit
SetTimeState05bn:
		MOVLW	TempHours
		MOVWF	FSR
			INCF	FSR,f
			MOVF	INDF,w
			ANDLW	0x0F
			MOVWF	temp
			DECF	temp,f
			MOVLW	0xFF
			SUBWF	temp,w
			MOVLW	0x09
			BTFSC	STATUS,Z
			MOVWF	temp
			GOTO	SetTimePM05bm		; ProgramModeState02Rm
SetTimeState05_04:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState04
SetTimeState05_06:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState06
SetTimeState05_02:
			CALL	ClearInterruptCondition
			GOTO	SetTimeState02
SetTimeState05bx:
			CLRF	TempHours
			CLRF	TempMinutes
		BSF	Flag1,_TimeModified
			GOTO	SetTimeState05Rm
SetTimeState05R0:
			BSF	Flag,_Return
SetTimeState05Rm:
			CALL	ClearInterruptCondition
SetTimeState05m:
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds

		MOVLW	TempHours
		MOVWF	FSR
			MOVF	INDF,w
			CALL	DataToLED_32
			INCF	FSR,f
			MOVF	INDF,w
			CALL	DataToLED_10
; Flash the value to be corrected
			CALL	GetSym_Space
; 		BTFSS	PORTA,_PCF_NotInt
			BTFSS	Seconds,0
			MOVWF	Digit0
			CALL	RefreshScreen

; check if we need to exit
			BTFSC	Flag,_Return
			GOTO	SetTimeStateRet
			GOTO	SetTimeState05
; Set START TIME interval number END 3
SetTimeState06:
SetTimeStateRet:
			RETURN

;--------------------------------------------------------------------
CopyTempTimeToPCF:
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			MOVLW	0x00
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			MOVF	TempMinutes,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			MOVF	TempHours,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			RETURN

;--------------------------------------------------------------------
ProgramModeState:

ProgramModeState01:
; Select stage number BEGIN
			BTFSS 	Flag,_IntComplete
			GOTO	ProgramModeState01m
; check for P_MODE
			MOVLW	_P_Mode
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	ProgramModeState01R0
; check for _VolumeUp
			MOVLW	_VolumeUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	ProgramModeState01bm
; check for _VolumeDown
			MOVLW	_VolumeDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	ProgramModeState01bn
; check for _ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	ProgramModeState01_02
; check for _Recall
			MOVLW	_Recall
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	ProgramModeState01bx
; check for '1'..'9'
			MOVLW	'1'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	ProgramModeState01S
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	ProgramModeState01S
; '1'..'9'
			MOVLW	'1'
			SUBWF	IR_Data,w
			MOVWF	CurrentStageNumber
ProgramModeState01S:
			CALL	CheckPowerButton
			CALL	CheckStdButton
			GOTO	ProgramModeState01Rm
; select next stage
ProgramModeState01bm:
			INCF	CurrentStageNumber,f
			MOVLW	_NumberOfStages
			SUBWF	CurrentStageNumber,w
			BTFSC	STATUS,Z
			CLRF	CurrentStageNumber
			GOTO	ProgramModeState01Rm
; select previous stage
ProgramModeState01bn:
			DECF	CurrentStageNumber,f
			MOVLW	0xFF
			SUBWF	CurrentStageNumber,w
			MOVLW	_NumberOfStages-1
			BTFSC	STATUS,Z
			MOVWF	CurrentStageNumber
			GOTO	ProgramModeState01Rm
ProgramModeState01bx:
			CALL	ClearCurrentInterval
			GOTO	ProgramModeState01Rm
ProgramModeState01_02:
			CALL	ClearInterruptCondition
			GOTO	ProgramModeState02
ProgramModeState01R0:
			MOVLW	_MainState
			MOVWF	State
ProgramModeState01Rm:
			CALL	ClearInterruptCondition
ProgramModeState01m:
; show if time is set (nnnn) or not set (----)
			CALL	IsIntervalSet
			MOVLW	_MinusSign
			BTFSS	STATUS,Z
			MOVLW	_O_Sign
			CALL	LED_DisplayDigit
			MOVWF	Digit0
			MOVWF	Digit1
			MOVWF	Digit2
			MOVWF	Digit3

			CALL	GetPCF_Seconds

			MOVF	CurrentStageNumber,w
			SUBLW	_NumberOfStages
			BTFSS	STATUS,C
			GOTO	StageNumberError
			INCF	CurrentStageNumber,w
			CALL	LED_DisplayDigit
			MOVWF	Digit5
			CALL	GetSym_Space
			MOVWF	Digit4
; Flash the value to be corrected
			CALL	GetSym_Space
; 		BTFSS	PORTA,_PCF_NotInt
			BTFSS	Seconds,0
			MOVWF	Digit5
			CALL	RefreshScreen
; check if we need to exit
			MOVLW	_ProgramModeState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	ProgramModeState01
; Select stage number END
			GOTO	ProgramModeStateRet
ProgramModeState02:
			MOVF	CurrentStageNumber,w
			SUBLW	_NumberOfStages
			BTFSS	STATUS,C
			GOTO	StageNumberError
			INCF	CurrentStageNumber,w
			CALL	LED_DisplayDigit
			MOVWF	Digit5
			MOVLW	0x0B			;'b'
			CALL	LED_DisplayDigit
			MOVWF	Digit4

			MOVLW	_P_Mode
			MOVWF	ExitCode
; read buffer data
			CALL	GetValueAddr
			MOVF	INDF,w
			MOVWF	TempHours
			INCF	FSR,f
			MOVF	INDF,w
			MOVWF	TempMinutes

			CALL	ReadTempTime
; update buffer
			CALL	GetValueAddr
			MOVF	TempHours,w
			MOVWF	INDF
			INCF	FSR,f
			MOVF	TempMinutes,w
			MOVWF	INDF

			CALL	UpdatePCFbuffer
#if 1
; Set OFF Time (End of interval)
			MOVF	CurrentStageNumber,w
			SUBLW	_NumberOfStages
			BTFSS	STATUS,C
			GOTO	StageNumberError
			INCF	CurrentStageNumber,w
			CALL	LED_DisplayDigit
			MOVWF	Digit5
			MOVLW	0x0E			;'E'
			CALL	LED_DisplayDigit
			MOVWF	Digit4

			MOVLW	_P_Mode
			MOVWF	ExitCode
; read buffer data
			CALL	GetValueAddr
			INCF	FSR,f
			INCF	FSR,f
			MOVF	INDF,w
			MOVWF	TempHours
			INCF	FSR,f
			MOVF	INDF,w
			MOVWF	TempMinutes

			CALL	ReadTempTime
; update buffer
			CALL	GetValueAddr
			INCF	FSR,f
			INCF	FSR,f
			MOVF	TempHours,w
			MOVWF	INDF
			INCF	FSR,f
			MOVF	TempMinutes,w
			MOVWF	INDF

			CALL	UpdatePCFbuffer1
#endif
; return to main mode
			MOVLW	_MainState
			CALL	SetState
ProgramModeStateRet:
			RETURN

;--------------------------------------------------------------------
; in: CurrentStageNumber
; out: FSR
GetValueAddr:
			MOVF	CurrentStageNumber,w
			MOVWF	temp
			ADDWF	temp,w
			ADDWF	temp,w
			ADDWF	temp,w
			ADDLW	TimeBuffer
			MOVWF	FSR
			RETURN

;--------------------------------------------------------------------
; update 'begin' time
UpdatePCFbuffer:
			MOVF	CurrentStageNumber,w
			MOVWF	temp
			ADDWF	temp,w
			ADDWF	temp,w
			ADDWF	temp,w
			ADDLW	_PCF_TimeBuffer
			MOVWF	PCF_Address

		MOVF	TempHours,w
		MOVWF	PCF_Data
		CALL	WriteByteToPCF
		INCF	PCF_Address,f
		MOVF	TempMinutes,w
		MOVWF	PCF_Data
		CALL	WriteByteToPCF

		RETURN

;--------------------------------------------------------------------
; update 'end' time
UpdatePCFbuffer1:
			MOVF	CurrentStageNumber,w
			MOVWF	temp
			ADDWF	temp,w
			ADDWF	temp,w
			ADDWF	temp,w
			ADDLW	_PCF_TimeBuffer+0x02
			MOVWF	PCF_Address
;		INCF	PCF_Address,f
;		INCF	PCF_Address,f

		MOVF	TempHours,w
		MOVWF	PCF_Data
		CALL	WriteByteToPCF
		INCF	PCF_Address,f
		MOVF	TempMinutes,w
		MOVWF	PCF_Data
		CALL	WriteByteToPCF

		RETURN

;--------------------------------------------------------------------
; in: CurrentStageNumber
; out: zero flag is set if time not set (00:00, 00:00)
IsIntervalSet:
; verify time validity (0x00..0x23, 0x00..0x59)
; if not valid then clear that area
;
			MOVF	CurrentStageNumber,w
			MOVWF	temp
			ADDWF	temp,w
			ADDWF	temp,w
			ADDWF	temp,w
			ADDLW	TimeBuffer
			MOVWF	FSR
			MOVWF	KeepFSR

			MOVF	INDF,w
			CALL	CheckHoursValidity
			BTFSS	STATUS,Z
			GOTO	IsIntervalSetErr
			INCF	FSR,f
			MOVF	INDF,w
			CALL	CheckMinutesValidity
			BTFSS	STATUS,Z
			GOTO	IsIntervalSetErr
			INCF	FSR,f
; check end time
			MOVF	INDF,w
			CALL	CheckHoursValidity
			BTFSS	STATUS,Z
			GOTO	IsIntervalSetErr
			INCF	FSR,f
			MOVF	INDF,w
			CALL	CheckMinutesValidity
			BTFSS	STATUS,Z
			GOTO	IsIntervalSetErr
;			INCF	FSR,f
; check if time not set
			MOVF	KeepFSR,w
			MOVWF	FSR

			MOVF	INDF,w
			INCF	FSR,f
			IORWF	INDF,w
			INCF	FSR,f
			IORWF	INDF,w
			INCF	FSR,f
			IORWF	INDF,w
			RETURN
IsIntervalSetErr:
; clear current area (both begin and end time)
			MOVF	KeepFSR,w
			MOVWF	FSR
			MOVLW	0x00
			MOVWF	INDF
			INCF	FSR,f
			MOVWF	INDF
			INCF	FSR,f
			MOVWF	INDF
			INCF	FSR,f
			MOVWF	INDF
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
ClearCurrentInterval:
			CALL	GetValueAddr
			CLRF	INDF
			INCF	FSR,f
			CLRF	INDF
			INCF	FSR,f
			CLRF	INDF
			INCF	FSR,f
			CLRF	INDF
			RETURN

;--------------------------------------------------------------------
; in: W = hours (24-hour BCD format)
; out: zero flag is set if OK
CheckHoursValidity:
			CALL	CheckBCD_Validity
			BTFSS	STATUS,Z
			GOTO	CheckHoursValidityErr

			MOVWF	temp
			MOVLW	0x24
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	CheckHoursValidityErr
			MOVF	temp,w		; restore original
			BSF	STATUS,Z
			RETURN
CheckHoursValidityErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; in: W = hours (24-hour BCD format)
; out: zero flag is set if OK
CheckMinutesValidity:
			CALL	CheckBCD_Validity
			BTFSS	STATUS,Z
			GOTO	CheckMinutesValidityErr

			MOVWF	temp
			MOVLW	0x59+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	CheckMinutesValidityErr
			MOVF	temp,w		; restore original
			BSF	STATUS,Z
			RETURN
CheckMinutesValidityErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; in: W = value
; out: zero flag is set if OK (if only digits 0..9 are present)
CheckBCD_Validity:
			MOVWF	BCD_temp
; H
			SWAPF	BCD_temp,w
			ANDLW	0x0F
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	CheckBCD_ValidityErr
; L
			MOVF	BCD_temp,w
			ANDLW	0x0F
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	CheckBCD_ValidityErr
			MOVF	BCD_temp,w
			BSF	STATUS,Z
			RETURN
CheckBCD_ValidityErr:
			MOVF	BCD_temp,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
CheckTimeValidityErr:
			MOVLW	_TimeOutOfRangeError
			GOTO	CriticalError
			
;--------------------------------------------------------------------
StageNumberError:
			MOVLW	_StageNumberError
			GOTO	CriticalError

;--------------------------------------------------------------------
CheckMuteButton:
; check for MUTE
			MOVLW	_Mute
			SUBWF	IR_Data,w
			BTFSS	STATUS,Z
			GOTO	CheckMuteButtonRet
			MOVLW	(1<<_ProgramOperatingMode)
			XORWF	Flag,f
			CALL	WriteFlagsToPCF
CheckMuteButtonRet:
			RETURN

;--------------------------------------------------------------------
CheckStdButton:
; check for STD	button
			MOVLW	_Std
			SUBWF	IR_Data,w
			BTFSS	STATUS,Z
			GOTO	CheckStdButtonRet
			MOVLW	(1<<_HalfBright)
			XORWF	Flag1,f
			CALL	WriteFlagsToPCF
CheckStdButtonRet:
			RETURN

;--------------------------------------------------------------------
CheckPowerButton:
; check for POWER
			MOVLW	_Power
			SUBWF	IR_Data,w
			BTFSS	STATUS,Z
			GOTO	CheckPowerButtonRet
			MOVLW	(1<<_PowerOn)
			XORWF	Flag,f
; set _PowerOnAuto flag to _PowerOn flag value
			BTFSS	Flag,_PowerOn
			BCF	Flag,_PowerOnAuto
			BTFSC	Flag,_PowerOn
			BSF	Flag,_PowerOnAuto
; update output
			BTFSS	Flag,_PowerOn
			CALL	DisableOut
			BTFSC	Flag,_PowerOn
			CALL	EnableOut
CheckPowerButtonRet:
			RETURN
;--------------------------------------------------------------------
Init:
			BCF	Flag,_IntComplete
			BCF	Flag,_PowerOn
			BCF	Flag1,_HalfBright
;			BCF	Flag1,_ShowSeconds

;			BCF	Flag1,_AlarmOn
			CALL	ReadAlarmTimeFromPCF
			RETURN

;--------------------------------------------------------------------
ShowOperatingMode:
; show 'P' if PROGRAM OPERATION MODE,
; otherwise 'n' if on, or ' ' if off.
			CALL	GetSym_P
			MOVWF	Digit5
			BTFSC	Flag,_ProgramOperatingMode
			GOTO	ShowOperatingMode01

			CALL	GetSym_Space
			BTFSC	Flag,_PowerOn
			CALL	GetSym_n
			MOVWF	Digit5
			GOTO	ShowOperatingMode02
ShowOperatingMode01:
			MOVLW	(1<<_SegmentH)^0xFF
			BTFSC	Flag,_PowerOnAuto
			ANDWF	Digit5,f
ShowOperatingMode02:
			CALL	GetSym_Space
			MOVWF	Digit4
			RETURN

;--------------------------------------------------------------------
EnableOut:
			BSF	RAMportB,_Out
			GOTO	UpdatePortB

;--------------------------------------------------------------------
DisableOut:
			BCF	RAMportB,_Out
			GOTO	UpdatePortB

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	Digit3
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit2
			MOVWF	Digit4
			MOVWF	Digit5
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
ClearScreen:
			CLRF	Digit0
			CLRF	Digit1
			CLRF	Digit2
			CLRF	Digit3
			CLRF	Digit4
			CLRF	Digit5
			RETURN

;--------------------------------------------------------------------
RefreshScreen:
			INCF	RefreshCounter,f
			MOVLW	D'6'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'6'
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
			GOTO	Refresh4
			GOTO	Refresh5
Refresh0:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	PORTC
			CALL	Select0
			BTFSC	Flag1,_HalfBright
			GOTO	D_SelectNone
			RETURN
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	PORTC
			CALL	Select1
			BTFSC	Flag1,_HalfBright
			GOTO	D_SelectNone
			RETURN
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	PORTC
			CALL	Select2
			BTFSC	Flag1,_HalfBright
			GOTO	D_SelectNone
			RETURN
Refresh3:
			CALL	SelectNone
			MOVF	Digit3,w
			MOVWF	PORTC
			CALL	Select3
			BTFSC	Flag1,_HalfBright
			GOTO	D_SelectNone
			RETURN
Refresh4:
			CALL	SelectNone
			MOVF	Digit4,w
			MOVWF	PORTC
			CALL	Select4
			BTFSC	Flag1,_HalfBright
			GOTO	D_SelectNone
			RETURN
Refresh5:
			CALL	SelectNone
			MOVF	Digit5,w
			MOVWF	PORTC
			CALL	Select5
			BTFSC	Flag1,_HalfBright
			GOTO	D_SelectNone
			RETURN

;--------------------------------------------------------------------
D_SelectNone:
			CALL	RS232_Delay2
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			GOTO	UpdatePortB
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			GOTO	UpdatePortB
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			GOTO	UpdatePortB
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			GOTO	UpdatePortB
Select4:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect4
			GOTO	UpdatePortB
Select5:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect5
			GOTO	UpdatePortB

;--------------------------------------------------------------------
IntHandle:
; Keep WREG and STATUS register
			MOVWF	KeepW
			SWAPF	STATUS,w
			CLRF	STATUS
			MOVWF	KeepSTATUS
			MOVF	PCLATH,w
			MOVWF	KeepPCLATH
			CLRF	PCLATH
; ISR begin
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts

; turn off the LED
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB

			GOTO	GetByteFromMaster
GetByteFromMasterRetI:
			BTFSC	STATUS,Z
			MOVLW	0xFF		; timeout
			MOVWF	IR_Data

; set interrupt complete flag
			BSF 	Flag,_IntComplete
; clear all interrupt flags
			CLRF	INTCON
; restore registers
			MOVF	PCLATH,w
			MOVWF	PCLATH
			SWAPF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
			RETFIE

;--------------------------------------------------------------------
EnableInterrupts:
; preload TMR0
			MOVLW	0xFF
			MOVWF	TMR0
; enable TMR0 interrupt overflow
			BSF	INTCON,T0IE
			BSF	INTCON,GIE
			RETURN

;--------------------------------------------------------------------
; Get current byte from the serial port
; Z=1 if timeout
_Timeout		EQU	0x3020	; 50ms ? (appx) timeout
_TimeoutG		EQU	0x00	; 0
;--------------------------------------------------------------------
GetByteFromMaster:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CLRWDT
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the master
			GOTO	GetByteFromME03
GetByteFromME02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromMEFin
GetByteFromME03:
; get serial data
			GOTO	GetChar
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromMEFin
GetByteFromMEFin:
			GOTO	GetByteFromMasterRetI
;			RETURN

;--------------------------------------------------------------------
; get character from serial port (IR processed data)
; _IR pin on PORTA
GetChar:
; software implemented communication routines
; check RX line
			CALL	RS232_DelayInt	; RS232_Delay
			CLRF	RX_TempChar
; check RX line
; should be START pulse
			BTFSC	PORTA,_IR
			GOTO	RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if 1
; Check Stop bit - should be always 1
			BTFSS	PORTA,_IR
			GOTO	RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			GOTO	GetChar_Ret	; RETURN
RX_Error_:
			MOVLW	0x00
			GOTO	GetChar_Ret	; RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSC	PORTA,_IR
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
RS232_DelayInt:
; beginning delay
			MOVLW	D'05'
			MOVWF	temp
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	RS232_Delay01

#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 104 commands
			MOVLW	D'09'
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 208 commands ; 230-32 here (including CALL)
			MOVLW	.22-3
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

;-2			GOTO	$+1
			GOTO	$+1
;#endif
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
			RETLW	B'00111000'^0xFF		; 'L'
			RETLW	B'00111110'^0xFF		; 'U'	 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_L_Sign			EQU	13h			; 'L'
_U_Sign			EQU	14h			; 'U'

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
;			MOVLW	_PCF_NoAckError
;			GOTO	CriticalError
		GOTO	Start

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
;#if CLOCK<D'6400000'
; 16 clocks to reduce max. frequency to 100KHz
;#else
;	ERROR	"Unsupported clock value"
;#endif
;			GOTO	$+1
;			GOTO	$+1
;			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN
;--------------------------------------------------------------------
GetPCF_Hours:
			MOVLW	_PCF_Hours
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Hours
			RETURN
;--------------------------------------------------------------------
GetPCF_Minutes:
; remember current minutes value
		MOVF	Minutes,w
		MOVWF	OldMinutes
		BCF	Flag,_MinutesChanged
			MOVLW	_PCF_Minutes
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Minutes
		SUBWF	OldMinutes,w
		BTFSS	STATUS,Z
		BSF	Flag,_MinutesChanged
			RETURN
;--------------------------------------------------------------------
GetPCF_Seconds:
; remember current seconds value
		MOVF	Seconds,w
		MOVWF	OldSeconds
		BCF	Flag,_SecondsChanged
			MOVLW	_PCF_Seconds
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	Seconds
		SUBWF	OldSeconds,w
		BTFSS	STATUS,Z
		BSF	Flag,_SecondsChanged
			RETURN

;--------------------------------------------------------------------
; in: w
; out: Digit5, Digit4
DataToLED_54:
			MOVWF	TempW
			SWAPF	TempW,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit5
			MOVF	TempW,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit4
			RETURN

;--------------------------------------------------------------------
; in: w
; out: Digit3, Digit2
DataToLED_32:
			MOVWF	TempW
			SWAPF	TempW,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit3
			MOVF	TempW,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit2
			RETURN

;--------------------------------------------------------------------
; in: w
; out: Digit1, Digit0
DataToLED_10:
			MOVWF	TempW
			SWAPF	TempW,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVF	TempW,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
PowerOnDelay:
			MOVLW	0xFF
			MOVWF	TimeoutH
PowerOnDelay01:
			MOVLW	0xFF
			MOVWF	TimeoutL
PowerOnDelay02:
			GOTO	$+1
			DECFSZ	TimeoutL,f
			GOTO	PowerOnDelay02
			DECFSZ	TimeoutH,f
			GOTO	PowerOnDelay01

			RETURN
;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			CLRWDT
			BSF	STATUS,RP0
; set TMR0 clock source to RA4/T0CKI, high-to-low transition
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0CS)|(1<<T0SE)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0

			CLRF	RAMportA
			CLRF	RAMportB
			CLRF	RAMportC
; initialize variables
			CLRF	RefreshCounter
			RETURN

;--------------------------------------------------------------------
ReadAlarmTimeFromPCF:
			MOVLW	_PCF_AlarmHours1
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVF	PCF_Data,w
			MOVWF	AlarmHours

			MOVLW	_PCF_AlarmMinutes1
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVF	PCF_Data,w
			MOVWF	AlarmMinutes

			RETURN

;--------------------------------------------------------------------
WriteAlarmTimeToPCF:
			MOVLW	_PCF_AlarmHours1
			MOVWF	PCF_Address
			MOVF	AlarmHours,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF

			MOVLW	_PCF_AlarmMinutes1
			MOVWF	PCF_Address
			MOVF	AlarmMinutes,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF
			RETURN

;--------------------------------------------------------------------
; Reads flags:
; Flag,_ProgramOperatingMode
; Flag1,_ShowSeconds
; Flag1,_AlarmOn
; Flag1,_HalfBright
ReadFlagsFromPCF:
			MOVLW	_PCF_Flags
			MOVWF	PCF_Address
			CALL	ReadByteFromPCF
			MOVWF	temp
		BCF	Flag,_ProgramOperatingMode
		BTFSC	temp,0
		BSF	Flag,_ProgramOperatingMode
		BCF	Flag1,_ShowSeconds
		BTFSC	temp,1
		BSF	Flag1,_ShowSeconds
		BCF	Flag1,_AlarmOn
		BTFSC	temp,2
		BSF	Flag1,_AlarmOn
		BCF	Flag1,_HalfBright
		BTFSC	temp,3
		BSF	Flag1,_HalfBright

			RETURN

;--------------------------------------------------------------------
; Writes flags:
; Flag,_ProgramOperatingMode
; Flag1,_ShowSeconds
; Flag1,_AlarmOn
; Flag1,_HalfBright
WriteFlagsToPCF:
		CLRF	temp
		BTFSC	Flag,_ProgramOperatingMode
		BSF	temp,0
		BTFSC	Flag1,_ShowSeconds
		BSF	temp,1
		BTFSC	Flag1,_AlarmOn
		BSF	temp,2
		BTFSC	Flag1,_HalfBright
		BSF	temp,3
			MOVLW	_PCF_Flags
			MOVWF	PCF_Address
			MOVF	temp,w
			MOVWF	PCF_Data
			CALL	WriteByteToPCF
			RETURN
#if 0
;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC16F87x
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

		BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
		BSF	INTCON,GIE	; enable int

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
			MOVWF	EE_Data
			RETURN

#endif
;--------------------------------------------------------------------
			END

