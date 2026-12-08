;--------------------------------------------------------------------
CR                      EQU     0x0D
LF                      EQU     0x0A
ESC                     EQU     0x1B
BS                      EQU     0x08

;--------------------------------------------------------------------
; Error codes:

_MainBranchError		EQU	0x01
_ButtonProcBranchError		EQU	0x02
_LED_RefreshBranchError		EQU	0x03
_StatusLED_StateOutOfRangeError	EQU	0x04
_PCF_NoAckErrorR                EQU	0x05
_PCF_NoAckErrorW		EQU	0x06

_iEE_SignatureError             EQU     0x07

_iRX1_QueueOverflow             EQU     0xE0
_iRX2_QueueOverflow             EQU     0xA0
_RX2_QueueOverflowError         EQU     0xA1
_RX2_PTR_IntegrityError         EQU     0xA2
_RX_TX2_ShouldNeverHappenError  EQU     0xA3
_TX2_QueueOverflowError         EQU     0xA4
_TX2_PTR_IntegrityError         EQU     0xA5

_UnexpectedInt0x18              EQU     0xE1
_RX1_PTR_IntegrityError         EQU     0xE2
_RX1_QueueOverflowError         EQU     0xE3
_TX1_QueueOverflowError         EQU     0xE4
_TX1_PTR_IntegrityError         EQU     0xE5
_RX_TX1_ShouldNeverHappenError  EQU     0xE6
_NoEndOfDataDetected            EQU     0xE7
_PNR_ParseParamDecimal8_Overflow EQU    0xE8
_iEE_AddressOutOfRange          EQU     0xE9
_RelayNumberOutOfRange          EQU     0xEA

_RX1_CNTR_IntegrityError        EQU     0xEE
_RX2_CNTR_IntegrityError        EQU     0xEF

;--------------------------------------------------------------------
_TrapError01                    EQU     0x61
