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
_LED_Data	EQU	Port_B	; out (0..6)
_KeyPort	EQU	Port_B
_GetKey		EQU	7	; in
_Init_B		EQU	B'10000000'

