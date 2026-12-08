; Date: 29-Apr-2002 Rev. A
; <NK_ALRM Project>
;--------- Project 'Simple alarm using Nokia 5110' ---------
;
; Status: initial

; Schematics: 

; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK D'9216000'

#define INTERNAL_EEPROM	0
#define DEBUG	0
#define DEBUG1	0

; behave as if ME functions ok (dialling etc.)
#define	NO_ME	0	; true if testing w/o ME

#define DTMF_TEST	0

#define VERSION_STRING0	'1'
#define VERSION_STRING1	'0'
#define VERSION_STRING2	'0'

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

			TITLE	"Project"

			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000
Boot:
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000
			ORG	0x0004
			GOTO	IntHandle

;--------------------------------------------------------------------
Start:
Start01:
			CALL	PowerOnInit
			CALL	Init
#if 0
TEST:
	CALL	RedLEDon
	CALL	ToneGen
	CALL	RedLEDoff
	CALL	Delay1s
	GOTO	TEST
	CALL	T_GetChar
	MOVWF	temp
	MOVLW	'1'
;	SUBWF	temp,w
;	BTFSC	STATUS,Z
;	CALL	DialTestNumber
	GOTO	TEST
#endif

#if 0
			CALL	CheckTerminalActivity
			BTFSC	STATUS,Z
			CALL	TerminalMenu	; data on PC serial port detected
#endif
			CALL	RedLEDon

; check if we have at least one valid number in EEPROM
			BCF	Flag,_Success
			MOVLW	0x01
			CALL	PrepareNumberToCall
			BTFSC	STATUS,Z
			BSF	Flag,_Success
;			MOVLW	0x02
;			CALL	PrepareNumberToCall
;			BTFSC	STATUS,Z
;			BCF	Flag,_Success
;			MOVLW	0x03
;			CALL	PrepareNumberToCall
;			BTFSC	STATUS,Z
;			BCF	Flag,_Success

			BTFSS	Flag,_Success
			GOTO	EE_IncorrectDataError

;--------------------------------------------------------------------
; set initial state
			CALL	SetInitState
; Main Cycle
MainProcess:
; Fixed timing: 25 cycles - not including workload timing
			CLRWDT
			CALL	Branch		;
			GOTO	$+1
			GOTO	$+1
			GOTO	MainProcess

;--------------------------------------------------------------------
EE_IncorrectDataError:
			MOVLW	_EE_IncorrectDataError
			GOTO	CriticalError
;			RETURN

;--------------------------------------------------------------------
; out: Z=1 when data detected
CheckTerminalActivity:
			CALL	SetWaitTerminalTimeout
			CALL	ClearElapsedTime
CheckTerminalActivity01:
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	CheckTerminalActivityOn
; no terminal activity
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	CheckTerminalActivity01
; if timeout - no data detected
			GOTO	ReturnOne
CheckTerminalActivityOn:
			GOTO	ReturnZero

;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
DisplayMessage:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendChar

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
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
_Init			EQU	0x00
			GOTO	InitState		; 0
_StartupState		EQU	0x01
			GOTO	StartupState		; 2
_WaitingState		EQU	0x02
			GOTO	WaitingState		; 2
_WaitingOffState	EQU	0x03
			GOTO	WaitingOffState		; 2
_CallingState		EQU	0x04
			GOTO	CallingState		; 
_ManualOffState		EQU	0x05
			GOTO	ManualOffState		; 
_ErrorState		EQU	0x06
			GOTO	ErrorState		; 
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
			CALL	SetState
			CALL	EnableInterrupts
			RETURN

;--------------------------------------------------------------------
SetState:
			MOVWF	State
;	CALL	T_SendChar
			RETURN

;--------------------------------------------------------------------
InitState:
			CALL	RedLEDon
			CALL	SetLED_OnTimeout
			CALL	ClearElapsedTime
; change state
			MOVLW	_StartupState
			GOTO	SetState

;--------------------------------------------------------------------
StartupState:
			MOVLW	D'15'	; for 30sec startup (poweron) delay
			MOVWF	TimeCounter
StartupState01:
			CALL	RedLEDon
			CALL	Delay1s
			CALL	RedLEDoff
			CALL	Delay1s
			DECFSZ	TimeCounter,f
			GOTO	StartupState01

; reset alarm flag
			BCF	Flag,_AlarmActivated

			MOVLW	_WaitingState
			GOTO	SetState
			
;--------------------------------------------------------------------
SetWaitingState:
	MOVLW	'W'
	CALL	T_SendChar
			MOVLW	_WaitingState
			GOTO	SetState

;--------------------------------------------------------------------
; Waiting for interrupt to occur
WaitingState:
; check sensor and set alarm condition if needed
			BTFSC	PORTB,_Sensor
			BSF	Flag,_AlarmActivated
			BTFSS	Flag,_AlarmActivated
			GOTO	WaitingState01
; alarm activated
			CALL	RedLEDon
			CALL	SetWaitingOffState
			GOTO	WaitingStateRet
; alarm not activated
WaitingState01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WaitingStateRet
; if timeout
			BTFSC	RAMportB,_RedLED		; 1
			GOTO	WaitingState02
; off > on
			CALL	RedLEDon
			CALL	SetLED_OnTimeout
			CALL	ClearElapsedTime
			GOTO	WaitingStateRet
; on > off
WaitingState02:
			CALL	RedLEDoff
			CALL	SetLED_OffTimeout
			CALL	ClearElapsedTime
			GOTO	WaitingStateRet
WaitingStateRet:
			RETURN

;--------------------------------------------------------------------
SetWaitingOffState:
			MOVLW	_WaitingOffState
			GOTO	SetState
;--------------------------------------------------------------------
WaitingOffState:
; wait some time (10 seconds) to allow deactivate alarm before calls
			MOVLW	D'3'	; for 10sec
			MOVWF	TimeCounter
WaitingOffstate01:
			CALL	RedLEDon
			CALL	Delay1s
			CALL	Delay1s
			CALL	RedLEDoff
			CALL	Delay1s
			DECFSZ	TimeCounter,f
			GOTO	WaitingOffstate01
			CALL	Delay1s

			GOTO	SetCallingState

;--------------------------------------------------------------------
SetCallingState:
			MOVLW	_CallingState
			GOTO	SetState
;--------------------------------------------------------------------
CallingState:
			MOVLW	D'5'	; number of attempts to call
			MOVWF	CallAttemptsCounter
CallingStateN_01:

		MOVLW	0x01
		MOVWF	NumberOffset
CallingStateN_02:
; Number 01 of 3
;	MOVLW	'A'
;	CALL	T_SendChar
;			CALL	SoftwareResetME		; FirstInitConnectionW
			CALL	ReleaseCallW
;;			BTFSC	STATUS,Z		; success
;;			GOTO	CallingState01

;	MOVLW	'E'
;	CALL	T_SendChar
; error initializing of ME
;;			CALL	RedLEDoff
;;			CALL	ClearElapsedTime
;;			CALL	SetErrorState
;;			GOTO	CallingStateRet
CallingState01:
		CALL	Delay1s
			MOVF	NumberOffset,w
			CALL	PrepareNumberToCall
#if !DEBUG1
			BTFSC	STATUS,Z
			CALL	DialCellNumber
;			BTFSS	STATUS,Z
;			BSF	Flag,_Error
#endif
;		CALL	PrintNumber

; generate tones during 60 seconds
#if !DEBUG1
			MOVLW	D'12'
#else
			MOVLW	D'2'
#endif
			MOVWF	TimeCounter
CallingState02:
			CALL	ToneGen		; 1 sec
			BTFSS	STATUS,Z
			GOTO	CallingState02a
; DTMF tone detected
		CALL	GetDTMF_w
;		MOVWF	temp
		SUBLW	_OffKey
		BTFSC	STATUS,Z
		GOTO	SetManualOffState
;		MOVF	temp,w
;		ADDLW	'0'
;		CALL	T_SendChar
CallingState02a:
			CALL	RedLEDon
			CALL	Delay1sT
			BTFSS	STATUS,Z
			GOTO	CallingState02b
; DTMF tone detected
		CALL	GetDTMF_w
;		MOVWF	temp
		SUBLW	_OffKey
		BTFSC	STATUS,Z
		GOTO	SetManualOffState
;		MOVF	temp,w
;		ADDLW	'0'
;		CALL	T_SendChar
CallingState02b:
			CALL	RedLEDoff
			CALL	Delay1sT
			BTFSS	STATUS,Z
			GOTO	CallingState02c
; DTMF tone detected
		CALL	GetDTMF_w
;		MOVWF	temp
		SUBLW	_OffKey
		BTFSC	STATUS,Z
		GOTO	SetManualOffState
;		MOVF	temp,w
;		ADDLW	'0'
;		CALL	T_SendChar
CallingState02c:
			CALL	RedLEDon
			CALL	Delay1sT
			BTFSS	STATUS,Z
			GOTO	CallingState02d
; DTMF tone detected
		CALL	GetDTMF_w
;		MOVWF	temp
		SUBLW	_OffKey
		BTFSC	STATUS,Z
		GOTO	SetManualOffState
;		MOVF	temp,w
;		ADDLW	'0'
;		CALL	T_SendChar
CallingState02d:
			CALL	RedLEDoff
			CALL	Delay1sT
			BTFSS	STATUS,Z
			GOTO	CallingState02e
; DTMF tone detected
		CALL	GetDTMF_w
;		MOVWF	temp
		SUBLW	_OffKey
		BTFSC	STATUS,Z
		GOTO	SetManualOffState
;		MOVF	temp,w
;		ADDLW	'0'
;		CALL	T_SendChar
CallingState02e:
			CALL	RedLEDon
			DECFSZ	TimeCounter,f
			GOTO	CallingState02

			CALL	ReleaseCallW
; process next number from EEPROM
		INCF	NumberOffset,f
		MOVLW	D'3'+1
		SUBWF	NumberOffset,w
		BTFSS	STATUS,C
		GOTO	CallingStateN_02	; process next number

; wait some time
#if !DEBUG1
			MOVLW	D'180'		; about 3 min
			MOVWF	TimeCounter
CallingState03:
			CALL	Delay1s
			DECFSZ	TimeCounter,f
			GOTO	CallingState03
#endif
			DECFSZ	CallAttemptsCounter,f
			GOTO	CallingStateN_01

			CALL	ClearAlarmCondition
			CALL	SetInitState
CallingStateRet:
			RETURN

;--------------------------------------------------------------------
SetManualOffState:
	CALL	ReleaseCallW
			CALL	ClearAlarmCondition
			MOVLW	_ManualOffState
			GOTO	SetState

;--------------------------------------------------------------------
ManualOffState:
			CALL	Delay1s
			CALL	RedLEDon
			CALL	Delay1s
			CALL	RedLEDoff
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone detected
_FrequencyCounter	EQU	D'425'
ToneGen:
			MOVLW	HIGH	_FrequencyCounter
			MOVWF	FreqCounterH
			MOVLW	LOW	_FrequencyCounter
			MOVWF	FreqCounterL
ToneGen01:
			BSF	RAMportB,_ToneGen
			CALL	UpdatePortB
			CALL	ToneDelayH
			BTFSC	STATUS,Z
			GOTO	ReturnZero

			BCF	RAMportB,_ToneGen
			CALL	UpdatePortB
			CALL	ToneDelayH
			BTFSC	STATUS,Z
			GOTO	ReturnZero

			DECF	FreqCounterL,f
			MOVLW	0xFF
			SUBWF	FreqCounterL,w
			BTFSS	STATUS,Z
			GOTO	ToneGen01
			DECF	FreqCounterH,f
			MOVLW	0xFF
			SUBWF	FreqCounterH,w
			BTFSS	STATUS,Z
			GOTO	ToneGen01
			GOTO	ToneGenRet
;ToneGen02:
ToneGenRet:
			GOTO	ReturnOne
;--------------------------------------------------------------------
; 2710 clocks @ 9.216MHz
ToneDelayH:
			MOVLW	D'180'
			MOVWF	ToneDelayCounter
ToneDelayH_01:
; check touchtone presense
			BTFSC	PORTB,_StD
			GOTO	ReturnZero	; tone detected

			CLRWDT
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	ToneDelayCounter,f
			GOTO	ToneDelayH_01		; 15 clocks this cycle
			GOTO	ReturnOne
;--------------------------------------------------------------------
PrintNumber:
		MOVLW	DialNumberBuffer
		MOVWF	FSR
PrintNumber01:
		MOVF	INDF,w
		BTFSC	STATUS,Z
		GOTO	PrintNumberFin
		CALL	T_SendChar
		INCF	FSR,f
		GOTO	PrintNumber01
PrintNumberFin:
	MOVLW	'$'
	CALL	T_SendChar
		RETURN

;--------------------------------------------------------------------
SetErrorState:
			MOVLW	_ErrorState
			GOTO	SetState
;--------------------------------------------------------------------
ErrorState:
; flash LED during 1 min
			MOVLW	D'120'
			MOVWF	TimeCounter
ErrorState01:
			CALL	RedLEDon
			CALL	Delay100ms
			CALL	RedLEDoff
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			DECFSZ	TimeCounter,f
			GOTO	ErrorState01
; reset
			GOTO	Start01

;--------------------------------------------------------------------
EnableInterrupts:
			BSF	INTCON,INTE	; enable int on RB0
			BSF	INTCON,GIE
			RETURN
;--------------------------------------------------------------------
ClearAlarmCondition:
			BCF	Flag,_AlarmActivated
			RETURN
;--------------------------------------------------------------------
SetAlarmCondition:
			BSF	Flag,_AlarmActivated
			RETURN

;--------------------------------------------------------------------
IntHandle:
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
			MOVWF	KeepW
			MOVF	STATUS,w
			MOVWF	KeepSTATUS

; Check alarm condition
			BTFSS	INTCON,INTF	;	1 if interrupt on RB0
			GOTO	IntHandle01
; activate alarm and reset interrupt
			BSF	Flag,_AlarmActivated
			BCF	INTCON,INTF
IntHandle01:
; restore registers
			MOVF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
; enable interrupts
			BSF	INTCON,GIE
			RETFIE

;--------------------------------------------------------------------
; out: W=gigit ('0'=0x0A,'1'=0x01,.. '9'=0x09)
; wait until any key pressed
GetDTMF_w:
			BTFSS	PORTB,_StD
			GOTO	GetDTMF_w		; nothing detected - wait
; current digit detected - remember it
; tone detected
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
GetDTMF_w00a:
			BSF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			BTFSC	PORTA,_DTMF_SD
			BSF	CurrentDigit,7
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit

; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
			CALL	SetDTMF_DropoutTimeout
GetDTMF_w01a:
			CALL	ClearElapsedTime
GetDTMF_w01:
			BTFSC	PORTB,_StD
			GOTO	GetDTMF_w01a

			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
; timeout
GetDTMF_w02:
; got required interval
			MOVF	CurrentDigit,w
; prepare for the next digit
; return current
			BCF	STATUS,Z
			RETURN
		
;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:	w=0x0A (if in: '0'), 0x01.. 0x09
; 	w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; OK
ConvertDialCharToDigit:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSC	STATUS,C
			GOTO	ConvertDialCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			GOTO	ConvertDialCharToDigitErr

			MOVLW	'0'
			SUBWF	temp,w
			BTFSC	STATUS,Z
			MOVLW	D'10'
			GOTO	UpdateZeroFlag
ConvertDialCharToDigitErr:
			GOTO	ReturnZero

#if 0
;--------------------------------------------------------------------
; in:	W=0x01..0x09, 0x0A (for'0')
; out:	w='1'..'9','0'
;	w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; Status: OK
ConvertDialDigitToChar:
			MOVWF	temp

; range check
			SUBLW	0x01-1
			BTFSC	STATUS,C
			GOTO	ConvertDialDigitToCharErr

			MOVF	temp,w
			SUBLW	0x0A
			BTFSS	STATUS,C
			GOTO	ConvertDialDigitToCharErr
; range check completed OK
			MOVLW	0x0A		; replace zero (0xA) with 0x0
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp		;
; convert digits of the number to chars
			MOVLW	'0'
			ADDWF	temp,w
			GOTO	UpdateZeroFlag
ConvertDialDigitToCharErr:
			GOTO	ReturnZero
#endif

;--------------------------------------------------------------------
; in: number in memory [DialNumberBuffer] as chars
; in: DigitsCounter - number of digits to dial = 10
; out: Z=1 if success
DialCellNumber:
DCN01:
			MOVLW	DialNumberBuffer
			MOVWF	FSR
DCN02:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	DCN02A
			INCF	FSR,f
			GOTO	DCN02
DCN02A:
#if NO_ME
			ANDLW	0x00
#else
			CALL	CreateCallW
#endif
			BTFSC	STATUS,Z
			GOTO	DialCellNumber02
; error while dialling
	MOVLW	'e'
	CALl	T_SendChar
			GOTO	ReturnOne
DialCellNumber02:
;	MOVLW	'o'
;	CALl	T_SendChar
			GOTO	ReturnZero

;--------------------------------------------------------------------
; Prepare string to dial
; in: EEPROM
; in:  w=Number (1,2,3)
; out: [DialNumberBuffer] - zero-terminated string to dial
; out: zero flag is set if success
PrepareNumberToCall:
		MOVWF	SelectionChar
		SUBLW	0x04
		BTFSC	STATUS,C
		GOTO	PrepareNumberToCall00
; Number is out of range
		MOVLW	_NumberSelectionError
		GOTO	CriticalError
PrepareNumberToCall00:
			MOVLW	D'11'
			MOVWF	TempCount
; copy number to dial from EEPROM to DialNumberBuffer
			MOVLW	DialNumberBuffer
			MOVWF	FSR
			CLRF	temp
; calculate EE_AddressL
			SWAPF	SelectionChar,w
			ANDLW	0x30
			MOVWF	EE_AddressL
; process digits in number
			MOVLW	DialNumberBuffer
			MOVWF	FSR
			MOVLW	D'11'+1
			MOVWF	TempCount
PrepareNumberToCall01:
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			IORLW	0x00			; check for zero
			BTFSC	STATUS,Z
			GOTO	PrepareNumberToCall02
			CALL	CheckDigitRange
			BTFSS	STATUS,Z
			GOTO	PrepareNumberToCallRetOne
			MOVF	EE_DataL,w
			MOVWF	INDF

			INCF	EE_AddressL,f
			INCF	FSR,f
			DECFSZ	TempCount,f
			GOTO	PrepareNumberToCall01
			GOTO	ReturnOne
PrepareNumberToCall02:
; terminate number
			CLRF	INDF
			RETURN
PrepareNumberToCallRetOne:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; in: w
; out: zero flag is set of w='0'..'9'
CheckDigitRange:
			MOVWF	SelectionChar
			MOVLW	'0'
			SUBWF	SelectionChar,w
			BTFSS	STATUS,C
			GOTO	CheckDigitRangeErr
			MOVLW	'9'+1
			SUBWF	SelectionChar,w
			BTFSC	STATUS,C
			GOTO	CheckDigitRangeErr
			GOTO	ReturnZero
CheckDigitRangeErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Timing: 36 (including CALL)
FlashRedLED:
			DECF	FlashCountL,f
			MOVF	FlashCountL,w
			SUBLW	0xFF
			BTFSC	STATUS,Z
			DECF	FlashCountH,f

			MOVF	FlashCountL,w
			IORWF	FlashCountH,w
			BTFSS	STATUS,Z
			GOTO	FlashRedLED02	; not zero
			NOP
; counter is zero
			CALL	InitFlashCounter	; 8
			CALL	InverseRedLED		; 12
			GOTO	FlashRedRet
FlashRedLED02:
			CALL	DelayN20
			GOTO	FlashRedRet
FlashRedRet:
			RETURN

;--------------------------------------------------------------------
_LED_FlashCounter	EQU	0x4C00
; Timing: 8 (including CALL)
InitFlashCounter:
			MOVLW	LOW	_LED_FlashCounter
			MOVWF	FlashCountL
			MOVLW	HIGH	_LED_FlashCounter
			MOVWF	FlashCountH
			RETURN

;--------------------------------------------------------------------
; Timing: 12 (including CALL)
InverseRedLED:
			MOVLW	1<<_RedLED
			XORWF	RAMportB,f
			GOTO	UpdatePortB

;--------------------------------------------------------------------
_WaitTerminalTimeout	EQU	0x8000		;
SetWaitTerminalTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitTerminalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitTerminalTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DTMF_DropoutTimeout	EQU	D'2975'		; 5950 = about 40ms ???
SetDTMF_DropoutTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DTMF_DropoutTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_LED_OffTimeout		EQU	D'65534'		;
_LED_OffTimeoutG	EQU	D'0'
SetLED_OffTimeout:
			MOVLW	_LED_OffTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OffTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OffTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_OnTimeout		EQU	D'1000'		;
_LED_OnTimeoutG		EQU	D'0'
SetLED_OnTimeout:
			MOVLW	_LED_OnTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OnTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OnTimeout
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
; Create a Call Command	(guaranteed)
_NumberOfAttempts2Call	EQU	3
; out: zero flag is set if success
_NumberTimeoutTime	EQU	D'50'	; if modified then _NumberTimeout (word),
; _NumberTimeoutG (byte) need to be modified also

CreateCallW:
			MOVLW	_NumberOfAttempts2Call
			MOVWF	TempCount
CreateCallW01:
; initialize connection
			CALL	InitConnectionW
			BTFSS	STATUS,Z
			GOTO	CreateCallW_Err
			CALL	DelayRest
			CALL	SendCommand02

			CALL	CheckResponse02a
			BTFSC	STATUS,Z
			GOTO	CreateCallW02		; continue if OK
CreateCallW02x:
	MOVLW	'E'
	CALl	T_SendChar
; if no data from ME
			DECFSZ	TempCount,f
			GOTO	CreateCallW01	; try again
			GOTO	CreateCallW_Err	; out of attempts
CreateCallW02:
;	MOVLW	'k'
;	CALl	T_SendChar
			CALL	CheckResponse02b
			BTFSC	STATUS,Z
			GOTO	CreateCallW02a		; continue if OK
			GOTO	CreateCallW02x
CreateCallW02a:
;	MOVLW	'K'
;	CALl	T_SendChar

; Result is OK
			GOTO	ReturnZero
CreateCallW_Err:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Release a Call Command
; out: zero flag is set if success
_NumberOfAttempts2Release	EQU	3
ReleaseCallW:
			MOVLW	_NumberOfAttempts2Release
			MOVWF	TempCount
ReleaseCallW01:
; initialize connection
			CALL	InitConnectionW
			BTFSS	STATUS,Z
			GOTO	ReleaseCallW_Err

			CALL	DelayRest
			CALL	SendCommand03

			CALL	CheckResponse02a	; ==3a
			BTFSC	STATUS,Z
			GOTO	ReleaseCallW02a		; continue if OK
ReleaseCallW02x:
; if no data from ME
			DECFSZ	TempCount,f
			GOTO	ReleaseCallW01		; try again
			GOTO	ReleaseCallW_Err	; out of attempts
ReleaseCallW02a:
			CALL	CheckResponse03b
			BTFSC	STATUS,Z
			GOTO	ReleaseCallW02		; continue if OK
			GOTO	ReleaseCallW02x
ReleaseCallW02:
; Result is OK
#if DEBUG
			MOVLW	'r'
			CALL	T_SendChar
#endif
			GOTO	ReturnZero
ReleaseCallW_Err:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Release a Call command
SendCommand03:
; Send command sequence
; 1F 00 10 40 00 DataLength=04 00 01 7C 03 pn cs
; initialize checksum
			CLRF	ChecksumW

			MOVLW	HIGH	DataSet03w
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet03w
			MOVWF	DataSetAddrL
			MOVLW	_DataSet03wLength
			MOVWF	DataSetLength
			CLRF	ChecksumW

			CALL	SendDataSet
			GOTO	SendDataSetTail

;--------------------------------------------------------------------
; Create a Call command
; in: [DialNumberBuffer] - number to dial (zero-terminated string)
SendCommand02:
; Send command sequence
; 1F 00 10 40 00 DataLength=0C 00 01 7C 01 n1 n2 n3 n4 n5 n6.. nn 00 pn cs
; where n1..nn - number to dial as chars of string

; calculate number of digits to dial
			MOVLW	DialNumberBuffer
			MOVWF	FSR
			CLRF	Offset
SCMD02_00:
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	SCMD02_01
			INCF	Offset,f
			INCF	FSR,f
			MOVLW	DialNumberBufferEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	SCMD02_00
; end of number not found in buffer area
			MOVLW	_NumberArgError
			GOTO	CriticalError
SCMD02_01:
; calculate length parameter for MBUS
			MOVLW	0x05
			ADDWF	Offset,w
			MOVWF	DataLength

			MOVLW	HIGH	DataSet02w1
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet02w1
			MOVWF	DataSetAddrL
			MOVLW	_DataSet02w1Length
			MOVWF	DataSetLength
; initialize checksum
			CLRF	ChecksumW
			CALL	SendDataSet
; send number length
			MOVF	DataLength,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial

; send second part of the command
			MOVLW	HIGH	DataSet02w2
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet02w2
			MOVWF	DataSetAddrL
			MOVLW	_DataSet02w2Length
			MOVWF	DataSetLength
			CALL	SendDataSet
; send number to dial
			MOVLW	DialNumberBuffer
			MOVWF	FSR
SCMD02_02:
; check for zero byte
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	SCMD02_03
; not zero - send current digit to dial
			MOVF	INDF,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial

			INCF	FSR,f
			MOVLW	DialNumberBufferEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	SCMD02_02
; end of number not found in buffer area
			MOVLW	_NumberArgError
			GOTO	CriticalError
SCMD02_03:
; send required zero byte
			MOVLW	0x00
;			XORWF	ChecksumW,f
			CALL	P_SendSerial

			GOTO	SendDataSetTail

;--------------------------------------------------------------------
; Initialize Connection Command
InitConnection:
			CALL	SendCommand01

			CALL	CheckResponse01
			BTFSS	STATUS,Z
			GOTO	InitConnectionErr
; increment packet number after successful transfer
			INCF	PacketNumberW,f

#if DEBUG
			MOVLW	'O'
			CALL	T_SendChar
#endif
			GOTO	InitConnection_Ret
InitConnectionErr:
;			MOVLW	'x'
;			CALL	T_SendChar
			INCF	PacketNumberW,f
InitConnection_Ret:
			RETURN

;--------------------------------------------------------------------
; Initialize Connection Command
_NumberOfAttempts2Init	EQU	3
InitConnectionW:
			MOVLW	_NumberOfAttempts2Init
			MOVWF	InitConnectionCounter
InitConnectionW01:
			CALL	SendCommand01

			CALL	CheckResponse01
			BTFSS	STATUS,Z
			GOTO	InitConnectionErrW
; increment packet number after successful transfer
			INCF	PacketNumberW,f
#if DEBUG
			MOVLW	'i'
			CALL	T_SendChar
#endif
; OK
			GOTO	InitConnectionW_OK
InitConnectionErrW:
			INCF	PacketNumberW,f
			DECFSZ	InitConnectionCounter,f
			GOTO	InitConnectionW01
; error
			GOTO	ReturnOne
InitConnectionW_OK:
			GOTO	ReturnZero

;--------------------------------------------------------------------
; out: Z=1 if OK
SoftwareResetME:
#if NO_ME
			GOTO	ReturnZero
#else
; initialize connection
		CALL	InitConnectionW
		BTFSC	STATUS,Z
		GOTO	SoftwareResetMEok
; error resetting
		GOTO	ReturnOne
SoftwareResetMEok:
; software reset
		CALL	DelayRest
		CALL	SendCommand01c
		GOTO	ReturnZero
#endif

;--------------------------------------------------------------------
; Confirmation command
SendConfirmation01:
; Send sequence
; [00] [02] [01] 7F [PacketNumber] cs
; 
; initialize checksum
			CLRF	ChecksumW

; [00]
			MOVF	DATA00,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial
; [02]
			MOVF	DATA02,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial
; [01]
			MOVF	DATA01,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial

			MOVLW	0x7F
			XORWF	ChecksumW,f
			CALL	P_SendSerial

; send current packet number (which was read from the ME)
			MOVF	PacketNumberR,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial
; send checksum
			MOVF	ChecksumW,w
			GOTO	P_SendSerial

;--------------------------------------------------------------------
; Initialize Connection command
SendCommand01:
; Send command sequence
; 00 F8 05 E9 00 02 1D 00 1D pn cs

			MOVLW	HIGH	DataSet01w
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01w
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01Length
			MOVWF	DataSetLength
; initialize checksum
			CLRF	ChecksumW

			CALL	SendDataSet
			GOTO	SendDataSetTail

;--------------------------------------------------------------------
SendCommand01a:
; Send command sequence
; 1F 00 1D D0 00 01 04 pn cs

			MOVLW	HIGH	DataSet01a
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01a
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01aLength
			MOVWF	DataSetLength
; initialize checksum
			CLRF	ChecksumW

			CALL	SendDataSet
			GOTO	SendDataSetTail

;--------------------------------------------------------------------
SendCommand01b:
; Send command sequence
; 1F 00 10 40 00 04(==Length) 00 01 64 01 pn cs

			MOVLW	HIGH	DataSet01b
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01b
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01bLength
			MOVWF	DataSetLength
; initialize checksum
			CLRF	ChecksumW

			CALL	SendDataSet
			GOTO	SendDataSetTail

;--------------------------------------------------------------------
; Software Reset
SendCommand01c:
; Send command sequence
; 1F 00 10 40 00 04(==Length) 00 01 64 03 pn cs

			MOVLW	HIGH	DataSet01c
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01c
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01cLength
			MOVWF	DataSetLength
; initialize checksum
			CLRF	ChecksumW

			CALL	SendDataSet
			GOTO	SendDataSetTail

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
; also updates ChecksumW
SendDataSet:
			CLRF	ByteCounter	; pointer
SendDataSet01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			XORWF	ChecksumW,f
			CALL	P_SendSerial

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	SendDataSet01
			RETURN

;--------------------------------------------------------------------
; sends PacketNumberW and calculates and sends ChecksumW
SendDataSetTail:
; sends packet number
			MOVF	PacketNumberW,w
			XORWF	ChecksumW,f
			CALL	P_SendSerial
; sends checksum
			MOVF	ChecksumW,w
			GOTO	P_SendSerial

;--------------------------------------------------------------------
VerifyDataSetC:
			BCF	Flag,_NoDataCompare
;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; in: Flag,_NoDataCompare
; out: Z=1 if data is the same (compare successful)
; also updates Checksum
VerifyDataSet:
			CLRF	DATA00
			CLRF	DATA01
			CLRF	DATA02
			CLRF	ByteCounter	; pointer
VerifyDataSet01:
			CALL	GetByteFromME
			BTFSC	STATUS,Z
			GOTO	VerifyDataSet1FalseA
; current byte received OK
			XORWF	ChecksumR,f
			MOVWF	DataTemp

			MOVLW	0x00
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	VDS01
; remember first byte from phone to DATA00
			MOVF	DataTemp,w
			MOVWF	DATA00
			GOTO	VDSnxt
VDS01:
			MOVLW	0x01
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	VDS02
; remember second byte from phone to DATA01
			MOVF	DataTemp,w
			MOVWF	DATA01
			GOTO	VDSnxt
VDS02:
			MOVLW	0x02
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	VDS03
; remember first byte from phone to DATA02
			MOVF	DataTemp,w
			MOVWF	DATA02
			GOTO	VDSnxt
VerifyDataSet01x:
			INCF	ByteCounter,f
			GOTO	VerifyDataSet01
VDS03:
VDSnxt:
			BTFSC	Flag,_NoDataCompare
			GOTO	VerifyDataSet01x
; compare with current byte from program memory array
			MOVF	ByteCounter,w
			CALL	GetDataByte
			SUBWF	DataTemp,w
			BTFSS	STATUS,Z
			GOTO	VerifyDataSet1False		; compare error
; compare OK
			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	VerifyDataSet01
; all data verified OK
			GOTO	VerifyDataSet1Ok
VerifyDataSet1FalseA:
			BTFSS	Flag,_NoDataCompare
			GOTO	VerifyDataSet1False
; Result is always OK
VerifyDataSet1Ok:
			GOTO	ReturnZero
VerifyDataSet1False:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; reads packet number (pn) and checksum (cs) and verifies checksum
; in: Flag,_ReadPacketNumber (if 1 then Reads PacketNumberR)
; out: Z=1 if data is OK (checksum verified)
VerifyDataSetTail:
			CALL	GetByteFromME
			BTFSC	STATUS,Z
			GOTO	VerifyDataSetTailFalse
; current byte received OK
			BTFSC	Flag,_ReadPacketNumber
			MOVWF	PacketNumberR

			XORWF	ChecksumR,f

; compare packet number (just read) with PacketNumberR
			BTFSC	Flag,_ReadPacketNumber
			GOTO	VerifyDataSetTail0	; skip compare
			SUBWF	PacketNumberR,w
			BTFSS	STATUS,Z
			GOTO	VerifyDataSetTailFalse
; compare OK
VerifyDataSetTail0:
; get checksum value (last byte of the packet)
			CALL	GetByteFromME
			BTFSC	STATUS,Z
			GOTO	VerifyDataSetTailFalse
; current byte received OK
			XORWF	ChecksumR,f
			BTFSS	STATUS,Z
			GOTO	VerifyDataSetTailFalse	; Checksum error
; checksum is OK
			GOTO	ReturnZero
VerifyDataSetTailFalse:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; only checksum is verified
CheckResponseNoVerify:
			BSF	Flag,_NoDataCompare
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
			GOTO	CheckResponseNoVerifyFalse
			BSF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponseNoVerifyFalse
; verified OK
CheckResponseNoVerifyOk:
			GOTO	ReturnZero
CheckResponseNoVerifyFalse:
; response is not recognized
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Z=1 if OK
; Should be 3 equal packets:
; 1F F8 00 D8 00 01 55 pn cs
; 1F F8 00 D8 00 01 55 pn cs
; 1F F8 00 D8 00 01 55 pn cs
CheckResponse01:
; Packet #1
			MOVLW	HIGH	DataSet01
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01Length
			MOVWF	DataSetLength
			CLRF	ChecksumR

			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse01_False
			BSF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse01_False
; Packet #2
			CLRF	ChecksumR
			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse01_False
			BCF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse01_False
; Packet #3
			CLRF	ChecksumR
			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse01_False
			BCF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse01_False
; verified OK
CheckResponse01_Ok:
			GOTO	ReturnZero
CheckResponse01_False:
; response is not recognized
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Should be the following:
; 1F 1D 00 D0 00 01 05 pn cs
CheckResponse01a:
			MOVLW	HIGH	DataSet01ar
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01ar
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01arLength
			MOVWF	DataSetLength
			CLRF	ChecksumR

			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse01a_False
			BSF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse01a_False
; verified OK
CheckResponse01a_Ok:
			GOTO	ReturnZero
CheckResponse01a_False:
; response is not recognized
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 7F pn cs
CheckResponse02a:
			MOVLW	HIGH	DataSet02a
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet02a
			MOVWF	DataSetAddrL
			MOVLW	_DataSet02aLength
			MOVWF	DataSetLength
			CLRF	ChecksumR

			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse02a_False
			BSF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse02a_False
; verified OK
CheckResponse02a_Ok:
			GOTO	ReturnZero
CheckResponse02a_False:
; response is not recognized
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 40 00 04 01 01 7C 01 pn cs
CheckResponse02b:
			MOVLW	HIGH	DataSet02b
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet02b
			MOVWF	DataSetAddrL
			MOVLW	_DataSet02bLength
			MOVWF	DataSetLength
			CLRF	ChecksumR

			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse02b_False
			BSF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse02b_False
; verified OK
CheckResponse02b_Ok:
			GOTO	ReturnZero
CheckResponse02b_False:
; response is not recognized
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 40 00 04 01 01 7C 03 pn cs
CheckResponse03b:
			MOVLW	HIGH	DataSet03b
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet03b
			MOVWF	DataSetAddrL
			MOVLW	_DataSet03bLength
			MOVWF	DataSetLength
			CLRF	ChecksumR

			CALL	VerifyDataSetC
			BTFSS	STATUS,Z
			GOTO	CheckResponse03b_False
			BSF	Flag,_ReadPacketNumber
			CALL	VerifyDataSetTail
			BTFSS	STATUS,Z
			GOTO	CheckResponse03b_False
; verified OK
CheckResponse03b_Ok:
			GOTO	ReturnZero
CheckResponse03b_False:
; response is not recognized
			GOTO	ReturnOne

;--------------------------------------------------------------------
; send serial data to the phone
P_SendSerial:
			GOTO	SendChar

;--------------------------------------------------------------------
; Get current byte from the ME
; Z=1 if timeout
;_Timeout		EQU	0x0134	; 0x0134 = (0x150-0x118)/2 = time to detect single packet
_Timeout		EQU	0x3020	; 50ms (appx) phone timeout
_TimeoutG		EQU	0x00
GetByteFromME:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the phone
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
; get phone data
			GOTO	GetChar_
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromMEFin
GetByteFromMEFin:
			RETURN

;--------------------------------------------------------------------
; Controller to ME communications
; get character from serial port
; RX1 pin on PORTB
; Do not make a CALL to here
GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
GetChar_:
			BSF	Flag,_Parity
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
			BTFSS	PORTB,_RX1	;^
			GOTO	RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

			BTFSS	PORTB,_RX1	;^
			BCF	Flag,_Parity
			CALL	RS232_Delay2R

; Check Stop bit - should be always 1
			BTFSC	PORTB,_RX1	;^
			GOTO	RX_Error_

; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
#if 0
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
#endif
			BTFSS	STATUS,Z
			GOTO	RX_Error_
; do nothing
RX_Error_:
			MOVF	RX_TempChar,w
			GOTO	GetChar_Ret	; RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSS	PORTB,_RX1	;^
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10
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
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
; Controller to ME communications
; send char to serial port
SendChar:
; software implemented serial communications
			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit

; Send 'Start' bit
			ANDLW	0x00
			CALL	TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	TX_Out_

; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	TX_Out_

; Send 'Stop' bit
			CLRW
			ADDLW	0x01
			CALL	TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
TX_Out_:
			BTFSC	STATUS,Z	;^
			GOTO	TX_OUT01_
			NOP
			BCF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2
TX_OUT01_:		
			BSF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2

; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2

;--------------------------------------------------------------------
Delay1s:
			MOVLW	D'10'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone detected
Delay1sT:
			MOVLW	D'10'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01T
Delay100ms01T:
#if CLOCK==D'9216000'
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			movlw	D'100'
			movwf	DelayTemp3
Delay100ms02T:
			MOVLW	D'99'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02T
Delay100mks01T:
			GOTO	$+1
			GOTO	$+1
Delay100mks02T:
			BTFSC	PORTB,_StD
			GOTO	ReturnZero	; tone detected

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01T	; 23 commands this cycle

			decfsz	DelayTemp3,f
			goto	Delay100ms02T
#else
		ERROR "Unsupported clock speed"
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01T

			GOTO	ReturnOne

;--------------------------------------------------------------------
Delay100ms:
			MOVLW	D'1'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
DelayRest:
; 300ms
			MOVLW	D'3'
			MOVWF	DelayTemp2

Delay100ms01:
#if CLOCK==D'9216000'
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			movlw	D'100'
			movwf	DelayTemp3
Delay100ms02:
			MOVLW	D'99'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02
Delay100mks01:
			GOTO	$+1
			GOTO	$+1
Delay100mks02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01	; 23 commands this cycle

			decfsz	DelayTemp3,f
			goto	Delay100ms02
#else
		ERROR "Unsupported clock speed"
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01

			RETURN

;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_TX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTB
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTB,_TRX
#else
			BTFSS	PORTB,_TRX
#endif
			GOTO	T_RX_Error_

#if PARITY
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	HexValue
; display error message
			MOVLW	HIGH	CriticalErrorMsg
			MOVWF	DataSetAddrH
			MOVLW	LOW	CriticalErrorMsg
			MOVWF	DataSetAddrL
			MOVLW	_CriticalErrorMsgLength
			MOVWF	DataSetLength
			CALL	DisplayMessage

			MOVF	HexValue,w
			CALL	DisplayHexValue

CriticalError01:
			CALL	RedLEDon
			CALL	Delay100ms
			CALL	RedLEDoff
			CALL	Delay100ms
			GOTO	CriticalError01

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	T_SendChar


;--------------------------------------------------------------------
; Timing: 11 commands
RedLEDon:
			BSF	RAMportB,_RedLED		; 1
			GOTO	UpdatePortB		; 8

;--------------------------------------------------------------------
; Timing: 11 commands
RedLEDoff:
			BCF	RAMportB,_RedLED		; 1
			GOTO	UpdatePortB		; 8

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
DelayN20:		GOTO	$+1
DelayN18:		GOTO	$+1
			GOTO	$+1
			GOTO	$+1
DelayN12:		GOTO	$+1
DelayN10:		GOTO	$+1
DelayN08:		GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			BSF	STATUS,RP0	; select bank 1

; interrupt on falling edge 
			MOVLW	(1<<NOT_RBPU)|(1<<T0SE)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)	;|(1<<INTEDG)
			MOVWF	OPTION_REG & 0x7F

			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			BCF	STATUS,RP0	; select bank 0

			RETURN

;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportB
; initialize variables and ports
; for EEPROM
			BCF	RAMportA,_EE_SCL
			BCF	RAMportA,_EE_SDA
; for DTMF decoder
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			CALL	UpdatePortB

			RETURN

;--------------------------------------------------------------------
; 24LC02 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

; 2048bits/8=256bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x0F	; actually used only 8 bytes

;--------------------------------------------------------------------
; Read EEPROM Data to RAM and verify data integrity
; Read 16 bytes of data
ReadEE_AllData:
			MOVLW	EE_Buffer
			MOVWF	FSR

			CLRF	EE_AddressL
EE_ReadAllData01:
			CALL	ReadByteFromEE
; here are the data
			MOVF	EE_DataL,w
			MOVWF	INDF
; verify data (read again and compare)
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	ReadEE_AllDataErr
; data verified ok
			INCF	FSR,f
; check for address
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			GOTO	EE_ReadAllData01	; continue to process next address
ReadEE_AllDataErr:
			MOVLW	_EEPROM_ReadError
			GOTO	CriticalError
EE_SignatureError:
			MOVLW	_EE_SignatureError
			GOTO	CriticalError
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError
EE_ReadAllDataRet:
; verify EEPROM signature
			MOVLW	EE_Buffer
			MOVWF	FSR
			MOVLW	HIGH	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
			INCF	FSR,f
			MOVLW	LOW	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
; signature is OK
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	SetDataDirPICtoEE
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	SetDataDirPICtoEE
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN
;--------------------------------------------------------------------
EE_Delay:
			GOTO	DelayN20

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataL
ReadByteFromEE:
#if INTERNAL_EEPROM
	ERROR	"Not supported yet"
#else
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

			MOVLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			RETURN
#endif
;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTA,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data8a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock

			BTFSC	PORTA,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
DataSet01:
			RETLW	0x1F
			RETLW	0xF8
			RETLW	0x00
			RETLW	0xD8
			RETLW	0x00
			RETLW	0x01
			RETLW	0x55
_DataSet01Length	EQU	$-DataSet01

;--------------------------------------------------------------------
DataSet01a:
			RETLW	0x1F
			RETLW	0x00
			RETLW	0x1D
			RETLW	0xD0
			RETLW	0x00
			RETLW	0x01
			RETLW	0x04
_DataSet01aLength	EQU	$-DataSet01a

;--------------------------------------------------------------------
DataSet01w:
			RETLW	0x00
			RETLW	0xF8
			RETLW	0x05
			RETLW	0xE9
			RETLW	0x00
			RETLW	0x02
			RETLW	0x1D
			RETLW	0x00
			RETLW	0x1D
_DataSet01wLength	EQU	$-DataSet01w

;--------------------------------------------------------------------
DataSet01b:
			RETLW	0x1F
			RETLW	0x00
			RETLW	0x10
			RETLW	0x40
			RETLW	0x00
			RETLW	0x04
			RETLW	0x00
			RETLW	0x01
			RETLW	0x64
			RETLW	0x01
_DataSet01bLength	EQU	$-DataSet01b

;--------------------------------------------------------------------
DataSet01c:
			RETLW	0x1F
			RETLW	0x00
			RETLW	0x10
			RETLW	0x40
			RETLW	0x00
			RETLW	0x04
			RETLW	0x00
			RETLW	0x01
			RETLW	0x64
			RETLW	0x03
_DataSet01cLength	EQU	$-DataSet01c
;--------------------------------------------------------------------
DataSet01ar:
			RETLW	0x1F
			RETLW	0x1D
			RETLW	0x00
			RETLW	0xD0
			RETLW	0x00
			RETLW	0x01
			RETLW	0x05
_DataSet01arLength	EQU	$-DataSet01ar

;--------------------------------------------------------------------
DataSet02a:
			RETLW	0x1F
			RETLW	0x10
			RETLW	0x00
			RETLW	0x7F
_DataSet02aLength	EQU	$-DataSet02a

;--------------------------------------------------------------------
DataSet02b:
			RETLW	0x1F
			RETLW	0x10
			RETLW	0x00
			RETLW	0x40
			RETLW	0x00
			RETLW	0x04
			RETLW	0x01
			RETLW	0x01
			RETLW	0x7C
			RETLW	0x01
_DataSet02bLength	EQU	$-DataSet02b

;--------------------------------------------------------------------
DataSet02w1:
			RETLW	0x1F
			RETLW	0x00
			RETLW	0x10
			RETLW	0x40
			RETLW	0x00
_DataSet02w1Length	EQU	$-DataSet02w1
DataSet02w2:
			RETLW	0x00
			RETLW	0x01
			RETLW	0x7C
			RETLW	0x01
_DataSet02w2Length	EQU	$-DataSet02w2

;--------------------------------------------------------------------
DataSet03b:
			RETLW	0x1F
			RETLW	0x10
			RETLW	0x00
			RETLW	0x40
			RETLW	0x00
			RETLW	0x04
			RETLW	0x01
			RETLW	0x01
			RETLW	0x7C
			RETLW	0x03
_DataSet03bLength	EQU	$-DataSet03b

;--------------------------------------------------------------------
DataSet03w:
			RETLW	0x1F
			RETLW	0x00
			RETLW	0x10
			RETLW	0x40
			RETLW	0x00
			RETLW	0x04	; DataLength
			RETLW	0x00
			RETLW	0x01
			RETLW	0x7C
			RETLW	0x03
_DataSet03wLength	EQU	$-DataSet03w

;--------------------------------------------------------------------
TerminalMenu:
			CALL	RedLEDon
			MOVLW	HIGH	ID_String
			MOVWF	DataSetAddrH
			MOVLW	LOW	ID_String
			MOVWF	DataSetAddrL
			MOVLW	_ID_StringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff

; read EEPROM
;;			CALL	ReadEE_AllData
			RETURN

;--------------------------------------------------------------------
ID_String:
			RETLW	'N'
			RETLW	'K'
			RETLW	'_'
			RETLW	'A'
			RETLW	'L'
			RETLW	'R'
			RETLW	'M'
			RETLW	' '
			RETLW	'v'
			RETLW	VERSION_STRING0
			RETLW	'.'
			RETLW	VERSION_STRING1
			RETLW	VERSION_STRING2
			RETLW	CR
			RETLW	LF
			RETLW	LF
_ID_StringLength	EQU	$-ID_String

CriticalErrorMsg:
			RETLW	CR
			RETLW	LF
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	':'
			RETLW	' '
_CriticalErrorMsgLength	EQU	$-CriticalErrorMsg

			END

