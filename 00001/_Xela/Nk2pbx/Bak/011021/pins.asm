;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	0xFF	; everything's for in

; POTRB
_LineOH		EQU	0x0	; out
_LED		EQU	0x1	; not used (out)
_NK_OH_Pulse	EQU	0x2	; out
_NK_NotActive	EQU	0x3	; in

_Init_B		EQU	(1<<_NK_NotActive)
#else
; GPIO	bits
_LineOH		EQU	0x0	; out
_LED		EQU	0x1	; not used (out)
_NK_OH_Pulse	EQU	0x2	; out
_NK_NotActive	EQU	0x3	; in

_TRIS		EQU	(1<<_NK_NotActive)
#endif


