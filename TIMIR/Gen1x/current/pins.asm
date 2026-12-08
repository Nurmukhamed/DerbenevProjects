;------------------------- Pins descriptions ------------------------

; GPIO
_ActLED 	EQU	0x0
_OUTPUT		EQU	0x1
_INPUT		EQU	0x2
_NotUsed3	EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_INPUT)	; for input
