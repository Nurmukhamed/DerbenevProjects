;--------------------------------------------------------------------
CR                      EQU     0x0D
LF                      EQU     0x0A
ESC                     EQU     0x1B
BS                      EQU     0x08

;--------------------------------------------------------------------
; Error codes:

_MainProcessBranchError		EQU	0x01
_ButtonProcBranchError		EQU	0x02
_LED_RefreshBranchError		EQU	0x03
_StatusLED_StateOutOfRangeError	EQU	0x04
_BCD_RangeError			EQU	0x05
_BCD_ResultRangeError		EQU	0x06

_iEE_SignatureError             EQU     0x07
_EEi_AddressOutOfRangeWr	EQU     0x08
_EEi_AddressOutOfRangeRd	EQU     0x09

_TerminalBranchError		EQU     0x0A
_TooLongParameterError		EQU     0x0B

_ActLED_StateOutOfRangeError	EQU     0x0C


_ControlProcessBranchError	EQU	0x10

_ParseParamDecimal8_Overflow	EQU	0x21
_ParseParamDecimal16_Overflow	EQU	0x22

_ADC_BranchError		EQU	0x24
_ADC_TimeoutError		EQU	0x25

_EEPROM_WriteError		EQU	0x26

_iRX_QueueOverflow              EQU     0xE0

_UnexpectedInt0x18              EQU     0xE1
_RX_PTR_IntegrityError          EQU     0xE2
_RX_QueueOverflowError          EQU     0xE3
_TX_QueueOverflowError          EQU     0xE4
_TX_PTR_IntegrityError          EQU     0xE5
_RX_TX_ShouldNeverHappenError   EQU     0xE6

_RX_CNTR_IntegrityError         EQU     0xEA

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

;--------------------------------------------------------------------
;_E_TimingUnit			EQU	D'15'
