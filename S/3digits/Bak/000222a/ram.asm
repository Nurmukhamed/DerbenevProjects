;PIC 16F84
;0C..4F - register file

Offset			EQU	12h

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

Mode			EQU	28h

Flag			EQU	29h
_Button0_Pressed	EQU	0
_Button1_Pressed	EQU	1
_Button2_Pressed	EQU	2

select_temp		EQU	2Ah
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
Button2_CounterL	EQU	41h
Button2_CounterH	EQU	42h

Digit0			EQU	43h
Digit1			EQU	44h
Digit2			EQU	45h

