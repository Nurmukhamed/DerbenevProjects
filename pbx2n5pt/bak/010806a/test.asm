			LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ALL & _WDT_OFF & _PWRTE_ON & _HS_OSC & _BODEN_OFF


PulseCount:	EQU	0x20
temp		EQU	0x21
_ME_ResetTime		EQU	D'120'	; 120*100ms = 12 sec
_NumberTimeoutTime	EQU	D'50'	; if modified then _NumberTimeout (word),

Test:
		MOVLW	D'0'
		MOVWF	PulseCount

; $$$
		INCF	PulseCount,w
		ADDLW	_NumberTimeoutTime
		SUBLW	_ME_ResetTime
		BTFSS	STATUS,C
		GOTO	CreateCallW01		; no delay
; delay
		ADDLW	0x01
		MOVWF	temp
		GOTO	$

; $$$
CreateCallW01:
		GOTO	$
		END
