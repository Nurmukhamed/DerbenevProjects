; EEPROM parameters

; Type (0x00 = boolean (Y/N), 0x01= byte, 0x02=integer (word),
;  0x03=string (zero-terminated))
; Length (max) of data
; Pointer to EEPROM
;#define	TYPE_BOOLEAN	0x00	; not used
#define TYPE_BYTE	0x01
#define TYPE_WORD	0x02
#define TYPE_STRING	0x03

;--------------------------------------------------------------------
; Internal EEPROM configuration parameters

_EEi_ChecksumValue		EQU	0x5AA5

_EEi_ChecksumH			EQU	0x00
_EEi_ChecksumL			EQU	0x01

_EEi_FlashTime			EQU	0x10	; word (H,then L)
_EEi_NumberLength		EQU	0x12	; byte
_EEi_OH_Voltage			EQU	0x13	; byte
_EEi_FlashWait			EQU	0x14	; word (H,then L)

_EEi_OperatorNumber		EQU	0x20	; string

