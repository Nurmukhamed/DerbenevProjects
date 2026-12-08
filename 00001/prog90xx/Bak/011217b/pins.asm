;----------------- Pins descriptions --------------

; PORTA
_RedLED		EQU	0x0	; out
_YellowLED	EQU	0x1	; out
_GreenLED	EQU	0x2	; out
_TX		EQU	0x3	; out
_RX		EQU	0x4	; in
_NotPWR_Good	EQU	0x5	; in

_Init_A		EQU	(1<<_RX)|(1<<_NotPWR_Good)

; PORTB
_CS0		EQU	0x0	; out
_SO0		EQU	0x1	; in
_SI0		EQU	0x2	; out
_SCK0		EQU	0x3	; out
_CS1		EQU	0x4	; out
_SO1		EQU	0x5	; in
_SI1		EQU	0x6	; out
_SCK1		EQU	0x7	; out

_Init_B		EQU	(1<<_SO0)|(1<<_SO1)

; PORTÑ
_CS2		EQU	0x0	; out
_SO2		EQU	0x1	; in
_SI2		EQU	0x2	; out
_SCK2		EQU	0x3	; out
_Bit4		EQU	0x4	; not used (in)
_Bit5		EQU	0x5	; not used (in)
_Bit6		EQU	0x6	; not used (in)
_Bit7		EQU	0x7	; not used (in)

_Init_C		EQU	(1<<_SO2)|(1<<_Bit4)|(1<<_Bit5)|(1<<_Bit6)|(1<<_Bit7)

; PORTD
_EE_NOT_CS	EQU	0x0	; out
_EE_NOT_SK	EQU	0x1	; out
_EE_DI		EQU	0x2	; out
_EE_DO		EQU	0x3	; in
_EE_RDY		EQU	0x4	; in
_EE_NOT_WC	EQU	0x5	; out
_Power3V	EQU	0x7	; out

_Init_D		EQU	(1<<_EE_DO)|(1<<_EE_RDY)

; PORTE
_SelectButton	EQU	0x0	; in
_PlusButton	EQU	0x1	; in
_MinusButton	EQU	0x2	; in

_Init_E		EQU	(1<<_SelectButton)|(1<<_PlusButton)|(1<<_MinusButton)

