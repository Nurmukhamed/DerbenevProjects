;----------------- Pins descriptions -----------------

; PORTA
_OutDO2		EQU	0x0
_OutDO3		EQU	0x1
_OutDO5		EQU	0x2
_PA3		EQU	0x3	; not used - in
_TimeSync	EQU	0x4	; in
_NotButton	EQU	0x5	; in - active 0

_Init_A		EQU	(1<<_PA3)|(1<<_TimeSync)|(1<<_NotButton)	; for input

; PORTB
_TRX		EQU	0x0	; in (serial data)
_PB1		EQU	0x1	; in
_PB2		EQU	0x2	; not used
_PB3		EQU	0x3	; not used
_PB4		EQU	0x4	; not used
_LED_4		EQU	0x5	; 
_LED_5		EQU	0x6
_LED_6		EQU	0x7

_Init_B		EQU	(1<<_TRX)|(1<<_PB1)|(1<<_PB2)|(1<<_PB3)|(1<<_PB4)
