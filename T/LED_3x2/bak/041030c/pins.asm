;------------------------- Pins descriptions ------------------------

; PORTA
_AN0			EQU	0x0
_AN1			EQU	0x1
_Vref_Minus		EQU	0x2
_Vref_Plus		EQU	0x3
_PA4			EQU	0x4	; not used
_PA5			EQU	0x5	; not used

_Init_A			EQU	(1<<_AN0)|(1<<_AN1)|(1<<_Vref_Minus)|(1<<_Vref_Plus)|(1<<_PA4)|(1<<_PA5)	; for input

; PORTB
_PB0			EQU	0x0	; not used
_PB1			EQU	0x1	; not used
_NotButton0		EQU	0x2	; in
_NotButton1		EQU	0x3	; in
_DC_Sel0		EQU	0x4	; out
_DC_Sel1		EQU	0x5	; out
_DC_Sel2		EQU	0x6	; out
_DC_Enable		EQU	0x7	; out

_Init_B			EQU	(1<<_NotButton0)|(1<<_NotButton1)

; PORTC
_NotSegA		EQU	0x0
_NotSegB		EQU	0x1
_NotSegC		EQU	0x2
_NotSegD		EQU	0x3
_NotSegE		EQU	0x4
_NotSegF		EQU	0x5
_NotSegG		EQU	0x6
_NotSegH		EQU	0x7

_Init_C			EQU	0x00	; out

