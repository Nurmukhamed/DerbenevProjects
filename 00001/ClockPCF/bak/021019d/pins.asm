;----------------- Pins descriptions --------------

; PORTA

_Bit0A			EQU	0x0	; in - not used
_Bit1A			EQU	0x1	; in - not used
_PCF_SCL		EQU	0x2	; out
_PCF_SDA		EQU	0x3	; in/out
_PCF_NotInt		EQU	0x4	; in
_Bit5A			EQU	0x5	; in - not used
_Init_A1		EQU	(1<<_Bit0A)|(1<<_Bit1A)|(1<<_PCF_SDA)|(1<<_PCF_NotInt)|(1<<_Bit5A)
_Init_A2		EQU	(1<<_Bit0A)|(1<<_Bit1A)|(1<<_PCF_NotInt)|(1<<_Bit5A)

; PORTB

_SelectButton		EQU	0x0	; in
_CorrectionButton	EQU	0x1	; in

_Bit2B			EQU	0x2	; in - not used

_DS1820			EQU	0x3	; in/out

#if 0
_NotSelect0		EQU	0x4	; out
_NotSelect1		EQU	0x5	; out
_NotSelect2		EQU	0x6	; out
_NotSelect3		EQU	0x7	; out
#else
_NotSelect0		EQU	0x6	; out
_NotSelect1		EQU	0x7	; out
_NotSelect2		EQU	0x4	; out
_NotSelect3		EQU	0x5	; out
#endif

_Init_B			EQU	(1<<_SelectButton)|(1<<_CorrectionButton)|(1<<_Bit2B)|(1<<_DS1820)
_Init_B1		EQU	(1<<_SelectButton)|(1<<_CorrectionButton)|(1<<_Bit2B)

; PORTC
; LED 7-segment indicator

_Init_C			EQU	0x00	; out
_SegmentH		EQU	0x7

