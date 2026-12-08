;--------------------------------------------------------------------
; Error codes:

_MainProcessBranchError		EQU	0x01
_ButtonProcBranchError		EQU	0x02
_LED_RefreshBranchError		EQU	0x03
_StatusLED_StateOutOfRangeError	EQU	0x04

_iEE_SignatureError             EQU     0x07
_EEi_AddressOutOfRangeWr	EQU     0x08
_EEi_AddressOutOfRangeRd	EQU     0x09
_iBCD_RangeError		EQU     0x0A

_UnexpectedInt0x18              EQU     0xE1
_EEPROM_WriteError		EQU	0x26

