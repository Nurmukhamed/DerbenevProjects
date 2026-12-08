;----------------- Pins descriptions --------------

; Port_A
;_CodedSignal	EQU	0x0	; not used for functionality
;_NotUsed1	EQU	0x1	; not used for functionality
;_PositiveSignal	EQU	0x2	; not used for functionality
_PA0		EQU	0x0	; in
_PA1		EQU	0x1	; out
_PA2		EQU	0x2	; out
_PA3		EQU	0x3	; out
_PA4		EQU	0x4	; out
_InitA		EQU	(1<<0x7)|(1<<0x6)|(1<<0x5)|(1<<_PA0)	; 1==in

; Port_B
_InitB		EQU	B'10000001'
_InputSignal	EQU	0x0		; used indirectly
; RB0 and RB7 connected together
;_Select0	EQU	0x3
;_Select1	EQU	0x6
;_ARU_K0		EQU	0x1
;_ARU_S0		EQU	0x2
;_ARU_S1		EQU	0x5
;_ARU_K1		EQU	0x4

