;PIC 16F84
;--------- Constants -------------------
; Valid for SAMSUNG TV 5314M and VCR VK-320
; lower level is active
;TbeginLow	EQU	.198	; duration of lower level for the first pulse
;TbeginHigh	EQU	.185	; duration of upper level for the first pulse

;TLow		EQU	.28	; duration of lower level
;ThighL		EQU	.18	; duration of upper level for bit 'zero'
;ThighH		EQU	.66	; duration of upper level for bit 'one'
; Carrier parameters:
TCarrierLow	EQU	.10	; duration of low level for carrier pulse
TCarrierHigh	EQU	.15	; duration of high level for carrier pulse

; considering 30% possible distortions, here are allowable ranges:
;TlowRangeHigh	EQU	.28+8
;TlowRangeLow	EQU	.28-8
;ThighLRangeHigh	EQU	.18+5
;ThighLRangeLow	EQU	.18-5
;ThighHRangeHigh	EQU	.66+20
;ThighHRangeLow	EQU	.66-20

;------- Mode values: ------------
;_RawCodeLow		EQU	.1	; Processing low levels of IR signal
;_RawCodeHigh		EQU	.2	; Processing high levels of IR signal
;_DoNothing		EQU	.4	;

;---------------- Used By 'InKey' procedure -----------------
_MinKeyPressedTime	EQU	.9	; used for flatter suppressing

