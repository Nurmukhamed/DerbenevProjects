;--------------------------------------------------------------------
;----------------- Pins descriptions -----------------

; PORTA
_PA0			EQU	0x0
_PA1			EQU	0x1
_NotSelect0		EQU	0x2
_PA3			EQU	0x3
_NotSelect1		EQU	0x4
_PA5			EQU	0x5	; RA5 or NotMCLR
_NotSelect2		EQU	0x6
_NotSelect3		EQU	0x7

_SettingButton		EQU	_NotSelect2
_ModeButton		EQU	_PA5

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA3)|(1<<_PA5)	; for input

; PORTB
_NotSegA	EQU	0x0
_NotSegB	EQU	0x1
_NotSegC	EQU	0x2
_NotSegD	EQU	0x3
_NotSegE	EQU	0x4
_NotSegF	EQU	0x5
_NotSegG	EQU	0x6
_NotSegH	EQU	0x7

_Init_B		EQU	0x00	; out
