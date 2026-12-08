;--------------------------------------------------------------------
_DefaultMinVoltage	EQU	D'170'
_DefaultMaxVoltage	EQU	D'260'

;--------------------------------------------------------------------
; for timing interval for too high/low voltage
_IntervalCounterValueHigh	EQU	D'1'
_IntervalCounterValueLow	EQU	D'1'

;--------------------------------------------------------------------
_ButtonProcError	EQU	0x01
_ADC_BranchError	EQU	0x02
_ADC_TimeoutError	EQU	0x03
_BCD_ResultRangeError	EQU	0x04
_EE_WriteError		EQU	0x05
_MainProcError		EQU	0x06

_TrapError00		EQU	0x50
_TrapError01		EQU	0x51
