;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	B'00011100'
; everything's for input, RA0-RA1 - for out
; 5 bits are supported by PIC
; bits 0..1 equ channels 9..10
#else
; PORTA
_Init_A		EQU	B'00001100'
; everything's for input, RA0-RA1 - for out
; 4 bits are supported by PIC
; bits 0..1 equ channels 9..10
#endif
_Inversion	EQU	.3	; the same for both PICs

; The same for both PICs
; PORTB
; bits 0..7 equ channels 1..8
; channels are numbered 1..10 from left to right side

_Init_B		EQU	B'00000000'	; everything's for out
