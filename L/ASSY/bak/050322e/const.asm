;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A
ESC			EQU	0x1B
BS			EQU	0x08

;--------------------------------------------------------------------
_RAM_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
; Error codes:
_Trap01			EQU	0x01
_UnexpectedInt0x18	EQU	0x02
_UnexpectedReset	EQU	0x03
_NoEndOfDataDetected	EQU	0x04
_POPN_BranchError	EQU	0x05

_PNR_ParseParamDecimal8_Overflow	EQU	0x06
_URL_BranchError	EQU	0x07
