;----------------- Pins descriptions -----------------

; PORTA
_Sel0		EQU	0x0
_Sel1		EQU	0x1
_Sel2		EQU	0x2
_EnableDC	EQU	0x3
_SegmentG7	EQU	0x4
_RS422IN	EQU	0x5	; MIKOHN Data

_Init_A		EQU	(1<<_RS422IN)

; PORTB
; out (segments A..H), H is not used
_Init_B		EQU	0x00

