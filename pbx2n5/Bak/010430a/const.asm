;--------------------------------------------------------------------
; Error Codes list:
_BranchError		EQU	0x01
_EEPROM_ReadError	EQU	0x02
_EE_SignatureError	EQU	0x03
_RAM_SignatureError	EQU	0x04
_EEPROM_WriteError	EQU	0x05
_ProviderID_Error	EQU	0x06


;--------------------------------------------------------------------
; EEPROM signature
#define _EE_Signature	0x55AA

_EE_ErrorLogBuffer	EQU	0x40	; inside EEPROM
_EE_ErrorLogBufferEnd	EQU	0x7F	; inside EEPROM

;--------------------------------------------------------------------
CR			EQU	0x0D
LF			EQU	0x0A
_ESC			EQU	0x1B

