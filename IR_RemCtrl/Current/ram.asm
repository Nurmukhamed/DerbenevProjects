;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG, used by Delay5ms,

; Used by DisplayGreetings
Dly_temp		EQU	0fh
Offset1:		EQU	10h

; Used by PutIRcommand
CharCounter		EQU	11h
HighMessageAddr		EQU	12h
LowMessageAddr		EQU	13h

; Used by InKey
temp7			EQU	14h
temp8			EQU	15h
KeySelMask		EQU	16h
KeyCode			EQU	17h
KeyTimeCount		EQU	18h
Flag			EQU	19h
_KeyPressed		EQU	.1	; bit 1
_GenHighState		EQU	.2	; bit 2 - used by PulseGen
_Finished		EQU	.3	; bit 3 - used by PulseGen
_LowLevel		EQU	.4	; bit 4 - used by PulseGen
_ActivateLED		EQU	.5	; bit 5 - used by BigPulseGen

ReadKeyCode		EQU	1Ah

; Used By Beep
temp9			EQU	1Bh
BeepLengthH		EQU	1Ch
BeepLengthL		EQU	1Dh
Freq			EQU	1Eh
TempFreq		EQU	1Fh

; Used by PulseGen
LowLevelHFCounter	EQU	20h
HighLevelHFCounter	EQU	21h

TimeCounterH		EQU	22h			
TimeCounterL		EQU	23h

; Used by Delay
DelayValue		EQU	24h	; delay value

CommandByte		EQU	25h
