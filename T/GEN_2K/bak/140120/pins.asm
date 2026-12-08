;------------------------- Pins descriptions ------------------------

; GPIO
_GP0		EQU	0x0	; input AN0
_GP1		EQU	0x1	; output serial debug data
_GP2		EQU	0x2	; PWM out
_GP3		EQU	0x3	; PGM/MCLR
_GP4		EQU	0x4	; input AN3
_StatusLED	EQU	0x5	; output LED

_Init_GPIO	EQU	(1<<_GP0)|(1<<_GP3)|(1<<_GP4)	; for input
