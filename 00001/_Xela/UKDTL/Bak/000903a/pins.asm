;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Init_A		EQU	B'00000000'	; everything's for out (for test)

; POTRB
_SDA		EQU	0x0
_SCL		EQU	0x1
_OH_Out		EQU	0x2
_NOT_OH_In	EQU	0x3

;************************************************************
;           Bit Definitions
;************************************************************
di      set	_SDA	; eeprom input bit
do      set	_SCL	; eeprom output bit
;


_Init_B1	EQU	(1<<_NOT_OH_In)	; all bits for out except bit3
_Init_B2	EQU	(1<<_NOT_OH_In)|(1<<_SDA)	; _SDA bit for input
#else
; GPIO	bits
_SDA		EQU	0x0
_SCL		EQU	0x1
_OH_Out		EQU	0x2
_NOT_OH_In		EQU	0x3

_TRIS1		EQU	(1<<_NOT_OH_In)	; all bits for out except bit3 (GP3 should be always IN)
_TRIS2		EQU	(1<<_NOT_OH_In)|(1<<_SDA)	; _SDA bit for input
#endif

