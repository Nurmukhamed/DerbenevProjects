;--------------------------------------------------------------------
;----------------- Pins descriptions --------------
; PORTA
; everything's for out
; 6 bits are supported by PIC
; bits 0..2 = select one of 6 8-bit latch registers
; bit 3 = enable selection
; bit 4 - LED (not necessarily used)
; bit 5 - inversion (IN)
_EnableSelect	EQU	.3	;
_Inversion	EQU	0x5

_Init_A		EQU	(1<<_Inversion)

; PORTB
; bits 0..7 = bits 0..7 of selected register

; for output
_Init_B		EQU	B'00000000'	; everything's for out
