;--------------------------------------------------------------------
_Default_MaxCasTime		EQU	D'2500'		; word

;--------------------------------------------------------------------
; Error codes:

_MainProcessBranchError		EQU	0x01
_ButtonProcBranchError		EQU	0x02
_UnexpectedInt0x18		EQU	0x03
_StatusLED_StateOutOfRangeError	EQU	0x04

_iEE_SignatureError             EQU     0x07
_EEi_AddressOutOfRangeWr	EQU     0x08
_EEi_AddressOutOfRangeRd	EQU     0x09

_EE_ProcessNumberOutOfRange	EQU	0x25
_EEPROM_WriteError		EQU	0x26

;--------------------------------------------------------------------
_TKP_PointerOutOfRange		EQU	0x27
_KeyPointerOutOfRange		EQU	0x28
_UpTimeOutOfRangeError		EQU	0x29
_MaxTimeOutOfRangeError		EQU	0x2A

;--------------------------------------------------------------------
_FreqNumberIsOutOfRange		EQU     0x30
_FreqBCD_Error			EQU     0x31
_LCD_XY_OutOfRange		EQU     0x32
_ADC_BranchError		EQU     0x33
_ADC_TimeoutError		EQU     0x34

;--------------------------------------------------------------------
_TrapError01                    EQU     0x61
_TrapError02                    EQU     0x62
_TrapError03                    EQU     0x63
_TrapError04                    EQU     0x64
_TrapError05                    EQU     0x65

;--------------------------------------------------------------------
; EEPROM parameters

; Type (0x00 = boolean (Y/N), 0x01= byte, 0x02=integer (word),
;  0x03=string (zero-terminated))
; Length (max) of data
; Pointer to EEPROM
#define TYPE_BOOLEAN    0x00
#define TYPE_BYTE       0x01
#define TYPE_WORD       0x02
#define TYPE_STRING     0x03

;--------------------------------------------------------------------
_E_TimingOverflowError		EQU	0x23
_EE_PointerIsOutOfRangeError	EQU     0xEB
_EE_UT_PointerIsOutOfRangeError	EQU     0xEB
;_EE_T_PointerIsOutOfRangeError	EQU     0xEC

;--------------------------------------------------------------------
_E_TimingUnit			EQU	D'15'

