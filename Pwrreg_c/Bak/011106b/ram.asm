;PIC 16F84
;0C..4F - register file


FillInterval		EQU	0x11
PrevPortState		EQU	0x12

Offset			EQU	0x13
KeepW			EQU	0x14
KeepSTATUS		EQU	0x15

Flag			EQU	0x16
_Success		EQU	0x0
_IntComplete		EQU	0x1
_LowLevel		EQU	0x2
_DataError		EQU	0x3

temp			EQU	0x17

; Variables for interrupt handle procedures
RAMportA		EQU	0x18	; Memory register for PortA
RAMportAtemp		EQU	0x19	; temp for WREG
RAMportB		EQU	0x1A	; Memory register for PortB
RAMportBtemp		EQU	0x1B	; temp for WREG

FlashCounterH		EQU	0x1C
FlashCounterL		EQU	0x1D
PowerLevelCounter	EQU	0x1E

EE_AddressL		EQU	0x1F
EE_DataL		EQU	0x20
EE_Command		EQU	0x21
ByteCounter		EQU	0x22
DelayVal01		EQU	0x23

ChannelNumber		EQU	0x24
PowerLevel		EQU	0x25
IR_CurrentDigit		EQU	0x26
IR_LengthCounterL	EQU	0x27
IR_LengthCounterH	EQU	0x28

ElapsedTimeG		EQU	0x29
ElapsedTimeH		EQU	0x2A
ElapsedTimeL		EQU	0x2B

TimeoutG		EQU	0x2C
TimeoutH		EQU	0x2D
TimeoutL		EQU	0x2E

State			EQU	0x2F
RX_CharsCount		EQU	0x30

IR_BitCounter		EQU	0x31

CompareDataH		EQU	0x32
CompareDataL		EQU	0x33
IR_BitMask		EQU	0x34

IR_DataBuffer		EQU	0x35
;			EQU	0x36
;			EQU	0x37
;			EQU	0x38
_IR_DataBufferLength	EQU	0x38-IR_DataBuffer+1


PowerLevel0		EQU	0x40	;
PowerLevel1		EQU	0x41	;
PowerLevel2		EQU	0x42	;
PowerLevel3		EQU	0x43	;
PowerLevel4		EQU	0x44	;
PowerLevel5		EQU	0x45	;
PowerLevel6		EQU	0x46	;

