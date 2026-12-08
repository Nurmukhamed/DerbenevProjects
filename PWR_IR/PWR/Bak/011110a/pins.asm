;----------------- Pins descriptions --------------

; PORTA
_GreenLED	EQU	0x0	; out
_RedLED		EQU	0x1	; out
_Bit2		EQU	0x2	; in (not used here)
_ZeroDet	EQU	0x3	; in (active low level pulse at least 50mks)
_PowerData	EQU	0x4	; in (serial port for power levels data)

_Init_A		EQU	(1<<_ZeroDet)|(1<<_PowerData)|(1<<_Bit2)

; PORTB
_IR_Data	EQU	0x0	; infrared data input
_OUT0		EQU	0x1
_OUT1		EQU	0x2
_OUT2		EQU	0x3
_OUT3		EQU	0x4
_OUT4		EQU	0x5
_OUT5		EQU	0x6
_OUT6		EQU	0x7

_Init_B		EQU	(1<<_IR_Data)	; 

