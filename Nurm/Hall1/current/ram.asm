#if PIC16F870
; 20..7F - register file
BASERAM		EQU	0x20
#endif
RAMportA	EQU	BASERAM+0x00
RAMportB	EQU	BASERAM+0x01
RAMportC	EQU	BASERAM+0x02

;LowCounterG	EQU	BASERAM+0x03
LowCounterH	EQU	BASERAM+0x04
LowCounterL	EQU	BASERAM+0x05

;HighCounterG	EQU	BASERAM+0x06
HighCounterH	EQU	BASERAM+0x07
HighCounterL	EQU	BASERAM+0x08

DelayVal01	EQU	BASERAM+0x09
DelayVal02	EQU	BASERAM+0x0A


State		EQU	BASERAM+0x0B
Offset		EQU	BASERAM+0x0C

ErrorCounter	EQU	BASERAM+0x0D

TempH		EQU	BASERAM+0x0E
TempL		EQU	BASERAM+0x0F

PulseNumber	EQU	BASERAM+0x10
PulseSelected	EQU	BASERAM+0x11

Flags		EQU	BASERAM+0x12
_StartPulseDetected	EQU	0x0

SkipCheckCounter	EQU	BASERAM+0x13

MaxNumberOfPulses	EQU	BASERAM+0x14
