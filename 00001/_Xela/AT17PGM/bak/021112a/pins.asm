;----------------- Pins descriptions -----------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_EE_DATA	EQU	0x4

_Init_A1	EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)	; PIC to EE for DATA pin
_Init_A2	EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)|(1<<_EE_DATA)	; EE to PIC for DATA pin

; PORTB
_PB0		EQU	0x0
_EE_CLK		EQU	0x1
_EE_RES		EQU	0x2
_EE_NotCE	EQU	0x3
_EE_NotCE0	EQU	0x4
_EE_SER_EN	EQU	0x5
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B1	EQU	(1<<_PB0)|(1<<_PB6)|(1<<_PB7)	; PIC to EE for CE0 pin
_Init_B2	EQU	(1<<_PB6)|(1<<_PB6)|(1<<_PB7)	; EE to PIC for CE0 pin

