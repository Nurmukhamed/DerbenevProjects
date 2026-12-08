;----------------- Pins descriptions -----------------

; PORTA
_ReadyLED		EQU	0x0
_ErrorSrcLED		EQU	0x1
_ErrorDstLED		EQU	0x2
_Button			EQU	0x3
_BusyLED		EQU	0x4

_Init_A		EQU	(1<<_Button)	; for input

; PORTC
_PC0			EQU	0x0	; 
_EE_CS			EQU	0x1	; 
_EE_SK			EQU	0x2	; common for both EEPROMS
_EE_DAT			EQU	0x3	; common for both EEPROMS
;_NotVccEN		EQU	0x4
_PC5			EQU	0x5	; Not used

_Init_C			EQU	0x00	; out


