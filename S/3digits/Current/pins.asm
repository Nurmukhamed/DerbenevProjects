;----------------- Pins descriptions --------------

;Port_A

_Init_A1		EQU	B'00010000'
_Init_A2		EQU	B'00010111'


_Button0		EQU	.0	; set digit 0
_Button1		EQU	.1	; set digit 1
_Button2		EQU	.2	; set digit 2
_Power			EQU	.4

;Port_B
_LED_Data	EQU	PORTB	; out (0..7=A..H)

_Init_B1		EQU	B'00000000'
