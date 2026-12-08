;----------------- Pins descriptions -----------------

; PORTA
_PA_PD1			EQU	0x0	; out
_PA_BTN			EQU	0x1	; in
_PA_STATUS_LED		EQU	0x2	; out
_PA3			EQU	0x3	; not used
_PA_T0CKI		EQU	0x4	; TMR0IN
_PA_DIRECTION		EQU	0x5	; DIRECTION (in)

_Init_A			EQU	(1<<_PA_BTN)|(1<<_PA_T0CKI)|(1<<_PA_DIRECTION)		; for input

; PORTB
_PB_MEM_BTN		EQU	0x0
_PB_MINUS_BTN		EQU	0x1
_PB_PLUS_BTN		EQU	0x2
_PB_MENU_BTN		EQU	0x3

_Init_B			EQU	0x00	; out
_Init_B_BTN		EQU	(1<<_PB_MEM_BTN)|(1<<_PB_MINUS_BTN)|(1<<_PB_PLUS_BTN)|(1<<_PB_MENU_BTN)

; PORTC
_PC_SA0			EQU	0x0	; out
_PC_SA1			EQU	0x1	; out
_PC_SA2			EQU	0x2	; out
_PC_MS_EN		EQU	0x3	; out
_PC_LE			EQU	0x4	; out
_PC5			EQU	0x5	; not used
_PC6			EQU	0x6	; not used
_PC7			EQU	0x7	; not used

_Init_C			EQU	0x00

;--------------------------------------------------------------------
