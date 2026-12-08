;----------------- Pins descriptions --------------

;Port_A

_Init_A1		EQU	B'00000000'
#if TestBoard
_NumberOfChannels	SET	3
; A0..A2 - Select output register
_EnableOutputL		EQU	.3
#else
_NumberOfChannels	SET	.10
; A0..A3 - Select output register
_EnableOutputL		EQU	.4
#endif

_Init_A2		EQU	B'00000011'

_PlusButton		EQU	.0	; select next digit
#if MinusButtonSupport
_MinusButton		EQU	.1	; select previous digit
_SetButton		EQU	.2	; set (increment) currently selected digit
#else
_SetButton		EQU	.1	; set (increment) currently selected digit
#endif

;Port_B
_LED_Data		EQU	PORTB	; out (0..7=A..H)

_Init_B1		EQU	B'00000000'

