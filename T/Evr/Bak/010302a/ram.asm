;PIC 16F84
;0C..4F - register file

#if PIC16F84
Code00		EQU	15h
Code01		EQU	16h
Code02		EQU	17h
Code03		EQU	18h
Code04		EQU	19h
Code05		EQU	1Ah
#else
Code00		EQU	20h
Code01		EQU	21h
Code02		EQU	22h
Code03		EQU	23h
Code04		EQU	24h
Code05		EQU	25h
#endif

#if PIC16F84
R0x0C		EQU	0x0C
#else
R0x0C		EQU	0x26
#endif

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

EE_RAM		EQU	1Bh

