;----------------- Pins descriptions -----------------

; PORTA
_GreenLED		EQU	0x0
_RedLED			EQU	0x1
_FreqSelectButton	EQU	0x2
_Enable			EQU	0x3
;_PA4			EQU	0x4

_Init_A			EQU	(1<<_FreqSelectButton)|(1<<_Enable)	; for input

; PORTC
_PlusButton		EQU	0x0
_MinusButton		EQU	0x1
_PowerupEnable		EQU	0x2
_InvertedOutput		EQU	0x3
_NotOut0		EQU	0x4
_NotOut1		EQU	0x5

_Init_C			EQU	(1<<_PlusButton)|(1<<_MinusButton)|(1<<_PowerupEnable)|(1<<_InvertedOutput)

