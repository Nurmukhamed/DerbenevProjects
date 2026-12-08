;--------------------------------------------------------------------
CR                              EQU     0x0D
LF                              EQU     0x0A
ESC                             EQU     0x1B
BS                              EQU     0x08

;--------------------------------------------------------------------
_RAM_Checksum                   EQU     0x5AA5

;--------------------------------------------------------------------
; Error codes:
_TooLongParameterError          EQU     0x80

_MainProcessBranchError         EQU     0xE0
_BranchErrorMsk                 EQU     0xE1
_BranchErrorMsk1                EQU     0xE2
_PCF_NoAckError                 EQU     0xE3
_ADC_TimeoutError               EQU     0xE4
_ResultOutOfRangeError          EQU     0xE5
_ParseParamDecimal8_Overflow    EQU     0xE6
_ParseParamDecimal16_Overflow   EQU     0xE7

;--------------------------------------------------------------------
_RX_QueueOverflowError          EQU     0xE8
_RX_PTR_IntegrityError          EQU     0xE9
_TX_QueueOverflowError          EQU     0xEA
_TX_PTR_IntegrityError          EQU     0xEB
_RX_TX_ShouldNeverHappenError   EQU     0xEC
_RX_PossibleDataLoss            EQU     0xED

;--------------------------------------------------------------------
_NoEndOfDataDetected            EQU     0xEE

;--------------------------------------------------------------------
_ActLED_StateOutOfRangeError    EQU     0xEF

;--------------------------------------------------------------------
; below is LOW, above is HIGH (for phone line status detection)
_BorderVoltage                  EQU     D'15'

;--------------------------------------------------------------------
; Type (0x00 = boolean (Y/N), 0x01= byte, 0x02=integer (word),
;  0x03=string (zero-terminated))
; Length (max) of data
; Pointer to EEPROM
#define TYPE_BOOLEAN    0x00
#define TYPE_BYTE       0x01
#define TYPE_WORD       0x02
#define TYPE_STRING     0x03
