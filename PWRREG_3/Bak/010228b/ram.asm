#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 16C54B
; 08..1F - register file
#endif

#if PIC16F84
LEDdataH		EQU	0x0C
LEDdataL		EQU	0x0D
LED_Digit		EQU	0x0E
Offset			EQU	0x0F
BCD_temp		EQU	0x10
BCD_Result		EQU	0x11
Flag			EQU	0x12
#else
LEDdataH		EQU	0x08
LEDdataL		EQU	0x09
LED_Digit		EQU	0x0A
Offset			EQU	0x0B
BCD_temp		EQU	0x0C
BCD_Result		EQU	0x0D
Flag			EQU	0x0E
#endif
_ZeroVoltage0		EQU	0x0
_ZeroVoltage1		EQU	0x1
_ZeroVoltage2		EQU	0x2
_ZeroState0		EQU	0x3
_ZeroState1		EQU	0x4
_ZeroState2		EQU	0x5

_AbnormalFinish		EQU	0x6

#if PIC16F84
temp			EQU	0x13
RAMportA		EQU	0x14	; Memory register for PortA
RAMportAtemp		EQU	0x15	; temp for WREG
RAMportB		EQU	0x16	; Memory register for PortB
CalibratedDelayValue	EQU	0x17
PlusButtonCounterL	EQU	0x18
MinusButtonCounterL	EQU	0x19
FlashRedLED_Counter	EQU	0x1A
PowerLevel		EQU	0x1B
KeyCode			EQU	0x1C

IncButtonStage		EQU	0x1D	;
IncButtonFlags		EQU	IncButtonStage

DecButtonStage		EQU	0x1E	;
DecButtonFlags		EQU	DecButtonStage
; begin - do not modify the following order
_ButtonPressed		EQU	4

Counter0		EQU	0x1F
Counter1		EQU	0x20
Counter2		EQU	0x21

PowerLevelCounter	EQU	0x22
#else
temp			EQU	0x0F
RAMportA		EQU	0x10	; Memory register for PortA
RAMportAtemp		EQU	0x11	; temp for WREG
RAMportB		EQU	0x12	; Memory register for PortB
CalibratedDelayValue	EQU	0x13
PlusButtonCounterL	EQU	0x14
MinusButtonCounterL	EQU	0x15
FlashRedLED_Counter	EQU	0x16
PowerLevel		EQU	0x17
KeyCode			EQU	0x18
RetAddr			EQU	0x19

IncButtonStage		EQU	0x1A	;
IncButtonFlags		EQU	IncButtonStage

DecButtonStage		EQU	0x1B	;
DecButtonFlags		EQU	DecButtonStage
; begin - do not modify the following order
_ButtonPressed		EQU	4

Counter0		EQU	0x1C
Counter1		EQU	0x1D
Counter2		EQU	0x1E

PowerLevelCounter	EQU	0x1F
#endif

