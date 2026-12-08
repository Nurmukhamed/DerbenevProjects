;------------------------- Pins descriptions ------------------------

; PORTA
_PA0		EQU	0x0
_PA1		EQU	0x1
_PA2		EQU	0x2
_PA3		EQU	0x3
_KDATA		EQU	0x4
_ActLED		EQU	0x5

#define		KDATA	PORTA,_KDATA

_Init_A		EQU	(1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)|(1<<_KDATA)	; for input

; PORTB
_KCLOCK		EQU	0x0
_PB1		EQU	0x1
_Button01	EQU	0x2
_Button02	EQU	0x3
_Button03	EQU	0x4
_Button04	EQU	0x5
_Button05	EQU	0x6
_Button06	EQU	0x7

_Init_B		EQU	(1<<_KCLOCK)|(1<<_PB1)

; PORTC
_Button07	EQU	0x0
_Button08	EQU	0x1
_Button09	EQU	0x2
_Button10	EQU	0x3
_Button11	EQU	0x4
_Button12	EQU	0x5
_Button13	EQU	0x6
_Button14	EQU	0x7

_Init_C		EQU	0x00 ; output for all

