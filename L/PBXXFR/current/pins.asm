;------------------------- Pins descriptions ------------------------

; PORTA
_AN0			EQU	0x0
_RingDet		EQU	0x1	; Active LOW
_VrefMinus		EQU	0x2
_VrefPlus		EQU	0x3
_Est			EQU	0x4	; in (DTMF presense)
_RECLED			EQU	0x5

_Init_A			EQU	(1<<_AN0)|(1<<_RingDet)|(1<<_VrefMinus)|(1<<_VrefPlus)|(1<<_Est)|(1<<_RECLED)		; for input

; PORTB
_DTMF_SD		EQU	0x0	; DTMF data
_BUSY_Det		EQU	0x1
_OH_Out			EQU	0x2
_ActLED			EQU	0x3	; 
_R1			EQU	0x4
_R2			EQU	0x5
_R3			EQU	0x6
_R4			EQU	0x7

_Init_B			EQU	(1<<_DTMF_SD)|(1<<_BUSY_Det)

; PORTC
_DTMF_ACK		EQU	0x0	; DTMF ack
_C1			EQU	0x1
_C2			EQU	0x2
_C3			EQU	0x3
_PCF_SCL		EQU	0x4
_PCF_SDA		EQU	0x5
_HW_TX			EQU	0x6	; HW TX port
_TTX			EQU	_HW_TX
_HW_RX			EQU	0x7	; HW RX port
_TRX			EQU	_HW_RX

_Init_C			EQU	(1<<_PCF_SDA)|(1<<_HW_TX)|(1<<_HW_RX)

;--------------------------------------------------------------------
; PORTD
; Addresses for ISD1420 voice chip
;_A0			EQU	0x0
;_A1			EQU	0x1
;_A2			EQU	0x2
;_A3			EQU	0x3
;_A4			EQU	0x4
;_A5			EQU	0x5
;_A6			EQU	0x6
;_A7			EQU	0x7

_Init_D			EQU	0x00	; out

; PORTE
_NotREC			EQU	0x0	; RECORD (active LOW)
_NotPLAYE		EQU	0x1	; PLAY - edge activated (active LOW)
_NotPLAYL		EQU	0x2	; PLAY - level activated (active LOW)

_Init_E			EQU	0x00	; out

