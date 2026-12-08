;--------------------------------------------------------------------
; Error codes
_BranchErrorB		EQU	0x01
_ADC_TimeoutError	EQU	0x02
_DigitOutOfRangeError	EQU	0x04

_OutOfRangeError01	EQU	0x11
_OutOfRangeError02	EQU	0x12
_OutOfRangeError03	EQU	0x12

_MainProcessError       EQU	0x13
_BCD_RangeError         EQU	0x14

;--------------------------------------------------------------------
_UserTemperatureLow     EQU     D'10'
_UserTemperatureHigh    EQU     D'100'

;--------------------------------------------------------------------
;_MaxDecimalPoint	EQU	D'3'	; =number of screen digits

;--------------------------------------------------------------------
_LED_FlashConst		EQU	D'950'

;--------------------------------------------------------------------
_EE_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
_DefaultTemperature	EQU	D'70'
;_DefaultMaxCurrent	EQU	D'250'
