;PIC 16F84
;0C..4F - register file

Offset			EQU	12h

; used by interrupt routine to count once per second
ElapsedTimeL		EQU	16h	; Low byte of Timeout value
ElapsedTimeH		EQU	17h	; High byte of timeout value
ElapsedTimeG		EQU	18h	; Third byte of timeout value

State			EQU	1Fh	;State of the program

DelayValue		EQU	21h
DelayTemp		EQU	22h

KeepW			EQU	23h
KeepSTATUS		EQU	24h

TimeoutG		EQU	25h
TimeoutH		EQU	26h
TimeoutL		EQU	27h

Mode			EQU	28h

Flag			EQU	29h
_ButtonPressed		EQU	0

; Variables for interrupt handle procedures
RAMportA		EQU	37h	; Memory register for PortA
RAMportAtemp		EQU	38h	; temp for WREG

ErrDelayL		EQU	39H
ErrDelayH		EQU	3Ah
