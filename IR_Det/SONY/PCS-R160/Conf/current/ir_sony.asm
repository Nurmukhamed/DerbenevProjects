; Date: 2003-0731
;------- Project 'SONY IR Remote decoder' -------
; Status: partially OK

#define CLOCK	D'4000000'
#define	PIC12F629	1
#define DEBUG		0

#define _CodeLengthInBits	D'20'	; for CONF
;#define _CodeLengthInBits	D'12'	; for TV

#define LED_DEBUG	1

			TITLE	"PROJECT"
			LIST P=12F629
			RADIX	DEC
; bandgap bits
#define	BG1	D'13'
#define	BG0	D'12'
BANDGAP	SET	((1<<BG1)^0xFFFF) & ((1<<D'11')^0xFFFF) & ((1<<D'10')^0xFFFF) & ((1<<D'9')^0xFFFF)

#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG   BANDGAP & _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	InitSerial
#if DEBUG
	CALL	SaveIR_DataToBufferInit
	BSF	Flag,_LowLevel
_TestData	EQU	(D'600'/_CycleTime)
	MOVLW	HIGH	_TestData
	MOVWF	IR_LengthCounterH

	MOVLW	LOW	_TestData
	MOVWF	IR_LengthCounterL

; Start pulse detected

			MOVLW	CodeBuffer
			MOVWF	FSR
			MOVLW	_CodeLengthInBits
			MOVWF	BitCounter
			MOVLW	0x80
			MOVWF	BitMask
; change state
			MOVLW	_ProcessCurrentBitState
			MOVWF	ProcessState

	MOVLW	0x1C
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	CALL	ProcessCurrentBitState
	MOVLW	0x1B
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	CALL	ProcessCurrentBitState

	MOVLW	0x1C
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	CALL	ProcessCurrentBitState
	CALL	ProcessCurrentBitState
	MOVLW	0x1B
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
;
	MOVLW	0x2F
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x1B
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x2E
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	CALL	ProcessCurrentBitState

	MOVLW	0x1A
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x2D
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x19
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	CALL	ProcessCurrentBitState
;
	MOVLW	0x2D
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x19
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x2D
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState
	MOVLW	0x19
	MOVWF	IR_LengthCounterL
	CALL	ProcessCurrentBitState

	CALL	ProcessCurrentBitState

	GOTO	$

	MOVLW	0x00
	MOVWF	ElapsedTimeG

	MOVLW	0x00
	MOVWF	ElapsedTimeH

	MOVLW	0x00
	MOVWF	ElapsedTimeL
;
	MOVLW	0x00
	MOVWF	TimeoutG

	MOVLW	0x00
	MOVWF	TimeoutH

	MOVLW	0x00
	MOVWF	TimeoutL
	CLRWDT
	CALL	TimeoutCheck
	GOTO	$
#endif
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	SaveIR_DataToBufferInit
			CALL	GetRawIR_Data
		MOVWF	ReturnCode
#if 0

		MOVLW	'U'
		CALL	T_SendChar

		MOVF	ReturnCode,w
		CALL	T_SendChar

		MOVF	ProcessState,w
		CALL	T_SendChar

		MOVF	BitCounter,w
		CALL	T_SendChar
#endif
		MOVF	ReturnCode,w
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	MainCycle01

		MOVLW	'#'
		CALL	T_SendChar
		MOVF	CodeBuffer+0x00,w
		CALL	T_SendChar
		MOVF	CodeBuffer+0x01,w
		CALL	T_SendChar
		MOVF	CodeBuffer+0x02,w
		CALL	T_SendChar
MainCycle01:
;		MOVLW	'U'
;		CALL	T_SendChar
		
			GOTO	MainCycle

;--------------------------------------------------------------------
; out:	W=0x00	- no data (timeout)
; 	W=0xFF	- error
;	W=0x01	- valid 'raw code' detected
GetRawIR_Data:
			CALL	SetWaitIR_Timeout
			CALL	ClearElapsedTime
#if LED_DEBUG
; LED initially off
		BCF	RAM_GPIO,_AmberLED
		MOVF	RAM_GPIO,w
		MOVWF	GPIO
#endif

; waiting for the first IR pulse
WaitFirstPulse:
			CLRWDT

			CALL	IncElapsedTime	; 9
			CALL	TimeoutCheck	; 18
			BTFSC	STATUS,Z
			GOTO	GetIR_DataRetNoData	; if timeout

			BTFSC	GPIO,_IR_Data
			GOTO	WaitFirstPulse

			BSF	Flag,_LowLevel
			GOTO	CountLowLevel
;--------------------------------------------------------------------
; Check results
GetRawIR_DataFin:
	CALL	PrintIR_DataBuffer
			MOVLW	_FinishedState
			SUBWF	ProcessState,w
			BTFSC	STATUS,Z
			RETLW	0x01		; valid code
			RETLW	0xFF

;--------------------------------------------------------------------
; This is level 1
;----------------- HIGH LEVEL ---------------
CountHighLevel0a:
			CLRWDT
#if LED_DEBUG
			BSF	RAM_GPIO,_AmberLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#else
			GOTO	$+1
			GOTO	$+1
#endif
			GOTO	CountHighLevel0
CountHighLevel:
; $$$
; initialize counter
			MOVLW	.1	; initial value
			MOVWF	IR_LengthCounterL
			CLRF	IR_LengthCounterH
CountHighLevel0:
; one internal cycle is 30
; increment counter
			INCFSZ	IR_LengthCounterL,f
			GOTO	CountHighLevel1
			INCF	IR_LengthCounterH,f
CountHighLevel1:
; check data for maximum allowable value
			CALL	CounterCheck	; 14 CLK
			BTFSS	STATUS,Z	; overflow if Z
			GOTO	CountHighLevel2
; Too long high-level pulse, it means the end of IR packet
			GOTO	GetRawIR_DataFin

CountHighLevel2:
; check if pulse is finished
			BTFSC	GPIO,_IR_Data
			GOTO	CountHighLevel0a
; got low level - high-level pulse is finished
;		CALL	ProcessIR_Data
		CALL	SaveIR_DataToBuffer
			BSF	Flag,_LowLevel
			GOTO	CountLowLevel

CountLowLevel0a:
			CLRWDT
#if LED_DEBUG
			BCF	RAM_GPIO,_AmberLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#else
			GOTO	$+1
			GOTO	$+1
#endif
			GOTO	CountLowLevel0

;----------------- LOWER LEVEL ---------------
CountLowLevel:
; $$$
; initialize counter
			MOVLW	.1	; initial value
			MOVWF	IR_LengthCounterL
			CLRF	IR_LengthCounterH
CountLowLevel0:
			INCFSZ	IR_LengthCounterL,f
			GOTO	CountLowLevel1
			INCF	IR_LengthCounterH,f
CountLowLevel1:
; check for maximum allowable value
			CALL	CounterCheck	; 14 CLK
			BTFSS	STATUS,Z	; overflow if Z
			GOTO	CountLowLevel2
; Too long low-level pulse, wait until it ends
WaitEndOfLowPulse:
			CLRWDT
			BTFSS	GPIO,_IR_Data
			GOTO	WaitEndOfLowPulse

; overflow condition
			GOTO	GetRawIR_DataFin
; try from the beginning
;			GOTO	GetRawIR_Data
CountLowLevel2:
; check if low level is finished
			BTFSS	GPIO,_IR_Data
			GOTO	CountLowLevel0a
; got high level - low-level pulse is finished
;	CALL	ProcessIR_Data
		CALL	SaveIR_DataToBuffer

			BCF	Flag,_LowLevel
			GOTO	CountHighLevel

;--------------------------------------------------------------------
ProcessIR_Data:
			MOVF	ProcessState,w
			MOVWF	Offset			; check for range
			SUBLW	ProcessTableEnd-ProcessTable-1
			BTFSS	STATUS,C
			GOTO	ProcessIR_DataError		;C=0 if (-)
	
			MOVLW	LOW ProcessTable		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH ProcessTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH

			MOVF	Offset,w
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
ProcessTable:
_InitState		EQU	($-ProcessTable)
			GOTO	InitState
_WaitStartState		EQU	($-ProcessTable)
			GOTO	WaitStartState
_ProcessCurrentBitState	EQU	($-ProcessTable)
			GOTO	ProcessCurrentBitState
_FinishedState		EQU	($-ProcessTable)
			GOTO	FinishedState
_FinishedErrorState	EQU	($-ProcessTable)
			GOTO	FinishedErrorState
_TestState		EQU	($-ProcessTable)
			GOTO	TestState
ProcessTableEnd:
;--------------------------------------------------------------------
InitState:
; clear result buffer
			MOVLW	CodeBuffer
			MOVWF	FSR
InitState01:
			CLRF	INDF
			INCF	FSR,f
			MOVLW	CodeBufferEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	InitState01
; change state
			MOVLW	WaitStartState
			MOVWF	ProcessState
			RETURN
;--------------------------------------------------------------------
WaitStartState:
; check if it is a pulse interval
			BTFSS	Flag,_LowLevel
			GOTO	WaitStartStateRet
; verify start pulse length (Min)
		MOVLW	HIGH	_StartPulseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	WaitStartState01nz
; Compare lower bytes
		MOVLW	LOW	_StartPulseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
WaitStartState01nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	WaitStartStateNotDet
; If IR_LengthCounter>=_StartPulseLengthMin Value then we're here

; verify start pulse length (Max)
		MOVLW	HIGH	_StartPulseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	WaitStartState02nz
; Compare lower bytes
		MOVLW	LOW	_StartPulseLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
WaitStartState02nz:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	WaitStartStateNotDet
; If IR_LengthCounter<_StartPulseLengthMax Value then we're here
; Start pulse detected

			MOVLW	CodeBuffer
			MOVWF	FSR
			MOVLW	_CodeLengthInBits
			MOVWF	BitCounter
			MOVLW	0x80
			MOVWF	BitMask
; change state
			MOVLW	_ProcessCurrentBitState
			MOVWF	ProcessState
			GOTO	WaitStartStateRet
WaitStartStateNotDet:

WaitStartStateRet:
			RETURN
;--------------------------------------------------------------------
ProcessCurrentBitState:
; check if it is a pulse interval
			BTFSS	Flag,_LowLevel
			GOTO	ProcessCurrentBitState99
; verify pulse length for '0'
; veryfy pulse length (Min)
		MOVLW	HIGH	_ZeroBitPulseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState01nz
; Compare lower bytes
		MOVLW	LOW	_ZeroBitPulseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState01nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot0
; If IR_LengthCounter>=_ZeroBitPulseLengthMin Value then we're here

; verify pulse length (Max)
		MOVLW	HIGH	_ZeroBitPulseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState02nz
; Compare lower bytes
		MOVLW	LOW	_ZeroBitPulseLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState02nz:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot0
; If IR_LengthCounter<_ZeroBitPulseLengthMax Value then we're here
; '0' bit detected successfully
		MOVLW	0xFF
		XORWF	BitMask,w
		ANDWF	INDF,f
PrepareForNextBit:
		DECF	BitCounter,f
		BTFSS	STATUS,Z
		GOTO	Skip00
; all bits placed to memory
; change state
		MOVLW	_FinishedState
		MOVWF	ProcessState
		GOTO	ProcessCurrentBitStateRet
Skip00:
		RRF	BitMask,f
		BTFSS	STATUS,C
		GOTO	Skip01
		MOVLW	0x80
		MOVWF	BitMask
		INCF	FSR,f
; check FSR range
		MOVLW	CodeBufferEnd+1
		SUBWF	FSR,w
		BTFSS	STATUS,Z
		GOTO	Skip01
; data buffer overflow error
		MOVLW	_FinishedErrorState
		MOVWF	ProcessState
		GOTO	ProcessCurrentBitStateRet
Skip01:
		GOTO	ProcessCurrentBitStateRet
ProcessCurrentBitStateNot0:
; try to detect '1'
; verify pulse length (Min)
		MOVLW	HIGH	_OneBitPulseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState03nz
; Compare lower bytes
		MOVLW	LOW	_OneBitPulseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState03nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot1
; If IR_LengthCounter>=_ZeroBitPulseLengthMin Value then we're here

; verify pulse length (Max)
		MOVLW	HIGH	_OneBitPulseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState04nz
; Compare lower bytes
		MOVLW	LOW	_OneBitPulseLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState04nz:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot1
; If IR_LengthCounter<_ZeroBitPulseLengthMax Value then we're here
; '1' bit detected successfully
		MOVF	BitMask,w
		IORWF	INDF,f
		GOTO	PrepareForNextBit
ProcessCurrentBitStateNot1:
; not '0' nor '1'
			MOVLW	_FinishedErrorState
			MOVWF	ProcessState
			GOTO	ProcessCurrentBitStateRet
; This is pause interval
ProcessCurrentBitState99:
;		GOTO	ProcessCurrentBitStateRet	; $$$
; verify allowed pause interval
; verify pause length (Min)
		MOVLW	HIGH	_PauseIntervalLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState99nz
; Compare lower bytes
		MOVLW	LOW	_PauseIntervalLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState99nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNotP
; If IR_LengthCounter>=_PauseIntervalLengthMin Value then we're here

; verify pulse length (Max)
		MOVLW	HIGH	_PauseIntervalLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState99nz1
; Compare lower bytes
		MOVLW	LOW	_PauseIntervalLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState99nz1:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNotP
; If IR_LengthCounter<_PauseIntervalLengthMin Value then we're here
; pause interval detected successfully
;
; do nothing here
		GOTO	ProcessCurrentBitStateRet
ProcessCurrentBitStateNotP:
; pause interval not verified
			MOVLW	_FinishedErrorState
			MOVWF	ProcessState
			GOTO	ProcessCurrentBitStateRet
ProcessCurrentBitStateNoDet:

ProcessCurrentBitStateRet:
			RETURN
;--------------------------------------------------------------------
FinishedState:
; verify CodeBuffer

; should not go further (no extra data allowed)
;			MOVLW	_FinishedErrorState
;			MOVWF	ProcessState
			RETURN

;--------------------------------------------------------------------
FinishedErrorState:
; do nothing
			RETURN

;--------------------------------------------------------------------
TestState:
			RETURN

;--------------------------------------------------------------------
ProcessIR_DataError:
			MOVLW	_ProcessIR_DataError
			GOTO	CriticalError
;--------------------------------------------------------------------
GetIR_DataRetNoData:
			BSF	STATUS,Z
			RETLW	0x00
#if 0
; process final data
			MOVLW	0x1			; expected characters in RX buffer
			SUBWF	RX_CharsCount,w
			BTFSS	STATUS,Z
			GOTO	GetIR_DataRet01
			MOVF	IR_KeyCode,w
			GOTO	GetIR_DataRetFin
GetIR_DataRet01:
			ANDLW	0x00	; no data detected
GetIR_DataRetFin:
#endif
	CALL	PrintIR_DataBuffer
	RETLW	0x00
;			RETURN

;--------------------------------------------------------------------
PrintIR_DataBuffer:
			MOVLW	0x55
			CALL	T_SendChar

			MOVLW	IR_DataBuffer
			MOVWF	FSR
PrintIR_DataBuffer01:
			MOVF	INDF,w
			CALL	T_SendChar

			INCF	FSR,f
			MOVLW	IR_DataBuffer+_IR_DataBufferLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	PrintIR_DataBuffer01
			RETURN

;--------------------------------------------------------------------
; initialize IR_DataBuffer
SaveIR_DataToBufferInit:
			MOVLW	IR_DataBuffer
			MOVWF	FSR
SaveIR_DataToBufferInit01:
			CLRF	INDF
			INCF	FSR,f
			MOVLW	IR_DataBuffer+_IR_DataBufferLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	SaveIR_DataToBufferInit01

			MOVLW	IR_DataBuffer
			MOVWF	FSR
; 
			MOVLW	_WaitStartState
			MOVWF	ProcessState
			RETURN

;--------------------------------------------------------------------
; in: IR_LengthCounterH, IR_LengthCounterL
; in: Flag,_LowLevel
; out: Z=1 if buffer overflow
SaveIR_DataToBuffer:
; set bit 15 to 1 if HIGH level
		BTFSS	Flag,_LowLevel
;		GOTO	SaveIR_DataToBufferRet
		BSF	IR_LengthCounterH,7
			MOVLW	IR_DataBuffer+_IR_DataBufferLength
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	SaveIR_DataToBufferFin
			MOVF	IR_LengthCounterH,w
			MOVWF	INDF
			INCF	FSR,f

			MOVLW	IR_DataBuffer+_IR_DataBufferLength
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	SaveIR_DataToBufferFin
			MOVF	IR_LengthCounterL,w
			MOVWF	INDF
			INCF	FSR,f

			GOTO	SaveIR_DataToBufferRet
SaveIR_DataToBufferFin:
#if 0
; send data 
			MOVLW	0xFF
			CALL	T_SendChar
			MOVLW	IR_DataBuffer
			MOVWF	FSR
SendIR_Data01:
			MOVF	INDF,w
			CALL	T_SendChar
			INCF	FSR,f
			MOVLW	IR_DataBuffer+_IR_DataBufferLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	SendIR_Data01
; $$$
#endif
SaveIR_DataToBufferRet:
			RETURN
;--------------------------------------------------------------------
_WaitIR_Timeout		EQU	D'1000'		;
_WaitIR_TimeoutG	EQU	D'0'		; about 3 seconds
SetWaitIR_Timeout:
			MOVLW	_WaitIR_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitIR_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitIR_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_ClearIR_Timeout	EQU	D'5000'		;
_ClearIR_TimeoutG	EQU	D'0'		;
SetClearIR_Timeout:
			MOVLW	_ClearIR_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ClearIR_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ClearIR_Timeout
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
IE0:			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
IncElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
; out: zero flag is set if ElapsedTime>Timeout
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	TimeoutCheckNZ_G	; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	TimeoutCheckNZ_H	; C=0 if (-) ElapsedTimeH<SpecifiedTimeH

; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00
TimeoutCheckNZ_G:
			GOTO	$+1
			GOTO	$+1
TimeoutCheckNZ_H:
			NOP
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			BSF	STATUS,Z
			RETLW	0x00
TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
; 14 clocks (including call)
; 
CounterCheck:
; Compare higher bytes
			MOVLW	HIGH _HighCountValue
			SUBWF	IR_LengthCounterH,w		;
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz1
; Compare lower bytes
			NOP
			MOVLW	LOW _HighCountValue
			SUBWF	IR_LengthCounterL,w		;
Cmpr_notz:
			BTFSS	STATUS,C		;
			GOTO	CC_Exit
			NOP
; Counter is more or equal than max. value
			BSF	STATUS,Z
			RETLW	0			;
CC_Exit:
			BCF	STATUS,Z
			RETLW	1			;
Cmpr_notz1:
			GOTO	Cmpr_notz

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
CriticalError:
			CLRWDT
			CALL	AmberLED_On
			CALL	Delay100ms
			CALL	AmberLED_Off
			CALL	Delay100ms
			GOTO	CriticalError

;--------------------------------------------------------------------
AmberLED_On:
			BSF	RAM_GPIO,_AmberLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
AmberLED_Off:
			BCF	RAM_GPIO,_AmberLED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN

;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			GOTO	Delay10ms
#if CLOCK==D'4000000'
; 10000 =83*120+36+2+2
Delay10ms:
			MOVLW	D'83'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
; 36
			MOVLW	D'8'
			MOVWF	DelayVal02
Delay10ms03:
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms03
			NOP
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value
#endif

;--------------------------------------------------------------------
#include		"rs232sw.asm"

;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F629
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0
			RETURN
#endif

;--------------------------------------------------------------------
			END

