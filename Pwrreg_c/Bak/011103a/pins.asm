;----------------- Pins descriptions --------------

; PORTA
_RedLED		EQU	0x0	; out
_SCL		EQU	0x2	; out
_SDA		EQU	0x3	; in/out
_ZeroDet	EQU	0x4	; in

_Init_A1	EQU	(1<<_ZeroDet)|(1<<_SDA)
_Init_A2	EQU	(1<<_ZeroDet)

; PORTB
_SD_IO		EQU	0x0
_OUT0		EQU	0x1
_OUT1		EQU	0x2
_OUT2		EQU	0x3
_OUT3		EQU	0x4
_OUT4		EQU	0x5
_OUT5		EQU	0x6
_OUT6		EQU	0x7

_Init_B		EQU	(1<<_SD_IO)	; 


