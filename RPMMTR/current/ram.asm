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
_ReplaceZeroWithSpace	EQU	0x0

CycleCounter		EQU	BaseRAM+0x12

ElapsedTimeG		EQU	BaseRAM+0x13
ElapsedTimeH		EQU	BaseRAM+0x14
ElapsedTimeL		EQU	BaseRAM+0x15

TimeoutG		EQU	BaseRAM+0x16
TimeoutH		EQU	BaseRAM+0x17
TimeoutL		EQU	BaseRAM+0x18

FR_Counter0		EQU	BaseRAM+0x18
FR_Counter1		EQU	BaseRAM+0x19
FR_Counter2		EQU	BaseRAM+0x1A

LoopCounterH		EQU	BaseRAM+0x1B
LoopCounterL		EQU	BaseRAM+0x1C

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

ModeButtonStage		EQU	BaseRAM+0x25	;
ModeButtonFlags		EQU	ModeButtonStage
ModeButtonCounterH	EQU	BaseRAM+0x26
ModeButtonCounterL	EQU	BaseRAM+0x27

Flags				EQU	BaseRAM+0x2E
;_ModeButtonPressed		EQU	1

LED0			EQU	BaseRAM+0x29
LED1			EQU	BaseRAM+0x2A
LED2			EQU	BaseRAM+0x2B
LED3			EQU	BaseRAM+0x2C
LED4			EQU	BaseRAM+0x2D
LED5			EQU	BaseRAM+0x2E
LED6			EQU	BaseRAM+0x2F
LED7			EQU	BaseRAM+0x30

Count			EQU	BaseRAM+0x31
Count1			EQU	BaseRAM+0x32

