;------------------------- Pins descriptions ------------------------

; PORTA
_Out		EQU	0x0
_GreenLED	EQU	0x1
_NotZeroDet	EQU	0x2
_NotButton	EQU	0x3

_Init_A		EQU	(1<<_NotZeroDet)|(1<<_NotButton)	; for input

; PORTC
_LED_SEL0	EQU	0x0
_LED_SEL1	EQU	0x1
_LED_SEL2	EQU	0x2
_LED_SEL3	EQU	0x3
_PC4		EQU	0x4	; not used here
_PC5		EQU	0x5	; not used here

_Init_C		EQU	0x00

;--------------------------------------------------------------------

