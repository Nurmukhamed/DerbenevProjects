;PIC 16F84
;0C..3F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG, used by Delay5ms,
temp			EQU	0Fh	; temporary location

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

temp1			EQU	30h	; used by Delay5ms
temp2			EQU	31h	; used by Delay5ms
temp3			EQU	32h	; used by Delay100ms
temp4			EQU	33h	; used by Delay100ms
temp5			EQU	34h	; used by Delay1s
temp6			EQU	35h	; used by Delay1s
temp7			EQU	36h	; used by InKey
temp8			EQU	37h	; used by InKey
KeyCode			EQU	38h	; used by InKey
KeySelMask		EQU	39h	; used by InKey
temp9			EQU	3Ah	; used by Beep
Freq			EQU	3Bh	; used by Beep
TempFreq		EQU	3Ch	; used by Beep
BeepLengthH		EQU	3Dh	; used by Beep
BeepLengthL		EQU	3Eh	; used by Beep

