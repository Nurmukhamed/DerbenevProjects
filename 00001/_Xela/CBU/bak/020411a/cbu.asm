; Date: 11-Apr-2002 Rev. A
; <CBU Project>
; Status: in progress

; Schematics: 2002-0408

; F=4MHz 
; 1 command=1• mks
#define CLOCK D'4000000'
#define DEBUG	0
 
; for serial communications
; 0 for HIN202
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

#define	VERSION_STRING0 '1'
#define	VERSION_STRING1 '0'
#define	VERSION_STRING2 '0'
#define	VERSION_STRING3 'i'

#define PARITY	0

#define	TERM_DEBUG	0
			TITLE	"Project"
			LIST P=16F873
#include <p16F873.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

			ORG	0x0004
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
ss001:
	CALL	V60_On
	CALL	EnableRingBackTone
	CALL	VoiceConnectOff
aaa:
	goto	aaa

	CALL	ToneDetect
	BCF	Flag,_ToneGen
	BTFSS	STATUS,Z
	BSF	Flag,_ToneGen
	BTFSS	Flag,_ToneGen
	CALL	RedLEDon
	BTFSC	Flag,_ToneGen
	CALL	RedLEDoff
	GOTO	ss001

	CALL	SetDI_WaitDTMF_Tone
#endif

			CALL	CheckTerminalActivity
			BTFSC	STATUS,Z
			CALL	TerminalMenu	; data on PC serial port detected

			CALL	StartupLED_Flash
			CALL	ReadNVRAM
			CALL	CheckEE_Data
			CALL	RedLEDon

;--------------------------------------------------------------------
; set initial state
			CALL	SetInitState1
			CALL	SetInitState2
			BSF	Flag,_T1_LED
;--------------------------------------------------------------------
Begin:
			CLRWDT
			CALL	Thread1
			CALL	Thread2
#if TERM_DEBUG
;	CALL	SendDebugInfoAll
#endif
			GOTO	Begin

;--------------------------------------------------------------------
DelayNN20:		GOTO	$+1
DelayNN18:		GOTO	$+1
DelayNN16:		GOTO	$+1
DelayNN14:		GOTO	$+1
DelayNN12:		GOTO	$+1
DelayNN10:		GOTO	$+1
DelayNN08:		GOTO	$+1
DelayNN06:		GOTO	$+1
DelayNN04:		RETURN

#if 1
;--------------------------------------------------------------------
SendDebugInfoAll:
			MOVLW	'U'
			CALL	T_SendChar
			MOVF	State1,w
			CALL	T_SendChar
			MOVF	State2,w
			GOTO	T_SendChar
#endif

;--------------------------------------------------------------------
CheckEE_Data:
; error if provider number is not set
			BSF	STATUS,RP0
			MOVF	EE_Buffer+DialoutBuffer,f
			BCF	STATUS,RP0
			BTFSS	STATUS,Z
			GOTO	CheckEE_Data01
; 
			MOVLW	_ProviderNumIsNotSet
			GOTO	CriticalError
CheckEE_Data01:
			RETURN

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
Thread1:
			MOVLW	_NumberOfStates1
			SUBWF	State1,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError1		; C=0 if (-)
			MOVF	State1,w
			MOVWF	Offset

			MOVLW	LOW Thread1_Table		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Thread1_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Thread1_Table:
_T1_Init		EQU	0x00
			GOTO	T1_InitState		;
_T1_WaitingForPBXup	EQU	0x01
			GOTO	T1_WaitingForPBXup	;
_T1_WaitingForPBXnumber	EQU	0x02
			GOTO	T1_WaitingForPBXnumber	;
_T1_ProcessNumber	EQU	0x03
			GOTO	T1_ProcessNumber	;
_T1_CallProgressTone	EQU	0x04
			GOTO	T1_CallProgressTone	;
_T1_Talk		EQU	0x05
			GOTO	T1_TalkState	;
_T1_BusyTone		EQU	0x06
			GOTO	T1_BusyTone	;
Thread1_Table_End	EQU	$
_NumberOfStates1	EQU	Thread1_Table_End-Thread1_Table
BranchError1:
; System error
			MOVLW	_BranchError1	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
StripOff:
#if 1
; check if the dialled number contains "810"
			MOVLW	DialinNumberBuffer
			MOVWF	FSR
			MOVLW	0x08
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	StripOff01
			INCF	FSR,f
			MOVLW	0x01
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	StripOff01
			INCF	FSR,f
			MOVLW	0x0A
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	StripOff01
; number contains "810", replace it by prefix+number
			CLRF	TempCount
Copy01:
; get source
			MOVLW	EE_Buffer+Prefix
			ADDWF	TempCount,w
			MOVWF	FSR
			MOVF	INDF,w		; got src
			MOVWF	Offset
			BTFSC	STATUS,Z
			GOTO	Copy01_Fin
; save to destination (TempBuffer)
			MOVLW	TempBuffer
			ADDWF	TempCount,w
			MOVWF	FSR
		MOVWF	TempFSR
			MOVF	Offset,w
			MOVWF	INDF		; saved to dst
			INCF	TempCount,f
			GOTO	Copy01
; finished copying prefix
Copy01_Fin:
; Copy number to temp area
			CLRF	TempCount
Copy02:
; get source
			MOVLW	DialinNumberBuffer+3	; skip "810"
			ADDWF	TempCount,w
			MOVWF	FSR
			MOVF	INDF,w		; got src
			MOVWF	Offset
			BTFSC	STATUS,Z
			GOTO	Copy02_Fin
; save to destination (TempBuffer)
			INCF	TempFSR,w	; got position in TempBuffer
			ADDWF	TempCount,w
			MOVWF	FSR
			MOVF	Offset,w
			MOVWF	INDF		; saved to dst
			INCF	TempCount,f
			GOTO	Copy02
Copy02_Fin:
; zero-terminate number
			INCF	TempFSR,w	; got position in TempBuffer
			ADDWF	TempCount,w
			MOVWF	FSR
			CLRF	INDF
; copy TempBuffer to DialinNumberBuffer
			CLRF	TempCount
Copy03:
; get source
			MOVLW	TempBuffer
			ADDWF	TempCount,w
			MOVWF	FSR
			MOVF	INDF,w		; got src
			MOVWF	Offset
; save to destination (TempBuffer)
			MOVLW	DialinNumberBuffer
			ADDWF	TempCount,w
			MOVWF	FSR
			MOVF	Offset,w
			MOVWF	INDF		; saved to dst
			BTFSC	STATUS,Z
			GOTO	Copy03_Fin
			INCF	TempCount,f
			GOTO	Copy03
Copy03_Fin:
			GOTO	StripOffRet

; number does not contain "810"
StripOff01:
StripOffRet:
#endif
			RETURN

;--------------------------------------------------------------------
SetInitState1:
			CALL	VoiceConnectOff
			CALL	OH_Off

			MOVLW	_T1_Init
			GOTO	SetState1

;--------------------------------------------------------------------
T1_InitState:
			CALL	GetV60_State
			CALL	DisableTone
			BTFSC	STATUS,Z
			GOTO	T1_InitState01
; 60v 
			BCF	Flag,_EnableDialLastDigit
			CALL	SetPBXupTimeout
			MOVLW	_T1_WaitingForPBXup
			CALL	SetState1
			GOTO	T1_InitStateRet
; if no source 60V on PBX then wait till Thread2 turns it on
T1_InitState01:

T1_InitStateRet:
			RETURN

;--------------------------------------------------------------------
T1_WaitingForPBXup:
;
			CALL	GetPBX_PortStatus
			BTFSS	STATUS,Z		; 1
			GOTO	T1_WaitingForPBXup00a	; high voltage
; low voltage
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	T1_WaitingForPBXup02
; timeout
; change state
			GOTO	T1_WaitingForPBXup00
T1_WaitingForPBXup00a:
;;			CALL	PBX_HUP
			CALL	ClearElapsedTime
			GOTO	T1_WaitingForPBXup02	; high voltage
;
T1_WaitingForPBXup00:
; low voltage
			BTFSC	Flag,_T1_LED
			CALL	RedLEDoff
;;			BSF	Flag,_ToneGen

			BTFSS	Flags2,_LineIsOk
			GOTO	T1_WaitingForPBXup01
; Outgoing line is ok, start T2 process
			MOVLW	_T2_WaitStart
			SUBWF	State2,w
			BTFSS	STATUS,Z
			GOTO	T1_WaitingForPBXup01	; 
			MOVLW	_T2_OH
			CALL	SetState2
; change state
			CALL	EnableDialTone
			CALL	SetWaitForPBXnumberTimeout
			CALL	ClearElapsedTime
			MOVLW	_T1_WaitingForPBXnumber
			CALL	SetState1
			GOTO	T1_WaitingForPBXupRet
; outgoing line is not ready
T1_WaitingForPBXup01:
			CALL	SetT1_BusyToneState
			GOTO	T1_WaitingForPBXupRet
T1_WaitingForPBXup02:
; flash LED - begin
			BTFSC	Flag,_FlashLED
			GOTO	T1_WaitingForPBXup03
; 
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	T1_WaitingForPBXup04
; if timeout
			CALL	SetLED_OnTimeout
			CALL	ClearElapsedTime
			BSF	Flag,_FlashLED
			BTFSC	Flag,_T1_LED
			CALL	RedLEDon
			GOTO	T1_WaitingForPBXup04
T1_WaitingForPBXup03:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	T1_WaitingForPBXup04

			CALL	SetLED_OffTimeout
			CALL	ClearElapsedTime
			BCF	Flag,_FlashLED
			BTFSC	Flag,_T1_LED
			CALL	RedLEDoff
			GOTO	T1_WaitingForPBXup04
T1_WaitingForPBXup04:
; flash LED - end

T1_WaitingForPBXupRet:
			RETURN

;--------------------------------------------------------------------
T1_WaitingForPBXnumber:
#if 1
			BTFSC	PORTA,_DTMF_DET_Est
			GOTO	T1_WaitingForPBXnumber01	; tone detected

			GOTO	T1_WaitingForPBXnumber02
; DTMF tone detected
T1_WaitingForPBXnumber01:
	CALL	DI_GotDTMF_Tone		; $$$
			CALL	ClearElapsedTime
;			CALL	SetDigitTimeout
			CLRF	DialinDigitsCounter

			CALL	DisableTone
; change state
			MOVLW	_T1_ProcessNumber
			CALL	SetState1
			GOTO	T1_WaitingForPBXnumberRet
T1_WaitingForPBXnumber02:
#if 0	; do not check timeout
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	T1_WaitingForPBXnumber03
; timeout
			CALL	SetT1_BusyToneState
			GOTO	T1_WaitingForPBXnumberRet
T1_WaitingForPBXnumber03:
#endif
			CALL	PBX_HUP_Check
			GOTO	T1_WaitingForPBXnumberRet
T1_WaitingForPBXnumberRet:
#endif
			RETURN

;--------------------------------------------------------------------
T1_ProcessNumber:
; process incoming (from PBX) DTMF digits
			CALL	GetDTMFfromPBX
			MOVLW	_DI_GotDigit
			SUBWF	StateDI,w
			BTFSS	STATUS,Z
			GOTO	T1_ProcessNumber01
; got DTMF digit
; and place it to DialinNumberBuffer
; check for possible buffer overflow condition
			MOVLW	_DialinNumberBufferLength
			SUBWF	DialinDigitsCounter,w
			BTFSS	STATUS,C
			GOTO	T1_ProcessNumber00
; overflow condition
; $$$ insert code here
#if TERM_DEBUG
	MOVLW	'o'
	CALL	T_SendChar
#endif
;			GOTO	T1_ProcessNumber02
			CALL	SetT1_BusyToneState
			GOTO	T1_ProcessNumberRet
T1_ProcessNumber00:
			MOVLW	DialinNumberBuffer
			MOVWF	FSR
			MOVF	DialinDigitsCounter,w
			ADDWF	FSR,f
			MOVF	CurrentDigit,w
			MOVWF	INDF
; zero-terminate
  INCF	FSR,f
  CLRF	INDF
  DECF	FSR,f
			INCF	DialinDigitsCounter,f

#if 1
	MOVF	CurrentDigit,w
	CALL	T_SendChar
#endif
			CALL	SetDI_WaitDTMF_Tone
			GOTO	T1_ProcessNumber02
T1_ProcessNumber01:
; check if PBX terminates connection
			MOVLW	_DI_HUP
			SUBWF	StateDI,w
			BTFSS	STATUS,Z
			GOTO	T1_ProcessNumber02
; high voltage
#if TERM_DEBUG
	MOVLW	'h'
	CALL	T_SendChar
#endif
; set the line free ang go to initial state
			CALL	PBX_HUP
			GOTO	T1_ProcessNumberRet
T1_ProcessNumber02:
; check if PBX timeout
			MOVLW	_DI_NumberTimeout
			SUBWF	StateDI,w
			BTFSS	STATUS,Z
			GOTO	T1_ProcessNumber03
; check if have something in DialinBuffer
			MOVLW	_MinumumDialinNumberOfChars
			SUBWF	DialinDigitsCounter,w
			BTFSC	STATUS,C
			GOTO	T1_ProcessNumber03a
; number of chars in number is less than required
			CALL	SetT1_BusyToneState

;			MOVLW	_DI_NumberIsTooShort
;			CALL	SoftError
			GOTO	T1_ProcessNumberRet
; we have required number of chars
T1_ProcessNumber03a:
; to be completed $$$
	CALL	EnableRingBackTone
		CALL	StripOff
; enable dialling of last digit
			BSF	Flag,_EnableDialLastDigit

			CALL	SetCallProgressToneTimeout
			MOVLW	_T1_CallProgressTone
			CALL	SetState1
			GOTO	T1_ProcessNumberRet
T1_ProcessNumber03:
; check if error
			MOVLW	_DI_Error
			SUBWF	StateDI,w
			BTFSS	STATUS,Z
			GOTO	T1_ProcessNumber04
; check if it's the first DTMF digit
			MOVF	DialinDigitsCounter,f
			BTFSS	STATUS,Z
			GOTO	T1_ProcessNumber04a
; return to previous state
			CALL	EnableDialTone
			MOVLW	_T1_WaitingForPBXnumber
			CALL	SetState1
			GOTO	T1_ProcessNumberRet
; if error is not in the first DTMF digit
; change state
T1_ProcessNumber04a:
			CALL	SetT1_BusyToneState
			GOTO	T1_ProcessNumberRet
T1_ProcessNumber04:

T1_ProcessNumberRet:
			RETURN

;--------------------------------------------------------------------
EnableDialTone:
			BSF	RAMportB,_ToneType
			CALL	UpdatePortB
			BCF	RAMportA,_ToneEN
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EnableRingBackTone:
			BCF	RAMportB,_ToneType
			CALL	UpdatePortB
			BSF	RAMportA,_ToneEN
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DisableTone:
			BCF	RAMportB,_ToneType
			CALL	UpdatePortB
			BCF	RAMportA,_ToneEN
			GOTO	UpdatePortA

;--------------------------------------------------------------------
EnableBusyTone:
			BSF	RAMportB,_ToneType
			CALL	UpdatePortB
			BSF	RAMportA,_ToneEN
			GOTO	UpdatePortA

;--------------------------------------------------------------------
T1_CallProgressTone:
			CALL	GetPBX_PortStatus	; 10
			BTFSS	STATUS,Z		; 1
			GOTO	T1_CallProgressToneHUP	; 1  High voltage detected

; check if T2_Talk
			MOVLW	_T2_TalkState
			SUBWF	State2,w
			BTFSS	STATUS,Z
			GOTO	T1_CallProgressTone05
; change state
;			BCF	Flag,_ToneGen
;			BCF	RAMportB,_Tone2PBX
;			CALL	UpdatePortB
			CALL	DisableTone
			CALL	VoiceConnectOn
	CALL	SetTimeToHUP_Timeout
	CALL	ClearElapsedTime
			MOVLW	_T1_Talk
			CALL	SetState1
			GOTO	T1_CallProgressTone07
T1_CallProgressTone05:
			MOVLW	_T2_CallbackError
			SUBWF	State2,w
			BTFSS	STATUS,Z
			GOTO	T1_CallProgressTone06
; change state
;	MOVLW	'*'
;	CALL	T_SendChar
			CALL	SetT1_BusyToneState
			GOTO	T1_CallProgressTone07
T1_CallProgressTone06:
T1_CallProgressTone07:
			GOTO	T1_CallProgressToneRet
T1_CallProgressToneHUP:
			CALL	PBX_HUP
			GOTO	T1_CallProgressToneRet
T1_CallProgressToneRet:
			RETURN
;--------------------------------------------------------------------
T1_TalkState:
; check for possible hang-up from PBX
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	T1_TalkState01
; high voltage
; this should last for at least some time to be recognized
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	T1_TalkState02
; timeout
			CALL	PBX_HUP
T1_TalkState02:
			GOTO	T1_TalkStateRet
T1_TalkState01:
			CALL	ClearElapsedTime
T1_TalkStateRet:
			RETURN
;--------------------------------------------------------------------
SetT1_BusyToneState:
;	MOVLW	'*'
;	CALL	T_SendChar
			CALL	EnableBusyTone
			MOVLW	_T1_BusyTone
			CALL	SetState1
			RETURN

;--------------------------------------------------------------------
T1_BusyTone:
			CALL	PBX_HUP_Check
			RETURN

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if tone is not detected
ToneDetect:
;			BCF	Flag,_ToneDetect
			CALL	SetWaitToneTimeout
; get current signal level
			CALL	GetLineSignal	; returns 0x00 or 0x01
			MOVWF	PrevSignalLevel
; wait for signal transition
ToneDetect01:
			CALL	GetLineSignal
			MOVWF	CurrentSignalLevel
			XORWF	PrevSignalLevel,w
			BTFSS	STATUS,Z
			GOTO	ToneDetectNE01

			CALL	IncElapsedTime	; 9
			CALL	TimeoutCheck	; 25
			BTFSS	STATUS,Z
			GOTO	ToneDetect01
; if timeout
			GOTO	ToneDetectFalse
; got transition
ToneDetectNE01:
			CALL	ClearElapsedTime
			CLRF	SignalTransitionCounter
			CALL	SetToneDet19ms_Interval	;
; calculate number of transitions during  specified (19ms) interval
; get current signal level
ToneDetect02:
			CALL	GetLineSignal	; 9	; returns 0x00 or 0x01
			MOVWF	PrevSignalLevel	; 1
; wait for signal transition
ToneDetect03:
			CALL	GetLineSignal	; 9
			MOVWF	CurrentSignalLevel	; 1
			XORWF	PrevSignalLevel,w	; 1
			BTFSS	STATUS,Z		; 1
			GOTO	ToneDetectNE02		; 1/2

			CALL	IncElapsedTime	; 9
			CALL	TimeoutCheck	; 25
			BTFSS	STATUS,Z	; 1
			GOTO	ToneDetect03	; 2
; if timeout
; check frequency counter ranges (7*2..10*2 is valid) for 375..512Hz
			MOVLW	D'14'
			SUBWF	SignalTransitionCounter,w
			BTFSS	STATUS,C
			GOTO	ToneDetectFalse
			MOVLW	D'20'
			SUBWF	SignalTransitionCounter,w
			BTFSC	STATUS,C
			GOTO	ToneDetectFalse
			GOTO	ToneDetectTrue
; got transition
ToneDetectNE02:
			INCF	SignalTransitionCounter,f
			MOVLW	D'10'*2	; max. value (for 512Hz)
			SUBWF	SignalTransitionCounter,w
			BTFSC	STATUS,C
			GOTO	ToneDetectFalse	; too high freq.
			CALL	DelayNN18
			NOP
			GOTO	ToneDetect02
ToneDetectTrue:
			GOTO	ReturnOne
ToneDetectFalse:
			GOTO	ReturnZero
;--------------------------------------------------------------------
_Tone19msTimeout	EQU	D'19000'/D'50'		;
_Tone19msTimeoutG	EQU	D'0'
SetToneDet19ms_Interval:
			MOVLW	_Tone19msTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Tone19msTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Tone19msTimeout
			MOVWF	TimeoutL
			RETURN

#endif
;--------------------------------------------------------------------
_WaitToneTimeout	EQU	0x1000		;
SetWaitToneTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitToneTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitToneTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
Thread2:
			MOVLW	_NumberOfStates2
			SUBWF	State2,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	Thread2_Error		; C=0 if (-)
			MOVF	State2,w
			MOVWF	Offset

			MOVLW	LOW	Thread2_Table		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Thread2_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Thread2_Table:
_T2_Init		EQU	0x00
			GOTO	T2_InitState		;
_T2_LineCheck		EQU	0x01
			GOTO	T2_LineCheck		;
_T2_WaitStart		EQU	0x02
			GOTO	T2_WaitStart		;
_T2_OH			EQU	0x03
			GOTO	T2_OH			;
_T2_WaitForDialtone	EQU	0x04
			GOTO	T2_WaitForDialtone	;
_T2_DialProviderNumber	EQU	0x05
			GOTO	T2_DialProviderNumber	;
_T2_DialProviderNumberL	EQU	0x06
			GOTO	T2_DialProviderNumberL	;
_T2_WaitForCallConfirmation	EQU	0x07
			GOTO	T2_WaitForCallConfirmation	;
_T2_HUP			EQU	0x08
			GOTO	T2_HUP			;
_T2_HUP_Delay		EQU	0x09
			GOTO	T2_HUP_Delay		;
_T2_WaitForCallBack	EQU	0x0A
			GOTO	T2_WaitForCallBack	;
_T2_OH1			EQU	0x0b
			GOTO	T2_OH1		;
_T2_Delay		EQU	0x0C
			GOTO	T2_Delay	;
_T2_DialSubscriberID	EQU	0x0D
			GOTO	T2_DialSubscriberID	;
_T2_DialDestinationNumber	EQU	0x0E
			GOTO	T2_DialDestinationNumber	;
_T2_TalkState		EQU	0x0F
			GOTO	T2_TalkState	;
_T2_CallbackError	EQU	0x10
			GOTO	T2_CallbackError	;

Thread2_TableEnd	EQU	$
_NumberOfStates2	EQU	Thread2_TableEnd-Thread2_Table
Thread2_Error:		
; System error
			MOVLW	_BranchError2	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState2:
			MOVLW	_T2_Init
			GOTO	SetState2
;--------------------------------------------------------------------
T2_InitState:
			BTFSS	Flag,_T1_LED
			CALL	RedLEDoff

			BCF	Flags2,_LineIsOk
			CALL	OH_Off
			CALL	VoiceConnectOff
			MOVLW	_T2_LineCheck
			CALL	SetState2
			RETURN

;--------------------------------------------------------------------
T2_LineCheck:
			CALL	LineMonitor		; 10
			BTFSC	STATUS,Z		; 1
			GOTO	T2_LineCheck01
; High voltage detected
; Activate PBX port voltage
			CALL	V60_On
			BSF	Flags2,_LineIsOk
; change state
			MOVLW	_T2_WaitStart
			CALL	SetState2
			GOTO	T2_LineCheckRet
T2_LineCheck01:
T2_LineCheckRet:
			RETURN
;--------------------------------------------------------------------
T2_WaitStart:
; check if voltage is off on the external line
			CALL	LineMonitor		; 10
			BTFSS	STATUS,Z		; 1
			GOTO	T2_WaitStart01
; low voltage detected
; change state
			MOVLW	_T2_LineCheck
			CALL	SetState2
			CALL	V60_Off
			BCF	Flags2,_LineIsOk
			GOTO	T2_WaitStartRet
T2_WaitStart01:

T2_WaitStartRet:
			RETURN
;--------------------------------------------------------------------
T2_OH:
			CALL	OH_On
			MOVLW	_T2_WaitForDialtone
			CALL	SetState2
			CALL	SetT2_WaitForDialtoneTimeout
			CALL	ClearElapsedTime
			RETURN
;--------------------------------------------------------------------
T2_WaitForDialtone:
; some delay
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	T2_WaitForDialtone01
; if timeout
			CALL	ClearElapsedTime
; init variables of processes
			CALL	DialoutProcessInit
; enable dialout of provider number
			BSF	FlagD,_DialoutStart
			MOVLW	_T2_DialProviderNumber
			CALL	SetState2
			GOTO	T2_WaitForDialtoneRet
T2_WaitForDialtone01:
			
T2_WaitForDialtoneRet:
			RETURN

;--------------------------------------------------------------------
T2_DialProviderNumber:
; process outgoing dialling
			MOVLW	_DO_Provider
			MOVWF	DO_Task
			CALL	DialoutProcess
; check if dialout finished
			BTFSC	FlagD,_DialoutStart
			GOTO	T2_DialProviderNumber01
; check flag
			BTFSS	Flag,_EnableDialLastDigit
			GOTO	T2_DialProviderNumberRet
; change state
			CALL	DialoutProcessInit
; enable dialout of provider number (last digit)
			BSF	FlagD,_DialoutStart
			MOVLW	_T2_DialProviderNumberL
			CALL	SetState2
			GOTO	T2_DialProviderNumberRet
T2_DialProviderNumber01:
			GOTO	T2_DialProviderNumberRet
T2_DialProviderNumberRet:
			RETURN

;--------------------------------------------------------------------
T2_DialProviderNumberL:
; process outgoing dialling
			MOVLW	_DO_ProviderL
			MOVWF	DO_Task
			CALL	DialoutProcess
; check if dialout finished
			BTFSC	FlagD,_DialoutStart
			GOTO	T2_DialProviderNumber01L
; change state
			CALL	SetCallConfirmationTimeout
			CALL	ClearElapsedTime
		CLRF	TempCounter1
			MOVLW	_T2_WaitForCallConfirmation
			CALL	SetState2
;;			GOTO	T2_DialProviderNumberRetL
T2_DialProviderNumber01L:
;;			GOTO	T2_DialProviderNumberRetL
T2_DialProviderNumberRetL:
			RETURN

;--------------------------------------------------------------------
T2_WaitForCallConfirmation:
		BTFSS	PORTB,_ToneDet
		GOTO	T2_WaitForCallConfirmation00
; tone detected
		INCF	TempCounter1,f
			MOVLW	D'200'
			SUBWF	TempCounter1,w
			BTFSS	STATUS,C
			GOTO	T2_WaitForCallConfirmation00
; tone detected OK
			MOVLW	_T2_HUP
			GOTO	T2_WaitForCallConfirmationNxt1
T2_WaitForCallConfirmation00:
; some delay
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	T2_WaitForCallConfirmation01
; if timeout
T2_WaitForCallConfirmationNxt:
			CALL	ClearElapsedTime
			MOVLW	_T2_CallbackError	;_T2_HUP
T2_WaitForCallConfirmationNxt1:
			CALL	SetState2
;;			GOTO	T2_WaitForCallConfirmationRet
T2_WaitForCallConfirmation01:
			
T2_WaitForCallConfirmationRet:
			RETURN

;--------------------------------------------------------------------
T2_HUP:
			CALL	OH_Off
			CALL	SetT2_HUP_Timeout
			CALL	ClearElapsedTime
			MOVLW	_T2_HUP_Delay
			GOTO	SetState2
;--------------------------------------------------------------------
T2_HUP_Delay:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	T2_HUP_DelayRet
; if timeout
			CLRF	RingPulseCounter
			CALL	SetWaitRingTimeout
			CALL	ClearElapsedTime
			MOVLW	_T2_WaitForCallBack
			CALL	SetState2
T2_HUP_DelayRet:
			RETURN

;--------------------------------------------------------------------
T2_WaitForCallBack:
			CALL	RingCheck
			BTFSS	STATUS,Z
			GOTO	T2_WaitingForCallback01
; no ring detected
NoRingDet:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	T2_WaitingForCallback02
; if timeout
		MOVLW	_T2_CallbackError
		CALL	SetState2
			GOTO	T2_WaitingForCallbackRet
; ring detected
T2_WaitingForCallback01:
			INCF	RingPulseCounter,f
			MOVLW	D'220'
			SUBWF	RingPulseCounter,w
			BTFSS	STATUS,C
			GOTO	T2_WaitingForCallback02
; ring detected OK
			CALL	ClearElapsedTime
			MOVLW	_T2_OH1
			CALL	SetState2
			GOTO	T2_WaitingForCallbackRet
T2_WaitingForCallback02:
T2_WaitingForCallbackRet:
			RETURN

;--------------------------------------------------------------------
PBX_HUP_Check:
; check for possible hang-up from PBX
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	PBX_HUP_Check01
; high voltage
PBX_HUP:		CALL	OH_Off
			CALL	SetInitState1
			CALL	SetInitState2
			GOTO	PBX_HUP_CheckRet
PBX_HUP_Check01:
			CALL	DelayNN20
PBX_HUP_CheckRet:
			RETURN

;--------------------------------------------------------------------
T2_OH1:
			CALL	OH_On
			CALL	ClearElapsedTime
			CALL	Set_T2_OH1_DelayTimeout
			MOVLW	_T2_Delay
			CALL	SetState2
			RETURN
;--------------------------------------------------------------------
T2_Delay:
; some delay
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	T2_Delay01
; if timeout
			CALL	ClearElapsedTime
; init variables of processes
			CALL	DialoutProcessInit
; enable outgoing dialling
			BSF	FlagD,_DialoutStart
			MOVLW	_T2_DialSubscriberID
			CALL	SetState2
			GOTO	T2_DelayRet
T2_Delay01:
			
T2_DelayRet:
			RETURN
;--------------------------------------------------------------------
T2_DialSubscriberID:
; process outgoing dialling
			MOVLW	_DO_Subscriber
			MOVWF	DO_Task
			CALL	DialoutProcess
; check if dialout finished
			BTFSC	FlagD,_DialoutStart
			GOTO	T2_DialSubscriberID01
; change state
; init variables of processes
			CALL	DialoutProcessInit
; enable outgoing dialling
			BSF	FlagD,_DialoutStart
			CALL	SetT2_WaitForDialtoneTimeout
; change state
			MOVLW	_T2_DialDestinationNumber
			CALL	SetState2
			GOTO	T2_DialSubscriberID_Ret
T2_DialSubscriberID01:
T2_DialSubscriberID_Ret:
			RETURN
;--------------------------------------------------------------------
T2_DialDestinationNumber:
; process outgoing dialling
			MOVLW	_DO_UserNumber
			MOVWF	DO_Task
			CALL	DialoutProcess
; check if dialout finished
			BTFSC	FlagD,_DialoutStart
			GOTO	T2_DialDestinationNumber01
; change state
; init variables of processes
			CALL	DialoutProcessInit
; enable outgoing dialling
			BSF	FlagD,_DialoutStart
			CALL	SetT2_WaitForDialtoneTimeout
; change state
			MOVLW	_T2_TalkState
			CALL	SetState2
			GOTO	T2_DialDestinationNumberRet
T2_DialDestinationNumber01:
T2_DialDestinationNumberRet:
			RETURN

;--------------------------------------------------------------------
T2_TalkState:
			RETURN
;--------------------------------------------------------------------
T2_CallbackError:
		CALL	RedLEDon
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
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN


;--------------------------------------------------------------------
SetState1:
			MOVWF	State1
	CALL	SendDebugInfoAll
			RETURN
;--------------------------------------------------------------------
SetState2:
			MOVWF	State2
	CALL	SendDebugInfoAll
			RETURN

;--------------------------------------------------------------------
; Dialout required number
; in: DO_Task (_DO_Provider, _DO_ProviderL, _DO_Subscriber, _DO_UserNumber)
DialoutProcess:
			MOVLW	_NumberOfStatesDO
			SUBWF	StateDO,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchErrorDO		; C=0 if (-)
			MOVF	StateDO,w
			MOVWF	Offset

			MOVLW	LOW Branch_TableDO		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_TableDO
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_TableDO:
; StateDO states:
_DO_WaitStart		EQU	0x00
			GOTO	DO_WaitStart
_DO_DialoutCurrent	EQU	0x01
			GOTO	DO_DialoutCurrent
_DO_DialoutFinished	EQU	0x02
			GOTO	DO_DialoutFinished

BranchTableDO_End	EQU	$
_NumberOfStatesDO	EQU	BranchTableDO_End-Branch_TableDO
BranchErrorDO:		
; System error
			MOVLW	_BranchErrorDO	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
DialoutProcessInit:
			MOVLW	_DO_WaitStart
			MOVWF	StateDO
			RETURN

;--------------------------------------------------------------------
DO_WaitStart:
			BTFSS	FlagD,_DialoutStart
			GOTO	DO_WaitStartRet
; continue
			MOVLW	_DO_DialoutCurrent
			MOVWF	StateDO
			CLRF	OutgoingDigitsCounter
			BCF	FlagD,_DO_DigitInterval
			BCF	FlagD,_DO_PauseInterval
			GOTO	DO_WaitStartRet
DO_WaitStartRet:
			RETURN

;--------------------------------------------------------------------
DO_DialoutCurrent:
			MOVLW	(1<<_DO_DigitInterval)|(1<<_DO_PauseInterval)
			ANDWF	FlagD,w
			BTFSS	STATUS,Z
			GOTO	DO_DialoutCurrent02

; check
		MOVLW	_DO_Subscriber
		SUBWF	DO_Task,w
		BTFSS	STATUS,Z
		GOTO	DO_DialoutCurrent00a
; get current digit from SubscriberID areA
			MOVLW	EE_Buffer+SubscriberID
			GOTO	DO_DialoutCurrent00y
DO_DialoutCurrent00a:
		MOVLW	_DO_Provider
		SUBWF	DO_Task,w
		BTFSS	STATUS,Z
		GOTO	DO_DialoutCurrent00b
; get current digit from DialoutBuffer
			MOVLW	EE_Buffer+DialoutBuffer
			GOTO	DO_DialoutCurrent00y1
DO_DialoutCurrent00b:
		MOVLW	_DO_UserNumber
		SUBWF	DO_Task,w
		BTFSS	STATUS,Z
		GOTO	DO_DialoutCurrent00c
; get current digit from DialoutBuffer
			MOVLW	DialinNumberBuffer
			GOTO	DO_DialoutCurrent00y
DO_DialoutCurrent00c:
		MOVLW	_DO_ProviderL
		SUBWF	DO_Task,w
		BTFSS	STATUS,Z
		GOTO	DO_DialoutCurrent00d
; get current digit from DialoutBuffer
;err			MOVLW	EE_Buffer+DialoutBuffer-2
;err			ADDWF	DialinDigitsCounter,w		;$$$
			MOVF	LastDialledFSR,w
			GOTO	DO_DialoutCurrent00y
DO_DialoutCurrent00d:
		MOVLW	_DO_TaskError
		GOTO	CriticalError
; dial everything except last digit
DO_DialoutCurrent00y1:
			ADDWF	OutgoingDigitsCounter,w
			MOVWF	FSR
		INCF	FSR,f
			MOVF	INDF,w
			BTFSS	STATUS,Z
			GOTO	DO_DialoutCurrent01y
	DECF	FSR,w
	MOVWF	LastDialledFSR	; to dial last digit of Provider Number
			GOTO	DO_DialoutCurrent00x
DO_DialoutCurrent00y:
			ADDWF	OutgoingDigitsCounter,w
			MOVWF	FSR
;	MOVLW	'#'
;	CALL	T_SendChar
;	MOVF	INDF,w
;	CALL	T_SendChar
;	DECF	FSR,f
;	MOVF	INDF,w
;	CALL	T_SendChar
;	INCF	FSR,f
			MOVF	INDF,w
			BTFSS	STATUS,Z
			GOTO	DO_DialoutCurrent01
DO_DialoutCurrent00x:
; got end of number (0x00)
; finished
; reset flag
			BCF	FlagD,_DialoutStart
			MOVLW	_DO_DialoutFinished
			MOVWF	StateDO
			GOTO	DO_DialoutCurrentRet
DO_DialoutCurrent01y:
		DECF	FSR,f
DO_DialoutCurrent01:
;			BCF	FlagD,_DO_PauseInterval
			BSF	FlagD,_DO_DigitInterval
			CALL	SetDO_DigitCounter
			MOVF	INDF,w		; current digit to be dialled out
			CALL	DO_DTMF_GenStart
; get ready for the next digit
			INCF	OutgoingDigitsCounter,f
; insert possible range check here (later)
			GOTO	DO_DialoutCurrentRet
; wait required interval
DO_DialoutCurrent02:
; check if processing Digit interval
			BTFSS	FlagD,_DO_DigitInterval
			GOTO	DO_DialoutCurrent02A
; processing digit interval
			DECF	CounterDO_L,f
			MOVLW	0xFF
			SUBWF	CounterDO_L,w
			BTFSS	STATUS,Z
			GOTO	DDO01
			DECF	CounterDO_H,f
			MOVLW	0xFF
			SUBWF	CounterDO_H,w
			BTFSS	STATUS,Z
			GOTO	DDO01
; got interval
; 
			CALL	DO_DTMF_GenStop
			BSF	FlagD,_DO_PauseInterval
			BCF	FlagD,_DO_DigitInterval
; check if we dial provider number then change interdigit interval
			MOVLW	_DO_Provider
			SUBWF	DO_Task,w
			BTFSS	STATUS,Z
			GOTO	DD001
			CALL	SetDO_PauseCounterP
			GOTO	DD000
DD001:
			CALL	SetDO_PauseCounter
DD000:

;;			GOTO	DO_DialoutCurrentRet
DDO01:
			GOTO	DO_DialoutCurrentRet
; check if we processing Pause interval
DO_DialoutCurrent02A:
; processing pause interval
			DECF	CounterDO_L,f
			MOVLW	0xFF
			SUBWF	CounterDO_L,w
			BTFSS	STATUS,Z
			GOTO	DDO01p
			DECF	CounterDO_H,f
			MOVLW	0xFF
			SUBWF	CounterDO_H,w
			BTFSS	STATUS,Z
			GOTO	DDO01p
; got interval
; 
			BCF	FlagD,_DO_PauseInterval
;			BCF	FlagD,_DO_DigitInterval
;;			GOTO	DO_DialoutCurrentRet
DDO01p:
			GOTO	DO_DialoutCurrentRet

DO_DialoutCurrentRet:
			RETURN

;--------------------------------------------------------------------
_DO_DigitIntervalCounter	EQU	D'1000'	; D'1000'
SetDO_DigitCounter:
			MOVLW	HIGH	_DO_DigitIntervalCounter
			MOVWF	CounterDO_H
			MOVLW	LOW	_DO_DigitIntervalCounter
			MOVWF	CounterDO_L
			RETURN

;--------------------------------------------------------------------
SetDO_PauseCounter:
			GOTO	SetDO_DigitCounter
;--------------------------------------------------------------------
_DO_PauseCounterP	EQU	D'4000'	; D'1000'
SetDO_PauseCounterP:
			MOVLW	HIGH	_DO_PauseCounterP
			MOVWF	CounterDO_H
			MOVLW	LOW	_DO_PauseCounterP
			MOVWF	CounterDO_L
			RETURN

;--------------------------------------------------------------------
DO_DialoutFinished:
; do nothing
			RETURN

;--------------------------------------------------------------------
; Start DTMF generating
DO_DTMF_GenStart:
; in: W=digit code (0x1..0xA)
			MOVWF	DTMF_Code
			CALL	GetDTMF_Mask
			MOVWF	BitMask
			MOVF	DTMF_Code,w
			CALL	GetScanMask
			MOVWF	ScanMask
; reprogram PORTC to out according to the mask
			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDLW	_Init_C1
			ANDWF	BitMask,w
			MOVWF	PORTC
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0


			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDWF	PORTC,w
			ANDWF	BitMask,w
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
DO_DTMF_GenStop:
; reprogram PORTC to original state
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
GetDTMFfromPBX_Init:
			MOVLW	_GotDTMF_Tone
			MOVWF	StateDI
			RETURN
;--------------------------------------------------------------------
GetDTMFfromPBX:
			MOVLW	_NumberOfStatesDI
			SUBWF	StateDI,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchErrorDI		; C=0 if (-)
			MOVF	StateDI,w
			MOVWF	Offset

			MOVLW	LOW Branch_TableDI		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_TableDI
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_TableDI:
; StateDI states:
_GotDTMF_Tone		EQU	0x00
			GOTO	DI_GotDTMF_Tone
_DI_CheckIntervalH	EQU	0x01
			GOTO	DI_CheckIntervalH
_DI_CheckIntervalL	EQU	0x02
			GOTO	DI_CheckIntervalL
_DI_GotDigit		EQU	0x03
			GOTO	DI_GotDigit
_DI_WaitDTMF_Tone	EQU	0x04	; initial state
			GOTO	DI_WaitDTMF_Tone
_DI_NumberTimeout	EQU	0x05
			GOTO	DI_NumberTimeout
_DI_HUP			EQU	0x06
			GOTO	DI_HUP
_DI_Error		EQU	0x07
			GOTO	DI_Error

BranchTableDI_End	EQU	$
_NumberOfStatesDI	EQU	BranchTableDI_End-Branch_TableDI
BranchErrorDI:		
; System error
			MOVLW	_BranchErrorDI	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
DI_GotDTMF_Tone:
			BCF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	DI_GotDTMF_Tone00a
DI_GotDTMF_Tone00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
DI_GotDTMF_Tone00a:
			BSF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA
			BTFSC	PORTA,_DTMF_DET_SD
			BSF	CurrentDigit,7
			BCF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA
			DECFSZ	TempCount,f
			GOTO	DI_GotDTMF_Tone00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit
; wait till current digit finished
			BSF	Flag,_DTMF_Error
			MOVLW	_DI_CheckIntervalH
			MOVWF	StateDI
; init counter
			CALL	InitDI_CounterH
			RETURN
;--------------------------------------------------------------------
; Check minimum required length of _Est
_IntervalConstH		EQU	D'30'		; no idea what it should be so far
DI_CheckIntervalH:
; check if PBX terminates connection
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	DI_CheckIntervalH00
; high voltage
; set the line free
			CALL	SetDI_HUP_State
			GOTO	DI_CheckIntervalH_Ret
DI_CheckIntervalH00:
			BTFSS	PORTA,_DTMF_DET_Est
			GOTO	DI_CheckIntervalH01
; DTMF present, decrement counter
			BTFSS	Flag,_DTMF_Error
			GOTO	DI_C00

			DECF	CounterDI_L,f
			MOVLW	0xFF
			SUBWF	CounterDI_L,w
			BTFSS	STATUS,Z
			GOTO	DI_C01
			DECF	CounterDI_H,f
			MOVLW	0xFF
			SUBWF	CounterDI_H,w
			BTFSS	STATUS,Z
			GOTO	DI_C01
; got interval then reset error flag
			BCF	Flag,_DTMF_Error
			GOTO	DI_CheckIntervalH_Ret
DI_C00:
; wait next
DI_C01:
			GOTO	DI_CheckIntervalH_Ret
; DTMF present
DI_CheckIntervalH01:
			BTFSC	Flag,_DTMF_Error
			GOTO	DI_CheckIntervalH02
; ok
			CALL	InitDI_CounterL
			MOVLW	_DI_CheckIntervalL
			MOVWF	StateDI
			GOTO	DI_CheckIntervalH_Ret
; error
DI_CheckIntervalH02:
			MOVLW	_DI_Error
			MOVWF	StateDI
			GOTO	DI_CheckIntervalH_Ret
DI_CheckIntervalH_Ret:
			RETURN

;--------------------------------------------------------------------
; Loss of _Est should not be less than 40ms for proper interdigits interval
_IntervalConstL		EQU	D'100'		; no idea what it should be so far
DI_CheckIntervalL:
; check if PBX terminates connection
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	DI_CheckIntervalL00
; high voltage
; set the line free
			CALL	SetDI_HUP_State
			GOTO	DI_CheckIntervalL_Ret
DI_CheckIntervalL00:
			BTFSC	PORTA,_DTMF_DET_Est
			GOTO	DI_CheckIntervalL01
; DTMF not present
			DECF	CounterDI_L,f
			MOVLW	0xFF
			SUBWF	CounterDI_L,w
			BTFSS	STATUS,Z
			GOTO	DDT01
			DECF	CounterDI_H,f
			MOVLW	0xFF
			SUBWF	CounterDI_H,w
			BTFSS	STATUS,Z
			GOTO	DDT01
; got interval
			CALL	SetDI_NumberTimeout
			CALL	ClearElapsedTime
			MOVLW	_DI_GotDigit
			MOVWF	StateDI
			GOTO	DI_CheckIntervalL_Ret
			CALL	ClearElapsedTime
			GOTO	DI_CheckIntervalL_Ret
; wait next
DDT01:
			GOTO	DI_CheckIntervalL_Ret
; DTMF present
DI_CheckIntervalL01:
; reload counter
			CALL	InitDI_CounterL
			GOTO	DI_CheckIntervalL_Ret
DI_CheckIntervalL_Ret:
			RETURN

;--------------------------------------------------------------------
InitDI_CounterL:
			MOVLW	HIGH	_IntervalConstL
			MOVWF	CounterDI_H
			MOVLW	LOW	_IntervalConstL
			MOVWF	CounterDI_L
			RETURN
;--------------------------------------------------------------------
InitDI_CounterH:
			MOVLW	HIGH	_IntervalConstH
			MOVWF	CounterDI_H
			MOVLW	LOW	_IntervalConstH
			MOVWF	CounterDI_L
			RETURN
;--------------------------------------------------------------------
DI_GotDigit:
; check if PBX terminates connection
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	DI_GotDigit01
; high voltage
; set the line free ang go to initial state
			CALL	SetDI_HUP_State
			GOTO	DI_GotDigitRet
DI_GotDigit01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	DI_GotDigit02
; if timeout - change state
			MOVLW	_DI_NumberTimeout
			MOVWF	StateDI
			CALL	ClearElapsedTime
			GOTO	DI_GotDigitRet
DI_GotDigit02:

DI_GotDigitRet:
			RETURN
;--------------------------------------------------------------------
; error getting DTMF digit (likely incorrect tone duration)
DI_Error:
			RETURN
;--------------------------------------------------------------------
DI_NumberTimeout:
;	CALL	PrintDialinBuffer
;aaa:
;	goto	aaa
#if TERM_DEBUG
	MOVLW	'T'
	CALL	T_SendChar
#endif

; check if PBX terminates connection
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	DI_NumberTimeout01
; high voltage
; set the line free
			CALL	SetDI_HUP_State
			GOTO	DI_NumberTimeoutRet
DI_NumberTimeout01:
DI_NumberTimeoutRet:
			RETURN

;--------------------------------------------------------------------
SetDI_HUP_State:
#if TERM_DEBUG
	MOVLW	'H'
	CALL	T_SendChar
#endif
			CLRF	CurrentDigit
			CLRF	DialinDigitsCounter
			MOVLW	_DI_HUP
			MOVWF	StateDI
			CALL	OH_Off
			RETURN
;--------------------------------------------------------------------
DI_HUP:
			RETURN
;--------------------------------------------------------------------
SetDI_WaitDTMF_Tone:
			CLRF	CurrentDigit
			MOVLW	_DI_WaitDTMF_Tone
			MOVWF	StateDI
			RETURN

;--------------------------------------------------------------------
DI_WaitDTMF_Tone:
; check if PBX terminates connection
			CALL	GetPBX_PortStatus
			BTFSC	STATUS,Z
			GOTO	DI_WaitDTMF_Tone01
; high voltage
; set the line free
			CALL	SetDI_HUP_State
			GOTO	DI_WaitDTMF_ToneRet
DI_WaitDTMF_Tone01:
			BTFSS	PORTA,_DTMF_DET_Est
			GOTO	DI_WaitDTMF_Tone02		; nothing detected - wait
; got DTMF tone
			CALL	InitDI_CounterH
			MOVLW	_GotDTMF_Tone
			MOVWF	StateDI
			CALL	ClearElapsedTime
			GOTO	DI_WaitDTMF_ToneRet
DI_WaitDTMF_Tone02:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	DI_WaitDTMF_Tone03
; if timeout - change state
			MOVLW	_DI_NumberTimeout
			MOVWF	StateDI
			CALL	ClearElapsedTime
			GOTO	DI_WaitDTMF_ToneRet
DI_WaitDTMF_Tone03:
DI_WaitDTMF_ToneRet:
			RETURN

;--------------------------------------------------------------------
; in: Flag,_ToneGen
; Timing: 2801(2632 for 425Hz)
; zero flag is set when high voltage detected
; 2880 commands for half of the period (400Hz frequency)
; 2711 commands for half of the period (425Hz frequency)
DialToneGen:
#if CLOCK==D'4000000'
; 2(CALL)+2+185*15+12+10=4+2775+12+8=2799
; 2(CALL)+2+176*15+9+10=4+2610+8+8=2630

; for 425Hz
			MOVLW	.75		; 1

			MOVWF	DelayTemp1	; 1
DialToneGen01:
; 188*15=2820
			CALL	GetPBX_PortStatus	; 10
			BTFSS	STATUS,Z		; 1
			GOTO	DialToneGenRetZ		; 1  High voltage detected
			DECFSZ	DelayTemp1,f
			GOTO	DialToneGen01	; nn*15 this cycle
			GOTO	$+1
; Update port (tone bit)
			MOVLW	0x00		; 1
			BTFSC	Flag,_ToneGen	; 1
			MOVLW	1<<_Tone2PBX	; 1
			XORWF	RAMportB,f	; 1
			MOVF	RAMportB,w	; 1
			MOVWF	PORTB		; 1

; clear zero flag
#else
	ERROR	"Unsupported clock value"
#endif
			MOVLW	0x01
			IORLW	0x00
			RETURN
; set zero flag
DialToneGenRetZ:
			ANDLW	0x00
			RETURN

;--------------------------------------------------------------------
ClearSoundBit:
			BCF	RAMportB,_Tone2PBX
			GOTO	UpdatePortB
		
;--------------------------------------------------------------------
; out: zero flag is set if Low Voltage in the Line port
LineMonitor:
			BTFSS	PORTB,_LLS
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 10 commands (including CALL)
GetPBX_PortStatus:
			MOVWF	KeepW		; keep accumulator
			SWAPF	KeepW,f		;

			ANDLW	0x00		; set zero flag
			BTFSC	PORTC,_PLS	; 
			ADDLW	0x01		; reset zero flag
			SWAPF	KeepW,w		; restore accumulator
			RETURN

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
			RETURN

;--------------------------------------------------------------------
; in: W=digit code (0x1..0xA)
TestDTMF_Gen:
			MOVWF	DTMF_Code
			CALL	GetDTMF_Mask
			MOVWF	BitMask
			MOVF	DTMF_Code,w
			CALL	GetScanMask
			MOVWF	ScanMask
; reprogram PORTC to out according to the mask
;			MOVF	BitMask,w
;			ANDLW	_Init_C1
			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDLW	_Init_C1
			ANDWF	BitMask,w
			MOVWF	PORTC
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0


			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDWF	PORTC,w
			ANDWF	BitMask,w
			MOVWF	PORTC

	CALL	Delay50ms
#if 0
#if CLOCK!=D'4000000'
	ERROR	"Unsupported Clock Frequency"
#endif
_DTMF_DelayConst	EQU	D'2000'		; for 40ms=2000*20mks
			MOVLW	HIGH	_DTMF_DelayConst
			MOVWF	DelayCounterH
			MOVLW	LOW	_DTMF_DelayConst
			MOVWF	DelayCounterL
DTMF_Gen01:
; transfer level from input (C) to output (R) just like for usual keyscan
			MOVF	PORTC,w
			ANDWF	ScanMask,w
			BTFSC	STATUS,Z
			GOTO	Level0
; Level1
			MOVLW	0xFF
			XORWF	BitMask,w
			IORWF	PORTC,f
			GOTO	CCC1
Level0:
			MOVF	BitMask,w
			ANDWF	PORTC,f
			GOTO	CCC1
CCC1:
			CALL	DelayNN10

			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	DTMF_Gen02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	DTMF_Gen01
			GOTO	DTMF_Gen03
DTMF_Gen02:
			NOP
			GOTO	$+1
			GOTO	DTMF_Gen01
DTMF_Gen03:
#endif
; reprogram PORTC to original state
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

;		CALL	Delay50ms

			RETURN

;--------------------------------------------------------------------
GetDTMF_Mask:
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	BranchErrorMsk
			MOVLW	D'12'+1	;number of digits in DTMF
			SUBWF	temp,w			;W:=temp-nn
			BTFSC	STATUS,C
			GOTO	BranchErrorMsk		;C=0 if (-)
			MOVF	temp,w
			MOVWF	Offset

	 		MOVLW	LOW DTMF_MaskTable1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_MaskTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
DTMF_MaskTable1:
			RETLW	0x00		; not used
			RETLW	(1<<_R1)^0xFF
			RETLW	(1<<_R1)^0xFF
			RETLW	(1<<_R1)^0xFF
			RETLW	(1<<_R2)^0xFF
			RETLW	(1<<_R2)^0xFF
			RETLW	(1<<_R2)^0xFF
			RETLW	(1<<_R3)^0xFF
			RETLW	(1<<_R3)^0xFF
			RETLW	(1<<_R3)^0xFF
			RETLW	(1<<_R4)^0xFF
			RETLW	(1<<_R4)^0xFF
			RETLW	(1<<_R4)^0xFF
BranchErrorMsk:
; System error
			MOVLW	_BranchErrorMsk	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
GetScanMask:
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	BranchErrorMsk1
			MOVLW	D'12'+1	;number of digits in DTMF
			SUBWF	temp,w			;W:=temp-nn
			BTFSC	STATUS,C
			GOTO	BranchErrorMsk1		;C=0 if (-)
			MOVF	temp,w
			MOVWF	Offset

	 		MOVLW	LOW DTMF_ScanTable1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_ScanTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
DTMF_ScanTable1:
			RETLW	0x00		; not used
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C2)
			RETLW	(1<<_C1)
			RETLW	(1<<_C3)
BranchErrorMsk1:
; System error
			MOVLW	_BranchErrorMsk1	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
_LED_Off1Timeout	EQU	D'10000'		;
_LED_Off1TimeoutG	EQU	D'0'
SetLED_Off1Timeout:
			MOVLW	_LED_Off1TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_Off1Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_Off1Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_On1Timeout		EQU	D'10000'		;
_LED_On1TimeoutG	EQU	D'0'
SetLED_On1Timeout:
			MOVLW	_LED_On1TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_On1Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_On1Timeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_LED_OffTimeout		EQU	D'32000'		;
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
_LED_OnTimeout		EQU	D'800'		;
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
_WaitPBXupTimeout	EQU	0x200		;
SetPBXupTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitPBXupTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitPBXupTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_WaitPBX_NumberTimeout	EQU	0x0000		; about 20 sec
_WaitPBX_NumberTimeoutG	EQU	0x5
SetWaitForPBXnumberTimeout:
			MOVLW	_WaitPBX_NumberTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitPBX_NumberTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitPBX_NumberTimeout
			MOVWF	TimeoutL
;--------------------------------------------------------------------
_CallProgressToneTimeout	EQU	0x1EFF	; for 1 second
_CallProgressToneTimeoutG	EQU	0x00
SetCallProgressToneTimeout:
			MOVLW	_CallProgressToneTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_CallProgressToneTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_CallProgressToneTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_CallProgressSilenceTimeout	EQU	0x5CFD	; for 3 seconds
_CallProgressSilenceTimeoutG	EQU	0x0
SetCallProgressSilenceTimeout:
			MOVLW	_CallProgressSilenceTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_CallProgressSilenceTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_CallProgressSilenceTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_LED_TalkTimeout	EQU	D'8000'		;
_LED_TalkTimeoutG	EQU	D'0'
SetLED_TalkTimeout:
			MOVLW	_LED_TalkTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_TalkTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_TalkTimeout
			MOVWF	TimeoutL
			RETURN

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
_T2_HUP_Timeout		EQU	D'2000'
SetT2_HUP_Timeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_T2_HUP_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_T2_HUP_Timeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
SetTimeToHUP_Timeout:
;--------------------------------------------------------------------
_T2_OH1_Timeout		EQU	0x6000
Set_T2_OH1_DelayTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_T2_OH1_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_T2_OH1_Timeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DTMF_DropoutTimeout	EQU	D'1291'
SetDTMF_DropoutTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DTMF_DropoutTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
_DI_NumberTimeoutValue	EQU	D'40000'	;d'10000'
_DI_NumberTimeoutValueG	EQU	D'0'	; 1
SetDI_NumberTimeout:
			MOVLW	_DI_NumberTimeoutValueG
			MOVWF	TimeoutG
			MOVLW	HIGH	_DI_NumberTimeoutValue
			MOVWF	TimeoutH
			MOVLW	LOW	_DI_NumberTimeoutValue
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
SetCallConfirmationTimeout:
			GOTO	SetWaitRingTimeout
;--------------------------------------------------------------------
_WaitRingTimeout	EQU	0x3880	; for about 30 seconds
_WaitRingTimeoutG	EQU	0x05
SetWaitRingTimeout:
			MOVLW	_WaitRingTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitRingTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitRingTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_WaitDT_Timeout		EQU	0x1F00	; for about 1 second ?
_WaitDT_TimeoutG	EQU	0x00
SetT2_WaitForDialtoneTimeout:
			MOVLW	_WaitDT_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitDT_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitDT_Timeout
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
; if term key pressed then return with zero flag set
GetDTMF_wt:
			CLRF	CurrentDigit
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	ReturnZero
			BTFSS	PORTA,_DTMF_DET_Est
			GOTO	GetDTMF_wt		; nothing detected - wait
			GOTO	GetDTMF_wk

; out: W=gigit ('0'=0x0A,'1'=0x01,.. '9'=0x09)
; wait until any key pressed
GetDTMF_w:
			BTFSS	PORTA,_DTMF_DET_Est
			GOTO	GetDTMF_w		; nothing detected - wait
; current digit detected - remember it
; tone detected
GetDTMF_wk:
			BCF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
GetDTMF_w00a:
			BSF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA
			BTFSC	PORTA,_DTMF_DET_SD
			BSF	CurrentDigit,7
			BCF	RAMportA,_DTMF_DET_Ack
			CALL	UpdatePortA
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit
; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
			CALL	SetDTMF_DropoutTimeout
	call RedLEDon
GetDTMF_w01a:
			CALL	ClearElapsedTime
GetDTMF_w01:
			BTFSC	PORTA,_DTMF_DET_Est
			GOTO	GetDTMF_w01a

			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
; timeout
GetDTMF_w02:
; got required interval
	call RedLEDoff
			MOVF	CurrentDigit,w
; prepare for the next digit
; return current
			BCF	STATUS,Z
			RETURN
		
;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_RX_INVERTED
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
			CLRWDT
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
			CALL	RS232_DelayH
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
			GOTO	RS232_Delay2T
T_TX_OUT01_:		
			BSF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2T

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	RS232_Delay2T
;--------------------------------------------------------------------
RS232_Delay2T:
; delay for one period of required frequency
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
#if !DEBUG
; period == 104 commands ; half of it is here
			MOVLW	.8
			MOVWF	temp
RS232_Delay2T_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2T_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
#endif
			RETURN
;--------------------------------------------------------------------
; 49 clk = 52-3
RS232_DelayH:
; delay half of period of required frequency
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 104 commands ; half of it is here
			MOVLW	.4
			MOVWF	temp
RS232_DelayH_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_DelayH_01	;
			NOP		;

			GOTO	$+1
			NOP
;#endif
			RETURN

;------------------ Initialization on power-on ----------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportB
			MOVWF	PORTB
			CLRF	RAMportA
; initialize variables
			CALL	SetLED_Off1Timeout
			CALL	ClearElapsedTime
			CALL	OH_Off
			CALL	V60_Off
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			CALL	V60_Off
			CALL	OH_Off
; Dispaly error message on the terminal
			MOVLW	HIGH	ErrorMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ErrorMessageString
			MOVWF	DataSetAddrL
			MOVLW	_ErrorMessageStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			MOVF	ErrorCode,w
			CALL	DisplayHexValue
; display additional info
;	MOVF	DTMF_Code,w
;	CALL	DisplayHexValue
CriticalError01:
			CALL	RedLEDon
			CALL	Delay50ms
			CALL	RedLEDoff
			CALL	Delay50ms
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
_Delay40ms		EQU	D'800'	; in 50-mks intervals
Delay40ms:
			MOVLW	HIGH	_Delay40ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay40ms
			MOVWF	DelayCounterL
			GOTO	Delay500ms01

;--------------------------------------------------------------------
_Delay50ms		EQU	D'1000'	; in 50-mks intervals
Delay50ms:
			MOVLW	HIGH	_Delay50ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay50ms
			MOVWF	DelayCounterL
			GOTO	Delay500ms01

;--------------------------------------------------------------------
_Delay500ms		EQU	D'10000'	; in 50-mks intervals
Delay500ms:
			MOVLW	HIGH	_Delay500ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay500ms
			MOVWF	DelayCounterL
Delay500ms01:
			CALL	Delay37mks
			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms03
			GOTO	Delay500msRet
Delay500ms02:
			GOTO	$+1
			GOTO	$+1
			NOP
Delay500ms03:
			GOTO	Delay500ms01
Delay500msRet:
			RETURN

;--------------------------------------------------------------------
; 50 cycles (including CALL)
Delay50mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			NOP
Delay37mks:
			CLRWDT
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

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
RingCheck:
; zero flag is set if no ring detected
			BTFSC	PORTB,_RingDet
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
; zero flag is set if low level
; timing: 9 cycles
GetLineSignal:
			BTFSC	PORTB,_ToneDet
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
V60_On:
			BSF	RAMportB,_V60_On
			GOTO	UpdatePortB
;--------------------------------------------------------------------
V60_Off:
			BCF	RAMportB,_V60_On
			GOTO	UpdatePortB
;--------------------------------------------------------------------
; zero flag is set if low voltage
GetV60_State:
			BTFSC	RAMportB,_V60_On
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
; occupy the line
OH_On:			BSF	RAMportA,_NotOH_Out
			GOTO	UpdatePortA

;--------------------------------------------------------------------
; free the line
OH_Off:			BCF	RAMportA,_NotOH_Out
			GOTO	UpdatePortA

;--------------------------------------------------------------------
; zero flag is set if OH=off
GetOH_State:
			BTFSS	RAMportA,_NotOH_Out
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
VoiceConnectOn:
			BSF	RAMportA,_ConnectLines
			GOTO	UpdatePortA

;--------------------------------------------------------------------
VoiceConnectOff:	BCF	RAMportA,_ConnectLines
			GOTO	UpdatePortA

;--------------------------------------------------------------------
; zero flag is set if OH=off
GetVoiceConnectState:
			BTFSC	RAMportA,_ConnectLines
			GOTO	ReturnOne
			GOTO	ReturnZero

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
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
; set "" for dialout number
			MOVLW	EE_Buffer+DialoutBuffer
			MOVWF	FSR
			MOVLW	0x00
			MOVWF	INDF
; set default Subscriber ID to ""
			MOVLW	EE_Buffer+SubscriberID
			MOVWF	FSR
			MOVLW	0x00
			MOVWF	INDF
; set default Prefix to ""
			MOVLW	EE_Buffer+Prefix
			MOVWF	FSR
			MOVLW	0x00
			MOVWF	INDF
; set default Password to "1111"
			MOVLW	EE_Buffer+Password
			MOVWF	FSR
			MOVLW	0x01
			MOVWF	INDF
			INCF	FSR,f
			MOVWF	INDF
			INCF	FSR,f
			MOVWF	INDF
			INCF	FSR,f
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	0x00	; zero-term
			MOVWF	INDF
			INCF	FSR,f

			CALL	WriteNVRAM
#endif
			RETURN

;--------------------------------------------------------------------
WriteNVRAM:
#if 1
; for visual confirmation
			CALL	RedLEDon
			CALL	Delay40ms
#endif
			CALL	RedLEDoff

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
			MOVLW	EE_Buffer+_EE_BufferLength
			SUBWF	FSR,w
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
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
TerminalMenu:
TerminalMenu00:
			CALL	ReadNVRAM
; check if password has been set
#if 1
			MOVLW	EE_Buffer+Password
			MOVWF	FSR
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	TerminalMenu01a
; password is set
; prompt to enter
			MOVLW	HIGH	EnterPasswordString
			MOVWF	DataSetAddrH
			MOVLW	LOW	EnterPasswordString
			MOVWF	DataSetAddrL
			MOVLW	_EnterPasswordStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	VerifyPassword
			BTFSS	STATUS,Z
			GOTO	TerminalMenu00
; password verified ok

#endif
TerminalMenu01a:
			CALL	RedLEDon
			MOVLW	HIGH	ID_String
			MOVWF	DataSetAddrH
			MOVLW	LOW	ID_String
			MOVWF	DataSetAddrL
			MOVLW	_ID_StringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff

TerminalMenu01:
			CALL	T_GetChar
			MOVWF	SelectCode

			MOVLW	' '
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			GOTO	TerminalMenu01

			MOVLW	'1'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TerminalMenu02
			CALL	ConfigMenu
			GOTO	TerminalMenuNxt
TerminalMenu02:
			MOVLW	'2'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TerminalMenu03
			CALL	TestMenu
			GOTO	TerminalMenuNxt
TerminalMenu03:
			MOVLW	'3'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TerminalMenuNxt
			RETURN
TerminalMenuNxt:
			GOTO	TerminalMenu01a

;--------------------------------------------------------------------
ConfigMenu:
#if 1
			CALL	RedLEDon
			MOVLW	HIGH	CurrentConfigString
			MOVWF	DataSetAddrH
			MOVLW	LOW	CurrentConfigString
			MOVWF	DataSetAddrL
			MOVLW	_CurrentConfigStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff
; Display current configuration
			CALL	ReadNVRAM
; show Access Number
	MOVLW	'1'
	CALL	T_SendChar
	MOVLW	':'
	CALL	T_SendChar
			MOVLW	EE_Buffer+DialoutBuffer
			CALL	PrintNumberString
			CALL	DisplayCR_LF
; show Subscriber ID
	MOVLW	'2'
	CALL	T_SendChar
	MOVLW	':'
	CALL	T_SendChar
			MOVLW	EE_Buffer+SubscriberID
			CALL	PrintNumberString
			CALL	DisplayCR_LF
; show Prefix
	MOVLW	'3'
	CALL	T_SendChar
	MOVLW	':'
	CALL	T_SendChar
			MOVLW	EE_Buffer+Prefix
			CALL	PrintNumberString
			CALL	DisplayCR_LF
; show Password
	MOVLW	'4'
	CALL	T_SendChar
	MOVLW	':'
	CALL	T_SendChar
			MOVLW	EE_Buffer+Password
			MOVWF	FSR
			MOVF	INDF,w
			BTFSS	STATUS,Z
			GOTO	PasswordSet
; password not set
	MOVLW	'n'
	CALL	T_SendChar
	MOVLW	'o'
	CALL	T_SendChar
	MOVLW	't'
	CALL	T_SendChar
PasswordSet:
	MOVLW	' '
	CALL	T_SendChar
	MOVLW	's'
	CALL	T_SendChar
	MOVLW	'e'
	CALL	T_SendChar
	MOVLW	't'
	CALL	T_SendChar
			CALL	DisplayCR_LF

			CALL	RedLEDon
			MOVLW	HIGH	ConfigMenuString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ConfigMenuString
			MOVWF	DataSetAddrL
			MOVLW	_ConfigMenuStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff
			CALL	T_GetChar
			MOVWF	SelectCode

			MOVLW	ESC
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			GOTO	ConfigMenuRet

			MOVLW	'1'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu02
; Enter access number
			CALL	EnterAccessNumber
			GOTO	ConfigMenuCont
ConfigMenu02:
			MOVLW	'2'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu03
; Enter Subscriber ID
			CALL	EnterSubscriberID
			GOTO	ConfigMenuCont
ConfigMenu03:
			MOVLW	'3'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu04
; Enter
			CALL	EnterPrefix
			GOTO	ConfigMenuCont
ConfigMenu04:
			MOVLW	'4'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu05
; the same as ESC
			CALL	EnterPassword
			GOTO	ConfigMenuRet
ConfigMenu05:
			MOVLW	'5'		; Return
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	ConfigMenu06
; the same as ESC
			GOTO	ConfigMenuRet
ConfigMenu06:
ConfigMenuCont:
			GOTO	ConfigMenu
ConfigMenuRet:
#endif
			RETURN

;--------------------------------------------------------------------
EnterSubscriberID:
; display prompt
			MOVLW	'>'
			CALL	T_SendChar

			MOVLW	EE_Buffer+SubscriberID+_SubscriberID_Length
			MOVWF	MaxAddr
			MOVLW	EE_Buffer+SubscriberID
			MOVWF	BeginAddr
			GOTO	EnterData
;--------------------------------------------------------------------
EnterAccessNumber:
; display prompt
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	EE_Buffer+DialoutBuffer+_DialoutBufferLength
			MOVWF	MaxAddr
			MOVLW	EE_Buffer+DialoutBuffer
			MOVWF	BeginAddr
			GOTO	EnterData
;--------------------------------------------------------------------
EnterPrefix:
; display prompt
			MOVLW	'>'
			CALL	T_SendChar

			MOVLW	EE_Buffer+Prefix+_PrefixLength
			MOVWF	MaxAddr
			MOVLW	EE_Buffer+Prefix
			MOVWF	BeginAddr
			GOTO	EnterData

;--------------------------------------------------------------------
EnterPassword:
; display prompt
			MOVLW	'>'
			CALL	T_SendChar

			MOVLW	EE_Buffer+Password+_PasswordLength
			MOVWF	MaxAddr
			MOVLW	EE_Buffer+Password
			MOVWF	BeginAddr
			GOTO	EnterPasswordData
;--------------------------------------------------------------------
; out: zero flag is set is password verified ok
VerifyPassword:
; clear password buffer
			MOVLW	PasswordBuffer+_PasswordLength
			MOVWF	MaxAddr
			MOVLW	PasswordBuffer
			MOVWF	FSR
ClearPwd:
			MOVLW	0xFF	; fill with this value
			MOVWF	INDF
			INCF	FSR,f
			MOVF	MaxAddr,w
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	ClearPwd

			MOVLW	PasswordBuffer+_PasswordLength
			MOVWF	MaxAddr
			MOVLW	PasswordBuffer
			MOVWF	BeginAddr

;			MOVF	BeginAddr,w
			MOVWF	FSR
VerifyPassword01:
			CALL	T_GetChar
			MOVWF	CurrentDigit
			MOVLW	CR
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	VerifyPasswordFin

			MOVF	CurrentDigit,w
			MOVLW	ESC
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	VerifyPasswordErr	; error

; check for backspace
			MOVF	CurrentDigit,w
			MOVLW	BS			; backspace
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	VerifyPassword02
; check range
	INCF	BeginAddr,w
	SUBWF	FSR,w
	BTFSS	STATUS,C
	GOTO	VerifyPasswordCont
	DECF	FSR,f
; delete previous symbol on the terminal
	MOVLW	BS
	CALL	T_SendChar
	MOVLW	' '
	CALL	T_SendChar
	MOVLW	BS
	CALL	T_SendChar
	GOTO	VerifyPasswordCont
VerifyPassword02:
			MOVF	CurrentDigit,w
			CALL	ChkCharN
			BTFSC	STATUS,Z
			GOTO	VerifyPasswordErr
			MOVWF	INDF
			INCF	FSR,f
			MOVF	MaxAddr,w
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	VerifyPasswordErr	; too many digits
; show correct digit (char)
;;			MOVF	CurrentDigit,w
;;			BTFSC	Flag,_EnterPassword
			MOVLW	'*'			; show passhord chars like that
			CALL	T_SendChar
VerifyPasswordCont:
			GOTO	VerifyPassword01		; continue
VerifyPasswordFin:
			CLRF	INDF		; zero-term
; we should have tha password entered here
; verify it
			MOVLW	PasswordBuffer
			MOVWF	BeginAddr

			MOVLW	EE_Buffer+Password
			MOVWF	Offset			; second area
			CLRF	PasswordCharsCounter
VerifyPassword01n:
; get value from the second area
			MOVF	Offset,w
			ADDWF	PasswordCharsCounter,w
			MOVWF	FSR
			MOVF	INDF,w
			MOVWF	temp
; compare value with the second area
			MOVF	BeginAddr,w
			ADDWF	PasswordCharsCounter,w
			MOVWF	FSR
			MOVF	INDF,w
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	VerifyPasswordErr	; error
; current char compared OK
; if it's zero then finished ok
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	VerifyPasswordOk
; continue to the next
			INCF	PasswordCharsCounter,f
			MOVLW	_PasswordLength
			SUBWF	PasswordCharsCounter,w
			BTFSS	STATUS,C
			GOTO	VerifyPassword01n
			GOTO	VerifyPasswordErr	; error
VerifyPasswordOk:
			GOTO	ReturnZero
VerifyPasswordErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
EnterPasswordData:
			BSF	Flag,_EnterPassword
			GOTO	EnterData01
;--------------------------------------------------------------------
EnterData:
			BCF	Flag,_EnterPassword
EnterData01:
			MOVF	BeginAddr,w
			MOVWF	FSR
GetData01:
			CALL	T_GetChar
			MOVWF	CurrentDigit
			MOVLW	CR
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	EnterAccessNumberFin

			MOVF	CurrentDigit,w
			MOVLW	ESC
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	EnterAccessNumberRetN	; no changes

; check for backspace
			MOVF	CurrentDigit,w
			MOVLW	BS			; backspace
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	GetData02
; check range
	INCF	BeginAddr,w
	SUBWF	FSR,w
	BTFSS	STATUS,C
	GOTO	GetDataCont
	DECF	FSR,f
; delete previous symbol on the terminal
	MOVLW	BS
	CALL	T_SendChar
	MOVLW	' '
	CALL	T_SendChar
	MOVLW	BS
	CALL	T_SendChar
	GOTO	GetDataCont
GetData02:
			MOVF	CurrentDigit,w
			CALL	ChkCharN
			BTFSC	STATUS,Z
			GOTO	EnterAccessNumberErr
			MOVWF	INDF
			INCF	FSR,f
			MOVF	MaxAddr,w
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	EnterAccessNumberErr	; too many digits
; show correct digit (char)
			MOVF	CurrentDigit,w
			BTFSC	Flag,_EnterPassword
			MOVLW	'*'			; show passhord chars like that
			CALL	T_SendChar
GetDataCont:
			GOTO	GetData01		; continue
EnterAccessNumberFin:
			CLRF	INDF
			CALL	WriteNVRAM
			GOTO	EnterAccessNumberRet
EnterAccessNumberRetN:
			GOTO	ReadNVRAM	; load original data
EnterAccessNumberErr:
	movlw	'E'
	CALL	T_SendChar
EnterAccessNumberRet:
			GOTO	ReadNVRAM	; load original data

;--------------------------------------------------------------------
; allow only dialable characters in number
; '0'..'9','#','*'
; zero flag is set if error
; return digit
ChkCharN:
			MOVWF	temp
			MOVLW	'*'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_GetCharN_01
			MOVLW	0x0B	;'*'
			MOVWF	temp
			GOTO	T_GetCharN_Ret
T_GetCharN_01:
			MOVLW	'#'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_GetCharN_02
			MOVLW	0x0C	;'#'
			MOVWF	temp
			GOTO	T_GetCharN_Ret
T_GetCharN_02:
			MOVLW	'0'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	T_GetCharN_Err
			MOVLW	'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	T_GetCharN_Err
; valid range '0'..'9'
			MOVF	temp,w
			GOTO	ConvertDialCharToDigit
T_GetCharN_Err:
			GOTO	ReturnZero
T_GetCharN_Ret:
			MOVF	temp,w		; return char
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

;--------------------------------------------------------------------
; in:	W=0x01..0x09, 0x0A (for'0'), 0x0B (for '*'), 0x0C (for ('#')
; out:	w='1'..'9','0'
;	w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; Status: OK
ConvertDialDigitToChar:
			MOVWF	temp
; check for * and #
			MOVLW	0x0B
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ConvertDialDigitToCharOkB
			MOVLW	0x0C
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ConvertDialDigitToCharOkC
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
ConvertDialDigitToCharOkB:
			MOVLW	'*'
			GOTO	UpdateZeroFlag
ConvertDialDigitToCharOkC:
			MOVLW	'#'
			GOTO	UpdateZeroFlag
ConvertDialDigitToCharErr:
			GOTO	ReturnZero
;--------------------------------------------------------------------
PrintNumberString:
			MOVWF	FSR
PrintString01:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	PrintStringRet
			CALL	ConvertDialDigitToChar
			BTFSC	STATUS,Z
			GOTO	PrintStringRet	; symbol is out of range
			CALL	T_SendChar
			INCF	FSR,f
			GOTO	PrintString01
PrintStringRet:
			RETURN

;--------------------------------------------------------------------
TestMenu:
#if 0
			CALL	RedLEDon
			MOVLW	HIGH	TestMenuString
			MOVWF	DataSetAddrH
			MOVLW	LOW	TestMenuString
			MOVWF	DataSetAddrL
			MOVLW	_TestMenuStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			CALL	RedLEDoff

TestMenu00:
			CALL	T_GetChar
			MOVWF	SelectCode
			MOVLW	'9'+1
			SUBWF	SelectCode,w
			BTFSC	STATUS,C
			BCF	SelectCode,5	; convert to upper char
; display char
			MOVF	SelectCode,w
			CALL	T_SendChar
			MOVLW	CR
			CALL	T_SendChar

			MOVLW	'V'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu01
; toggle 60V
			CALL	GetV60_State
			BTFSS	STATUS,Z
			GOTO	T60_01
			CALL	V60_On
			CALL	RedLEDon
			GOTO	T60_02
T60_01:
			CALL	V60_Off
			CALL	RedLEDoff
T60_02:
			GOTO	TestMenuContinue
TestMenu01:
			MOVLW	'9'+1
			SUBWF	SelectCode,w
			BTFSC	STATUS,C
			GOTO	TestMenu02
			MOVLW	'0'
			SUBWF	SelectCode,w
			BTFSS	STATUS,C
			GOTO	TestMenu02
; send DTMF
			MOVLW	'0'
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			ADDLW	0x0A
			CALL	TestDTMF_Gen
			GOTO	TestMenuContinue
TestMenu02:
			MOVLW	'H'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu03
; toggle OH
			CALL	GetOH_State
			BTFSS	STATUS,Z
			GOTO	T60_01a
			CALL	RedLEDon
			CALL	OH_Off
			GOTO	T60_02a
T60_01a:
			CALL	RedLEDoff
			CALL	OH_On
T60_02a:
			GOTO	TestMenuContinue
TestMenu03:
			MOVLW	'C'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu04
; toggle Voice connection
			CALL	GetVoiceConnectState
			BTFSS	STATUS,Z
			GOTO	T60_01b
			CALL	RedLEDon
			CALL	VoiceConnectOn
			GOTO	T60_02b
T60_01b:
			CALL	RedLEDoff
			CALL	VoiceConnectOff
T60_02b:
			GOTO	TestMenuContinue
TestMenu04:
			MOVLW	'D'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu05
;
TestMenu04a:
			CALL	GetDTMF_wt
			BTFSC	STATUS,Z
			GOTO	TestMenuContinue	; term key pressed
			ADDLW	'0'
			CALL	T_SendChar
			GOTO	TestMenu04a
TestMenu05:
			MOVLW	'R'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu06
; ring test
RingTest:
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	TestMenuContinue
; no terminal activity
			CALL	RingCheck
			BTFSS	STATUS,Z
			GOTO	RingTest01	; ring
; no ring
			GOTO	RingTest
RingTest01:
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	'I'
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'G'
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
			GOTO	RingTest
TestMenu06:
#if 0
			MOVLW	'T'
			SUBWF	SelectCode,w
			BTFSS	STATUS,Z
			GOTO	TestMenu07
; test tone detection
TestMenu06a:
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	TestMenuContinue
; no terminal activity
			CALL	ToneDetect
			BCF	Flag,_ToneDetect
			BTFSS	STATUS,Z
			BSF	Flag,_ToneDetect
			BTFSC	Flag,_ToneDetect
			CALL	RedLEDon
			BTFSS	Flag,_ToneDetect
			CALL	RedLEDoff
			GOTO	TestMenu06a
#endif
TestMenu07:
			MOVLW	ESC
			SUBWF	SelectCode,w
			BTFSC	STATUS,Z
			GOTO	TestMenuRet
TestMenuContinue:
			GOTO	TestMenu00
TestMenuRet:
#endif
			RETURN

;--------------------------------------------------------------------
; not very critical error
SoftError:
			MOVWF	ErrorCode
; Dispaly error message on the terminal
			MOVLW	HIGH	ErrorMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ErrorMessageString
			MOVWF	DataSetAddrL
			MOVLW	_ErrorMessageStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage

			MOVF	ErrorCode,w
			CALL	DisplayHexValue
			RETURN

;--------------------------------------------------------------------
DisplayCR_LF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
DisplayMessage:
		BSF	PCLATH,3
		CALL	DisplayMessageP1
		BCF	PCLATH,3
		RETURN

		ORG	0x0800
#if 0
;--------------------------------------------------------------------
; for DEBUG purposes
PrintDialinBuffer:
			MOVF	DialinDigitsCounter,w
			MOVWF	TempCount

			MOVLW	DialinNumberBuffer
			MOVWF	FSR
PrintDialinBuffer01:
			MOVF	TempCount,f
			BTFSC	STATUS,Z
			GOTO	PrintDialinBufferRet
			MOVF	INDF,w
			CALL	T_SendChar
			DECF	TempCount,f
			INCF	FSR,f
			GOTO	PrintDialinBuffer01
PrintDialinBufferRet:
			RETURN
#endif
;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
DisplayMessageP1:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			BCF	PCLATH,3	; set page 0
			CALL	T_SendChar
			BSF	PCLATH,3	; set page 1

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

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
ID_String:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'C'
			RETLW	'A'
			RETLW	'L'
			RETLW	'L'
			RETLW	'-'
			RETLW	'B'
			RETLW	'A'
			RETLW	'C'
			RETLW	'K'
			RETLW	' '
			RETLW	'U'

			RETLW	'N'
			RETLW	'I'
			RETLW	'T'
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
			RETLW	'1'
			RETLW	'-'
			RETLW	'C'
			RETLW	'o'
			RETLW	'n'
			RETLW	'f'
			RETLW	'i'
			RETLW	'g'
			RETLW	'u'
			RETLW	'r'
			RETLW	'a'
			RETLW	't'
			RETLW	'i'
			RETLW	'o'
			RETLW	'n'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	CR
			RETLW	LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'T'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	CR
			RETLW	LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'Q'
			RETLW	'u'
			RETLW	'i'
			RETLW	't'
			RETLW	CR
			RETLW	LF

_ID_StringLength	EQU	$-ID_String

;--------------------------------------------------------------------
CurrentConfigString:
			RETLW	CR
			RETLW	LF
			RETLW	'C'
			RETLW	'u'
			RETLW	'r'
			RETLW	'r'
			RETLW	'e'
			RETLW	'n'
			RETLW	't'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'n'
			RETLW	'f'
			RETLW	'i'
			RETLW	'g'
			RETLW	'u'
			RETLW	'r'
			RETLW	'a'
			RETLW	't'
			RETLW	'i'
			RETLW	'o'
			RETLW	'n'
			RETLW	':'
			RETLW	CR
			RETLW	LF
_CurrentConfigStringLength	EQU	$-CurrentConfigString

;--------------------------------------------------------------------
ConfigMenuString:
			RETLW	CR
			RETLW	LF
			RETLW	'1'
			RETLW	'-'
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'a'
			RETLW	'c'
			RETLW	'c'
			RETLW	'e'
			RETLW	's'
			RETLW	's'
			RETLW	' '
			RETLW	'n'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	CR
			RETLW	LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	's'
			RETLW	'u'
			RETLW	'b'
			RETLW	's'
			RETLW	'c'
			RETLW	'r'
			RETLW	'i'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'I'
			RETLW	'D'
			RETLW	CR
			RETLW	LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'p'
			RETLW	'r'
			RETLW	'e'
			RETLW	'f'
			RETLW	'i'
			RETLW	'x'
			RETLW	CR
			RETLW	LF
			RETLW	'4'
			RETLW	'-'
			RETLW	'S'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	'p'
			RETLW	'a'
			RETLW	's'
			RETLW	's'
			RETLW	'w'
			RETLW	'o'
			RETLW	'r'
			RETLW	'd'
			RETLW	CR
			RETLW	LF
			RETLW	'5'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	't'
			RETLW	'u'
			RETLW	'r'
			RETLW	'n'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'p'
			RETLW	'r'
			RETLW	'e'
			RETLW	'v'
			RETLW	'i'
			RETLW	'o'
			RETLW	'u'
			RETLW	's'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	CR
			RETLW	LF
_ConfigMenuStringLength	EQU	$-ConfigMenuString

;--------------------------------------------------------------------
EnterPasswordString:
			RETLW	CR
			RETLW	LF
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'p'
			RETLW	'a'
			RETLW	's'
			RETLW	's'
			RETLW	'w'
			RETLW	'o'
			RETLW	'r'
			RETLW	'd'
			RETLW	':'
			RETLW	' '
_EnterPasswordStringLength	EQU	$-EnterPasswordString

;--------------------------------------------------------------------
TestMenuString:
			RETLW	CR
			RETLW	LF
			RETLW	'T'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	' '
			RETLW	'm'
			RETLW	'e'
			RETLW	'n'
			RETLW	'u'
			RETLW	':'
			RETLW	' '
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'V'
			RETLW	'-'
			RETLW	'6'
			RETLW	'0'
			RETLW	'V'
			RETLW	CR
			RETLW	LF
			RETLW	'H'
			RETLW	'-'
			RETLW	'O'
			RETLW	'H'
			RETLW	CR
			RETLW	LF
			RETLW	'C'
			RETLW	'-'
			RETLW	'V'
			RETLW	'o'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'n'
			RETLW	'n'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	'D'
			RETLW	'-'
			RETLW	'D'
			RETLW	'T'
			RETLW	'M'
			RETLW	'F'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	't'
			RETLW	'.'
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	'0'
			RETLW	'.'
			RETLW	'.'
			RETLW	'9'
			RETLW	','
			RETLW	'A'
			RETLW	','
			RETLW	'B'
			RETLW	'-'
			RETLW	'D'
			RETLW	'T'
			RETLW	'M'
			RETLW	'F'
			RETLW	' '
			RETLW	'g'
			RETLW	'e'
			RETLW	'n'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	'R'
			RETLW	'-'
			RETLW	'R'
			RETLW	'i'
			RETLW	'n'
			RETLW	'g'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	't'
			RETLW	'.'
			RETLW	' '
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	CR
			RETLW	LF
			RETLW	'T'
			RETLW	'-'
			RETLW	'T'
			RETLW	'o'
			RETLW	'n'
			RETLW	'e'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	't'
			RETLW	'.'
			RETLW	' '
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	CR
			RETLW	LF
_TestMenuStringLength	EQU	$-TestMenuString

;--------------------------------------------------------------------
ErrorMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'C'
			RETLW	'r'
			RETLW	'i'
			RETLW	't'
			RETLW	'i'
			RETLW	'c'
			RETLW	'a'
			RETLW	'l'
			RETLW	' '
			RETLW	'e'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	'.'
			RETLW	' '
			RETLW	'C'
			RETLW	'o'
			RETLW	'd'
			RETLW	'e'
			RETLW	':'
			RETLW	' '
_ErrorMessageStringLength	EQU	$-ErrorMessageString

			END

