;PIC 16F877
;0C..4F - register file 20..7Fh (on page #0)

; port mirror variables 
RAMportA		EQU	20h	; Memory register for PortA
RAMportB		EQU	21h	; Memory register for PortB
RAMportC		EQU	22h	; Memory register for PortC
RAMportD		EQU	23h	; Memory register for PortD
temp			EQU	24h
AddressH		EQU	25h
AddressL		EQU	26h

; used by GetMessageChar
Offset:			EQU	27h
MessageAddrH		EQU	28h
MessageAddrL		EQU	29h
CharCounter		EQU	2Ah

Select			EQU	2Bh
Flag			EQU	2Ch
_Parity			EQU	0x0	; do not change
_Exit			EQU	0x1

RAM_Data		EQU	2Dh
KeepData		EQU	2Eh
TestData		EQU	0x2F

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

NumberBuffer		EQU	0x44
; for 7 digits
;MemoryBuffer		EQU	0x4B

