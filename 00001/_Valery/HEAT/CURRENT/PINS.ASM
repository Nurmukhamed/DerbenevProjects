;----------------- Pins descriptions --------------

;Port_A
_KeyPort	EQU	Port_A

_HeaterOn	EQU	0	; out
_ThermalFuse	EQU	1	; in 

_GetKey		EQU	4	; in		

_Init_A		EQU	B'00011110'

;Port_B
_LED_Data	EQU	Port_B	; out (0..7=A..H)
_Init_B		EQU	B'00000000'

