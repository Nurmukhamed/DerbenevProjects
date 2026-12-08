;PIC 16F84
;--------- Constants -------------------

; Error Codes

_StateError		EQU	.1
_OutOfRangeError	EQU	.2
_GetLineStatusError	EQU	.3

; Line Status values:
_LineDisconnected	EQU	.1	; Zero voltage
_Talk			EQU	.2	; Low Voltage
_Free			EQU	.3	; High Voltage

;------------- Timing Constants ----------------
_MainCycleTimeoutG	EQU	.0
_MainCycleTimeoutH	EQU	.20
_MainCycleTimeoutL	EQU	.0

