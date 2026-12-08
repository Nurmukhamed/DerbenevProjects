;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	B'00000000'
; everything's for out
; 5 bits are supported by PIC
; bits 0..2 = select one of 6 8-bit latch registers
; bit 3 = enable selection
; bit 4 - LED (not necessarily used)
#else
; PORTA
_Init_A		EQU	B'00000000'
; everything's for out
; 4 bits are supported by PIC
; bits 0..2 = select one of 6 8-bit latch registers
; bit 3 = enable selection
#endif
_EnableSelect	EQU	.3	; the same for both PICs

; The same for both PICs
; PORTB
; bits 0..7 = bits 0..7 of selected register

; for output
_Init_B		EQU	B'00000000'	; everything's for out
_Init_B1	EQU	B'00000011'	; for buttons checking
_PlusButton	EQU	.0
_MinusButton	EQU	.1

