;----------------- Pins descriptions -----------------

; PORTA
_LED			EQU	0x0
_PA1			EQU	0x1
_FreqSelectButton	EQU	0x2
_Disable		EQU	0x3
;_PA4			EQU	0x4

_Init_A			EQU	(1<<_PA1)|(1<<_FreqSelectButton)|(1<<_Disable)	; for input

; PORTC
_PC0			EQU	0x0
_PC1			EQU	0x1
_PC2			EQU	0x2
_PC3			EQU	0x3
_NotOut0		EQU	0x4
_NotOut1		EQU	0x5

_Init_C			EQU	(1<<_PC0)|(1<<_PC1)|(1<<_PC2)|(1<<_PC3)

