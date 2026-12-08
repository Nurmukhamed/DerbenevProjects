#if PIC16F870
; PIC 16F870
; 20..7F - register file
BASERAM			EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02

RAMportAtemp		EQU	BASERAM+0x03
RAMportBtemp		EQU	BASERAM+0x04

RefreshCounter		EQU	BASERAM+0x05
Offset			EQU	BASERAM+0x06
LED_Digit		EQU	BASERAM+0x07

Digit0			EQU	BASERAM+0x08
Digit1			EQU	BASERAM+0x09
Digit2			EQU	BASERAM+0x0A
Digit3			EQU	BASERAM+0x0B

CycleCounter		EQU	BASERAM+0x0C
State			EQU	BASERAM+0x0D
ErrorCode		EQU	BASERAM+0x0E

DelayVal01		EQU	BASERAM+0x0F
DelayVal02		EQU	BASERAM+0x10
temp			EQU	BASERAM+0x11

BCD_SecondsH		EQU	BASERAM+0x12
BCD_SecondsL		EQU	BASERAM+0x13

ButtonFlags		EQU	BASERAM+0x14
_StartButtonPressed	EQU	0x0
_PlusButtonPressed	EQU	0x1
_MinusButtonPressed	EQU	0x2

FuncValueH		EQU	BASERAM+0x15
FuncValueL		EQU	BASERAM+0x16

Flag			EQU	BASERAM+0x17
_FuncResult		EQU	0x0

