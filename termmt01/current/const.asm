;--------------------------------------------------------------------
_ADC_TimeoutError	EQU	0x01
_Bin2BCD_OverflowError	EQU	0x02
_EE_PollingError	EQU	0x03
_EE_NoAckError		EQU	0x04
_ButtonProcError	EQU	0x05
_IncorrectTableDataError	EQU	0x06

_NumberOfSamples	EQU	D'16'

;--------------------------------------------------------------------
; maximum values
_MaxLowLevel		EQU	D'300'
_MaxHighLevel		EQU	D'300'

;--------------------------------------------------------------------
; addresses in internal EEPROM
_EE_LowLevelAddr	EQU	0x02
_EE_HighLevelAddr	EQU	0x04

