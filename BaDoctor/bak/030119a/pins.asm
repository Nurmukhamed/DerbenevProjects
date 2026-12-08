;----------------- Pins descriptions -----------------

; PORTA
_Spk0		EQU	0x0
_Spk1		EQU	0x1
_PCF_SCL	EQU	0x2
_PCF_SDA	EQU	0x3
_IR		EQU	0x4
_PCF_NotInt	EQU	0x5

;_Init_A		EQU	(1<<_Spk0)|(1<<_Spk1)|(1<<_IR)|(1<<_INT)	; for input
_Init_A1		EQU	(1<<_Spk0)|(1<<_Spk1)|(1<<_PCF_SDA)|(1<<_IR)|(1<<_PCF_NotInt)
_Init_A2		EQU	(1<<_Spk0)|(1<<_Spk1)|(1<<_IR)|(1<<_PCF_NotInt)

; PORTB
_Out		EQU	0x0
_DS1820		EQU	0x1
_NotSelect0	EQU	0x7
_NotSelect1	EQU	0x6
_NotSelect2	EQU	0x5
_NotSelect3	EQU	0x4
_NotSelect4	EQU	0x3
_NotSelect5	EQU	0x2

_Init_B		EQU	0x00	; out

; PORTC
_Init_C		EQU	0x00	; LED A..H
_SegmentH	EQU	0x7

