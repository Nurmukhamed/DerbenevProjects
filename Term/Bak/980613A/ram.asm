;PIC 16F84
;0C..3F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG
temp			EQU	0Fh	; temporary location
temp1			EQU	10h	; used by Delay100s

LEDdataW		EQU	11h	; used by PutData2LED
LEDbyte			EQU	12h	; used by PutByte2LED
test			EQU	13h
Counter			EQU	14h
PortBstatus		EQU	15h	; used by LCDbusyCheck
KeepPortAstatus		EQU	16h	; used by LCDbusyCheck
KeepPortBstatus		EQU	17h	; used by LCDbusyCheck

DDRAMaddr		EQU	18h	;

