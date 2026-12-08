;----------------- Pins descriptions --------------

; PORTA

; EEPROM pins
_EE_CS		EQU	0x0	; out
_EE_SK		EQU	0x1	; out
_EE_DI		EQU	0x2	; out
_EE_DO		EQU	0x3	; in

_RedLED		EQU	0x4		; out
_Init_A		EQU	(1<<_EE_DO)

; for DTMF reception
_Init_A1	EQU	(1<<_EE_DO)|(1<<_EE_SK)|(1<<_EE_DI)|(1<<_RedLED)

; PORTB
_CP		EQU	0x0		; in
_TTX		EQU	0x1		; out
_TRX		EQU	0x2		; in
_StD		EQU	0x3		; in 	= DTMF presense signal
_LS1		EQU	0x4		; in
_TN1		EQU	0x5		; out
_TX1		EQU	0x6		; out
_RX1		EQU	0x7		; in
_Init_B		EQU	(1<<_CP)|(1<<_LS1)|(1<<_RX1)|(1<<_TRX)|(1<<_StD)

#if PIC16F877
_Init_C		EQU	0xFF	; all in
; PORTD
; LED data (active 0)
; bits 0..6 = A..G
_Init_D		EQU	0x00		; out
#endif

