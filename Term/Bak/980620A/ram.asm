;PIC 16F84
;0C..3F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG, used by Delay5ms,
temp			EQU	0Fh	; ; common temp var - used by display control procedures

LCDdataW		EQU	12h	; used by PutData2LED
LCDbyte			EQU	13h	; used by PutByte2LED
test			EQU	14h
Counter			EQU	15h
PortBstatus		EQU	16h	; used by LCDbusyCheck
KeepPortAstatus		EQU	17h	; used by LCDbusyCheck
KeepPortBstatus		EQU	18h	; used by LCDbusyCheck

DDRAMaddr		EQU	19h	;

; Used by Win2LCD
InputCode		EQU	1Ah
Offset:			EQU	1Bh

; Used by DisplayGreetings
CharCounter		EQU	1Ch
Offset1:		EQU	1Dh

temp1			EQU	20h	; used by Delay5ms
temp2			EQU	21h	; used by Delay5ms
temp3			EQU	22h	; used by Delay100ms
temp4			EQU	23h	; used by Delay100ms
temp5			EQU	24h	; used by Delay1s
temp6			EQU	25h	; used by Delay1s
temp7			EQU	26h	; used by InKey
temp8			EQU	27h	; used by InKey
KeyCode			EQU	28h	; used by InKey
KeySelMask		EQU	29h	; used by InKey
temp9			EQU	2Ah	; used by Beep
Freq			EQU	2Bh	; used by Beep
TempFreq		EQU	2Ch	; used by Beep
BeepLengthH		EQU	2Dh	; used by Beep
BeepLengthL		EQU	2Eh	; used by Beep
BCD_Result		EQU	2Fh	; used by Bin2BCD
BCD_temp		EQU	30h	; used by Bin2BCD
temp10			EQU	31h	; used by Bin2BCD
BCD_Value		EQU	32h
KeyTimeCount		EQU	33h	; used by ReadKey
ReadKeyCode		EQU	34h	; used by ReadKey
Flag			EQU	35h	; used by ReadKey
_KeyPressed		EQU	0	; bit 0 - used by ReadKey

HighMessageAddr		EQU	36h	; used by DisplayMessage
LowMessageAddr		EQU	37h	; used by DisplayMessage

