;------------------------- Pins descriptions ------------------------

; PORTA
_PA_RedLED		EQU	0x0
_PA_GreenLED	EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_PA_Sensor	EQU	0x4
_PA_14_27	EQU	0x5

_Init_A		EQU	(1<<_PA3)|(1<<_PA_Sensor)|(1<<_PA_14_27)	; for input

; PORTB
_PB0		EQU	0x0
_PB1		EQU	0x1
_PB2		EQU	0x2
_PB3		EQU	0x3
_PB4		EQU	0x4
_PB5		EQU	0x5
_PB6		EQU	0x6
_PB7		EQU	0x7

_Init_B		EQU	0x00	; out ;(1<<_PB0)|(1<<_PB1)|(1<<_PB2)|(1<<_PB3)|(1<<_PB4)|(1<<_PB5)|(1<<_PB6)|(1<<_PB7)

; PORTC
_PC0		EQU	0x0
_PC1		EQU	0x1
_PC2		EQU	0x2
_PC3		EQU	0x3
_PC4		EQU	0x4
_PC5		EQU	0x5
_PC6		EQU	0x6
_PC7		EQU	0x7

_Init_C		EQU	0x00	; out ;(1<<_PC0)|(1<<_PC1)|(1<<_PC2)|(1<<_PC3)|(1<<_PC4)|(1<<_PC5)|(1<<_PC6)|(1<<_PC7)
