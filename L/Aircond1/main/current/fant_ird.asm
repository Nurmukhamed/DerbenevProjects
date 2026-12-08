;SaveIR_DataToBufferInit

#define	DISPLAY_RAW_CODES 0

#define	_IR_PORT	PORTB
#define	_IR_BIT		_NotIR_Det

#if LED_DEBUG
#define	_RAM_LED_PORT	IntRAMportB	;RAMportB
#define	_LED_PORT	PORTB
#define	_LED_BIT	_RedLED_Multi
#endif

#if 1
GetRawIR_DataInit:
			CALL	IRD_InitState
			CALL	SetWaitIR_Timeout
			CALL	ClearElapsedTime
#if LED_DEBUG
; LED initially off
		BCF	_RAM_LED_PORT,_LED_BIT
		MOVF	_RAM_LED_PORT,w
		MOVWF	_LED_PORT
#endif
			RETURN
#endif

;--------------------------------------------------------------------
; out:	W=0x00	- no data (timeout)
; 	W=0xFF	- error
;	W=0x01	- valid 'raw code' detected
GetRawIR_Data:
			CALL	IRD_InitState
			CALL	SetWaitIR_Timeout
			CALL	ClearElapsedTime
#if LED_DEBUG
; LED initially off
		BCF	_RAM_LED_PORT,_LED_BIT
		MOVF	_RAM_LED_PORT,w
		MOVWF	_LED_PORT
#endif
GetRawIR_DataNoInit:
; waiting for the first IR pulse
WaitFirstPulse:
			CLRWDT
			CALL	IncElapsedTime	; 9
			CALL	TimeoutCheck	; 18
			BTFSC	STATUS,Z
			GOTO	GetIR_DataRetNoData	; if timeout

			BTFSC	_IR_PORT,_IR_BIT
			GOTO	WaitFirstPulse

			BSF	Flag,_LowLevel
			GOTO	CountLowLevel
;--------------------------------------------------------------------
; Check results
GetRawIR_DataFin:
#if DISPLAY_RAW_CODES
	CALL	PrintIR_DataBuffer
#endif
			MOVLW	_FinishedState
			SUBWF	IR_ProcessState,w
			BTFSC	STATUS,Z
			RETLW	0x01		; valid code
			RETLW	0xFF

;--------------------------------------------------------------------
; This is level 1
;----------------- HIGH LEVEL ---------------
CountHighLevel0a:
			CLRWDT
#if LED_DEBUG
			BSF	_RAM_LED_PORT,_LED_BIT
			MOVF	_RAM_LED_PORT,w
			MOVWF	_LED_PORT
#else
			GOTO	$+1
			GOTO	$+1
#endif
			GOTO	CountHighLevel0
CountHighLevel:
			CLRWDT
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
			BTFSC	_IR_PORT,_IR_BIT
			GOTO	CountHighLevel0a
; got low level - high-level pulse is finished
#if DISPLAY_RAW_CODES
		CALL	SaveIR_DataToBuffer
#else
		CALL	ProcessIR_Data
#endif
			BSF	Flag,_LowLevel
			GOTO	CountLowLevel

CountLowLevel0a:
			CLRWDT
#if LED_DEBUG
			BCF	_RAM_LED_PORT,_LED_BIT
			MOVF	_RAM_LED_PORT,w
			MOVWF	_LED_PORT
#else
			GOTO	$+1
			GOTO	$+1
#endif
			GOTO	CountLowLevel0

;----------------- LOWER LEVEL ---------------
CountLowLevel:
			CLRWDT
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
			BTFSS	_IR_PORT,_IR_BIT
			GOTO	WaitEndOfLowPulse

; overflow condition
			GOTO	GetRawIR_DataFin
; try from the beginning
;			GOTO	GetRawIR_Data
CountLowLevel2:
; check if low level is finished
			BTFSS	_IR_PORT,_IR_BIT
			GOTO	CountLowLevel0a
; got high level - low-level pulse is finished
#if DISPLAY_RAW_CODES
		CALL	SaveIR_DataToBuffer
#else
		CALL	ProcessIR_Data
#endif

			BCF	Flag,_LowLevel
			GOTO	CountHighLevel

;--------------------------------------------------------------------
ProcessIR_Data:
			MOVF	IR_ProcessState,w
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
			GOTO	IRD_InitState
_WaitStartState		EQU	($-ProcessTable)
			GOTO	WaitStartState
_WaitStartPauseState	EQU	($-ProcessTable)
			GOTO	WaitStartPauseState
_ProcessCurrentBitState	EQU	($-ProcessTable)
			GOTO	ProcessCurrentBitState
_FinishedState		EQU	($-ProcessTable)
			GOTO	FinishedState
_FinishedErrorState	EQU	($-ProcessTable)
			GOTO	FinishedErrorState
ProcessTableEnd:
;--------------------------------------------------------------------
IRD_InitState:
#if 1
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
#endif
; change state
			MOVLW	_WaitStartState
			MOVWF	IR_ProcessState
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

; change state
			MOVLW	_WaitStartPauseState
			MOVWF	IR_ProcessState
			GOTO	WaitStartStateRet
WaitStartStateNotDet:

WaitStartStateRet:
			RETURN
;--------------------------------------------------------------------
WaitStartPauseState:
; check if it is a silence interval
			BTFSC	Flag,_LowLevel
			GOTO	WaitStartPauseStateRet
; verify start pulse length (Min)
		MOVLW	HIGH	_StartPauseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	WaitStartPauseState01nz
; Compare lower bytes
		MOVLW	LOW	_StartPauseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
WaitStartPauseState01nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	WaitStartPauseStateNotDet
; If IR_LengthCounter>=_StartPauseLengthMin Value then we're here

; verify start pulse length (Max)
		MOVLW	HIGH	_StartPauseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	WaitStartPauseState02nz
; Compare lower bytes
		MOVLW	LOW	_StartPauseLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
WaitStartPauseState02nz:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	WaitStartPauseStateNotDet
; If IR_LengthCounter<_StartPauseLengthMax Value then we're here
; Start pause detected

			MOVLW	CodeBuffer
			MOVWF	FSR
			MOVLW	_CodeLengthInBits
			MOVWF	BitCounter
			MOVLW	0x80
			MOVWF	BitMask
; change state
;		MOVLW	'*'
;		CALL	T_SendChar

			MOVLW	_ProcessCurrentBitState
			MOVWF	IR_ProcessState
			GOTO	WaitStartPauseStateRet
WaitStartPauseStateNotDet:

WaitStartPauseStateRet:
			RETURN
;--------------------------------------------------------------------
ProcessCurrentBitState:
; check if it is a pause interval
			BTFSC	Flag,_LowLevel
			GOTO	ProcessCurrentBitState99
; verify pause length for '0'
; veryfy pause length (Min)
		MOVLW	HIGH	_ZeroBitPauseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState01nz
; Compare lower bytes
		MOVLW	LOW	_ZeroBitPauseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState01nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot0
; If IR_LengthCounter>=_ZeroBitPauseLengthMin Value then we're here

; verify pulse length (Max)
		MOVLW	HIGH	_ZeroBitPauseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState02nz
; Compare lower bytes
		MOVLW	LOW	_ZeroBitPauseLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState02nz:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot0
; If IR_LengthCounter<_ZeroBitPauseLengthMax Value then we're here
; '0' bit detected successfully
		MOVLW	0xFF
		XORWF	BitMask,w
		ANDWF	INDF,f
PrepareForNextBit:
		DECF	BitCounter,f
		BTFSS	STATUS,Z
		GOTO	Skip00
; all bits placed to memory
; clear remaining bits
ProcessCurrentBit03s:
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C
		GOTO	ProcessCurrentBit03f
		MOVLW	0xFF
		XORWF	BitMask,w
		ANDWF	INDF,f
		GOTO	ProcessCurrentBit03s
ProcessCurrentBit03f:
; change state
		MOVLW	_FinishedState
		MOVWF	IR_ProcessState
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
		MOVWF	IR_ProcessState
		GOTO	ProcessCurrentBitStateRet
Skip01:
		GOTO	ProcessCurrentBitStateRet
ProcessCurrentBitStateNot0:
; try to detect '1'
; verify pulse length (Min)
		MOVLW	HIGH	_OneBitPauseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState03nz
; Compare lower bytes
		MOVLW	LOW	_OneBitPauseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState03nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNot1
; If IR_LengthCounter>=_ZeroBitPauseLengthMin Value then we're here

; verify pulse length (Max)
		MOVLW	HIGH	_OneBitPauseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState04nz
; Compare lower bytes
		MOVLW	LOW	_OneBitPauseLengthMax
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
			MOVWF	IR_ProcessState
			GOTO	ProcessCurrentBitStateRet
; This is pulse interval (verify sync pulse)
ProcessCurrentBitState99:
;		GOTO	ProcessCurrentBitStateRet	; $$$
; verify allowed pause interval
; verify pause length (Min)
		MOVLW	HIGH	_SyncPulseLengthMin
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState99nz
; Compare lower bytes
		MOVLW	LOW	_SyncPulseLengthMin
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState99nz:
		BTFSS	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNotP
; If IR_LengthCounter>=_SyncPulseLengthMin Value then we're here

; verify pulse length (Max)
		MOVLW	HIGH	_SyncPulseLengthMax
		SUBWF	IR_LengthCounterH,w	; W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	ProcessCurrentBitState99nz1
; Compare lower bytes
		MOVLW	LOW	_SyncPulseLengthMax
		SUBWF	IR_LengthCounterL,w	; W:=ElapsedTimeL-nn
ProcessCurrentBitState99nz1:
		BTFSC	STATUS,C		; C=0 of (-)
		GOTO	ProcessCurrentBitStateNotP
; If IR_LengthCounter<_SyncPulseLengthMax Value then we're here
; sync pulse interval detected successfully
;
; do nothing here
		GOTO	ProcessCurrentBitStateRet
ProcessCurrentBitStateNotP:
; pause interval not verified
			MOVLW	_FinishedErrorState
			MOVWF	IR_ProcessState
			GOTO	ProcessCurrentBitStateRet
ProcessCurrentBitStateNoDet:

ProcessCurrentBitStateRet:
			RETURN
;--------------------------------------------------------------------
FinishedState:
; verify CodeBuffer

; should not go further (no extra data allowed)
;			MOVLW	_FinishedErrorState
;			MOVWF	IR_ProcessState
			RETURN

;--------------------------------------------------------------------
FinishedErrorState:
; do nothing

; change state
			MOVLW	_InitState
			MOVWF	IR_ProcessState
			RETURN

;--------------------------------------------------------------------
ProcessIR_DataError:
			MOVLW	_ProcessIR_DataError
			GOTO	CriticalError
;--------------------------------------------------------------------
GetIR_DataRetNoData:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
#if	DISPLAY_RAW_CODES 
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
#endif

;--------------------------------------------------------------------
; initialize IR_DataBuffer
SaveIR_DataToBufferInit:
#if	DISPLAY_RAW_CODES 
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
			MOVWF	IR_ProcessState
	MOVLW	D'00'
	MOVWF	SkipCounter
#endif
			RETURN



;--------------------------------------------------------------------
; in: IR_LengthCounterH, IR_LengthCounterL
; in: Flag,_LowLevel
; out: Z=1 if buffer overflow
SaveIR_DataToBuffer:
#if	DISPLAY_RAW_CODES 

	MOVF	SkipCounter,f
	BTFSC	STATUS,Z
	GOTO	SaveIR_DataToBuffer01
	DECF	SkipCounter,f
	RETURN
SaveIR_DataToBuffer01:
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
SaveIR_DataToBufferRet:
#endif
			RETURN
;--------------------------------------------------------------------
_WaitIR_Timeout		EQU	D'2000'		;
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


