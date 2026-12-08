;----------------- Pins descriptions -----------------

; PORTA
_Select0	EQU	0x0
_Select1	EQU	0x1
_Select2	EQU	0x2
_Select3	EQU	0x3
_DS1820		EQU	0x4	; in/out

_Init_A1	EQU	(1<<_DS1820)	; for in
_Init_A2	EQU	0x00	; for out

; PORTB
_SegA		EQU	0x0
_SegB		EQU	0x1
_SegC		EQU	0x2
_SegD		EQU	0x3
_SegE		EQU	0x4
_SegF		EQU	0x5
_SegG		EQU	0x6
_SegH		EQU	0x7

_Init_B		EQU	0x00	; all out
