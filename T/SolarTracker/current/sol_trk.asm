; Date: 2013-0223a
;------- Project 'Sample PIC16F1827' -------
; Status: 

#define CLOCK	D'4000000' ;
#define	PIC16F1827	1
#define DEBUG	0

#define _ADC_Hysteresis	6

			TITLE	"PROJECT"
			LIST	P=16f1827      ; list directive to define processor
#include	<p16f1827.inc> ; processor specific variable definitions

;    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_ON & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
;    __CONFIG _CONFIG2, _WRT_OFF & _PLLEN_OFF & _STVREN_OFF & _BORV_19 & _LVP_OFF

    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_OFF & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
    __CONFIG _CONFIG2, _WRT_OFF & _PLLEN_OFF & _STVREN_OFF & _BORV_19 & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

#include	"actled16.asm"
#include	"rs232sw.asm"
#include	"adc1827.asm"
#include	"timeout.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
;			CALL	PoweronLED_Flash
			CALL	ProcessActLED_Init
			CALL	InitSerial
			CALL	ADC_Init

			CALL	MainProcessInit

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
;			CALL	ProcessActLED
			CALL	ADC_Process

			BTFSS	Flags,_ADC_ResultUpdated
			GOTO	MainCycle01

			BCF	Flags,_ADC_ResultUpdated


			CALL	MainProcess

;			CALL	MotorControl
#if 1
; show debug information on serial terminal
			MOVLW	CR
			CALL	T_SendChar

			MOVF	ADC_ResultH1,w
			CALL	DisplayHexValue
			MOVF	ADC_ResultL1,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVF	ADC_ResultH0,w
			CALL	DisplayHexValue
			MOVF	ADC_ResultL0,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVF	ADC_DeltaH,w
			CALL	DisplayHexValue
			MOVF	ADC_DeltaL,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVF	Direction,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVLW	'>'
			CALL	T_SendChar
			MOVF	MainProcessState,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
#endif

MainCycle01:
			GOTO	MainCycle

;--------------------------------------------------------------------
MainProcess:
			MOVLW	_NumberOfMainProcessStates
			SUBWF	MainProcessState,w			; W:=State-nn
			BTFSC	STATUS,C
			BRA	MainProcessBranchError		; C=0 if (-)
			MOVF	MainProcessState,w
;			MOVWF	Offset
			BRW
MP_Branch_Table1:
_MainProcessInit	EQU	($-MP_Branch_Table1)
			GOTO	MainProcessInit
_DarknessState		EQU	($-MP_Branch_Table1)
			GOTO	DarknessState
_WaitState		EQU	($-MP_Branch_Table1)
			GOTO	WaitState
_ControlState		EQU	($-MP_Branch_Table1)
			GOTO	ControlState
_MoveLeftState		EQU	($-MP_Branch_Table1)
			GOTO	MoveLeftState
_MoveRightState		EQU	($-MP_Branch_Table1)
			GOTO	MoveRightState
_ForcedMoveRightState	EQU	($-MP_Branch_Table1)
			GOTO	ForcedMoveRightState
_ForcedMoveRightW_State	EQU	($-MP_Branch_Table1)
			GOTO	ForcedMoveRightW_State
_StoppedLeftState	EQU	($-MP_Branch_Table1)
			GOTO	StoppedLeftState
_StoppedRightState	EQU	($-MP_Branch_Table1)
			GOTO	StoppedRightState
MP_BranchTable1_End	EQU	$
_NumberOfMainProcessStates	EQU	MP_BranchTable1_End-MP_Branch_Table1
MainProcessBranchError:		           ; System error
			MOVLW	_MP_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
SetMainProcessState:
			MOVWF	MainProcessState
			RETURN

;--------------------------------------------------------------------
MainProcessInit:
			CALL	MotorStop
			CALL	SetActLED_Darkness

			MOVLW	_DarknessState
			CALL	SetMainProcessState
			RETURN
;--------------------------------------------------------------------
DarknessState:
			CALL	CheckDarkness
			BNZ	DarknessState01
; darkness detected, wait here
			BRA	DarknessStateRet
DarknessState01:
;			CALL	SetActLED_Stopped	; for testing
			CALL	WaitStateInit		; change state
			BRA	DarknessStateRet
DarknessStateRet:
			RETURN

;--------------------------------------------------------------------
WaitStateInit:
			CALL	SetWaitTimeout
			CALL	ClearElapsedTime

			MOVLW	_WaitState
			CALL	SetMainProcessState
			RETURN

;--------------------------------------------------------------------
WaitState:
#if 1
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BNZ	WaitStateRet
; timeout detected
			MOVLW	_ControlState
			CALL	SetMainProcessState
WaitStateRet:
#else
			MOVLW	_ControlState
			CALL	SetMainProcessState
#endif
			RETURN

;--------------------------------------------------------------------
ControlState:
			CALL	CheckDarkness
			BNZ	ControlState01
; darkness detected, change state
			MOVLW	_DarknessState
			CALL	SetMainProcessState
			BRA	ControlStateRet
ControlState01:
			CALL	CalculateDirection
; out: Direction: {_DirectionStop, _DirectionLeft, _DirectionRight}
			MOVLW	_DirectionLeft
			SUBWF	Direction,w
			BNZ	ControlState02
; move left
			MOVLW	_MoveLeftState
			CALL	SetMainProcessState
			CALL	MotorOnLeft

			BRA	ControlStateRet
ControlState02:
			CALL	CalculateDirection
; out: Direction: {_DirectionStop, _DirectionnLeft, _DirectionRight}
			MOVLW	_DirectionRight
			SUBWF	Direction,w
			BNZ	ControlState03
; move left
			MOVLW	_MoveRightState
			CALL	SetMainProcessState
			CALL	MotorOnRight

			BRA	ControlStateRet
ControlState03:

			BRA	ControlStateRet
ControlStateRet:
			RETURN

;--------------------------------------------------------------------
MoveLeftState:
			CALL	CheckLockLeft
			BNZ	MoveLeftState01
; border detected
			CALL	MotorStop
			CALL	MotorOnRight
			CALL	SetMR_Timeout
			CALL	ClearElapsedTime
			MOVLW	_ForcedMoveRightW_State	; _StoppedLeftState
			CALL	SetMainProcessState

			BRA	MoveLeftStateRet
MoveLeftState01:
			CALL	CalculateDirection
; out: Direction: {_DirectionStop, _DirectionLeft, _DirectionRight}
			MOVLW	_DirectionStop
			SUBWF	Direction,w
			BNZ	MoveLeftState02

			CALL	MotorStop
			CALL	WaitStateInit
			BRA	MoveLeftStateRet
MoveLeftState02:
			MOVLW	_DirectionRight
			SUBWF	Direction,w
			BNZ	MoveLeftState03

			CALL	MotorStop
			CALL	WaitStateInit
			BRA	MoveLeftStateRet
MoveLeftState03:
MoveLeftStateRet:
			RETURN

;--------------------------------------------------------------------
MoveRightState:
			CALL	CheckLockRight
			BNZ	MoveRightState01
; border detected
			CALL	MotorStop
			MOVLW	_StoppedRightState
			CALL	SetMainProcessState

			BRA	MoveRightStateRet
MoveRightState01:
			CALL	CalculateDirection
; out: Direction: {_DirectionStop, _DirectionnLeft, _DirectionRight}
			MOVLW	_DirectionStop
			SUBWF	Direction,w
			BNZ	MoveRightState02

			CALL	MotorStop
			CALL	WaitStateInit
			BRA	MoveRightStateRet
MoveRightState02:
			MOVLW	_DirectionLeft
			SUBWF	Direction,w
			BNZ	MoveRightState03

			CALL	MotorStop
			CALL	WaitStateInit
			BRA	MoveRightStateRet
MoveRightState03:
MoveRightStateRet:
			RETURN
;--------------------------------------------------------------------
ForcedMoveRightW_State:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BNZ	ForcedMoveRightStateW_01
; timeout detected
			CALL	MotorStop
			MOVLW	_ForcedMoveRightState
			CALL	SetMainProcessState
			GOTO	ForcedMoveRightStateW_Ret
ForcedMoveRightStateW_01:
			CALL	CheckLockRight
			BNZ	ForcedMoveRightStateW_Ret
; border detected
			CALL	MotorStop
			MOVLW	_ForcedMoveRightState
			CALL	SetMainProcessState
ForcedMoveRightStateW_Ret:
			RETURN
;--------------------------------------------------------------------
ForcedMoveRightState:
			CALL	CheckLockRight
			BNZ	ForcedMoveRightState01
; border detected
			CALL	MotorStop
			MOVLW	_DarknessState
			CALL	SetMainProcessState

			BRA	ForcedMoveRightStateRet
ForcedMoveRightState01:
			CALL	CheckDarkness
			BZ	ForcedMoveRightState02
; darkness NOT detected
			CALL	MotorStop
			MOVLW	_WaitState
			CALL	SetMainProcessState
			BRA	ForcedMoveRightStateRet
ForcedMoveRightState02:

ForcedMoveRightStateRet:
			RETURN
;--------------------------------------------------------------------
StoppedLeftState:
			CALL	CheckLockLeft
			BZ	StoppedLeftState01
; border not detected
			CALL	MotorOnLeft
			MOVLW	_MoveLeftState
			CALL	SetMainProcessState

			BRA	StoppedLeftStateRet
StoppedLeftState01:
			CALL	CalculateDirection
; out: Direction: {_DirectionStop, _DirectionnLeft, _DirectionRight}
			MOVLW	_DirectionRight
			SUBWF	Direction,w
			BNZ	StoppedLeftState02
			CALL	MotorOnRight
			MOVLW	_MoveRightState
			CALL	SetMainProcessState
			BRA	StoppedLeftStateRet
StoppedLeftState02:
			CALL	CheckDarkness
			BNZ	StoppedLeftState03
; darkness detected
			CALL	MotorStop
			CALL	MotorOnRight
			CALL	SetMR_Timeout
			CALL	ClearElapsedTime
			MOVLW	_ForcedMoveRightW_State	; _ForcedMoveRightState
			CALL	SetMainProcessState
			BRA	StoppedLeftStateRet
StoppedLeftState03:
StoppedLeftStateRet:
			RETURN
;--------------------------------------------------------------------
StoppedRightState:
			CALL	CheckLockRight
			BZ	StoppedRightState01
; border not detected
			CALL	MotorOnRight
			MOVLW	_MoveRightState
			CALL	SetMainProcessState

			BRA	StoppedRightStateRet
StoppedRightState01:
			CALL	CalculateDirection
; out: Direction: {_DirectionStop, _DirectionnLeft, _DirectionRight}
			MOVLW	_DirectionLeft
			SUBWF	Direction,w
			BNZ	StoppedRightState02
			CALL	MotorOnLeft
			MOVLW	_MoveLeftState
			CALL	SetMainProcessState
			BRA	StoppedRightStateRet
StoppedRightState02:
StoppedRightStateRet:
			RETURN

;--------------------------------------------------------------------
CriticalErrorReboot:
			RESET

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
MotorStop:
			BCF	LATB,_PB_S0
			BCF	LATB,_PB_PWM
			RETURN
;--------------------------------------------------------------------
MotorOnRight:
			BCF	LATB,_PB_S0
			BSF	LATB,_PB_PWM
			RETURN
;--------------------------------------------------------------------
MotorOnLeft:
			BSF	LATB,_PB_S0
			BSF	LATB,_PB_PWM
			RETURN

;--------------------------------------------------------------------
; in: ADC_ResultH1, ADC_ResultL1; ADC_ResultH0, ADC_Result_L0
MotorControl:
			CALL	CheckDarkness
			BNZ	MC_01
			MOVLW	_DirectionStop
			MOVWF	Direction
			BRA	MC_04
MC_01:
; Calculate Delta
			MOVF	ADC_ResultL0,w
			SUBWF	ADC_ResultL1,w
			MOVWF	ADC_DeltaL
			MOVF	ADC_ResultH0,w
			SUBWFB	ADC_ResultH1,w
			MOVWF	ADC_DeltaH
; if (-) then make positive
			MOVLW	_DirectionRight
			BTFSS	ADC_DeltaH,7
			MOVLW	_DirectionLeft
			MOVWF	Direction
#if 1
			BTFSS	ADC_DeltaH,7
			BRA	MC_02
; make positive from negative
			DECF	ADC_DeltaL,f
			INCF	ADC_DeltaL,w
			BTFSC	STATUS,Z
			DECF	ADC_DeltaH,f
			MOVLW	0xFF
			XORWF	ADC_DeltaL,f
			XORWF	ADC_DeltaH,f
MC_02:
; check Hysteresis
			MOVF	ADC_DeltaH,f
			BNZ	MC_03A			; high byte
			MOVLW	_ADC_Hysteresis
			SUBWF	ADC_DeltaL,w
			MOVLW	_DirectionStop
			BTFSS	STATUS,C
			MOVWF	Direction
MC_03A:
#endif
; Motor Control
MC_04:
			MOVLW	_DirectionStop
			SUBWF	Direction,w
			BNZ	MotorControl04A
			CALL	MotorStop
			BRA	MotorControlRet
MotorControl04A:
			MOVLW	_DirectionLeft
			SUBWF	Direction,w
			BNZ	MotorControl04B
			CALL	CheckLockLeft
			BTFSS	STATUS,Z
			CALL	MotorOnLeft
			BRA	MotorControlRet
MotorControl04B:
			MOVLW	_DirectionRight
			SUBWF	Direction,w
			BNZ	MotorControl04C
			CALL	CheckLockRight
			BTFSS	STATUS,Z
			CALL	MotorOnRight
			BRA	MotorControlRet
MotorControl04C:
MotorControlRet:
#if 1
			CALL	CheckLockLeft
			BTFSC	STATUS,Z
			CALL	MotorStop
			CALL	CheckLockRight
			BTFSC	STATUS,Z
			CALL	MotorStop
#endif
			RETURN
;--------------------------------------------------------------------
; in: ADC_ResultH1, ADC_ResultL1; ADC_ResultH0, ADC_Result_L0
; out: Direction: {_DirectionStop, _DirectionLeft, _DirectionRight}
CalculateDirection:
			CALL	CheckDarkness
			BNZ	CD_01
			MOVLW	_DirectionStop
			MOVWF	Direction
			BRA	CD_04
CD_01:
; Calculate Delta
			MOVF	ADC_ResultL0,w
			SUBWF	ADC_ResultL1,w
			MOVWF	ADC_DeltaL
			MOVF	ADC_ResultH0,w
			SUBWFB	ADC_ResultH1,w
			MOVWF	ADC_DeltaH
; if (-) then make positive
			MOVLW	_DirectionRight
			BTFSS	ADC_DeltaH,7
			MOVLW	_DirectionLeft
			MOVWF	Direction
#if 1
			BTFSS	ADC_DeltaH,7
			BRA	CD_02
; make positive from negative
			DECF	ADC_DeltaL,f
			INCF	ADC_DeltaL,w
			BTFSC	STATUS,Z
			DECF	ADC_DeltaH,f
			MOVLW	0xFF
			XORWF	ADC_DeltaL,f
			XORWF	ADC_DeltaH,f
CD_02:
; check Hysteresis
			MOVF	ADC_DeltaH,f
			BNZ	CD_03A			; high byte
			MOVLW	_ADC_Hysteresis
			SUBWF	ADC_DeltaL,w
			MOVLW	_DirectionStop
			BTFSS	STATUS,C
			MOVWF	Direction
CD_03A:
#endif
CD_04:
			RETURN

;--------------------------------------------------------------------
; in: ADC_ResultH0, ADC_ResultL0,  ADC_ResultH1, ADC_ResultL1
CheckDarkness:
; check darkness
			MOVF	ADC_ResultH0,w
			SUBLW	HIGH _ThresholdIllumination
			BNZ     CD_01A			; high byte
			MOVF	ADC_ResultL0,w
			SUBLW	LOW _ThresholdIllumination
CD_01A:
			BTFSS	STATUS,C
			BRA	CheckDarknessRetNZ					; L>=Threshold

			MOVF	ADC_ResultH1,w
			SUBLW	HIGH _ThresholdIllumination
			BNZ     CD_01B			; high byte
			MOVF	ADC_ResultL1,w
			SUBLW	LOW _ThresholdIllumination
CD_01B:
			BTFSS	STATUS,C
			BRA	CheckDarknessRetNZ					; R>=Threshold
; R<threshold and L<threshold
			MOVLW	_DirectionStop
			MOVWF	Direction
			BSF	STATUS,Z
;
		MOVLW	0x00
		MOVWF	ADC_DeltaH
		MOVWF	ADC_DeltaL

			RETLW	0x00
CheckDarknessRetNZ:
; darkness not detected
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if lock detected
CheckLockLeft:
			BCF	STATUS,Z
			BTFSS	PORTA,_PA_LOCK1
			BSF	STATUS,Z	; detected
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if lock detected
CheckLockRight:
			BCF	STATUS,Z
			BTFSS	PORTA,_PA_LOCK2
			BSF	STATUS,Z	; detected
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			BANKSEL	PORTA ;
			CLRF	PORTA ;Init PORTA
			BANKSEL	LATA  ;Data Latch
			CLRF	LATA ;
			MOVLW	(1<<ANSA0)|(1<<ANSA1)
			BANKSEL	ANSELA ;
			MOVWF	ANSELA

			MOVLW	(1<<_PA0)|(1<<_PA1)
			BANKSEL	TRISA
			MOVLW	_Init_A
			MOVWF	TRISA

			BANKSEL	PORTB
			CLRF	PORTB ;Init PORTB
			BANKSEL	LATB  ;Data Latch
			CLRF	LATB
			BANKSEL	ANSELB ;
			CLRF	ANSELB ;digital I/O
			BANKSEL	TRISB
			MOVLW	_Init_B
			MOVWF	TRISB
; initialize oscillator
; OSC=4MHz: IRCF<3:0>=1101
; SCS<1:0>=1x = internal oscillator block
			BANKSEL	OSCCON
			MOVLW	(1<<SPLLEN)|(1<<IRCF3)|(1<<IRCF2)|(1<<IRCF0)|(1<<SCS1)
			MOVWF	OSCCON

			BANKSEL PORTA

			RETURN

			END
