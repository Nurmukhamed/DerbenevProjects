; Date: 13-Feb-2001 Rev. B
;--------- Project 'PBX to N5110 interface' -------
; Status: 
; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK 9216000
#define _SPBRG_Value	.14	; for 9600 baud rate @ 9.216 MHz OSC (low speed mode)

#define DEBUG	0
#define TEST1	0

#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project"
		LIST P=16F877

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"

CR		EQU	0x0D
LF		EQU	0x0A

		ORG	0x0000

		CLRF    PCLATH		; ensure page bits are cleared
		GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
#if !DEBUG
		CALL	RedLEDoff
		CALL	ClearRAM
#endif
		CALL	Init
		CALL	InitSerial
; in final version
		GOTO	MainProcessStart
#if 1
Start1:
		CALL	RedLEDon
		CALL	MainMenu
		CALL	RedLEDoff
		GOTO	Start1
#endif

;--------------------------------------------------------------------
Init:
		CLRF	RAMportA
		CLRF	RAMportB
		CLRF	RAMportD
		CLRF	RAMreg

		CLRF	PacketNumberR
		CLRF	PacketNumberW
		MOVLW	_Init
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
MainMenu:
		BCF	Flag,_Exit

; show main menu on a terminal
#if 0
		MOVLW	LOW MainMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH MainMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
#endif
#if !DEBUG
		CALL	SW_GetCharW
		CALL	Selection
#else
	CALL	InitConnection
#endif

		BTFSS	Flag,_Exit
		GOTO	MainMenu

		RETURN

;--------------------------------------------------------------------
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

;--------------------------------------------------------------------
; modes are:

_CheckThis		EQU	'0'
_InitConnection		EQU	'1'
_InitConnectionW	EQU	'q'
_CreateCall		EQU	'2'
_CreateCallW		EQU	'w'
_ReleaseCall		EQU	'3'
_ReleaseCallW		EQU	'e'
_TestRAM		EQU	'4'
_ExitFromTerminal	EQU	'5'
_GetPhoneResponse	EQU	'6'
_TestMode		EQU	'7'
_TestMode1		EQU	't'
_MainProcess		EQU	'm'

Selection:
		MOVWF	Select
;		MOVF	Select,w
		SUBLW	_InitConnection
		BTFSC	STATUS,Z
		GOTO	InitConnection

		MOVF	Select,w
		SUBLW	_CheckThis
		BTFSC	STATUS,Z
		GOTO	CheckThis

		MOVF	Select,w
		SUBLW	_InitConnectionW
		BTFSC	STATUS,Z
		GOTO	InitConnectionW

		MOVF	Select,w
		SUBLW	_CreateCall
		BTFSC	STATUS,Z
		GOTO	CreateCall

		MOVF	Select,w
		SUBLW	_CreateCallW
		BTFSC	STATUS,Z
		GOTO	CreateCallWx

		MOVF	Select,w
		SUBLW	_ReleaseCall
		BTFSC	STATUS,Z
		GOTO	ReleaseCall

		MOVF	Select,w
		SUBLW	_ReleaseCallW
		BTFSC	STATUS,Z
		GOTO	ReleaseCallW

		MOVF	Select,w
		SUBLW	_GetPhoneResponse
		BTFSC	STATUS,Z
		GOTO	GetPhoneResponse

		MOVF	Select,w
		SUBLW	_TestRAM
		BTFSC	STATUS,Z
		GOTO	TestRAM_0

		MOVF	Select,w
		SUBLW	_TestMode
		BTFSC	STATUS,Z
		GOTO	TestMode

		MOVF	Select,w
		SUBLW	_ExitFromTerminal
		BTFSC	STATUS,Z
		GOTO	ExitFromTerminal

		MOVF	Select,w
		SUBLW	_TestMode1
		BTFSC	STATUS,Z
		GOTO	TestMode1

		MOVF	Select,w
		SUBLW	_MainProcess
		BTFSC	STATUS,Z
		GOTO	MainProcessStart

		RETURN

;--------------------------------------------------------------------
MainProcessStart:
; set initial state
		MOVLW	_Init
		CALL	SetState
#if 1
		MOVLW	'R'
		CALL	SW_SendChar
		MOVLW	'e'
		CALL	SW_SendChar
		MOVLW	's'
		CALL	SW_SendChar
		MOVLW	'e'
		CALL	SW_SendChar
		MOVLW	't'
		CALL	SW_SendChar
		MOVLW	CR
		CALL	SW_SendChar
		MOVLW	LF
		CALL	SW_SendChar
#endif

; Main Cycle
MainProcess:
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
		BCF	RAMportC,_Sound
		MOVF	RAMportC,w
		MOVWF	PORTC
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
		MOVLW	1<<_Sound	; 1
		XORWF	RAMportC,f	; 1
		MOVF	RAMportC,w	; 1
		MOVWF	PORTC		; 1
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
;		CALL	SW_SendChar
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
#if 0
		MOVLW	'D'
		CALL	SW_SendChar
		MOVLW	'0'
		CALL	SW_SendChar
#endif
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
TooManyDigitsError:
#if 0
		MOVLW	'D'
		CALL	SW_SendChar
		MOVLW	'2'
		CALL	SW_SendChar
#endif
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTimeG
		MOVLW	_NothingDialed
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
NumberIsDialed:
#if 0
		MOVLW	'D'
		CALL	SW_SendChar
		MOVLW	'1'
		CALL	SW_SendChar
#endif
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

#if 1
; send the number to the PC terminal for logging purposes
		MOVF	NumberBuffer+3,w
		CALL	SW_SendChar
		MOVF	NumberBuffer+4,w
		CALL	SW_SendChar
		MOVF	NumberBuffer+5,w
		CALL	SW_SendChar
		MOVF	NumberBuffer+6,w
		CALL	SW_SendChar
		MOVF	NumberBuffer+7,w
		CALL	SW_SendChar
		MOVF	NumberBuffer+8,w
		CALL	SW_SendChar
		MOVF	NumberBuffer+9,w
		CALL	SW_SendChar
#endif
#if 1
		CALL	CreateCallW
		BTFSC	STATUS,Z
#endif
		GOTO	DialCellNumber02
; error
#if 1
		MOVLW	'-'
		CALL	SW_SendChar
		GOTO	DialCellNumber03
#endif
DialCellNumber02:
#if 1
		MOVLW	'+'
		CALL	SW_SendChar
#endif
DialCellNumber03:
#if 1
		MOVLW	CR
		CALL	SW_SendChar
		MOVLW	LF
		CALL	SW_SendChar
#endif
		RETURN

;--------------------------------------------------------------------
NumberOutOfRange:
#if 0
		MOVLW	'D'
		CALL	SW_SendChar
		MOVLW	'3'
		CALL	SW_SendChar
		CALL	SetWaitForLineFreeTimeout
		MOVLW	_WaitForLineFree
		CALL	SetState
#endif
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
		BCF	RAMportC,_Sound
		MOVF	RAMportC,w
		MOVWF	PORTC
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
		XORWF	RAMreg,f
		GOTO	UpdateReg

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
;ClearElapsedTime:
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
CheckThis:
		CALL	SendCommand01A
		CALL	GetPhoneResponse
		CALL	ShowRX_PhoneData
		RETURN

;--------------------------------------------------------------------
; Create a Call Command
CreateCall:
		CALL	SetNumberToDial
		CALL	SendCommand02

		CALL	GetPhoneResponse
#if 0
		CALL	CheckResponse02
		BTFSS	STATUS,Z
		GOTO	CreateCallErr
; increment packet number after successful transfer
		INCF	PacketNumberW,f
		CALL	SendConfirmation02
		CALL	SendConfirmation02
; for testing
		CALL	GetPhoneResponse
CreateCallErr:
#endif
		RETURN

;--------------------------------------------------------------------
CreateCallWx:
		CALL	SetNumberToDial
;--------------------------------------------------------------------
; Create a Call Command	(guaranteed)
_NumberOfAttempts2Call	EQU	3
CreateCallW:
		MOVLW	_NumberOfAttempts2Call
		MOVWF	TempCount
CreateCallW01:
; initialize connection
#if TEST1
		MOVLW	'^'
		CALL	SW_SendChar
#endif
		CALL	InitConnectionW

		CALL	DelayRest
		CALL	SendCommand02

		CALL	GetPhoneResponse
		MOVF	DataLengthR,f
		BTFSS	STATUS,Z
		GOTO	CreateCallW02		; continue if OK
; if no data from ME
		DECFSZ	TempCount,f
		GOTO	CreateCallW01	; try again
		GOTO	CreateCallW_Err	; out of attempts
CreateCallW02:

;		MOVF	DataLengthR,w
;		CALL	SW_SendChar
;		MOVLW	'O'
;		CALL	SW_SendChar
;		CALL	ShowRX_PhoneData

#if 0
		CALL	CheckResponse02
		BTFSS	STATUS,Z
		GOTO	CreateCallErrW
; increment packet number after successful transfer
		INCF	PacketNumberW,f
;		CALL	SendConfirmation02
; for testing
		CALL	GetPhoneResponse
#endif
; Result is OK
		ANDLW	0x00
		RETURN
CreateCallW_Err:
		MOVLW	0x01
		IORLW	0x00
		RETURN

;--------------------------------------------------------------------
; Release a Call Command
ReleaseCall:
#if TEST1
		MOVLW	'^'
		CALL	SW_SendChar
#endif
		CALL	InitConnection

		CALL	SendCommand03

		CALL	GetPhoneResponse
;		CALL	ShowRX_PhoneData
		RETURN

;--------------------------------------------------------------------
; Release a Call Command
_NumberOfAttempts2Release	EQU	5
ReleaseCallW:
		MOVLW	_NumberOfAttempts2Release
		MOVWF	TempCount
ReleaseCallW01:
; initialize connection
#if TEST1
		MOVLW	'^'
		CALL	SW_SendChar
#endif
		CALL	InitConnectionW

		CALL	DelayRest
		CALL	SendCommand03

		CALL	GetPhoneResponse
		MOVF	DataLengthR,f
		BTFSS	STATUS,Z
		GOTO	ReleaseCallW02		; continue if OK
; if no data from ME
		DECFSZ	TempCount,f
		GOTO	ReleaseCallW01		; try again
		GOTO	ReleaseCallW_Err	; out of attempts
ReleaseCallW02:
;		MOVF	DataLengthR,w
;		CALL	SW_SendChar
;		MOVLW	'O'
;		CALL	SW_SendChar
;		CALL	ShowRX_PhoneData
#if 0
		CALL	CheckResponse03
		BTFSS	STATUS,Z
		GOTO	ReleaseCallW_Err
; increment packet number after successful transfer
		INCF	PacketNumberW,f
		CALL	SendConfirmation03
; for testing
		CALL	GetPhoneResponse
#endif
; Result is OK
#if 0
		MOVLW	'R'
		CALL	SW_SendChar
		MOVLW	CR
		CALL	SW_SendChar
		MOVLW	LF
		CALL	SW_SendChar
#endif
		ANDLW	0x00
		RETURN
ReleaseCallW_Err:
#if 0
		MOVLW	'E'
		CALL	SW_SendChar
		MOVLW	CR
		CALL	SW_SendChar
		MOVLW	LF
		CALL	SW_SendChar
#endif
		MOVLW	0x01
		IORLW	0x00
		RETURN

;--------------------------------------------------------------------
SetNumberToDial:
		MOVLW	'2'
		MOVWF	NumberBuffer+3
		MOVLW	'1'
		MOVWF	NumberBuffer+4
		MOVLW	'1'
		MOVWF	NumberBuffer+5
		MOVLW	'4'
		MOVWF	NumberBuffer+6
		MOVLW	'4'
		MOVWF	NumberBuffer+7
		MOVLW	'5'
		MOVWF	NumberBuffer+8
		MOVLW	'6'
		MOVWF	NumberBuffer+9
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
; display message
#if 0
		MOVLW	LOW InitConnectionMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH InitConnectionMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
#endif
		CALL	SendCommand01

		CALL	GetPhoneResponse
		CALL	CheckResponse01
		BTFSS	STATUS,Z
		GOTO	InitConnectionErr
; increment packet number after successful transfer
		INCF	PacketNumberW,f
		CALL	SendConfirmation01
		CALL	SendConfirmation01
InitConnectionErr:
; for testing
		CALL	GetPhoneResponse
		RETURN

;--------------------------------------------------------------------
; Initialize Connection Command
InitConnectionW:
; display message
#if 0
		MOVLW	LOW InitConnectionMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH InitConnectionMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
#endif
InitConnectionW01:
		CALL	SendCommand01

		CALL	GetPhoneResponse
		CALL	CheckResponse01
		BTFSS	STATUS,Z
		GOTO	InitConnectionErrW
; increment packet number after successful transfer
		INCF	PacketNumberW,f
		CALL	SendConfirmation01
		CALL	SendConfirmation01
; command #02
;;		CALL	SendCommand01A
;;		CALL	GetPhoneResponse
#if TEST1
		MOVLW	'K'
		CALL	SW_SendChar
#endif
;		CALL	ShowRX_PhoneData

		GOTO	InitConnectionW_Ret
InitConnectionErrW:
#if TEST1
		MOVLW	'E'
		CALL	SW_SendChar
#endif
		INCF	PacketNumberW,f
		GOTO	InitConnectionW01
InitConnectionW_Ret:
; for testing
;		CALL	GetPhoneResponse
		RETURN

;--------------------------------------------------------------------
; Confirmation command
SendConfirmation01:
; Send sequence
; [00] [02] [01] 7F [PacketLength-1] cs
; initialize checksum
		CLRF	ChecksumW

; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL

; [00]
		CALL	ReadRAM_Data
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; [02]
		INCF	AddressL,f
		INCF	AddressL,f

		CALL	ReadRAM_Data
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; [01]
		DECF	AddressL,f

		CALL	ReadRAM_Data
		XORWF	ChecksumW,f
		CALL	P_SendSerial

		MOVLW	0x7F
		XORWF	ChecksumW,f
		CALL	P_SendSerial

; send current packet number (which was read from the ME)
		MOVLW	0x07	; _PacketLength-1-1
		MOVWF	AddressL
		CALL	ReadRAM_Data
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

;--------------------------------------------------------------------
; Initialize Connection command (partly)
SendCommand01A:
; Send command sequence
; 1F 00 1D D0 00 01 04 pn cs
; initialize checksum
		CLRF	ChecksumW

		MOVLW	0x1F
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x1D
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0xD0
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x00
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x01
		XORWF	ChecksumW,f
		CALL	P_SendSerial
		MOVLW	0x04
; send current packet number
		MOVF	PacketNumberW,w
		XORWF	ChecksumW,f
		CALL	P_SendSerial
; send checksum
		MOVF	ChecksumW,w
		CALL	P_SendSerial
		RETURN

;--------------------------------------------------------------------
; Should be 3 equal packets:
; 1F F8 00 D8 00 01 55 nn cs
; 1F F8 00 D8 00 01 55 nn cs
; 1F F8 00 D8 00 01 55 nn cs
CheckResponse01:
_PacketSize01	EQU	0x9
; Check data length
		MOVLW	_PacketSize01
		MOVWF	PacketSize
		ADDWF	PacketSize,w
		ADDWF	PacketSize,w
; accumulator now conteins 3*_PacketSize01
		SUBWF	DataLengthR,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_Ret	; wrong packet size
; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL
CheckResponse01a:
; get first address
;********************************************************************
; [00]
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x1F
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [01]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0xF8
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [02]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x00
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [03]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0xD8
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [04]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x00
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [05]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x01
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [06]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x55
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [nn]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; [cs]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
; compare data of all 3 packets
		CALL	ComparePacketParts
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False

;********************************************************************
; all packets are OK (response recognized)
; verify checksum here
		MOVLW	_PacketSize01
		MOVWF	PacketSize
		CALL	CalculateChecksum
		BTFSS	STATUS,Z
		GOTO	CheckResponse01_False	; wrong checksum
; PACKET IS OK
#if TEST1
	MOVLW	'G'
	CALL	SW_SendChar
#endif
		ANDLW	0x00
		GOTO	CheckResponse01_Ret
CheckResponse01_False:
#if TEST1
	MOVLW	'B'
	CALL	SW_SendChar
#endif
; response is not recognized
		MOVLW	0x01
		IORLW	0x00	; clear zero flag
		GOTO	CheckResponse01_Ret
CheckResponse01_Ret:
		RETURN

;--------------------------------------------------------------------
CalculateChecksum:
; clear address
		CLRF	AddressH
		CLRF	AddressL
		MOVF	PacketSize,w
		MOVWF	TempValue
		CLRF	ChecksumR
CalculateChecksum01:
		CALL	ReadRAM_Data
		XORWF	ChecksumR,f
		INCF	AddressL,f
		MOVF	TempValue,w
		SUBWF	AddressL,w
		BTFSS	STATUS,C
		GOTO	CalculateChecksum01
		MOVF	ChecksumR,w
; if checksum is 0x00 packet integrity confirmed
		RETURN

;--------------------------------------------------------------------
; compare RAM[AddressL],RAM[AddressL+PacketSize],RAM[AddressL+2*PacketSize]
; in: TempValue
; out: Z is set if all 3 bytes are the same
ComparePacketParts:
; 
		MOVF	AddressL,w
		MOVWF	KeepL
; check next areas (2)
		MOVLW	_PacketSize01
		ADDWF	KeepL,w
		MOVWF	AddressL
		CALL	ReadRAM_Data
; check for the value in the second packet
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	ComparePacketParts01_False
; check next areas (3)
		MOVLW	_PacketSize01
		ADDWF	KeepL,w
		MOVLW	_PacketSize01
		ADDWF	KeepL,w
		MOVWF	AddressL
		CALL	ReadRAM_Data
; check for the value in the third packet
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	ComparePacketParts01_False
; current bytes of all 3 packets are the same
; restore AddressL
		MOVF	KeepL,w
		MOVWF	AddressL

		ANDLW	0x00	; set zero flag
		GOTO	ComparePacketPartsRet
ComparePacketParts01_False:
; restore AddressL
		MOVF	KeepL,w
		MOVWF	AddressL

		MOVLW	0x01
		IORLW	0x00	; clear zero flag
ComparePacketPartsRet:
		RETURN

;--------------------------------------------------------------------
; Should be the following:
; 1F 10 00 7F nn cs
; 1F 10 00 40 00 04 01 01 7C 01 nn cs
CheckResponse02:
_PacketSize02	EQU	0x06
; Check data length
		MOVLW	_PacketSize02
		MOVWF	PacketSize
		SUBWF	DataLengthR,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse02_Ret	; wrong packet size
; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL
CheckResponse02a:
; get first address
;********************************************************************
; [00]
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x1F
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse02_False

;********************************************************************
; [01]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x10
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse02_False

;********************************************************************
; [02]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x00
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse02_False

;********************************************************************
; [03]
		INCF	AddressL,f
		CALL	ReadRAM_Data
		MOVWF	TempValue
		MOVLW	0x7F
		SUBWF	TempValue,w
		BTFSS	STATUS,Z
		GOTO	CheckResponse02_False

;********************************************************************
; [nn]
		INCF	AddressL,f
		CALL	ReadRAM_Data
;********************************************************************
; [cs]
		INCF	AddressL,f
		CALL	ReadRAM_Data
;********************************************************************
; all packets are OK (response recognized)
; verify checksum here
		MOVLW	_PacketSize02
		MOVWF	PacketSize
		CALL	CalculateChecksum
		BTFSS	STATUS,Z
		GOTO	CheckResponse02_False	; wrong checksum
; PACKET IS OK
#if TEST1
	MOVLW	'G'
	CALL	SW_SendChar
#endif
		ANDLW	0x00
		GOTO	CheckResponse01_Ret
CheckResponse02_False:
#if TEST1
	MOVLW	'B'
	CALL	SW_SendChar
#endif
; response is not recognized
		MOVLW	0x01
		IORLW	0x00	; clear zero flag
		GOTO	CheckResponse01_Ret
CheckResponse02_Ret:
		RETURN

;--------------------------------------------------------------------
; CONFIRMATION command (to the ME)
SendConfirmation:
; Send command sequence
; 1F 00 F8 7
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

;--------------------------------------------------------------------
; send serial data to the phone and check loopback (if hardware RX/TX)
P_SendSerial:
		GOTO	SendChar
#if 0
; remember data
		MOVWF	CompareValue
		CALL	SendChar
; restore data
		MOVF	CompareValue,w
		RETURN
#endif

;--------------------------------------------------------------------
NoLoopbackError:
; display error message
		MOVLW	LOW NoLoopbackErrorMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH NoLoopbackErrorMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
		RETURN

;--------------------------------------------------------------------
LoopbackDataError:
; display error message
		MOVLW	LOW LoopbackDataErrorMessage
		MOVWF	MessageAddrL
		MOVLW	HIGH LoopbackDataErrorMessage
		MOVWF	MessageAddrH
		CALL	DisplayMessage
		RETURN

;--------------------------------------------------------------------
TestMode:
		CALL	RedLEDoff
		CALL	SW_GetCharW
		CALL	SW_SendChar
		CALL	RedLEDon
		CALL	SW_GetCharW
		CALL	SW_SendChar
		GOTO	TestMode

;--------------------------------------------------------------------
TestMode1:
		CALL	GetLineState
		BTFSS	STATUS,Z
		GOTO	TestMode1a
; low voltage
		CALL	RedLEDoff
		GOTO	TestMode1b
TestMode1a:
		CALL	RedLEDon
;		GOTO	TestMode1b
TestMode1b:
		GOTO	TestMode1

;--------------------------------------------------------------------
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 9 commands (including CALL)
GetLineState:
		MOVWF	KeepW		; keep accumulator
		SWAPF	KeepW,f		;

		MOVLW	(1<<_LineState)
		ANDWF	PORTC,w
		SWAPF	KeepW,w		; restore accumulator
		RETURN

;--------------------------------------------------------------------
;_Timeout	EQU	0x0134	; 0x0134 = (0x150-0x118)/2 = time to detect single packet
_Timeout	EQU	0x3020	; 50ms (appx) phone timeout
_TimeoutG	EQU	0x00
GetPhoneResponse:
; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL
GetPhoneResponse00:
; Set timeout value
		MOVLW	_TimeoutG
		MOVWF	TimeoutG
		MOVLW	HIGH	_Timeout
		MOVWF	TimeoutH
		MOVLW	LOW	_Timeout
		MOVWF	TimeoutL
GetPhoneResponse01:
		CALL	CheckRX_Status
		BTFSC	STATUS,Z
		GOTO	GetPhoneResponse02	; still no data from the phone
		GOTO	GetPhoneResponse03
GetPhoneResponse02:
; Check timeout
		DECF	TimeoutL,f
		MOVLW	0xFF
		SUBWF	TimeoutL,w
		BTFSS	STATUS,Z
		GOTO	GetPhoneResponse01	; continue waiting
		DECF	TimeoutH,f
		MOVLW	0xFF
		SUBWF	TimeoutH,w
		BTFSS	STATUS,Z
		GOTO	GetPhoneResponse01	; continue waiting
		DECF	TimeoutG,f
		MOVLW	0xFF
		SUBWF	TimeoutG,w
		BTFSS	STATUS,Z
		GOTO	GetPhoneResponse01	; continue waiting
; timeout expired
		GOTO	GetPhoneResponseFin
GetPhoneResponse03:
; get phone data and place it to RAM
		CALL	GetChar_
		CALL	WriteRAM_Data
; increment RAM address
		INCFSZ	AddressL,f
		GOTO	GetPhoneResponse00	; continue to receive the next
; RAM overflow (too long phone response)
;		GOTO	GetPhoneResponseFin
GetPhoneResponseFin:
; remember number of received bytes
		MOVF	AddressL,w
		MOVWF	DataLengthR
; send data to PC
;		CALL	ShowRX_PhoneData
		RETURN

;--------------------------------------------------------------------
; for testing purposes
; tested OK
ShowRX_PhoneData:
		MOVLW	'T'
		CALL	SW_SendChar

; check if no data received
		MOVF	DataLengthR,f
		BTFSC	STATUS,Z
		GOTO	ShowRX_PhoneDataRet
; go on
; Clear RAM address
		CLRF	AddressH
		CLRF	AddressL
ShowRX_PhoneData00:
		CALL	ReadRAM_Data
		CALL	SW_SendChar
; increment RAM address
		INCF	AddressL,f
		MOVF	DataLengthR,w
		SUBWF	AddressL,w
		BTFSS	STATUS,C
		GOTO	ShowRX_PhoneData00	; do next byte

		MOVF	DataLengthR,w
		CALL	SW_SendChar
ShowRX_PhoneDataRet:
		RETURN

;--------------------------------------------------------------------
TestRAM_0:
		MOVLW	LOW TestRAM_Message
		MOVWF	MessageAddrL
		MOVLW	HIGH TestRAM_Message
		MOVWF	MessageAddrH
		CALL	DisplayMessage
TestRAM:
		CALL	ClearAddress
TestDataCycle:
		MOVF	AddressL,w
		CALL	WriteRAM_Data
		CLRF	PORTA
		CLRF	PORTD
		CALL	ReadRAM_Data
		SUBWF	AddressL,w
		BTFSS	STATUS,Z
		GOTO	TestDataErr	; data not the same

		CALL	IncAddress

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	TestData1
		MOVF	AddressL,w
		SUBLW	0xFF
		BTFSS	STATUS,Z
		GOTO	TestData1
; end address reached (32 KBytes)
		GOTO	TestDataRet
TestData1:
		GOTO	TestDataCycle
TestDataRet:
		RETURN
TestDataErr:
		MOVLW	0x00
		GOTO	CriticalError

;--------------------------------------------------------------------
ClearRAM:
		CALL	ClearAddress
ClearDataCycle:
		CLRW
		CALL	WriteRAM_Data

		CALL	IncAddress

		MOVF	AddressH,w
		SUBLW	07Fh
		BTFSS	STATUS,Z
		GOTO	ClearData1
		MOVF	AddressL,w
		SUBLW	0xFF
		BTFSS	STATUS,Z
		GOTO	ClearData1
; end address reached (32 KBytes)
		GOTO	ClearDataRet
ClearData1:
		GOTO	ClearDataCycle
ClearDataRet:
		RETURN

;--------------------------------------------------------------------
ClearAddress:
		CLRF	AddressH
		CLRF	AddressL
		RETURN

IncAddress:
		INCFSZ	AddressL,f
		RETURN
		INCF	AddressH,f
		RETURN
		
;--------------------------------------------------------------------
ExitFromTerminal:
		BSF	Flag,_Exit
		RETURN
;--------------------------------------------------------------------
InitSerial:
		CLRF	RAM_TXSTA
		BSF	RAM_TXSTA,TX9	; set 9 bit operations
		BCF	RAM_TXSTA,SYNC	; set USART async mode
		BCF	RAM_TXSTA,BRGH	; low speed mode
; disable transmission
		BCF	RAM_TXSTA,TXEN

		MOVLW	_SPBRG_Value
		BSF	STATUS,RP0	; select bank #1
		MOVWF	SPBRG
		BCF	STATUS,RP0	; select bank #0
		MOVF	RAM_TXSTA,w
		BSF	STATUS,RP0	; select bank #1
		MOVWF	TXSTA
		BCF	STATUS,RP0	; select bank #0

; SPEN - Configures RC7/RX/DT and RC6/TX/CK pins as serial port pins
		MOVLW	0x00	; disable serial
; CREN - enable continuous serial receive
		MOVWF	RCSTA
		RETURN
		
;--------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxxp1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)
;--------------------------------------------------------------------
; RX pin on PORTA
SW_GetCharW:
		BCF	Flag,_Parity
; Wait for start pulse
; check RX line
		BTFSC	PORTA,_SW_RX
		GOTO	SW_GetCharW
SW_GetChar:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRF	RX_TempChar
		CALL	RS232_Delay
		CALL	RX_Delay
; check RX line
		BTFSC	PORTA,_SW_RX
		GOTO	RX_Error
		CALL	RS232_Delay2
		CALL	RX_Delay
; Get 8 bits
; 0
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,0
		CALL	RS232_Delay2
		CALL	RX_Delay
; 1
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,1
		CALL	RS232_Delay2
		CALL	RX_Delay
; 2
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,2
		CALL	RS232_Delay2
		CALL	RX_Delay
; 3
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,3
		CALL	RS232_Delay2
		CALL	RX_Delay
; 4
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,4
		CALL	RS232_Delay2
		CALL	RX_Delay
; 5
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,5
		CALL	RS232_Delay2
		CALL	RX_Delay
; 6
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,6
		CALL	RS232_Delay2
		CALL	RX_Delay
; 7
		BTFSC	PORTA,_SW_RX
		BSF	RX_TempChar,7
		CALL	RS232_Delay2
		CALL	RX_Delay

; get parity bit
		BTFSC	PORTA,_SW_RX
		BSF	Flag,_Parity
		CALL	RS232_Delay2
		CALL	RX_Delay

; Check Stop bit - should be always 1
		BTFSS	PORTA,_SW_RX
		GOTO	RX_Error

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
		BTFSC	STATUS,Z
		GOTO	RX_Error

RX_Error:
		MOVF	RX_TempChar,w
		RETURN

;--------------------------------------------------------------------
SW_SendChar:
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
		CALL	TX_Out

		GOTO	$+1
		MOVLW	0x01
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x02
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x04
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x08
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x10
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x20
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x40
		ANDWF	TempChar,w
		CALL	TX_Out
		GOTO	$+1
		MOVLW	0x80
		ANDWF	TempChar,w
		CALL	TX_Out

; send PARITY bit
		GOTO	$+1
		MOVLW	(1<<_Parity)	; just test bit
		ANDWF	Flag,w
		CALL	TX_Out

; Send 'Stop' bit
		GOTO	$+1
		CLRW
		ADDLW	0x01
		CALL	TX_Out
; set TX back to 1
		MOVF	TempChar,w
		RETURN

;--------------------------------------------------------------------
TX_Out:
		BTFSS	STATUS,Z
		GOTO	TX_OUT01
		NOP
		BCF	RAMportC,_SW_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
TX_OUT01:		
		BSF	RAMportC,_SW_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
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
		BCF	RAMportC,_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	RS232_Delay2
TX_OUT01_:		
		BSF	RAMportC,_TX
		MOVF	RAMportC,w
		MOVWF	PORTC
		CALL	RS232_Delay
		GOTO	RS232_Delay
;--------------------------------------------------------------------
; get character from serial port
; RX pin on PORTC
GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
SW_GetCharW_:
		BTFSC	PORTC,_RX
		GOTO	SW_GetCharW_
GetChar_:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRF	RX_TempChar
		CALL	RS232_Delay
		CALL	RX_Delay
; check RX line
		BTFSC	PORTC,_RX
		GOTO	RX_Error_
		CALL	RS232_Delay2
		CALL	RX_Delay
; Get 8 bits
; 0
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,0
		CALL	RS232_Delay2
		CALL	RX_Delay
; 1
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,1
		CALL	RS232_Delay2
		CALL	RX_Delay
; 2
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,2
		CALL	RS232_Delay2
		CALL	RX_Delay
; 3
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,3
		CALL	RS232_Delay2
		CALL	RX_Delay
; 4
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,4
		CALL	RS232_Delay2
		CALL	RX_Delay
; 5
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,5
		CALL	RS232_Delay2
		CALL	RX_Delay
; 6
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,6
		CALL	RS232_Delay2
		CALL	RX_Delay
; 7
		BTFSC	PORTC,_RX
		BSF	RX_TempChar,7
		CALL	RS232_Delay2

		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		BSF	Flag,_Parity
		BTFSC	PORTC,_RX
		BCF	Flag,_Parity
		CALL	RS232_Delay2
		CALL	RX_Delay

; Check Stop bit - should be always 1
		BTFSS	PORTC,_RX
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
		BTFSC	PORTC,_RX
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
;Delay1ms:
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

;--------------------------------------------------------------------
DelayRest:
		CALL	Delay100ms
		CALL	Delay100ms
		RETURN

;--------------------------------------------------------------------
ReadRAM_Data:
; Set address
		MOVLW	(1<<_RedLED)
		ANDWF	RAMreg,w
		MOVWF	temp		; remember LED state

		MOVLW	(1<<_RedLED)^0xFF	; result should be 0x7F
		ANDWF	AddressH,w
		IORWF	temp,w
		
		MOVWF	PORTB		; send data to tatch register
		BSF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		BCF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		MOVF	AddressL,w
		MOVWF	PORTB

; redirect ports RA0..RA3 and RD0..RD3 for input
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A2
		MOVWF	TRISA
		MOVLW	_Init_D2
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		BSF	RAMportC,_WE	; disable write
		MOVF	RAMportC,w
		MOVWF	PORTC
		NOP
		BSF	RAMportC,_CE	; enable chip
		BCF	RAMportC,_OE	; output enable
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	$+1
		GOTO	$+1
; read RAM data
		SWAPF	PORTD,w
		ANDLW	0xF0
		MOVWF	RAM_Data
		MOVF	PORTA,w
		ANDLW	0x0F
		IORWF	RAM_Data,f
; redirect ports back to output
		BSF	STATUS,RP0	; select bank #1
		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank #0

		MOVF	RAM_Data,w
		RETURN

;--------------------------------------------------------------------
WriteRAM_Data:
		MOVWF	RAM_Data
; Set address
		MOVLW	(1<<_RedLED)
		ANDWF	RAMreg,w
		MOVWF	temp		; remember LED state

		MOVLW	(1<<_RedLED)^0xFF	; result should be 0x7F
		ANDWF	AddressH,w
		IORWF	temp,w
		
		MOVWF	PORTB		; send data to tatch register
		BSF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		BCF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA

		MOVF	AddressL,w
		MOVWF	PORTB

		MOVF	RAM_Data,w
		ANDLW	0fh
		MOVWF	PORTA
		SWAPF	RAM_Data,w
		ANDLW	0fh
		MOVWF	PORTD
		GOTO	$+1
		BCF	RAMportC,_WE	; write pulse
		MOVF	RAMportC,w
		MOVWF	PORTC
		GOTO	$+1
		BSF	RAMportC,_WE
		MOVF	RAMportC,w
		MOVWF	PORTC
		MOVF	RAM_Data,w
		RETURN

;--------------------------------------------------------------------
CriticalError:
		MOVWF	ErrorCode
CriticalError01:
		CALL	RedLEDon
; send error message to terminal
		MOVWF	ErrorCode
		MOVLW	'E'
		CALL	SW_SendChar
		MOVLW	'r'
		CALL	SW_SendChar
		MOVLW	'r'
		CALL	SW_SendChar
		MOVLW	'o'
		CALL	SW_SendChar
		MOVLW	'r'
		CALL	SW_SendChar
		MOVLW	':'
		CALL	SW_SendChar

		MOVF	ErrorCode,w
		CALL	DisplayHexValue

		MOVLW	CR
		CALL	SW_SendChar
		MOVLW	LF
		CALL	SW_SendChar
		CALL	RedLEDoff

		GOTO	CriticalError01

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
		MOVWF	HexValue
		SWAPF	HexValue,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	Number
; Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		GOTO	Number1
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
Number1:
		CALL	SW_SendChar
LowerBits:
		MOVF	HexValue,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		GOTO	NumberL1
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
NumberL1:
		CALL	SW_SendChar
LowerBitsL:
		RETURN

;--------------------------------------------------------------------
; Timing: 20 commands
RedLEDon:
		BSF	RAMreg,_RedLED		; 1
		GOTO	UpdateReg		; 19

;--------------------------------------------------------------------
; Timing: 20 commands
RedLEDoff:
		BCF	RAMreg,_RedLED		; 1
		GOTO	UpdateReg		; 19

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
;----------- Update PortC based on memory mirror cell ---------------
UpdatePortC:
		MOVWF	temp
		MOVF	RAMportC,w
		MOVWF	PORTC
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;----------- Update PortC based on memory mirror cell ---------------
UpdatePortD:
		MOVWF	temp
		MOVF	RAMportD,w
		MOVWF	PORTD
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;----------- Update Latch Register based on memory mirror cell ---------------
; Timing: 19 commands (including CALL)
UpdateReg:
		MOVWF	KeepW

		MOVLW	(1<<_RedLED)
		ANDWF	RAMreg,w
		MOVWF	temp		; remember LED state

		MOVLW	(1<<_RedLED)^0xFF	; result should be 0x7F
		ANDWF	AddressH,w
		IORWF	temp,w
		
		MOVWF	PORTB		; send data to tatch register
		BSF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		BCF	RAMportA,_AddrStrobe
		MOVF	RAMportA,w
		MOVWF	PORTA
		MOVF	KeepW,w
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
		BSF	STATUS,RP0	; select bank 1
; configure AN0..AN7 for digital operation
		MOVLW	B'10000110'
		MOVWF	ADCON1

; disable interrupts
		CLRF	INTCON

		MOVLW	_Init_A
		MOVWF	TRISA
		MOVLW	_Init_B
		MOVWF	TRISB
		MOVLW	_Init_C
		MOVWF	TRISC
		MOVLW	_Init_D
		MOVWF	TRISD
		BCF	STATUS,RP0	; select bank 0

		MOVLW	(1<<_TX)|(1<<_SW_TX)
		MOVWF	RAMportC
		MOVWF	PORTC

		RETURN
;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetMessageChar:
		MOVWF	Offset
		MOVF	MessageAddrL,w
		ADDWF	Offset,f	
		MOVF	MessageAddrH,w
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
MainMessage:
		RETLW	CR
		RETLW	LF

		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	' '
		RETLW	'M'
		RETLW	'a'
		RETLW	'i'
		RETLW	'n'
		RETLW	' '
		RETLW	'M'
		RETLW	'e'
		RETLW	'n'
		RETLW	'u'
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	' '
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	'-'
		RETLW	CR
		RETLW	LF
;
		RETLW	0

;--------------------------------------------------------------------
SureMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'A'
		RETLW	'r'
		RETLW	'e'
		RETLW	' '
		RETLW	'y'
		RETLW	'o'
		RETLW	'u'
		RETLW	' '
		RETLW	'S'
		RETLW	'U'
		RETLW	'R'
		RETLW	'E'
		RETLW	' '
		RETLW	'('
		RETLW	'Y'
		RETLW	'/'
		RETLW	'N'
		RETLW	')'
		RETLW	'?'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
InitConnectionMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'I'
		RETLW	'n'
		RETLW	'i'
		RETLW	't'
		RETLW	'i'
		RETLW	'a'
		RETLW	'l'
		RETLW	'i'
		RETLW	'z'
		RETLW	'i'
		RETLW	'n'
		RETLW	'g'
		RETLW	'.'
		RETLW	'.'
		RETLW	'.'
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
NoLoopbackErrorMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'N'
		RETLW	'o'
		RETLW	' '
		RETLW	'L'
		RETLW	'o'
		RETLW	'o'
		RETLW	'p'
		RETLW	'b'
		RETLW	'a'
		RETLW	'c'
		RETLW	'k'
		RETLW	' '
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
LoopbackDataErrorMessage:
		RETLW	CR
		RETLW	LF
		RETLW	'L'
		RETLW	'o'
		RETLW	'o'
		RETLW	'p'
		RETLW	'b'
		RETLW	'a'
		RETLW	'c'
		RETLW	'k'
		RETLW	' '
		RETLW	'D'
		RETLW	'a'
		RETLW	't'
		RETLW	'a'
		RETLW	' '
		RETLW	'E'
		RETLW	'r'
		RETLW	'r'
		RETLW	'o'
		RETLW	'r'
		RETLW	' '
		RETLW	CR
		RETLW	LF

		RETLW	0

;--------------------------------------------------------------------
TestRAM_Message:
		RETLW	CR
		RETLW	LF
		RETLW	'T'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	'i'
		RETLW	'n'
		RETLW	'g'
		RETLW	' '
		RETLW	'R'
		RETLW	'A'
		RETLW	'M'
		RETLW	'.'
		RETLW	'.'
		RETLW	'.'
		RETLW	CR
		RETLW	LF

		RETLW	0



	END
