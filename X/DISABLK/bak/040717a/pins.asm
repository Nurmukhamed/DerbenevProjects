;------------------------- Pins descriptions ------------------------

; GPIO
_ActLED		EQU	0x0	; out
_Block		EQU	0x1	; out
_LineState	EQU	0x2	; in
_GP3		EQU	0x3	; input only /NotMCLR - not used
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_LineState)|(1<<_GP3)|(1<<_GP4)|(1<<_GP5)	; for input

