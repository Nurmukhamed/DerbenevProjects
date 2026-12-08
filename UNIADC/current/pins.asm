;----------------- Pins descriptions -----------------

; PORTA
_AN0		EQU	0x0
_NotSelect0	EQU	0x1
_PA2		EQU	0x2	; VR-
_PA3		EQU	0x3	; VR+
_NotSelect1	EQU	0x4
_NotButton0	EQU	0x5	;
_NotSelect2	EQU	0x6	; for INTRC oscillator
_NotSelect3	EQU	0x7	; for INTRC oscillator

_Init_A		EQU	(1<<_AN0)|(1<<_PA2)|(1<<_PA3)|(1<<_NotButton0)	; for input

; PORTB
_NotSegA	EQU	0x0
_NotSegB	EQU	0x1
_NotSegC	EQU	0x2
_NotSegD	EQU	0x3
_NotSegE	EQU	0x4
_NotSegF	EQU	0x5
_NotSegG	EQU	0x6
_NotSegH	EQU	0x7

_Init_B		EQU	0x00	; out

LED_PORT	EQU	PORTB

