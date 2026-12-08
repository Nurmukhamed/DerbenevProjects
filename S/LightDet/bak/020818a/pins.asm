;----------------- Pins descriptions --------------
#if PIC16F628
; PORTA
_Init_A		EQU	B'00000000'	; everything's for out (for test)

; POTRB
_Config0	EQU	0x0	; in
_Config1	EQU	0x1	; in
_OutSignal	EQU	0x2	; out
_LightSensor	EQU	0x3	; in

_Init_B1	EQU	(1<<_Config0)|(1<<_Config1)|(1<<_LightSensor)

#else
; GPIO	bits
_Config0	EQU	0x0	; in
_Config1	EQU	0x1	; in
_OutSignal	EQU	0x2	; out
_LightSensor	EQU	0x3	; in

_TRIS1		EQU	(1<<_Config0)|(1<<_Config1)|(1<<_LightSensor)	; (GP3 should be always IN)
#endif


