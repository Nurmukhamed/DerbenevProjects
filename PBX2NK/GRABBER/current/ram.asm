#if PIC16F88
; 20..7F - register file
BASERAM			EQU	0x20
#endif
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02
DelayValueH		EQU	BASERAM+0x03
DelayValueL		EQU	BASERAM+0x04

DelayCounterH		EQU	BASERAM+0x05
DelayCounterL		EQU	BASERAM+0x06
DelayProcCounter	EQU	BASERAM+0x07

ADC_Result		EQU	BASERAM+0x08
LoopCounter		EQU	BASERAM+0x09
Flag			EQU	BASERAM+0x0A
_GotResult		EQU	0x0
_B			EQU	0x1
_KeepB			EQU	0x2

BinaryDataCounter	EQU	BASERAM+0x0B
BinaryDataMask		EQU	BASERAM+0x0C

Offset			EQU	BASERAM+0x0D
PulseCounterH		EQU	BASERAM+0x0E
PulseCounterL		EQU	BASERAM+0x0F
DataH			EQU	BASERAM+0x10
DataL			EQU	BASERAM+0x11

TempData		EQU	BASERAM+0x12
ErrorCode		EQU	BASERAM+0x13
ACI_SendData		EQU	BASERAM+0x14
ACI_BitCounter		EQU	BASERAM+0x15

TimeoutCounterG		EQU	BASERAM+0x16
TimeoutCounterH		EQU	BASERAM+0x17
TimeoutCounterL		EQU	BASERAM+0x18

RX_Buffer		EQU	0xA0
_RX_BufferLength	EQU	0xFF-RX_Buffer+1
TX_Buffer		EQU	0x50
_TX_BufferLength	EQU	0x6F-TX_Buffer+1
RX_ByteCounter		EQU	BASERAM+0x20
TX_ByteCounter		EQU	BASERAM+0x21
RX_DataPointer		EQU	BASERAM+0x22
TX_DataPointer		EQU	BASERAM+0x23
