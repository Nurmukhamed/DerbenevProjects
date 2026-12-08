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
_LEDTimeoutH_CH	EQU	.5
_LEDTimeoutL_CH	EQU	0

;--------- Time for displaying '--' sign -------------------
_MinusTimeoutG	EQU	0
_MinusTimeoutH	EQU	.1
_MinusTimeoutL	EQU	0

;--------- Time for full discharge of the capacitor -------------------
_DischargeTimeoutG	EQU	0
_DischargeTimeoutH	EQU	.5
_DischargeTimeoutL	EQU	0

;---------- Error Codes ------------------
_DischargeCounterOverflow	EQU	.0
_ChargeCounterOverflow		EQU	.1
_StateError			EQU	.2
_DivideByZero			EQU	.3
_OutOfRange			EQU	.4
_MpyOverflow			EQU	.5

;----------- Display range [00.99] ---------------
_DisplayRangeLow		EQU	.10
_DisplayRangeHigh		EQU	.80


