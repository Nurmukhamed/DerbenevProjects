#if PIC16F628
; PIC 16F628
; 20..7F - register file
BASERAM		EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportAtemp		EQU	BASERAM+0x02
RAMportBtemp		EQU	BASERAM+0x03
temp			EQU	BASERAM+0x04
Offset			EQU	BASERAM+0x05
LED_Digit		EQU	BASERAM+0x06
RefreshCounter		EQU	BASERAM+0x07

Digit0			EQU	BASERAM+0x08
Digit1			EQU	BASERAM+0x09
Digit2			EQU	BASERAM+0x0A
Digit3			EQU	BASERAM+0x0B

ErrorCode		EQU	BASERAM+0x0C
State			EQU	BASERAM+0x0D

ButtonFlags		EQU	BASERAM+0x0E
_ModeButtonPressed	EQU	0x0
_StartButtonPressed	EQU	0x1
;_ModeButtonPressed	EQU	0x0
;_StartButtonPressed	EQU	0x1

BCD_SecondsH		EQU	BASERAM+0x0F
BCD_Seconds		EQU	BASERAM+0x10
BCD_Minutes		EQU	BASERAM+0x11
BCD_Hours		EQU	BASERAM+0x12

Mode			EQU	BASERAM+0x13
_ShowSecondsH		EQU	0x00	; should be zero
_ShowSeconds		EQU	0x01
_ShowMinutes		EQU	0x02
_MaxModes		EQU	0x02 ; 0x03	; maximum value

DelayVal01		EQU	BASERAM+0x14
DelayVal02		EQU	BASERAM+0x15
CycleCounter		EQU	BASERAM+0x16

Flag			EQU	BASERAM+0x17
_FuncResult		EQU	0x0

FuncValueH		EQU	BASERAM+0x18
FuncValueL		EQU	BASERAM+0x19

;BCD			EQU	BASERAM+0x20

