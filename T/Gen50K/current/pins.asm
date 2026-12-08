;------------------------- Pins descriptions ------------------------

; GPIO
_Out0		EQU	0x0
_Out1		EQU	0x1
_Inversion	EQU	0x2
_NotEN		EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_Inversion)|(1<<_NotEN)|(1<<_GP5)	; for input
