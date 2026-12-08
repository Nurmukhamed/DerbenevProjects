;----------------- Pins descriptions --------------

; PORTA

_DTMF_ACK	EQU	0x0	; out (DTMF clock)
_DTMF_SD	EQU	0x1	; in (DTMF data)

_EE_SCL		EQU	0x2	; out EE clock
_EE_SDA		EQU	0x3	; in/out EE data
_LS		EQU	0x4	; in
_SPK		EQU	0x5	; out

_Init_A1	EQU	(1<<_DTMF_SD)|(1<<_LS)	; PIC to EE
_Init_A2	EQU	(1<<_DTMF_SD)|(1<<_LS)|(1<<_EE_SDA)	; EE to PIC

; PORTB
_StD		EQU	0x0	; in
_RingOn		EQU	0x1	; out
_Tone		EQU	0x2	; out
_RedLED		EQU	0x3	; out
_A		EQU	0x4	; out
_B		EQU	0x5	; out
_C		EQU	0x6	; out
_D		EQU	0x7	; out

_Init_B		EQU	(1<<_StD)

; PORTC
; LED segment L
_Init_C		EQU	0x00	; out

; PORTD
; LED segment H
_Init_D		EQU	0x00	; out

; PORTE

_SelectButton	EQU	0x0	; in
_PlusButton	EQU	0x1	; in
_MinusButton	EQU	0x2	; in

_Init_E		EQU	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)
