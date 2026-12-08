;--------------------------------------------------------------------
;----------------- Pins descriptions --------------
; PORTA
; everything's for out
; 6 bits are supported by PIC
; bits 0..3 = select one of 9 8-bit latch registers
; bit 4 = enable selection
; bit 5 - inversion (IN)
_EnableSelect	EQU	0x4	;
_Inversion	EQU	0x5

_Init_A		EQU	(1<<_Inversion)

; PORTB
; bits 0..7 = bits 0..7 of selected register

; for output
_Init_B		EQU	B'00000000'	; everything's for out
