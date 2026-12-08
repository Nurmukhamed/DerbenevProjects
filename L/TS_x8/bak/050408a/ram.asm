#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM		EQU	0x20
#endif

RAMportA	EQU	BASERAM+0x00
RAMportB	EQU	BASERAM+0x01
temp		EQU	BASERAM+0x02
TempChar	EQU	BASERAM+0x03

DelayVal01	EQU	BASERAM+0x04
DelayVal02	EQU	BASERAM+0x05

DS1820_BitCounter	EQU	BASERAM+0x06
DS1820_Command		EQU	BASERAM+0x07

DelayValueH		EQU	BASERAM+0x08
DelayValueL		EQU	BASERAM+0x09

DSMAG			EQU	BASERAM+0x0A
DSSIGN			EQU	BASERAM+0x0B

DS1820_ReadData		EQU	BASERAM+0x0C

HexValue		EQU	BASERAM+0x0D

EnvTemperatureI		EQU	BASERAM+0x0E
EnvTemperatureD		EQU	BASERAM+0x0F

Offset			EQU	BASERAM+0x10
DataSetAddrH		EQU	BASERAM+0x11
DataSetAddrL		EQU	BASERAM+0x12

SensorPresenseFlag	EQU	BASERAM+0x13
Flag			EQU	BASERAM+0x14
_FirstEntry		EQU	0x0

TerminalTextBuffer	EQU	BASERAM+0x20
TerminalTextBufferEnd	EQU	BASERAM+0x3F
_TerminalTextBufferLength	EQU	TerminalTextBufferEnd-TerminalTextBuffer

EnvTemperatureText	EQU	BASERAM+0x40
