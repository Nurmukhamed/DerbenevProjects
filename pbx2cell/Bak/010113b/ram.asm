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
TestData		EQU	2fh

IR_AddressL		EQU	30h
IR_AddressH		EQU	31h
IR_LengthCounterL	EQU	32h
IR_LengthCounterH	EQU	33h

DelayTemp1		EQU	34h
DelayTemp2		EQU	35h

HexValue		EQU	36h

SendIR_AddressL		EQU	37h
SendIR_AddressH		EQU	38h

TempChar		EQU	0x39
RX_TempChar		EQU	0x3A	
CompareValue		EQU	0x3B

; communication variables
PacketNumberW		EQU	0x3C
PacketNumberR		EQU	0x3D
ChecksumW		EQU	0x3E
ChecksumR		EQU	0x3F
DataLengthW		EQU	0x40
DataLengthR		EQU	0x41

TimeoutG		EQU	0x42
TimeoutH		EQU	0x43
TimeoutL		EQU	0x44

TxData			EQU	0x45
RAM_TXSTA		EQU	0x46
MemoryBuffer		EQU	0x47

