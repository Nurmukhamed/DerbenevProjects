;----------------- Pins descriptions -----------------

; PORTA
_Select3		EQU	0x0	; out
_Select2		EQU	0x1	; out
_Select1		EQU	0x2	; out
_Select0		EQU	0x3	; out
_ModeButton		EQU	0x4	; in
_StartButton		EQU	0x5	; always in (MCLR pin)
_Init_A		EQU	(1<<_ModeButton)|(1<<_StartButton)	; for input

; PORTB
; LED (HGFEDCBA)
_Init_B		EQU	0x00		; out

