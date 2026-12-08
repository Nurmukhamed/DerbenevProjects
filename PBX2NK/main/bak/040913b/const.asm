;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A
ESC			EQU	0x1B
BS			EQU	0x08

;--------------------------------------------------------------------
_RAM_Checksum		EQU	0x5AA5

;--------------------------------------------------------------------
; Error codes:
;_TestError			EQU	0xEA

;_ME_SendError			EQU	0x01
_TX_QueueOverflowError		EQU	0x02	; not used
_RX_QueueOverflowError		EQU	0x03
_SendError01			EQU	0x04
_SendError02			EQU	0x05
_AutoAnswerError		EQU	0x06
;_ME_CmdError01			EQU	0x07

_ExpectAckError			EQU	0x08	;
_ExpectAckError01		EQU	0x09	;
; used by GetNumberOfCallingParty
;_GNCP_StateOutOfRange		EQU	0x08
;_GNCP_NumberBufferOverflow	EQU	0x09

; RX_TX
_RX_TX_ShouldNeverHappenError	EQU	0x0A
; Button state error condition
_ME_RX_PossibleDataLoss		EQU	0x0B
_BranchErrorB			EQU	0x0C
_USER_BranchError		EQU	0x0D

_TTX_QueueOverflowError		EQU	0x0E

_ADC_TimeoutError		EQU	0x0F
_ADC_ResultOutOfRange		EQU	0x10

_GNCP_BranchError		EQU	0x11

_BATTERY_BranchError		EQU	0x12

;--------------------------------------------------------------------
; normally should never occur
_SelfDestructError		EQU	0x13

;--------------------------------------------------------------------
_NoEndOfDataDetected		EQU	0x14
_iRX_QueueOverflow		EQU	0x15

;--------------------------------------------------------------------
_ExtEE_PollingError		EQU	0x40
_ExtEE_NoAckError		EQU	0x41

;--------------------------------------------------------------------
_ExtEE_ChecksumError		EQU	0x42

;--------------------------------------------------------------------
_RX_PTR_IntegrityError		EQU	0x43
_TX_PTR_IntegrityError		EQU	0x44
_TTX_PTR_IntegrityError		EQU	0x45

;--------------------------------------------------------------------
_UnexpectedInt0x18		EQU	0x46

_ExpectOK_Error			EQU	0x47
;--------------------------------------------------------------------
_ME_BranchError			EQU	0x50
;_Me_Error01			EQU	0x60
_Me_Error02			EQU	0x61
_Me_Error02A			EQU	0x62
_Me_Error02B			EQU	0x63
_Me_Error02C			EQU	0x64
_Me_Error02D			EQU	0x65
_Me_Error02E			EQU	0x66
_Me_Error02F			EQU	0x67
_Me_Error02G			EQU	0x68
_Me_Error02H			EQU	0x69
_Me_Error02I			EQU	0x6A
_Me_Error02J			EQU	0x6B
_Me_Error02K			EQU	0x6C
_Me_Error02L			EQU	0x6D
_Me_Error02M			EQU	0x6E
_Me_Error02N			EQU	0x6F
_Me_Error02O			EQU	0x70
_Me_Error02P			EQU	0x71
_Me_Error02Q			EQU	0x72
_Me_Error02R			EQU	0x73
_Me_Error02S			EQU	0x74
_Me_Error02T			EQU	0x75
_Me_Error02U			EQU	0x76
_Me_Error02V			EQU	0x77
_Me_Error02W			EQU	0x78
_Me_Error02X			EQU	0x79
_Me_Error02Y			EQU	0x7A
_Me_Error02A1			EQU	0x7B
_Me_Error02A2			EQU	0x7C
_Me_Error03A			EQU	0x7D
_Me_Error03B			EQU	0x7E
_Me_Error03C			EQU	0x80
_Me_Error03D			EQU	0x81

_ME_LED_StateOutOfRangeError	EQU	0xA0
_USER_LED_StateOutOfRangeError	EQU	0xA1
_BATTERY_LED_StateOutOfRangeErr	EQU	0xA2
;_PNR_BranchError		EQU	0xA3
_PMR_BranchError		EQU	0xA3

_PNR_ParseFirstParamOverflow	EQU	0xA4
_PNR_ParseParamDecimal8_Overflow	EQU	0xA5
_PNR_ParseParamHex16_Overflow	EQU	0xA6

_SMS_BranchError		EQU	0xA7

_SMSS_BranchError		EQU	0xA8
_ParseSMSS_RangeError		EQU	0xA9
_SMSS_UnsupportedSIM_Capacity	EQU	0xAA	; not 'D'10'
_SMSR_BranchError		EQU	0xAB

_PDU_ReadBufferOverflow		EQU	0xAC

; expected hex char but received another
_SMSR_ParsePDU_NotHEX_Error	EQU	0xAD

; TOA of SMS Service Center number is not '91'
_SMSR_ParseFinishedErr01	EQU	0xAE

; not hex chars in SMSC number
_SMSR_ParseSMSC_NumberErr	EQU	0xAF

_BATTERY_MainBranchError	EQU	0xB0
_PCBC_BranchError		EQU	0xB1

_PTS_BranchError		EQU	0xB2

;--------------------------------------------------------------------
_ExtEEPROM_EraseError		EQU	0xB3

;--------------------------------------------------------------------
_RangeCheckError		EQU	0xB4
_UnexpectedTrisState01		EQU	0xB5
_BattT_MathError		EQU	0xB6
;--------------------------------------------------------------------
_TTX_QueueOverflowError01	EQU	0xC0
_SendStatusStringCopyError	EQU	0xC1

;--------------------------------------------------------------------
_BatteryChargeTimeout01A	EQU	0xC2
_BatteryChargeTimeout2		EQU	0xC3

;--------------------------------------------------------------------
_SMS_StorageValueOutOfRange	EQU	0xC4

_ShouldNeverHappenError		EQU	0xD0

;--------------------------------------------------------------------
_Trap01				EQU	0xD1
_Trap02				EQU	0xD2
_Trap03				EQU	0xD3

;_BSR_IsNotZero			EQU	0xE0

_iEE_AddressOutOfRange		EQU	0xE1

_DeltaProcessStateError		EQU	0xE2
_BatteryChargeTimeout1A		EQU	0xE3

;--------------------------------------------------------------------
_UnexpectedReset		EQU	0xF0

;--------------------------------------------------------------------
_NumberOfRingsBeforeAnswer	EQU	0x3

;--------------------------------------------------------------------
; number of loops before disconnection for outgoing call
_OutCallLength			EQU	D'25'	; word, 1 unit is about 1 second

; number of loops before disconnection for incoming call
_InCallLength			EQU	D'600'	; word, 1 unit is about 1 second

;--------------------------------------------------------------------
_NumberOfAttemptsToCall		EQU	D'4'
_NumberOfAttemptsToSendSMS	EQU	D'3'


;--------------------------------------------------------------------
_FBUS_FrameID			EQU	0x1E
_FBUS_PC_ID			EQU	0x10
_FBUS_ME_ID			EQU	0x00

