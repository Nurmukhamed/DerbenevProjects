;PIC 16F84
;--------- Constants -------------------
TalkTimeout	EQU	.900 ;.1800	; 1hour=3600 seconds ; 1unit is appx 2sec.
_TalkTimeoutH	EQU	(TalkTimeout>>8)
_TalkTimeoutL	EQU	TalkTimeout & 0ffh

;------ NumberOfChannels ------
_NumberOfChannels	EQU	.11

; Error Codes

_StateError			EQU	.1
_OutOfRangeError		EQU	.2
_GetLineStatusError		EQU	.3
_TalkTimeOverflow		EQU	.4
_IntegrityError			EQU	.5

;------------------------
_CheckValue1:		EQU	0ABh

; Line Status values:
_LineDisconnected	EQU	.1	; Zero voltage
_Talk			EQU	.2	; Low Voltage
_Free			EQU	.3	; High Voltage
_HardwareError		EQU	.4	; this state normally should never occur

;------------- Timing Constants ----------------
_MainCycleTimeoutG	EQU	.0
_MainCycleTimeoutH	EQU	.0
_MainCycleTimeoutL	EQU	.7

_FlashTimeoutG	EQU	.0
_FlashTimeoutH	EQU	.10
_FlashTimeoutL	EQU	.0

