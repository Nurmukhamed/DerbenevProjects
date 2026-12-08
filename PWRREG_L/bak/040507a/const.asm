;--------------------------------------------------------------------
_LED_CounterOn		EQU	0x0010
_LED_CounterOff		EQU	0xFFFF

;--------------------------------------------------------------------
_ButtonEnable		EQU	0x06	; 0x01..0xFF the more value the longer regulation time

_ButtonInactiveTimeout	EQU	D'10'*D'100' ; in 10ms intervals - time to exit to MainMode
_ButtonConfigTimeout	EQU	D'3'*D'100' ; in 10ms intervals	- time to enter RegulatingMode

