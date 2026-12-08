;PIC 16F84

_ProgramDataRange	EQU	0400h
_MemoryDataRange	EQU	0040h

_CR	EQU	0Dh	; Carriage return

_CheckByteOk		EQU	00h
_CheckByteError		EQU	0ffh

; Error codes:
_WrongDataError			EQU	.1
_GetDataRxError			EQU	.2
_CommunicationError		EQU	.3
_CheckSumError			EQU	.4
_AddressError			EQU	.5
_CannotProgramError		EQU	.6
_CommandBufOverflowError	EQU	.7
_CriticalError			EQU	.8
_ParseError			EQU	.9

