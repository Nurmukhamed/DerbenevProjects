; PIC 16F84
;--------- Constants -------------------
TRUE	EQU	1
FALSE	EQU	0

_ErrorFlashCounter	EQU	D'2000'	; for LEE
_FlashCounter		EQU	D'20000'	; for LED

_EEPROM_ReadError	EQU	0x01
_EE_NoAckError		EQU	0x02

; D'317' +/- 30%
_StartPulseLengthL0	EQU	D'222'
_StartPulseLengthL1	EQU	D'412'

; D'283' +/- 30%
_StartPulseLengthH0	EQU	D'198'
_StartPulseLengthH1	EQU	D'368'


