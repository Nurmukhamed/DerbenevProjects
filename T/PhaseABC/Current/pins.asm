;----------------- Pins descriptions --------------

; PORTA

_Init_A		EQU	0xFF	; everything's for input
_NotBlock	EQU	0x4
; PORTB

_INT		EQU	0x0		; in

_RedLED		EQU	0x1		; out
_A0		EQU	0x2		; out
_A1		EQU	0x3		; out
_B0		EQU	0x4		; out
_B1		EQU	0x5		; out
_C0		EQU	0x6		; out
_C1		EQU	0x7		; out

_Init_B		EQU	(1<<_INT)	; everything's for out

