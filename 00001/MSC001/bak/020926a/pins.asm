;----------------- Pins descriptions --------------
#if PIC16F628
; PORTA
_Init_A		EQU	B'00000000'	; everything's for out (for test)

; POTRB
_IN2		EQU	0x0	; in
_LED		EQU	0x1	; out
_OutSignal	EQU	0x2	; out
_IN1		EQU	0x3	; in

_Init_B1	EQU	(1<<_IN1)|(1<<_IN2)

#else
; GPIO	bits
_IN2		EQU	0x0	; in
_LED		EQU	0x1	; out
_OutSignal	EQU	0x2	; out
_IN1		EQU	0x3	; IN

_TRIS1		EQU	(1<<_IN1)|(1<<_IN2)	; (GP3 should be always IN)
#endif


