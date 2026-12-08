;PIC 16F84
;0C..4F - register file

BASERAM         EQU     0x20

Offset			EQU	BASERAM+0x00

BitMask			EQU	BASERAM+0x01	; used by LED_OutDigit
LED_Digit		EQU	BASERAM+0x02	; used by LED_OutDigit
LED_Byte		EQU	BASERAM+0x03	;
LED_DigitsCounter	EQU	BASERAM+0x04	; current digit number (Used by LED_OutDigit)
LED_Data		EQU	BASERAM+0x05	; 7-segment code
_SegmentH		SET	7
int_temp		EQU	BASERAM+0x06	; used by IntHandle

State			EQU	BASERAM+0x07	; State of the program

CurrentDigit		EQU	BASERAM+0x08
DelayValue		EQU	BASERAM+0x09
DelayTemp		EQU	BASERAM+0x0A

KeepW			EQU	BASERAM+0x0B
KeepSTATUS		EQU	BASERAM+0x0C

Flag			EQU	BASERAM+0x0D
_SetButtonPressed	EQU	0
_PlusButtonPressed	EQU	1
_MinusButtonPressed	EQU	2
_StartButtonPressed	EQU	3
_StopButtonPressed	EQU	4
_Timeout		EQU	5
_HalfSecond		EQU	6
	
Flag1			EQU	BASERAM+0x0E
_EnableTimeCount	EQU	0
_StageNumberFlash	EQU	1
_StageValueFlash	EQU	2
_StageUpdated		EQU	3
_IncButtonPressed	EQU	4
_DecButtonPressed	EQU	5
_SelButtonPressed	EQU	6

select_temp		EQU	BASERAM+0x0F
RT_Counter0		EQU	BASERAM+0x10
RT_Counter1		EQU	BASERAM+0x11
RT_Second		EQU	BASERAM+0x12
RT_Minute		EQU	BASERAM+0x13

DisplayDigit0		EQU	BASERAM+0x14
DisplayDigit1		EQU	BASERAM+0x15
DisplayDigit2		EQU	BASERAM+0x16
DisplayDigit3		EQU	BASERAM+0x17

CurrentStageDecimal	EQU	BASERAM+0x18
CurrentValueDecimal	EQU	BASERAM+0x19

ButtonMask		EQU	BASERAM+0x1A

int_temp1		EQU	BASERAM+0x1B

; used by Bin2BCD
BCD_temp		EQU	BASERAM+0x1C
BCD_Result		EQU	BASERAM+0x1D
temp			EQU	BASERAM+0x1E

; Variables for interrupt handle procedures
RAMportA		EQU	BASERAM+0x1F	; Memory register for PortA
RAMportAtemp		EQU	BASERAM+0x20	; temp for WREG
RAMportB		EQU	BASERAM+0x21	; Memory register for PortB
RAMportBtemp		EQU	BASERAM+0x22	; temp for WREG

; begin - do not modify the following order
ButtonStage		EQU	BASERAM+0x23	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	BASERAM+0x24	;
ButtonCounterL		EQU	BASERAM+0x25	;

SetButtonStage		EQU	BASERAM+0x26	;
SetButtonFlags		EQU	SetButtonStage
SetButtonCounterH	EQU	BASERAM+0x27
SetButtonCounterL	EQU	BASERAM+0x28

IncButtonStage		EQU	BASERAM+0x29	;
IncButtonFlags		EQU	IncButtonStage
IncButtonCounterH	EQU	BASERAM+0x2A
IncButtonCounterL	EQU	BASERAM+0x2B

DecButtonStage		EQU	BASERAM+0x2C	;
DecButtonFlags		EQU	DecButtonStage
DecButtonCounterH	EQU	BASERAM+0x2D
DecButtonCounterL	EQU	BASERAM+0x2E

StartButtonStage	EQU	BASERAM+0x2F	;
StartButtonFlags	EQU	StartButtonStage
StartButtonCounterH	EQU	BASERAM+0x30
StartButtonCounterL	EQU	BASERAM+0x31

StopButtonStage		EQU	BASERAM+0x32	;
StopButtonFlags		EQU	StopButtonStage
StopButtonCounterH	EQU	BASERAM+0x33
StopButtonCounterL	EQU	BASERAM+0x34
; end

CurrentStage		EQU	BASERAM+0x35
CurrentStageValue	EQU	BASERAM+0x36

StageTimeValues		EQU	BASERAM+0x37
;			EQU	BASERAM+0x38
;			EQU	BASERAM+0x39
;			EQU	BASERAM+0x3A
;			EQU	BASERAM+0x3B
;			EQU	BASERAM+0x3C
;			EQU	BASERAM+0x3D
;			EQU	BASERAM+0x3E
;			EQU	BASERAM+0x3F
;			EQU	BASERAM+0x40
;			EQU	BASERAM+0x41
;			EQU	BASERAM+0x42
;			EQU	BASERAM+0x43
;			EQU	BASERAM+0x44
;			EQU	BASERAM+0x45
;			EQU	BASERAM+0x46
;			EQU	BASERAM+0x47
StageTimeValuesEnd	EQU	BASERAM+0x48
                	
EE_Address		EQU	BASERAM+0x49
EE_Data			EQU	BASERAM+0x4A
