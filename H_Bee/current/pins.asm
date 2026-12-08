;------------------------- Pins descriptions ------------------------

; PORTA
_RA0			EQU	0x0	; AN0
_VREF			EQU	0x3

_NotPowerButton		EQU	0x7
_NotSelectButton	EQU	0x6

_Init_A			EQU	(1<<_RA0)|(1<<_VREF)|(1<<_NotPowerButton)|(1<<_NotSelectButton)	; for input

; PORTB
_LED_DS			EQU	0x0
_LED_SH			EQU	0x1
_LED_ST			EQU	0x2
_PWM			EQU	0x3
_LED_SEL0		EQU	0x4	;
_LED_SEL1		EQU	0x5	; 
_LED_SEL2		EQU	0x6	; ==ICSP_CLK
_PB_Test		EQU	0x7
;_ICSP_DAT		EQU	0x7

_Init_B			EQU	0x00	;|(1<<_ICSP_CLK)|(1<<_ICSP_DAT)
