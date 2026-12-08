; Date: 22-Oct-2002 Rev. A
; <PBX2C35M Project>
;--------- Project 'PBX to N5110 gateway interface' ---------
; EEPROM 24LC02 included on-board
; MT3270BE as a DTMF decoder
; Status: somewhat operational

; Schematics: PBX2N5PM(with modifications)

; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK D'9216000'

; PIC16F628 (test version) of PIC16C622A (final version)
#define PIC16F628	1
#define DEBUG	0
#define NOT_IMPLEMENTED	1

; behave as if ME functions ok (dialling etc.)
#define	NO_ME	0	; true if testing w/o ME

#define DTMF_TEST	0

#define VERSION_STRING0	'1'
#define VERSION_STRING1	'0'
#define VERSION_STRING2	'0'
#define VERSION_STRING3	's'

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

			TITLE	"Project"
#if PIC16F628
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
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
; StartupLED_Flash
			CALL	RedLEDon
			CALL	DelayLED
			CALL	RedLEDoff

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
; Place phone data into ME_ReadBuffer
; out: zero flag is set if error (buffer is empty or overflow)
GetPhoneResponse:
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
			CLRF	PhoneDataCounter
GetPhoneResponse01:
			CALL	GetByteFromME
			BTFSC	STATUS,Z
			GOTO	GetPhoneResponse02	; timeout
; current byte received OK
			MOVWF	INDF
			INCF	FSR,f
			INCF	PhoneDataCounter,f
; check for overflow
			MOVLW	ME_ReadBuffer+_ME_ReadBufferLength+1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	GetPhoneResponse01
; overflow condition
			CLRF	INDF
			GOTO	ReturnZero
GetPhoneResponse02:
; zero-terminate buffer
			CLRF	INDF
; check for empty-buffer condition
			MOVLW	ME_ReadBuffer
			SUBWF	FSR,w
			BTFSC	STATUS,Z
			GOTO	ReturnZero	; empty buffer
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Print phone data to terminal
PrintReadBuffer:
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
PrintReadBuffer01:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	PrintReadBuffer02	; finish
; print current byte
			CALL	T_SendChar
			INCF	FSR,f
; check for overflow
			MOVLW	ME_ReadBuffer+_ME_ReadBufferLength+1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	PrintReadBuffer01
; overflow condition
PrintReadBuffer02:
			RETURN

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
			BCF	STATUS,Z
			RETLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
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
			CALL	ReadEE_AllData
			CALL	CheckProviderID
			CALL	RedLEDoff
			CALL	ClearNumberBuffer
			CALL	SetLED_OffTimeout
			CALL	ClearElapsedTime
			BCF	Flag,_FlashLED
			BCF	Flag,_DTMF_Dial
; change state
			MOVLW	_WaitingForPBXup
			GOTO	SetState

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
; check ME reponse to AT command
			CALL	QueryME_AT
			BTFSC	STATUS,Z		; success
			GOTO	WaitingForPBXup00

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

		BTFSS	LogFlag,_DirectDial
		BSF	Flag,_CheckFor8
		BTFSC	LogFlag,_DirectDial
		BCF	Flag,_CheckFor8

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
	NOP	;	CALL	SoftwareResetME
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
			MOVLW	0x0C		; '#'
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	GotTone01c
; '#' pressed
		MOVLW	(1<<_UseTermination)|(1<<_TermCode)
		ANDWF	LogFlag,w
		SUBLW	(1<<_UseTermination)|(1<<_TermCode)
		BTFSC	STATUS,Z
		GOTO	NumberTimeout ; finish dialling immediately
GotTone01c:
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
			MOVLW	_GotLowerLevel
			CALL	SetState
			GOTO	NotFirstDigit
GotToneRet:
			RETURN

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
			CALL	ReleaseCall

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
;;			GOTO	NotFirstDigit
; this is the first digit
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

		BTFSC	LogFlag,_DirectDial
		GOTO 	GotLowerLevel01c
			BTFSS	LogFlag,_ProviderRestricted
			GOTO	GotLowerLevel01c	; do not check
			CALL	CheckNumberValidity	; 38
			BTFSS	STATUS,Z
			GOTO	GotLowerLevelBsy	; wrong number
; number verified OK
GotLowerLevel01c:
		MOVLW	_NumberBufferLength+1
		BTFSC	LogFlag,_DirectDial
		ADDLW	-D'3'			; Provider code length
			SUBWF	DigitsCounter,w
			BTFSS	STATUS,C
			GOTO	GotLowerLevelRet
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
; check if number consists of 10 or 7 digits exactly
			MOVLW	_NumberBufferLength
		BTFSC	LogFlag,_DirectDial
		ADDLW	-D'3'			; Provider code length
			SUBWF	DigitsCounter,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedBsy	; error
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

			CALL	CreateCall
			BTFSC	STATUS,Z
			GOTO	DialCellNumber02
; error while dialling
			GOTO	ReturnOne
DialCellNumber02:
			GOTO	ReturnZero

;--------------------------------------------------------------------
; Prepare string to dial
; in: [NumberBuffer], [DiallingPrefix]
; out: [DialNumberBuffer] - zero-terminated string to dial
PrepareNumberToCall:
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
			CALL	ReleaseCall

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
			CALL	ReleaseCall
#if 0
;			CALL	ReleaseCall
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
	CALL	ReleaseCall
	GOTO	Skip004
; number of consecutive short time calls exceeded specified value
Skip003a:
	CALL	ReleaseCall	; SoftwareResetME
	GOTO	Skip003b
Skip003:
	CALL	ReleaseCall
Skip003b:
; talk time >= 1 min
	BSF	STATUS,RP0
	CLRF	ShortTimeCallCounter
	BCF	STATUS,RP0
Skip004:
#endif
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
_WaitForLineFreeTimeout		EQU	D'500'		; was D'5000'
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
; out: zero flag is set if success
CreateCall:
; 'ATD' n1 n2 n3 n4 n5 n6.. <CR>
			MOVLW	HIGH	DataSet02
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet02
			MOVWF	DataSetAddrL
			MOVLW	_DataSet02Length
			MOVWF	DataSetLength

			CALL	SendDataSet
			BTFSC	STATUS,Z
			GOTO	CreateCallErr

; in: [DialNumberBuffer] - number to dial (zero-terminated string)
;SendCommand02:
; Send command sequence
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
			CALL	P_SendSerial

		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CreateCallErr

			INCF	FSR,f
			MOVLW	DialNumberBufferEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	SCMD02_02
; end of number not found in buffer area
			MOVLW	_NumberArgError
			GOTO	CriticalError
SCMD02_03:
; send ';' to specify voice call (not data call) to avoid getting 'NO CARRIER'
			MOVLW	';'
			CALL	P_SendSerial
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CreateCallErr

; send finishing CR
			MOVLW	CR
			CALL	P_SendSerial
		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	CreateCallErr
; check response
			CALL	GetPhoneResponse
			BTFSC	STATUS,Z
			GOTO	CreateCallErr

;			CALL	PrintReadBuffer

			MOVLW	HIGH	DataSet01R
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01R
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01R_Length
			MOVWF	DataSetLength
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
			GOTO	CreateCallErr
			GOTO	ReturnZero
CreateCallErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Release a Call Command
; out: zero flag is set if success
ReleaseCall:
; 'AT+CHUP<CR>'
			MOVLW	HIGH	DataSet03
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet03
			MOVWF	DataSetAddrL
			MOVLW	_DataSet03Length
			MOVWF	DataSetLength

			CALL	SendDataSet
			BTFSC	STATUS,Z
			GOTO	ReleaseCallErr

; check response
			CALL	GetPhoneResponse
			BTFSC	STATUS,Z
			GOTO	ReleaseCallErr

;		CALL	PrintReadBuffer

			MOVLW	HIGH	DataSet01R
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01R
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01R_Length
			MOVWF	DataSetLength
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
			GOTO	ReleaseCallErr
			GOTO	ReturnZero
ReleaseCallErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Query ME status
; out: zero flag is set if ME is READY
QueryME_Status:
#if NO_ME
	GOTO	ReturnZero
#endif
; Send "AT+CPAS" command
; "AT+CPAS"
			MOVLW	HIGH	DataSet04
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet04
			MOVWF	DataSetAddrL
			MOVLW	_DataSet04Length
			MOVWF	DataSetLength

			CALL	SendDataSet
			BTFSC	STATUS,Z
			GOTO	QueryME_StatusErr
; check response
			CALL	GetPhoneResponse
			BTFSC	STATUS,Z
			GOTO	QueryME_StatusErr

;			CALL	PrintReadBuffer

			MOVLW	HIGH	DataSet04R
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet04R
			MOVWF	DataSetAddrL
			MOVLW	_DataSet04R_Length
			MOVWF	DataSetLength
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
			GOTO	QueryME_StatusErr
			GOTO	ReturnZero
QueryME_StatusErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Query ME status (Response to AT command - should be "OK" response)
; out: zero flag is set if ME is responding (with "OK")
QueryME_AT:
#if NO_ME
	GOTO	ReturnZero
#endif
; Send "AT" command
; "AT"
			MOVLW	HIGH	DataSet01
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01Length
			MOVWF	DataSetLength

			CALL	SendDataSet
			BTFSC	STATUS,Z
			GOTO	QueryME_AT_Err
; check response
			CALL	GetPhoneResponse
			BTFSC	STATUS,Z
			GOTO	QueryME_AT_Err

;			CALL	PrintReadBuffer

			MOVLW	HIGH	DataSet01R
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01R
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01R_Length
			MOVWF	DataSetLength
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
			GOTO	QueryME_AT_Err
			GOTO	ReturnZero
QueryME_AT_Err:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; in: (FSR)-zero-terminated data
; out: Z=1 if data is the same (compare successful)
VerifyDataSet:
			CLRF	ByteCounter	; pointer
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
VerifyDataSet01:
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	VerifyDataSet1False	; end of data

			MOVF	ByteCounter,w
			CALL	GetDataByte
			MOVWF	DataTemp

; compare with current byte from program memory array
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	VerifyDataSet1False
; compare OK
			INCF	FSR,f
			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	VerifyDataSet01
; all data verified OK
			GOTO	VerifyDataSet1Ok
VerifyDataSet01x:
			INCF	ByteCounter,f
			GOTO	VerifyDataSet01
; Result is always OK
VerifyDataSet1Ok:
			GOTO	ReturnZero
VerifyDataSet1False:
			GOTO	ReturnOne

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
; out: Z=1 if there's an error during sending data
SendDataSet:
			CLRF	ByteCounter	; pointer
SendDataSet01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	P_SendSerial

		CALL	GetByteFromME
		BTFSC	STATUS,Z
		GOTO	SendDataSetError

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	SendDataSet01
			GOTO	ReturnOne
SendDataSetError:
			GOTO	ReturnZero

;--------------------------------------------------------------------
#if CLOCK==D'9216000'
; 23040 commands
#else
	ERROR	"Different Clock Speed"
#endif
;Delay10ms:
;			MOVLW	
;			RETURN
Delay_10ms:
			MOVLW	D'1'
			MOVWF	DelayTemp2
			movlw	D'10'
			movwf	DelayTemp3
			GOTO	Delay100ms02

;--------------------------------------------------------------------
; send serial data to the phone
P_SendSerial:
#if NO_ME
	CALL	T_SendChar
#endif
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
;_Timeout		EQU	0x3020	; 50ms (appx) phone timeout
;_TimeoutG		EQU	0x00
_Timeout		EQU	0x3020*2	; 100ms ?
_TimeoutG		EQU	0x00	;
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
; get character from serial port
; RX1 pin on PORTB
; Do not make a CALL to here
;GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
GetChar_:
			BSF	Flag,_Parity
			CLRF	RX_TempChar
			CALL	RS232_DelayS
; check RX line
			BTFSS	PORTB,_RX1	;^
			GOTO	RX_Error_
			CALL	RS232_Delay2Rs
; Get 8 bits
; 0
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,0
			CALL	RS232_Delay2Rs
; 1
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,1
			CALL	RS232_Delay2Rs
; 2
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,2
			CALL	RS232_Delay2Rs
; 3
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,3
			CALL	RS232_Delay2Rs
; 4
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,4
			CALL	RS232_Delay2Rs
; 5
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,5
			CALL	RS232_Delay2Rs
; 6
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,6
			CALL	RS232_Delay2Rs
; 7
			BTFSS	PORTB,_RX1	;^
			BSF	RX_TempChar,7
			CALL	RS232_Delay2Rs

#if 0
; for parity bit
			BTFSS	PORTB,_RX1	;^
			BCF	Flag,_Parity
			CALL	RS232_Delay2Rs
#endif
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
;;			BTFSS	STATUS,Z
;;			GOTO	RX_Error_
; do nothing
			GOTO	GetCharRet_
RX_Error_:
			CLRF	RX_TempChar
GetCharRet_:
			MOVF	RX_TempChar,w
			GOTO	GetChar_Ret	; RETURN

;--------------------------------------------------------------------
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_DelayS:	; 54 commands here (incl. CALL)
;#if !DEBUG
; half period == 60 commands
			MOVLW	.4
			MOVWF	temp
RS232_Delay01s:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01s	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2Rs:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
RS232_Delay2s:
; delay full period of required frequency
; for 9.216MHz resonator and 19200 bits/sec
; 1 command=.434027778 mks
; Period T= 120 commands
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 120 commands ; 110 here (including CALL)
			MOVLW	.10
			MOVWF	temp
RS232_Delay2s_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2s_01	;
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
#if 0
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	TX_Out_
#endif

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
			GOTO	RS232_Delay2s
TX_OUT01_:		
			BSF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2s

;--------------------------------------------------------------------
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

			CLRF	PacketNumberR
			CLRF	PacketNumberW
			GOTO	SetInitState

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
			GOTO	ReturnOne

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
			RETLW	'A'
			RETLW	'T'
			RETLW	CR
_DataSet01Length	EQU	$-DataSet01

DataSet01R:
			RETLW	CR
			RETLW	LF
			RETLW	'O'
			RETLW	'K'
			RETLW	CR
			RETLW	LF
_DataSet01R_Length	EQU	$-DataSet01R
;--------------------------------------------------------------------
DataSet02:
			RETLW	'A'
			RETLW	'T'
			RETLW	'D'
_DataSet02Length	EQU	$-DataSet02

;--------------------------------------------------------------------
DataSet03:
			RETLW	'A'
			RETLW	'T'
			RETLW	'+'
			RETLW	'C'
			RETLW	'H'
			RETLW	'U'
			RETLW	'P'
			RETLW	CR
_DataSet03Length	EQU	$-DataSet03

;--------------------------------------------------------------------
DataSet04:
			RETLW	'A'
			RETLW	'T'
			RETLW	'+'
			RETLW	'C'
			RETLW	'P'
			RETLW	'A'
			RETLW	'S'
			RETLW	CR
_DataSet04Length	EQU	$-DataSet04

;--------------------------------------------------------------------
DataSet04R:
			RETLW	CR
			RETLW	LF
			RETLW	'+'
			RETLW	'C'
			RETLW	'P'
			RETLW	'A'
			RETLW	'S'
			RETLW	':'
			RETLW	' '
			RETLW	'0'	; if Ready
			RETLW	CR
			RETLW	LF
			RETLW	CR
			RETLW	LF
			RETLW	'O'
			RETLW	'K'
			RETLW	CR
			RETLW	LF
_DataSet04R_Length	EQU	$-DataSet04R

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
			GOTO	ReadEE_AllData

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
#endif
			RETLW	LF
_ID_StringLength	EQU	$-ID_String

CriticalErrorMsg:
			RETLW	CR
#if 0
			RETLW	LF
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	':'
			RETLW	' '
#endif
_CriticalErrorMsgLength	EQU	$-CriticalErrorMsg

			END

