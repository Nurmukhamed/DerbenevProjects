;----------------- Pins descriptions --------------

;Port_A

_Init_A1		EQU	B'00000000'
_Init_A2		EQU	B'00001100'

_Init_A3		EQU	B'00000000'
_Init_A4		EQU	B'00010000'

_Button0		EQU	.2	; set hour
_Button1		EQU	.3	; set minute

_Minus			EQU	.1	; minus sign for thermometer (out)
_TimeMode		EQU	.0

DSBIT			EQU	.7		; DS1820

;Port_B
_LED_Data	EQU	Port_B	; out (0..7=A..H)

_Init_B1		EQU	B'00000000'
_HoursH			EQU	.7
_HoursL			EQU	.6
_MinutesH		EQU	.5
_MinutesL		EQU	.4


