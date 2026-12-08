;----------------- Pins descriptions -----------------

; PORTA
_PA0			EQU	0x0
_PA1_SelectButton	EQU	0x1
_PA2_StartStopButton	EQU	0x2
;_PA3			EQU	0x3
;_PA4			EQU	0x4

_Init_A			EQU	(1<<_PA1_SelectButton)|(1<<_PA2_StartStopButton)	; for input
                   
; PORTC
_PC0_FreqOut		EQU	0x0
_PC1_WorkingLED		EQU	0x1
_PC2_F1_LED		EQU	0x2
_PC3_F2_LED		EQU	0x3
_PC4_F3_LED		EQU	0x4
_PC5_NotUsed		EQU	0x5

_Init_C			EQU	0x00

