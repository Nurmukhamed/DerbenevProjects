;------------------------- Pins descriptions ------------------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_EE_SDA		EQU	0x2
_PA3            EQU	0x3
_EE_SCL		EQU	0x4
_PA5		EQU	0x5

_Init_A		EQU	(1<<_PA3)|(1<<_EE_SDA)	; for input

; PORTC
_DATA		EQU	0x0
_SH_CP		EQU	0x1
_ST_CP		EQU	0x2
#if LED_COMMON_ANODE
_NotSelect0	EQU	0x3
_NotSelect1	EQU	0x4
_NotSelect2	EQU	0x5
#else
_NotSelect0	EQU	0x4
_NotSelect1	EQU	0x3
_NotSelect2	EQU	0x5
#endif
_Init_C		EQU	0x00
