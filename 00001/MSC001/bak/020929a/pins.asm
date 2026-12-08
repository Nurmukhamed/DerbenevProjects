;----------------- Pins descriptions --------------
#if PIC16F628
; PORTA
_Init_A		EQU	B'00000000'	; everything's for out (for test)

; POTRB
_Bit0		EQU	0x0	; in - not used
_LED		EQU	0x1	; out
_OutSignal	EQU	0x2	; out
_IN1		EQU	0x3	; in - Sensor (Button)

_Init_B1	EQU	(1<<_Bit0)|(1<<_IN1)

#else
; GPIO	bits
_Bit0		EQU	0x0	; in - not used
_LED		EQU	0x1	; out
_OutSignal	EQU	0x2	; out
_IN1		EQU	0x3	; in - Sensor (Button)

_TRIS1		EQU	(1<<_Bit0)|(1<<_IN1)	; (GP3 should be always IN)
#endif


