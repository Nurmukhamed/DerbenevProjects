#if PIC16F870
; 20..7F - register file
BASERAM			EQU	0x20
#endif
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02

IntKeepW		EQU	BASERAM+0x03
IntKeepStatus		EQU	BASERAM+0x04
IntKeepPCLATH		EQU	BASERAM+0x05

SyncByte		EQU	BASERAM+0x06
CommandByte		EQU	BASERAM+0x07
ReplyByte		EQU	BASERAM+0x08
BitMask			EQU	BASERAM+0x09
DataPointer		EQU	BASERAM+0x0A

Flag			EQU	BASERAM+0x0B
_LED_On			EQU	0x3
_DialingInProgress	EQU	0x4

TimeoutG		EQU	BASERAM+0x0C
TimeoutH		EQU	BASERAM+0x0D
TimeoutL		EQU	BASERAM+0x0E

ElapsedTimeG		EQU	BASERAM+0x0F
ElapsedTimeH		EQU	BASERAM+0x10
ElapsedTimeL		EQU	BASERAM+0x11

CounterH		EQU	BASERAM+0x12
CounterL		EQU	BASERAM+0x13

DelayValueH		EQU	BASERAM+0x14
DelayValueL		EQU	BASERAM+0x15

temp			EQU	BASERAM+0x16
ButtonBitMask		EQU	BASERAM+0x17
Offset			EQU	BASERAM+0x18

DialDurationCounterH	EQU	BASERAM+0x19
DialDurationCounterL	EQU	BASERAM+0x1A

ISR_Flag		EQU	BASERAM+0x1B
_DataBit		EQU	0x0
_InterruptOccured	EQU	0x1
_TransferCompleted	EQU	0x2

ISR_BitMask		EQU	BASERAM+0x1C

EE_Address		EQU	BASERAM+0x1D
EE_Data			EQU	BASERAM+0x1E

