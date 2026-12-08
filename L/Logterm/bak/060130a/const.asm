;--------------------------------------------------------------------
 
ESC     EQU 0x1B
CR      EQU 0x0D
BS      EQU 0x08
LF      EQU 0x0A

;--------------------------------------------------------------------
; Error codes
_UnexpectedIntLow               EQU     0xE0
_UnexpectedIntHigh              EQU     0xE1

;--------------------------------------------------------------------
_EE_NoAckError                  EQU     0x10
_EE_PollingError                EQU     0x11

_ActLED_StateOutOfRangeError    EQU     0x30
_RX_PTR_IntegrityError          EQU     0x31
_RX_TX_ShouldNeverHappenError   EQU     0x32
_RX_QueueOverflowError          EQU     0x33
_TX_QueueOverflowError          EQU     0x34
_TX_PTR_IntegrityError          EQU     0x35

_RX_PossibleDataLoss            EQU     0x36

_NoEndOfDataDetected            EQU     0x37

_PCF_NoAckError                 EQU     0x38

_TooLongParameterError          EQU     0x39

_PNR_ParseParamDecimal8_Overflow        EQU     0x3A

_IntEE_AddressOverflow          EQU     0x3B

;_TrapError01                    EQU     0xA1
;_TrapError02                    EQU     0xA2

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
