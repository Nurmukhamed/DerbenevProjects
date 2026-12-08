;------------------------- Pins descriptions ------------------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_PA4		EQU	0x4
_PA5		EQU	0x5	; for INTRC oscillator
_PA6		EQU	0x6	; for INTRC oscillator

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)	; for input

; PORTB
_PB_ButtonMinus	EQU	0x0
_PB_ButtonPlus	EQU	0x1
_PB_NotOUT1	EQU	0x2

_PB_OUT0	EQU	0x3
_PB_PWM		EQU	0x3	; same

_PB4		EQU	0x4
_PB_ActLED	EQU	0x5
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B		EQU	(1<<_PB_ButtonPlus)|(1<<_PB_ButtonMinus)
