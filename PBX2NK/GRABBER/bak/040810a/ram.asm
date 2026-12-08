#if PIC16F88
; 20..7F - register file
BASERAM			EQU	0x20
#endif
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02
DelayValueH		EQU	BASERAM+0x03
DelayValueL		EQU	BASERAM+0x04

RX_Buffer		EQU	0xA0
_RX_BufferLength	EQU	0xFF-RX_Buffer+1
TX_Buffer		EQU	0x50
_TX_BufferLength	EQU	0x6F-TX_Buffer+1
RX_ByteCounter		EQU	BASERAM+0x20
TX_ByteCounter		EQU	BASERAM+0x21
RX_DataPointer		EQU	BASERAM+0x22
TX_DataPointer		EQU	BASERAM+0x23
