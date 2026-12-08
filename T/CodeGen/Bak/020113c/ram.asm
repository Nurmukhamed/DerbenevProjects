;PIC 16F84
;0C..4F - register file

#if PIC16F84
Flag0		EQU	0x0C
#else
Flag0		EQU	0x26
#endif
_Negative	EQU	0x1
_PacketIsOk	EQU	0x4
_HalfLine	EQU	0x0

#if PIC16F84
R0x0D		EQU	0x0D
#else
R0x0D		EQU	0x27
#endif

#if PIC16F84
R0x0E		EQU	0x0E
#else
R0x0E		EQU	0x28
#endif

#if PIC16F84
R0x0F		EQU	0x0F
#else
R0x0F		EQU	0x29
#endif

#if PIC16F84
R0x10		EQU	0x10
#else
R0x10		EQU	0x2A
#endif

#if PIC16F84
R0x11		EQU	0x11
#else
R0x11		EQU	0x2B
#endif

#if PIC16F84
R0x12		EQU	0x12
#else
R0x12		EQU	0x2C
#endif

#if PIC16F84
R0x13		EQU	0x13
#else
R0x13		EQU	0x2D
#endif

#if PIC16F84
R0x14		EQU	0x14
#else
R0x14		EQU	0x2E
#endif

#if PIC16F84
TempChar	EQU	0x15
#else
TempChar	EQU	0x2F
#endif

#if PIC16F84
temp		EQU	0x16
#else
temp		EQU	0x30
#endif

#if PIC16F84
LineCounter	EQU	0x17
#else
LineCounter	EQU	0x31
#endif

#if PIC16F84
Code00		EQU	18h
Code01		EQU	19h
Code02		EQU	1Ah
Code03		EQU	1Bh
Code04		EQU	1Ch
Code05		EQU	1Dh
Flag		EQU	1Eh
_Error		EQU	0x0
#else
Code00		EQU	32h
Code01		EQU	33h
Code02		EQU	34h
Code03		EQU	35h
Code04		EQU	36h
Code05		EQU	37h
Flag		EQU	38h
_Error		EQU	0x0

TempCode	EQU	0x39
#endif

;EE_RAM		EQU	1Bh

RR0x10		EQU	0x3A
RR0x11		EQU	0x3B
RR0x12		EQU	0x3C
RR01		EQU	0x3D

