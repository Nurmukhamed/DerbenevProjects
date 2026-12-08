; PIC16C622A
; 20..7Fh
Channel			EQU	0x20	; 00..02
; port mirror variables 
RAMportA		EQU	0x21	; Memory register for PortA
RAMportB		EQU	0x22	; Memory register for PortB
temp			EQU	0x23

DATA00			EQU	0x24
DATA01			EQU	0x25
DATA02			EQU	0x26

Offset			EQU	0x27

Flag			EQU	0x28
_Parity			EQU	0x0	; do not change
_Exit			EQU	0x1
_ToneGen		EQU	0x2
_CheckDigitTimeout	EQU	0x3
_CheckFor8		EQU	0x4
_ReadPacketNumber	EQU	0x5
_FlashLED		EQU	0x6
_NoDataCompare		EQU	0x7

DelayTemp1		EQU	0x29
DelayTemp2		EQU	0x2A

TempChar		EQU	0x2B
RX_TempChar		EQU	0x2C	

; communication variables
PacketNumberW		EQU	0x2D
PacketNumberR		EQU	0x2E
ChecksumW		EQU	0x2F
ChecksumR		EQU	0x30

TimeoutG		EQU	0x31
TimeoutH		EQU	0x32
TimeoutL		EQU	0x33

TxData			EQU	0x34

KeepW			EQU	0x35
State			EQU	0x36

ElapsedTimeH		EQU	0x37
ElapsedTimeL		EQU	0x38
ElapsedTimeG		EQU	0x39

TempCount		EQU	0x3A
CurrentDigit		EQU	0x3B
DigitsCounter		EQU	0x3C
WaitCounter		EQU	0x3D

FlashCountH		EQU	0x3E
FlashCountL		EQU	0x3F

NumberBuffer		EQU	0x40
; for 7+3 digits
_NumberBufferLength	EQU	D'10'	; do not change

DataSetAddrH		EQU	0x4B
DataSetAddrL		EQU	0x4C
DataSetLength		EQU	0x4D
ByteCounter		EQU	0x4E
DataTemp		EQU	0x4F
InitConnectionCounter	EQU	0x50
TempState		EQU	0x51
LED_Code		EQU	0x52
LED_Count		EQU	0x53

RT_TalkTimeCounterL	EQU	0x54
RT_TalkTimeCounterH	EQU	0x55
TalkTimeCounterL	EQU	0x56
TalkTimeCounterH	EQU	0x57
EE_AddressH		EQU	0x58
EE_AddressL		EQU	0x59
EE_Command		EQU	0x5A
EE_DataH		EQU	0x5B
EE_DataL		EQU	0x5C

HexValue		EQU	0x5D	; used by CriticalError
SelectionChar		EQU	0x5D
DelayTemp3		EQU	0x5E

EE_Buffer		EQU	0x60
EE_BufferEnd		EQU	0x6F
; GSM provider number ('333' for K-Mobile) as chars
GSM_PR0			EQU	EE_Buffer+4
GSM_PR1			EQU	EE_Buffer+5
GSM_PR2			EQU	EE_Buffer+6

nGSM_PR0		EQU	0x70
nGSM_PR1		EQU	0x71
nGSM_PR2		EQU	0x72

#if PIC16F877
RAMportC		EQU	0x5D
RAMportD		EQU	0x5E
LED_Digit		EQU	0x5F
CurrentFSR		EQU	0x60
TestBuffer		EQU	0x61
_TestBufferLength	EQU	0x15
#endif

