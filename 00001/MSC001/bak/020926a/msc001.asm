; Date: 29-Sep-2002 Rev. A
;
;----- Customized timer -----

; F=32KHz
; 1 command=.125 ms

TRUE	equ	1
FALSE	equ	0

; PIC 12C508A (production version) or 16F628 (test version)

#define CLOCK	D'32768'

#define 	PIC16F628	1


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
			CALL	Delay1s
			CALL	EnableOut
			CALL	Delay1s
			CALL	DisableOut
#endif
;--------------------------------------------------------------------
; 100ms this cycle (800 commands @ 32768Hz OSC)
MainProcess:
			CLRWDT				; 1
; check sensors
			CALL	Sensor1_Check		; 7
			BCF	Flag,_Sensor1_Status	; 1
			BTFSS	STATUS,Z		; 1
			BSF	Flag,_Sensor1_Status	; 1

			CALL	Sensor2_Check		; 7
			BCF	Flag,_Sensor2_Status	; 1
			BTFSS	STATUS,Z		; 1
			BSF	Flag,_Sensor2_Status	; 1


			CALL	TimingRoutine		; 77

; update _OutControl according to timer
			BTFSS	Flag,_FuncResult	; 1
			BCF	Flag,_OutControl	; 7/1
			BTFSC	Flag,_FuncResult	; 1
			BSF	Flag,_OutControl	; 1/7
; check MODE 
			BTFSS	Flag,_Sensor2_Status	; 1
			BSF	Flag,_OutControl
; if STOP then disable output
			BTFSC	Flag,_Sensor1_Status	; 1
			BCF	Flag,_OutControl

			BTFSS	Flag,_OutControl	; 1
			CALL	DisableOut		; 7/1
			BTFSC	Flag,_OutControl	; 1/7
			CALL	EnableOut		; 7

			CALL	LED_Off			; 7

			CALL	Delay653

; flash the LED
			CALL	LED_Func		; 14
			BTFSC	Flag,_LED_Control	; 1
			CALL	LED_On			; 7/1
			BTFSS	Flag,_LED_Control	; 1
			CALL	LED_Off			; 1/7

			GOTO	MainProcess		; 2

;--------------------------------------------------------------------
Delay641:

Delay653:
			MOVLW	D'64'
			MOVWF	DelayVal01
Delay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP	;CLRWDT
			DECFSZ	DelayVal01,f
			GOTO	Delay01		; *10
			NOP

			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETLW	0x00

;--------------------------------------------------------------------
_MaxLED_CounterValue	EQU	D'10'
; Timing: 14 (Incl. CALL)
LED_Func:
			INCF	LED_Counter,f
			MOVLW	_MaxLED_CounterValue
			SUBWF	LED_Counter,w
			BTFSS	STATUS,Z
			GOTO	LED_FuncOff
; LED_FuncOn:
			CLRF	LED_Counter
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
_InitState		EQU	0x00
_OnState		EQU	0x01
_OffState		EQU	0x02
;--------------------------------------------------------------------
; Out: Flag,_FuncResult
TimingRoutine:
			MOVLW	_InitState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	InitState
			MOVLW	_OnState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	OnState
			MOVLW	_OffState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	OffState
			GOTO	CriticalError
TimingRoutineRet:
			RETLW	0x00
;--------------------------------------------------------------------
InitState:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
; set result
			BSF	Flag,_FuncResult

			CALL	ClearElapsedTime	; 7
			CALL	SetActiveTimeout	; 10
; change state
			MOVLW	_OnState
			MOVWF	State

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP

			GOTO	OnStateRet01
;--------------------------------------------------------------------
OnState:
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	OnStateRet01
; if timeout
; clear result
			BCF	Flag,_FuncResult

			CALL	ClearElapsedTime	; 7
			CALL	SetPassiveTimeout	; 10
; change state
			MOVLW	_OffState
			MOVWF	State
			GOTO	OnStateRet
OnStateRet01:
			NOP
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
OnStateRet:
			GOTO	$+1
			GOTO	$+1
			GOTO	TimingRoutineRet

;--------------------------------------------------------------------
OffState:
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	OffStateRet01
; if timeout
; set result
			BSF	Flag,_FuncResult

			CALL	ClearElapsedTime	; 7
			CALL	SetActiveTimeout	; 10
; change state
			MOVLW	_OnState
			MOVWF	State
			GOTO	OffStateRet
OffStateRet01:
			NOP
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
OffStateRet:
			GOTO	TimingRoutineRet

;--------------------------------------------------------------------
CriticalError:
	CALL	DisableOut
	CALL	Delay641
	CALL	LED_On
	CALL	Delay641
	CALL	LED_Off
	GOTO	CriticalError
			GOTO	PowerOnInit

;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
Sensor1_Check:
			ANDLW	0x00
#if PIC16F628
			BTFSC	PORTB,_IN1
#else
			BTFSC	GPIO,_IN1
#endif
			IORLW	0x01
			
			RETLW	0x00

;--------------------------------------------------------------------
; timing: 7 (incl. CALL)
Sensor2_Check:
			ANDLW	0x00
#if PIC16F628
			BTFSC	PORTB,_IN2
#else
			BTFSC	GPIO,_IN2
#endif
			IORLW	0x01
			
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
SetActiveTimeout:
			MOVLW	_ActiveTimeIntervalG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ActiveTimeInterval
			MOVWF	TimeoutH
			MOVLW	LOW	_ActiveTimeInterval
			MOVWF	TimeoutL
			RETLW	0x00
;--------------------------------------------------------------------
SetPassiveTimeout:
			MOVLW	_PassiveTimeIntervalG
			MOVWF	TimeoutG
			MOVLW	HIGH	_PassiveTimeInterval
			MOVWF	TimeoutH
			MOVLW	LOW	_PassiveTimeInterval
			MOVWF	TimeoutL
			RETLW	0x00
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETLW	0x00

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETLW	0x00
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETLW	0x00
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
			RETLW	0x00			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETLW	0x01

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
			BCF	Flag,_FuncResult
			BCF	Flag,_OutControl

			CLRF	LED_Counter

; set initial value to half of the range
			MOVLW	_InitState
			MOVWF	State
			GOTO	Init

;--------------------------------------------------------------------
#if !PIC16F628
		ORG	0x1FF	; 
	movlw	0x80
;		GOTO	PowerUp
; this address contains calibration value
; it should never be overwritten
#endif

		END

