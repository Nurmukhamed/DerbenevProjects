;----------------- Pins descriptions --------------

; PORTA

_DTMF_ACK	EQU	0x0	; out
_DTMF_SD	EQU	0x1	; in
; EEPROM pins
_EE_SCL		EQU	0x2	; out
_EE_SDA		EQU	0x3	; in	(out during programming)

_LS		EQU	0x4	; in

_Init_A		EQU	(1<<_EE_SDA)|(1<<_LS)|(1<<_DTMF_SD)

; for EEPROM writing
;_Init_A1	EQU	(1<<_EE_DO)|(1<<_EE_SK)|(1<<_EE_DI)|(1<<_LS)

; PORTB

_CP		EQU	0x0		; in - not currently used

_TTX		EQU	0x1		; out
_TRX		EQU	0x2		; in
_StD		EQU	0x3		; in 	= DTMF presense signal
_RedLED		EQU	0x4		; out
_TN1		EQU	0x5		; out
_TX1		EQU	0x6		; out
_RX1		EQU	0x7		; in
_Init_B		EQU	(1<<_CP)|(1<<_RX1)|(1<<_TRX)|(1<<_StD)
; for DTMF reception
_Init_B1	EQU	(1<<_CP)|(1<<_RX1)|(1<<_TRX)|(1<<_StD)|(1<<_RedLED)

#if PIC16F877
_Init_C		EQU	0xFF	; all in
; PORTD
; LED data (active 0)
; bits 0..6 = A..G
_Init_D		EQU	0x00		; out
#endif

