;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
; Date: 2006-0107
;--------------------------------------------------------------------
#if PIC18F452
; 0x0000..0x00FF
#endif
;--------------------------------------------------------------------
_EEi_ChecksumValue              EQU     0x5AA5

_EEi_Checksum                   EQU     0x0000  ; word
_EEi_LastError                  EQU     0x0002

_EEi_OPERATOR_NUMBER            EQU     0x0020  ; 16 chars
_EEi_OPERATOR_NUMBER_Length     EQU     0x0F

_EEi_SERIAL_NUMBER              EQU     0x0050  ; 16 chars
_EEi_SERIAL_NUMBER_Length       EQU     0x0F

_EEi_OH_VOLTAGE                 EQU     0x0010  ; byte
_EEi_NUMBER_LENGTH              EQU     0x0011  ; byte

_EEi_FLASH_TIME                 EQU     0x0012  ; word
_EEi_FLASH_WAIT                 EQU     0x0014  ; word
