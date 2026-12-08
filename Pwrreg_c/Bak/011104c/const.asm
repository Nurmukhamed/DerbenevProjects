; PIC 16F84
;--------- Constants -------------------
TRUE	EQU	1
FALSE	EQU	0

_ErrorFlashCounter	EQU	D'2000'	; for LEE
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

; D'51' +/- 30%
_DataPulseLengthL0	EQU	D'36'
_DataPulseLengthL1	EQU	D'66'

; D'98' +/- 30%
_DataPulseLengthH0	EQU	D'69'
_DataPulseLengthH1	EQU	D'127'

