;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A
ESC			EQU	0x1B
BS			EQU	0x08

_SP_BranchError		EQU	0x01
_MP_BranchError		EQU	0x02

_RX_TX_ShouldNeverHappenError	EQU	0x03
_RX_PossibleDataLoss		EQU	0x04
_RX_PTR_IntegrityError		EQU	0x05
_TX_PTR_IntegrityError		EQU	0x06
_iRX_QueueOverflow		EQU	0x07

_TX_QueueOverflowError		EQU	0x08
_RX_QueueOverflowError		EQU	0x09
_USER_LED_StateOutOfRangeError	EQU	0x0A
_ExpectOK_Error			EQU	0x0B
_ExpectConnect_Error		EQU	0x0C

_NoEndOfDataDetected		EQU	0x0D
_iEE_AddressOutOfRange		EQU	0x0E
_EE_NotSupportedType		EQU	0x0F
_PNR_ParseParamDecimal8_Overflow	EQU	0x10


