;--------------------------------------------------------------------
_DefaultMinVoltage	EQU	D'170'	;D'170'
_DefaultMaxVoltage	EQU	D'260'

;--------------------------------------------------------------------
_LowThresholdMin	EQU	D'140'
_LowThresholdMax	EQU	D'218'	;D'218'
_HighThresholdMin	EQU	D'222'	;D'222'
_HighThresholdMax	EQU	D'275'

;--------------------------------------------------------------------
_DefaultTimeToOff	EQU	D'6'
_TimeToOffMin		EQU	D'5'
_TimeToOffMax		EQU	D'600'

;--------------------------------------------------------------------
; for timing interval for too high/low voltage
;_IntervalCounterValueHigh	EQU	D'1'
;_IntervalCounterValueLow	EQU	D'5'

;--------------------------------------------------------------------
_ButtonProcError	EQU	0x01
_ADC_BranchError	EQU	0x02
_ADC_TimeoutError	EQU	0x03
_BCD_ResultRangeError	EQU	0x04
_EE_WriteError		EQU	0x05
_MainProcError		EQU	0x06

;_TrapError00		EQU	0x50
;_TrapError01		EQU	0x51
;_TrapError03		EQU	0x53

;--------------------------------------------------------------------
_DefaultBrightnessLevel	EQU	0x01
_BrightnessLevelMax	EQU	D'7'
_BrightnessLevelMin	EQU	D'0'
