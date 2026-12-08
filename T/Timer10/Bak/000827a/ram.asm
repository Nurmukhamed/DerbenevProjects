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
_SetButtonPressed	EQU	0
_PlusButtonPressed	EQU	1
_MinusButtonPressed	EQU	2
_StartButtonPressed	EQU	3
_StopButtonPressed	EQU	4
_Timeout		EQU	5
_HalfSecond		EQU	6
	
Flag1			EQU	0x1A
_EnableTimeCount	EQU	0
_StageNumberFlash	EQU	1
_StageValueFlash	EQU	2
_StageUpdated		EQU	3
_IncButtonPressed	EQU	4
_DecButtonPressed	EQU	5
_SelButtonPressed	EQU	6

select_temp		EQU	0x1B
RT_Counter0		EQU	0x1C
RT_Counter1		EQU	0x1D
RT_Second		EQU	0x1E
RT_Minute		EQU	0x1F

DisplayDigit0		EQU	0x20
DisplayDigit1		EQU	0x21
DisplayDigit2		EQU	0x22
DisplayDigit3		EQU	0x23

CurrentStageDecimal	EQU	0x24
CurrentValueDecimal	EQU	0x25

ButtonMask		EQU	0x26

int_temp1		EQU	0x27

; used by Bin2BCD
BCD_temp		EQU	0x28
BCD_Result		EQU	0x29
temp			EQU	0x2A

; Variables for interrupt handle procedures
RAMportA		EQU	0x2B	; Memory register for PortA
RAMportAtemp		EQU	0x2C	; temp for WREG
RAMportB		EQU	0x2D	; Memory register for PortB
RAMportBtemp		EQU	0x2E	; temp for WREG

; begin - do not modify the following order
ButtonStage		EQU	0x2F	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	0x30	;
ButtonCounterL		EQU	0x31	;

SetButtonStage		EQU	0x32	;
SetButtonFlags		EQU	SetButtonStage
SetButtonCounterH	EQU	0x33
SetButtonCounterL	EQU	0x34

IncButtonStage		EQU	0x35	;
IncButtonFlags		EQU	IncButtonStage
IncButtonCounterH	EQU	0x36
IncButtonCounterL	EQU	0x37

DecButtonStage		EQU	0x38	;
DecButtonFlags		EQU	DecButtonStage
DecButtonCounterH	EQU	0x39
DecButtonCounterL	EQU	0x3A

StartButtonStage	EQU	0x3B	;
StartButtonFlags	EQU	StartButtonStage
StartButtonCounterH	EQU	0x3C
StartButtonCounterL	EQU	0x3D

StopButtonStage		EQU	0x3E	;
StopButtonFlags		EQU	StopButtonStage
StopButtonCounterH	EQU	0x3F
StopButtonCounterL	EQU	0x40
; end

CurrentStage		EQU	0x41
CurrentStageValue	EQU	0x42

StageTimeValues		EQU	0x46
;			EQU	0x47
;			EQU	0x48
;			EQU	0x49
;			EQU	0x4A
;			EQU	0x4B
;			EQU	0x4C
;			EQU	0x4D
;			EQU	0x4E
StageTimeValuesEnd	EQU	0x4F

