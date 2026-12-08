#if PIC16F630
; 20..5F - register file
BASERAM			EQU	0x20
#endif
RAMportAtemp		EQU	BASERAM+0x00
RAMportA		EQU	BASERAM+0x01
RAMportCtemp		EQU	BASERAM+0x02
RAMportC		EQU	BASERAM+0x03

ButtonCounter		EQU	BASERAM+0x04
Flag			EQU	BASERAM+0x05
_Freq400		EQU	0x0
_Selection		EQU	0x1
_Pressed		EQU	0x2
_FirstPress		EQU	0x3

KeepState		EQU	BASERAM+0x06
LoopCounter		EQU	BASERAM+0x07


