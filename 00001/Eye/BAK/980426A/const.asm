;PIC 16F84
;--------- Constants -------------------
_LEDTimeoutG	EQU	0
_LEDTimeoutH	EQU	0 ;.3
_LEDTimeoutL	EQU	1
;--------- For self-test charge/discharge -------------------
_TestTimeoutG	EQU	0
_TestTimeoutH	EQU	.50
_TestTimeoutL	EQU	0

;--------- Time for displaying Charge value -------------------
_LEDTimeoutG_CH	EQU	0
_LEDTimeoutH_CH	EQU	.10
_LEDTimeoutL_CH	EQU	0

;--------- Time for displaying '--' sign -------------------
_MinusTimeoutG	EQU	0
_MinusTimeoutH	EQU	.3
_MinusTimeoutL	EQU	0

;---------- Error Codes ------------------
_DischargeCounterOverflow	EQU	.0
_ChargeCounterOverflow		EQU	.1
_StateError			EQU	.2
_DivideByZero			EQU	.3

