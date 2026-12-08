;--------------------------------------------------------------------
; Constants

_EE_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
_LED_CounterOn		EQU	0x00FF
_LED_CounterOff		EQU	0xFFFF

_ButtonEnable		EQU	0x06	; 0x01..0xFF the more value the longer regulation time
_ButtonInactiveTimeout	EQU	D'10'*D'100' ; in 10ms intervals - time to exit to MainMode
_StartingModeTimeout	EQU	D'3'*D'100' ; in 10ms intervals	- time to enter RegulatingMode

CR			EQU	0x0D
LF			EQU	0x0A

;--------------------------------------------------------------------
; the more value the lonter setup time 
_PowerCounterDelay	EQU	D'5'

;--------------------------------------------------------------------
_MinimumPowerLevel	EQU	D'5'

