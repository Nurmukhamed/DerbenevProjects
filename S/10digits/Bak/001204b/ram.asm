;PIC 16F84
;0C..4F - register file

Offset			EQU	0x0C

LED_Digit		EQU	0x0D	;used by LED_OutDigit
int_temp		EQU	0x0E	; used by IntHandle

OldSelectedDigit	EQU	0x0F
SelectedDigit		EQU	0x10

KeepW			EQU	0x11
KeepSTATUS		EQU	0x12
select_temp		EQU	0x13

Flag			EQU	0x14
_PlusButtonPressed	EQU	0
_MinusButtonPressed	EQU	1
_SetButtonPressed	EQU	2
_DigitIsOnAfterFlash	EQU	3
_DisableFlash		EQU	4
_PlusButtonFlag		EQU	5
_MinusButtonFlag	EQU	6
_SetButtonFlag		EQU	7

; used by Bin2BCD
BCD_temp		EQU	0x15
BCD_Result		EQU	0x16
temp			EQU	0x17

FlashCounter		EQU	0x18
FlashOnCounterL		EQU	0x19
FlashOnCounterH		EQU	0x1A

; Variables for interrupt handle procedures
RAMportA		EQU	0x1B	; Memory register for PortA
RAMportAtemp		EQU	0x1C	; temp for WREG
RAMportB		EQU	0x1D	; Memory register for PortB
RAMportBtemp		EQU	0x1E	; temp for WREG

PlusButtonCounterL	EQU	0x1F
PlusButtonCounterH	EQU	0x20
MinusButtonCounterL	EQU	0x21
MinusButtonCounterH	EQU	0x22
SetButtonCounterL	EQU	0x23
SetButtonCounterH	EQU	0x24

Digit2Refresh		EQU	0x25

temp1:			EQU	0x26
DelayValue:		EQU	0x27

DisplayDigitsArea:	EQU	0x28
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

DigitsArea		EQU	0x40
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

