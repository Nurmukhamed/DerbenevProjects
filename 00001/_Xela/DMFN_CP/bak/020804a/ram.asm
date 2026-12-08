; PIC 16F877
; 0C..4F - register file 20..7Fh (on page #0)

; port mirror variables 
RAMportA		EQU	0x20	; Memory register for PortA
RAMportB		EQU	0x21	; Memory register for PortB
RAMportC		EQU	0x22	; Memory register for PortC
RAMportD		EQU	0x23	; Memory register for PortD
RAMportE		EQU	0x24	; Memory register for PortE

RAMportAtemp		EQU	0x25	; Memory register for PortA
RAMportBtemp		EQU	0x26	; Memory register for PortB
RAMportCtemp		EQU	0x27	; Memory register for PortC
RAMportDtemp		EQU	0x28	; Memory register for PortD
RAMportEtemp		EQU	0x29	; Memory register for PortE

temp			EQU	0x2A
Offset			EQU	0x2B
State			EQU	0x2C
ErrorCode		EQU	0x2D
DelayVal01		EQU	0x2E
TempChar		EQU	0x2F
RX_TempChar		EQU	0x30

Flag			EQU	0x31
_Parity			EQU	0x0

DataSetAddrL		EQU	0x32
DataSetAddrH		EQU	0x33
DataSetLength		EQU	0x34

ByteCounter		EQU	0x35
KeepW			EQU	0x36

HexValue		EQU	0x37

