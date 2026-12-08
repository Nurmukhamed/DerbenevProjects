;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A

;--------------------------------------------------------------------
_RAM_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
; Error codes:
_TestError			EQU	0xEA

_ME_SendError			EQU	0x01
_TX_QueueOverflowError		EQU	0x02
_RX_QueueOverflowError		EQU	0x03
_SendError01			EQU	0x04
_SendError02			EQU	0x05
_AutoAnswerError		EQU	0x06
_ME_CmdError01			EQU	0x07

; used by GetNumberOfCallingParty
_GNCP_StateOutOfRange		EQU	0x08
_GNCP_NumberBufferOverflow	EQU	0x09

; RX_TX
_RX_TX_ShouldNeverHappenError	EQU	0x0A
; Button state error condition
_BranchErrorB			EQU	0x0B
_USER_BranchError		EQU	0x0C

_ME_BranchError			EQU	0x80
_Me_Error01			EQU	0x81
_Me_Error02			EQU	0x82

_ME_LED_StateOutOfRangeError	EQU	0xA0
_USER_LED_StateOutOfRangeError	EQU	0xA1
_PNR_BranchError		EQU	0xA2
_PNR_ParseFirstParamOverflow	EQU	0xA3
_PNR_ParseParamDecimal8_Overflow	EQU	0xA4
_PNR_ParseParamHex16_Overflow	EQU	0xA5

_SMS_BranchError		EQU	0xA6
;--------------------------------------------------------------------
_NumberOfRingsBeforeAnswer	EQU	0x4

