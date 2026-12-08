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

;--------------------------------------------------------------------
_EEi_Min_Voltage                EQU     0x0040	; word
_EEi_Min_Voltage_Length         EQU     D'2'

_EEi_Max_Voltage                EQU     0x0042	; word
_EEi_Max_Voltage_Length         EQU     D'2'

;--------------------------------------------------------------------
_EEi_SERIAL_BAUDRATE            EQU     0x00E0  ; string - 7 chars

_EEi_SERIAL_SPBRG_H             EQU     0x00F0  ; byte
_EEi_SERIAL_SPBRG_L             EQU     0x00F1  ; byte
