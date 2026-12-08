; Date: 2004-0310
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
#define	VERSION_STRING7	'0'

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
#if 1
T_Loop01:
			CALL	T_GetCharW
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalMenuExit
			MOVF	TempChar,w
	 		CALL	T_SendCharW

			GOTO	T_Loop01
#endif
TerminalMenuExit:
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
			CALL	SetActLED_Ready
; change state
			MOVLW	_MP_RingDetect
			MOVWF	MainProcessState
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
MP_RingDetect:
			RETURN
;--------------------------------------------------------------------
CriticalError:
; print error code to terminal
; $$$
			GOTO	ResetVector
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
			RETLW	0x10
			RETLW	0x00
			RETLW	0x00
;_ActLED_Ready		EQU	($-ActLED_OnTable)/3
			RETLW	0x80
			RETLW	0x00
			RETLW	0x00
;_ActLED_Ringing	EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x09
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
#include	"s877hw.asm"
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
			GOTO	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	PowerupDelayLoop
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

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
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
; get current character from table in program memory
; in: W=offset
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

#if PIC16F877
			ORG	0x1000
#else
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
			END
