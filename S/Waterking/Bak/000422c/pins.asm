;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	B'00011100'
; everything's for input, RA0-RA1 - for out
; 5 bits are supported by PIC
_Out1		EQU	0
_Out2		EQU	1
#else
; PORTA
_Init_A		EQU	B'00001100'
; everything's for input, RA0-RA1 - for out
; 4 bits are supported by PIC
_Out1		EQU	0
_Out2		EQU	1

#endif

; The same for both PICs
; PORTB
_LED1		EQU	.4	; output indicators
_LED2		EQU	.5
_LED3		EQU	.6
_LED4		EQU	.7

_Init_B		EQU	B'00001111'	;
