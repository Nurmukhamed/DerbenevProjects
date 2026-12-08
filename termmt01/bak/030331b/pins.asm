;----------------- Pins descriptions --------------

; PORTA

_AN0		EQU	0x0
_AN1		EQU	0x1
_AN2		EQU	0x2
_AN3		EQU	0x3
_RA4		EQU	0x4	; in
_Button0	EQU	_RA4
_RA5		EQU	0x5	; in
_Button1	EQU	_RA5

_Init_A		EQU	(1<<_AN0)|(1<<_AN1)|(1<<_AN2)|(1<<_AN3)|(1<<_RA4)|(1<<_RA5)

; PORTB

_NotSelect0	EQU	0x0
_NotSelect1	EQU	0x1
_NotSelect2	EQU	0x2
_NotSelect3	EQU	0x3
_Out0		EQU	0x4
_Out1		EQU	0x5
_EE_SCL		EQU	0x6	; out
_EE_SDA		EQU	0x7	; in/out

_Init_B1	EQU	0x00	; out
_Init_B2	EQU	(1<<_EE_SDA)	; input

; PORTC
_SegA		EQU	0x0
_SegB		EQU	0x1
_SegC		EQU	0x2
_SegD		EQU	0x3
_SegE		EQU	0x4
_SegF		EQU	0x5
_SegG		EQU	0x6
_SegH		EQU	0x7

_Init_C		EQU	((1<<_SegA)|(1<<_SegB)|(1<<_SegC)|(1<<_SegD)|(1<<_SegE)|(1<<_SegF)|(1<<_SegG)|(1<<_SegH))^0xFF		; out

