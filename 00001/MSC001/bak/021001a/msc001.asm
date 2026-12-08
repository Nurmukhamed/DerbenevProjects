; Date: 01-Oct-2002 Rev. A
;
;----- Customized timer -----


; PIC 12C508A (production version) or 16F628 (test version)

#define CLOCK	D'32768'
; 1 command=.12207 ms

#define 	PIC16F628	1
#define		DEBUG		0


			TITLE	"Project"

#if PIC16F628
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_ON & _LVP_OFF
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_ON & _LP_OSC
#endif

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"


			ORG	0000h

			GOTO	PowerOnInit
#if !PIC16F628
			RETLW	'M'
			RETLW	'S'
			RETLW	'C'
			RETLW	'0'
			RETLW	'0'
			RETLW	'1'
			RETLW	' '
			RETLW	'P'
			RETLW	'r'
			RETLW	'o'
			RETLW	'j'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	' '
#else

			ORG	0005h
#endif
;--------------------------------------------------------------------
Init:
; startup sequence

#if 0
aaa:
		CLRWDT						; 1
		CALL	Delay223
		NOP
		GOTO	$+1

		MOVLW	1<<_LED_Control			; 1
		XORWF	Flag,f				; 1
			BTFSC	Flag,_LED_Control	; 1
			CALL	LED_On			; 7/1
			BTFSS	Flag,_LED_Control	; 1
			CALL	LED_Off			; 1/7

ADelay223:
			MOVLW	D'228'
			MOVWF	DelayVal01
ADelay01:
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
			NOP	;CLRWDT
			NOP	;CLRWDT
			DECFSZ	DelayVal01,f
			GOTO	ADelay01		; *35
			NOP

		GOTO	aaa
#endif

#if 0
			CALL	Delay1s
			CALL	EnableOut
			CALL	Delay1s
			CALL	DisableOut
#endif

#if 0
; set variables
			BsF	Flag,_OutSignalType

			MOVLW	D'1'
			MOVWF	ActiveTimeCounter
			MOVWF	TimeCounter
			MOVLW	D'2'
			MOVWF	PassiveTimeCounter
			BSF	Flag,_ActiveInterval

			CLRF	LoopCounter
			BCF	Flag,_OutControl	; enable output
; change state
			MOVLW	_SignalGenState
			MOVWF	State
	bcf	Flag,_ButtonStatus
		clrwdt
		call	BranchRoutine
		goto	$
#endif
			MOVLW	_MaxFuncValue
			MOVWF	TimeCounter
Startup01:
			CALL	SensorCheck		; 7
			BSF	Flag,_SensorStatus	; 1
			BTFSS	STATUS,Z		; 1
			BCF	Flag,_SensorStatus	; 1

			CALL	FuncCheck
			DECFSZ	TimeCounter,f
			GOTO	Startup01

; startup LED flash
			MOVLW	D'20'	; 20*50ms=1000ms LED on time
			MOVWF	LED_Counter
;--------------------------------------------------------------------
; 50ms = (409.6 commands @ 32768Hz OSC)
; this cycle is 409 commands. Every 10th adds correction +6.
; (409*10+6)*2 commands = 1000 ms exactly
MainProcess:
; timing correction (9/10 clocks) adjusts to +6 during 10 cycles
		INCF	RT_AdjustCounter,f
		MOVLW	D'10'
		SUBWF	RT_AdjustCounter,w
		BTFSC	STATUS,Z
		CLRF	RT_AdjustCounter

		MOVLW	D'6'	; 6 of 10 are +1
		SUBWF	RT_AdjustCounter,w
		BTFSS	STATUS,C
		GOTO	$+1	;
SkipTimeCorrection:

			CLRWDT				; 1
; check sensors
			CALL	SensorCheck		; 7
			BSF	Flag,_SensorStatus	; 1
			BTFSS	STATUS,Z		; 1
			BCF	Flag,_SensorStatus	; 1
; _SensorStatus=1 if button pressed (to ground)

; integrate button result
			CALL	FuncCheck		; 30
			BCF	Flag,_ButtonStatus	; 1
			BTFSC	Flag,_FuncResult	; 1
			BSF	Flag,_ButtonStatus	; 1
;	BCF	Flag,_ButtonStatus
;	BTFSC	Flag,_SensorStatus
;	BSF	Flag,_ButtonStatus
; _ButtonStatus=1 if button pressed

			CALL	BranchRoutine		; 100

; update output according to OutControl
			BTFSS	Flag,_OutControl	; 1
			CALL	DisableOut		; 7/1
			BTFSC	Flag,_OutControl	; 1
			CALL	EnableOut		; 1/7

#if !DEBUG
			CALL	Delay223
#endif

; flash the LED
			CALL	LED_Func		; 11
			BTFSC	Flag,_LED_Control	; 1
			CALL	LED_On			; 7/1
			BTFSS	Flag,_LED_Control	; 1
			CALL	LED_Off			; 1/7

			GOTO	MainProcess		; 2

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
DisableOut:
#if PIC16F628
			BCF	RAMportB,_OutSignal
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_OutSignal
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
EnableOut:
#if PIC16F628
			BSF	RAMportB,_OutSignal
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_OutSignal
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
LED_On:
#if PIC16F628
			BSF	RAMportB,_LED
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_LED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
LED_Off:
#if PIC16F628
			BCF	RAMportB,_LED
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_LED
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			RETLW	0x00

;--------------------------------------------------------------------
CriticalError:
	CALL	DisableOut
	CALL	Delay641
	CALL	LED_On
	CALL	Delay641
	CALL	LED_Off
	GOTO	CriticalError

;--------------------------------------------------------------------
Delay641:

Delay223:
			MOVLW	D'21'
			MOVWF	DelayVal01
Delay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP	;CLRWDT
			DECFSZ	DelayVal01,f
			GOTO	Delay01		; *10
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP

			RETLW	0x00

;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
SensorCheck:
			ANDLW	0x00
#if PIC16F628
			BTFSC	PORTB,_IN1
#else
			BTFSC	GPIO,_IN1
#endif
			IORLW	0x01
			
			RETLW	0x00
;--------------------------------------------------------------------
; integrate sensor result
; timing: 30 (incl. CALL)
FuncCheck:
			BTFSC	Flag,_SensorStatus
			GOTO	IncFuncValue
			GOTO	DecFuncValue
FuncCheck01:

			RETLW	0x00
;--------------------------------------------------------------------
IncFuncValue:
			NOP
			INCF	FuncValueL,f
			BTFSC	STATUS,Z
			INCF	FuncValueH,f
; compare with maximum value
			MOVLW	HIGH _MaxFuncValue
			SUBWF	FuncValueH,w		;
			BTFSS	STATUS,C
			GOTO	IncTE_Exit01		; C=0 if (-)
			BTFSC	STATUS,Z
			GOTO	IncCompareL
			GOTO	IncTimeout01		;
IncTimeout01:
			GOTO	$+1
			GOTO	IncTimeout
IncTE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	IncTE_Exit
IncCompareL:
; Compare lower bytes
			MOVLW	LOW _MaxFuncValue
			SUBWF	FuncValueL,w		;
			BTFSS	STATUS,C		; C=0 of (-)
			GOTO	IncTE_Exit
			NOP
IncTimeout:
; set function to maximum value
			MOVLW	HIGH _MaxFuncValue
			MOVWF	FuncValueH
			MOVLW	LOW _MaxFuncValue
			MOVWF	FuncValueL

			BSF	Flag,_FuncResult
			GOTO	FuncCheck01
IncTE_Exit:
			GOTO	$+1
			GOTO	$+1
			NOP	;			BCF	Flag,_FuncResult
			GOTO	FuncCheck01
;--------------------------------------------------------------------
DecFuncValue:
			DECF	FuncValueL,f
			MOVLW	0xFF
			SUBWF	FuncValueL,w
			BTFSS	STATUS,Z
			GOTO	DecFuncValue01
			DECF	FuncValueH,f
			MOVLW	0xFF
			SUBWF	FuncValueH,w
			BTFSS	STATUS,Z
			GOTO	DecFuncValue02
; underflow - set function to zero
			CLRF	FuncValueH
			CLRF	FuncValueL
; reset result code
			BCF	Flag,_FuncResult
			GOTO	FuncCheck03
DecFuncValue01:
			NOP
			GOTO	$+1
			GOTO	$+1
DecFuncValue02:
			GOTO	FuncCheck03
FuncCheck03:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	FuncCheck01
;--------------------------------------------------------------------
; Timing: ?? (Incl. CALL)
LED_Func:
			MOVF	LED_Counter,f
			BTFSC	STATUS,Z
			GOTO	LED_FuncOff
; decrement LED counter
			DECF	LED_Counter,f
; LED_FuncOn:
			BSF	Flag,_LED_Control
			GOTO	LED_FuncRet
LED_FuncOff:
			BCF	Flag,_LED_Control
			GOTO	LED_FuncRet
LED_FuncRet:
			RETLW	0x00
;--------------------------------------------------------------------
#if CLOCK !=D'32768'
	ERROR	"Unsupported Clock value"
#endif

Delay1s:
; 8000
			MOVLW	D'10'
			MOVWF	DelayVal01
Delay1_01:
		MOVLW	D'79'
		MOVWF	DelayVal02
Delay1_02:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRWDT
		DECFSZ	DelayVal02,f
		GOTO	Delay1_02
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay1_01
			RETLW	0x00

;--------------------------------------------------------------------
_WaitForButtonReleaseState	EQU	0x00
_WaitForButtonPressState	EQU	0x01
_PressedTimeCountState		EQU	0x02
_SignalGenState			EQU	0x03
;--------------------------------------------------------------------
BranchRoutine:
			MOVLW	_WaitForButtonReleaseState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	WaitForButtonReleaseState
			MOVLW	_WaitForButtonPressState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	WaitForButtonPressState
			MOVLW	_PressedTimeCountState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	PressedTimeCountState
			MOVLW	_SignalGenState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	SignalGenState
			GOTO	CriticalError
BranchRoutineRet:
			RETLW	0x00

;--------------------------------------------------------------------
WaitForButtonReleaseState:
;
		GOTO	$+1
		MOVLW	D'27'
		MOVWF	DelayTemp
		DECFSZ	DelayTemp,f
		GOTO	$-1		; 3

			BTFSS	Flag,_ButtonStatus
			GOTO	WaitForButtonReleaseState01
; button pressed - do nothing
			NOP
			GOTO	Ret00R
WaitForButtonReleaseState01:
; button released
			MOVLW	_WaitForButtonPressState
			MOVWF	State

			GOTO	BranchRoutineRet
;--------------------------------------------------------------------
WaitForButtonPressState:
;
		GOTO	$+1
		MOVLW	D'24'
		MOVWF	DelayTemp
		DECFSZ	DelayTemp,f
		GOTO	$-1		; 3

			BTFSC	Flag,_ButtonStatus
			GOTO	WaitForButtonPressState01
; button released - do nothing
			GOTO	Ret06R
WaitForButtonPressState01:
; button pressed
; flash LED during 50ms to confirm button press
			MOVLW	D'1'	; 1*50ms=50ms LED on time
			MOVWF	LED_Counter

			BCF	Flag,_ActiveInterval

			MOVLW	_PressedTimeCountState
			MOVWF	State
; initialize variables
			CLRF	PressedTimeCounter
			CLRF	LoopCounter

			GOTO	BranchRoutineRet
;--------------------------------------------------------------------
_OneSecond		EQU	D'20'	; 1000ms/50ms=20
_MaxPressedTime		EQU	D'62'+1	; in seconds
_OneMinute		EQU	D'60'	; in seconds
; Timing: 34
PressedTimeCountState:
;
		GOTO	$+1
		MOVLW	D'16'
		MOVWF	DelayTemp
		DECFSZ	DelayTemp,f
		GOTO	$-1		; 3
			BTFSC	Flag,_ButtonStatus
			GOTO	PressedTimeCountState01
; button released
; check results
			MOVLW	D'2'		; if less than 2 seconds
			SUBWF	PressedTimeCounter,w
			BTFSC	STATUS,C
			GOTO	PressedTimeCountState00
; underflow
			MOVLW	_WaitForButtonReleaseState
			MOVWF	State
			GOTO	Ret20R
PressedTimeCountState00:
			BCF	Flag,_OutSignalType	; 

			RRF	PressedTimeCounter,w
			ANDLW	0x7F
			MOVWF	Period
			MOVLW	D'3'		; *
			SUBWF	Period,w			
			BTFSS	STATUS,C
			BSF	Flag,_OutSignalType	; 
		
; set variables
			MOVLW	D'1'
			MOVWF	ActiveTimeCounter
			MOVWF	TimeCounter
		MOVWF	TimeCounterM
			DECF	Period,w
			MOVWF	PassiveTimeCounter
			BSF	Flag,_ActiveInterval
		BSF	Flag,_ActiveIntervalM
			CLRF	LoopCounter
		CLRF	LoopCounterM
			BSF	Flag,_OutControl	; enable output
; if changed to Active interval then Flash LED
			MOVLW	D'10'	; 10*50ms=500ms LED on time
;			BTFSC	Flag,_ActiveInterval
			MOVWF	LED_Counter
; change state
			MOVLW	_SignalGenState
			MOVWF	State
			GOTO	BranchRoutineRet
PressedTimeCountState01:
; button pressed
			INCF	LoopCounter,f
			MOVLW	_OneSecond
			SUBWF	LoopCounter,w
			BTFSS	STATUS,Z
			GOTO	PressedTimeCountState02
; one second elapsed
			CLRF	LoopCounter
			INCF	PressedTimeCounter,f
			MOVLW	_MaxPressedTime
			SUBWF	PressedTimeCounter,w
			BTFSS	STATUS,C
			GOTO	PressedTimeCountState03
; overflow
		MOVLW	D'20'	; 20*50ms=1000ms LED on time
		MOVWF	LED_Counter
			MOVLW	_WaitForButtonReleaseState
			MOVWF	State
			GOTO	BranchRoutineRet	;
PressedTimeCountState03:
		MOVLW	1<<_ActiveInterval
		XORWF	Flag,f
; flash LED after every 2 seconds
		MOVLW	D'4'	; 4*50ms=200ms LED on time
		BTFSS	Flag,_ActiveInterval
		MOVWF	LED_Counter
		GOTO	Ret08R
PressedTimeCountState02:
			NOP
			GOTO	Ret18R
;--------------------------------------------------------------------
; Timing: 44
SignalGenState:
;
		MOVLW	D'12'
		MOVWF	DelayTemp
		DECFSZ	DelayTemp,f
		GOTO	$-1		; 3
; check button
			BTFSS	Flag,_ButtonStatus
			GOTO	SignalGenState01
; button pressed - halt process
; flash LED during 50ms to confirm button press
			MOVLW	D'1'	; 1*50ms=50ms LED on time
			MOVWF	LED_Counter
;
			BCF	Flag,_OutControl
; change state
			MOVLW	_WaitForButtonReleaseState
			MOVWF	State
			NOP
			GOTO	Ret30R
SignalGenState01:
; check signal type flag
			BTFSS	Flag,_OutSignalType	; 
			GOTO	SignalGenState02
; out is always on in this mode
			BSF	Flag,_OutControl
; flash LED every second in this mode
			INCF	LoopCounter,f
			MOVLW	_OneSecond
			SUBWF	LoopCounter,w
			BTFSS	STATUS,Z
			GOTO	Ret28R
; one second elapsed
			CLRF	LoopCounter
			MOVLW	D'10'	; 10*50ms=500ms LED on time
			MOVWF	LED_Counter
			GOTO	Ret24R
SignalGenState02:
			INCF	LoopCounter,f
			MOVLW	_OneSecond
			SUBWF	LoopCounter,w
			BTFSS	STATUS,Z
			GOTO	Ret28R
; one second elapsed
			CLRF	LoopCounter
; implement minutes counter here
			INCF	LoopCounterM,f
			MOVLW	_OneMinute
			SUBWF	LoopCounterM,w
			BTFSS	STATUS,Z
			GOTO	SignalGenState02a
; one Minute elapsed
			CLRF	LoopCounterM
			DECFSZ	TimeCounterM,f
			GOTO	SignalGenState02b
; reload TimeCounter
; check if Active interval completed
			MOVF	ActiveTimeCounter,w
			BTFSC	Flag,_ActiveIntervalM
			MOVF	PassiveTimeCounter,w
			MOVWF	TimeCounterM
;
; update output depending on current timing
			BCF	Flag,_OutControl
			BTFSS	Flag,_ActiveIntervalM
			BSF	Flag,_OutControl
; change between active/passive intervals
			MOVLW	1<<_ActiveIntervalM
			XORWF	Flag,f

SignalGenState03M:
			DECFSZ	TimeCounter,f
			GOTO	Ret08R
; reload TimeCounter
; check if Active interval completed
			MOVF	ActiveTimeCounter,w
			BTFSC	Flag,_ActiveInterval
			MOVF	PassiveTimeCounter,w
			MOVWF	TimeCounter
;
; change between active/passive intervals
			MOVLW	1<<_ActiveInterval
			XORWF	Flag,f

; if changed to Active interval then Flash LED
			MOVLW	D'10'	; 10*50ms=500ms LED on time
			BTFSC	Flag,_ActiveInterval
			MOVWF	LED_Counter
			GOTO	BranchRoutineRet
SignalGenState02a:
			NOP
			GOTO	$+1
SignalGenState02b:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	SignalGenState03M
Ret30R:
			GOTO	$+1
Ret28R:
			GOTO	$+1
			GOTO	$+1
Ret24R:
			GOTO	$+1
			GOTO	$+1
Ret20R:
			GOTO	$+1
Ret18R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
Ret08R:
			GOTO	$+1
Ret06R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
Ret00R:
			GOTO	BranchRoutineRet

;--------------------------------------------------------------------
PowerOnInit:
#if !PIC16F628
			MOVLW	(1<<NOT_GPPU)|(1<<NOT_GPWU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			OPTION
			MOVLW	_TRIS1
			TRIS	GPIO
#else
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA		; Set data direction for Port_A
			MOVLW	_Init_B1
			MOVWF	PORTB		; Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0
			CLRF	RAMportB

			MOVLW	0x00		; disable all interrupts
			MOVWF	INTCON
#endif
; initialize variables
#if PIC16F628
			CLRF	RAMportB
			CLRF	PORTB
			CLRF	PORTA
#else
			CLRF	RAM_GPIO
			CLRF	GPIO
#endif

#if 1
			BCF	Flag,_FuncResult
			BCF	Flag,_OutControl
			BCF	Flag,_OutSignalType
#else
			CLRF	Flag
#endif

; set initial values
;			CLRF	LED_Counter

			CLRF	RT_AdjustCounter

			CLRF	FuncValueL
			CLRF	FuncValueH

			MOVLW	_WaitForButtonReleaseState
			MOVWF	State
			GOTO	Init

;--------------------------------------------------------------------
#if !PIC16F628
		ORG	0x1FF	; 
;	movlw	0x80
;		GOTO	PowerUp
; this address contains calibration value
; it should never be overwritten
#endif

		END

