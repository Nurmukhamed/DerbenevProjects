;------------------------- Pins descriptions ------------------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_PA4		EQU	0x4

_Init_A		EQU	0x00	; not used (outputs)

; PORTB
_OnOffSwitch	EQU	0x0	; pwr sw
_PB1		EQU	0x1	; not used
_PB2		EQU	0x2	; not used
_PWM_OUT	EQU	0x3	; PWM out (HARDWARE-CONTROLLED)
_PB4		EQU	0x4
_PB5		EQU	0x5
_PS_On		EQU	0x6
_StatusLED	EQU	0x7

_Init_B		EQU	(1<<_OnOffSwitch)

