;--------------------------------------------------------------------
_BranchError1		EQU	0x01
_BranchErrorDI		EQU	0x02
_BranchErrorDO		EQU	0x03
_BranchErrorMsk		EQU	0x04
_BranchErrorMsk1	EQU	0x05
_DO_TaskError		EQU	0x06
_BranchError2		EQU	0x07
_ProviderNumIsNotSet	EQU	0x08

;--------------------------------------------------------------------
; Soft error codes:
_DI_NumberIsTooShort	EQU	0xA1

_EE_WriteError		EQU	0x06

CR			EQU	0x0D
LF			EQU	0x0A
ESC			EQU	0x1B
BS			EQU	0x08

;--------------------------------------------------------------------
_MinumumDialinNumberOfChars	EQU	D'11'	; required minimum length of dialled number
