;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
;--------------------------------------------------------------------
#if PIC_TYPE==PIC18F6722
; 0x0000..0x03FF
#endif
;--------------------------------------------------------------------
_EEi_ChecksumValue              EQU     0x5AA5

_EEi_Checksum                   EQU     0x0000  ; word
;_EEi_LastError                  EQU     0x0002
_EEi_LAST_ERROR                 EQU     0x0002
_EEi_LAST_ERROR_Length          EQU     D'1'

;_EEi_ProcessNumber		EQU     0x0003

_PasswordLength                 EQU     0x07+1  ; 7 chars +0x00 for EOL
_EEi_SYSTEM_PASSWORD            EQU     0x0008
_EEi_SITE_ID                    EQU     0x0010  ; 47+1 chars
_EEi_SITE_ID_Length             EQU     D'32'


_EEi_SERIAL_NUMBER_Length       EQU     D'15'
_EEi_SERIAL_NUMBER              EQU     0x0030  ; 15 chars


_EEi_MIX_TIME                   EQU     0x0040	; byte
_EEi_MIX_TIME_Length            EQU     D'1'

_EEi_UseDensitySensor		EQU     0x0041	; byte
_EEi_UseDensitySensorLength	EQU     D'1'

_EEi_Destination_Number		EQU     0x0042	; byte
_EEi_Destination_NumberLength	EQU     D'1'

_EEi_Min_Voltage                EQU     0x0043	; word
_EEi_Min_Voltage_Length         EQU     D'2'

_EEi_Max_Voltage                EQU     0x0045	; word
_EEi_Max_Voltage_Length         EQU     D'2'

_EEi_Power_Monitoring           EQU     0x0047	; byte
_EEi_Power_Monitoring_Length    EQU     D'1'

_EEi_E_Number			EQU     0x0048	; byte
_EEi_E_Number_Length    	EQU     D'1'


#if 1
_EEi_SERIAL1_BAUDRATE           EQU     0x00E0  ; string - 7 chars
_EEi_SERIAL2_BAUDRATE           EQU     0x00E8  ; string - 7 chars

_EEi_SERIAL1_SPBRG_H            EQU     0x00F0  ; byte
_EEi_SERIAL1_SPBRG_L            EQU     0x00F1  ; byte

_EEi_SERIAL2_SPBRG_H            EQU     0x00F2  ; byte
_EEi_SERIAL2_SPBRG_L            EQU     0x00F3  ; byte

#endif