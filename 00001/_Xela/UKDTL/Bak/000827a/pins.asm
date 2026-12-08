;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	B'00000000'	; everything's for out (for test)

; POTRB
_SDA		SET	0x0
_SCL		SET	0x1
_OH_Out		SET	0x2
_OH_In		SET	0x3

_Init_B1	SET	(1<<_OH_In)	; all bits for out except bit3
_Init_B2	SET	(1<<_OH_In)|(1<<_SDA)	; _SDA bit for input
#else
; GPIO	bits
_SDA		SET	0x0
_SCL		SET	0x1
_OH_Out		SET	0x2
_OH_In		SET	0x3

_TRIS1		SET	(1<<_OH_In)	; all bits for out except bit3 (GP3 should be always IN)
_TRIS2		SET	(1<<_OH_In)|(1<<_SDA)	; _SDA bit for input
#endif

