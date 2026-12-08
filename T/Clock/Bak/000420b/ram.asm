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

Mode			EQU	28h

Flag			EQU	29h
_Button0_Pressed	EQU	0
_Button1_Pressed	EQU	1
_Timeout		EQU	2
_TimeUpdated		EQU	3
_HalfSecond		EQU	4
_InterruptOccured	EQU	5

select_temp		EQU	2Ah
RT_Counter0		EQU	2bh
RT_Counter1		EQU	2ch
RT_Second		EQU	2dh
RT_Minute		EQU	2eh
RT_Hour			EQU	2fh
RT_Day			EQU	30h
RT_Month		EQU	31h

DisplayDigit0		EQU	32h
DisplayDigit1		EQU	33h
DisplayDigit2		EQU	34h
DisplayDigit3		EQU	35h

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

TMP0			EQU	41h
TMP1			EQU	42h
TMP2			EQU	43h
DSSIGN			EQU	44h
DSMAG			EQU	45h
int_temp1		EQU	46h
CurrentTemperature	EQU	47h
TempCounter		EQU	48h

Result			EQU	49h

