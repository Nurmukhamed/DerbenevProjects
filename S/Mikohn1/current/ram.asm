#if PIC16F628
; PIC 16F628
; 20..7F - register file
BASERAM			EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02
TempChar		EQU	BASERAM+0x03
RX_TempChar		EQU	BASERAM+0x04

DelayVal01		EQU	BASERAM+0x05
DelayVal02		EQU	BASERAM+0x06

Flag			EQU	BASERAM+0x07
_TimeoutRS232		EQU	0x0
_DataError		EQU	0x1

TimeoutCounterH		EQU	BASERAM+0x08
TimeoutCounterL		EQU	BASERAM+0x09

ByteCounter		EQU	BASERAM+0x0A

DataArea		EQU	BASERAM+0x10
_DataAreaLength		EQU	D'4'

