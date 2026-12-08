;----------------- Pins descriptions --------------

;Port_A
Port1		EQU	Port_A
_SetVoltage	EQU	0	; out
;_GetVoltage	EQU	1	; in
_SelectLowSeg	EQU	2	; out
_SelectHighSeg	EQU	3	; out
_GetVoltage	EQU	4	; in

_Init_A		EQU	B'11110010'

;Port_B
_LED_Data	EQU	Port_B	; out (1..6=B..F,7=A)
_LED_SegA	EQU	7
_KeyPort	EQU	Port_A
_GetKey		EQU	1	; in
_Init_B		EQU	B'00000001'

