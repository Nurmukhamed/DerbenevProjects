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

; used by GetNumberOfCallingParty
_GNCP_StateOutOfRange		EQU	0x08
_GNCP_NumberBufferOverflow	EQU	0x09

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
_ME_BranchError			EQU	0x80
;_Me_Error01			EQU	0x81
_Me_Error02			EQU	0x82
_Me_Error02A			EQU	0x83
_Me_Error02B			EQU	0x84
_Me_Error02C			EQU	0x85
_Me_Error02D			EQU	0x86
_Me_Error02E			EQU	0x87
_Me_Error02F			EQU	0x88
_Me_Error02G			EQU	0x89
_Me_Error02H			EQU	0x8A
_Me_Error02I			EQU	0x8B
_Me_Error02J			EQU	0x8C
_Me_Error02K			EQU	0x8D
_Me_Error02L			EQU	0x8E
_Me_Error02M			EQU	0x8F
_Me_Error02N			EQU	0x90
_Me_Error02O			EQU	0x91
_Me_Error02P			EQU	0x92
_Me_Error02Q			EQU	0x93
_Me_Error02R			EQU	0x94
_Me_Error02S			EQU	0x95
_Me_Error02T			EQU	0x96
_Me_Error02U			EQU	0x97
_Me_Error02V			EQU	0x98
_Me_Error02W			EQU	0x99
_Me_Error02X			EQU	0x9A
_Me_Error02Y			EQU	0x9B
_Me_Error02Z			EQU	0x9C
_Me_Error02A1			EQU	0x9D
_Me_Error02A2			EQU	0x9E
_Me_Error03A			EQU	0x9A

_ME_LED_StateOutOfRangeError	EQU	0xA0
_USER_LED_StateOutOfRangeError	EQU	0xA1
_BATTERY_LED_StateOutOfRangeErr	EQU	0xA2
_PNR_BranchError		EQU	0xA3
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
_TTX_QueueOverflowError01	EQU	0xC0
_SendStatusStringCopyError	EQU	0xC1

;--------------------------------------------------------------------
_BatteryChargeError01		EQU	0xC2
_BatteryChargeError02		EQU	0xC3

_ShouldNeverHappenError		EQU	0xD0
;--------------------------------------------------------------------
_NumberOfRingsBeforeAnswer	EQU	0x2

;--------------------------------------------------------------------
; number of loops before disconnection for outgoing call
_OutCallLength			EQU	0x0008

;--------------------------------------------------------------------
_NumberOfAttemptsToCall		EQU	D'4'

#if LI_ION_BATTERY
;--------------------------------------------------------------------
_LiIonBatteryCapacity		EQU	D'1350'	; mAh
#else
;--------------------------------------------------------------------
_NiMhBatteryCapacity		EQU	D'1300'	; mAh
#endif

