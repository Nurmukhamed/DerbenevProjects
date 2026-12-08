;--------------------------------------------------------------------
; Error codes:
_EE_NoAckError		EQU	0x01
_EE_PollingError	EQU	0x02

;--------------------------------------------------------------------
_EE_Size128		EQU	D'16384'	; 128Kbit/8
_EE_PageSize		EQU	D'64'		; for 17LV65/128/256
_EE_Pages		EQU	D'256'		; number of pages for 17LV128
;_xx			EQU	LOG(_EE_PageSize)/LOG(2)

