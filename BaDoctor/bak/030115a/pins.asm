;----------------- Pins descriptions -----------------

; PORTA
_Spk0		EQU	0x0
_Spk1		EQU	0x1
_SCL		EQU	0x2
_SDA		EQU	0x3
_IR		EQU	0x4
_INT		EQU	0x5

_Init_A		EQU	(1<<_Spk0)|(1<<_Spk1)|(1<<_IR)|(1<<_INT)	; for input

; PORTB
_Out		EQU	0x0
_DS1820		EQU	0x1
_NotSelect0	EQU	0x2
_NotSelect1	EQU	0x3
_NotSelect2	EQU	0x4
_NotSelect3	EQU	0x5
_NotSelect4	EQU	0x6
_NotSelect5	EQU	0x7

_Init_B		EQU	0x00	; out

; PORTC
_Init_C		EQU	0x00	; LED A..H

