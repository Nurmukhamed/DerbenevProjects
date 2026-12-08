;----------------- Pins descriptions -----------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_MotorDirection	EQU	0x4

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_MotorDirection)	; for input

; PORTB
_PB0		EQU	0x0
_PB1		EQU	0x1
_PB2		EQU	0x2
_NotButton	EQU	0x3
_PhaseA		EQU	0x4
_PhaseB		EQU	0x5
_PhaseC		EQU	0x6
_PhaseD		EQU	0x7

_Init_B		EQU	(1<<_NotButton)
