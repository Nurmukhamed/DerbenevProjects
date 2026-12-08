;----------------- Pins descriptions -----------------

; PORTA
_GreenLED	EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_PA4		EQU	0x4

_Init_A		EQU	(1<<_PA1)|(1<<_PA2)|(1<<_PA3)|(1<<_PA4)	; for input

; PORTB
_TRX		EQU	0x0
_TTX		EQU	0x1
_RS422IN	EQU	0x2
_PCLK		EQU	0x3	; in
_PDAT		EQU	0x4	; out
_PB5		EQU	0x5
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B		EQU	(1<<_TRX)|(1<<_RS422IN)|(1<<_PCLK)|(1<<_PB5)|(1<<_PB6)|(1<<_PB7)

