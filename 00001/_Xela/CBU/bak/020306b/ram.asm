; PIC16C622A
; 20..7Fh
; port mirror variables 
temp			EQU	0x20
DelayCounterH		EQU	0x21
DelayCounterL		EQU	0x22
TempChar		EQU	0x23
RX_TempChar		EQU	0x24

DTMF_Code		EQU	0x25
BitMask			EQU	0x26
ScanMask		EQU	0x27

; Variables for interrupt handle procedures
RAMportA		EQU	0x28	; Memory register for PortA
RAMportAtemp		EQU	0x29	; temp for WREG
RAMportB		EQU	0x2A	; Memory register for PortB
RAMportBtemp		EQU	0x2B	; temp for WREG

SelectCode		EQU	0x2C

State			EQU	0x37
Offset			EQU	0x38

LED_CounterH		EQU	0x39
LED_CounterL		EQU	0x3A

OutRAM			EQU	0x3B

EE_Address		EQU	0x3E
EE_Data			EQU	0x3F

L_DelayCounterH		EQU	0x40
L_DelayCounterL		EQU	0x41

SlowdownCounter		EQU	0x42

Checksum		EQU	0x43
Effect03_Counter	EQU	0x44
CounterBeforeEE_Write	EQU	0x45

DelayVal01		EQU	0x46
DelayVal02		EQU	0x47

EE_Buffer		EQU	0x48	; for sig+1+2+1(checksum)
_EE_BufferLength	EQU	0x5
