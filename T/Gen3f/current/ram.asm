;#if PIC16F630
; 20..5F - register file
BASERAM			EQU	0x20
;#endif
RAMportAtemp		EQU	BASERAM+0x00
RAMportA		EQU	BASERAM+0x01
RAMportCtemp		EQU	BASERAM+0x02
RAMportC		EQU	BASERAM+0x03

Flag			EQU	BASERAM+0x05
_FirstEntry		EQU	0x0
_FirstEntry1		EQU	0x1
_EnableGen		EQU	0x3

KeepState		EQU	BASERAM+0x06
LoopCounter		EQU	BASERAM+0x07

PeriodCounterH		EQU	BASERAM+0x08
PeriodCounterL		EQU	BASERAM+0x09

PeriodCounterMaxH	EQU	BASERAM+0x0A
PeriodCounterMaxL	EQU	BASERAM+0x0B

PauseIntervalH		EQU	BASERAM+0x0C
PauseIntervalL		EQU	BASERAM+0x0D

Buttons			EQU	BASERAM+0x0E
StartStopButtonCounter	EQU	BASERAM+0x0F
SelectButtonCounter	EQU	BASERAM+0x10

DelayValue		EQU	BASERAM+0x16
Frequency		EQU	BASERAM+0x17
