#if PIC16F628
; 20..7F - register file
BASERAM			EQU	0x20
#endif

FillInterval		EQU	BASERAM+0x00

PrevPortState		EQU	BASERAM+0x01

Offset			EQU	BASERAM+0x02
KeepW			EQU	BASERAM+0x03
KeepSTATUS		EQU	BASERAM+0x04

Flag			EQU	BASERAM+0x05
_IntComplete		EQU	0x0

temp			EQU	BASERAM+0x06

; Variables for interrupt handle procedures
RAMportA		EQU	BASERAM+0x07	; Memory register for PortA
RAMportAtemp		EQU	BASERAM+0x08	; temp for WREG
RAMportB		EQU	BASERAM+0x09	; Memory register for PortB
RAMportBtemp		EQU	BASERAM+0x0A	; temp for WREG

FlashCounterH		EQU	BASERAM+0x0B
FlashCounterL		EQU	BASERAM+0x0C
PowerLevelCounter	EQU	BASERAM+0x0D

DelayVal01		EQU	BASERAM+0x0E

ElapsedTimeG		EQU	BASERAM+0x0F
ElapsedTimeH		EQU	BASERAM+0x10
ElapsedTimeL		EQU	BASERAM+0x11

TimeoutG		EQU	BASERAM+0x12
TimeoutH		EQU	BASERAM+0x13
TimeoutL		EQU	BASERAM+0x14

RX_TempChar		EQU	BASERAM+0x15

Test01			EQU	BASERAM+0x16
TempChar		EQU	BASERAM+0x17

PowerLevel0		EQU	BASERAM+0x20	;
PowerLevel1		EQU	BASERAM+0x21	;
PowerLevel2		EQU	BASERAM+0x22	;
PowerLevel3		EQU	BASERAM+0x23	;
PowerLevel4		EQU	BASERAM+0x24	;
PowerLevel5		EQU	BASERAM+0x25	;
PowerLevel6		EQU	BASERAM+0x26	;

