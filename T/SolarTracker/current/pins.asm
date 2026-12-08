;------------------------- Pins descriptions ------------------------

; PORTA
_PA0		EQU	0x0	; AN0 - in
_PA1		EQU	0x1	; AN1 - in
_PA_LOCK1		EQU	0x2
_PA_LOCK2		EQU	0x3
_PA4		EQU	0x4
_PA5		EQU	0x5	; for INTRC oscillator
_PA6		EQU	0x6	; for INTRC oscillator

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA_LOCK1)|(1<<_PA_LOCK2)	; for input

; PORTB
_PB_PWM		EQU	0x0	; HW PWM1
_PB_S0		EQU	0x1
_TRX		EQU	0x2	; HW RX
_StatusLED	EQU	0x3
_PB4		EQU	0x4
_TTX		EQU	0x5	; HW TX
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B		EQU	(1<<_PB6)|(1<<_PB7)|(1<<_TRX)
