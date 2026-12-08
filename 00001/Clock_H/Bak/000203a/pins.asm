;----------------- Pins descriptions --------------

;Port_A

_Init_A1		EQU	B'00010000'
_Init_A2		EQU	B'00010011'

_Power			EQU	4

_Button0		EQU	.0	; set hour
_Button1		EQU	.1	; set minute

;Port_B
_LED_Data	EQU	Port_B	; out (0..7=A..H)

_Init_B1		EQU	B'00000000'
_Init_B2		EQU	B'10000000'

DSBIT			EQU	.7		; DS1820


