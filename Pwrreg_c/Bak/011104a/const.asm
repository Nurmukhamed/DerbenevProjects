; PIC 16F84
;--------- Constants -------------------
TRUE	EQU	1
FALSE	EQU	0

_ErrorFlashCounter	EQU	D'2000'	; for LEE
_FlashCounter		EQU	D'20000'	; for LED

_EEPROM_ReadError	EQU	0x01
_EE_NoAckError		EQU	0x02

