;PIC 16F84
;0C..4F - register file

KeyCode			EQU	0Ch	;
PowerLevel		EQU	0dh	;
LEDdataH		EQU	0eh
LEDdataL		EQU	0fh
LED_Digit		EQU	10h

Offset			EQU	12h
BCD_temp		EQU	1Ah
BCD_Result		EQU	1Bh
Freq_CountH		EQU	1Ch
Freq_CountL		EQU	1Dh
IntTemp			EQU	1Eh

State			EQU	1Fh	;State of the program
ButtonState		EQU	20h	; 

DelayValue		EQU	21h
DelayTemp		EQU	22h

KeepW			EQU	23h
KeepSTATUS		EQU	24h

Flag			EQU	29h
_AlmostOverflow		EQU	0
_Error			EQU	3
_SelectDigit		EQU	4

temp			EQU	2Bh

; Variables for interrupt handle procedures
RAMportA		EQU	2Ch	; Memory register for PortA
RAMportAtemp		EQU	2Dh	; temp for WREG
RAMportB		EQU	2Eh	; Memory register for PortB
RAMportBtemp		EQU	2Fh	; temp for WREG

CalibratedDelayValue	EQU	0x30
PlusButtonCounterL	EQU	0x31
MinusButtonCounterL	EQU	0x32
FlashRedLED_Counter	EQU	0x33

