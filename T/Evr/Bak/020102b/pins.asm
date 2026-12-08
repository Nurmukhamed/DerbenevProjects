;----------------- Pins descriptions --------------

; Port_A
_Init_A		EQU	B'11100000'
_CodedSignal	EQU	0x0	; not used for functionality
_NotUsed1	EQU	0x1	; not used for functionality
_PositiveSignal	EQU	0x2	; not used for functionality
_TTX		EQU	0x3	; not used for functionality
_EnableOSC	EQU	0x4

; Port_B
_Init_B		EQU	B'10000001'
_InputSignal	EQU	0x0		; used indirectly
; RB0 and RB7 connected together
_Select0	EQU	0x3
_Select1	EQU	0x6
_ARU_K0		EQU	0x1
_DCC_S0		EQU	0x2
_DCC_S1		EQU	0x5
_ARU_K1		EQU	0x4

; AGC functionality
; 		charge		correction
; _ARU_K0	0		1
; _ARU_K1	1		0

; DC comp. restore
;		NC	charge	correction
; _DCC_S0	1	0	1
; _DCC_S1	1	1	0

; Switching
;		non-inv	non-inv	inv	DC-corr
; _Select0	0	0	1	1
; _Select1	0	1	0	1

