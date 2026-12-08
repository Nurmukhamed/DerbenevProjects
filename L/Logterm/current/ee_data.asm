;--------------------------------------------------------------------
; Internal EEPROM configuration parameters

_EEi_ChecksumValue              EQU     0x5AA5

_EEi_ChecksumH                  EQU     0x00
_EEi_ChecksumL                  EQU     0x01
_EEi_ErrorCode                  EQU     0x02

_EEi_DEVICE_ID                  EQU     0x10    ; string
_EEi_DEVICE_ID_Length           EQU     D'15'

;--------------------------------------------------------------------
; External EEPROM configuration parameters
_EEi_ErrorCode                  EQU     0x02
