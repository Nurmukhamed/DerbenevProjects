; MCU Error codes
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
_EEi_AddressOutOfRangeWr	EQU     0x08
_EEi_AddressOutOfRangeRd	EQU     0x09

_TerminalBranchError		EQU     0x0A
_TooLongParameterError		EQU     0x0B

_ADC_BranchError		EQU	0x0C
_ADC_TimeoutError		EQU	0x0D
_BCD_RangeError			EQU	0x0E

_CU_AddWaterToFullTimeoutError	EQU	0x0F	; do not modify this value since it's used in MCU software
_CU_E_LeakError			EQU	0x10	; do not modify this value since it's used in MCU software
_CU_OverflowError		EQU	0x11	; do not modify this value since it's used in MCU software
_CU_E_UnexpectedOverflow	EQU	0x12	; do not modify this value since it's used in MCU software

_NoSolutionAvailableError	EQU	0x1D

_OutputTankOverflowError	EQU	0x1E
_AC_HighError			EQU	0x1F

_LeakDuringMixState		EQU	0x20

_SourceReservoirLevelSensorErr  EQU     0x21
_DestReservoirLevelSensorErr	EQU     0x22

_AddWaterStateErrNoWater	EQU	0x23

_ChannelOutOfRangeError		EQU	0x24

_ExpectOK_Error			EQU	0x25

_SendError01			EQU	0x26
_ParseCU_BranchError		EQU	0x27
_ParseParamHex8_Overflow	EQU	0x28
_ParseParamDecimal16_Overflow	EQU	0x29

_AddWaterStateMixErrNoWater	EQU	0x2A

_NVRAM_MainProcessNumberError	EQU	0x0F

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
_ParseParamDecimal8_Overflow 	EQU     0xE8
_iEE_AddressOutOfRange          EQU     0xE9
_RelayNumberOutOfRange          EQU     0xEA

_RX1_CNTR_IntegrityError        EQU     0xEE
_RX2_CNTR_IntegrityError        EQU     0xEF

_VentilationFailureError	EQU     0xFF

;--------------------------------------------------------------------
_TrapError01                    EQU     0x61
_TrapError02                    EQU     0x62
_TrapError03                    EQU     0x63
_TrapError04                    EQU     0x64
_TrapError05                    EQU     0x65

;--------------------------------------------------------------------
; EEPROM parameters

; Type (0x00 = boolean (Y/N), 0x01= byte, 0x02=integer (word),
;  0x03=string (zero-terminated))
; Length (max) of data
; Pointer to EEPROM
#define TYPE_BOOLEAN    0x00
#define TYPE_BYTE       0x01
#define TYPE_WORD       0x02
#define TYPE_STRING     0x03

