;--------------------------------------------------------------------
; Error Codes list:
_ActLED_StateOutOfRangeErr     EQU     0x01
_NotConfiguredError            EQU     0x02
_ME_StateOutOfRangeError       EQU     0x03
;--------------------------------------------------------------------
; character constants
CR                      EQU     0x0D
LF                      EQU     0x0A
ESC                    EQU     0x1B

#if 0
_BranchError            EQU     0x01
_EEPROM_ReadError       EQU     0x02
_EE_SignatureError      EQU     0x03
_EE_NoAckError          EQU     0x04
;_EEPROM_WriteError     EQU     0x05
_ProviderID_Error       EQU     0x06
_DiallingPrefix_Error   EQU     0x07
;_DiallingPrefix_Error01 EQU     0x08
_NumberArgError         EQU     0x09

;--------------------------------------------------------------------
; EEPROM signature
#define _EE_Signature   0x55AA

; 
;_EE_ErrorLogBuffer     EQU     0x40	; inside EEPROM - converted later into words
;_EE_ErrorLogBufferEnd  EQU     0x7F	; inside EEPROM


;--------------------------------------------------------------------
; ME is reset (once) in specified time interval after last call
_IdleTimeBeforeReset    EQU     2*D'26'	; for about 2 minutes

; if this occurs then ME is reset after such last call
_NumberOfShortTimeCalls EQU     5
#endif
