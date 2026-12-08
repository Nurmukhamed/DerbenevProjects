;----------------- Pins descriptions -----------------

; GPIO
_RedLED		EQU	0x0
_Out		EQU	0x1
_GP2		EQU	0x2
_StartEnable	EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_GP2)|(1<<_StartEnable)|(1<<_GP4)|(1<<_GP5)	; for input

