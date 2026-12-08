;------------------------- Pins descriptions ------------------------

; PORTA
_AN0		EQU	0x0	; AN0
_AN1		EQU	0x1	; AN1
_AN2		EQU	0x2	; AN2
_PA3		EQU	0x3	; AN3=VR+
_AN4		EQU	0x4	; AN4
_PA5		EQU	0x5	; for INTRC oscillator
_PA6		EQU	0x6	; for INTRC oscillator

_Init_A		EQU	(1<<_AN0)|(1<<_AN1)|(1<<_AN2)|(1<<_PA3)|(1<<_AN4)|(1<<_PA5)|(1<<_PA6)	; for input

; PORTB
_RedLED		EQU	0x0
_GreenLED	EQU	0x1
_TRX		EQU	0x2
_PWM		EQU	0x3
_GND_Conn	EQU	0x4
_TTX		EQU	0x5
_PB6		EQU	0x6	; not used
_PB7		EQU	0x7	; not used

_Init_B		EQU	(1<<_TRX)|(1<<_PB6)|(1<<_PB7)

