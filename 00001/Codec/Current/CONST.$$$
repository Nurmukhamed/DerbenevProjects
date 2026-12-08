; 
;--------- Constants -------------------
TRUE	EQU	1
FALSE	EQU	0

_CR	EQU	0x0D
_LF	EQU	0x0A
_ESC	EQU	0x1B

;--------------------------------------------------------------------
; Supported Device Types
_NotSelected	EQU	0x00
_BR9010		EQU	0x01
_9010_MaxAddress	EQU	0x40-1	; length in words (16 bits)

_BR9020		EQU	0x02
_9020_MaxAddress	EQU	0x80-1	; length in words (16 bits)

_BR9040		EQU	0x03
_9040_MaxAddress	EQU	0x100-1	; length in words (16 bits)

_BR9080		EQU	0x04
_9080_MaxAddress	EQU	0x200-1	; length in words (16 bits)

; ... and corresponding terminal chars:
_Sel_BR9010	EQU	'1'
_Sel_BR9020	EQU	'2'
_Sel_BR9040	EQU	'3'
_Sel_BR9080	EQU	'4'

;--------------------------------------------------------------------
; Error codes:
_WriteError		EQU	0xE0
_DeviceTypeError	EQU	0xE1
_EraseError		EQU	0xE2
_EraseError1		EQU	0xE3
