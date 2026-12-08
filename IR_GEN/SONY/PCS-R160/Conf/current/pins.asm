;----------------- Pins descriptions -----------------

; PORTA
_IR_LED		EQU	0x0
_GreenLED	EQU	0x1
_Data		EQU	0x2
_PA3		EQU	0x3
_PA4		EQU	0x4

_Init_A		EQU	(1<<_Data)|(1<<_PA3)|(1<<_PA4)	; for input

; PORTB
_PB0		EQU	0x0
_TTX		EQU	0x1
_TRX		EQU	0x2
_PB3		EQU	0x3
_PB4		EQU	0x4
_PB5		EQU	0x5
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B		EQU	(1<<_PB0)|(1<<_TRX)|(1<<_PB3)|(1<<_PB4)|(1<<_PB5)|(1<<_PB6)|(1<<_PB7)

