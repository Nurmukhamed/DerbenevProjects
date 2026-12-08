;----------------- Pins descriptions -----------------

; PORTA
_AN0	    	EQU	0x0
_AN1		    EQU	0x1
_VR_Minus   	EQU	0x2
_VR_Plus    	EQU	0x3
_TTX	    	EQU	0x4
_TRX	    	EQU	0x5	; RA5 or NotMCLR

_Init_A		EQU	(1<<_AN0)|(1<<_AN1)|(1<<_VR_Minus)|(1<<_VR_Plus)|(1<<_TRX)	; for input

; PORTB
_MRX		EQU	0x0
_MTX		EQU	0x1
_PB2		EQU	0x2
_PB3		EQU	0x3
_PB4		EQU	0x4
_PB5		EQU	0x5
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B		EQU	(1<<_MRX)|(1<<_PB2)|(1<<_PB3)|(1<<_PB4)|(1<<_PB5)|(1<<_PB6)|(1<<_PB7)
