; Date: 22-Feb-2001 Rev. A
;--------- Project 'PBX to N5110 interface (3 channels version)' ---------
; Status: not tested yet
; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK 9216000

; PIC16F877 (test version) of PIC16C622A (final version)
#define PIC16F877	1
#define DEBUG	0

		TITLE	"Project"
#if PIC16F877
		LIST P=16F877
#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
#else
		LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF
#endif

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"

;CR		EQU	0x0D
;LF		EQU	0x0A

		ORG	0x0000

		CLRF    PCLATH		; ensure page bits are cleared
		GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		CALL	RedLEDoff

		CALL	Init
		CALL	InitSerial
#if PIC16F877
		GOTO	Test05
#endif
		GOTO	MainProcessStart
;--------------------------------------------------------------------
#if PIC16F877
Test:
		CALL	RedLEDon
		MOVLW	'T'
		CALL	T_SendChar
		MOVLW	'e'
		CALL	T_SendChar
		MOVLW	's'
		CALL	T_SendChar
		MOVLW	't'
		CALL	T_SendChar
		MOVLW	':'
		CALL	T_SendChar
		CALL	RedLEDoff

TestCC:
		CALL	T_GetChar
		MOVWF	temp
		MOVF	temp,w
		SUBLW	'q'
		BTFSC	STATUS,Z
		GOTO	Test01

		MOVF	temp,w
		SUBLW	'w'
		BTFSC	STATUS,Z
		GOTO	Test02

		MOVF	temp,w
		SUBLW	'e'
		BTFSC	STATUS,Z
		GOTO	Test03

		MOVF	temp,w
		SUBLW	'a'
		BTFSC	STATUS,Z
		GOTO	Test04

		MOVF	temp,w
		SUBLW	's'
		BTFSC	STATUS,Z
		GOTO	Test05

		MOVF	temp,w
		MOVWF	Offset
		CALL	RedLEDoff
		MOVF	Offset,w
		CALL	T_SendChar
		GOTO	Test
Test01:
		CALL	InitConnectionW
		GOTO	Test
Test02:
		MOVLW	0x2
		MOVWF	NumberBuffer+3
		MOVLW	0x1
		MOVWF	NumberBuffer+4
		MOVLW	0x1
		MOVWF	NumberBuffer+5
		MOVLW	0x4
		MOVWF	NumberBuffer+6
		MOVLW	0x4
		MOVWF	NumberBuffer+7
		MOVLW	0x5
		MOVWF	NumberBuffer+8
		MOVLW	0x6
		MOVWF	NumberBuffer+9
		CALL	CreateCallW
		GOTO	Test
Test03:
		CALL	ReleaseCallW
		GOTO	Test
Test04:
		CALL	InitConnection
		GOTO	TestCC
Test05:
		MOVLW	HIGH	DataSet01
		MOVWF	DataSetAddrH
		MOVLW	LOW	DataSet01
		MOVWF	DataSetAddrL
		MOVLW	_DataSet01Length
		MOVWF	DataSetLength
		CLRF	ChecksumR
		CALL	VerifyDataSet
		GOTO	TestCC
#endif
;--------------------------------------------------------------------
Init:
		CLRF	RAMportA
		CLRF	RAMportB

		CLRF	PacketNumberR
		CLRF	PacketNumberW
		MOVLW	_Init
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
MainProcessStart:
; set initial state
		MOVLW	_Init
		CALL	SetState

; Main Cycle
MainProcess:
		CLRWDT
		CALL	Branch		;
		GOTO	$+1
		GOTO	MainProcess

;--------------------------------------------------------------------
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
_WaitingForPBXup	EQU	0x01
			GOTO	WaitingForPBXup		; 1
_WaitingForPulse	EQU	0x02
			GOTO	WaitingForPulse		; 2
_GotUpperLevel		EQU	0x03
			GOTO	GotUpperLevel		; 3
_GotLowerLevel		EQU	0x04
			GOTO	GotLowerLevel		; 4
_DigitOutOfRange	EQU	0x05
			GOTO	DigitOutOfRange		; 5
_TooManyDigitsError	EQU	0x06
			GOTO	TooManyDigitsError	; 6
_NumberIsDialed		EQU	0x07
			GOTO	NumberIsDialed		; 7
_Confirmation		EQU	0x08
			GOTO	Confirmation		; 8
_NumberOutOfRange	EQU	0x09
			GOTO	NumberOutOfRange	; 9
_NothingDialed		EQU	0x0A
			GOTO	NothingDialed		; 0xA
_WaitForLineFree	EQU	0x0B
			GOTO	WaitForLineFree		; 0xB
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	0x01	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
InitState:
		CALL	RedLEDoff
		CALL	ClearNumberBuffer
		MOVLW	_WaitingForPBXup
		CALL	SetState

		CALL	ReleaseCallW
		BTFSC	STATUS,Z
		GOTO	InitState01	; continue
; error releasing a call
InitState01:
; change state
		RETURN

;--------------------------------------------------------------------
; Waiting for low voltage in the line (when PBX occupies it)
WaitingForPBXup:
		CALL	GetLineState
		BTFSS	STATUS,Z
		GOTO	WaitingForPBXupRet
; low voltage
; change state
		BSF	Flag,_ToneGen
		BSF	Flag,_CheckFor8
		CALL	SetWaitForPulseTimeout
		CALL	ClearElapsedTimeG
		CALL	RedLEDon
		MOVLW	_WaitingForPulse
		CALL	SetState
;		GOTO	WaitingForPBXupRet
WaitingForPBXupRet:
		RETURN

;--------------------------------------------------------------------
; 
WaitingForPulse:
		CALL	GetLineState		; 9
		BTFSC	STATUS,Z		; 1
		GOTO	WaitingForPulse01	; 2
; high voltage
; change state
		CALL	RedLEDoff		; 20
		CLRF	CurrentDigit		; initialize pulse counter
		CLRF	DigitsCounter
		CALL	ClearElapsedTimeG
		CALL	SetDigitTimeout
		MOVLW	_GotUpperLevel
		CALL	SetState
		GOTO	WaitingForPulseRet
WaitingForPulse01:
		CALL	DialToneGen		; 2836
		CALL	TimeoutCheck		; 18
		BTFSS	STATUS,Z		; 1
		GOTO	WaitingForPulse02	; 2
; if timeout
		BCF	RAMportB,_TN1
		MOVF	RAMportB,w
		MOVWF	PORTB
; change state
		CALL	RedLEDoff
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		GOTO	WaitingForPulseRet
WaitingForPulse02:
		CALL	IncElapsedTime		; 9
		GOTO	WaitingForPulse		; 2
WaitingForPulseRet:
		RETURN

;--------------------------------------------------------------------
; in: Flag,_ToneGen
; Timing: 2836
; 2880 commands for half of the period (400Hz frequency)
DialToneGen:
#if CLOCK==9216000
; 2(CALL)+2+235*12+4+6+2(RET)=4+2820+13=2836
		MOVLW	.235		; 1
		MOVWF	DelayTemp1	; 1
DialToneGen01:
; 235*12=2820
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		DECFSZ	DelayTemp1,f
		GOTO	DialToneGen01	; nn*12 this cycle
		NOP
		GOTO	$+1		; 2
		GOTO	$+1		; 2
; Update port (tone bit)
		MOVLW	0x00		; 1
		BTFSC	Flag,_ToneGen	; 1
		MOVLW	1<<_TN1	; 1
		XORWF	RAMportB,f	; 1
		MOVF	RAMportB,w	; 1
		MOVWF	PORTB		; 1
#else
	ERROR: Unsupported clock value
#endif
		RETURN

;--------------------------------------------------------------------
GotUpperLevel:
		CALL	GetLineState
		BTFSS	STATUS,Z
		GOTO	GotUpperLevel01
; low voltage
; change state
		CALL	ClearElapsedTimeG
		BSF	Flag,_CheckDigitTimeout
		MOVLW	_GotLowerLevel
		CALL	SetState
		CALL	RedLEDoff		; 20
; 
		INCF	CurrentDigit,f
		MOVLW	D'10'+1		; max. pulse count
		SUBWF	CurrentDigit,w
		BTFSS	STATUS,C
		GOTO	GotUpperLevel01

; if >10 pulses counted then error
		MOVLW	_DigitOutOfRange
		CALL	SetState
		GOTO	GotUpperLevelRet
; high voltage
GotUpperLevel01:
		CALL	IncElapsedTime
		CALL	TimeoutCheckG
		BTFSS	STATUS,Z
		GOTO	GotUpperLevelRet
; if timeout
; hang up
		CALL	SetWaitForLineFreeTimeout
		MOVLW	_WaitForLineFree
		CALL	SetState
		GOTO	GotUpperLevelRet
GotUpperLevelRet:
		RETURN

;--------------------------------------------------------------------
GotLowerLevel:
		CALL	GetLineState
		BTFSC	STATUS,Z
		GOTO	GotLowerLevel00
; high voltage
; change state
		CALL	RedLEDon
		CALL	ClearElapsedTimeG
		MOVLW	_GotUpperLevel
		CALL	SetState
		GOTO	GotLowerLevelRet
; low voltage
GotLowerLevel00:
		CALL	IncElapsedTime
		CALL	SetNumberTimeout
		CALL	TimeoutCheckG
		BTFSS	STATUS,Z
		GOTO	GotLowerLevel01
; number timeout
		CALL	SetDigitTimeout
		MOVLW	_NumberIsDialed
		CALL	SetState
		GOTO	GotLowerLevelRet
GotLowerLevel01:
		CALL	SetDigitTimeout
		BTFSS	Flag,_CheckDigitTimeout
		GOTO	GotLowerLevel02
		CALL	TimeoutCheckG		; 18
		BTFSS	STATUS,Z
		GOTO	GotLowerLevelRet
; if Digit Timeout then "Current digit is dialed"
; Finish dialing of current digit
; check if it's the first digit
;;		MOVF	DigitsCounter,f
;;		BTFSS	STATUS,Z
;;		GOTO	NotFirstDigit
; this is the first digit
; check flag
		BTFSS	Flag,_CheckFor8
		GOTO	GotLowerLevel01b
; check if first digit is '8'
		MOVLW	0x8
		SUBWF	CurrentDigit,w
		BTFSS	STATUS,Z
		GOTO	GotLowerLevel01a
; yes it's the first
; change state
; clear flag
		BCF	Flag,_CheckFor8
		BSF	Flag,_ToneGen
		CALL	SetWaitForPulseTimeout
		CALL	ClearElapsedTimeG
		CALL	RedLEDon
		MOVLW	_WaitingForPulse
		CALL	SetState
		GOTO	GotLowerLevelRet
GotLowerLevel01a:
; first digit is not '8'
		BCF	Flag,_CheckFor8		; reset flag
GotLowerLevelBsy:
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		GOTO	GotLowerLevelRet
GotLowerLevel01b:
		BCF	Flag,_CheckFor8		; reset flag
NotFirstDigit:
		CALL	StoreDigitToNumber
		BCF	Flag,_CheckDigitTimeout
		CLRF	CurrentDigit		; Clear Counter for new digit
		INCF	DigitsCounter,f

		CALL	CheckNumberValidity
		BTFSS	STATUS,Z
		GOTO	GotLowerLevelBsy	; wrong number
; number verified OK
; check if we have exact 3+7 digits in number
		MOVLW	0x0A		; 10
		SUBWF	DigitsCounter,w
		BTFSS	STATUS,Z
		GOTO	GotLowerLevel01y
; if we got 3+7 digits number
		CALL	RedLEDon
		CALL	DialCellNumber
		CALL	RedLEDoff
		CALL	SetWaitForLineFreeTimeout
		MOVLW	_WaitForLineFree
		CALL	SetState
		GOTO	GotLowerLevelRet
GotLowerLevel01y:
		MOVLW	_NumberBufferLength+1
		SUBWF	DigitsCounter,w
		BTFSS	STATUS,C
		GOTO	GotLowerLevelRet
; number buffer overflow		
		MOVLW	_TooManyDigitsError
		MOVWF	State
		GOTO	GotLowerLevelRet
GotLowerLevel02:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	GotLowerLevelRet
NumOutOfRange:
		MOVLW	_NumberOutOfRange
		MOVWF	State
		GOTO	GotLowerLevelRet

GotLowerLevelRet:
		RETURN

;--------------------------------------------------------------------
ClearNumberBuffer:
		MOVLW	NumberBuffer
		MOVWF	FSR
		MOVLW	_NumberBufferLength
		MOVWF	temp
ClearNumberBuffer01:
		CLRF	INDF
		INCF	FSR,f
		DECFSZ	temp,f
		GOTO	ClearNumberBuffer01
		RETURN

;--------------------------------------------------------------------
StoreDigitToNumber:
		MOVLW	NumberBuffer
		ADDWF	DigitsCounter,w
		MOVWF	FSR
		MOVF	CurrentDigit,w
		MOVWF	INDF
		RETURN

;--------------------------------------------------------------------
; Out: Z is set if OK
CheckNumberValidity:
		MOVF	DigitsCounter,f
		BTFSC	STATUS,Z
		GOTO	CheckNumberValidityOk	; if nothing in buffer
;
; check first 3 digits for '333'
		MOVLW	0x3+1
		SUBWF	DigitsCounter,w
		BTFSC	STATUS,C
		GOTO	CheckNumberValidityOk	; if
; if less or equal than 3 digits in buffer then do checking
		MOVLW	NumberBuffer+0
		MOVWF	FSR
		MOVF	DigitsCounter,w
		MOVWF	temp
; if one of 3 digits
CheckNumberValidity00:
		MOVLW	0x03
		SUBWF	INDF,w
		BTFSS	STATUS,Z
		GOTO	CheckNumberValidityErr
; current digit has been verified ok
		INCF	FSR,f
		DECFSZ	temp,f
		GOTO	CheckNumberValidity00
		GOTO	CheckNumberValidityOk
CheckNumberValidityErr:
		MOVLW	0x01
		IORLW	0x00
		RETURN
CheckNumberValidityOk:
		ANDLW	0x00
		RETURN

;--------------------------------------------------------------------
DigitOutOfRange:
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
TooManyDigitsError:
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
NumberIsDialed:
; check if number consists of 10 digits exactly
		MOVLW	_NumberBufferLength
		SUBWF	DigitsCounter,w
		BTFSS	STATUS,Z
		GOTO	NumberIsDialed01
; OK, number consist of 10 digits
; check number validity (prefix '333')
		MOVLW	0x3
		SUBWF	NumberBuffer+0,w
		BTFSS	STATUS,Z
		GOTO	NumberIsDialed01	; 
		MOVLW	0x3
		SUBWF	NumberBuffer+1,w
		BTFSS	STATUS,Z
		GOTO	NumberIsDialed01	; 
		MOVLW	0x3
		SUBWF	NumberBuffer+2,w
		BTFSS	STATUS,Z
		GOTO	NumberIsDialed01	; 
; number is valid
		CALL	DialCellNumber
		CALL	SetWaitForLineFreeTimeout
		MOVLW	_WaitForLineFree
		CALL	SetState
		GOTO	NumberIsDialedRet
; number not valid
NumberIsDialed01:
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		GOTO	NumberIsDialedRet
NumberIsDialedRet:
		RETURN

;--------------------------------------------------------------------
Confirmation:
		RETURN

;--------------------------------------------------------------------
DialCellNumber:
; process '0' digits in number
		MOVLW	NumberBuffer+3
		MOVWF	FSR
		MOVLW	0x7		; number length
		MOVWF	temp
DialCellNumber01:
		MOVLW	0x0A		; replace zero (0xA) with 0x0
		SUBWF	INDF,w
		BTFSC	STATUS,Z
		CLRF	INDF		;

		INCF	FSR,f
		DECFSZ	temp,f
		GOTO	DialCellNumber01

; convert digits of the number to chars
		MOVLW	'0'
		ADDWF	NumberBuffer+3,f
		ADDWF	NumberBuffer+4,f
		ADDWF	NumberBuffer+5,f
		ADDWF	NumberBuffer+6,f
		ADDWF	NumberBuffer+7,f
		ADDWF	NumberBuffer+8,f
		ADDWF	NumberBuffer+9,f

		CALL	CreateCallW
		BTFSC	STATUS,Z
		GOTO	DialCellNumber02
; error
		GOTO	DialCellNumber03
DialCellNumber02:
DialCellNumber03:
		RETURN

;--------------------------------------------------------------------
NumberOutOfRange:
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
_BysySignalHalfLength	EQU	D'200'
_WaitCounter		EQU	D'150'
NothingDialed:
		CALL	GetLineState		; 9
		BTFSC	STATUS,Z		; 1
		GOTO	NothingDialed00		; 2
; high voltage
NothingDialed0x:
; change state
		CALL	RedLEDoff
		CALL	ClearElapsedTimeG
		CALL	SetWaitForLineFreeTimeout
		MOVLW	_WaitForLineFree
		CALL	SetState
		GOTO	NothingDialedRet
NothingDialed00:
; create BUSY signal for PBX
		MOVLW	_BysySignalHalfLength
		MOVWF	TempCount
		BSF	Flag,_ToneGen
NothingDialed01:
		CALL	DialToneGen		; 2836
		CALL	TimeoutCheck		; 18
		BTFSS	STATUS,Z		; 1
		GOTO	NothingDialed01a	; 2
		GOTO	NothingDialedTimeout
NothingDialed02:
		MOVLW	_BysySignalHalfLength
		MOVWF	TempCount
		BCF	Flag,_ToneGen
NothingDialed03:
		CALL	DialToneGen		; 2836
		CALL	TimeoutCheck		; 18
		BTFSS	STATUS,Z		; 1
		GOTO	NothingDialed03a	; 2
		GOTO	NothingDialedTimeout
NothingDialed03a:
		CALL	GetLineState		; 9
		BTFSC	STATUS,Z		; 1
		GOTO	NothingDialed03b
		DECFSZ	WaitCounter,f
		GOTO	NothingDialed03c
		GOTO	NothingDialed0x		; 1/
NothingDialed03b:
		MOVLW	_WaitCounter
		MOVWF	WaitCounter
NothingDialed03c:
#if 0
; disable this to send busy signal forever (until line released)
		CALL	IncElapsedTime		; 9
#endif
		DECFSZ	TempCount,f
		GOTO	NothingDialed03		; 2
		GOTO	NothingDialed00
NothingDialed01a:
		CALL	GetLineState		; 9
		BTFSC	STATUS,Z		; 1
		GOTO	NothingDialed01b
		DECFSZ	WaitCounter,f
		GOTO	NothingDialed01c
		GOTO	NothingDialed0x		; 1/
NothingDialed01b:
		MOVLW	_WaitCounter
		MOVWF	WaitCounter
NothingDialed01c:
#if 0
; disable this to send busy signal forever (until line released)
		CALL	IncElapsedTime		; 9
#endif
		DECFSZ	TempCount,f		; 1
		GOTO	NothingDialed01		; 2
		GOTO	NothingDialed02
NothingDialedTimeout:
; if timeout
; clear sound bit
		BCF	RAMportB,_TN1
		MOVF	RAMportB,w
		MOVWF	PORTB
; change state
		CALL	RedLEDoff
		CALL	ClearElapsedTimeG
		CALL	SetWaitForLineFreeTimeout
		MOVLW	_WaitForLineFree
		CALL	SetState
		GOTO	NothingDialedRet
NothingDialedRet:

		RETURN

•;--------------------------------------------------------------------
; Wait until line voltage is high (for specified time duration)
WaitForLineFree:
		CALL	GetLineState		; 9
		BTFSC	STATUS,Z		; 1
		GOTO	WaitForLineFree02	; 2
; high voltage
		CALL	IncElapsedTime
		CALL	TimeoutCheckG		; 18
		BTFSS	STATUS,Z		; 1
		GOTO	WaitForLineFreeRet
; timeout
		MOVLW	_Init
		CALL	SetState
		GOTO	WaitForLineFreeRet
; if low voltage
WaitForLineFree02:
		CALL	FlashRedLED
		CALL	ClearElapsedTimeG
		GOTO	WaitForLineFreeRet
WaitForLineFreeRet:
		RETURN

;--------------------------------------------------------------------
FlashRedLED:
		DECFSZ	FlashCountL,f
		GOTO	FlashRedLED01
		DECF	FlashCountH,f
FlashRedLED01:
		MOVF	FlashCountL,w
		IORWF	FlashCountH,w
		BTFSS	STATUS,Z
		GOTO	FlashRedRet	; not zero
; zero counter
		CALL	InitFlashCounter
		CALL	InverseRedLED
FlashRedRet:
		RETURN

;--------------------------------------------------------------------
InitFlashCounter:
		MOVLW	0x90
		MOVWF	FlashCountL
		MOVLW	0x80
		MOVWF	FlashCountH
		RETURN

;--------------------------------------------------------------------
InverseRedLED:
		MOVLW	1<<_RedLED
		XORWF	RAMportA,f
		GOTO	UpdatePortA

;--------------------------------------------------------------------
_WaitForPulseTimeout	EQU	D'8000'		; appx 10 seconds
SetWaitForPulseTimeout:
		MOVLW	0x00
		MOVWF	TimeoutG
		MOVLW	HIGH	_WaitForPulseTimeout
		MOVWF	TimeoutH
		MOVLW	LOW	_WaitForPulseTimeout
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
_DoBusySignalTimeout	EQU	D'48000'	; appx 60 seconds
SetDoBusySignalTimeout:
		MOVLW	0x00
		MOVWF	TimeoutG
		MOVLW	HIGH	_DoBusySignalTimeout
		MOVWF	TimeoutH
		MOVLW	LOW	_DoBusySignalTimeout
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
_WaitForLineFreeTimeout		EQU	D'50'		;
SetWaitForLineFreeTimeout:
		MOVLW	0x00
		MOVWF	TimeoutG
		MOVLW	HIGH	_WaitForLineFreeTimeout
		MOVWF	TimeoutH
		MOVLW	LOW	_WaitForLineFreeTimeout
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
_DigitTimeout		EQU	D'3714'		;
SetDigitTimeout:
		MOVLW	0x00
		MOVWF	TimeoutG
		MOVLW	HIGH	_DigitTimeout
		MOVWF	TimeoutH
		MOVLW	LOW	_DigitTimeout
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
_NumberTimeout		EQU	D'45530'		;
_NumberTimeoutG		EQU	D'1'
SetNumberTimeout:
		MOVLW	_NumberTimeoutG
		MOVWF	TimeoutG
		MOVLW	HIGH	_NumberTimeout
		MOVWF	TimeoutH
		MOVLW	LOW	_NumberTimeout
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
ClearElapsedTimeG:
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
TimeoutCheckG:
; Compare ElapsedTime And specified Time
; Compare highest bytes
		MOVF	TimeoutG,w		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
; 18 cycles (incl. CALL)
TimeoutCheck:
		MOVF	TimeoutH,w		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit01		;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSC	STATUS,Z
		GOTO	CompareL
		GOTO	Timeout01		;ElapsedTimeH>SpecifiedTimeH
Timeout01:
		GOTO	$+1
		GOTO	Timeout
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
CreateCallW:
		MOVLW	_NumberOfAttempts2Call
		MOVWF	TempCount
CreateCallW01:
; initialize connection
		CALL	InitConnectionW

		CALL	DelayRest
		CALL	SendCommand02

		CALL	CheckResponse02a
		BTFSC	STATUS,Z
		GOTO	CreateCallW02		; continue if OK
CreateCallW02x:
; if no data from ME
		DECFSZ	TempCount,f
		GOTO	CreateCallW01	; try again
		GOTO	CreateCallW_Err	; out of attempts
CreateCallW02:
		CALL	CheckResponse02b
		BTFSC	STATUS,Z
		GOTO	CreateCallW02a		; continue if OK
		GOTO	CreateCallW02x
CreateCallW02a:
; Result is OK
		ANDLW	0x00
		RETURN
CreateCallW_Err:
		MOVLW	0x01
		IORLW	0x00
		RETURN

;--------------------------------------------------------------------
; Release a Call Command
_NumberOfAttempts2Release	EQU	5
ReleaseCallW:
		MOVLW	_NumberOfAttempts2Release
		MOVWF	TempCount
ReleaseCallW01:
; initialize connection
		CALL	InitConnectionW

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
		ANDLW	0x00
		RETURN
ReleaseCallW_Err:
		MOVLW	0x01
		IORLW	0x00
		RETURN

;--------------------------------------------------------------------
; Release a Call command
SendCommand03:
; Send command sequence
; 1F 00 10 40 00 DataLength=04 00 01 7C 03 pn cs

; initialize checksum
		CLRF	ChecksumW

		MOVLW	0x1F
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x10
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x40
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x04		; DataLength
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x01
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x7C
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x03
		XORWF	ChecksumW,f
		CALL	P_SendSerial

; send current packet number
		MOVF	PacketNumberW,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send checksum
		MOVF	ChecksumW,w
		CALL	P_SendSerial
		RETURN

;--------------------------------------------------------------------
; Create a Call command
SendCommand02:
; Send command sequence
; 1F 00 10 40 00 DataLength=0C 00 01 7C 01 n1 n2 n3 n4 n5 n6 n7 00 pn cs
; where n1..n7 - number to dial as chars of string

; initialize checksum
		CLRF	ChecksumW

		MOVLW	0x1F
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x10
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x40
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x0C		; DataLength
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x01
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x7C
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x01
		XORWF	ChecksumW,f
		CALL	P_SendSerial

; send number to dial
		MOVF	NumberBuffer+3,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVF	NumberBuffer+4,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVF	NumberBuffer+5,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVF	NumberBuffer+6,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVF	NumberBuffer+7,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVF	NumberBuffer+8,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVF	NumberBuffer+9,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial

; send current packet number
		MOVF	PacketNumberW,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send checksum
		MOVF	ChecksumW,w
		CALL	P_SendSerial
		RETURN

;--------------------------------------------------------------------
; Initialize Connection Command
InitConnection:
		CALL	SendCommand01

		CALL	CheckResponse01
		BTFSS	STATUS,Z
		GOTO	InitConnectionErr
; increment packet number after successful transfer
		INCF	PacketNumberW,f
		CALL	SendConfirmation01
		CALL	SendConfirmation01

		MOVLW	'O'
		CALL	T_SendChar
		GOTO	InitConnection_Ret
InitConnectionErr:
;		MOVLW	'x'
;		CALL	T_SendChar
		INCF	PacketNumberW,f
InitConnection_Ret:
		RETURN

;--------------------------------------------------------------------
; Initialize Connection Command
InitConnectionW:
InitConnectionW01:
		CALL	SendCommand01

		CALL	CheckResponse01
		BTFSS	STATUS,Z
		GOTO	InitConnectionErrW
; increment packet number after successful transfer
		INCF	PacketNumberW,f
		CALL	SendConfirmation01
		CALL	SendConfirmation01

		MOVLW	'O'
		CALL	T_SendChar
		GOTO	InitConnectionW_Ret
InitConnectionErrW:
		MOVLW	'x'
		CALL	T_SendChar
		INCF	PacketNumberW,f
		GOTO	InitConnectionW01
InitConnectionW_Ret:
		RETURN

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
		CALL	P_SendSerial
		RETURN

;--------------------------------------------------------------------
; Initialize Connection command
SendCommand01:
; Send command sequence
; 00 F8 05 E9 00 02 1D 00 1D pn cs
; initialize checksum
		CLRF	ChecksumW

		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0xF8
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x05
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0xE9
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x02
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x1D
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x1D
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send current packet number
		MOVF	PacketNumberW,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send checksum
		MOVF	ChecksumW,w
		CALL	P_SendSerial
		RETURN

#if 0
DisplayMessage:
		CLRF	CharCounter
DisplayMessage1:
		MOVF	CharCounter,w
		CALL	GetMessageChar
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	DisplayMessageRet
		CALL	SW_SendChar
		INCF	CharCounter,f
		GOTO	DisplayMessage1
DisplayMessageRet:
		RETURN
#endif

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
		MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
; also updates Checksum
VerifyDataSet:
		CLRF	ByteCounter	; pointer
VerifyDataSet01:
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	VerifyDataSet1False
; current byte received OK
		XORWF	ChecksumR,f
		MOVWF	DataTemp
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
		ANDLW	0x00	; set zero flag
		GOTO	VerifyDataSetRet
VerifyDataSet1False:
		MOVLW	0x01
		IORLW	0x00	; reset zero flag
;		GOTO	VerifyDataSetRet
VerifyDataSetRet:
		RETURN

;--------------------------------------------------------------------
; reads packet number (nn) and checksum (sc) and verifies checksum
; out: Z=1 if data is OK (checksum verified)
VerifyDataSetTail:
			CALL	GetByteFromME
			MOVWF	PacketNumberR
			BTFSC	STATUS,Z
			GOTO	VerifyDataSetTailFalse
; current byte received OK
			XORWF	ChecksumR,f
; get checksum value (last byte of the packet)
			CALL	GetByteFromME
			BTFSC	STATUS,Z
			GOTO	VerifyDataSetTailFalse
; current byte received OK
			XORWF	ChecksumR,f
			BTFSS	STATUS,Z
			GOTO	VerifyDataSetTailFalse	; Checksum error
; checksum is OK
			ANDLW	0x00	
			GOTO	VerifyDataSetTailRet
VerifyDataSetTailFalse:
			MOVLW	0x01
			IORLW	0x00	; reset zero flag
			GOTO	VerifyDataSetTailRet
VerifyDataSetTailRet:
			RETURN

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
; Z=1 if OK
; Should be 3 equal packets:
; 1F F8 00 D8 00 01 55 nn cs
; 1F F8 00 D8 00 01 55 nn cs
; 1F F8 00 D8 00 01 55 nn cs
CheckResponse01:
		MOVLW	HIGH	DataSet01
		MOVWF	DataSetAddrH
		MOVLW	LOW	DataSet01
		MOVWF	DataSetAddrL
		MOVLW	_DataSet01Length
		MOVWF	DataSetLength
		CLRF	ChecksumR
		CALL	VerifyDataSet
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False
		CALL	VerifyDataSetTail
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False
; verified OK
CheckResponse01_Ok:
		ANDLW	0x00
		GOTO	CheckResponse01_Ret
		RETURN

#if 0
	; used for testing - works fine (on PIC16F877)
; place bytes to test buffer
		MOVLW	TestBuffer
		MOVWF	FSR
Cycle00r:
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False00
; current byte received OK
		MOVWF	INDF
		INCF	FSR,f
		MOVLW	TestBuffer+_TestBufferLength
		SUBWF	FSR,w
		BTFSS	STATUS,Z
		GOTO	Cycle00r
		MOVLW	TestBuffer+_TestBufferLength
		MOVWF	CurrentFSR
CheckResponse01_False00:
; remember current FSR value
		MOVF	FSR,w
		MOVWF	CurrentFSR
		MOVLW	TestBuffer
		MOVWF	FSR
Cycle00:
; compare FSR
		MOVF	CurrentFSR,w
		SUBWF	FSR,w
		BTFSC	STATUS,Z
		GOTO	Finish
; send current byte to PC
		MOVF	INDF,w
		CALL	T_SendChar
		INCF	FSR,f
		GOTO	Cycle00
Finish:
		RETURN
#endif
#if 0
; initialize checksum
		CLRF	ChecksumR
; CHECK FIRST DATA SET
;********************************************************************
; [00]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		MOVWF	DATA00
		SUBLW	0x1F
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [01]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		MOVWF	DATA01
		SUBLW	0xF8
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [02]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
;		XORWF	ChecksumR,f
		MOVWF	DATA02
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [03]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		SUBLW	0xD8
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [04]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [05]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [06]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		SUBLW	0x55
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [07]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		XORWF	ChecksumR,f
		MOVWF	PacketNumberR		; remember packet number

;********************************************************************
; [08]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
; verify checksum
		SUBWF	ChecksumR,w		; remember packet checksum
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; SECOND DATA SET
;********************************************************************
; [00]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x1F
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [01]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0xF8
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [02]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [03]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0xD8
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [04]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [05]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [06]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x55
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [07]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBWF	PacketNumberR,w		; remember packet number
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [08]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBWF	ChecksumR,w		; remember packet checksum
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; THIRD DATA SET
;********************************************************************
; [00]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x1F
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [01]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0xF8
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [02]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [03]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0xD8
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [04]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [05]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [06]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBLW	0x55
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [07]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBWF	PacketNumberR,w		; remember packet number
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [08]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse01_False
		SUBWF	ChecksumR,w		; remember packet checksum
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False
; PACKETS ARE OK
CheckResponse01_Ok:
		ANDLW	0x00
		GOTO	CheckResponse01_Ret
#if 0
CheckResponse01_False00:
	MOVLW	'a'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False00a:
	MOVLW	'1'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False01:
	MOVLW	'b'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False01a:
	MOVLW	'2'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False02:
	MOVLW	'c'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False02a:
	MOVLW	'3'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False03:
	MOVLW	'd'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False03a:
	MOVLW	'4'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False04:
	MOVLW	'e'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
CheckResponse01_False04a:
	MOVLW	'5'
	CALL	T_SendChar
	GOTO	CheckResponse01_False
#endif
#endif
CheckResponse01_False:
; response is not recognized
		MOVLW	0x01
		IORLW	0x00	; clear zero flag
		GOTO	CheckResponse01_Ret
CheckResponse01_Ret:
		RETURN

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 7F nn cs
CheckResponse02a:
		CLRF	ChecksumR

; CHECK FIRST DATA SET
;********************************************************************
; [00]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02a_False
		XORWF	ChecksumR,f
		SUBLW	0x1F
		BTFSS	STATUS,Z
		GOTO	CheckResponse02a_False

;********************************************************************
; [01]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02a_False
		XORWF	ChecksumR,f
		SUBLW	0x10
		BTFSS	STATUS,Z
		GOTO	CheckResponse02a_False

;********************************************************************
; [02]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02a_False
		XORWF	ChecksumR,f
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse02a_False

;********************************************************************
; [03]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02a_False
		XORWF	ChecksumR,f
		SUBLW	0x7F
		BTFSS	STATUS,Z
		GOTO	CheckResponse02a_False

;********************************************************************
; [04]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02a_False
		XORWF	ChecksumR,f
		MOVWF	PacketNumberR		; remember packet number
		BTFSS	STATUS,Z
		GOTO	CheckResponse02a_False

;********************************************************************
; [05]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02a_False
		XORWF	ChecksumR,w		; verify checksum
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse02a_False
; PACKET IS OK
		ANDLW	0x00
		GOTO	CheckResponse02a_Ret
CheckResponse02a_False:
; response is not recognized
		MOVLW	0x01
		IORLW	0x00	; clear zero flag
		GOTO	CheckResponse02a_Ret
CheckResponse02a_Ret:
		RETURN

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 40 00 04 01 01 7C 01 nn cs
CheckResponse02b:
		CLRF	ChecksumR

; CHECK FIRST DATA SET
;********************************************************************
; [00]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x1F
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [01]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x10
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [02]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [03]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x40
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [04]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [05]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x04
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [06]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [07]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [08]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x7C
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [09]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [0A]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,f
		MOVWF	PacketNumberR		; remember packet number
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False

;********************************************************************
; [0B]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse02b_False
		XORWF	ChecksumR,w		; verify checksum
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse02b_False
; PACKET IS OK
		ANDLW	0x00
		GOTO	CheckResponse02b_Ret
CheckResponse02b_False:
; response is not recognized
		MOVLW	0x01
		IORLW	0x00	; clear zero flag
		GOTO	CheckResponse02b_Ret
CheckResponse02b_Ret:
		RETURN

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 40 00 04 01 01 7C 03 nn cs
CheckResponse03b:
		CLRF	ChecksumR

; CHECK FIRST DATA SET
;********************************************************************
; [00]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x1F
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [01]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x10
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [02]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [03]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x40
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [04]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [05]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x04
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [06]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [07]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [08]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x7C
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [09]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		SUBLW	0x03
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [0A]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,f
		MOVWF	PacketNumberR		; remember packet number
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False

;********************************************************************
; [0B]
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CheckResponse03b_False
		XORWF	ChecksumR,w		; verify checksum
		SUBLW	0x00
		BTFSS	STATUS,Z
		GOTO	CheckResponse03b_False
; PACKET IS OK
		ANDLW	0x00
		GOTO	CheckResponse03b_Ret
CheckResponse03b_False:
; response is not recognized
		MOVLW	0x01
		IORLW	0x00	; clear zero flag
		GOTO	CheckResponse03b_Ret
CheckResponse03b_Ret:
		RETURN

;--------------------------------------------------------------------
; send serial data to the phone
P_SendSerial:
		GOTO	SendChar

;--------------------------------------------------------------------
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 9 commands (including CALL)
GetLineState:
		MOVWF	KeepW		; keep accumulator
		SWAPF	KeepW,f		;

		MOVLW	(1<<_LS1)
		ANDWF	PORTB,w
		SWAPF	KeepW,w		; restore accumulator
		RETURN

;--------------------------------------------------------------------
; Get current byte from the ME
; Z=1 if timeout
;_Timeout	EQU	0x0134	; 0x0134 = (0x150-0x118)/2 = time to detect single packet
_Timeout	EQU	0x3020	; 50ms (appx) phone timeout
_TimeoutG	EQU	0x00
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
; get phone data and place it to RAM
		CALL	GetChar_
		BCF	STATUS,Z
;		GOTO	GetByteFromMEFin
GetByteFromMEFin:
		RETURN

;--------------------------------------------------------------------
InitSerial:
		RETURN
		
RS232_Delay2:		; 2*114 commands
		CALL	RS232_Delay
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands (incl. CALL)
#if !DEBUG
; half period == 120 commands ; 110 here (including CALL)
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
#endif
		RETURN

;--------------------------------------------------------------------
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
		GOTO	$+1
		ANDLW	0x00
		CALL	TX_Out_

		GOTO	$+1
		MOVLW	0x01
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x02
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x04
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x08
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x10
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x20
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x40
		ANDWF	TempChar,w
		CALL	TX_Out_
		GOTO	$+1
		MOVLW	0x80
		ANDWF	TempChar,w
		CALL	TX_Out_

; send PARITY bit
		GOTO	$+1
		MOVLW	(1<<_Parity)	; just test bit
		ANDWF	Flag,w
		CALL	TX_Out_

; Send 'Stop' bit
		NOP
		CLRW
		ADDLW	0x01
		CALL	TX_Out_
; set TX back to 1
		MOVF	TempChar,w
		RETURN

;--------------------------------------------------------------------
TX_Out_:
		BTFSS	STATUS,Z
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
		CALL	RS232_Delay
		GOTO	RS232_Delay

#if PIC16F877
; Controller to PC terminal communications
; _TTX pin on PORTC
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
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
		GOTO	$+1
		ANDLW	0x00
		CALL	T_TX_Out_

		GOTO	$+1
		MOVLW	0x01
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x02
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x04
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x08
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x10
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x20
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x40
		ANDWF	TempChar,w
		CALL	T_TX_Out_
		GOTO	$+1
		MOVLW	0x80
		ANDWF	TempChar,w
		CALL	T_TX_Out_

; send PARITY bit
		GOTO	$+1
		MOVLW	(1<<_Parity)	; just test bit
		ANDWF	Flag,w
		CALL	T_TX_Out_

; Send 'Stop' bit
		NOP
		CLRW
		ADDLW	0x01
		CALL	T_TX_Out_
; set TX back to 1
		MOVF	TempChar,w
		RETURN

;--------------------------------------------------------------------
T_TX_Out_:
		BTFSS	STATUS,Z
		GOTO	T_TX_OUT01_
		NOP
		BCF	RAMportC,_TTX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
T_TX_OUT01_:		
		BSF	RAMportC,_TTX
		MOVF	RAMportC,w
		MOVWF	PORTC
		CALL	RS232_Delay
		GOTO	RS232_Delay
#endif

;--------------------------------------------------------------------
; get character from serial port
; RX1 pin on PORTB
GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
SW_GetCharW_:
		BTFSC	PORTB,_RX1
		GOTO	SW_GetCharW_
GetChar_:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRF	RX_TempChar
		CALL	RS232_Delay
		CALL	RX_Delay
; check RX line
		BTFSC	PORTB,_RX1
		GOTO	RX_Error_
		CALL	RS232_Delay2
		CALL	RX_Delay
; Get 8 bits
; 0
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,0
		CALL	RS232_Delay2
		CALL	RX_Delay
; 1
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,1
		CALL	RS232_Delay2
		CALL	RX_Delay
; 2
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,2
		CALL	RS232_Delay2
		CALL	RX_Delay
; 3
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,3
		CALL	RS232_Delay2
		CALL	RX_Delay
; 4
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,4
		CALL	RS232_Delay2
		CALL	RX_Delay
; 5
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,5
		CALL	RS232_Delay2
		CALL	RX_Delay
; 6
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,6
		CALL	RS232_Delay2
		CALL	RX_Delay
; 7
		BTFSC	PORTB,_RX1
		BSF	RX_TempChar,7
		CALL	RS232_Delay2

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		BSF	Flag,_Parity
		BTFSC	PORTB,_RX1
		BCF	Flag,_Parity
		CALL	RS232_Delay2
		CALL	RX_Delay

; Check Stop bit - should be always 1
		BTFSS	PORTB,_RX1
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
		BTFSS	STATUS,Z
		GOTO	RX_Error_
; do nothing
RX_Error_:
		MOVF	RX_TempChar,w
		RETURN
;--------------------------------------------------------------------
RX_Delay:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
		MOVWF	temp
		SWAPF	temp,f
		MOVLW	0x01
		BTFSC	PORTB,_RX1
		MOVLW	0x00
		IORLW	0x00		; check for zero
		SWAPF	temp,w		; no flags affected
		RETURN

;--------------------------------------------------------------------
Delay100ms:
		MOVLW	D'100'
		MOVWF	DelayTemp2
Delay100ms01:
;		CALL	Delay1ms
;--------------------------------------------------------------------
		GOTO	$+1
		GOTO	$+1
; Delay1ms:
#if CLOCK==9216000
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
		MOVLW	D'100'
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
#else
	ERROR
#endif
;;		RETURN

		DECFSZ	DelayTemp2,f
		GOTO	Delay100ms01
		RETURN

#if PIC16F877
; Controller to PC terminal communications
;--------------------------------------------------------------------
; get character from serial port
; TRX pin on PORTC
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
		BTFSC	PORTC,_TRX
		GOTO	T_SW_GetCharW_
T_GetChar_:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRF	RX_TempChar
		CALL	RS232_Delay
		CALL	RX_Delay
; check RX line
		BTFSC	PORTC,_TRX
		GOTO	T_RX_Error_
		CALL	RS232_Delay2
		CALL	RX_Delay
; Get 8 bits
; 0
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,0
		CALL	RS232_Delay2
		CALL	RX_Delay
; 1
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,1
		CALL	RS232_Delay2
		CALL	RX_Delay
; 2
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,2
		CALL	RS232_Delay2
		CALL	RX_Delay
; 3
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,3
		CALL	RS232_Delay2
		CALL	RX_Delay
; 4
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,4
		CALL	RS232_Delay2
		CALL	RX_Delay
; 5
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,5
		CALL	RS232_Delay2
		CALL	RX_Delay
; 6
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,6
		CALL	RS232_Delay2
		CALL	RX_Delay
; 7
		BTFSC	PORTC,_TRX
		BSF	RX_TempChar,7
		CALL	RS232_Delay2

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		BSF	Flag,_Parity
		BTFSC	PORTC,_TRX
		BCF	Flag,_Parity
		CALL	RS232_Delay2
		CALL	RX_Delay

; Check Stop bit - should be always 1
		BTFSS	PORTC,_TRX
		GOTO	T_RX_Error_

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
T_RX_Error_:
		MOVF	RX_TempChar,w
		RETURN
#endif

;--------------------------------------------------------------------
DelayRest:
		CALL	Delay100ms
		CALL	Delay100ms
		RETURN

;--------------------------------------------------------------------
CriticalError:
CriticalError01:
		CALL	RedLEDon
		CALL	DelayRest
		CALL	RedLEDoff
		CALL	DelayRest
		GOTO	CriticalError01

;--------------------------------------------------------------------
; Timing: 20 commands
RedLEDon:
		BCF	RAMportA,_RedLED		; 1
		GOTO	UpdatePortA		; 19

;--------------------------------------------------------------------
; Timing: 20 commands
RedLEDoff:
		BSF	RAMportA,_RedLED		; 1
		GOTO	UpdatePortA		; 19

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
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
PowerOnInit:
; disable interrupts
		CLRF	INTCON

		BSF	STATUS,RP0	; select bank 1
#if PIC16F877
; configure AN0..AN7 for digital operation
		MOVLW	B'10000110'
		MOVWF	ADCON0	; select ADCON1
#endif
		MOVLW	_Init_A
		MOVWF	PORTA		; TRISA
		MOVLW	_Init_B
		MOVWF	PORTB		; TRISB
#if PIC16F877
		MOVLW	_Init_C
		MOVWF	PORTC		; TRISC
#endif
		BCF	STATUS,RP0	; select bank 0

#if !PIC16F877
		MOVLW	(1<<_TX1)|(1<<_TX2)
#else
		MOVLW	(1<<_TX1)
#endif
		MOVWF	RAMportB
		MOVWF	PORTB

#if !PIC16F877
		MOVLW	(1<<_TX3)
#else
		MOVLW	0x00
#endif
		MOVWF	RAMportA
		MOVWF	PORTA

#if PIC16F877
		MOVLW	(1<<_TTX)
		MOVWF	PORTC
#endif
		RETURN


	END
