;PIC 16F84
;0C..4F - register file

Offset			EQU	0x0C

BitMask			EQU	0x0D	;used by LED_OutDigit
LED_Digit		EQU	0x0E	;used by LED_OutDigit
LED_Byte		EQU	0x0F	;
LED_Data		EQU	0x10	;7-segment code
int_temp		EQU	0x11	; used by IntHandle

State			EQU	0x12	;State of the program

;CurrentDigit		EQU	0x13
OldSelectedDigit	EQU	0x14
;DelayTemp		EQU	0x15

KeepW			EQU	0x16
KeepSTATUS		EQU	0x17

SelectedDigit		EQU	0x18

int_temp1		EQU	0x19
Mode			EQU	0x1A

Flag			EQU	0x1B
_PlusButtonPressed	EQU	0
_MinusButtonPressed	EQU	1
_SetButtonPressed	EQU	2
_DigitIsOnAfterFlash	EQU	3
_DisableFlash		EQU	4

select_temp		EQU	0x1C

FlashCounter		EQU	0x1D
FlashOnCounterL		EQU	0x1E
FlashOnCounterH		EQU	0x1F

DisplayDigitsArea:	EQU	0x20
DisplayDigit0		EQU	DisplayDigitsArea+0
DisplayDigit1		EQU	DisplayDigitsArea+1
DisplayDigit2		EQU	DisplayDigitsArea+2
#if !TestBoard
DisplayDigit3		EQU	DisplayDigitsArea+3
DisplayDigit4		EQU	DisplayDigitsArea+4
DisplayDigit5		EQU	DisplayDigitsArea+5
DisplayDigit6		EQU	DisplayDigitsArea+6
DisplayDigit7		EQU	DisplayDigitsArea+7
DisplayDigit8		EQU	DisplayDigitsArea+8
DisplayDigit9		EQU	DisplayDigitsArea+9
#endif

; used by Bin2BCD
BCD_temp		EQU	36h
BCD_Result		EQU	37h
temp			EQU	38h

; Variables for interrupt handle procedures
RAMportA		EQU	39h	; Memory register for PortA
RAMportAtemp		EQU	3Ah	; temp for WREG
RAMportB		EQU	3Bh	; Memory register for PortB
RAMportBtemp		EQU	3Ch	; temp for WREG

PlusButtonCounterL	EQU	3Dh
PlusButtonCounterH	EQU	3Eh
MinusButtonCounterL	EQU	3Fh
MinusButtonCounterH	EQU	40h
SetButtonCounterL	EQU	41h
SetButtonCounterH	EQU	42h

DigitsArea		EQU	43h
Digit0			EQU	DigitsArea+0
Digit1			EQU	DigitsArea+1
Digit2			EQU	DigitsArea+2
#if !TestBoard
Digit3			EQU	DigitsArea+3
Digit4			EQU	DigitsArea+4
Digit5			EQU	DigitsArea+5
Digit6			EQU	DigitsArea+6
Digit7			EQU	DigitsArea+7
Digit8			EQU	DigitsArea+8
Digit9			EQU	DigitsArea+9
#endif

