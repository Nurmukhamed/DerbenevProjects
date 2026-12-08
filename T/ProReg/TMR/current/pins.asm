;----------------- Pins descriptions -----------------

; GPIO
_Out		EQU	0x0
_GreenLED	EQU	0x1
_TimeSetting	EQU	0x2
_Start		EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_TimeSetting)|(1<<_Start)|(1<<_GP4)|(1<<_GP5)	; for input

