;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------
; PORTA
; RA0-RA3 - for out
_Select0		EQU	0
_Select1		EQU	1
_NotEnableSelect	EQU	2

_OutSignal		EQU	3
_SensorButton		EQU	4	; in
_Init_A1		EQU	(1<<_SensorButton)

_SelectButton		EQU	0	; in
_CorrectionButton	EQU	1	; in
_Init_A2		EQU	(1<<_SensorButton)|(1<<_SelectButton)|(1<<_CorrectionButton)

_Init_B		EQU	B'00000000'	;
_SegmentH	EQU	7

