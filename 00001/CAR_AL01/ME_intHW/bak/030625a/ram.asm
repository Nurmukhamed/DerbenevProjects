#if PIC16F628
; 20..7F - register file
BASERAM		EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02

ByteCounter		EQU	BASERAM+0x03

RX_Buffer		EQU	0xA0
_RX_BufferLength	EQU	0xB3-RX_Buffer+1
TX_Buffer		EQU	0x50
_TX_BufferLength	EQU	0x6F-TX_Buffer+1
RX_ByteCounter		EQU	BASERAM+0x10
TX_ByteCounter		EQU	BASERAM+0x11
RX_DataPointer		EQU	BASERAM+0x12
TX_DataPointer		EQU	BASERAM+0x13

