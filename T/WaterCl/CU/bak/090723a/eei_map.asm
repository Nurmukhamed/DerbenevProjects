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

_EEi_SITE_ID                    EQU     0x0010  ; 47+1 chars
_EEi_SITE_ID_Length             EQU     D'32'

_EEi_LAST_ERROR			EQU     _EEi_LastError

_EEi_SERIAL_BAUDRATE            EQU     0x00E0  ; string - 7 chars

_EEi_SERIAL_SPBRG_H             EQU     0x00F0  ; byte
_EEi_SERIAL_SPBRG_L             EQU     0x00F1  ; byte

_EEi_STATUS	                EQU     0x00F2	; byte
_EEi_STATUS_Length              EQU     D'1'

_EEi_E_TimeHours                EQU     0x00F3	; byte
_EEi_E_TimeHoursLength          EQU     D'1'

_EEi_E_TimeMinutes	        EQU     0x00F4	; byte
_EEi_E_TimeMinutesLength        EQU     D'1'
