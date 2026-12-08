#if PIC16F628
; PIC 16F628
; 20..7F - register file
BASERAM			EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportAtemp		EQU	BASERAM+0x02
RAMportBtemp		EQU	BASERAM+0x03

EE_AddressH		EQU	BASERAM+0x04
EE_AddressL		EQU	BASERAM+0x05
EE_DataL		EQU	BASERAM+0x06

ByteCounter		EQU	BASERAM+0x07
EE_Command		EQU	BASERAM+0x08
Flag			EQU	BASERAM+0x09
_Success		EQU	0x0

PollCounter		EQU	BASERAM+0x0A

DelayVal01		EQU	BASERAM+0x0B
DelayVal02		EQU	BASERAM+0x0C

temp			EQU	BASERAM+0x0D

TempChar		EQU	BASERAM+0x0E
RX_TempChar		EQU	BASERAM+0x0F

PageByteCounter		EQU	BASERAM+0x10

EE_TempBuffer		EQU	0xA0
EE_TempBufferLength	SET	_EE_PageSize

