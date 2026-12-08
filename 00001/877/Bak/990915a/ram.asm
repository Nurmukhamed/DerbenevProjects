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

