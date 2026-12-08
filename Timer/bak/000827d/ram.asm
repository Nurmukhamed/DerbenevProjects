;PIC 16F84
;0C..4F - register file

Offset			EQU	0x0C

BitMask			EQU	0x0D	; used by LED_OutDigit
LED_Digit		EQU	0x0E	; used by LED_OutDigit
LED_Byte		EQU	0x0F	;
LED_DigitsCounter	EQU	0x10	; current digit number (Used by LED_OutDigit)
LED_Data		EQU	0x11	; 7-segment code
_SegmentH		SET	7
int_temp		EQU	0x12	; used by IntHandle

State			EQU	0x13	; State of the program

CurrentDigit		EQU	0x14
DelayValue		EQU	0x15
DelayTemp		EQU	0x16

KeepW			EQU	0x17
KeepSTATUS		EQU	0x18

Flag			EQU	0x19
_PlusButtonPressed	EQU	0
_MinusButtonPressed	EQU	1
_StartButtonPressed	EQU	2
_StopButtonPressed	EQU	3
_Timeout		EQU	4
_HalfSecond		EQU	5
	
Flag1			EQU	0x1A
_EnableTimeCount	EQU	0
_StageUpdated		EQU	1
_IncButtonPressed	EQU	2
_DecButtonPressed	EQU	3

select_temp		EQU	0x1B
RT_Counter0		EQU	0x1C
RT_Counter1		EQU	0x1D
RT_Second		EQU	0x1E
RT_Minute		EQU	0x1F

DisplayDigit0		EQU	0x20
DisplayDigit1		EQU	0x21

CurrentValueDecimal	EQU	0x22

ButtonMask		EQU	0x23

int_temp1		EQU	0x24

; used by Bin2BCD
BCD_temp		EQU	0x25
BCD_Result		EQU	0x26
temp			EQU	0x27

; Variables for interrupt handle procedures
RAMportA		EQU	0x28	; Memory register for PortA
RAMportAtemp		EQU	0x29	; temp for WREG
RAMportB		EQU	0x2A	; Memory register for PortB
RAMportBtemp		EQU	0x2B	; temp for WREG

; begin - do not modify the following order
ButtonStage		EQU	0x2C	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	0x2D	;
ButtonCounterL		EQU	0x2E	;

IncButtonStage		EQU	0x2F	;
IncButtonFlags		EQU	IncButtonStage
IncButtonCounterH	EQU	0x30
IncButtonCounterL	EQU	0x31

DecButtonStage		EQU	0x32	;
DecButtonFlags		EQU	DecButtonStage
DecButtonCounterH	EQU	0x33
DecButtonCounterL	EQU	0x34

StartButtonStage	EQU	0x35	;
StartButtonFlags	EQU	StartButtonStage
StartButtonCounterH	EQU	0x36
StartButtonCounterL	EQU	0x37

StopButtonStage		EQU	0x38	;
StopButtonFlags		EQU	StopButtonStage
StopButtonCounterH	EQU	0x39
StopButtonCounterL	EQU	0x3A
; end

;CurrentStage		EQU	0x3B
CurrentStageValue	EQU	0x3B

StageTimeValues		EQU	0x46

