;----------------- Pins descriptions --------------

; PORTA

_LS3		EQU	0x0		; in
_TN3		EQU	0x1		; out
_TX3		EQU	0x2		; out
_RX3		EQU	0x3		; in
_RedLED		EQU	0x4		; out
_Init_A		EQU	(1<<_LS3)|(1<<_RX3)

; PORTB
_DATA		EQU	0x0		; in
_SYNC		EQU	0x7		; in

;_TX2		EQU	0x2		; out
;_RX2		EQU	0x3		; in
;_LS1		EQU	0x4		; in
;_TN1		EQU	0x5		; out
_TX1		EQU	0x6		; out
;_RX1		EQU	0x7		; in
_Init_B		EQU	0xFF	;(1<<_LS1)|(1<<_RX1)|(1<<_LS2)|(1<<_RX2)

#if PIC16F877
; PORTC
_TTX		EQU	0x6		; out
_TRX		EQU	0x7		; in
_Init_C		EQU	(1<<_TRX)
#endif

