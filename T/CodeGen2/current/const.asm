;
;-------------- Constants -------------------
;
_MaxBadPackets	EQU	0x05
; AGC functionality
; 		charge		correction	nc
; _ARU_K0	0		1		1
; _ARU_K1	1		0		1
_AGC_Charge	EQU	(1<<_ARU_K1)
_AGC_Correction	EQU	(1<<_ARU_K0)
_AGC_NC		EQU	(1<<_ARU_K0)|(1<<_ARU_K1)

; DC comp. restore
;		NC	charge	correction
; _DCC_S0	1	0	1
; _DCC_S1	1	1	0
_DCC_NC		EQU	(1<<_DCC_S0)|(1<<_DCC_S1)
_DCC_Charge	EQU	(1<<_DCC_S1)
_DCC_Correction	EQU	(1<<_DCC_S0)

; Switching
;		non-inv	non-inv	inv	DC-corr
; _Select0	0	0	1	1
; _Select1	0	1	0	1
_SW_NI1		EQU	0x00
_SW_NI		EQU	(1<<_Select1)
_SW_I		EQU	(1<<_Select0)
_SW_DC_Corr	EQU	(1<<_Select0)|(1<<_Select1)

