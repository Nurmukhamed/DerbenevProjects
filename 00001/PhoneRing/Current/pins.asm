;----------------- Pins descriptions --------------

;Port_A

_Init_A		EQU	B'00000000'	; everything's set to Out

;Port_B
_RedLEDon	EQU	.1		; LED

_LineState1	EQU	.5		; 0 if less appx. 2V
_LineState	EQU	.6		; 0 if less 20V
_RingPresent	EQU	.7		; 1 if ring

_Init_B		EQU	B'11100000'	; for Out

