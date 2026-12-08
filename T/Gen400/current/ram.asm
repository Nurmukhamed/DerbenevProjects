#if PIC16F630
; 20..5F - register file
BASERAM			EQU	0x20
#endif
RAMportAtemp		EQU	BASERAM+0x00
RAMportA		EQU	BASERAM+0x01
RAMportCtemp		EQU	BASERAM+0x02
RAMportC		EQU	BASERAM+0x03

Flag			EQU	BASERAM+0x05
_Freq400		EQU	0x0
_Selection		EQU	0x1
_Pressed		EQU	0x2
_EnableGen		EQU	0x3
_State			EQU	0x4

KeepState		EQU	BASERAM+0x06
LoopCounter		EQU	BASERAM+0x07

PeriodCounterH		EQU	BASERAM+0x08
PeriodCounterL		EQU	BASERAM+0x09

PeriodCounterMaxH	EQU	BASERAM+0x0A
PeriodCounterMaxL	EQU	BASERAM+0x0B

PauseIntervalH		EQU	BASERAM+0x0C
PauseIntervalL		EQU	BASERAM+0x0D

Buttons			EQU	BASERAM+0x0E
PlusButtonCounter	EQU	BASERAM+0x0F
MinusButtonCounter	EQU	BASERAM+0x10
FreqButtonCounter	EQU	BASERAM+0x11

PauseIntervalH_400	EQU	BASERAM+0x12
PauseIntervalL_400	EQU	BASERAM+0x13

PauseIntervalH_600	EQU	BASERAM+0x14
PauseIntervalL_600	EQU	BASERAM+0x15

DelayValue		EQU	BASERAM+0x16

