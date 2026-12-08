;PIC 16F84
;0C..4F - register file

Offset			EQU	12h

; used by interrupt routine to count once per second

ElapsedTimeL		EQU	16h	; Low byte of Timeout value
ElapsedTimeH		EQU	17h	; High byte of timeout value
ElapsedTimeG		EQU	18h	; Third byte of timeout value

BitMask			EQU	19h	;used by LED_OutDigit
LED_Digit		EQU	1Ah	;used by LED_OutDigit
LED_Byte		EQU	1Bh	;
;LED_DigitsCounter	EQU	1Ch	;current digit number (Used by LED_OutDigit)
LED_Data		EQU	1Dh	;7-segment code
int_temp		EQU	1Eh	; used by IntHandle

State			EQU	1Fh	;State of the program

CurrentDigit		EQU	20h
DelayValue		EQU	21h
DelayTemp		EQU	22h

KeepW			EQU	23h
KeepSTATUS		EQU	24h

TimeoutG		EQU	25h
TimeoutH		EQU	26h
TimeoutL		EQU	27h

Flag			EQU	29h
_SetButtonPressed	EQU	0
_PlusButtonPressed	EQU	1
_MinusButtonPressed	EQU	2
_StartButtonPressed	EQU	3
_StopButtonPressed	EQU	4
_Timeout		EQU	5
_TimeUpdated		EQU	6
_HalfSecond		EQU	7
	
select_temp		EQU	2Ah
RT_Counter0		EQU	2bh
RT_Counter1		EQU	2ch
RT_Second		EQU	2dh
RT_Minute		EQU	2eh

EE_Data			EQU	2Fh

DisplayDigit0		EQU	32h
DisplayDigit1		EQU	33h

TimeSetting		EQU	34h
int_temp1		EQU	35h

; used by Bin2BCD
BCD_temp		EQU	36h
BCD_Result		EQU	37h
temp			EQU	38h

; Variables for interrupt handle procedures
RAMportA		EQU	39h	; Memory register for PortA
RAMportAtemp		EQU	3Ah	; temp for WREG
RAMportB		EQU	3Bh	; Memory register for PortB
RAMportBtemp		EQU	3Ch	; temp for WREG

Button0_CounterL	EQU	3Dh
Button0_CounterH	EQU	3Eh
Button1_CounterL	EQU	3Fh
Button1_CounterH	EQU	40h

EnableFlag		EQU	41h	; for EEPROM procedure

ChecksumH		EQU	42h
ChecksumL		EQU	43h
Memory			EQU	44h

