;----------------- Pins descriptions -----------------

; PORTA
_NotWR		EQU	0x0
_NotRD		EQU	0x1
_Command	EQU	0x2
_NotCE		EQU	0x3
_TTX		EQU	0x4
_TRX		EQU	0x5

_Init_A		EQU	(1<<_TRX)	;

; PORTB
; data i/o D0..D7

_Init_B		EQU	0x00	; out
_Init_B1	EQU	0xFF	; in

