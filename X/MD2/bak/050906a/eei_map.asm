;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
; Date: 2005-0828
;--------------------------------------------------------------------

;_EEi_ChecksumValue		EQU	0x5AA5
_EEi_Checksum			EQU	0x0000
_EEi_SITE_ID			EQU	0x0010
_EEi_CONFIG_PASSWORD		EQU	0x0020
_EEi_SYSTEM_PASSWORD		EQU	0x0030
_EEi_MODEM_INIT_STRING		EQU	0x0040	; 32 chars
_EEi_DIALOUT_STRING		EQU	0x0060	; 32 chars
_EEi_PASSWORD_TO_SEB		EQU	0x0080
_EEi_PASSWORD_FROM_SEB		EQU	0x0090
_EEi_SENSOR_RESPONSE		EQU	0x00A0	; map 2bits*64/8=16 bytes table
_EEi_PORT_RESPONSE1		EQU	0x00C0	; byte
_EEi_PORT_RESPONSE2		EQU	0x00C1	; byte
_EEi_DIALOUT_RETRIES		EQU	0x00C2	; byte

_EEi_RELAY_ID			EQU	0x0100
; 02 0x0110
; 03 0x0120
; 04 0x0130
; 05 0x0140
; 06 0x0150
; 07 0x0160
; 08 0x0170
; 09 0x0180
; 10 0x0190
; 11 0x01A0
; 12 0x01B0
; 13 0x01C0
; 14 0x01D0
; 15 0x01E0
; 16 0x01F0

; 17 0x0200
; 18 0x0210
; 19 0x0220
; 20 0x0230
; 21 0x0240
; 22 0x0250
; 23 0x0260
; 24 0x0270
; 25 0x0280
; 26 0x0290
; 27 0x02A0
; 28 0x02B0
; 29 0x02C0
; 30 0x02D0
; 31 0x02E0
; 32 0x02F0

