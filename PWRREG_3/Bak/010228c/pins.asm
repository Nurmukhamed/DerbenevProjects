;----------------- Pins descriptions --------------

; PORTA
_Phase0		EQU	0x0
_Phase1		EQU	0x1
_Phase2		EQU	0x2
_SelectSegL	EQU	0x3
_SelectSegH	EQU	0x4

_Init_A		EQU	B'00000000'

; PORTB
_LED_Data	EQU	PORTB
_AC0		EQU	0x0
_AC1		EQU	0x1
_AC2		EQU	0x2

_MinusButton	EQU	0x6	; bit 6 (in)
_PlusButton	EQU	0x7	; bit 7 (in)
_Init_B		EQU	B'00000000'	; out (for LEDs)
_Init_B1	EQU	B'11000111'	; for checking buttons and zero voltage(s)

