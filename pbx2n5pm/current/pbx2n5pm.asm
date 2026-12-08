; Date: 25-Dec-2002 Rev. A
; <PBX2N5PM Project>
;--------- Project 'PBX to N5110 gateway interface' ---------
; EEPROM 24LC02 included on-board
; MT3270BE as a DTMF decoder
; Status: seems OK

; Schematics: 2001-0929

; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK D'9216000'

; PIC16F628A (test version) of PIC16C622A (final version)
#define PIC16F628A	1
#define DEBUG	0

; behave as if ME functions ok (dialling etc.)
#define	NO_ME	0	; true if testing w/o ME

#define DTMF_TEST	0

#define VERSION_STRING0	'1'
#define VERSION_STRING1	'2'
#define VERSION_STRING2	'0'
#define VERSION_STRING3	'a'

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

			TITLE	"Project"
#if PIC16F628A
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
;	__CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF
; PIC16F628
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF
#else
			LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ALL & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF
#endif

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000
Boot:
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init
#if DTMF_TEST
TEST:
	CALL	GetDTMF_w
	ADDLW	'0'
	CALL	T_SendChar
	GOTO	TEST
#else
; StartupLED_Flash
			CALL	RedLEDon
			CALL	DelayLED
			CALL	RedLEDoff
#endif

			CALL	CheckTerminalActivity
			BTFSC	STATUS,Z
			CALL	TerminalMenu	; data on PC serial port detected

			CALL	RedLEDon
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

#if 0
;--------------------------------------------------------------------
; check dialling prefix validity
; out: DiallingPrefixLength
; if Error then goes to CriticalError
VerifyDiallingPrefix:
			MOVLW	DiallingPrefix
			MOVWF	FSR
VerifyDiallingPrefix01:
; check for zero byte (EOL)
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	VerifyDiallingPrefix02
; not zero
			MOVF	INDF,w
			CALL	ConvertDialCharToDigit
			BTFSC	STATUS,Z
			GOTO	VerifyDiallingPrefix_Error
; verified ok
			INCF	FSR,f
			MOVLW	DiallingPrefixEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	VerifyDiallingPrefix01
; out of buffer - no zero byte = EOL
VerifyDiallingPrefix_Error:
			MOVLW	_DiallingPrefix_Error
			GOTO	CriticalError
; calculate prefix length
VerifyDiallingPrefix02:
			MOVLW	DiallingPrefix
			SUBWF	FSR,w
			MOVWF	DiallingPrefixLength
			RETURN
#endif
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
_NumberOutOfRange	EQU	0x08
			GOTO	NumberOutOfRange	; 8
_NothingDialed		EQU	0x09
			GOTO	NothingDialed		; 0x9
_WaitForLineFree	EQU	0x0A
			GOTO	WaitForLineFree		; 0xA
_WaitForLineFreeT	EQU	0x0B
			GOTO	WaitForLineFreeT	; 0xB
_GotTone		EQU	0x0C
			GOTO	GotTone			; 0xC
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
	BSF	LogFlag,_DoLogging
	BSF	LogFlag,_ME_Log

;			CALL	ReadEE_AllData
;			CALL	CheckProviderID
			CALL	RedLEDoff
			CALL	ClearNumberBuffer
			CALL	SetLED_OffTimeout
			CALL	ClearElapsedTime
			BCF	Flag,_FlashLED
			BCF	Flag,_DTMF_Dial
; change state
			MOVLW	_WaitingForPBXup
			GOTO	SetState

#if 0
;--------------------------------------------------------------------
CheckProviderID:
			MOVF	GSM_PR0,w
			CALL	ConvertDialCharToDigit
			BTFSC	STATUS,Z
			GOTO	CheckProviderID_Err
			MOVWF	nGSM_PR0

			MOVF	GSM_PR1,w
			CALL	ConvertDialCharToDigit
			BTFSC	STATUS,Z
			GOTO	CheckProviderID_Err
			MOVWF	nGSM_PR1

			MOVF	GSM_PR2,w
			CALL	ConvertDialCharToDigit
			BTFSC	STATUS,Z
			GOTO	CheckProviderID_Err
			MOVWF	nGSM_PR2
; verified ok
			RETURN
CheckProviderID_Err:
			MOVLW	_ProviderID_Error
			GOTO	CriticalError
#endif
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

;--------------------------------------------------------------------
; Waiting for low voltage in the line (when PBX occupies it)
WaitingForPBXup:
			CALL	GetLineState
			BTFSS	STATUS,Z
			GOTO	WaitingForPBXup01
; low voltage
			CALL	RedLEDon
#if 0
			CALL	SoftwareResetME		; FirstInitConnectionW
			BTFSC	STATUS,Z
			GOTO	WaitingForPBXup00
#else
			CALL	ReleaseCallW
			BTFSC	STATUS,Z		; success
			GOTO	WaitingForPBXup00
#endif

; error initializing of ME
			CALL	RedLEDoff
			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			CALL	SetNothingDialedState
			GOTO	WaitingForPulseRet
WaitingForPBXup00:
			CALL	RedLEDoff
; change state
			BSF	Flag,_ToneGen
;;		BTFSS	LogFlag,_DirectDial
;;		BSF	Flag,_CheckFor8
;;		BTFSC	LogFlag,_DirectDial
;;		BCF	Flag,_CheckFor8
			CALL	SetWaitForPulseTimeout
			CALL	ClearElapsedTime
			CALL	RedLEDon
			CALL	SetWaitingForPulseState
			GOTO	WaitingForPBXupRet
WaitingForPBXup01:
			BTFSC	Flag,_FlashLED
			GOTO	WaitingForPBXup02
; 
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WaitingForPBXupRet
; if timeout
			CALL	SetLED_OnTimeout
			CALL	ClearElapsedTime
			BSF	Flag,_FlashLED
			CALL	RedLEDon
			GOTO	WaitingForPBXupRet
WaitingForPBXup02:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WaitingForPBXupRet
; if timeout
; check flag
	BSF	STATUS,RP0
	MOVLW	(1<<_LastCallMade)
	ANDWF	Flag1,w
	BCF	STATUS,RP0
	BTFSC	STATUS,Z
	GOTO	Skip001

	BSF	STATUS,RP0
; reset flag if timeout
	DECFSZ	IntervalCounter,f
	GOTO	Skip002
	BCF	Flag1,_LastCallMade
	BCF	STATUS,RP0
	CALL	SoftwareResetME
	GOTO	Skip001
Skip002:
	BCF	STATUS,RP0

Skip001:
			CALL	SetLED_OffTimeout
			CALL	ClearElapsedTime
			BCF	Flag,_FlashLED
			CALL	RedLEDoff
			GOTO	WaitingForPBXupRet
WaitingForPBXupRet:
			RETURN

;--------------------------------------------------------------------
; 
WaitingForPulse:
			CALL	GetLineState		; 10
			BTFSC	STATUS,Z		; 1
			GOTO	WaitingForPulse01	; 2
; high voltage
; change state
WaitingForPulse00:
			MOVLW	_GotUpperLevel
			CALL	SetState
WaitingForPulse00a:
			CALL	RedLEDoff		;
			CLRF	CurrentDigit		; initialize pulse counter
			CLRF	DigitsCounter
			CALL	ClearElapsedTime
			CALL	SetDigitTimeout
			GOTO	WaitingForPulseRet
WaitingForPulse01:
			BTFSC	PORTB,_StD
			GOTO	WaitingForPulse03	; tone detected

			CALL	DialToneGen		; 2661 (425Hz)
			BTFSC	STATUS,Z
			GOTO	WaitingForPulse00	; high voltage
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	WaitingForPulse02	; 2
; if timeout
			CALL	ClearSoundBit
; change state
			CALL	RedLEDoff
			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			CALL	SetNothingDialedState
			GOTO	WaitingForPulseRet
WaitingForPulse02:
			CALL	IncElapsedTime		; 9
			GOTO	WaitingForPulseRet	; 2+25(main)
WaitingForPulse03:
			CALL	ClearSoundBit

			MOVLW	_GotTone
			CALL	SetState

			CALL	ClearElapsedTime
			GOTO	WaitingForPulse00a
WaitingForPulseRet:
			RETURN

;--------------------------------------------------------------------
GotTone:
			BSF	Flag,_DTMF_Dial
			CALL	GetDTMF_w
#if 0
; check for '*' (0x0B) and '#' (0x0C)
			MOVLW	0x0B		; '*'
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	GotTone00c	; check the next symbol
; '*' pressed
		MOVLW	(1<<_UseTermination)|(1<<_TermCode)
		ANDWF	LogFlag,w
		SUBLW	(1<<_UseTermination)
		BTFSC	STATUS,Z
		GOTO	NumberTimeout ; finish dialling immediately
GotTone00c:
#endif
			MOVLW	0x0C		; '#'
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	GotTone01c
; '#' pressed
;		MOVLW	(1<<_UseTermination)|(1<<_TermCode)
;		ANDWF	LogFlag,w
;		SUBLW	(1<<_UseTermination)|(1<<_TermCode)
;		BTFSC	STATUS,Z
		GOTO	NumberTimeout ; finish dialling immediately
GotTone01c:
#if 0
; check flag
			BTFSS	Flag,_CheckFor8
			GOTO	GotTone01b
; check if first digit is '8'
			MOVLW	0x8
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	GotTone01a
; yes it's the first digit ('8')
; change state
; clear flag
			BCF	Flag,_CheckFor8
			BSF	Flag,_ToneGen
			CALL	SetWaitForPulseTimeout
			CALL	ClearElapsedTime
			CALL	RedLEDon
			CALL	SetWaitingForPulseState
			GOTO	GotToneRet
GotTone01a:
; first digit is not '8'
			BCF	Flag,_CheckFor8		; reset flag
			GOTO	GotLowerLevelBsy
GotTone01b:
#endif
			MOVLW	_GotLowerLevel
			CALL	SetState
			GOTO	NotFirstDigit
GotToneRet:
			RETURN

;--------------------------------------------------------------------
; out: W=digit ('0'=0x0A,'1'=0x01,.. '9'=0x09)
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
; in: Flag,_ToneGen
; Timing: 2801(2632 for 425Hz)
; zero flag is set when high voltage detected
; 2880 commands for half of the period (400Hz frequency)
; 2711 commands for half of the period (425Hz frequency)
DialToneGen:
#if CLOCK==D'9216000'
; 2(CALL)+2+185*15+12+10=4+2775+12+8=2799
; 2(CALL)+2+176*15+9+10=4+2610+8+8=2661

#if 0
; for 400Hz
			MOVLW	.185		; 1
#else
; for 425Hz
			MOVLW	.176		; 1
#endif

			MOVWF	DelayTemp1	; 1
DialToneGen01:
; 188*15=2820
			CALL	GetLineState		; 10
			BTFSS	STATUS,Z		; 1
			GOTO	DialToneGenRetZ		; 1  High voltage detected
			DECFSZ	DelayTemp1,f
			GOTO	DialToneGen01	; nn*15 this cycle
			GOTO	$+1
; Update port (tone bit)
			MOVLW	0x00		; 1
			BTFSC	Flag,_ToneGen	; 1
			MOVLW	1<<_TN1	; 1
			XORWF	RAMportB,f	; 1
			MOVF	RAMportB,w	; 1
			MOVWF	PORTB		; 1

#if 0
; for 400Hz
			GOTO	$+1
			GOTO	$+1
#else
; for 425Hz
; nothing
#endif
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
#else
		ERROR "Unsupported clock value"
#endif
; clear zero flag
			MOVLW	0x01
			IORLW	0x00
			RETURN
; set zero flag
DialToneGenRetZ:
			ANDLW	0x00
			RETURN

;--------------------------------------------------------------------
GotUpperLevel:
			CALL	GetLineState	; 10
			BTFSS	STATUS,Z
			GOTO	GotUpperLevel01a
; low voltage
; change state
			CALL	ClearElapsedTime	; 7
			BSF	Flag,_CheckDigitTimeout
			MOVLW	_GotLowerLevel
			CALL	SetState
			CALL	RedLEDoff		; 11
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
GotUpperLevel01a:
			NOP
			CALL	DelayN10
GotUpperLevel01:
			CALL	IncElapsedTime	; 9
			CALL	TimeoutCheck	; 25
			BTFSS	STATUS,Z
			GOTO	GotUpperLevelRet
; if timeout
; hang up

			CALL	ReleaseCallW

			CALL	InitFlashCounter
			CALL	SetWaitForLineFreeTimeout
			MOVLW	_WaitForLineFree
			CALL	SetState
			GOTO	GotUpperLevelRet
GotUpperLevelRet:
			RETURN

;--------------------------------------------------------------------
GotLowerLevel:
			CALL	GetLineState	; 10
			BTFSC	STATUS,Z
			GOTO	GotLowerLevel00
; high voltage
; change state
			CALL	RedLEDon		; 11
			CALL	ClearElapsedTime
			MOVLW	_GotUpperLevel
			CALL	SetState
			GOTO	GotLowerLevelRet
; low voltage
GotLowerLevel00:
; check touchtone presense
			BTFSC	PORTB,_StD
			GOTO	GotLowerLevel03	; tone detected

			CALL	DelayN10

			CALL	IncElapsedTime	; 9
			CALL	SetNumberTimeout
			CALL	TimeoutCheck	; 25
			BTFSS	STATUS,Z
			GOTO	GotLowerLevel01
; number timeout
NumberTimeout:
			CALL	SetDigitTimeout
			MOVLW	_NumberIsDialed
			CALL	SetState
			GOTO	GotLowerLevelRet
GotLowerLevel01:
			CALL	SetDigitTimeout
			BTFSS	Flag,_CheckDigitTimeout
			GOTO	GotLowerLevel02
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z
			GOTO	GotLowerLevelRet
; if Digit Timeout then "Current digit is dialed"
; Finish dialling of current digit
; check if it's the first digit
;;			MOVF	DigitsCounter,f
;;			BTFSS	STATUS,Z
			GOTO	NotFirstDigit
; this is the first digit
#if 0
; check flag
			BTFSS	Flag,_CheckFor8
			GOTO	NotFirstDigit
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
			CALL	ClearElapsedTime
			CALL	RedLEDon
			CALL	SetWaitingForPulseState
			GOTO	GotLowerLevelRet
GotLowerLevel01a:
; first digit is not '8'
			BCF	Flag,_CheckFor8		; reset flag
#endif
GotLowerLevelBsy:
			BCF	Flag,_Success
			CALL	PlaceNumberToLog

			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			CALL	SetNothingDialedState
			GOTO	GotLowerLevelRet
NotFirstDigit:
			CALL	StoreDigitToNumber
			BCF	Flag,_CheckDigitTimeout
			CLRF	CurrentDigit		; Clear Counter for new digit
			INCF	DigitsCounter,f
; check overflow condition
		MOVLW	_DialNumberBufferLength
		SUBWF	DigitsCounter,w
		BTFSC	STATUS,C
		GOTO	TooLongNumberError

;		BTFSC	LogFlag,_DirectDial
		GOTO 	GotLowerLevel01c
#if 0
			BTFSS	LogFlag,_ProviderRestricted
			GOTO	GotLowerLevel01c	; do not check
			CALL	CheckNumberValidity	; 38
			BTFSS	STATUS,Z
#endif
			GOTO	GotLowerLevelBsy	; wrong number
; number verified OK
GotLowerLevel01c:
			CALL	DelayN18
			GOTO	GotLowerLevelRet
TooLongNumberError:
; number buffer overflow		
			BCF	Flag,_Success
			CALL	PlaceNumberToLog

			MOVLW	_TooManyDigitsError
			MOVWF	State
			GOTO	GotLowerLevelRet
GotLowerLevel02:
			CALL	DelayN18
			GOTO	GotLowerLevelRet
NumOutOfRange:
			MOVLW	_NumberOutOfRange
			MOVWF	State
			GOTO	GotLowerLevelRet
GotLowerLevel03:
			MOVLW	_GotTone
			CALL	SetState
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

#if 0
;--------------------------------------------------------------------
; check if dialled number is equal to the provider number
; Condition is checked if DigitsCounter>0
; Out: Z is set if OK
; Fixed running time = 2(CALL)+36=38 - need corrections
CheckNumberValidity:
			MOVF	DigitsCounter,f
			BTFSC	STATUS,Z
			GOTO	CheckNumberValidityOkE	; if nothing in buffer

			MOVLW	NumberBuffer+0
			MOVWF	FSR
			MOVF	DigitsCounter,w
			MOVWF	temp			; 13
; if one of 3 digits
CheckNumberValidity00:
			MOVF	nGSM_PR0,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckNumberValidityErr0
; current (first) digit has been verified ok
			INCF	FSR,f
			DECFSZ	temp,f
			GOTO	CheckNumberValidity01
			GOTO	CheckNumberValidityOk1
CheckNumberValidity01:
			MOVF	nGSM_PR1,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckNumberValidityErr1
; current (second) digit has been verified ok
			INCF	FSR,f
			DECFSZ	temp,f
			GOTO	CheckNumberValidity02
			GOTO	CheckNumberValidityOk2
CheckNumberValidity02:
			MOVF	nGSM_PR2,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	CheckNumberValidityErr	; *
; current (third) digit has been verified ok

; all digits have been verified OK
			GOTO	CheckNumberValidityOk
CheckNumberValidityErr0:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
CheckNumberValidityErr1:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
CheckNumberValidityErr:
			MOVLW	0x01
			IORLW	0x00
			RETURN
CheckNumberValidityOkE:
			GOTO	$+1
			GOTO	$+1
CheckNumberValidityOk0:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
CheckNumberValidityOk1:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
CheckNumberValidityOk2:
			GOTO	$+1
			GOTO	$+1
			NOP
CheckNumberValidityOk:
			ANDLW	0x00
			RETURN
#endif
;--------------------------------------------------------------------
DigitOutOfRange:
			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			GOTO	SetNothingDialedState

;--------------------------------------------------------------------
TooManyDigitsError:
			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			GOTO	SetNothingDialedState

;--------------------------------------------------------------------
NumberIsDialed:
		MOVF	DigitsCounter,f
		BTFSS	STATUS,Z
		GOTO	NumberIsDialed01a
; number is empty
		CALL	SetDoBusySignalTimeout
		CALL	ClearElapsedTime
		CALL	NothingDialedInit
		CALL	SetNothingDialedState
		GOTO	NumberIsDialedRet
NumberIsDialed01a:
; terminate buffer
		INCF	DigitsCounter,f
		MOVLW	0x00
		CALL	StoreDigitToNumber
		DECF	DigitsCounter,f
#if 0
; Check for specified provider ("8333")
			MOVLW	NumberBuffer
			MOVWF	FSR
			MOVLW	0x08
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedBsy	; error
			INCF	FSR,f
			MOVLW	0x03
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedBsy	; error
			INCF	FSR,f
			MOVLW	0x0A
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedBsy	; error
			INCF	FSR,f
			MOVLW	0x0A
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedBsy	; error
			INCF	FSR,f
#endif
#if 0
; check if number consists of 10 or 7 digits exactly
			MOVLW	_NumberBufferLength
		BTFSC	LogFlag,_DirectDial
		ADDLW	-D'3'			; Provider code length
			SUBWF	DigitsCounter,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedBsy	; error
#endif
;--------------------------------------------------------------------
#if 1
; add first '8' before the number
			MOVLW	NumberBuffer
			MOVWF	FSR
LookForEnd:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	LookForEnd01
			INCF	FSR,f
			GOTO	LookForEnd
LookForEnd01:
; add space for '8' digit
			MOVF	INDF,w
			INCF	FSR,f
			MOVWF	INDF
			DECF	FSR,f
			DECF	FSR,f
			MOVLW	NumberBuffer-1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	LookForEnd01
			INCF	FSR,f
			MOVLW	0x08	;'8'
			MOVWF	INDF
#endif
; number is dialed ok
			CALL	RedLEDon
			CALL	DialCellNumber
			BTFSC	STATUS,Z
			GOTO	NumberIsDialed01x	; continue if OK
; error while making a call
			BCF	Flag,_Success
			CALL	PlaceNumberToLog

			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			CALL	SetNothingDialedState
			GOTO	NumberIsDialedRet
NumberIsDialed01x:
			BSF	Flag,_Success
			CALL	PlaceNumberToLog

			CALL	RedLEDoff
			CALL	SetWaitForLineFreeTimeout
			CALL	ClearElapsedTime
			CALL	InitTalkTimeCounters
			CALL	InitFlashCounter
			MOVLW	_WaitForLineFreeT
			CALL	SetState
			GOTO	NumberIsDialedRet
; number not valid
NumberIsDialedBsy:
			BCF	Flag,_Success
			CALL	PlaceNumberToLog

			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			CALL	SetNothingDialedState
;			GOTO	NumberIsDialedRet
NumberIsDialedRet:
			RETURN


;--------------------------------------------------------------------
; in: number in memory [DialNumberBuffer] as digits 0x00..0x09
; in: DigitsCounter - number of digits to dial = 10
; out: Z=1 if success
; out: PulceCount (valid only for PULSE dialing), if DTMF dialing it equals 0x00
DialCellNumber:
			CALL	PrepareNumberToCall
; Display the number to be sent to ME on the terminal
; if bit _ME_Log is set
; send leading symbol if necessary
			BTFSS	LogFlag,_ME_Log
			GOTO	DCN01			;
			MOVLW	'<'
			CALL	T_SendChar
DCN01:
			MOVLW	DialNumberBuffer
			MOVWF	FSR
DCN02:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	DCN02A
			BTFSC	LogFlag,_ME_Log
			CALL	T_SendChar
			INCF	FSR,f
			GOTO	DCN02
DCN02A:
; send trailing symbol if necessary
			BTFSS	LogFlag,_ME_Log
			GOTO	DCN03			;
			MOVLW	'>'
			CALL	T_SendChar
DCN03:

; set flag to allow idle time counter used for ME reset after specified time
			BSF	STATUS,RP0
			BSF	Flag1,_LastCallMade
			MOVLW	_IdleTimeBeforeReset
			MOVWF	IntervalCounter
			BCF	STATUS,RP0

#if NO_ME
			ANDLW	0x00
#else
			CALL	CreateCallW
#endif
			BTFSC	STATUS,Z
			GOTO	DialCellNumber02
; error while dialling
			GOTO	ReturnOne
;			GOTO	DialCellNumberRet
DialCellNumber02:
;			ANDLW	0x00		; set zero flag
;DialCellNumberRet:
;			RETURN
			GOTO	ReturnZero

;--------------------------------------------------------------------
; Prepare string to dial
; in: [NumberBuffer], [DiallingPrefix]
; out: [DialNumberBuffer] - zero-terminated string to dial
PrepareNumberToCall:
; Copy data from NumberBuffer to DialNumberBuffer and convert them to chars
			MOVLW	NumberBuffer
			MOVWF	CurrentFSR
			MOVLW	DialNumberBuffer
			MOVWF	TempCount
PrepareNumberToCall01:
			MOVF	CurrentFSR,w
			MOVWF	FSR
			MOVF	INDF,w
			MOVWF	temp
			BTFSC	STATUS,Z
			GOTO	PrepareNumberToCallFin
; place to DialNumberBuffer
			MOVF	TempCount,w
			MOVWF	FSR
			MOVF	temp,w
			CALL	ConvertDialDigitToChar
			MOVWF	INDF
; next
			INCF	CurrentFSR,f
			INCF	TempCount,f
			GOTO	PrepareNumberToCall01
PrepareNumberToCallFin:
; terminate string
			MOVF	TempCount,w
			MOVWF	FSR
			CLRF	INDF
			RETURN
#if 0
; process prefix
			CALL	VerifyDiallingPrefix
; DiallingPrefixLength returned
			MOVWF	TempCount
; do not dial prefix if _DirectDial flag is set
		BTFSS	LogFlag,_DirectDial
		GOTO	DialCellNumber0x00
	CLRF	TempCount
	GOTO	DialCellNumber0x01
DialCellNumber0x00:
; if provider code == ppp then dial only 7-digit number (ignore prefix)
			CALL	CheckNumberValidity	; 38
			BTFSS	STATUS,Z
			GOTO	DialCellNumber0x0	; different provider number
; equal provider code
DialCellNumber0x01:
			CLRF	DiallingPrefixLength
			GOTO	DialCellNumber0x1
DialCellNumber0x0:
; place prefix to DialNumberBuffer

; copy number to dial from DiallingPrefix to DialNumberBuffer
			MOVLW	DialNumberBuffer
			MOVWF	FSR
			CLRF	temp
DialCellNumber0x:
			MOVF	TempCount,w
			SUBWF	temp,w
			BTFSC	STATUS,Z		;
			GOTO	DialCellNumber0x1
; keep FSR
			MOVF	FSR,w
			MOVWF	CurrentFSR
; calculate address inside DiallingPrefix
			MOVLW	DiallingPrefix
			ADDWF	temp,w
			MOVWF	FSR
; get data
			MOVF	INDF,w
			MOVWF	DataTemp
; restore FSR
			MOVF	CurrentFSR,w
			MOVWF	FSR
; write data
			MOVF	DataTemp,w
			MOVWF	INDF

			INCF	FSR,f
			INCF	temp,f
			GOTO	DialCellNumber0x

DialCellNumber0x1:

			MOVLW	0x7		; number length
		BTFSC	LogFlag,_DirectDial
		GOTO	DialCellNumber0x1a
			MOVF	DiallingPrefixLength,f
			BTFSS	STATUS,Z
			ADDLW	0x3		; provider code length

DialCellNumber0x1a:
			MOVWF	TempCount
; copy number to dial from NumberBuffer to DialNumberBuffer
			MOVLW	DialNumberBuffer
			ADDWF	DiallingPrefixLength,w
			MOVWF	FSR
			CLRF	temp
DialCellNumber00:			
; keep FSR
			MOVF	FSR,w
			MOVWF	CurrentFSR
; calculate address inside NumberBuffer
			MOVLW	NumberBuffer+0
		BTFSC	LogFlag,_DirectDial
		GOTO	DialCellNumber0x1b
			MOVF	DiallingPrefixLength,f
			BTFSC	STATUS,Z
			ADDLW	0x03	; provider code length
DialCellNumber0x1b:
			ADDWF	temp,w
			MOVWF	FSR
; get data
			MOVF	INDF,w
			MOVWF	DataTemp
; restore FSR
			MOVF	CurrentFSR,w
			MOVWF	FSR
; write data
			MOVF	DataTemp,w
			MOVWF	INDF

			INCF	FSR,f
			INCF	temp,f
			MOVF	TempCount,w
			SUBWF	temp,w
			BTFSS	STATUS,Z		;
			GOTO	DialCellNumber00

; process digits in number
			MOVLW	DialNumberBuffer
			ADDWF	DiallingPrefixLength,w
			MOVWF	FSR
			MOVLW	0x07
			MOVF	DiallingPrefixLength,f
			BTFSS	STATUS,Z
			ADDLW	0x3		; provider code length
			MOVWF	TempCount
DialCellNumber01:
			MOVF	INDF,w
			CALL	ConvertDialDigitToChar
			MOVWF	INDF

			INCF	FSR,f
			DECFSZ	TempCount,f
			GOTO	DialCellNumber01
; terminate number
			CLRF	INDF
#endif
			RETURN

;--------------------------------------------------------------------
; in: Flag,_Success
PlaceNumberToLog:
			BTFSS	LogFlag,_DoLogging
			GOTO	PlaceNumberToLogRet

; check if full number has been fully entered
			MOVLW	NumberBuffer
			MOVWF	FSR

			MOVF	DigitsCounter,f
			BTFSC	STATUS,Z
			GOTO	PlaceNumberToLog02

			MOVF	DigitsCounter,w
			MOVWF	TempCount
PlaceNumberToLog01:
			MOVF	INDF,w
			CALL	ConvertDialDigitToChar
			MOVWF	INDF
			CALL	T_SendChar
			INCF	FSR,f
			DECFSZ	TempCount,f
			GOTO	PlaceNumberToLog01

; add '+' to log if successfull call
			MOVLW	'-'
			BTFSC	Flag,_Success
			MOVLW	'+'

			CALL	T_SendChar
			GOTO	PlaceNumberToLogRet

; only one digit has been entered
PlaceNumberToLog02:
; display digit dialed
			MOVF	CurrentDigit,w
			CALL	ConvertDialDigitToChar
			CALL	T_SendChar

			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
PlaceNumberToLogRet:
			RETURN

;--------------------------------------------------------------------
FinishLogLine:
; update log
			BTFSS	LogFlag,_DoLogging
			RETURN

			BTFSS	Flag,_Success
			GOTO	XXR1
; show talk time
			CALL	ShowTalkTime
XXR1:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
NumberOutOfRange:
			CALL	SetDoBusySignalTimeout
			CALL	ClearElapsedTime
			CALL	NothingDialedInit
			GOTO	SetNothingDialedState

;--------------------------------------------------------------------
SetNothingDialedState:
			MOVLW	_NothingDialed
			GOTO	SetState
SetWaitingForPulseState:
			MOVLW	_WaitingForPulse
			GOTO	SetState

;--------------------------------------------------------------------
_BusySignalHalfLength	EQU	D'200'
NothingDialedInit:
			MOVLW	_BusySignalHalfLength
			MOVWF	TempCount
			BSF	Flag,_ToneGen
			RETURN
;--------------------------------------------------------------------
NothingDialed:
			CALL	GetLineState		; 10
			BTFSC	STATUS,Z		; 1
			GOTO	NothingDialed01		; 2
; high voltage
NothingDialed0x:
; change state
			CALL	RedLEDoff
			CALL	ClearElapsedTime
			CALL	SetWaitForLineFreeTimeout
			CALL	InitFlashCounter
			MOVLW	_WaitForLineFree
			CALL	SetState
			GOTO	NothingDialedRet
; low voltage
; create BUSY signal for PBX
NothingDialed01:
			CALL	DialToneGen		; 2661(425Hz)
			BTFSC	STATUS,Z
			GOTO	NothingDialed0x		; high voltage
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	NothingDialed02		; 2
			GOTO	NothingDialedTimeout
NothingDialed02:
#if 0
; send busy signal forever (until line released)
			CALL	IncElapsedTime		; 9
#else
; send busy signal only during specified time interval
			CALL	ClearElapsedTime		; 7
			GOTO	$+1
#endif

			DECFSZ	TempCount,f
			GOTO	NothingDialedRet00
			NOP
; reload counter
			MOVLW	_BusySignalHalfLength
			MOVWF	TempCount
; enable/disable tone generation (inverse bit)
			MOVLW	1<<_ToneGen
			XORWF	Flag,f

			GOTO	NothingDialedRet

NothingDialedTimeout:
; if timeout
; clear sound bit
			CALL	ClearSoundBit
; change state
			CALL	RedLEDoff
			CALL	ClearElapsedTime
			CALL	SetWaitForLineFreeTimeout
			CALL	InitFlashCounter
			MOVLW	_WaitForLineFree
			CALL	SetState
			GOTO	NothingDialedRet
NothingDialedRet00:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
NothingDialedRet:

			RETURN
;--------------------------------------------------------------------
ClearSoundBit:
			BCF	RAMportB,_TN1
			GOTO	UpdatePortB
		
;--------------------------------------------------------------------
; Wait until line voltage is high (for specified time duration)
WaitForLineFree:
			CALL	GetLineState		; 10
			BTFSC	STATUS,Z		; 1
			GOTO	WaitForLineFree02	; 2
; high voltage
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	WaitForLineFreeRet
; timeout
			CALL	ReleaseCallW

; no talk time to show
			BCF	Flag,_Success
			CALL	FinishLogLine

			CALL	SetInitState
			GOTO	WaitForLineFreeRet
; if low voltage
WaitForLineFree02:
			CALL	FlashRedLED
			CALL	ClearElapsedTime
			GOTO	WaitForLineFreeRet
WaitForLineFreeRet:
			RETURN

;--------------------------------------------------------------------
; Wait until line voltage is high (for specified time duration)
; Count elapsed (talk) time
WaitForLineFreeT:
			CALL	GetLineState		; 10
			BTFSC	STATUS,Z		; 1
			GOTO	WaitForLineFreeT02	; 2
; high voltage
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	WaitForLineFreeT_Ret
; timeout
;			CALL	ReleaseCallW
;;			CALL	SoftwareResetME		; FirstInitConnectionW

; check talk time
	MOVF	TalkTimeCounterH,f
	BTFSS	STATUS,Z
	GOTO	Skip003
	MOVLW	D'60'
	SUBWF	TalkTimeCounterL,w
	BTFSC	STATUS,C
	GOTO	Skip003
; talk time < 1 min
	BSF	STATUS,RP0
	INCF	ShortTimeCallCounter,f
	MOVLW	_NumberOfShortTimeCalls
	SUBWF	ShortTimeCallCounter,w
	BCF	STATUS,RP0
	BTFSC	STATUS,C
	GOTO	Skip003a
; 
	CALL	ReleaseCallW
	GOTO	Skip004
; number of consecutive short time calls exceeded specified value
Skip003a:
	CALL	SoftwareResetME
	GOTO	Skip003b
Skip003:
	CALL	ReleaseCallW
Skip003b:
; talk time >= 1 min
	BSF	STATUS,RP0
	CLRF	ShortTimeCallCounter
	BCF	STATUS,RP0
Skip004:
			BSF	Flag,_Success
			CALL	FinishLogLine

			CALL	SetInitState
			GOTO	WaitForLineFreeT_Ret
; if low voltage
WaitForLineFreeT02:
			CALL	FlashRedLED		; 36
			CALL	ClearElapsedTime	; 7
			CALL	IncTalkTimeCounter	; 27
			GOTO	WaitForLineFreeT_Ret
WaitForLineFreeT_Ret:
; additional 25 cycles for remaining
			RETURN

;--------------------------------------------------------------------
InitTalkTimeCounters:
;ClearTalkTimeCounter:
			CLRF	TalkTimeCounterL
			CLRF	TalkTimeCounterH
;			RETURN
;--------------------------------------------------------------------
; delay constant for 1 sec timing
;_RT_1000ms		EQU	D'434028'/D'110' ; D'1000000'*D'1000000'/CLOCK*4/(D'84'+D'25')	;
#if CLOCK==D'9216000'
_RT_1000ms		EQU	D'20517' ; works fine @9216000
#else
	ERROR "Unsupported Clock Speed" - correction needed
#endif
; Timing: 8 (including CALL)
InitRT_TalkTimeCounter:
			MOVLW	HIGH _RT_1000ms
			MOVWF	RT_TalkTimeCounterH
			MOVLW	LOW _RT_1000ms
			MOVWF	RT_TalkTimeCounterL
			RETURN

;--------------------------------------------------------------------
; Timing: 27 (including CALL)
IncTalkTimeCounter:
			DECF	RT_TalkTimeCounterL,f
			MOVF	RT_TalkTimeCounterL,w
			SUBLW	0xFF
			BTFSC	STATUS,Z
			DECF	RT_TalkTimeCounterH,f

			MOVF	RT_TalkTimeCounterL,w
			IORWF	RT_TalkTimeCounterH,w
			BTFSS	STATUS,Z
			GOTO	IncTalkTimeCounter02	; not zero
			NOP
; counter is zero
			INCFSZ	TalkTimeCounterL,f
			GOTO	$+2
			INCF	TalkTimeCounterH,f

			CALL	InitRT_TalkTimeCounter	; 8
			GOTO	IncTalkTimeCounterRet
IncTalkTimeCounter02:
			CALL	DelayN12
			GOTO	IncTalkTimeCounterRet
IncTalkTimeCounterRet:
			RETURN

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
;			MOVLW	0x00
;			MOVWF	TimeoutG
			CLRF	TimeoutG
			MOVLW	HIGH	_WaitTerminalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitTerminalTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_WaitForPulseTimeout	EQU	D'8000'		; appx 10 seconds
SetWaitForPulseTimeout:
;			MOVLW	0x00
;			MOVWF	TimeoutG
			CLRF	TimeoutG
			MOVLW	HIGH	_WaitForPulseTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitForPulseTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DoBusySignalTimeout	EQU	D'48000'	; appx 60 seconds
SetDoBusySignalTimeout:
;			MOVLW	0x00
;			MOVWF	TimeoutG
		CLRF	TimeoutG
			MOVLW	HIGH	_DoBusySignalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DoBusySignalTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_WaitForLineFreeTimeout		EQU	D'5000'		;
SetWaitForLineFreeTimeout:
;			MOVLW	0x00
;			MOVWF	TimeoutG
		CLRF	TimeoutG
			MOVLW	HIGH	_WaitForLineFreeTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitForLineFreeTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DigitTimeout		EQU	D'3714'		;
SetDigitTimeout:
;			MOVLW	0x00
;			MOVWF	TimeoutG
		CLRF	TimeoutG
			MOVLW	HIGH	_DigitTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DigitTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DTMF_DropoutTimeout	EQU	D'2975'		; 5950 = about 40ms ???
SetDTMF_DropoutTimeout:
;			MOVLW	0x00
;			MOVWF	TimeoutG
		CLRF	TimeoutG
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DTMF_DropoutTimeout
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
_LED_OffTimeout		EQU	D'65534'		;
_LED_OffTimeoutG	EQU	D'0'
SetLED_OffTimeout:
;			MOVLW	_LED_OffTimeoutG
;			MOVWF	TimeoutG
		CLRF	TimeoutG
			MOVLW	HIGH	_LED_OffTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OffTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_OnTimeout		EQU	D'1000'		;
_LED_OnTimeoutG		EQU	D'0'
SetLED_OnTimeout:
;			MOVLW	_LED_OnTimeoutG
;			MOVWF	TimeoutG
		CLRF	TimeoutG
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
#if 0
; if PULSE dialing then no delay
; because time to dial 1+10 digits + 5 sec (number timeout) is enough for ME to reset
			BTFSS	Flag,_DTMF_Dial
			GOTO	CreateCallW01		; no delays

; delay value in 100 mks intervals
			MOVLW	D'55'	; 5.5 seconds delay = 11.5-1-5
			MOVWF	temp
; delay (for reset to complete)
CreateCallW01a:
			CALL	Delay100ms
			CALL	GetLineState
			BTFSS	STATUS,Z
			GOTO	CreateCallW_Err	; if high voltage
; low voltage
			DECFSZ	temp,f
			GOTO	CreateCallW01a
#endif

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
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 10 commands (including CALL)
GetLineState:
			MOVWF	KeepW		; keep accumulator
			SWAPF	KeepW,f		;

			ANDLW	0x00		; set zero flag
			BTFSC	PORTA,_LS	; 
			ADDLW	0x01		; reset zero flag
			SWAPF	KeepW,w		; restore accumulator
			RETURN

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
DelayLED:
; 600ms
			MOVLW	D'6'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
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
ShowTalkTime:
;--------------------------------------------------------------------

; Binary to BCD converter
; in: TalkTimeCounterH, TalkTimeCounterL

; Out: ones - bcd3 (low nibble)
;  tens - bcd3 (high nibble)
;  hundreds - bcd2 (low nibble)
;  thousands - bcd2 (high nibble)
;  tens thousand - bcd1 (low nibble)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
; Thanks due to the author (not known)

BIN2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			GOTO	BIN2BCD_Start

adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlf TalkTimeCounterL,f
			rlf TalkTimeCounterH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1, bcd2, bcd3

			MOVF	bcd1,f
			BTFSS	STATUS,Z
			GOTO	DisplayTT_03
			MOVF	bcd2,f
			BTFSS	STATUS,Z
			GOTO	DisplayTT_02
			GOTO	DisplayTT_01
DisplayTT_03:
			MOVF	bcd1,w
			CALL	DisplayHexValue
DisplayTT_02:
			MOVF	bcd2,w
			CALL	DisplayHexValue
DisplayTT_01:
			MOVF	bcd3,w
			GOTO	DisplayHexValue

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
			BCF	RAMportB,_RedLED		; 1
			GOTO	UpdatePortB		; 8

;--------------------------------------------------------------------
; Timing: 11 commands
RedLEDoff:
			BSF	RAMportB,_RedLED		; 1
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
			GOTO	$+1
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
#if 0
; for EEPROM
			BCF	RAMportA,_EE_SCL
			BCF	RAMportA,_EE_SDA
#endif
; for DTMF decoder
			BCF	RAMportA,_DTMF_ACK
			CALL	UpdatePortA
			CALL	UpdatePortB

			CLRF	PacketNumberR
			CLRF	PacketNumberW
			GOTO	SetInitState

#if 0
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

#endif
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
#if 0
; read EEPROM
			CALL	ReadEE_AllData
#endif
			RETURN

;--------------------------------------------------------------------
ID_String:
#if 0
			RETLW	'P'
			RETLW	'B'
			RETLW	'X'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'C'
			RETLW	'E'
			RETLW	'L'
			RETLW	'L'
#endif
			RETLW	' '
			RETLW	'G'
			RETLW	'A'
			RETLW	'T'
			RETLW	'E'
			RETLW	'W'
			RETLW	'A'
			RETLW	'Y'
			RETLW	' '
			RETLW	'v'
			RETLW	VERSION_STRING0
			RETLW	'.'
			RETLW	VERSION_STRING1
			RETLW	VERSION_STRING2
			RETLW	VERSION_STRING3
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

