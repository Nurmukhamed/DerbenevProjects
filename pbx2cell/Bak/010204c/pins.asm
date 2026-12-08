;----------------- Pins descriptions --------------

; PORTA

_Init_A		EQU	B'00010000'
_Init_A2	EQU	B'00011111'
_SW_RX		EQU	.4		; in
_AddrStrobe	EQU	.5

_Init_B		EQU	B'00000000'
; Addresses (out)
; Red LED is connected to Q7 of the register
_RedLED		EQU	.7

_Init_C		EQU	B'10000001'
_LineState	EQU	.0	; 0 = low voltage in the phone line
_Sound		EQU	.1
_SW_TX		EQU	.2
_WE		EQU	.3
_OE		EQU	.4
_CE		EQU	.5
_TX		EQU	.6
_RX		EQU	.7


_Init_D		EQU	B'00000000'
_Init_D2	EQU	B'00001111'

