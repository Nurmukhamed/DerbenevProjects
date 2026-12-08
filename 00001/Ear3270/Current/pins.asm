;----------------- Pins descriptions --------------
#if PIC16F84
; PORTA
_Est		EQU	0x0	; in
_Ack		EQU	0x1	; out
_SD		EQU	0x2	; in
; EEPROM pins
_EE_SCL		EQU	0x3	; out
_EE_SDA		EQU	0x4	; in/out

_Init_A1	EQU	(1<<_Est)|(1<<_SD)|(_EE_SDA)	; EE read
_Init_A2	EQU	(1<<_Est)|(1<<_SD)		; EE write

; POTRB
_RING		EQU	0x0	; in
_UP		EQU	0x1	; out
_SND		EQU	0x2	; out
_MIC		EQU	0x3	; out
_P_UP		EQU	0x4	; out
_T_UP		EQU	0x5	; out
_Voice		EQU	0x6	; in
_LS		EQU	0x7	; in

_Init_B		EQU	(1<<_RING)|(1<<_Voice)|(1<<_LS)
#else
#endif


