;----------------- Pins descriptions -----------------

; PORTA
#if 0
_Sel0			EQU	0x0
_Sel1			EQU	0x1
_Sel2			EQU	0x2
_Sel3			EQU	0x3
#else
_NotSelect0		EQU	0x0
_NotSelect1		EQU	0x1
_NotSelect2		EQU	0x2
_NotSelect3		EQU	0x3
#endif

_NotEnableOut		EQU	0x4

_Init_A			EQU	0x00	; for out

; PORTB
_A			EQU	0x0
_B			EQU	0x1
_C			EQU	0x2
_D			EQU	0x3
_E			EQU	0x4
_F			EQU	0x5
_G			EQU	0x6
_H			EQU	0x7

_Init_B			EQU	0x00	; LED out

; PORTC
_StartButton		EQU	0x0
_MinusButton		EQU	0x1
_PlusButton		EQU	0x2
_Bit3			EQU	0x3
_Bit4			EQU	0x4
_Bit5			EQU	0x5
_Bit6			EQU	0x6
_Bit7			EQU	0x7

_Init_C			EQU	(1<<_StartButton)|(1<<_MinusButton)|(1<<_PlusButton)|(1<<_Bit3)|(1<<_Bit4)|(1<<_Bit5)|(1<<_Bit6)|(1<<_Bit7)	; LED out
