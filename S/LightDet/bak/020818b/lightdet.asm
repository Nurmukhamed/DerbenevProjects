; Date: 17-Aug-2002 Rev. A
;
;----- Day/Night light detector -----

; F=32KHz
; 1 command=.125 ms

TRUE	equ	1
FALSE	equ	0

; PIC 12C508A (fully functional version) or 16F84 (test version)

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
			RETLW	'L'
			RETLW	'I'
			RETLW	'G'
			RETLW	'H'
			RETLW	'T'
			RETLW	' '
			RETLW	'D'
			RETLW	'e'
			RETLW	't'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	' '
#else

			ORG	0005h
#endif
;--------------------------------------------------------------------
Init:
; startup sequence
			CALL	Delay1s
			CALL	EnableOut
			CALL	Delay1s
			CALL	DisableOut

;--------------------------------------------------------------------
; 100ms this cycle (800 commands @ 32768Hz OSC)
MainProcess:
			CLRWDT				; 1
			CALL	SensorCheck		; 7
			BCF	Flag,_SensorStatus	; 1
			BTFSS	STATUS,Z		; 1
			BSF	Flag,_SensorStatus	; 1

			CALL	FuncCheck		; 30
#if 0
		BTFSS	Flag,_FuncResult	; 1
		CALL	DisableOut		; 7/1
		BTFSC	Flag,_FuncResult	; 1
		CALL	EnableOut		; 1/7
#endif
			CALL	TimingRoutine		; 63

			BTFSS	Flag,_OutControl	; 1
			CALL	DisableOut		; 7
			BTFSC	Flag,_OutControl	; 1
			CALL	EnableOut		; 7

			CALL	Delay684
			GOTO	MainProcess		; 2

;--------------------------------------------------------------------
Delay684:
			MOVLW	D'67'
			MOVWF	DelayVal01
Delay01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal01,f
			GOTO	Delay01
			NOP

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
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
_WaitDarkState		EQU	0x01
_ProcessDarkState	EQU	0x02
_WaitLightState		EQU	0x03
;--------------------------------------------------------------------
TimingRoutine:
			MOVLW	_InitState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	InitState
			MOVLW	_WaitDarkState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	WaitDarkState
			MOVLW	_ProcessDarkState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	ProcessDarkState
			MOVLW	_WaitLightState
			SUBWF	State,w
			BTFSC	STATUS,Z
			GOTO	WaitLightState
			GOTO	CriticalError
TimingRoutineRet:
			RETLW	0x00
;--------------------------------------------------------------------
InitState:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;
; turn off the output
			BCF	Flag,_OutControl
; change state
			MOVLW	_WaitDarkState
			MOVWF	State
			GOTO	TimingRoutineRet
;--------------------------------------------------------------------
WaitDarkState:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;
; check light sensor
			BTFSC	Flag,_FuncResult	;_SensorStatus
			GOTO	WaitDarkState01
; darkness detected
; turn on the output
			BSF	Flag,_OutControl
			CALL	ClearElapsedTime	; 7
			CALL	SetActiveTimeout	; 10
; change state
			MOVLW	_ProcessDarkState
			MOVWF	State
			GOTO	WaitDarkStateRet
WaitDarkState01:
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
			GOTO	WaitDarkStateRet
WaitDarkStateRet:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	TimingRoutineRet
;--------------------------------------------------------------------
ProcessDarkState:
			GOTO	$+1
			GOTO	$+1
;
; check light sensor
			BTFSS	Flag,_FuncResult	;_SensorStatus
			GOTO	ProcessDarkState01
; light detected
			GOTO	ProcessDarkState02
ProcessDarkState01:
			CALL	IncElapsedTime		; 9
			CALL	TimeoutCheck		; 25
			BTFSS	STATUS,Z		; 1
			GOTO	ProcessDarkStateRet
; if timeout
ProcessDarkState02a:
; turn off the output
			BCF	Flag,_OutControl
; change state
			MOVLW	_WaitLightState
			MOVWF	State
			GOTO	ProcessDarkStateRet
; if timeout
ProcessDarkState02:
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
			GOTO	ProcessDarkState02a
ProcessDarkStateRet:
			GOTO	TimingRoutineRet
;--------------------------------------------------------------------
WaitLightState:
; check light sensor
			BTFSS	Flag,_FuncResult	;_SensorStatus
			GOTO	WaitLightState01
; light detected
; turn off the output
			BCF	Flag,_OutControl
; change state
			MOVLW	_WaitDarkState
			MOVWF	State
			GOTO	WaitLightStateRet
WaitLightState01:
			GOTO	$+1
			GOTO	WaitLightStateRet
WaitLightStateRet:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1	;
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1	;
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1	;
			GOTO	$+1
			GOTO	TimingRoutineRet

;--------------------------------------------------------------------
CriticalError:
	CALL	Delay684
	CALL	EnableOut
	CALL	Delay684
	CALL	DisableOut
	GOTO	CriticalError
			GOTO	PowerOnInit

;--------------------------------------------------------------------
; zero flag is set if dark
; timing: 7 (incl. CALL)
SensorCheck:
			ANDLW	0x00
#if PIC16F628
			BTFSS	PORTB,_LightSensor
#else
			BTFSS	GPIO,_LightSensor
#endif
			ADDLW	0x01
			
			RETLW	0x00
;--------------------------------------------------------------------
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

; set initial value to half of the range
			MOVLW	HIGH (_MaxFuncValue/2)
			MOVWF	FuncValueH
			MOVLW	LOW (_MaxFuncValue/2)
			MOVWF	FuncValueL
			MOVLW	_InitState
			MOVWF	State
			GOTO	Init

#if 1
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
#endif

;--------------------------------------------------------------------
#if !PIC16F628
		ORG	0x1FF	; 
	movlw	0x88
;		GOTO	PowerUp
; this address contains calibration value
; it should never be overwritten
#endif

		END

