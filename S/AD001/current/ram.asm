#if PIC16F630
; 20..5F - register file
BASERAM			EQU	0x20
#endif
;--------------------------------------------------------------------

RAMportA		EQU	BASERAM+0x00
RAMportC		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02

DelayValueH		EQU	BASERAM+0x03
DelayValueL		EQU	BASERAM+0x04

DelayVal01		EQU	BASERAM+0x05
DelayVal02		EQU	BASERAM+0x06
