;----------------- Pins descriptions --------------

; PORTA

_ConnectLines	EQU	0x5	; out
_DTMF_DET_Est	EQU	0x0	; in
_DTMF_DET_Ack	EQU	0x1	; out
_DTMF_DET_SD	EQU	0x2	; in
_OH_Out		EQU	0x3	; out
#if 0
; we'll use internal EEPROM
_EE_SCL		EQU	0x3	; out
_EE_SDA		EQU	0x4	; in/out
#endif

_Init_A		EQU	(1<<_DTMF_DET_Est)|(1<<_DTMF_DET_SD)

; PORTB

_RingDet	EQU	0x0	; in
_LLS		EQU	0x1	; in
_Tone2PBX	EQU	0x2	; out
_ToneDet	EQU	0x3	; in
_V60_On		EQU	0x4	; out
_TTX		EQU	0x5	; out
_TRX		EQU	0x6	; in
_RedLED		EQU	0x7	; out

_Init_B		EQU	(1<<_RingDet)|(1<<_LLS)|(1<<_ToneDet)|(1<<_TRX)

; PORTC

_PLS		EQU	0x0	; in
_C1		EQU	0x1	; in/out
_C2		EQU	0x2	; in/out
_C3		EQU	0x3	; in/out
_R1		EQU	0x4	; in/out
_R2		EQU	0x5	; in/out
_R3		EQU	0x6	; in/out
_R4		EQU	0x7	; in/out

_Init_C1	EQU	(1<<_PLS)|(1<<_C1)|(1<<_C2)|(1<<_C3)|(1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4)

