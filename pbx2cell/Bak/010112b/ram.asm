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
_Exit			EQU	0
;_IR_LED_on		EQU	1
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
	
