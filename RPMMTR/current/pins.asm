;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------
; PORTA
; RA0-RA3 - for out
_Select0		EQU	0x0
_Select1		EQU	0x1
_NotEnableSelect	EQU	0x2

_SegmentG		EQU	0x3

_Init_A1		EQU	0x00

_ModeButton		EQU	0	; in
_Init_A2		EQU	(1<<_ModeButton)

_Init_B		EQU	B'11000000'	;
; 0-A, 1-B, 2-C, 3-D, 4-E, 5-F, 6-TMR1(in) 7-do not use (used by TMR1)

