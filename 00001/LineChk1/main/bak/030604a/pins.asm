;----------------- Pins descriptions -----------------

; PORTA
_AN0		EQU	0x0
_AN1		EQU	0x1
_VR_Minus	EQU	0x2
_VR_Plus	EQU	0x3
_Busy		EQU	0x4
_EnableBusyDet	EQU	0x5	; enable busy tone detection

_Init_A		EQU	(1<<_AN0)|(1<<_AN1)|(1<<_VR_Minus)|(1<<_VR_Plus)|(1<<_Busy)	; for input

; PORTB
_PCF_INT	EQU	0x0
_CP0		EQU	0x1
_CP1		EQU	0x2
_CP2		EQU	0x3
_CP3		EQU	0x4
_CP4		EQU	0x5
_CP5		EQU	0x6
_CP6		EQU	0x7

_Init_B		EQU	(1<<_PCF_INT)

; PORTC
_STR		EQU	0x0
_NotButton	EQU	0x1
_DAT		EQU	0x2
_PCF_SCL	EQU	0x3
_PCF_SDA	EQU	0x4
_Speaker	EQU	0x5
_TTX		EQU	0x6
_TRX		EQU	0x7

_Init_C1	EQU	(1<<_NotButton)|(1<<_PCF_SDA)|(1<<_TRX)

