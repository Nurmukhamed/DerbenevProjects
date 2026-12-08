;----------------- Pins descriptions -----------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_BlockIn	EQU	0x3
_PA4		EQU	0x4

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_BlockIn)	; for input

; PORTC
_Out50Hz_A	EQU	0x0
_Out50Hz_B	EQU	0x1
_Out50kHz_A	EQU	0x2
_Out50kHz_B	EQU	0x3
_PC4		EQU	0x4
_PC5		EQU	0x5

_Init_C		EQU	(1<<_PC4)|(1<<_PC5)
