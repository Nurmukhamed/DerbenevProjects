; Date: 2004-1013
;----------------------- Project 'PBXXFR' ---------------------------
; Status: looks OK

#define CLOCK	D'11059200'	; 11.0592MHz
; Fcmd=CLOCK/4=2764800
; Tcmd~=0.361689815mks

#define	PIC16F877	1

#define DEBUG	0

#define DONOT_USE_BUSY	1	; 

#define	VERSION_STRING0	'2'
#define	VERSION_STRING1	'0'
#define	VERSION_STRING2	'0'
#define	VERSION_STRING3	'4'
#define	VERSION_STRING4	'1'
#define	VERSION_STRING5	'0'
#define	VERSION_STRING6	'1'
#define	VERSION_STRING7	'3'

			TITLE	"PROJECT"

			LIST P=16F877A
#include <p16f877a.inc>        ; processor specific variable definitions
;	__CONFIG _CP_ALL & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON
	__CONFIG _CP_ALL & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h
ResetVector:
			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
		MOVLW	(PowerOnInit>>8)
		MOVWF	PCLATH
			CALL	PowerOnInit
		CLRF	PCLATH

		MOVLW	(PowerOnInit>>8)
		MOVWF	PCLATH
			CALL	ReadNVRAM
		CLRF	PCLATH

; startup delay
			CALL	Delay200ms
			CALL	StartupLED_Flash

		  	CALL	InitSerialTX
			CALL	InitSerialRX
; initialize processes
			CALL	ActLED_ProcessInit
			CALL	MainProcessInit

; allow debug messages
;			BSF	Flag,_EnableLogging
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	MainProcess
			CALL	ActLED_Process
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	TerminalMenu
			GOTO	MainCycle

;--------------------------------------------------------------------
MainProcessInit:
			MOVLW	_MP_Init
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MainProcess:
			MOVLW	_NumberOfMainProcessStates
			SUBWF	MainProcessState,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	MainProcessBranchError		; C=0 if (-)
			MOVF	MainProcessState,w
			MOVWF	OffsetL

			MOVLW	LOW	MainProcessBranchTable		;
			ADDWF	OffsetL,f
			MOVLW	HIGH	MainProcessBranchTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
MainProcessBranchTable:
_MP_Init		EQU	$-MainProcessBranchTable
			GOTO	MP_Init
_MP_HW_Test		EQU	$-MainProcessBranchTable
			GOTO	MP_HW_Test
_MP_PreFlightCheck	EQU	$-MainProcessBranchTable
			GOTO	MP_PreFlightCheck
_MP_ConfigError		EQU	$-MainProcessBranchTable
			GOTO	MP_ConfigError
_MP_CheckLineVoltage	EQU	$-MainProcessBranchTable
			GOTO	MP_CheckLineVoltage
_MP_RingDetect		EQU	$-MainProcessBranchTable
			GOTO	MP_RingDetect
_MP_WaitRingPause	EQU	$-MainProcessBranchTable
			GOTO	MP_WaitRingPause
_MP_OH_State		EQU	$-MainProcessBranchTable
			GOTO	MP_OH_State
_MP_PlayGreetingMessage	EQU	$-MainProcessBranchTable
			GOTO	MP_PlayGreetingMessage
_MP_PauseW		EQU	$-MainProcessBranchTable
			GOTO	MP_PauseW
_MP_GetExtensionNumber	EQU	$-MainProcessBranchTable
			GOTO	MP_GetExtensionNumber
;_MP_PauseA		EQU	$-MainProcessBranchTable
;			GOTO	MP_PauseA
_MP_PauseB		EQU	$-MainProcessBranchTable
			GOTO	MP_PauseB
_MP_DialExtensionNumber	EQU	$-MainProcessBranchTable
			GOTO	MP_DialExtensionNumber
_MP_DialOperatorNumber	EQU	$-MainProcessBranchTable
			GOTO	MP_DialOperatorNumber
_MP_HUP_State		EQU	$-MainProcessBranchTable
			GOTO	MP_HUP_State
MainProcessBranchTableEnd	EQU	$
_NumberOfMainProcessStates	EQU	MainProcessBranchTableEnd-MainProcessBranchTable
MainProcessBranchError:		
; System error
			MOVLW	_MP_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
MP_Init:
; change state
			MOVLW	_MP_HW_Test
			MOVWF	MainProcessState
; reset message address
			MOVLW	0x00
			CALL	SetMessageAddress
; 
			CALL	TestDTMF_GenInit
;
			CALL	SetActLED_Off
			RETURN
;--------------------------------------------------------------------
MP_HW_Test:
#if 1
; Check absense of RingDet signal
;			CALL	HW_RingDetect
			BTFSS	PORTA,_RingDet
			GOTO	MP_HW_TestFail	; active LOW
; Check absense of Est signal
			BTFSC	PORTA,_Est
			GOTO	MP_HW_TestFail	; active HIGH
; Check absense of BUSY signal
			BTFSC	PORTB,_BUSY_Det
			GOTO	MP_HW_TestFail	; active HIGH
#endif
MP_HW_TestOk:
; change state
			MOVLW	_MP_PreFlightCheck
			MOVWF	MainProcessState
			GOTO	MP_HW_TestRet
MP_HW_TestFail:
			GOTO	MP_HW_TestRet
MP_HW_TestRet:
			RETURN
;--------------------------------------------------------------------
; Verifies vital configuration parameters
MP_PreFlightCheck:
; $$$
;			GOTO	MP_PreFlightCheckErr
; change state
			CALL	MP_CheckLineVoltageInit
			GOTO	MP_PreFlightCheckRet
MP_PreFlightCheckErr:
; change state
			MOVLW	_MP_ConfigError
			MOVWF	MainProcessState
			GOTO	MP_PreFlightCheckRet
MP_PreFlightCheckRet:
			RETURN
;--------------------------------------------------------------------
MP_ConfigError:
			RETURN
;--------------------------------------------------------------------
MP_CheckLineVoltageInit:
; initialize ADC
			BCF	STATUS,RP1	; select bank 1
			BSF	STATUS,RP0
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0	; slect bank 0
; select ADC clock Fosc/32, channel 0, turn on ADC
			MOVLW	(1<<ADCS1)|(1<<ADON)
			MOVWF	ADCON0
; some delay about 12Tadc (about 115mks in our case) needed when switching channels
			GOTO	$+1
; 
			CALL	SetChkIntervalTimeout	; * modify later
			CALL	ClearElapsedTime
; change state
			MOVLW	_MP_CheckLineVoltage
			MOVWF	MainProcessState
; start ADC conversion
			BSF	ADCON0,GO
			RETURN
;--------------------------------------------------------------------
MP_CheckLineVoltage:
; check ADC operations
			BTFSC	ADCON0,NOT_DONE
			GOTO	MP_CheckLineVoltage01
; ADC conversion finished
			BSF	STATUS,RP0	; bank 1
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0	; bank 0
			MOVWF	ADC_DataL
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
; calculate line voltage
		MOVLW	(SourceVoltage200_Math>>8)
		MOVWF	PCLATH
			CALL	SourceVoltage200_Math
		MOVLW	(($+1)>>8)
		MOVWF	PCLATH
; verify line voltage
			MOVLW	_BorderVoltage
			SUBWF	LineVoltage,w
		BSF	Flag,_Success
		BTFSS	STATUS,C
		BCF	Flag,_Success	; LineVoltage>=_BorderVoltage
; update LED status accordingly
		BTFSS	Flag,_Success
		CALL	SetActLED_NotConnected
		BTFSC	Flag,_Success
		CALL	SetActLED_Ready
			CALL	MP_RingDetectInit
			GOTO	MP_CheckLineVoltageRet
MP_CheckLineVoltage01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_CheckLineVoltageRet
; timeout
		CALL	SetActLED_NotConnected
			CALL	MP_RingDetectInit
			GOTO	MP_CheckLineVoltageRet
; no ADC result during expected time
; HARWDWARE ERROR
			MOVLW	_ADC_TimeoutError
			GOTO	CriticalError
MP_CheckLineVoltageRet:
			RETURN
;--------------------------------------------------------------------
MP_RingDetectInit:
			CALL	DisablePlay
; set timeout for waitind between line voltage checking
			CALL	SetChkIntervalTimeout
			CALL	ClearElapsedTime
; change state
			MOVLW	_MP_RingDetect
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_RingDetect:
			CALL	HW_RingDetect
			BTFSS	STATUS,Z
			GOTO	MP_RingDetect01
; ring detected
; 
	movlw	'R'
	CALL	T_SendCharW
	movlw	'I'
	CALL	T_SendCharW
	movlw	'N'
	CALL	T_SendCharW
	movlw	'G'
	CALL	T_SendCharW
	CALL	T_DisplayCR_LF
			CALL	MP_WaitRingPauseInit
			GOTO	MP_RingDetectRet
MP_RingDetect01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_RingDetectRet
; no ring pulses presend during specified time
			CALL	MP_CheckLineVoltageInit
; change state
			MOVLW	_MP_CheckLineVoltage
			MOVWF	MainProcessState
			GOTO	MP_RingDetectRet
MP_RingDetectRet:
			RETURN
;--------------------------------------------------------------------
MP_WaitRingPauseInit:
			CALL	SetRingPauseWaitTimeout
			CALL	ClearElapsedTime
			CALL	SetActLED_Off
; change state
			MOVLW	_MP_WaitRingPause
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_WaitRingPause:
			CALL	HW_RingDetect
			BTFSC	STATUS,Z
			GOTO	MP_WaitRingPause01
; no ring
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_WaitRingPauseRet
; no ring pulses present during specified time
			CALL	MP_OH_StateInit
			GOTO	MP_WaitRingPauseRet
; ring pulse(s) present, wait further
MP_WaitRingPause01:
			CALL	ClearElapsedTime
			GOTO	MP_WaitRingPauseRet
MP_WaitRingPauseRet:
			RETURN
;--------------------------------------------------------------------
MP_OH_StateInit:
; occupy the phone line
			CALL	OH_On
			CALL	SetOH_Timeout
			CALL	ClearElapsedTime
			CALL	SetActLED_On
; change state
			MOVLW	_MP_OH_State
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_OH_State:
; wait for OH (line) to become active
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_OH_StateRet
; time finished
; change state
			CALL	PlayGreetingMessageInit0
			GOTO	MP_OH_StateRet
MP_OH_StateRet:
			RETURN
;--------------------------------------------------------------------
PlayGreetingMessageInit0:
			CLRF	CallAttemptsRetryCounter
PlayGreetingMessageInit1:
			INCF	CallAttemptsRetryCounter,f
			MOVLW	D'03'+1		; number of attempts to dial
			SUBWF	CallAttemptsRetryCounter,w
			BTFSS	STATUS,C
			GOTO	PlayGreetingMessageInitNxt
; out of attempts (>3)
			CALL	DisablePlay
; change state to HUP
			CALL	MP_HUP_StateInit
			GOTO	PlayGreetingMessageInitRet
PlayGreetingMessageInitNxt:
; start playing
			CALL	StartPlayL
; initialize
			CALL	SetMaxAllowedMessageTimeout
			CALL	ClearElapsedTime
			MOVLW	_MP_PlayGreetingMessage
			MOVWF	MainProcessState
PlayGreetingMessageInitRet:
			RETURN
;--------------------------------------------------------------------
MP_PlayGreetingMessage:
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	MP_PlayGreetingMessage01
; DTMF tone detected
; stop playing
			CALL	StopPlayL
			GOTO	GotDTMF_FirstDigit
;			GOTO	MP_PlayGreetingMessageRet
MP_PlayGreetingMessage01:
; check for end-of-message (EOM) marker
; note: EOM marker (active LOW) duration is about 15ms (for ISD1420 chip)
			BTFSS	PORTA,_RECLED
			GOTO	MP_PlayGreetingMessageEOM
; no EOM marker so far
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_PlayGreetingMessageRet
; time finished
			CALL	StopPlayL
; error - should not normally happen
; probably no voice chip present
			CALL	MP_PauseW_Init
			GOTO	MP_PlayGreetingMessageRet
MP_PlayGreetingMessageEOM:
			CALL	StopPlayL
			CALL	MP_PauseW_Init
			GOTO	MP_PlayGreetingMessageRet
MP_PlayGreetingMessageRet:

			RETURN
;--------------------------------------------------------------------
GotDTMF_FirstDigit:
; Read digit
			CALL	GetDTMF_w
			MOVWF	temp
; check for '*' (special case)
		MOVLW	0x0B	;'*'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	GotDTMF_FirstDigit01		; ignore first '*'
; check for '#' (special case)
		MOVLW	0x0C	;'#'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	GotDTMF_FirstDigit01		; ignore first '#'

; clear buffer
			MOVLW	NumberBuffer
			MOVWF	FSR
			MOVF	temp,w
			MOVWF	INDF
			INCF	FSR,f
			CLRF	INDF		; zero-termination
; set digits counter

			MOVLW	0x01
			MOVWF	DigitsCounter
; change state
			MOVLW	_MP_GetExtensionNumber
			MOVWF	MainProcessState
			CALL	SetNumberTimeoutCE
			RETURN
GotDTMF_FirstDigit01:
			GOTO	PlayGreetingMessageInit1
;--------------------------------------------------------------------
MP_PauseW_Init:
			CALL	SetPauseW_Timeout
			CALL	ClearElapsedTime
			CALL	SetActLED_Off
; change state
			MOVLW	_MP_PauseW
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_PauseW:
; Check BUSY signal
			BTFSC	PORTB,_BUSY_Det
			GOTO	MP_PauseW_Busy
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	MP_PauseW_01
; DTMF tone detected
		CALL	DisablePlay
		GOTO	GotDTMF_FirstDigit
MP_PauseW_01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_PauseW_Ret
; time finished
; 
#if 1
; logging
	MOVLW	'O'
	CALL	T_SendCharW
	MOVLW	'P'
	CALL	T_SendCharW
	MOVLW	'E'
	CALL	T_SendCharW
	MOVLW	'R'
	CALL	T_SendCharW
	CALL	T_DisplayCR_LF
#endif
	CALL	MP_DialOperatorNumberInit
			GOTO	MP_PauseW_Ret
; change state to HUP
MP_PauseW_Busy:
		CALL	DisablePlay
		CALL	DisplayBusy
			CALL	MP_HUP_StateInit
;			GOTO	MP_PauseW_Ret
MP_PauseW_Ret:
			RETURN
#if 0
;--------------------------------------------------------------------
MP_PauseA_Init:
			CALL	SetPauseA_Timeout
			CALL	ClearElapsedTime
			CALL	SetActLED_Off
; change state
			MOVLW	_MP_PauseA
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_PauseA:
; Check BUSY signal
			BTFSC	PORTB,_BUSY_Det
			GOTO	MP_PauseA_Busy
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	MP_PauseA_01
; DTMF tone detected

			GOTO	MP_PauseA_Ret
MP_PauseA_01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_PauseA_Ret
; time finished
			GOTO	MP_PauseA_Ret
; change state to HUP
MP_PauseA_Busy:
		CALL	DisplayBusy
			CALL	MP_HUP_StateInit
;			GOTO	MP_PauseA_Ret
MP_PauseA_Ret:
			RETURN
#endif
;--------------------------------------------------------------------
MP_GetExtensionNumberInit:
			MOVLW	NumberBuffer
			MOVWF	FSR
			CLRF	INDF

			CLRF	DigitsCounter
			CALL	SetNumberTimeoutCE
; change state
			MOVLW	_MP_GetExtensionNumber
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
DisplayBusy:
		MOVLW	'B'
		CALL	T_SendCharW
		MOVLW	'U'
		CALL	T_SendCharW
		MOVLW	'S'
		CALL	T_SendCharW
		MOVLW	'Y'
		CALL	T_SendCharW
		CALL	T_DisplayCR_LF
		RETURN
;--------------------------------------------------------------------
MP_GetExtensionNumber:
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	MP_GetExtensionNumber01
; DTMF tone detected
; read DTMF digit
			CALL	GetDTMF_w
		MOVWF	temp
; ignore '*'
		MOVLW	0x0B	; '*'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	MP_GetExtensionNumber01		; ignore '*'
		MOVF	temp,w
; place digit to number buffer
			CALL	PlaceDigitToNumberBuffer
			BTFSS	STATUS,Z
			GOTO	MP_GetExtensionNumberErr
; current digit placed to memory
; check for '#'
			SUBLW	0x0C	;'#'
			BTFSS	STATUS,Z
			GOTO	MP_GetExtensionNumber00a
; finish dialing
; terminate buffer properly (replace '#' by 0x00)
			MOVF	DigitsCounter,f
			BTFSC	STATUS,Z
			GOTO	MP_GetExtensionNumberErr
			DECF	DigitsCounter,f
		MOVLW	NumberBuffer
		ADDWF	DigitsCounter,w
		MOVWF	FSR
		CLRF	INDF
			GOTO	MP_GetExtensionNumber02
MP_GetExtensionNumber00a:
; verify if we have exact number of digits as specified by DigitsCounter
			MOVF	DigitsCounter,w
			SUBWF	NumberLength,w
			BTFSS	STATUS,Z
			GOTO	MP_GetExtensionNumber01
; we have exactly 'n' digits
		MOVLW	'='
		CALL	T_SendCharW
; change state
MP_GetExtensionNumber00:
			MOVLW	_MP_DialExtensionNumber
			MOVWF	MainProcessState
			GOTO	MP_GetExtensionNumberRet
MP_GetExtensionNumber01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_GetExtensionNumberRet
; time finished
MP_GetExtensionNumber02:
; check number validity
; DigitsCounter>0
			MOVF	DigitsCounter,f
			BTFSC	STATUS,Z
			GOTO	PlayGreetingMessageInit1	; empty number ;MP_GetExtensionNumberErr
; number is OK
			GOTO	MP_GetExtensionNumber00
MP_GetExtensionNumberRet:
			RETURN
MP_GetExtensionNumberErr:
			GOTO	MP_GetExtensionNumberRet
;--------------------------------------------------------------------
MP_DialExtensionNumber:
			CALL	ActLED_Off
			CALL	Delay200ms	; for indication
			CALL	ActLED_On
		CALL	Flash
			CALL	ActLED_Off
			CALL	AfterFlashWait
		MOVLW	NumberBuffer
		MOVWF	FSR
; dial extension number
MP_DialExtensionNumber01:
		MOVF	INDF,w
		BTFSC	STATUS,Z
		GOTO	MP_DialExtensionNumberFin
		CALL	TestDTMF_Gen		; dial current digit
	CALL	ConvertDialDigitToChar
	CALL	T_SendCharW
	CALL	Delay200ms
		INCF	FSR,f
		GOTO	MP_DialExtensionNumber01
; dialing finished
; change state
MP_DialExtensionNumberFin:
	CALL	T_DisplayCR_LF
#if DONOT_USE_BUSY
MP_DialExtensionNumberFin1:
		CALL	AfterFlashWait
		GOTO	MP_HUP_StateInit
#else
		GOTO	MP_PauseB_Init
#endif
		
;--------------------------------------------------------------------
; in: DigitsCounter
; in: W: DTMF digit
; out: zero flag is set if OK
; mod: FSR
PlaceDigitToNumberBuffer:
			MOVWF	temp
			MOVLW	NumberBuffer
			ADDWF	DigitsCounter,w
			MOVWF	FSR
; check range
			MOVLW	NumberBuffer+_NumberBufferLength
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	PlaceDigitToNumberBufferErr	; FSR>=nn
			MOVF	temp,w
			MOVWF	INDF
			INCF	FSR,f
			CLRF	INDF	; terminate buffer
; inc DigitsCounter
			INCF	DigitsCounter,f
; restore digit
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
PlaceDigitToNumberBufferErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
MP_DialOperatorNumberInit:
; change state
			MOVLW	_MP_DialOperatorNumber
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
#if 0
; wait time after flash
AfterflashDelay:
		CALL	Delay200ms
		CALL	Delay200ms
		CALL	Delay200ms
		CALL	Delay200ms
		GOTO	Delay200ms
#endif

;--------------------------------------------------------------------
MP_DialOperatorNumber:
			CALL	ActLED_On
		CALL	Flash
			CALL	ActLED_Off
			CALL	AfterFlashWait
; dial operator number
		MOVLW	_EEi_OperatorNumber
		MOVWF	iEE_Address
MP_DialOperatorNumber01:
		CALL	IntEE_Read
		IORLW	0x00		; zero-term
		BTFSC	STATUS,Z
		GOTO	MP_DialOperatorNumberFin
		CALL	ConvertDialCharToDigit
		CALL	TestDTMF_Gen		; dial current digit
	CALL	ConvertDialDigitToChar
	CALL	T_SendCharW
	CALL	Delay200ms
		CALL	IncEE_Address
		MOVF	iEE_Address,f
		BTFSS	STATUS,Z
		GOTO	MP_DialOperatorNumber01
; critical error
; $$$
MP_DialOperatorNumberFin:
	CALL	T_DisplayCR_LF
; change state
#if DONOT_USE_BUSY
		GOTO	MP_DialExtensionNumberFin1
#else
		GOTO	MP_PauseB_Init
#endif
;--------------------------------------------------------------------
MP_PauseB_Init:
			CALL	SetPauseA_Timeout
			CALL	ClearElapsedTime
			CALL	SetActLED_Off
; change state
			MOVLW	_MP_PauseB
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_PauseB:
; Check BUSY signal
			BTFSC	PORTB,_BUSY_Det
			GOTO	MP_PauseB_Busy
; check DTMF presense
			CALL	CheckDTMF_Presense
; ignore DTMF in this case
; 			BTFSS	STATUS,Z
			GOTO	MP_PauseB_01
;# DTMF tone detected
;			GOTO	MP_PauseB_Ret
MP_PauseB_01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_PauseB_Ret
; time finished
			GOTO	MP_PauseB_Voice
MP_PauseB_Busy:
		CALL	DisplayBusy
			CALL	Flash
; wait 1.4 sec
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
MP_PauseB_Voice:
			GOTO	MP_HUP_StateInit
MP_PauseB_Ret:
			RETURN
;--------------------------------------------------------------------
MP_HUP_StateInit:
; set phone line free
			CALL	OH_Off
			CALL	SetHUP_Timeout
			CALL	ClearElapsedTime
			CALL	SetActLED_Off
; change state
			MOVLW	_MP_HUP_State
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_HUP_State:
; wait for OH (line) to become active
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_HUP_StateRet
; time finished
			CALL	MP_CheckLineVoltageInit
			GOTO	MP_HUP_StateRet
MP_HUP_StateRet:
			RETURN
;--------------------------------------------------------------------
; Detects presense of Ring voltage (output is active LOW)
; out: zero flag is set if Ring detected
HW_RingDetect:
			BCF	STATUS,Z
			BTFSS	PORTA,_RingDet
			BSF	STATUS,Z
			BTFSS	STATUS,Z
			RETLW	0xFF		; not detected
; first pulse detected
			CLRF	TempByte2
			MOVLW	D'20'		; in ms
			MOVWF	TempByte1
HW_RingDetect02:
			CALL	HW_RingDetect01
			BTFSC	STATUS,Z
			INCF	TempByte2,f
		DECFSZ	TempByte1,f
		GOTO	HW_RingDetect02
; check result
			MOVLW	D'2'		; 2ms active during 20ms
			SUBWF	TempByte2,w
			BTFSS	STATUS,C
			GOTO	HW_RingDetectNone	; <2
; >=
HW_RingDetect02a:
			BSF	STATUS,Z
			RETLW	0x00	; success
HW_RingDetectNone:
			BCF	STATUS,Z
			RETLW	0xFF	; success

;--------------------------------------------------------------------
; out: zero flag is set if active level detected (during about 1ms)
_MaxTempCount		EQU	D'100'
HW_RingDetect01:
			BSF	Flag,_RingTest
			MOVLW	_MaxTempCount
			MOVWF	TempByte0
HW_RingDetect01a:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			BTFSC	PORTA,_RingDet
			BCF	Flag,_RingTest		; reset flag
			NOP
			DECFSZ	TempByte0,f
			GOTO	HW_RingDetect01a		; *11
			BCF	STATUS,Z
		BTFSC	Flag,_RingTest
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone detected (for minimum required duration)
_DTMF_MinimumTimeout	EQU	D'2000'
CheckDTMF_Presense:
			MOVLW	HIGH	_DTMF_MinimumTimeout
			MOVWF	DropoutTimeH
			MOVLW	LOW	_DTMF_MinimumTimeout
			MOVWF	DropoutTimeL
CheckDTMF_Presense01:
			CLRWDT
			BTFSS	PORTA,_Est
			GOTO	CheckDTMF_PresenseRetNone

			DECF	DropoutTimeL,f
			INCF	DropoutTimeL,w
			BTFSC	STATUS,Z
			DECF	DropoutTimeH,f
; check for 0xFFFF
			INCF	DropoutTimeL,w
			BTFSS	STATUS,Z
			GOTO	CheckDTMF_Presense01
			INCF	DropoutTimeH,w
			BTFSS	STATUS,Z
			GOTO	CheckDTMF_Presense01
; timeout
CheckDTMF_PresenseRetOk:
			BSF	STATUS,Z
			RETLW	0x00	; success
CheckDTMF_PresenseRetNone:
			BCF	STATUS,Z
			RETLW	0xFF	; not detected

;--------------------------------------------------------------------
; out: W=gigit ('1'=0x01,.. '9'=0x09,'0'=0x0A,'*'=0x0B, '#'=0x0C)
; wait until any key pressed
GetDTMF_w:
			BTFSS	PORTA,_Est
			GOTO	GetDTMF_w		; nothing detected - wait
; current digit detected - remember it
; tone detected
			BCF	RAMportC,_DTMF_ACK
			CALL	UpdatePortC

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRF	CurrentDigit,f
GetDTMF_w00a:
			BSF	RAMportC,_DTMF_ACK
			CALL	UpdatePortC
			BTFSC	PORTB,_DTMF_SD
			BSF	CurrentDigit,7
			BCF	RAMportC,_DTMF_ACK
			CALL	UpdatePortC
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit

; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
_DTMF_DropoutTimeout	EQU	D'3636'*2
GetDTMF_w01a:
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	DropoutTimeH
			MOVLW	LOW	_DTMF_DropoutTimeout
			MOVWF	DropoutTimeL
GetDTMF_w01:
			CLRWDT
			BTFSC	PORTA,_Est
			GOTO	GetDTMF_w01a

			DECF	DropoutTimeL,f
			INCF	DropoutTimeL,w
			BTFSC	STATUS,Z
			DECF	DropoutTimeH,f
; check for 0xFFFF
			INCF	DropoutTimeL,w
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
			INCF	DropoutTimeH,w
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
DisablePlay:
			MOVLW	(1<<_NotREC)|(1<<_NotPLAYE)|(1<<_NotPLAYL)
			IORWF	RAMportE,f
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StartPlayL:
			CALL	DisablePlay
			BCF	RAMportE,_NotPLAYL
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StopPlayL:
			CALL	DisablePlay
			BSF	RAMportE,_NotPLAYL
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StartPlay:
			CALL	DisablePlay
			BCF	RAMportE,_NotPLAYE
			CALL	UpdatePortE
			GOTO	$+1
			BSF	RAMportE,_NotPLAYE
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StopPlay:
			CALL	DisablePlay
; activate LEVEL
			BCF	RAMportE,_NotPLAYL
			CALL	UpdatePortE
			GOTO	$+1
; deactivate LEVEL
			BSF	RAMportE,_NotPLAYE
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StartRecord:
			CALL	DisablePlay
			BCF	RAMportE,_NotREC
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StopRecord:
			GOTO	DisablePlay

;--------------------------------------------------------------------
; in: W: address for voice chip
SetMessageAddress:
			MOVWF	RAMportD
			MOVWF	PORTD
			RETURN
;--------------------------------------------------------------------
; in: W: Error code
CriticalError:
			MOVWF	ErrorCode
; print error code to terminal
		  	CALL	InitSerialTX
			CALL	InitSerialRX

			MOVLW	CR
			CALL	T_SendCharW
			MOVLW	LF
			CALL	T_SendCharW
			MOVLW	'E'
			CALL	T_SendCharW
			MOVLW	'r'
			CALL	T_SendCharW
			MOVLW	'r'
			CALL	T_SendCharW
			MOVLW	'o'
			CALL	T_SendCharW
			MOVLW	'r'
			CALL	T_SendCharW
			MOVLW	':'
			CALL	T_SendCharW
			MOVLW	' '
			CALL	T_SendCharW

			MOVF	ErrorCode,w
			CALL	DisplayHexValue

			MOVLW	D'20'
			MOVWF	LED_FlashCounter
CriticalError01:
			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			DECFSZ	LED_FlashCounter,f
			GOTO	CriticalError01

			GOTO	ResetVector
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
			GOTO	T_SendCharW

;--------------------------------------------------------------------
SetActLED_On:
			MOVLW	_ActLED_On
			MOVWF	ActLED_State
			RETURN
;--------------------------------------------------------------------
SetActLED_Off:
			MOVLW	_ActLED_Off
			MOVWF	ActLED_State
			RETURN
;--------------------------------------------------------------------
SetActLED_NotConnected:
			MOVLW	_ActLED_NotConnected
			MOVWF	ActLED_State
			RETURN
;--------------------------------------------------------------------
SetActLED_Ready:
			MOVLW	_ActLED_Ready
			MOVWF	ActLED_State
			RETURN
;--------------------------------------------------------------------
SetActLED_Ringing:
			MOVLW	_ActLED_Ringing
			MOVWF	ActLED_State
			RETURN
;--------------------------------------------------------------------
ActLED_ProcessInit:
			MOVLW	_ActLED_Off
			MOVWF	ActLED_State
			MOVLW	_ActLED_On
			MOVWF	ActLED_StatePrev
			RETURN
;--------------------------------------------------------------------
ActLED_Process:
			MOVF	ActLED_StatePrev,w
			SUBWF	ActLED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateActLED_01

			CALL	IncActLED_ElapsedTime
			CALL	ActLED_TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ToggleActLED_T
			RETURN
; force immediate update on status change
UpdateActLED_01:
			MOVF	ActLED_State,w
			MOVWF	ActLED_StatePrev
;--------------------------------------------------------------------
ToggleActLED_T:
			CALL	ClearActLED_ElapsedTime
			MOVLW	(1<<_ActLED)
			XORWF	RAMportB,f
			CALL	UpdatePortB

			BTFSS	RAMportB,_ActLED
			CALL	SetActLED_OffTimeout
			BTFSC	RAMportB,_ActLED
			CALL	SetActLED_OnTimeout
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OffTimeout:
; check ActLED_State range
			MOVLW	_MaxActLED_State
; *3 (G,H,L)
			SUBWF	ActLED_State,w
			BTFSC	STATUS,C
			GOTO	SetActLED_OffTimeout_Err	; state>=max

			MOVF	ActLED_State,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
			ADDWF	OffsetL,f

			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OffTimeoutBR
			MOVWF	ActLED_TimeoutL
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OffTimeoutBR
			MOVWF	ActLED_TimeoutH
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OffTimeoutBR
			MOVWF	ActLED_TimeoutG
			RETURN
SetActLED_OffTimeoutBR:
			MOVLW	LOW	ActLED_OffTable		;
			ADDWF	OffsetH,f
			MOVLW	HIGH	ActLED_OffTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetH,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
ActLED_OffTable:
_ActLED_Off		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0xFF
			RETLW	0xFF
_ActLED_Ready		EQU	($-ActLED_OffTable)/3
			RETLW	0x00
			RETLW	0xFF
			RETLW	0x00
_ActLED_Ringing		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x09
			RETLW	0x00
_ActLED_On		EQU	($-ActLED_OffTable)/3
			RETLW	0x60
			RETLW	0x00
			RETLW	0x00
_ActLED_Play		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x20
			RETLW	0x00
_ActLED_NotConnected	EQU	($-ActLED_OffTable)/3
			RETLW	0x00
			RETLW	0xFF
			RETLW	0x00
_MaxActLED_State	EQU	($-ActLED_OffTable)/3


;--------------------------------------------------------------------
SetActLED_OffTimeout_Err:
; $$$ to do
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OnTimeout:
; check ActLED_State range
			MOVLW	_MaxActLED_State
; *3 (L,H,G)
			SUBWF	ActLED_State,w
			BTFSC	STATUS,C
			GOTO	SetActLED_OnTimeout_Err	; state>=max

			MOVF	ActLED_State,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
			ADDWF	OffsetL,f

			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OnTimeoutBR
			MOVWF	ActLED_TimeoutL
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OnTimeoutBR
			MOVWF	ActLED_TimeoutH
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OnTimeoutBR
			MOVWF	ActLED_TimeoutG
			RETURN
SetActLED_OnTimeoutBR:
			MOVLW	LOW	ActLED_OnTable		;
			ADDWF	OffsetH,f
			MOVLW	HIGH	ActLED_OnTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetH,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
ActLED_OnTable:
;_ActLED_Off		EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x03
			RETLW	0x00
;_ActLED_Ready		EQU	($-ActLED_OnTable)/3
			RETLW	0x80
			RETLW	0x00
			RETLW	0x00
;_ActLED_Ringing	EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x09
			RETLW	0x00
;_ActLED_On		EQU	($-ActLED_OnTable)/3
			RETLW	0x00
			RETLW	0x3F
			RETLW	0x00
;_ActLED_Play		EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x20
			RETLW	0x00
;_ActLED_NotConnected	EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x1F
			RETLW	0x00

;--------------------------------------------------------------------
SetActLED_OnTimeout_Err:
; $$$ to do
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearActLED_ElapsedTime:
			CLRF	ActLED_ElapsedTimeG
			CLRF	ActLED_ElapsedTimeH
			CLRF	ActLED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncActLED_ElapsedTime:
			INCFSZ	ActLED_ElapsedTimeL,f
			GOTO	ActLED_IE0
			INCFSZ	ActLED_ElapsedTimeH,f
			GOTO	IncActLED_ElapsedTimeRet
			INCF	ActLED_ElapsedTimeG,f
			RETURN
ActLED_IE0:
			GOTO	IncActLED_ElapsedTimeRet
IncActLED_ElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
ActLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ActLED_TimeoutG,w		;
			SUBWF	ActLED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	ActLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ActLED_TimeoutH,w		;
			SUBWF	ActLED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	ActLED_TE_TimeoutL
; Compare lower bytes
			MOVF	ActLED_TimeoutL,W		;
			SUBWF	ActLED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	ActLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
;ActLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ActLED_TE_TimeoutG:
			GOTO	$+1
			GOTO	$+1
ActLED_TE_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	ActLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ActLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
_NumberTimeout	EQU	0xFFFF
SetNumberTimeoutCE:
			CALL	ClearElapsedTime
			MOVLW	0x02
			MOVWF	TimeoutG
			MOVLW	HIGH	_NumberTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_NumberTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_RingPauseWaitTimeout	EQU	0x1000
SetRingPauseWaitTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_RingPauseWaitTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_RingPauseWaitTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_OH_Timeout		EQU	D'50000'	; about 1 sec
SetOH_Timeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_OH_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_OH_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_HUP_Timeout		EQU	0xFFFF
SetHUP_Timeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_HUP_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_HUP_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
SetMaxAllowedMessageTimeout:
_MaxAllowedMessageTimeoutG	EQU	0x0B
_MaxAllowedMessageTimeout	EQU	0x1C60	; =D'24272'*30 (for about 30 seconds)
			MOVLW	_MaxAllowedMessageTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_MaxAllowedMessageTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_MaxAllowedMessageTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
SetPauseW_Timeout:
_PauseW_TimeoutG	EQU	0x01
_PauseW_Timeout		EQU	0x8000
			MOVLW	_PauseW_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_PauseW_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_PauseW_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
SetPauseA_Timeout:
			GOTO	SetPauseW_Timeout
;--------------------------------------------------------------------
_ChkIntervalTimeoutG	EQU	0x00
_ChkIntervalTimeout	EQU	0x0800
SetChkIntervalTimeout:
			MOVLW	_ChkIntervalTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ChkIntervalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ChkIntervalTimeout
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
			GOTO	IncElapsedTime01
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IncElapsedTime01:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutL
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
;Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_TimeoutG:
			GOTO	$+1
			GOTO	$+1
TE_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
#include	"s877hw.asm"
;--------------------------------------------------------------------
;#include	"pcf8583.asm"
;--------------------------------------------------------------------
#include	"iEE_pars.asm"
;--------------------------------------------------------------------
#include	"eeprom.asm"

;--------------------------------------------------------------------
IncEE_Address:
			INCF	iEE_Address,f
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data on serial port detected
DetectTerminalActivity:
			CALL	CheckRX_Status
			BTFSS	STATUS,Z
			GOTO	DetectTerminalActivityNone	; data not ready
; read char (and ignore it)
			CALL	ReceiveByte
DetectTerminalActivityOk:
			BSF	STATUS,Z
			RETLW	0xFF
DetectTerminalActivityNone:
			BCF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
TerminalMenu:
			CALL	ActLED_On
; Display welcome message
			MOVLW	HIGH	ID_String
			MOVWF	DataSetAddrH
			MOVLW	LOW	ID_String
			MOVWF	DataSetAddrL
			MOVLW	_ID_StringLength
			MOVWF	DataSetLength
			CALL	DisplayMessage
TerminalActivityDetected00:
; Display prompt
			CALL	T_DisplayCR_LF
			MOVLW	'>'
			CALL	T_SendCharW
			MOVLW	' '
			CALL	T_SendCharW
; enter user text to buffer
			MOVLW	TerminalTextBuffer
			MOVWF	FSR
TerminalActivityDetected01:
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinT	; timeout
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinESC
			MOVF	TempChar,w
			SUBLW	CR
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinCR
			MOVF	TempChar,w
			SUBLW	BS
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedBS
			MOVF	TempChar,w
			CALL	VerifyChar
			BTFSS	STATUS,Z
			GOTO	TerminalActivityDetected01

			CALL	T_SendCharW
; place current char to buffer
			MOVF	TempChar,w
			MOVWF	INDF
			INCF	FSR,f
; verify range
		MOVLW	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR,w
TerminalActivityDetected02:
		BNC	TerminalActivityDetected02a
; buffer overflow (>=max)
		CLRF	INDF
		DECF	FSR,f

		MOVLW	0x08
		CALL	T_SendCharW
		MOVLW	' '
		CALL	T_SendCharW
		MOVLW	0x08
		CALL	T_SendCharW
TerminalActivityDetected02a:
		
			GOTO	TerminalActivityDetected01
TerminalActivityDetectedBS:
; verify range
		MOVLW	(TerminalTextBuffer+0x00)
		SUBWF	FSR,w
		BTFSC	STATUS,Z
		GOTO	TerminalActivityDetectedBS2		; first position - do nothing
TerminalActivityDetectedBS1:
		MOVF	FSR,W
		DECF	FSR,f

		MOVLW	0x08
		CALL	T_SendCharW
		MOVLW	' '
		CALL	T_SendCharW
		MOVLW	0x08
		CALL	T_SendCharW
TerminalActivityDetectedBS2:
			GOTO	TerminalActivityDetected01
			
TerminalActivityDetectedFinCR:
			CLRF	INDF
			INCF	FSR,f
; display string number
;$$$$$$
			CALL	T_DisplayCR_LF

			MOVLW	TerminalTextBuffer
			MOVWF	FSR
		MOVLW	GetCommandNumber>>8
		MOVWF	PCLATH
			CALL	GetCommandNumber
			MOVWF	temp
		MOVLW	($+1)>>8
		MOVWF	PCLATH
			MOVLW	0xFF
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_001
; unrecognized command
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	DataSetAddrL
			MOVLW	_UnrecognizedCommandMessageLen
			MOVWF	DataSetLength
			CALL	DisplayMessage
			GOTO	TerminalActivityDetectedFin
; valid command detected
TAD_001:
#if 1
; display command code
;;			MOVF	temp,w
;;			CALL	DisplayHexValue
;;			CALL	T_DisplayCR_LF
#endif
			MOVLW	_HelpNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_002
; show help
			GOTO	TAD_003a
TAD_002:
			MOVLW	_QuestionNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_003
; show help
TAD_003a:
			MOVLW	HIGH	HelpCommandMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	HelpCommandMessage
			MOVWF	DataSetAddrL
			MOVLW	_HelpCommandMessageLen
			MOVWF	DataSetLength
			CALL	DisplayMessage
			GOTO	TerminalActivityDetectedFin
TAD_003:
			MOVLW	_VerNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_004
; show version
			CALL	T_ShowVersion
			GOTO	TerminalActivityDetectedFin
TAD_004:
#if 1
			MOVLW	_SetNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_005
; 'set' command
; update pointer to beginning address of the parameter
; check if we have valid delimeter (' ')
		DECF	FSR,f
		MOVF	INDF,w
		INCF	FSR,f
		SUBLW	' '
		BTFSS	STATUS,Z
		GOTO	TAD004a
; we have valid delimeter (space)
		MOVLW	GetParameterProperties>>8
		MOVWF	PCLATH
			CALL	GetParameterProperties
			MOVWF	temp
		MOVLW	($+1)>>8
		MOVWF	PCLATH
			MOVLW	0xFF
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	TAD004b
; parameter name successfully recognized
; 'set' command
#if 1
; check if we have valid delimeter ('=')
		DECF	FSR,f
		MOVF	INDF,w
		INCF	FSR,f
		SUBLW	'='
		BTFSS	STATUS,Z
		GOTO	TAD004c
; parse parameter value and write to EEPROM if success
	MOVF	temp,w
;	CALL	DisplayHexValueT
		CALL	ParseTermParam
		BTFSC	STATUS,Z
		GOTO	TAD004d
#endif
;	MOVFF	EE_Address,WREG
;	CALL	DisplayHexValueT
;	MOVFF	ParameterType,WREG
;	CALL	DisplayHexValueT
		MOVLW	PrintOkMessage>>8
		MOVWF	PCLATH
			CALL	PrintOkMessage
		MOVLW	($+1)>>8
		MOVWF	PCLATH
			GOTO	TerminalActivityDetectedFin
TAD004d:	; error parsing command parameter name
TAD004c:	; '=' symbol expected
TAD004a:	; space symbol expected
TAD004b:	; unrecognized parameter
			CALL	PrintErrorMessage
			GOTO	TerminalActivityDetectedFin
TAD_005:
#endif
			MOVLW	_TestNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_006
; TEST
			CALL	T_Test
			GOTO	TerminalActivityDetectedFin
TAD_006:
			MOVLW	_ShowNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_007
; 'show' command
#if 1
; check if we have valid delimeter (' ')
		DECF	FSR,f
		MOVF	INDF,w
		INCF	FSR,f
		SUBLW	' '
		BTFSS	STATUS,Z
		GOTO	TAD005a
			MOVLW	(GetParameterProperties>>8)
			MOVWF	PCLATH
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	($+1)>>8
			MOVWF	PCLATH

			MOVLW	0xFF
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	TAD005b
; parameter name successfully recognized
		MOVLW	(PrintParameterProperties>>8)
		MOVWF	PCLATH
			MOVF	temp,w
			CALL	PrintParameterProperties
		MOVLW	($+1)>>8
		MOVWF	PCLATH
#endif
			GOTO	TerminalActivityDetectedFin
TAD005a:	; ' ' expected
;
TAD005b:	; error parsing command parameter name
;;			CALL	PrintErrorMessage
			GOTO	TerminalActivityDetectedFin
TAD_007:
			MOVLW	_PlayNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_008
; 'play'
 			CALL	StartPlay
			GOTO	TerminalActivityDetectedFin
TAD_008:
			MOVLW	_RecNum
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	TAD_009
; 'record'
			MOVLW	HIGH	StartRecordMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	StartRecordMessage
			MOVWF	DataSetAddrL
			MOVLW	_StartRecordMessageLength
			MOVWF	DataSetLength
			CALL	DisplayMessage

			CALL	GetByteFromTerm
			SUBLW	CR
			BTFSS	STATUS,Z
			GOTO	TAD_009a
; starting recording
			MOVLW	HIGH	RecordingMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	RecordingMessage
			MOVWF	DataSetAddrL
			MOVLW	_RecordingMessageLength
			MOVWF	DataSetLength
			CALL	DisplayMessage

 			CALL	StartRecord
			CALL	GetByteFromTerm
 			CALL	StopRecord
TAD_009a:

			GOTO	TerminalActivityDetectedFin
TAD_009:
TerminalActivityDetectedFin:
			GOTO	TerminalActivityDetected00
TerminalActivityDetectedFinT:
; timeout
TerminalMenuExit:
TerminalActivityDetectedFinESC:
; Display rebooting message
			MOVLW	HIGH	RebootingMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	RebootingMessage
			MOVWF	DataSetAddrL
			MOVLW	_RebootingMessageLength
			MOVWF	DataSetLength

			CALL	DisplayMessage

			GOTO	ResetVector
;			RETURN
;--------------------------------------------------------------------
; Terminal Test menu
; ESC-exit
T_Test:
; Display test menu
			MOVLW	HIGH	TerminalTestMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	TerminalTestMessage
			MOVWF	DataSetAddrL
			MOVLW	_TerminalTestMessageLength
			MOVWF	DataSetLength
			CALL	DisplayMessage
T_TestLoop:
			CALL	T_GetCharW
			MOVWF	temp
; 'H' - OH
			MOVLW	'H'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_TestLoop01
; 
			CALL	ToggleOH
; update LED accordingly
			BTFSS	RAMportB,_OH_Out
			CALL	ActLED_Off
			BTFSC	RAMportB,_OH_Out
			CALL	ActLED_On

			GOTO	T_TestLoopNext
T_TestLoop01:
; 'L' - LED
			MOVLW	'L'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_TestLoop02
; 
			CALL	ToggleLED
			GOTO	T_TestLoopNext
T_TestLoop02:
; 'F' - Flash
			MOVLW	'F'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_TestLoop03
; 
			CALL	ActLED_On
			CALL	Flash
			CALL	ActLED_Off
			GOTO	T_TestLoopNext
T_TestLoop03:
; 'D' - DTMF Presense
			MOVLW	'D'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_TestLoop04
; Check and display DTMF digits if detected
T_TestLoop03a:
		CLRWDT
; exit on any key pressed
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	T_TestLoop03_Fin
		CALL	CheckDTMF_Presense
		BTFSS	STATUS,Z
		GOTO	T_TestLoop03a
		CALL	GetDTMF_w
		CALL	ConvertDialDigitToChar
		CALL	T_SendCharW
			GOTO	T_TestLoop03a
T_TestLoop03_Fin:
			CALL	T_GetCharW
			GOTO	T_TestLoopNext
T_TestLoop04:
; 'A' - ADC test
			MOVLW	'A'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_TestLoop05
T_TestLoop04a:
			CLRWDT
; exit on any key pressed
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	T_TestLoop04_Fin

; Check and display ADC data (hex)
		MOVLW	(GetADC_DataTest>>8)
		MOVWF	PCLATH
			CALL	GetADC_DataTest
		MOVLW	($+1)>>8
		MOVWF	PCLATH
			MOVF	ADC_DataH,w
			CALL	DisplayHexValue
			MOVF	ADC_DataL,w
			CALL	DisplayHexValue
		MOVLW	' '
		CALL	T_SendCharW
			MOVLW	(SourceVoltage200_Math>>8)
			MOVWF	PCLATH
			CALL	SourceVoltage200_Math
		MOVLW	(($+1)>>8)
		MOVWF	PCLATH

		MOVF	LineVoltage,w
		CALL	DisplayHexValue
			CALL	T_DisplayCR_LF
			GOTO	T_TestLoop04a
T_TestLoop04_Fin:
			GOTO	T_TestLoop03_Fin	;
T_TestLoop05:
; '0'..'9' - DTMF Gen
			MOVF	temp,w
			CALL	ConvertDialCharToDigit
			BTFSC	STATUS,Z
			GOTO	T_TestLoop06
; valid digit
		MOVF	temp,w
		CALL	T_SendCharW
			CALL	ConvertDialCharToDigit
			CALL	TestDTMF_Gen

			GOTO	T_TestLoopNext
T_TestLoop06:
; check for ESC (exit)
			MOVLW	ESC
			SUBWF	temp,w
			BTFSS	STATUS,Z
T_TestLoopNext:
			GOTO	T_TestLoop
			RETURN
;--------------------------------------------------------------------
ToggleOH:
			MOVLW	(1<<_OH_Out)
			XORWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ToggleLED:
			MOVLW	(1<<_ActLED)
			XORWF	RAMportB,f
			GOTO	UpdatePortB
;--------------------------------------------------------------------
FlashDelay:
; 2738=182*15+8
			MOVLW	D'182'
			MOVWF	DelayValueL
FlashDelay01:
			CLRWDT
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	FlashDelay01
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN
;--------------------------------------------------------------------
SetFlashTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
; Read data from EEPROM
		MOVLW	_EEi_FlashTime+0	; HIGH
		MOVWF	iEE_Address
		CALL	IntEE_Read
			MOVWF	TimeoutH
		MOVLW	_EEi_FlashTime+1	; LOW
		MOVWF	iEE_Address
		CALL	IntEE_Read
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
Flash:
			CALL	SetFlashTimeout
			CALL	ClearElapsedTime
			CALL	OH_Off
FlashLoop:
			CLRWDT
			CALL	FlashDelay
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	FlashLoopFin
			GOTO	FlashLoop
FlashLoopFin:
			CALL	OH_On
			RETURN
;--------------------------------------------------------------------
SetFlashWaitTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
; Read data from EEPROM
		MOVLW	_EEi_FlashWait+0	; HIGH
		MOVWF	iEE_Address
		CALL	IntEE_Read
			MOVWF	TimeoutH
		MOVLW	_EEi_FlashWait+1	; LOW
		MOVWF	iEE_Address
		CALL	IntEE_Read
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
AfterFlashWait:
			CALL	SetFlashWaitTimeout
			CALL	ClearElapsedTime
AfterFlashWaitLoop:
			CLRWDT
			CALL	FlashDelay
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	AfterFlashWaitLoopFin
			GOTO	AfterFlashWaitLoop
AfterFlashWaitLoopFin:
			RETURN

;--------------------------------------------------------------------
; in: FSR - string address
; in: iEE_Address
; in: ParameterType
; result: writes parsed value to EEPROM (if success)
; out: zero flag is set if error
ParseTermParam:
; check parameter type (bits 7..4)
			MOVF	ParameterType,w
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,f

			MOVLW	TYPE_BYTE
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ParseTermParamByte
			MOVLW	TYPE_WORD
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ParseTermParamWord
			MOVLW	TYPE_STRING
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ParseTermParamString
			GOTO	ParseTermParamRetErr
ParseTermParamByte:
; init
			CLRF	Digit8
ParseTermParamByteLoop:
			MOVF	INDF,w
			INCF	FSR,f
			IORLW	0x00	; check w
			BTFSC	STATUS,Z
			GOTO	ParseTermParamByteOk
			CALL	ParseParamDecimal8
			BTFSC	STATUS,Z
			GOTO	ParseTermParamRetErr
			GOTO	ParseTermParamByteLoop
ParseTermParamByteOk:
			MOVF	Digit8,w
			CALL	IntEE_Write
;	CALL	T_DisplayCR_LF
;	MOVF	Digit8,w
;	CALL	DisplayHexValue
;	CALL	T_DisplayCR_LF
			GOTO	ParseTermParamRetOk
ParseTermParamWord:
; init
			CLRF	Hex16H
			CLRF	Hex16L
ParseTermParamWordLoop:
			MOVF	INDF,w
			INCF	FSR,f
			IORLW	0x00	; check w
			BTFSC	STATUS,Z
			GOTO	ParseTermParamWordOk
			CALL	ParseParamDecimal16
			BTFSC	STATUS,Z
			GOTO	ParseTermParamRetErr
			GOTO	ParseTermParamWordLoop
ParseTermParamWordOk:
			MOVF	Hex16H,w
			CALL	IntEE_Write
			INCF	iEE_Address,f
			MOVF	Hex16L,w
			CALL	IntEE_Write
;	CALL	T_DisplayCR_LF
;	MOVF	Hex16H,w
;	CALL	DisplayHexValue
;	MOVF	Hex16L,w
;	CALL	DisplayHexValue
;	CALL	T_DisplayCR_LF
			GOTO	ParseTermParamRetOk
ParseTermParamString:
; verify string length
			MOVF	ParameterType,w
			ANDLW	0x0F
			MOVWF	StringLength
; Keep FSR
			MOVF	FSR,w
			MOVWF	KeepFSR
ParseTermParamString01:
			MOVF	INDF,w
			INCF	FSR,f
			IORLW	0x00
			BTFSC	STATUS,Z
			GOTO	ParseTermParamString02
			DECF	StringLength,f
			BTFSC	STATUS,Z
			GOTO	ParseTermParamRetErr	; too long string
			GOTO	ParseTermParamString01
; string length verified
ParseTermParamString02:
; Restore FSR2
			MOVF	KeepFSR,w
			MOVWF	FSR
; write string to EEPROM
ParseTermParamString03:	
			MOVF	INDF,w
			INCF	FSR,f
			CALL	IntEE_Write
			IORLW	0x00
			BTFSC	STATUS,Z
			GOTO	ParseTermParamString04
; inc iEE_Address
			CALL	IncEE_Address
			GOTO	ParseTermParamString03
ParseTermParamString04:
			GOTO	ParseTermParamRetOk
ParseTermParamRetErr:
			BSF	STATUS,Z
			RETLW	0x00
ParseTermParamRetOk:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Hex16H, Hex16L
; mod: BinH, BinL
ParseParamDecimal16:
			CALL	ConvertCharToHex
			BTFSC	STATUS,Z
			GOTO	PNR_ParseParamDecimal16_Err
			MOVWF	temp
; check range
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	PNR_ParseParamDecimal16_Nxt	; temp<10 (0..9)
; range error
			GOTO	PNR_ParseParamDecimal16_Err
PNR_ParseParamDecimal16_Nxt:
; Param*=D'10'
		MOVF	Hex16H,w
		MOVWF	BinH
		MOVF	Hex16L,w
		MOVWF	BinL
; *2*2*2
		BCF	STATUS,C
		RLF	Hex16L,f
		RLF	Hex16H,f
		BTFSC	STATUS,C
		GOTO	PNR_ParseParamDecimal16_Overflow
		BCF	STATUS,C
		RLF	Hex16L,f
		RLF	Hex16H,f
		BTFSC	STATUS,C
		GOTO	PNR_ParseParamDecimal16_Overflow
		BCF	STATUS,C
		RLF	Hex16L,f
		RLF	Hex16H,f
		BTFSC	STATUS,C
		GOTO	PNR_ParseParamDecimal16_Overflow
; +2
		BCF	STATUS,C
		RLF	BinL,f
		RLF	BinH,f

		MOVF	Hex16H,w	; Process the High Byte
	 	ADDWF	BinH,w		;
		MOVWF	Hex16H		; Store the Result
		MOVF	Hex16L,w	; Process the Low Byte
		ADDWF	BinL,w		;
		MOVWF	Hex16L
		BTFSC	STATUS,C	;
		INCF	Hex16H,f	; Increment the High Byte

; + detected digit
			MOVF	temp,w
			ADDWF	Hex16L,f
			BTFSC	STATUS,C	;
			INCF	Hex16H,f	; Increment the High Byte
			BTFSC	STATUS,Z
			GOTO	PNR_ParseParamDecimal16_Overflow
; overflow check
; $$$
; OK
			BCF	STATUS,Z
			RETLW	0x00
PNR_ParseParamDecimal16_Overflow:
		CLRF	Hex16H
		CLRF	Hex16L
			MOVLW	_ParseParamDecimal16_Overflow
			CALL	CriticalError
			GOTO	PNR_ParseParamDecimal16_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal16_Err:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
			CALL	ConvertCharToHex
			BTFSC	STATUS,Z
			GOTO	PNR_ParseParamDecimal8_Err
			MOVWF	temp
; check range
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	PNR_ParseParamDecimal8_Nxt	; temp<10 (0..9)
; range error
			GOTO	PNR_ParseParamDecimal8_Err
PNR_ParseParamDecimal8_Nxt:
; Param*=D'10'
			MOVF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			MOVWF	Digit8
; + detected digit
			ADDWF	temp,w
			ADDWF	Digit8,f
; overflow check
			BTFSC	STATUS,C
			GOTO	PNR_ParseParamDecimal8_Overflow
; OK
			BCF	STATUS,Z
			RETLW	0x00
PNR_ParseParamDecimal8_Overflow:
			MOVLW	_ParseParamDecimal8_Overflow
			CALL	CriticalError
			GOTO	PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; in: w='0'..'9', 'A'..'F' (valid range)
; out:	w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToHex:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSC	STATUS,C
			GOTO	ConvertCharToHexErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			GOTO	ConvertCharToHexErr
			MOVLW	'0'
			SUBWF	temp,w
ConvertCharToHexRet:
			BCF	STATUS,Z
			RETURN
ConvertCharToHexErr:
			MOVF	temp,w
			SUBLW	'A'-1
			BTFSC	STATUS,C
			GOTO	ConvertCharToHexErr1
			MOVF	temp,w

			SUBLW	'F'
			BTFSS	STATUS,C
			GOTO	ConvertCharToHexErr1
			MOVLW	'A'
			SUBWF	temp,w
			ADDLW	0x0A
			GOTO	ConvertCharToHexRet
ConvertCharToHexErr1:
			MOVF	temp,w
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
			MOVWF	temp
			MOVLW	' '
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	VerifyCharErr
			MOVLW	0x7F
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	VerifyCharErr
VerifyCharOk:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
VerifyCharErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
PrintOkMessage:
			CALL	T_DisplayCR_LF
			MOVLW	'O'
			CALL	T_SendCharW
			MOVLW	'K'
			CALL	T_SendCharW
			CALL	T_DisplayCR_LF
			RETURN
;--------------------------------------------------------------------
PrintErrorMessage:
			MOVLW	HIGH	TerminalErrorMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	TerminalErrorMessage
			MOVWF	DataSetAddrL
			MOVLW	_TerminalErrorMessageLength
			MOVWF	DataSetLength
			CALL	DisplayMessage
			RETURN
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValueT:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendCharW
;--------------------------------------------------------------------
T_ShowVersion:
			CALL	T_DisplayCR_LF
			MOVLW	VERSION_STRING0
			CALL	T_SendCharW
			MOVLW	VERSION_STRING1
			CALL	T_SendCharW
			MOVLW	VERSION_STRING2
			CALL	T_SendCharW
			MOVLW	VERSION_STRING3
			CALL	T_SendCharW
			MOVLW	'-'
			CALL	T_SendCharW
			MOVLW	VERSION_STRING4
			CALL	T_SendCharW
			MOVLW	VERSION_STRING5
			CALL	T_SendCharW
			MOVLW	VERSION_STRING6
			CALL	T_SendCharW
			MOVLW	VERSION_STRING7
			CALL	T_SendCharW
			CALL	T_DisplayCR_LF
			RETURN
;--------------------------------------------------------------------
GetByteFromTerm:
#if 1
; Get current byte from terminal
; Z=1 if timeout
_Timeout		EQU	0xFFFF	; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_TimeoutG		EQU	0xFF	; 
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromTerm01:
			CLRWDT
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromTerm03		; data ready
; still no data
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromTerm01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromTerm01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromTerm01	; continue waiting
; timeout expired
			BSF	STATUS,Z
			GOTO	GetByteFromTermFin
GetByteFromTerm03:
; get data
			CALL	ReceiveByte
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromTermFin
GetByteFromTermFin:
			RETURN

#else
			GOTO	T_GetCharW
#endif
;--------------------------------------------------------------------
T_SendCharW:
; keep W
			MOVWF	RX_TempChar
	 		CALL	SendByte
T_SendCharW_Loop:
			CLRWDT
			CALL	CheckTX_Status
			BTFSS	STATUS,Z
			GOTO	T_SendCharW_Loop
; restore W
			MOVF	RX_TempChar,w
			RETURN
;--------------------------------------------------------------------
; out: W
T_GetCharW:
T_GetCharW_Wait:
			CLRWDT
			CALL	CheckRX_Status
			BTFSS	STATUS,Z
			GOTO	T_GetCharW_Wait		; data not ready
; Read char
			CALL	ReceiveByte
			RETURN

;--------------------------------------------------------------------
T_DisplayCR_LF:
			MOVLW	CR
			CALL	T_SendCharW
			MOVLW	LF
			CALL	T_SendCharW
			RETURN
;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	ActLED_On
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
; verify RAM_Checksum
			MOVLW	HIGH	_RAM_Checksum
			SUBWF	RAM_ChecksumH,w
			BTFSS	STATUS,Z
			MOVLW	LOW	_RAM_Checksum
			SUBWF	RAM_ChecksumL,w
			BTFSS	STATUS,Z
			GOTO	RAM_ChecksumIncorrect
			RETURN
;--------------------------------------------------------------------
RAM_ChecksumIncorrect:
; update checksum
			MOVLW	HIGH	_RAM_Checksum
			MOVWF	RAM_ChecksumH
			MOVLW	LOW	_RAM_Checksum
			MOVWF	RAM_ChecksumL


			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms

			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms

			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
Delay200ms:
#if DEBUG
	RETURN
#endif
			MOVLW	D'40'
			MOVWF	DelayValueH
DelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	DelayLoop
			RETURN
;--------------------------------------------------------------------
; Delay 50 ms
Delay50ms:
			MOVLW	D'10'
			MOVWF	DelayValueH
Delay50msLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	Delay50msLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
#if DEBUG
	RETURN
#endif
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
;			GOTO	Delay1ms
Delay1ms:
Delay1ms_01:
#if CLOCK==D'11059200'
; 2764.8 commands
; 138*20=2760
			MOVLW	D'138'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay5msLoop		; *20
#else
	ERROR "Unsupportrd clock"
#endif
			RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
ActLED_On:
			BSF	RAMportB,_ActLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
ActLED_Off:
			BCF	RAMportB,_ActLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN
;--------------------------------------------------------------------
UpdatePortD:
			MOVF	RAMportD,w
			MOVWF	PORTD
			RETURN
;--------------------------------------------------------------------
UpdatePortE:
			MOVF	RAMportE,w
			MOVWF	PORTE
			RETURN
;--------------------------------------------------------------------
; in: W=digit code (0x1..0xA)
TestDTMF_Gen:
			MOVWF	DTMF_Code
			CALL	GetDTMF_Mask
			MOVWF	BitMask		; row - act LOW
			MOVF	DTMF_Code,w
			CALL	GetScanMask
			MOVWF	ScanMask	; col - act HIGH
; reprogram PORTC to out according to the mask
; reset column bit
			MOVLW	0xFF
			XORWF	ScanMask,w
; now bit ACT LOW
			ANDWF	RAMportC,f
; rows
			MOVF	BitMask,w
			ANDWF	RAMportB,f
; set both ports to OUTPUT
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	((1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4))^0xFF
			ANDWF	PORTB,f	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

		MOVF	RAMportC,w
		BSF	STATUS,RP0
		MOVLW	((1<<_C1)|(1<<_C2)|(1<<_C3))^0xFF
		ANDWF	PORTC,f	; TRISC		; Set data direction for PORTC
		BCF	STATUS,RP0

; update ports
			CALL	UpdatePortB
			CALL	UpdatePortC
; not DTMF tone should be produced by hardware
	CALL	Delay50ms
			MOVF	DTMF_Code,w
			GOTO	TestDTMF_GenInit
;--------------------------------------------------------------------
; Set DTMF Keyboard emulation port bits to HIGH-Z
TestDTMF_GenInit:
; keep W
			MOVWF	DTMF_Code
; restore port states (HIGH level)
			MOVLW	(1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4)
			IORWF	RAMportB,f
			MOVLW	(1<<_C1)|(1<<_C2)|(1<<_C3)
			IORWF	RAMportC,f
			CALL	UpdatePortB
			CALL	UpdatePortC
; set HIGH-Z
		BSF	STATUS,RP0
			MOVLW	(1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4)
			IORWF	PORTB,f
			MOVLW	(1<<_C1)|(1<<_C2)|(1<<_C3)
			IORWF	PORTC,f
		BCF	STATUS,RP0

; restore W
			MOVF	DTMF_Code,w
			RETURN

;--------------------------------------------------------------------
; in: W: DTMF digit code 0x01..0x0B ?
; out: W: Row Mask (corresponding row bit=1)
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
			MOVWF	OffsetL

	 		MOVLW	LOW DTMF_MaskTable1	;
			ADDWF	OffsetL,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_MaskTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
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
; in: W: DTMF digit code 0x01..0x0B ?
; out: W: Column Mask (corresponding column bit=1)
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
			MOVWF	OffsetL

	 		MOVLW	LOW DTMF_ScanTable1	;
			ADDWF	OffsetL,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_ScanTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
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
; allow only dialable characters in number
; '0'..'9','#','*'
; zero flag is set if error
; return digit
ChkCharN:
			MOVWF	temp
			MOVLW	'*'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_ChkCharN_01
			MOVLW	0x0B	;'*'
			MOVWF	temp
			GOTO	T_ChkCharN_Ret
T_ChkCharN_01:
			MOVLW	'#'
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	T_ChkCharN_02
			MOVLW	0x0C	;'#'
			MOVWF	temp
			GOTO	T_ChkCharN_Ret
T_ChkCharN_02:
			MOVLW	'0'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	T_ChkCharN_Err
			MOVLW	'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	T_ChkCharN_Err
; valid range '0'..'9'
			MOVF	temp,w
			GOTO	ConvertDialCharToDigit
T_ChkCharN_Err:
			BSF	STATUS,Z
			RETLW	0x00
T_ChkCharN_Ret:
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
			BCF	STATUS,Z
			RETURN
ConvertDialCharToDigitErr:
			BSF	STATUS,Z
			RETLW	0x00		; return 0x00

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
			GOTO	ConvertDialDigitToCharRet
ConvertDialDigitToCharOkB:
			MOVLW	'*'
			GOTO	ConvertDialDigitToCharRet
ConvertDialDigitToCharOkC:
			MOVLW	'#'
			GOTO	ConvertDialDigitToCharRet
ConvertDialDigitToCharErr:
			BSF	STATUS,Z
			RETLW	0x00		; return 0x00
ConvertDialDigitToCharRet:
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
OH_On:
			BSF	RAMportB,_OH_Out
			GOTO	UpdatePortB
;--------------------------------------------------------------------
OH_Off:
			BCF	RAMportB,_OH_Out
			GOTO	UpdatePortB

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
DisplayMessage:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
		MOVLW	(GetDataByte>>8)
		MOVWF	PCLATH
			MOVF	ByteCounter,w
			CALL	GetDataByte
		MOVWF	temp
		MOVLW	($+1)>>8
		MOVWF	PCLATH
		MOVF	temp,w
			CALL	T_SendCharW

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

;--------------------------------------------------------------------
#if $	>= 0x800
	ERROR	"Program memory overflow"
#endif
			ORG	0x800
#if !PIC16F877
	ERROR	"Not supported PIC type"
#endif
;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
; out: LineVoltage
SourceVoltage200_Math:
; ADC*D'200'/D'1023'
		MOVF	ADC_DataL,w
		MOVWF	TempResult0+0
		MOVF	ADC_DataH,w
		MOVWF	TempResult0+1

		CLRF	TempResult1+0
		CLRF	TempResult1+1
_V200:		EQU	D'200'
		MOVLW	LOW	_V200
		MOVWF	TempArg1+0
		MOVLW	HIGH	_V200
		MOVWF	TempArg1+1
		CLRF	TempArg0+0
		CLRF	TempArg0+1
		CALL	Mul32x32
; verify result range
_ADC1023	EQU	D'1023'
		MOVLW	LOW	_ADC1023
		movwf  TempResult0+0
		MOVLW	HIGH	_ADC1023
		movwf  TempResult0+1
		movlw  0x00
		movwf  TempResult1+0
		movlw  0x00
		movwf  TempResult1+1
		CALL   Divide
#if 0
; verify result range
; $$$
#endif
; 
; got binary result
		MOVF	TempArg1+0,w
		MOVWF	BinL
		MOVWF	LineVoltage
		MOVF	TempArg1+1,w
		MOVWF	BinH

		MOVF	BinH,w
		BTFSS	STATUS,Z
		GOTO	ResultOutOfRangeError
; convert to BCD
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
		CALL	Bin2BCD
		MOVF	bcd2,w
		MOVWF	ADC_DataH
		MOVF	bcd3,w
		MOVWF	ADC_DataL
			RETURN
;--------------------------------------------------------------------
ResultOutOfRangeError:
		MOVLW	_ResultOutOfRangeError
		GOTO	CriticalError

;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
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
			rlf BinL,f
			rlf BinH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1,bcd2,bcd3 (HIGH to LOW)
			RETURN
;--------------------------------------------------------------------
; in: (from LOW to HIGH) TempResult0+0, TempResult0+1, TempResult1+0, TempResult1+1
; in: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
; result: TempArg1+0,TempArg1+1, TempArg0+0, TempArg0+1
; used: TempByte0, TempByte1, TempByte2, TempByte3
; Multiply
#if 0
TempResult0	SET	SumV_Batt_In_ADC_G	; word
TempArg0	SET	SumV_Batt_In_ADC_L	; word
TempResult1	SET	SumV_Batt_ADC_H		; word
TempArg1	SET	SumV_SourceADC_G	; word
TempByte0	SET	SumV_SourceADC_L
TempByte1	SET	bcd1
TempByte2	SET	bcd2
TempByte3	SET	bcd3
TempByte4	SET	BinL
#endif
Mul32x32:
;L0x03C3:
		movf   TempArg1+0,W
		movwf  TempByte0
		movf   TempArg1+1,W
		movwf  TempByte1
		movf   TempArg0+0,W
		movwf  TempByte2
		movf   TempArg0+1,W
		movwf  TempByte3
		clrf   TempArg0+0
		clrf   TempArg0+1
		clrf   TempArg1+0
		clrf   TempArg1+1
L0x03D0:
		bcf    STATUS,C
		rrf    TempByte3,f
		rrf    TempByte2,f
		rrf    TempByte1,f
		rrf    TempByte0,f
		btfss  STATUS,C
		GOTO	L0x03E5
		movf   TempResult0+0,W
		addwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfsc  STATUS,C
		incfsz TempResult0+1,W
		addwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfsc  STATUS,C
		incfsz TempResult1+0,W
		addwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfsc  STATUS,C
		incfsz TempResult1+1,W
		addwf  TempArg0+1,f
L0x03E5:
		movf   TempByte0,W
		iorwf  TempByte1,W
		iorwf  TempByte2,W
		iorwf  TempByte3,W
		btfsc  STATUS,Z
		GOTO	L0x03F1
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		GOTO	L0x03D0
L0x03F1:
		retlw  0x00
;--------------------------------------------------------------------
; out: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
Divide:
L0x034E:
		clrf   TempByte4
		clrf   TempByte0
		clrf   TempByte1
		clrf   TempByte2
		clrf   TempByte3
		movf   TempResult0+0,W
		iorwf  TempResult0+1,W
		iorwf  TempResult1+0,W
		iorwf  TempResult1+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0xC0
		andwf  TempByte4,f
		goto   L0x0363
L0x035D:
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		incf   TempByte4,f
L0x0363:
		btfss  TempResult1+1,0x7
		goto   L0x035D
		incf   TempByte4,f
L0x0366:
		bcf    STATUS,C
		rlf    TempByte0,f
		rlf    TempByte1,f
		rlf    TempByte2,f
		rlf    TempByte3,f
		movf   TempResult1+1,W
		subwf  TempArg0+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult1+0,W
		subwf  TempArg0+0,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+0,W
		subwf  TempArg1+0,W
L0x0379:
		btfss  STATUS,C
		goto   L0x038A
		bsf    TempByte0,0x0
		movf   TempResult0+0,W
		subwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfss  STATUS,C
		incfsz TempResult0+1,W
		subwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfss  STATUS,C
		incfsz TempResult1+0,W
		subwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfss  STATUS,C
		incfsz TempResult1+1,W
		subwf  TempArg0+1,f
L0x038A:
		bcf    STATUS,C
		rrf    TempResult1+1,f
		rrf    TempResult1+0,f
		rrf    TempResult0+1,f
		rrf    TempResult0+0,f
		decf   TempByte4,f
		movf   TempByte4,W
		andlw  0x3F
		btfss  STATUS,Z
		goto   L0x0366
		btfss  TempByte4,0x6
		goto   L0x03A3
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
L0x03A3:
		movf   TempArg1+0,W
		movwf  TempResult0+0
		movf   TempArg1+1,W
		movwf  TempResult0+1
		movf   TempArg0+0,W
		movwf  TempResult1+0
		movf   TempArg0+1,W
		movwf  TempResult1+1
		movf   TempByte0,W
		movwf  TempArg1+0
		movf   TempByte1,W
		movwf  TempArg1+1
		movf   TempByte2,W
		movwf  TempArg0+0
		movf   TempByte3,W
		movwf  TempArg0+1
		btfss  TempByte4,0x7
		goto   L0x03F1
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
		goto   L0x03F1
;--------------------------------------------------------------------
GetADC_DataTest:
			CALL	ReadADC_DataInit
			GOTO	ReadADC_Data
;--------------------------------------------------------------------
; used for testing
ReadADC_DataInit:
; initialize ADC
			BCF	STATUS,RP1	; select bank 1
			BSF	STATUS,RP0
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0	; slect bank 0
; select ADC clock Fosc/32, channel 0, turn on ADC
			MOVLW	(1<<ADCS1)|(1<<ADON)
			MOVWF	ADCON0
; some delay about 12Tadc (about 115mks in our case) needed when switching channels
			GOTO	$+1
; 
		MOVLW	(SetChkIntervalTimeout>>8)
		MOVWF	PCLATH
			CALL	SetChkIntervalTimeout	; * modify later
		MOVLW	($+1)>>8
		MOVWF	PCLATH
		MOVLW	(ClearElapsedTime>>8)
		MOVWF	PCLATH
			CALL	ClearElapsedTime
		MOVLW	($+1)>>8
		MOVWF	PCLATH
; start ADC conversion
			BSF	ADCON0,GO
			RETURN
;--------------------------------------------------------------------
; used for testing
; out: ADC_DataH, ADC_DataL
; out: zero flag is set if OK
ReadADC_Data:
ReadADC_Data00:
; check ADC operations
			BTFSC	ADCON0,NOT_DONE
			GOTO	ReadADC_Data01
; ADC conversion finished
			BSF	STATUS,RP0	; bank 1
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0	; bank 0
			MOVWF	ADC_DataL
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
; calculate line voltage
;			CALL	SourceVoltage200_Math
; verify line voltage
; $$$
			GOTO	ReadADC_DataRetOK
ReadADC_Data01:
		MOVLW	(TimeoutCheck>>8)
		MOVWF	PCLATH
			CALL	IncElapsedTime
		MOVLW	($+1)>>8
		MOVWF	PCLATH
		MOVLW	(TimeoutCheck>>8)
		MOVWF	PCLATH
			CALL	TimeoutCheck
		MOVLW	($+1)>>8
		MOVWF	PCLATH
			BTFSC	STATUS,Z
			GOTO	ReadADC_DataError

			GOTO	ReadADC_Data00
ReadADC_DataError:
; no ADC result during expected time
; HARWDWARE ERROR
; clear results
			CLRF	ADC_DataH
			CLRF	ADC_DataL
			BCF	STATUS,Z
			RETLW	0xFF
ReadADC_DataRetOK:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	PORTA
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1 & 0x7F
; back to bank 0
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC

			MOVLW	0x00
			MOVWF	RAMportD
			MOVWF	PORTD

			MOVLW	(1<<_NotREC)|(1<<_NotPLAYE)|(1<<_NotPLAYL)
			MOVWF	RAMportE
			MOVWF	PORTE
; initialize ports
			BSF	STATUS,RP0		; bank 1
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			MOVLW	_Init_D
			MOVWF	PORTD	; TRISD		; Set data direction for PORTD
			MOVLW	_Init_E
			MOVWF	PORTE	; TRISE		; Set data direction for PORTE
			BCF	STATUS,RP0

; initialize variables

			RETURN

;--------------------------------------------------------------------
ReadNVRAM:
#if 1
; check for signature
			MOVLW	_EEi_ChecksumH
			MOVWF	iEE_Address
			CALL	IntEE_ReadP1
			SUBLW	HIGH	_EEi_ChecksumValue
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
			MOVLW	_EEi_ChecksumL
			MOVWF	iEE_Address
			CALL	IntEE_ReadP1
			SUBLW	LOW	_EEi_ChecksumValue
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
; Read all parameters
; NumberLength
			MOVLW	_EEi_NumberLength
			MOVWF	iEE_Address
			CALL	IntEE_ReadP1
			MOVWF	NumberLength
			RETURN
EE_SignatureError:
; reinitialize EEPROM with default settings
; set signature
			MOVLW	_EEi_ChecksumH
			MOVWF	iEE_Address
			MOVLW	HIGH	_EEi_ChecksumValue
			CALL	IntEE_WriteP1
			MOVLW	_EEi_ChecksumL
			MOVWF	iEE_Address
			MOVLW	LOW	_EEi_ChecksumValue
			CALL	IntEE_WriteP1
			INCF	iEE_Address,f
; set default values
; set FlashTime
_DefaultFlashTime	EQU	D'200'	; ms
			MOVLW	_EEi_FlashTime+0
			MOVWF	iEE_Address
			MOVLW	HIGH	_DefaultFlashTime
			CALL	IntEE_WriteP1
			MOVLW	_EEi_FlashTime+1
			MOVWF	iEE_Address
			MOVLW	LOW	_DefaultFlashTime
			CALL	IntEE_WriteP1
; set NumberLength
_DefaultNumberLength	EQU	D'3'	;
			MOVLW	_EEi_NumberLength
			MOVWF	iEE_Address
			MOVLW	_DefaultNumberLength
			CALL	IntEE_WriteP1
; set OH_Voltage
_DefaultOH_Voltage	EQU	D'15'	;
			MOVLW	_EEi_OH_Voltage
			MOVWF	iEE_Address
			MOVLW	_DefaultOH_Voltage
			CALL	IntEE_WriteP1
; set OperatorNumber (empty string)
;_DefaultOperatorNumber	EQU	0x00	;
			MOVLW	_EEi_OperatorNumber
			MOVWF	iEE_Address
			MOVLW	0x00		; empty string (0x00)
			CALL	IntEE_WriteP1

#endif
			RETURN
;--------------------------------------------------------------------
IntEE_WriteP1:
		MOVWF	temp
		MOVLW	(IntEE_Write>>8)
		MOVWF	PCLATH
		MOVF	temp,w
			CALL	IntEE_Write
		MOVWF	temp
		MOVLW	($+1)>>8
		MOVWF	PCLATH
		MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
IntEE_ReadP1:
		MOVWF	temp
		MOVLW	(IntEE_Read>>8)
		MOVWF	PCLATH
		MOVF	temp,w
			CALL	IntEE_Read
		MOVWF	temp
		MOVLW	($+1)>>8
		MOVWF	PCLATH
		MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
; with zero offset
GetDataByteZ:
			MOVLW	0x00
;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
			CALL	GetDataByte01
			RETURN
GetDataByte01:
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

;--------------------------------------------------------------------
ID_String:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'P'
			RETLW	'B'
			RETLW	'X'
			RETLW	'X'
			RETLW	'F'
			RETLW	'R'
			RETLW	' '
			RETLW	' '
			RETLW	'v'
			RETLW	VERSION_STRING0
			RETLW	VERSION_STRING1
			RETLW	VERSION_STRING2
			RETLW	VERSION_STRING3
			RETLW	'-'
			RETLW	VERSION_STRING4
			RETLW	VERSION_STRING5
			RETLW	VERSION_STRING6
			RETLW	VERSION_STRING7
			RETLW	CR
			RETLW	LF
_ID_StringLength	EQU	$-ID_String
			RETLW	0x00

;--------------------------------------------------------------------
RebootingMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'R'
			RETLW	'e'
			RETLW	'b'
			RETLW	'o'
			RETLW	'o'
			RETLW	't'
			RETLW	'i'
			RETLW	'n'
			RETLW	'g'
			RETLW	'.'
			RETLW	'.'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
_RebootingMessageLength	EQU	$-RebootingMessage
			RETLW	0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'?'
			RETLW	'-'
			RETLW	'u'
			RETLW	'n'
			RETLW	'r'
			RETLW	'e'
			RETLW	'c'
			RETLW	'o'
			RETLW	'g'
			RETLW	'n'
			RETLW	'i'
			RETLW	'z'
			RETLW	'e'
			RETLW	'd'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'm'
			RETLW	'm'
			RETLW	'a'
			RETLW	'n'
			RETLW	'd'
			RETLW	CR
			RETLW	LF
_UnrecognizedCommandMessageLen	EQU	$-UnrecognizedCommandMessage
			RETLW	0x00
;--------------------------------------------------------------------
HelpCommandMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'A'
			RETLW	'v'
			RETLW	'a'
			RETLW	'i'
			RETLW	'l'
			RETLW	'a'
			RETLW	'b'
			RETLW	'l'
			RETLW	'e'
			RETLW	' '
			RETLW	'c'
			RETLW	'o'
			RETLW	'm'
			RETLW	'm'
			RETLW	'a'
			RETLW	'n'
			RETLW	'd'
			RETLW	's'
			RETLW	':'
			RETLW	CR
			RETLW	LF
			RETLW	'v'
			RETLW	'e'
			RETLW	'r'
			RETLW	','
			RETLW	' '
			RETLW	'h'
			RETLW	'e'
			RETLW	'l'
			RETLW	'p'
			RETLW	','
			RETLW	' '
			RETLW	'p'
			RETLW	'l'
			RETLW	'a'
			RETLW	'y'
			RETLW	','
			RETLW	' '
			RETLW	'r'
			RETLW	'e'
			RETLW	'c'
			RETLW	'o'
			RETLW	'r'
			RETLW	'd'
			RETLW	','
			RETLW	' '
			RETLW	's'
			RETLW	'e'
			RETLW	't'
			RETLW	','
			RETLW	' '
			RETLW	's'
			RETLW	'h'
			RETLW	'o'
			RETLW	'w'
			RETLW	','
			RETLW	' '
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	','
			RETLW	' '
			RETLW	'e'
			RETLW	'x'
			RETLW	'i'
			RETLW	't'
			RETLW	CR
			RETLW	LF
_HelpCommandMessageLen	EQU	$-HelpCommandMessage
			RETLW	0x00
;--------------------------------------------------------------------
TerminalErrorMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	'!'
			RETLW	CR
			RETLW	LF
_TerminalErrorMessageLength	EQU	$-TerminalErrorMessage

;--------------------------------------------------------------------
; in: FSR: string address
; out: W: string number (position number from program memory table)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; out: iEE_Address, ParameterType, ParameterLength (if string found)
; out: FSR (currect), KeepFSR (original)
; mod: StringNumber
GetParameterProperties:
; Keep FSR
			MOVF	FSR,w
			MOVWF	KeepFSR

			CLRF	StringNumber
GetParameterNumberNext00:
; *6 (_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	StringNumber,w
			ADDWF	StringNumber,w
			ADDWF	StringNumber,w
			ADDWF	StringNumber,w
			ADDWF	StringNumber,w
			MOVWF	temp		; *5

		MOVLW	HIGH	DeviceConfigParamTable
		MOVWF	ProgMemPtrH
		MOVLW	LOW	DeviceConfigParamTable
		ADDWF	temp,w
		MOVWF	ProgMemPtrL
		BTFSC	STATUS,C
		INCF	ProgMemPtrH,f

			CALL	AtProgMem
			MOVWF	StringAddressH
			CALL	IncProgMemPtr
			CALL	AtProgMem
			MOVWF	StringAddressL
			CALL	IncProgMemPtr
; get EEPROM address
			CALL	AtProgMem
;			MOVWF	iEE_AddressH	; not used
			CALL	IncProgMemPtr
			CALL	AtProgMem
			MOVWF	iEE_Address
			CALL	IncProgMemPtr
; get parameter type
			CALL	AtProgMem
			MOVWF	ParameterType
			CALL	IncProgMemPtr
			CALL	AtProgMem
			MOVWF	ParameterLength
			CALL	IncProgMemPtr
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	ProgMemPtrH
			MOVF	StringAddressL,w
			MOVWF	ProgMemPtrL
; verify if end of table
			MOVF	StringAddressL,w
			IORWF	StringAddressH,w
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetNone
; test - get table data
GetParameterNumberNext00a:
			CALL	AtProgMem
			CALL	IncProgMemPtr
			CALL	ToUpper
			MOVWF	TempChar	; char from table
			MOVF	INDF,w
			INCF	FSR,f
			CALL	ToUpper
; 
			MOVWF	temp
			MOVF	temp,w
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetOkP	; end of typed string
			MOVLW	'='
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetOkP	; end of typed string
			MOVLW	' '
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetOkP	; end of typed string
			MOVLW	CR
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetOkP	; end of typed string
			MOVF	temp,w
			GOTO	GetParameterNumberNext00b
GetParameterNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
			MOVF	TempChar,f
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetOk
			GOTO	GetParameterNumberRetNone
GetParameterNumberNext00b:
; @@@
			SUBWF	TempChar,w
			BTFSS	STATUS,Z
			GOTO	GetParameterNumberNext01
; current char verified ok
			MOVF	TempChar,f
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetOk
; continue to verify next char
			GOTO	GetParameterNumberNext00a
; current string not verified, try next
GetParameterNumberNext01:
			INCF	StringNumber,f
			BTFSC	STATUS,Z
			GOTO	GetParameterNumberRetNone	; overflow
; Restore FSR
			MOVF	KeepFSR,w
			MOVWF	FSR

			GOTO	GetParameterNumberNext00	; next string
GetParameterNumberRetNone:
			MOVLW	0xFF
			MOVWF	StringNumber
			GOTO	GetParameterNumberRetOk
GetParameterNumberRetOk:
; get result
			MOVF	StringNumber,w
			RETURN
;--------------------------------------------------------------------
IncProgMemPtr:
			INCF	ProgMemPtrL,f
			BTFSC	STATUS,Z
			INCF	ProgMemPtrH,f
			RETURN
;--------------------------------------------------------------------
AtProgMem:
		MOVF	ProgMemPtrH,w
		MOVWF	PCLATH
		MOVF	ProgMemPtrL,w
		MOVWF	PCL
;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam, Length of param
;  EEPROM address
DeviceConfigParamTable:
			RETLW	HIGH	_OperatorNumber			; S
			RETLW	LOW	_OperatorNumber			; S
			RETLW	HIGH	_EEi_OperatorNumber
			RETLW	LOW	_EEi_OperatorNumber
			RETLW	(TYPE_STRING<<4)
			RETLW	D'15'

			RETLW	HIGH	_OH_Voltage			; byte
			RETLW	LOW	_OH_Voltage			; byte
			RETLW	HIGH	_EEi_OH_Voltage
			RETLW	LOW	_EEi_OH_Voltage
			RETLW	(TYPE_BYTE<<4)
			RETLW	D'01'

			RETLW	HIGH	_NumberLength			; byte
			RETLW	LOW	_NumberLength			; byte
			RETLW	HIGH	_EEi_NumberLength
			RETLW	LOW	_EEi_NumberLength
			RETLW	(TYPE_BYTE<<4)
			RETLW	D'01'

			RETLW	HIGH	_FlashTime			; word
			RETLW	LOW	_FlashTime			; word
			RETLW	HIGH	_EEi_FlashTime
			RETLW	LOW	_EEi_FlashTime
			RETLW	(TYPE_WORD<<4)
			RETLW	D'02'

			RETLW	HIGH	_FlashWait			; word
			RETLW	LOW	_FlashWait			; word
			RETLW	HIGH	_EEi_FlashWait
			RETLW	LOW	_EEi_FlashWait
			RETLW	(TYPE_WORD<<4)
			RETLW	D'02'
; end of parameters
			RETLW	0x00
			RETLW	0x00
			RETLW	0x00
			RETLW	0x00
			RETLW	0x00
			RETLW	0x00
;--------------------------------------------------------------------
; zero-terminated string
; OperatorNumber: {String}
_OperatorNumber:
			RETLW	'O'
			RETLW	'p'
			RETLW	'e'
			RETLW	'r'
			RETLW	'a'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	'N'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	0x00
;--------------------------------------------------------------------
; zero-terminated string
; OH_Voltage: {Byte}
_OH_Voltage:
			RETLW	'O'
			RETLW	'H'
			RETLW	'_'
			RETLW	'V'
			RETLW	'o'
			RETLW	'l'
			RETLW	't'
			RETLW	'a'
			RETLW	'g'
			RETLW	'e'
			RETLW	0x00
;--------------------------------------------------------------------
; zero-terminated string
; NumberLength: {Byte}
_NumberLength:
			RETLW	'N'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	'L'
			RETLW	'e'
			RETLW	'n'
			RETLW	'g'
			RETLW	't'
			RETLW	'h'
			RETLW	0x00
;--------------------------------------------------------------------
; zero-terminated string
; FlashTime: {Word}
_FlashTime:
			RETLW	'F'
			RETLW	'l'
			RETLW	'a'
			RETLW	's'
			RETLW	'h'
			RETLW	'T'
			RETLW	'i'
			RETLW	'm'
			RETLW	'e'
			RETLW	0x00

;--------------------------------------------------------------------
; zero-terminated string
; FlashWait: {Word}
_FlashWait:
			RETLW	'F'
			RETLW	'l'
			RETLW	'a'
			RETLW	's'
			RETLW	'h'
			RETLW	'W'
			RETLW	'a'
			RETLW	'i'
			RETLW	't'
			RETLW	0x00

;--------------------------------------------------------------------
TerminalTestMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'\''
			RETLW	'H'
			RETLW	'\''
			RETLW	'-'
			RETLW	'O'
			RETLW	'H'
			RETLW	','
			RETLW	' '
			RETLW	'\''
			RETLW	'L'
			RETLW	'\''
			RETLW	'-'
			RETLW	'L'
			RETLW	'E'
			RETLW	'D'
			RETLW	','
			RETLW	' '
			RETLW	'\''
			RETLW	'F'
			RETLW	'\''
			RETLW	'-'
			RETLW	'F'
			RETLW	'l'
			RETLW	'a'
			RETLW	's'
			RETLW	'h'
			RETLW	' '
			RETLW	'0'
			RETLW	'-'
			RETLW	'9'
#if 0
			RETLW	','
			RETLW	'#'
			RETLW	','
			RETLW	'*'
#endif
			RETLW	'-'
			RETLW	'D'
			RETLW	'T'
			RETLW	'M'
			RETLW	'F'
			RETLW	' '
			RETLW	'g'
			RETLW	'e'
			RETLW	'n'
			RETLW	'e'
			RETLW	'r'
			RETLW	'a'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	','
			RETLW	' '
			RETLW	'\''
			RETLW	'D'
			RETLW	'\''
			RETLW	'-'
			RETLW	' '
			RETLW	'D'
			RETLW	'T'
			RETLW	'M'
			RETLW	'F'
			RETLW	' '
			RETLW	'd'
			RETLW	'e'
			RETLW	't'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	'i'
			RETLW	'o'
			RETLW	'n'
			RETLW	','
			RETLW	' '
			RETLW	'\''
			RETLW	'A'
			RETLW	'\''
			RETLW	'-'
			RETLW	' '
			RETLW	'A'
			RETLW	'D'
			RETLW	'C'
			RETLW	' '
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	','
			RETLW	' '
			RETLW	'E'
			RETLW	'S'
			RETLW	'C'
			RETLW	'-'
			RETLW	'E'
			RETLW	'x'
			RETLW	'i'
			RETLW	't'
			RETLW	CR
			RETLW	LF

_TerminalTestMessageLength	EQU	$-TerminalTestMessage
;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W [a..z]
; out:W [A..Z]
ToUpper:
			MOVWF	temp
			MOVLW	'a'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ToUpperErr
			MOVLW	'z'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ToUpperErr
			MOVLW	'a'-'A'
			SUBWF	temp,w
			RETURN
ToUpperErr:
; do nothing if source char is out of valid range
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
; in: iEE_Address
; in: ParameterType
; prints parameter value (from EEPROM) on terminal
PrintParameterProperties:
			MOVF	ParameterType,w
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,f

			MOVLW	TYPE_BYTE
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	PrintTermParamByte
			MOVLW	TYPE_WORD
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	PrintTermParamWord
			MOVLW	TYPE_STRING
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	PrintTermParamString
			GOTO	PrintTermParamRetErr
; not currently implemented
PrintTermParamBoolean:
;			CALL	IntEE_Read_P1
;			CALL	DisplayHexValueT
			GOTO	PrintTermParamRet
PrintTermParamByte:
			CALL	IntEE_Read_P1
		MOVWF	BinL
		CLRF	BinH
		CALL	BCD_DisplayT
;			CALL	DisplayHexValueT_P1
			GOTO	PrintTermParamRet
PrintTermParamWord:
			CALL	IntEE_Read_P1
		MOVWF	BinH
;			CALL	DisplayHexValueT_P1
			INCF	iEE_Address,f
			CALL	IntEE_Read_P1
		MOVWF	BinL
;			CALL	DisplayHexValueT_P1
		CALL	BCD_DisplayT
			GOTO	PrintTermParamRet
PrintTermParamString:
PrintTermParamString01:
			CALL	IntEE_Read_P1
			IORLW	0x00
			BTFSC	STATUS,Z
			GOTO	PrintTermParamString02
			CALL	T_SendCharW_P1
			INCF	iEE_Address,f
			GOTO	PrintTermParamString01
PrintTermParamString02:
			GOTO	PrintTermParamRet
PrintTermParamRetErr:
PrintTermParamRet:
			RETURN
;--------------------------------------------------------------------
; Converts and Displays BCD value (leading zeroes removed)
; in: BinH, BinL
; used: bcd1, bcd2, bcd3 (MSB to LSB)
BCD_DisplayT:
		MOVLW	(Bin2BCD>>8)
		MOVWF	PCLATH
		CALL	Bin2BCD
		MOVLW	($+1)>>8
		MOVWF	PCLATH
			BCF	Flag,_Success
			SWAPF	bcd1,w
			CALL	BCD_DisplayChar
			MOVF	bcd1,w
			CALL	BCD_DisplayChar
			SWAPF	bcd2,w
			CALL	BCD_DisplayChar
			MOVF	bcd2,w
			CALL	BCD_DisplayChar
			SWAPF	bcd3,w
			CALL	BCD_DisplayChar
; print least significant '0' anyway
			BSF	Flag,_Success
			MOVF	bcd3,w
			CALL	BCD_DisplayChar
			RETURN
;--------------------------------------------------------------------
; in/out: Flag,_Success
BCD_DisplayChar:
			ANDLW	0x0F
			BTFSS	STATUS,Z
			BSF	Flag,_Success
			CALL	ConvertDigitToChar
			BTFSC	Flag,_Success
			CALL	T_SendCharW_P1
			RETURN
;--------------------------------------------------------------------
; in: W [0x00..0x09]
; out: zero flag is set if error (W is out of range)
ConvertDigitToChar:
			MOVWF	temp
; check for allowable '0'..'9'
			MOVLW	0x09+1
			SUBWF	temp,w
			BC	ConvertDigitToCharErr
			MOVLW	'0'
			ADDWF	temp,w
; number char verified ok
			BCF	STATUS,Z
			RETURN
ConvertDigitToCharErr:
			MOVF	temp,w
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
IntEE_Read_P1:
			MOVWF	temp
			MOVLW	(IntEE_Read>>8)
			MOVWF	PCLATH
			MOVF	temp,w
			CALL	IntEE_Read
			MOVWF	temp
			MOVLW	($+1)>>8
			MOVWF	PCLATH
			MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
T_SendCharW_P1:
			MOVWF	temp
			MOVLW	(T_SendCharW>>8)
			MOVWF	PCLATH
			MOVF	temp,w
			CALL	T_SendCharW
			MOVWF	temp
			MOVLW	($+1)>>8
			MOVWF	PCLATH
			MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
DisplayHexValueT_P1:
			MOVWF	temp
			MOVLW	(DisplayHexValueT>>8)
			MOVWF	PCLATH
			MOVF	temp,w
			CALL	DisplayHexValueT
			MOVWF	temp
			MOVLW	($+1)>>8
			MOVWF	PCLATH
			MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
GetCommandNumber:
;--------------------------------------------------------------------
; FSR-string address
; delimeter is ' ' or CR, or 0x00
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressL - current source string pointer position
; mod: StringNumber
GetCommandNumber:
; keep FSR value
			MOVF	FSR,w
			MOVWF	KeepFSR
			CLRF	StringNumber
GetCommandNumberNext00:
			MOVLW	HIGH	DeviceCommandsTable
			MOVWF	DataSetAddrH
			MOVLW	LOW	DeviceCommandsTable
			MOVWF	DataSetAddrL
; *2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f
			MOVF	StringNumber,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f
; 
		CALL	GetDataByteZ
		MOVWF	StringAddressH
		INCF	DataSetAddrL,f
		BTFSC	STATUS,Z
		INCF	DataSetAddrH,f
		CALL	GetDataByteZ
		MOVWF	StringAddressL
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	DataSetAddrH
			MOVF	StringAddressL,w
			MOVWF	DataSetAddrL
; verify if end of table
			MOVF	StringAddressL,w
			IORWF	StringAddressH,w
			BTFSC	STATUS,Z
			GOTO	GetCommandNumberRetNone
; test - get table data
GetCommandNumberNext00a:
		CALL	GetDataByteZ
; 
		INCF	DataSetAddrL,f
		BTFSC	STATUS,Z
		INCF	DataSetAddrH,f

		CALL	ToUpper
		MOVWF	TempChar
		MOVF	INDF,w
		INCF	FSR,f
		CALL	ToUpper
;@@@
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	GetCommandNumberRetOkP	; end of typed string
			MOVLW	' '
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	GetCommandNumberRetOkP	; end of typed string
			MOVLW	CR
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	GetCommandNumberRetOkP	; end of typed string
			MOVF	temp,w
			GOTO	GetCommandNumberNext00b
GetCommandNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
			MOVF	TempChar,f
			BTFSC	STATUS,Z
			GOTO	GetCommandNumberRetOk
			GOTO	GetCommandNumberRetNone
GetCommandNumberNext00b:
;
			SUBWF	TempChar,w
			BTFSS	STATUS,Z
			GOTO	GetCommandNumberNext01
; current char verified ok
; continue to verify next char
			GOTO	GetCommandNumberNext00a
; current string not verified, try next
GetCommandNumberNext01:
			INCF	StringNumber,f
			BTFSC	STATUS,Z
			GOTO	GetCommandNumberRetNone	; overflow
; Restore FSR
			MOVF	KeepFSR,w
			MOVWF	FSR
			GOTO	GetCommandNumberNext00	; next string
GetCommandNumberRetNone:
; set current pointer position
			MOVLW	0xFF
			MOVWF	StringNumber
			GOTO	GetCommandNumberRetOk
GetCommandNumberRetOk:
; set current pointer position
; $$$
			MOVF	FSR,w
			MOVWF	StringAddressL
; Restore FSR
; $$$
			MOVF	StringNumber,w
			RETURN
;--------------------------------------------------------------------
; Device terminal commands
#define SIZEOF_WORD	2
DeviceCommandsTable:
_ShowNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Show
			RETLW	LOW	_Show
_SetNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Set
			RETLW	LOW	_Set
_VerNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Ver
			RETLW	LOW	_Ver
_HelpNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Help
			RETLW	LOW	_Help
_QuestionNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Question
			RETLW	LOW	_Question
_RecNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Record
			RETLW	LOW	_Record
_PlayNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Play
			RETLW	LOW	_Play
_ExitNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Exit
			RETLW	LOW	_Exit
_TestNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			RETLW	HIGH	_Test
			RETLW	LOW	_Test
; End of table
			RETLW	HIGH	0x0000
			RETLW	LOW	0x0000

;--------------------------------------------------------------------
_Show:
			RETLW	's'
			RETLW	'h'
			RETLW	'o'
			RETLW	'w'
			RETLW	0x00
;--------------------------------------------------------------------
_Set:
			RETLW	's'
			RETLW	'e'
			RETLW	't'
			RETLW	0x00
;--------------------------------------------------------------------
_Ver:
			RETLW	'v'
			RETLW	'e'
			RETLW	'r'
			RETLW	0x00

;--------------------------------------------------------------------
_Help:
			RETLW	'h'
			RETLW	'e'
			RETLW	'l'
			RETLW	'p'
			RETLW	0x00
;--------------------------------------------------------------------
_Question:
			RETLW	'?'
			RETLW	0x00
;--------------------------------------------------------------------
_Record:
			RETLW	'r'
			RETLW	'e'
			RETLW	'c'
			RETLW	'o'
			RETLW	'r'
			RETLW	'd'
			RETLW	0x00
;--------------------------------------------------------------------
_Play:
			RETLW	'p'
			RETLW	'l'
			RETLW	'a'
			RETLW	'y'
			RETLW	0x00
;--------------------------------------------------------------------
_Exit:
			RETLW	'e'
			RETLW	'x'
			RETLW	'i'
			RETLW	't'
			RETLW	0x00
;--------------------------------------------------------------------
_Test:
			RETLW	't'
			RETLW	'e'
			RETLW	's'
			RETLW	't'
			RETLW	0x00
;--------------------------------------------------------------------
StartRecordMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'P'
			RETLW	'r'
			RETLW	'e'
			RETLW	's'
			RETLW	's'
			RETLW	' '
			RETLW	'E'
			RETLW	'N'
			RETLW	'T'
			RETLW	'E'
			RETLW	'R'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	's'
			RETLW	't'
			RETLW	'a'
			RETLW	'r'
			RETLW	't'
			RETLW	' '
			RETLW	'v'
			RETLW	'o'
			RETLW	'i'
			RETLW	'c'
			RETLW	'e'
			RETLW	' '
			RETLW	'r'
			RETLW	'e'
			RETLW	'c'
			RETLW	'o'
			RETLW	'r'
			RETLW	'd'
			RETLW	'i'
			RETLW	'n'
			RETLW	'g'
			RETLW	' '
			RETLW	'o'
			RETLW	'r'
			RETLW	' '
			RETLW	'a'
			RETLW	'n'
			RETLW	'y'
			RETLW	' '
			RETLW	'o'
			RETLW	't'
			RETLW	'h'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'k'
			RETLW	'e'
			RETLW	'y'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'c'
			RETLW	'a'
			RETLW	'n'
			RETLW	'c'
			RETLW	'e'
			RETLW	'l'
			RETLW	CR
			RETLW	LF
_StartRecordMessageLength	EQU	$-StartRecordMessage
;--------------------------------------------------------------------
RecordingMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'R'
			RETLW	'e'
			RETLW	'c'
			RETLW	'o'
			RETLW	'r'
			RETLW	'd'
			RETLW	'i'
			RETLW	'n'
			RETLW	'g'
			RETLW	'.'
			RETLW	'.'
			RETLW	'.'
			RETLW	' '
			RETLW	'A'
			RETLW	'n'
			RETLW	'y'
			RETLW	' '
			RETLW	'k'
			RETLW	'e'
			RETLW	'y'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	's'
			RETLW	't'
			RETLW	'o'
			RETLW	'p'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
_RecordingMessageLength	EQU	$-RecordingMessage
;--------------------------------------------------------------------

			END

