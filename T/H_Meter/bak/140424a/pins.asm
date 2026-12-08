;------------------------- Pins descriptions ------------------------

; PORTA
_ADC_IN		EQU	0x0	; ==ICSPDAT
_VREF		EQU	0x1	; not used == ICSPCLK
_NotOE		EQU	0x2	; enable output for display
_PA3            EQU	0x3
_Button1	EQU	0x4
;_PA5		EQU	0x5
_Relay		EQU	0x5

_Init_A		EQU	(1<<_VREF)|(1<<_PA3)|(1<<_ADC_IN)|(1<<_Button1)	; for input

; PORTC
_DATA		EQU	0x0
_LE		EQU	0x1
_CLK		EQU	0x2
_PC3		EQU	0x3	; not used /out
_RELAY_LOW	EQU	0x4
_RELAY_HIGH	EQU	0x5

_Init_C		EQU	0x00
