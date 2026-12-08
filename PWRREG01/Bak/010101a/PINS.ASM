;----------------- Pins descriptions --------------

;Port_A
_PowerOn	EQU	.0
_SegA		EQU	.1
_SelectSegH	EQU	.2	; active 1 (for common anode LEDs)
_SelectSegL	EQU	.3
_RedLED		EQU	.4

_Init_A		EQU	B'00000000'

;Port_B
_LED_Data	EQU	Port_B
_AC		EQU	.0

_GetMinusButton	EQU	.6	; bit 6 (in)
_GetPlusButton	EQU	.7	; bit 7 (in)
_Init_B		EQU	B'00000001'	; out (for LEDs)
_Init_B1	EQU	B'11000001'	; for ReadKeys


