;----------------- Pins descriptions --------------
; PORTA
_Init_A1	EQU	B'00000000'
; RA0-RA3 - for out
_Select0	EQU	0
_Select1	EQU	1
_Select2	EQU	2
_Select3	EQU	3
_SelectLatch	EQU	4	; data transferred on low-to-high transition

; The same for both PICs
_Init_B1	EQU	B'00000000'	;

_LED_Data	EQU	PORTB

_SetButton	EQU	0
_IncButton	EQU	1
_DecButton	EQU	2
_StartButton	EQU	3
_StopButton	EQU	4

_Init_B2	EQU	(1<<_SetButton)|(1<<_IncButton)|(1<<_DecButton)|(1<<_StartButton)|(1<<_StopButton)
