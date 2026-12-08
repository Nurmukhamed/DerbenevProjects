;----------------- Pins descriptions --------------

; PORTA

_AN0		EQU	0x0
_AN1		EQU	0x1
_Bit2		EQU	0x2
_AN3		EQU	0x3
_RedLED		EQU	0x4
_Bit5		EQU	0x5

_Init_A		EQU	(1<<_AN0)|(1<<_AN1)|(1<<_Bit2)|(1<<_AN3)|(1<<_Bit5)

; PORTB

_TRX		EQU	0x0
_TTX		EQU	0x1
_Bit2		EQU	0x2
_Bit3		EQU	0x3
_Bit4		EQU	0x4
_Bit5		EQU	0x5
_Bit6		EQU	0x6
_Bit7		EQU	0x7

_Init_B		EQU	(1<<_TRX)|(1<<_Bit2)|(1<<_Bit3)|(1<<_Bit4)|(1<<_Bit5)		; input

; PORTC
_IN0		EQU	0x0
_IN1		EQU	0x1
_IN2		EQU	0x2
_IN3		EQU	0x3
_OUT0		EQU	0x4
_OUT1		EQU	0x5
_OUT2		EQU	0x6
_OUT3		EQU	0x7

_Init_C		EQU	(1<<_IN0)|(1<<_IN1)|(1<<_IN2)|(1<<_IN3)		; input

