;------------------------- Pins descriptions ------------------------

; PORTA
_VoltageControlOut	EQU	0x0	; in
_VoltageControlIn	EQU	0x1	; in
_PA2			EQU	0x2
_PA3			EQU	0x3
_PA4			EQU	0x4

_Init_A			EQU	(1<<_VoltageControlOut)|(1<<_VoltageControlIn)	; for input

; PORTB
_NotStartButton		EQU	0x0	; in
_NotStopButton		EQU	0x1	; in
_PB2			EQU	0x2	; out - not used
_PWM_Out		EQU	0x3	; out - do not change (need 0x3)
_PB4			EQU	0x4	; out - not used
_WorkingLED		EQU	0x5	; out
_PauseLED		EQU	0x6	; out
_Speaker		EQU	0x7	; out

_Init_B			EQU	(1<<_NotStartButton)|(1<<_NotStartButton)
