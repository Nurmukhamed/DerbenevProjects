;--------------------------------------------------------------------
_EE_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
_LED_CounterOn		EQU	0x00FF
_LED_CounterOff		EQU	0xFFFF

;--------------------------------------------------------------------
; the more value the lonter setup time 
_PowerCounterDelay	EQU	D'5'

;--------------------------------------------------------------------
_ButtonEnable		EQU	0x05	; 0x01..0xFF the more value the longer regulation time

_ButtonInactiveTimeout	EQU	D'10'*D'100' ; in 10ms intervals - time to exit to MainMode
;_ButtonConfigTimeout	EQU	D'2'*D'100' ; in 10ms intervals	- time to enter RegulatingMode

_StartingModeTimeout	EQU	D'3'*D'100' ; in 10ms intervals	- time to enter RegulatingMode


_MinimumPowerLevel	EQU	D'5'

