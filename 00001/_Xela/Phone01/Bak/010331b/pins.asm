;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	B'00000000'	; everything's for out (for test)

; POTRB
_OH_Out		EQU	0x2
_NOT_OH_In	EQU	0x3

_Init_B1	EQU	(1<<_NOT_OH_In)	; all bits for out except selected
#else
; GPIO	bits
_OH_Out		EQU	0x2
_NOT_OH_In	EQU	0x3	; bit 3 should be always in

_TRIS1		EQU	(1<<_NOT_OH_In)	; all bits for out except selected (GP3 should be always IN)
#endif


