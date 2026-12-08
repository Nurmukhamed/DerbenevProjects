;----------------- Pins descriptions -----------------

; GPIO
_TTX		EQU	0x0	; _GP0
_AmberLED	EQU	0x1
_TRX		EQU	0x2	; _GP2
_IR_Data	EQU	0x3	; input only /NotMCLR	- active LOW
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_IR_Data)|(1<<_TRX)	; for input
