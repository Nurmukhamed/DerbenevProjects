;----------------- Pins descriptions --------------
; PORTA
_Init_A1	EQU	B'00000000'
; RA0-RA3 - for out
_Select0	EQU	1
_Select1	EQU	0
_Output		EQU	2	; 

_Init_A2	EQU	B'00011011'
_IncButton	EQU	0
_DecButton	EQU	1
_StartButton	EQU	3
_StopButton	EQU	4

; The same for both PICs
_Init_B1	EQU	B'00000000'	;
_LED_Data	EQU	PORTB

