;----------------- Pins descriptions --------------

;Port_A
; Register select for LCD
_RS		EQU	0	; out

; Read/Write for LCD
_RW		EQU	1	; out
; bits 0,1,2 are used for keyboard polling as well

; Enable signal for LCD
_E		EQU	3	; out

_Init_A		EQU	B'00000000'	; everything's set to Out

;Port_B
_LED_Data	EQU	Port_B	; in/out (RB7..RB4 equal DB7..DB4 for LCD)

Port9		EQU	Port_B
_Speaker	EQU	1	; out (Speaker)
_GreenLEDon	EQU	2	; out (Green LED indicator)
_RedLEDon	EQU	3	; out (Red LED indicator)

_Init_B0	EQU	B'00000000'	; for Out
_Init_B1	EQU	B'11110000'	; when In for LED Data

; Other
_BF		EQU	7	; busy bit of LCD status register

