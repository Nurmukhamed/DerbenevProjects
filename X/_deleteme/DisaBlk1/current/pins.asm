;------------------------- Pins descriptions ------------------------

; GPIO
_EN		EQU	0x0	; out
_OH		EQU	0x1	; out
_LineState2	EQU	0x2	; in
_LineState1	EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_LineState1)|(1<<_LineState2)|(1<<_GP4)|(1<<_GP5)	; for input

