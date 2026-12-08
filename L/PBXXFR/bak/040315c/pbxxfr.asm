; Date: 2004-0315
;----------------------- Project 'PBXXFR' ---------------------------
; Status: in progress

#define CLOCK	D'11059200'	; 11.0592MHz
; Fcmd=CLOCK/4=2764800
; Tcmd~=0.361689815mks

#define	PIC16F877	1

#define DEBUG	0

#define	VERSION_STRING0	'2'
#define	VERSION_STRING1	'0'
#define	VERSION_STRING2	'0'
#define	VERSION_STRING3	'4'
#define	VERSION_STRING4	'0'
#define	VERSION_STRING5	'3'
#define	VERSION_STRING6	'1'
#define	VERSION_STRING7	'5'

			TITLE	"PROJECT"

			LIST P=16F877
#include <p16f877.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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
			CALL	PowerOnInit
; startup delay
			CALL	Delay200ms
			CALL	StartupLED_Flash

		  	CALL	InitSerialTX
			CALL	InitSerialRX
; initialize processes
			CALL	ActLED_ProcessInit
			CALL	MainProcessInit
#if DEBUG
		MOVLW	TerminalTextBuffer
		MOVWF	FSR

		MOVLW	0x00
		MOVWF	INDF
		INCF	FSR,F
		MOVLW	'e'
		MOVWF	INDF
		INCF	FSR,F
		MOVLW	't'
		MOVWF	INDF
		INCF	FSR,F
		MOVLW	0x00
		MOVWF	INDF
		INCF	FSR,F

		MOVLW	TerminalTextBuffer
		MOVWF	FSR
		CALL	GetCommandNumber

#endif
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
;			CALL	T_GetChar
			CALL	GetByteFromTerm
;			BTFSC	STATUS,Z
;			GOTO	TerminalActivityDetectedFinT	; timeout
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
			CALL	GetCommandNumber
			MOVWF	temp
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
			MOVF	temp,w
			CALL	DisplayHexValue
			CALL	T_DisplayCR_LF

TerminalActivityDetectedFin:
			GOTO	TerminalActivityDetected00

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
GetCommandNumber:
;--------------------------------------------------------------------
; FSR-string address
; delimeter is ' ' or CR, or 0x00
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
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
;@@@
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
; Restore FSR2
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
GetByteFromTerm:
			GOTO	T_GetCharW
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
_MP_PauseA		EQU	$-MainProcessBranchTable
			GOTO	MP_PauseA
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
; 
			CALL	SetActLED_Off
			RETURN
;--------------------------------------------------------------------
MP_HW_Test:
#if 0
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
			CALL	MP_RingDetectInit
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
MP_RingDetectInit:
			CALL	SetActLED_Ready
;
			CALL	DisablePlay
; change state
			MOVLW	_MP_RingDetect
			MOVWF	MainProcessState
			RETURN
;--------------------------------------------------------------------
MP_RingDetect:
			CALL	HW_RingDetect
			BTFSS	STATUS,Z
			GOTO	MP_RingDetectRet
; ring detected
			CALL	MP_WaitRingPauseInit
;			GOTO	MP_RingDetectRet
MP_RingDetectRet:
			RETURN
;--------------------------------------------------------------------
MP_WaitRingPauseInit:
			CALL	SetRingPauseWaitTimeout
			CALL	ClearElapsedTime
;			CALL	SetActLED_Off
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
; no ring pulses presend during specified time
			CALL	MP_OH_StateInit
			GOTO	MP_WaitRingPauseRet
; ring pulse present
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
;			CALL	PlayGreetingMessageInit0
#if DEBUG
	MOVLW	0x01
	XORWF	RAMportC,f
	CALL	UpdatePortC
	CALL	MP_OH_StateInit
#endif
			GOTO	MP_OH_StateRet
MP_OH_StateRet:
			RETURN
;--------------------------------------------------------------------
PlayGreetingMessageInit0:
			CLRF	CallAttemptsRetryCounter
PlayGreetingMessageInit1:
			INCF	CallAttemptsRetryCounter,f
			MOVLW	D'03'		; number of attempts to dial
			SUBWF	CallAttemptsRetryCounter,w
			BTFSS	STATUS,C
			GOTO	PlayGreetingMessageInitNxt
; out of attempts (>=3)
; change state to HUP
			CALL	MP_HUP_StateInit
			GOTO	PlayGreetingMessageInitRet
PlayGreetingMessageInitNxt:
; initialize
			CALL	SetMaxAllowedMessageTimeout
			CALL	ClearElapsedTime
			MOVLW	_MP_PlayGreetingMessage
			MOVWF	MainProcessState
PlayGreetingMessageInitRet:
			RETURN
;--------------------------------------------------------------------
MP_PlayGreetingMessage:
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
; error - should not normally happen
; probably no voice chip present
			CALL	MP_PauseW_Init
			GOTO	MP_PlayGreetingMessageRet
MP_PlayGreetingMessageEOM:
			GOTO	MP_PlayGreetingMessageRet
MP_PlayGreetingMessageRet:

			RETURN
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
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	MP_PauseW_01
; DTMF tone detected

			GOTO	MP_PauseW_Ret
MP_PauseW_01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_PauseW_Ret
; time finished
			GOTO	MP_PauseW_Ret
MP_PauseW_Ret:
			RETURN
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
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSS	STATUS,Z
			GOTO	MP_PauseW_01
; DTMF tone detected

			GOTO	MP_PauseA_Ret
MP_PauseA_01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_PauseA_Ret
; time finished
			GOTO	MP_PauseA_Ret
MP_PauseA_Ret:
			RETURN
;--------------------------------------------------------------------
MP_HUP_StateInit:
; occupy the phone line
			CALL	OH_On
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
			CALL	MP_RingDetectInit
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
			RETLW	0xFF	; not detected
			RETLW	0x00	; success

;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone detected
CheckDTMF_Presense:
			BSF	STATUS,Z
			BTFSS	PORTA,_Est
			BCF	STATUS,Z
			BTFSS	STATUS,Z
			RETLW	0xFF	; not detected
			RETLW	0x00	; success

;--------------------------------------------------------------------
; out: W=gigit ('0'=0x0A,'1'=0x01,.. '9'=0x09)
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
			CALL	SetDTMF_DropoutTimeout
GetDTMF_w01a:
			CALL	ClearElapsedTime
GetDTMF_w01:
			BTFSC	PORTA,_Est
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
DisablePlay:
			MOVLW	(1<<_NotREC)|(1<<_NotPLAYE)|(_NotPLAYL)
			MOVWF	RAMportE
			CALL	UpdatePortE
			RETURN
;--------------------------------------------------------------------
StartPlay:
			CALL	DisablePlay
			BCF	RAMportE,_NotPLAYE
			CALL	UpdatePortE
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
			CALL	SetActLED_OffTimeout
			GOTO	ClearActLED_ElapsedTime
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
;_ActLED_Play		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x20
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
_OH_Timeout		EQU	D'24272'	; about 1 sec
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
_PauseW_TimeoutG	EQU	0x02
_PauseW_Timeout		EQU	0xFFFF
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
SetDTMF_DropoutTimeout:
_DTMF_DropoutTimeoutG	EQU	0x00
_DTMF_DropoutTimeout	EQU	D'3636'
			MOVLW	_DTMF_DropoutTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_DTMF_DropoutTimeout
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
#include	"pcf8583.asm"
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
			MOVWF	BitMask
			MOVF	DTMF_Code,w
			CALL	GetScanMask
			MOVWF	ScanMask
; reprogram PORTC to out according to the mask
; reset column bit
			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDWF	RAMportC,f
; rows
			MOVF	BitMask,w
			ANDWF	RAMportB,w
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVWF	PORTB	; TRISB		; Set data direction for PORTC
			BCF	STATUS,RP0

		MOVF	RAMportC,w
		BSF	STATUS,RP0
		MOVWF	PORTC	; TRISC		; Set data direction for PORTC
		BCF	STATUS,RP0

; update ports
			MOVLW	0xFF
			XORWF	ScanMask,w
			ANDWF	RAMportC,w
			MOVWF	PORTC

			MOVF	BitMask,w
			ANDWF	RAMportB,w
			MOVWF	PORTB

	CALL	Delay50ms
; reprogram PORTC to original state
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTC
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

;		CALL	Delay50ms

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
			RETLW	0x00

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
			RETLW	0x00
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

			MOVLW	(1<<_NotREC)|(1<<_NotPLAYE)|(_NotPLAYL)
			MOVWF	RAMportE
			MOVWF	PORTE
; initialize ports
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
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
DisplayMessage:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendCharW

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

;--------------------------------------------------------------------
; with zero offset
GetDataByteZ:
			MOVLW	0x00
;			GOTO	GetDataByte
;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=offset
; note: should be called from program memory page 0
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
			CALL	GetDataByte01
; reset to program memory page 0
			CLRF	PCLATH
			RETURN
GetDataByte01:
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

#if $	>= 0x1000
	ERROR	"Program memory overflow"
#endif
			ORG	0x1000
#if !PIC16F877
	ERROR	"Not supported PIC type"
#endif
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
			RETLW	LF
_ID_StringLength	EQU	$-ID_String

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
;--------------------------------------------------------------------
			END
