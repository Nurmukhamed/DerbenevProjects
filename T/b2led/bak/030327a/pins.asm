;----------------- Pins descriptions --------------

; PORTA

_Init_A		EQU	0xFF

; PORTB

_D0		EQU	0x0	; in
_D1		EQU	0x1	; in
_D2		EQU	0x2	; in
_D3		EQU	0x3	; in
_D4		EQU	0x4	; in
_D5		EQU	0x5	; in
_NotSelect0	EQU	0x6	; out
_NotSelect1	EQU	0x7	; out

_Init_B		EQU	(1<<_D0)|(1<<_D1)|(1<<_D2)|(1<<_D3)|(1<<_D4)|(1<<_D5)

; PORTC

_SegA		EQU	0x0	; out
_SegB		EQU	0x1	; out
_SegC		EQU	0x2	; out
_SegD		EQU	0x3	; out
_SegE		EQU	0x4	; out
_SegF		EQU	0x5	; out
_SegG		EQU	0x6	; out
_SegH		EQU	0x7	; out

_Init_C		EQU	0x00	; out

