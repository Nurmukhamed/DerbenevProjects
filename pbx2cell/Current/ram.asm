;PIC 16F877
;0C..4F - register file 20..7Fh (on page #0)

; port mirror variables 
RAMportA		EQU	0x20	; Memory register for PortA
RAMportB		EQU	0x21	; Memory register for PortB
RAMportC		EQU	0x22	; Memory register for PortC
RAMportD		EQU	0x23	; Memory register for PortD
RAMreg			EQU	0x24
temp			EQU	0x25
AddressH		EQU	0x26
AddressL		EQU	0x27

; used by GetMessageChar
Offset			EQU	0x28
MessageAddrH		EQU	0x29
MessageAddrL		EQU	0x2A
CharCounter		EQU	0x2B

Select			EQU	0x2C
Flag			EQU	0x2D
_Parity			EQU	0x0	; do not change
_Exit			EQU	0x1
_ToneGen		EQU	0x2
_CheckDigitTimeout	EQU	0x3
_CheckFor8		EQU	0x4

RAM_Data		EQU	0x2E
ErrorCode		EQU	0x2F

DelayTemp1		EQU	0x30
DelayTemp2		EQU	0x31

TempChar		EQU	0x32
RX_TempChar		EQU	0x33	
CompareValue		EQU	0x34

; communication variables
PacketNumberW		EQU	0x35
PacketNumberR		EQU	0x36
ChecksumW		EQU	0x37
ChecksumR		EQU	0x38
DataLengthW		EQU	0x49
DataLengthR		EQU	0x3A

TimeoutG		EQU	0x3B
TimeoutH		EQU	0x3C
TimeoutL		EQU	0x3D

TxData			EQU	0x3E
RAM_TXSTA		EQU	0x3F

; CheckResponse nn
TempValue		EQU	0x40
TempAddr		EQU	0x41
PacketSize		EQU	0x42
KeepL			EQU	0x43

HexValue		EQU	0x44
KeepW			EQU	0x45
State			EQU	0x46

ElapsedTimeH		EQU	0x47
ElapsedTimeL		EQU	0x48
ElapsedTimeG		EQU	0x49

TempCount		EQU	0x4A
CurrentDigit		EQU	0x4B
DigitsCounter		EQU	0x4C
WaitCounter		EQU	0x4D

FlashCountH		EQU	0x4E
FlashCountL		EQU	0x4F

NumberBuffer		EQU	0x50
; for 7+3 digits
_NumberBufferLength	EQU	D'10'	; do not change
;MemoryBuffer		EQU	0x5D

