;------------------------- Pins descriptions ------------------------

; PORTA
_T_SENSOR0_IO	EQU	0x0
_T_SENSOR1_IO	EQU	0x1
_PA2		EQU	0x2	; not used
_ActLED		EQU	0x3
_PA4		EQU	0x4	; not used

_Init_A		EQU	(1<<_T_SENSOR0_IO)|(1<<_T_SENSOR1_IO)	; for input

; PORTB
_T_SENSOR2_IO	EQU	0x0
_TERM_RX	EQU	0x1	; Hardware serial port RX pin
_TERM_TX	EQU	0x2	; Hardware serial port TX pin
_T_SENSOR3_IO	EQU	0x3
_T_SENSOR4_IO	EQU	0x4
_T_SENSOR5_IO	EQU	0x5
_T_SENSOR6_IO	EQU	0x6
_T_SENSOR7_IO	EQU	0x7

_Init_B		EQU	(1<<_T_SENSOR2_IO)|(1<<_TERM_RX)|(1<<_TERM_TX)|(1<<_T_SENSOR3_IO)|(1<<_T_SENSOR4_IO)|(1<<_T_SENSOR5_IO)|(1<<_T_SENSOR6_IO)|(1<<_T_SENSOR7_IO)
