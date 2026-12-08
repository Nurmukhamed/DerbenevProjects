;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------
; PORTA
; RA0-RA4 - for out
_Out0			EQU	0
_Out1			EQU	1
_Out2			EQU	2
_Select0		EQU	3
_Select1		EQU	4
_SetupButton		EQU	5	; in

_Init_A			EQU	(1<<_SetupButton)

_Init_B			EQU	B'00000000'	;
_SegmentH		EQU	7
