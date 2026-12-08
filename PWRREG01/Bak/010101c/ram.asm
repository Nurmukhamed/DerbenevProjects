;PIC 16F84
;0C..4F - register file

KeyCode			EQU	0x0C	;
PowerLevel		EQU	0x0D	;
LEDdataH		EQU	0x0E
LEDdataL		EQU	0x0F
LED_Digit		EQU	0x10

Offset			EQU	0x11
BCD_temp		EQU	0x12
BCD_Result		EQU	0x13

KeepW			EQU	0x14
KeepSTATUS		EQU	0x15

Flag			EQU	0x16
_ZeroVoltage		EQU	0x0
_SelectDigit		EQU	0x1
_AbnormalFinish		EQU	0x2
_ZeroState		EQU	0x3

temp			EQU	0x17

; Variables for interrupt handle procedures
RAMportA		EQU	0x18	; Memory register for PortA
RAMportAtemp		EQU	0x19	; temp for WREG
RAMportB		EQU	0x1A	; Memory register for PortB
RAMportBtemp		EQU	0x1B	; temp for WREG

CalibratedDelayValue	EQU	0x1C
PlusButtonCounterL	EQU	0x1D
MinusButtonCounterL	EQU	0x1E
FlashRedLED_Counter	EQU	0x1F

