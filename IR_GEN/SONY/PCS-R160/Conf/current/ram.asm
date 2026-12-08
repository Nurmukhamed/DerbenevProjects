#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM			EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportAtemp		EQU	BASERAM+0x02
RAMportBtemp		EQU	BASERAM+0x03

temp			EQU	BASERAM+0x04
ByteCounter		EQU	BASERAM+0x05

IR_Code			EQU	BASERAM+0x06
IR_Code01		EQU	BASERAM+0x07
IR_Code02		EQU	BASERAM+0x08
HexValue		EQU	BASERAM+0x09
FreqCounter		EQU	BASERAM+0x0A
TX_KeepChar		EQU	BASERAM+0x0B

DelayVal01		EQU	BASERAM+0x0C
DelayVal02		EQU	BASERAM+0x0D

RX_ByteCounter		EQU	BASERAM+0x20
TX_ByteCounter		EQU	BASERAM+0x21
RX_DataPointer		EQU	BASERAM+0x22
TX_DataPointer		EQU	BASERAM+0x23

RX_Buffer		EQU	0xA0
_RX_BufferLength	EQU	0xFF-RX_Buffer+1
TX_Buffer		EQU	0x50
_TX_BufferLength	EQU	0x6F-TX_Buffer+1

