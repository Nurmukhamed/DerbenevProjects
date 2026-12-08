;----------------- Pins descriptions --------------

; PORTA
_EE_SCL		EQU	0x0	; out
_EE_SDA		EQU	0x1	; in/out
_NotSelectSegL	EQU	0x2	; out
_NotSelectSegH	EQU	0x3	; out
_IR		EQU	0x4	; in (active low level pulse at least 50mks)

_Init_A1	EQU	(1<<_IR)|(1<<_EE_SDA)
_Init_A2	EQU	(1<<_IR)

; PORTB
; LED
_TX1		EQU	0x7	; serial data out

_Init_B		EQU	0x00	; out

