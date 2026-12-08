;--------------------------------------------------------------------
_LED_OnTime05		EQU	D'2'-1		; in 100-ms intervals
_LED_OffTime05		EQU	D'8'-1		; in 100-ms intervals

_LED_OnTime10		EQU	D'5'-1		; in 100-ms intervals
_LED_OffTime10		EQU	D'5'-1		; in 100-ms intervals

#if 0
; for testing
_Timeout05min		EQU	D'3'*D'10'-1	; in 100-ms intervals
_Timeout10min		EQU	D'6'*D'10'-1	; in 100-ms intervals
#else
_Timeout05min		EQU	D'300'*D'10'-1	; in 100-ms intervals
_Timeout10min		EQU	D'600'*D'10'-1	; in 100-ms intervals
#endif
