;------------------------- Pins descriptions ------------------------

; PORTA
_ADC_IN		EQU	0x0
_VREF		EQU	0x1
_PA_OE		EQU	0x2
_PA3            EQU	0x3
_Button1	EQU	0x4
;_PA5		EQU	0x5	; not used

_Init_A		EQU	(1<<_VREF)|(1<<_PA3)|(1<<_ADC_IN)|(1<<_Button1)	; for input

; PORTC
_PC_SDI		EQU	0x0
_PC_LE		EQU	0x1
_PC_CLK		EQU	0x2
_PC_BarMode	EQU	0x3
_Init_C		EQU	(1<<_PC_BarMode)
