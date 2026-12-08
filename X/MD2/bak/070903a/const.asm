;--------------------------------------------------------------------
CR                      EQU     0x0D
LF                      EQU     0x0A
ESC                     EQU     0x1B
BS                      EQU     0x08

;--------------------------------------------------------------------
_NULL                   EQU     0x00
_SERIAL1_OUTPUT         EQU     0x01
_SERIAL2_OUTPUT         EQU     0x02
_MODEM_OUTPUT           EQU     0x03

;--------------------------------------------------------------------
_RAM_Checksum           EQU     0x5AA5

;--------------------------------------------------------------------
; Error codes:

_iEE_SignatureError             EQU     0x01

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

_SRAM_PoweronTestError          EQU     0xEB
_SRAM_WriteError                EQU     0xEC
_iSRAM_WriteError               EQU     0xED

_RX1_CNTR_IntegrityError        EQU     0xEE
_RX2_CNTR_IntegrityError        EQU     0xEF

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


;--------------------------------------------------------------------
; External SRAM
_SRAM_AddressErrorRd            EQU     0x10
_SRAM_AddressErrorWr            EQU     0x11

;--------------------------------------------------------------------
; Internal EEPROM
_EEi_AddressOutOfRangeRd        EQU     0x20
_EEi_AddressOutOfRangeWr        EQU     0x21

;--------------------------------------------------------------------
_TooLongParameterError          EQU     0x30
_TooLongParameterError01        EQU     0x31

_StatusLED_StateOutOfRangeError EQU     0x32
_ResponseTypeIsUnsupported      EQU     0x33    ; configuration error

_ER_QueueOverflowError          EQU     0x35
_ER_PTR_IntegrityError          EQU     0x36
_ModemBranchError               EQU     0x37
_SendMdmError01                 EQU     0x38
_MRX_TX_ShouldNeverHappenError  EQU     0x39
_ModemError02A                  EQU     0x3A
_ExpectOK_Error                 EQU     0x3B
_MTX_PTR_IntegrityError         EQU     0x3C
_MTX_QueueOverflowError         EQU     0x3D
_MRX_QueueOverflowError         EQU     0x3E
_MRX_PTR_IntegrityError         EQU     0x3F

_EC_BranchError                 EQU     0x40

_IncorrectOutputDeviceError     EQU     0x41

_ExpectOK_FromSEB_Error         EQU     0x42

_XmodemBranchError              EQU     0x43

_LocalBranchError               EQU     0x44

_TooLongSensorName              EQU     0x45

;--------------------------------------------------------------------
_ER_TX1_PtrIntegrityError       EQU     0x46
_ER_TX1_CntrIntegrityError      EQU     0x47
_ER_TX1_QueueOverflowError      EQU     0x48

_ER_RX1_PtrIntegrityError       EQU     0x49
_ER_RX1_CntrIntegrityError      EQU     0x4A
_ER_RX1_QueueOverflowError      EQU     0x4B

_ER_TX2_PtrIntegrityError       EQU     0x4C
_ER_TX2_CntrIntegrityError      EQU     0x4D
_ER_TX2_QueueOverflowError      EQU     0x4E

_ER_RX2_PtrIntegrityError       EQU     0x4F
_ER_RX2_CntrIntegrityError      EQU     0x50
_ER_RX2_QueueOverflowError      EQU     0x51

;--------------------------------------------------------------------
_iSRAM_AddressErrorRd           EQU     0x55
_iSRAM_AddressErrorWr           EQU     0x56

;--------------------------------------------------------------------
_TrapError01                    EQU     0x61
_TrapError02                    EQU     0x62

_TrapErrorBldr                  EQU     0x64

;--------------------------------------------------------------------
_SensorNumberIsOutOfRange01     EQU     0x71
_SensorNumberIsOutOfRange02     EQU     0x72
_SensorNumberIsOutOfRange03     EQU     0x73
_SensorNumberIsOutOfRange04     EQU     0x74

;--------------------------------------------------------------------
_MDM_TestRX_COM1_Error01        EQU     0xF0


;--------------------------------------------------------------------
; for CurrentOperationMode
_CONFIG_MODE                    EQU     0x00
_LOCAL_MODE                     EQU     0x01
_REMOTE_MODE                    EQU     0x02

