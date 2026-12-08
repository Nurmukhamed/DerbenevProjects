;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A

;--------------------------------------------------------------------
_RAM_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
; Error codes:
_TestError		EQU	0xEA

_ME_SendError		EQU	0x01
_TX_QueueOverflowError	EQU	0x02
_RX_QueueOverflowError	EQU	0x03
_SendError01		EQU	0x04
_SendError02		EQU	0x05
_AutoAnswerError	EQU	0x06
_ME_CmdError01		EQU	0x07

; used by GetNumberOfCallingParty
_GNCP_StateOutOfRange	EQU	0x08
_GNCP_NumberBufferOverflow	EQU	0x09

_ME_BranchError		EQU	0x80
_Me_Error01		EQU	0x81
_Me_Error02		EQU	0x82

_ME_LED_StateOutOfRangeError	EQU	0xA0

;--------------------------------------------------------------------
_NumberOfRingsBeforeAnswer	EQU	0x4

