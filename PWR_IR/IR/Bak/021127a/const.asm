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
_SoftwareExceptionError	EQU	0xE3
_TestExceptionError	EQU	0xE4
_EE_PollingError	EQU	0xE5

; For IR recognition
_HighCountValue	EQU	0x5000 ;2800h	; 7FFEh

; Start pulse parameters:
; SAMSUNG TV CK-5314M remote control unit used

; D'317' +/- 30%
_StartPulseLengthL0	EQU	D'222'
_StartPulseLengthL1	EQU	D'412'

; D'283' +/- 30%
_StartPulseLengthH0	EQU	D'198'
_StartPulseLengthH1	EQU	D'368'

; Data pulse parameters:

; D'51' +/- nn%
_DataPulseLengthL0	EQU	D'7'
_DataPulseLengthL1	EQU	D'66'

; D'98' +/- 30%
_DataPulseLengthH0	EQU	D'69'
_DataPulseLengthH1	EQU	D'127'

; Key codes (newly assigned)
_PowerButton

; Keyboard encoding:
; SAMSUNG TV CK-5314M Remote control unit
_KeyPrefix		EQU	0xE0E0
_Key1			EQU	0x20DF
_Key2			EQU	0xA05F
_Key3			EQU	0x609F
_Key4			EQU	0x10EF
_Key5			EQU	0x906F
_Key6			EQU	0x50AF
_Key7			EQU	0x30CF
_Key8			EQU	0xB04F
_Key9			EQU	0x708F
_Key0			EQU	0x8877
_RecallKey		EQU	0xF807
_MuteKey		EQU	0xF00F
_PowerKey		EQU	0x40BF
_ChannelUpKey		EQU	0x48B7
_ChannelDownKey		EQU	0x08F7
_VolumeUpKey		EQU	0xE01F
_VolumeDownKey		EQU	0xD02F
_ChannelPlus10_Key	EQU	0x28D7
_P_ModeKey		EQU	0x7887
_ModeDownKey		EQU	0x38C7
_ModeUpKey		EQU	0xB847
_StdKey			EQU	0xC837
_SleepKey		EQU	0xC03F
_TV_VideoKey		EQU	0x807F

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

; "UK 103 P" remote control unit
; D'36' +/- 30%
_StartPulseLengthL0a	EQU	D'25'
_StartPulseLengthL1a	EQU	D'47'

; D'347' +/- nn%
_DataPulseLengthL0a	EQU	D'251'
_DataPulseLengthL1a	EQU	D'442'

; D'538' +/- nn%
_DataPulseLengthH0a	EQU	D'443'
_DataPulseLengthH1a	EQU	D'634'

; D'3445' +/- 30%
_FinishPulseLengthH0a	EQU	D'2412'
_FinishPulseLengthH1a	EQU	D'4479'

; Scan codes for "UK 103 P" remote
_UK_MuteKey		EQU	0xC5
_UK_PowerKey		EQU	0xDD
_UK_ChannelUpKey	EQU	0xDF
_UK_ChannelDownKey	EQU	0xE0
_UK_VolumeUpKey		EQU	0xE9
_UK_VolumeDownKey	EQU	0xEA

