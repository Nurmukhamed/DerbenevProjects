;------------------------- Pins descriptions ------------------------

; PORTA
_AN0			EQU	0x0
_AN1			EQU	0x1
_AN2			EQU	0x2
_AN3			EQU	0x3
;_NotButton		EQU	0x4
;_PA5			EQU	0x5	; for INTRC oscillator
_NotButton		EQU	0x5
_PA6			EQU	0x6	; for INTRC oscillator

_Init_A			EQU	(1<<_AN0)|(1<<_AN1)|(1<<_AN2)|(1<<_AN3)|(1<<_NotButton)|(1<<_PA6)	; for input

; PORTB
_NotIR_Det		EQU	0x0	;
_IR_Gen			EQU	0x1	;
_RX			EQU	0x2
_TX			EQU	0x3
_GreenLED_Multi		EQU	0x4
_NotAlarmOut		EQU	0x5
_RedLED_Multi		EQU	0x6
_EnableOut		EQU	0x7

_Init_B			EQU	(1<<_NotIR_Det)|(1<<_RX)

