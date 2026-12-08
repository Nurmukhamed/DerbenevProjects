#if PIC16F630
; 20..5F - register file
BASERAM			EQU	0x20
#endif

RAMportC		EQU	BASERAM+0x00
PeriodCounter		EQU	BASERAM+0x01
Flag			EQU	BASERAM+0x02
_EnableChange		EQU	0x0
_ActiveInterval		EQU	0x1
_ActiveStateNumber	EQU	0x2

DelayValue		EQU	BASERAM+0x03

