; Date: 09-Oct-2002 Rev. A
;
;----- Customized timer -----


; PIC 12C508A (production version) or 16F628 (test version)

#define CLOCK	D'455000'
; 1 command=8.(791208) mks

#define 	PIC16F628	0
#define		DEBUG		0


			TITLE	"Project"

#if PIC16F628
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_ON & _LVP_OFF
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_OFF & _XT_OSC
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
			RETLW	'2'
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

; set initial state
			MOVLW	_WaitForButtonPressState
			BTFSS	Flag1,_WakeUp
			MOVLW	_WaitForButtonReleaseState
			MOVWF	State

; startup LED flash
			MOVLW	D'1'
			BTFSS	Flag1,_WakeUp
			MOVLW	D'20'	; 20*50ms=1000ms LED on time
			MOVWF	LED_Counter
;--------------------------------------------------------------------
; 50ms = (5687.50 commands @ 455000Hz OSC)
; this cycle is 5687/5688 commands.
; (5687+5688)*10 commands = 1000 ms exactly
MainProcess:
; timing correction (0/1 clocks) adjusts to +1 during 2 cycles
			INCF	RT_AdjustCounter,f
			MOVLW	D'2'
			SUBWF	RT_AdjustCounter,w
			BTFSC	STATUS,Z
			CLRF	RT_AdjustCounter

			MOVLW	D'1'	;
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
; _ButtonStatus=1 if button pressed

			CALL	BranchRoutine		; 100

; update output according to OutControl
			BTFSS	Flag,_OutControl	; 1
			CALL	DisableOut		; 7/1
			BTFSC	Flag,_OutControl	; 1
			CALL	EnableOut		; 1/7

#if !DEBUG
			CALL	Delay5501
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
; This should never happen
CriticalError:
			CALL	DisableOut
			CALL	Delay5501
			CALL	LED_On
			CALL	Delay5501
			CALL	LED_Off
			GOTO	CriticalError

;--------------------------------------------------------------------
; 211*26+15=5501
Delay5501:
			MOVLW	D'211'
			MOVWF	DelayVal01
Delay01:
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
			NOP
			DECFSZ	DelayVal01,f
			GOTO	Delay01		; *26
			NOP
			GOTO	$+1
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
; Timing: 11 (Incl. CALL)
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
_WaitForButtonReleaseState	EQU	0x00
_WaitForButtonPressState	EQU	0x01
_PressedTimeCountState		EQU	0x02
_PauseState			EQU	0x03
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
			MOVLW	_PauseState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	PauseState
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
#if PIC16F628
; do nothing
			GOTO	Ret06R
#else
		DECF	CounterBeforeSleep,f
		BTFSS	STATUS,Z
		GOTO	WaitForButtonPressState00
; Enter sleep state here (we've waited for a while for the button to be pressed)
		MOVLW	_CounterBeforeSleep
		MOVWF	CounterBeforeSleep
; enter sleeping state
		MOVF	GPIO,w
		SLEEP
; small delay after wake-up
		MOVLW	D'255'
		MOVWF	DelayTemp
		DECFSZ	DelayTemp,f
		GOTO	$-1		; 3
WaitForButtonPressState00:
			GOTO	Ret02R	;Ret06R
#endif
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
_MaxPressedTime		EQU	D'102'+1	; in seconds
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
;;			BCF	Flag,_OutSignalType	; 

			RRF	PressedTimeCounter,w
			ANDLW	0x7F
			MOVWF	Period
			MOVLW	D'4'+1		; *
			SUBWF	Period,w			
			BTFSS	STATUS,C
	GOTO	Gen_2KHz	; if Period < 5
;;			BSF	Flag,_OutSignalType	; 
		
; set variables
;;			MOVLW	D'1'
;;			MOVWF	ActiveTimeCounter
;;			MOVWF	TimeCounter

			MOVLW	D'4'
			SUBWF	Period,w
		MOVWF	TimeCounterM	; pause interval in minutes

		MOVF	Period,w
		MOVWF	PassiveTimeCounter
		MOVWF	TimeCounter
			BSF	Flag,_ActiveInterval
;;			BSF	Flag,_ActiveIntervalM
			CLRF	LoopCounter
			CLRF	LoopCounterM
;;			BSF	Flag,_OutControl	; enable output
; if changed to Active interval then Flash LED
			MOVLW	D'10'	; 10*50ms=500ms LED on time
			BTFSC	Flag,_ActiveInterval
			MOVWF	LED_Counter
; change state
			MOVLW	_PauseState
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
			MOVLW	D'10'	; 10*50ms=500ms LED on time
			BTFSS	Flag,_ActiveInterval
			MOVWF	LED_Counter
			GOTO	Ret08R
PressedTimeCountState02:
			NOP
			GOTO	Ret18R
;--------------------------------------------------------------------
; Timing: 44
PauseState:
;
			MOVLW	D'12'
			MOVWF	DelayTemp
			DECFSZ	DelayTemp,f
			GOTO	$-1		; 3
; check button
			BTFSS	Flag,_ButtonStatus
			GOTO	PauseState01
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
PauseState01:
	NOP
	GOTO	PauseState02
#if 0
; check signal type flag
			BTFSS	Flag,_OutSignalType	; 
			GOTO	PauseState02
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
#endif
PauseState02:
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
			GOTO	PauseState02a
; one Minute elapsed
			CLRF	LoopCounterM
			DECFSZ	TimeCounterM,f
			GOTO	PauseState02b
; finished pause interval
		GOTO	Gen_2KHz
#if 0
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
#endif
PauseState03M:
			DECFSZ	TimeCounter,f
			GOTO	Ret08R
; reload TimeCounter
; check if Active interval completed
;;			MOVF	ActiveTimeCounter,w
;;			BTFSC	Flag,_ActiveInterval
	goto	$+1
			MOVF	PassiveTimeCounter,w
			MOVWF	TimeCounter
;
; change between active/passive intervals
;;			MOVLW	1<<_ActiveInterval
;;			XORWF	Flag,f
	goto	$+1

; if changed to Active interval then Flash LED
			MOVLW	D'10'	; 10*50ms=500ms LED on time
			BTFSC	Flag,_ActiveInterval
			MOVWF	LED_Counter
			GOTO	BranchRoutineRet
PauseState02a:
			NOP
			GOTO	$+1
PauseState02b:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	PauseState03M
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
Ret02R:
			GOTO	$+1
Ret00R:
			GOTO	BranchRoutineRet

;--------------------------------------------------------------------
; 1*60*1000000/(57*8.791208)=119737 - for 1 minute
_NumberOfPeriods	EQU	D'119737'*4
_NumberOfPeriodsG	EQU	(_NumberOfPeriods/D'65536') & 0xFF
_NumberOfPeriodsH	EQU	(_NumberOfPeriods>>8) & 0xFF
_NumberOfPeriodsL	EQU	_NumberOfPeriods & 0xFF
; for LED
_Time1			EQU	D'1000' ; for 0.5 sec
_Time2			EQU	D'6985' ; for 3.5 sec
Gen_2KHz:
#if CLOCK!=D'455000'
	ERROR	"Unsupported clock value"
#endif
			MOVLW	_NumberOfPeriodsG
			MOVWF	CounterG
			MOVLW	_NumberOfPeriodsH
			MOVWF	CounterH
			MOVLW	_NumberOfPeriodsL
			MOVWF	CounterL
;
			MOVLW	HIGH	_Time1
			MOVWF	LED_CounterH
			MOVLW	LOW	_Time1
			MOVWF	LED_CounterL

			BCF	Flag1,_LED_Control1
Gen_2KHz01:
; generate 35.16mks pulse (4 commands)
#if PIC16F628
			BSF	RAMportB,_Freq
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_Freq
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			clrwdt	; nop
#if PIC16F628
			BCF	RAMportB,_Freq
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_Freq
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			DECF	CounterL,f
			MOVLW	0xFF
			SUBWF	CounterL,w
			BTFSS	STATUS,Z
			GOTO	Gen_2KHz02a
			DECF	CounterH,f
			MOVLW	0xFF
			SUBWF	CounterH,w
			BTFSS	STATUS,Z
			GOTO	Gen_2KHz02b
			DECF	CounterG,f
			MOVLW	0xFF
			SUBWF	CounterG,w
			BTFSS	STATUS,Z
			GOTO	Gen_2KHz02c
			GOTO	Gen_2KHz02end
Gen_2KHz02a:
			GOTO	$+1
			GOTO	$+1
			NOP
Gen_2KHz02b:
			NOP
			GOTO	$+1
			GOTO	$+1

Gen_2KHz02c:
; Flash LED
			DECF	LED_CounterL,f
			MOVLW	0xFF
			SUBWF	LED_CounterL,w
			BTFSS	STATUS,Z
			GOTO	Gen_2KHz03a
			DECF	LED_CounterH,f
			MOVLW	0xFF
			SUBWF	LED_CounterH,w
			BTFSS	STATUS,Z
			GOTO	Gen_2KHz03b
; update LED
			BTFSS	Flag1,_LED_Control1
			CALL	LED_Off			; 7/1
			BTFSC	Flag1,_LED_Control1
			CALL	LED_On			; 1/7
; reload counters
			MOVLW	HIGH	_Time1
			BTFSS	Flag1,_LED_Control1
			MOVLW	HIGH	_Time2
			MOVWF	LED_CounterH

			MOVLW	LOW	_Time1
			BTFSS	Flag1,_LED_Control1
			MOVLW	LOW	_Time2
			MOVWF	LED_CounterL

			MOVLW	(1<<_LED_Control1)
			XORWF	Flag1,f
			NOP

			GOTO	Gen_2KHz03c
Gen_2KHz03a:
			GOTO	$+1
			GOTO	$+1
			NOP
Gen_2KHz03b:
; check button
#if PIC16F628
			BTFSS	PORTB,_IN1
#else
			BTFSS	GPIO,_IN1
#endif
			GOTO	Gen_2KHz02stop	; if pressed

;			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	Gen_2KHz03c
Gen_2KHz03c:
			GOTO	Gen_2KHz01
Gen_2KHz02end:
;			RETLW	0x00
; generate 100ms discharge pulse
; 11375 commands @ 455000Hz resonator
#if PIC16F628
			BSF	RAMportB,_LED
			BSF	RAMportB,_OutSignal
			BCF	RAMportB,_Freq
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_LED
			BSF	RAM_GPIO,_OutSignal
			BCF	RAM_GPIO,_Freq
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			MOVLW	D'98'
			MOVWF	DelayVal01
Del100_01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Del100_02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	DelayVal02,f
			GOTO	Del100_02
			NOP

			NOP

			DECFSZ	DelayVal01,f
			GOTO	Del100_01
			NOP
			NOP
Gen_2KHz02stop:
; turn everything off
#if PIC16F628
			BCF	RAMportB,_LED
			BCF	RAMportB,_OutSignal
			BCF	RAMportB,_Freq
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BCF	RAM_GPIO,_LED
			BCF	RAM_GPIO,_OutSignal
			BCF	RAM_GPIO,_Freq
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			BCF	Flag1,_WakeUp
			GOTO	PowerOnInit
;--------------------------------------------------------------------
PowerOnInit:
#if !PIC16F628
			BCF	Flag1,_WakeUp
; check if it's wake-up event
			MOVLW	(1<<GPWUF)|(1<<NOT_TO)|(1<<NOT_PD)
			ANDWF	STATUS,W
			MOVWF	temp
			MOVLW	(1<<NOT_TO)|(1<<NOT_PD)
			SUBWF	temp,w
			BTFSS	STATUS,Z
			BSF	Flag1,_WakeUp
#else
			BCF	Flag1,_WakeUp
#endif

#if !PIC16F628
;			MOVLW	(1<<NOT_GPPU)|(1<<NOT_GPWU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
; enable wake-up on pin change
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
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

#if !PIC16F628
			MOVLW	_CounterBeforeSleep
			MOVWF	CounterBeforeSleep
#endif
			GOTO	Init

;--------------------------------------------------------------------
#if !PIC16F628
;		ORG	0x1FF	; 
;	movlw	0x80
;		GOTO	PowerUp
; this address contains calibration value
; it should never be overwritten
#endif

		END

