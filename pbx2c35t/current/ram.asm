; PIC16C622A
; 20..7Fh
; port mirror variables 
RAMportA		EQU	0x20	; Memory register for PortA
RAMportB		EQU	0x21	; Memory register for PortB
temp			EQU	0x22

DATA00			EQU	0x23
DATA01			EQU	0x24
DATA02			EQU	0x25

Offset			EQU	0x26

Flag			EQU	0x27
_Parity			EQU	0x0	; do not change

_Success		EQU	0x1
_DTMF_Dial		EQU	0x1

_ToneGen		EQU	0x2
_CheckDigitTimeout	EQU	0x3
_CheckFor8		EQU	0x4
_ReadPacketNumber	EQU	0x5
_FlashLED		EQU	0x6
_NoDataCompare		EQU	0x7

DelayTemp1		EQU	0x28
DelayTemp2		EQU	0x29
DelayTemp3		EQU	0x2A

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

ElapsedTimeH		EQU	0x34
ElapsedTimeL		EQU	0x35
ElapsedTimeG		EQU	0x36

TxData			EQU	0x37

KeepW			EQU	0x38
State			EQU	0x39

TempCount		EQU	0x3A
CurrentDigit		EQU	0x3B
DigitsCounter		EQU	0x3C
WaitCounter		EQU	0x3D

FlashCountH		EQU	0x3E
FlashCountL		EQU	0x3F

DataSetAddrH		EQU	0x40
DataSetAddrL		EQU	0x41
DataSetLength		EQU	0x42
ByteCounter		EQU	0x43
DataTemp		EQU	0x44

PhoneDataCounter	EQU	0x45

RT_TalkTimeCounterL	EQU	0x46
RT_TalkTimeCounterH	EQU	0x47
TalkTimeCounterL	EQU	0x48
TalkTimeCounterH	EQU	0x49
EE_AddressL		EQU	0x4A
EE_Command		EQU	0x4B
EE_DataH		EQU	0x4C
EE_DataL		EQU	0x4D

HexValue		EQU	0x4F	; used by CriticalError
SelectionChar		EQU	HexValue

; used by Bin2BCD
bin1			EQU	RT_TalkTimeCounterL
bin2			EQU	RT_TalkTimeCounterH
bcd1			EQU	EE_DataH
bcd2			EQU	EE_DataL
bcd3			EQU	EE_Command
NumberBuffer		EQU	0x50
; for 7+3 digits
_NumberBufferLength	EQU	D'10'	; do not change
nGSM_PR0		EQU	0x5A
nGSM_PR1		EQU	0x5B
nGSM_PR2		EQU	0x5C

DiallingPrefixLength	EQU	0x5D
DataLength		EQU	0x5E
CurrentFSR		EQU	0x5F

EE_Buffer		EQU	0x60
EE_BufferEnd		EQU	EE_Buffer+0x0F
; GSM provider number as chars
GSM_PR0			EQU	EE_Buffer+4
GSM_PR1			EQU	EE_Buffer+5
GSM_PR2			EQU	EE_Buffer+6
DiallingPrefix		EQU	EE_Buffer+7
DiallingPrefixEnd	EQU	EE_Buffer+0xD
LogFlag			EQU	EE_Buffer+0xF
_DoLogging		EQU	0x0
_ME_Log			EQU	0x1
_ProviderRestricted	EQU	0x4
_UseTermination		EQU	0x5
_TermCode		EQU	0x6	; 0=='*', 1=='#'
_DirectDial		EQU	0x7

DialNumberBuffer	EQU	0x70
DialNumberBufferEnd	EQU	DialNumberBuffer+0x0E

; in page 01
Flag1			EQU	0x20
_LastCallMade		EQU	0x0
IntervalCounter		EQU	0x21
ShortTimeCallCounter	EQU	0x22

; in page 01
ME_ReadBuffer		EQU	0xA0
ME_ReadBufferEnd	EQU	0xEF
_ME_ReadBufferLength	EQU	ME_ReadBufferEnd-ME_ReadBuffer

