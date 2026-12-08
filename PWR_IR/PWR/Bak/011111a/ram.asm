#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 16C622A
; 20..6F - register file
#endif

FillInterval		EQU	0x20

PrevPortState		EQU	0x21

Offset			EQU	0x21
KeepW			EQU	0x22
KeepSTATUS		EQU	0x23

Flag			EQU	0x24
_IntComplete		EQU	0x0

temp			EQU	0x25

; Variables for interrupt handle procedures
RAMportA		EQU	0x26	; Memory register for PortA
RAMportAtemp		EQU	0x27	; temp for WREG
RAMportB		EQU	0x28	; Memory register for PortB
RAMportBtemp		EQU	0x29	; temp for WREG

FlashCounterH		EQU	0x2A
FlashCounterL		EQU	0x2B
PowerLevelCounter	EQU	0x2C

DelayVal01		EQU	0x2D

ElapsedTimeG		EQU	0x2E
ElapsedTimeH		EQU	0x2F
ElapsedTimeL		EQU	0x30

TimeoutG		EQU	0x31
TimeoutH		EQU	0x32
TimeoutL		EQU	0x33

RX_TempChar		EQU	0x34

Test01			EQU	0x35
TempChar		EQU	0x36

PowerLevel0		EQU	0x40	;
PowerLevel1		EQU	0x41	;
PowerLevel2		EQU	0x42	;
PowerLevel3		EQU	0x43	;
PowerLevel4		EQU	0x44	;
PowerLevel5		EQU	0x45	;
PowerLevel6		EQU	0x46	;

