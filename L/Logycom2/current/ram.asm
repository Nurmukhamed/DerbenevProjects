;--------------------------------------------------------------------
BaseRAM			EQU	0x20

Offset			EQU	BaseRAM+0x00

; used by IntHandle
KeepW			EQU	BaseRAM+0x01
KeepSTATUS		EQU	BaseRAM+0x02

RAMportA		EQU	BaseRAM+0x03
RAMportB		EQU	BaseRAM+0x04
RAMportAtemp		EQU	BaseRAM+0x05
RAMportBtemp		EQU	BaseRAM+0x06

LED_Digit		EQU	BaseRAM+0x07

LED_DigitsCounter	EQU	BaseRAM+0x08

BCD_temp		EQU	BaseRAM+0x09
BCD_Result		EQU	BaseRAM+0x0A
temp			EQU	BaseRAM+0x0B

DisplayDigit0		EQU	BaseRAM+0x0C
DisplayDigit1		EQU	BaseRAM+0x0D
DisplayDigit2		EQU	BaseRAM+0x0E
DisplayDigit3		EQU	BaseRAM+0x0F

Flag			EQU	BaseRAM+0x10
_ProgrammingMode	EQU	0
_HalfSecond		EQU	1

Flag1			EQU	BaseRAM+0x11
;_StageNumberFlash	EQU	0
_StageValueFlash	EQU	1
_EnableTimeCount	EQU	2
_ShowTicking		EQU	3	; flash segment H

CycleCounter		EQU	BaseRAM+0x12

ElapsedTimeG		EQU	BaseRAM+0x13
ElapsedTimeH		EQU	BaseRAM+0x14
ElapsedTimeL		EQU	BaseRAM+0x15

TimeoutG		EQU	BaseRAM+0x16
TimeoutH		EQU	BaseRAM+0x17
TimeoutL		EQU	BaseRAM+0x18

RT_Counter0		EQU	BaseRAM+0x19
RT_Counter1		EQU	BaseRAM+0x1A
RT_Second		EQU	BaseRAM+0x1B
RT_Minute		EQU	BaseRAM+0x1C
int_temp1		EQU	BaseRAM+0x1D

ErrorCode		EQU	BaseRAM+0x1E
CurrentValueDecimal	EQU	BaseRAM+0x1F

; begin - do not modify the following order
ButtonStage		EQU	BaseRAM+0x20	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	BaseRAM+0x21	;
ButtonCounterL		EQU	BaseRAM+0x22	;

State			EQU	BaseRAM+0x23
ButtonMask		EQU	BaseRAM+0x24

SetupButtonStage	EQU	BaseRAM+0x25	;
SetupButtonFlags	EQU	SetupButtonStage
SetupButtonCounterH	EQU	BaseRAM+0x26
SetupButtonCounterL	EQU	BaseRAM+0x27

Flags				EQU	BaseRAM+0x2E
_SetupButtonPressed		EQU	0

CurrentWorkValue		EQU	BaseRAM+0x30
ActiveValue			EQU	BaseRAM+0x32
CurrentValue			EQU	BaseRAM+0x33

Checksum			EQU	BaseRAM+0x34
EE_Address			EQU	BaseRAM+0x35
EE_Data				EQU	BaseRAM+0x36

EE_Buffer			EQU	BaseRAM+0x40
_EE_BufferLength		EQU	0x3

