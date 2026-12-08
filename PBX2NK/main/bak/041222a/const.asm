;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A
ESC			EQU	0x1B
BS			EQU	0x08

;--------------------------------------------------------------------
; Error codes:
_TX_QueueOverflowError		EQU	0x02	; not used
_RX_QueueOverflowError		EQU	0x03
_SendError01			EQU	0x04
_DecodeME_AnswerError		EQU	0x05

; RX_TX
_RX_TX_ShouldNeverHappenError	EQU	0x0A
_ME_RX_PossibleDataLoss		EQU	0x0B

_TTX_QueueOverflowError		EQU	0x0E

;--------------------------------------------------------------------
_NoEndOfDataDetected		EQU	0x14
_iRX_QueueOverflow		EQU	0x15

;--------------------------------------------------------------------
_RX_PTR_IntegrityError		EQU	0x43
_TX_PTR_IntegrityError		EQU	0x44
_TTX_PTR_IntegrityError		EQU	0x45

;--------------------------------------------------------------------
_UnexpectedInt0x18		EQU	0x46

;--------------------------------------------------------------------
_ME_BranchError			EQU	0x50
_Me_Error02A			EQU	0x62

_USER_LED_StateOutOfRangeError	EQU	0xA1

_PMR_BranchError		EQU	0xA3

;_ShouldNeverHappenError		EQU	0xD0

;--------------------------------------------------------------------
;_UnexpectedReset		EQU	0xF0

;--------------------------------------------------------------------
; WARNING: Change these values only if you are sure what you are doing!
_FBUS_FrameID			EQU	0x1E
_FBUS_PC_ID			EQU	0x10
_FBUS_ME_ID			EQU	0x00

