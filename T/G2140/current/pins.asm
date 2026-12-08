;------------------------- Pins descriptions ------------------------

; GPIO
_GP0_In		EQU	0x0
_GP1_Out	EQU	0x1
_GP2		EQU	0x2
_GP3		EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_GP0_In)	; for input
