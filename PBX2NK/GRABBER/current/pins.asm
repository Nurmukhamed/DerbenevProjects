;------------------------- Pins descriptions ------------------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_PA4		EQU	0x4
_PA5		EQU	0x5

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)|(1<<_PA4)|(1<<_PA5)	; for input

; PORTB
_RedLED1	EQU	0x0
_RedLED2	EQU	0x1
_RX		EQU	0x2
_RedLED3	EQU	0x3
_GreenLED	EQU	0x4
_TX		EQU	0x5
_NotDataIn	EQU	0x6
_IO		EQU	0x7

_Init_B		EQU	(1<<_RX)|(1<<_TX)|(1<<_NotDataIn)|(1<<_IO)

