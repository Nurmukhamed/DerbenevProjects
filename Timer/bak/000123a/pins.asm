;----------------- Pins descriptions --------------

;Port_A

_Init_A1		EQU	B'00011000'
_Init_A2		EQU	B'00011011'
_SelectH		EQU	.0
_SelectL		EQU	.1
_OutputSignal		EQU	.2

_PlusButton		EQU	.0	; increment time setting
_MinusButton		EQU	.1	; decrement time setting
_StartButton		EQU	.3	; Start time countdown button
_StopButton		EQU	.4	; Stop timer

;Port_B
_LED_Data	EQU	Port_B	; out (0..7=A..H)

_Init_B1		EQU	B'00000000'

