;----------------- Pins descriptions --------------

; PORTA
_RA0		EQU	0x0	; out
_RA1		EQU	0x1	; out

_MCLK		EQU	0x3	; out
_BCLKT		EQU	_MCLK

_FST		EQU	0x2	; out

_RA4		EQU	0x4	; in
_RA5		EQU	0x5	; in

_Init_A		EQU	(1<<_RA0)|(1<<_RA1)|(1<<_RA4)|(1<<_RA5)

; PORTB
_RedLED		EQU	0x7	; in
_Init_B		EQU	0x7F	; in


