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
_BR9020		EQU	0x02
_BR9040		EQU	0x03
_BR9080		EQU	0x04
; ... and corresponding terminal chars:
_Sel_BR9010	EQU	'1'
_Sel_BR9020	EQU	'2'
_Sel_BR9040	EQU	'3'
_Sel_BR9080	EQU	'4'

