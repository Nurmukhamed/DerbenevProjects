; PIC 16F84
;--------- Constants -------------------
TRUE	EQU	1
FALSE	EQU	0

_NumberOfModes		EQU	0x9	; 1..9

; during active interval it means interval between starting pulses
_FillValue		EQU	D'10'

_ErrorFlashCounter	EQU	D'2000'		; for LED
_FlashCounter		EQU	D'20000'	; for LED

_EEPROM_ReadError	EQU	0xE0
_EE_NoAckError		EQU	0xE1
_ModeIsOutOfRangeError	EQU	0xE2
;_SoftwareExceptionError	EQU	0xE3
;_TestExceptionError	EQU	0xE4
_EE_PollingError	EQU	0xE5
_BranchError		EQU	0xE6

; Key codes
_Power			EQU	0x81
_Mute			EQU	0x82
_VolumeUp		EQU	0x83
_ChannelUp		EQU	0x84
_VolumeDown		EQU	0x85
_ChannelDown		EQU	0x86
_ChannelPlus10		EQU	0x87
_Recall			EQU	0x88
_P_Mode			EQU	0x8A
_ModeDown		EQU	0x8B
_ModeUp			EQU	0x8C
_Std			EQU	0x8D
_Sleep			EQU	0x8E
_TV_Video		EQU	0x8F

