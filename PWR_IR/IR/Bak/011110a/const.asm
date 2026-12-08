; PIC 16F84
;--------- Constants -------------------
TRUE	EQU	1
FALSE	EQU	0

; during active interval it means interval between starting pulses
_FillValue		EQU	D'10'

_ErrorFlashCounter	EQU	D'2000'		; for LED
_FlashCounter		EQU	D'20000'	; for LED

_EEPROM_ReadError	EQU	0x01
_EE_NoAckError		EQU	0x02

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
_KeyPrefix	EQU	0xE0E0
_Key1		EQU	0x20DF
_Key2		EQU	0xA05F
_Key3		EQU	0x609F
_Key4		EQU	0x10EF
_Key5		EQU	0x906F
_Key6		EQU	0x50AF
_Key7		EQU	0x30CF
_Key8		EQU	0xB04F
_Key9		EQU	0x708F
_Key0		EQU	0x8877
_RecallKey	EQU	0xF807
_Mute		EQU	0xF00F
_Power		EQU	0x40BF
_ChannelUp	EQU	0x48B7
_ChannelDown	EQU	0x08F7
_VolumeUp	EQU	0xE01F
_VolumeDown	EQU	0xD02F
_ChannelPlus10	EQU	0x28D7
_P_Mode		EQU	0x7887
_ModeDown	EQU	0x38C7
_ModeUp		EQU	0xB847
_Std		EQU	0xC837
_Sleep		EQU	0xC03F
_TV_Video	EQU	0x807F

