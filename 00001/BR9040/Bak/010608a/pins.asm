;----------------- Pins descriptions -----------------

; PORTA
; 
_ER_NOT_CS	EQU	0x0	; out
_ER_SO		EQU	0x1	; in
_GreenLED	EQU	0x2	; out
_TTX		EQU	0x3	; out
_TRX		EQU	0x4	; in

_Init_A		EQU	(1<<_ER_SO)|(1<<_TRX)	; for input

; PORTB
_ER_SCK		EQU	0x0	; out
_ER_SI		EQU	0x1	; out

#if AT93LC46
_EE_CS	EQU	0x2	; out
_EE_SK	EQU	0x3	; out
_EE_DI		EQU	0x4	; out
_EE_DO		EQU	0x5	; in
_Init_B		EQU	(1<<_EE_DO)	; in
#else
_EE_NOT_CS	EQU	0x2	; out
_EE_NOT_SK	EQU	0x3	; out
_EE_DI		EQU	0x4	; out
_EE_DO		EQU	0x5	; in
_EE_NOT_WC	EQU	0x6	; out
_EE_RDY		EQU	0x7	; in
_Init_B		EQU	(1<<_EE_DO)|(1<<_EE_RDY)	; in
#endif


