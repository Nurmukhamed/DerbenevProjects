;----------------- Pins descriptions --------------

; PORTA

_DTMF_ACK	EQU	0x0	; out
_DTMF_SD	EQU	0x1	; in
; EEPROM pins
_EE_SCL		EQU	0x2	; out
_EE_SDA		EQU	0x3	; in/out

_PwrGood	EQU	0x4	; in

_Init_A		EQU	(1<<_EE_SDA)|(1<<_DTMF_SD)|(1<<_PwrGood)

; for some EEPROM operations
_Init_A1	EQU	(1<<_DTMF_SD)|(1<<_PwrGood)

; PORTB

_Sensor		EQU	0x0		; in

_TTX		EQU	0x1		; out
_TRX		EQU	0x2		; in
_StD		EQU	0x3		; in 	= DTMF presense signal
_RedLED		EQU	0x4		; out
_ToneGen	EQU	0x5		; out
_TX1		EQU	0x6		; out
_RX1		EQU	0x7		; in
_Init_B		EQU	(1<<_Sensor)|(1<<_RX1)|(1<<_TRX)|(1<<_StD)

