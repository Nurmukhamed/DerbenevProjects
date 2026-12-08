;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
; Date: 
;--------------------------------------------------------------------
#if PIC18F452
; 0x0000..0x00FF
#endif
;--------------------------------------------------------------------
_EEi_ChecksumValue              EQU     0x5AA5

_EEi_Checksum                   EQU     0x0000  ; word
_EEi_LastError                  EQU     0x0002

_EEi_LAST_ERROR			EQU     _EEi_LastError

_EEi_SrcLevel			EQU     0x0003	; byte
_EEi_DstLevel			EQU     0x0004	; byte
