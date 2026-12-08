;----------------- Pins descriptions --------------

; PORTA

_ModeButton	EQU	0x0	; in
_SpeedButton	EQU	0x1	; in
_NotInversion	EQU	0x2	; in

_RedLED		EQU	0x3	; out

_Init_A		EQU	(1<<_ModeButton)|(1<<_SpeedButton)|(1<<_NotInversion)

; PORTB

_Out0		EQU	0x0		; out
_Out1		EQU	0x1		; out
_Out2		EQU	0x2		; out
_Out3		EQU	0x3		; out

_Init_B		EQU	0x00	; out


