;----------------- Pins descriptions --------------

; Port_A
_Init_A		EQU	B'11110001'	;B'11100000'
_InputSignal	EQU	0x0	; input
_Strobe		EQU	0x1
_Line		EQU	0x2
_StrobeIn	EQU	0x3

; Port_B
_Init_B		EQU	B'01111111'
_OutSignal	EQU	0x0		; used indirectly
; RB0 and RB7 connected together
_Select0	EQU	0x3
_Select1	EQU	0x6
_ARU_K0		EQU	0x1
_DCC_S0		EQU	0x2
_DCC_S1		EQU	0x5
_ARU_K1		EQU	0x4


