;--------------------------------------------------------------------
;----------------- Pins descriptions -----------------

; PORTA
_NotSelect0	EQU	0x0
_NotSelect1	EQU	0x1
_Out		EQU	0x2
_StartButton	EQU	0x3
_StopButton	EQU	0x4
_SetupButton	EQU	0x5	; RA5 or NotMCLR

_Init_A		EQU	(1<<_StartButton)|(1<<_StopButton)|(1<<_SetupButton)	; for input

; PORTB
_NotSegA	EQU	0x0
_NotSegB	EQU	0x1
_NotSegC	EQU	0x2
_NotSegD	EQU	0x3
_NotSegE	EQU	0x4
_NotSegF	EQU	0x5
_NotSegG	EQU	0x6
_NotSegH	EQU	0x7

_Init_B		EQU	((1<<_NotSegA)|(1<<_NotSegB)|(1<<_NotSegC)|(1<<_NotSegD)|(1<<_NotSegE)|(1<<_NotSegF)|(1<<_NotSegG)|(1<<_NotSegH))^0xFF
