;------------ Constants -------------------
_DefaultPauseValue	EQU	D'5'
_DefaultActiveValue	EQU	D'10'
_DefaultCycleValue	EQU	D'1'

_MinPauseValue		EQU	D'0'
_MaxPauseValue		EQU	D'29'
_MinActiveValue		EQU	D'1'
_MaxActiveValue		EQU	D'59'
_MinCycleValue		EQU	D'1'
_MaxCycleValue		EQU	D'9'

; Error codes:
_BranchError		EQU	0x00
_ButtonProcError	EQU	0x01
_BCD_OutOfRange		EQU	0x02
_EE_WriteError		EQU	0x03

_Breakpoint		EQU	0xFE

