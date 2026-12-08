;----------------- Pins descriptions -----------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_PA4		EQU	0x4
_RedLED		EQU	0x5

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)|(1<<_PA4)	; for input

; PORTB
_Button0	EQU	0x0
_Button1	EQU	0x1
_PB2		EQU	0x2
_PB3		EQU	0x3
_PB4		EQU	0x4
_PB5		EQU	0x5

_NotSelect0	EQU	0x6	; out
_NotSelect1	EQU	0x7	; out

_Init_B		EQU	(1<<_Button0)|(1<<_Button1)

; PORTC

_SegA		EQU	0x0	; out
_SegB		EQU	0x1	; out
_SegC		EQU	0x2	; out
_SegD		EQU	0x3	; out
_SegE		EQU	0x4	; out
_SegF		EQU	0x5	; out
_SegG		EQU	0x6	; out
_SegH		EQU	0x7	; out

_Init_C		EQU	0x00


