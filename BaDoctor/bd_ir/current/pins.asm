;----------------- Pins descriptions --------------

; PORTA
_TX1		EQU	0x0	; serial data output
_RedLED		EQU	0x1	; out
_IR_Data	EQU	0x5	; in (always IN)-active low level pulse at least 50mks

_Init_A		EQU	(1<<_IR_Data)

; PORTB
; not used
_Init_B		EQU	0xFF	; in

