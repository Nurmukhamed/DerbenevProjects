;------------------------- Pins descriptions ------------------------

; GPIO
_GP0		EQU	0x0
_GP1		EQU	0x1
_GP2		EQU	0x2
_GP3		EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

#define		_OutputPin	_GP1
#define		_InputPin	_GP2

_Init_GPIO	EQU	(1<<_InputPin)	; for input

