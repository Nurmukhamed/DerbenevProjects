;------------------------- Pins descriptions ------------------------

; PORTA
_OutLeft		EQU	0x0
_OutRight		EQU	0x1
_NotButtonPlus		EQU	0x2
_NotButtonMinus		EQU	0x3
_PA4			EQU	0x4	; not used
_PA5			EQU	0x5	; not used

_Init_A			EQU	(1<<_NotButtonPlus)|(1<<_NotButtonMinus)|(1<<_PA4)|(1<<_PA5)	; for input

; PORTB
_NotButtonStop		EQU	0x0
_NotButtonLeft		EQU	0x1
_NotButtonRight		EQU	0x2
_PB3			EQU	0x3	; not used
_NotCat0		EQU	0x4
_NotCat1		EQU	0x5
_NotCat2		EQU	0x6
_NotCat3		EQU	0x7

_Init_B			EQU	(1<<_NotButtonStop)|(1<<_NotButtonLeft)|(1<<_NotButtonRight)|(1<<_PB3)	; for input

; PORTC
_LED_SegmentA		EQU	0x0
_LED_SegmentB		EQU	0x1
_LED_SegmentC		EQU	0x2
_LED_SegmentD		EQU	0x3
_LED_SegmentE		EQU	0x4
_LED_SegmentF		EQU	0x5
_LED_SegmentG		EQU	0x6
_LED_SegmentH		EQU	0x7

_Init_C			EQU	0x00	; out
