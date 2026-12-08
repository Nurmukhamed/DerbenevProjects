;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A
ESC			EQU	0x1B
BS			EQU	0x08

;--------------------------------------------------------------------
_RAM_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
; Error codes:
_MP_BranchError		EQU	0xE0
_BranchErrorMsk		EQU	0xE1
_BranchErrorMsk1	EQU	0xE2
_PCF_NoAckError		EQU	0xE3
_ADC_TimeoutError	EQU	0xE4
_ResultOutOfRangeError	EQU	0xE5
_ParseParamDecimal8_Overflow	EQU	0xE6
_ParseParamDecimal16_Overflow	EQU	0xE7

;--------------------------------------------------------------------
; below is LOW, above is HIGH (for phone line status detection)
_BorderVoltage		EQU	D'15'

