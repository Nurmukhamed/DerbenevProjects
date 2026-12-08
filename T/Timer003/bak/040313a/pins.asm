;------------------------- Pins descriptions ------------------------

; GPIO
_Output		EQU	0x0	; Active HIGH
_ModeLED	EQU	0x1	; active HIGH
_Input		EQU	0x2	; input signal
_ModeButton	EQU	0x3	; input only /NotMCLR
_GP4		EQU	0x4	; OSC2/CLKOUT
_GP5		EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_Input)|(1<<_ModeButton)	; for input

