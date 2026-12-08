;#if PIC16F688
; 20..7F - register file
BASERAM			EQU	0x20

;#endif

RAMportA		EQU	BASERAM+0x00
RAMportC		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02
LED_Digit		EQU	BASERAM+0x03
Offset			EQU	BASERAM+0x04
RefreshCounter		EQU	BASERAM+0x05
Digit0			EQU	BASERAM+0x06
Digit1			EQU	BASERAM+0x07
Digit2			EQU	BASERAM+0x08
RefreshOffset		EQU	BASERAM+0x09

ButtonStage		EQU	BASERAM+0x0A
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7

ButtonFlags		EQU	ButtonStage
ButtonCounterH		EQU	BASERAM+0x0B
ButtonCounterL		EQU	BASERAM+0x0C
ButtonMask		EQU	BASERAM+0x0D

Button0_Stage		EQU	BASERAM+0x0E
Button0_Flags		EQU	Button0_Stage
Button0_CounterH	EQU	BASERAM+0x0F
Button0_CounterL	EQU	BASERAM+0x10

Button1_Stage		EQU	BASERAM+0x11
Button1_Flags		EQU	Button1_Stage
Button1_CounterH	EQU	BASERAM+0x12
Button1_CounterL	EQU	BASERAM+0x13

ButtonState		EQU	BASERAM+0x14

ErrorCode		EQU	BASERAM+0x15

ADC_DataH		EQU	BASERAM+0x16
ADC_DataL		EQU	BASERAM+0x17

;ADC_ResultG		EQU	BASERAM+0x18
ADC_ResultH		EQU	BASERAM+0x19
ADC_ResultL		EQU	BASERAM+0x1A

ResultVoltage		EQU	BASERAM+0x1B
;TempG			EQU	BASERAM+0x1C
TempH			EQU	BASERAM+0x1D
TempL			EQU	BASERAM+0x1E

BinH			EQU	BASERAM+0x1F
BinL			EQU	BASERAM+0x20
bcd1			EQU	BASERAM+0x21
bcd2			EQU	BASERAM+0x22
bcd3			EQU	BASERAM+0x23

ADC_CounterH		EQU	BASERAM+0x24
ADC_CounterL		EQU	BASERAM+0x25
ADC_MaxH		EQU	BASERAM+0x26
ADC_MaxL		EQU	BASERAM+0x27

ADC_State		EQU	BASERAM+0x28

ADC_IntervalCounterH	EQU	BASERAM+0x29
ADC_IntervalCounterL	EQU	BASERAM+0x2A

EE_Address		EQU	BASERAM+0x2B
EE_Data			EQU	BASERAM+0x2C

LED_Flags		EQU	BASERAM+0x2D
_FlashDigit0		EQU	0x0
_FlashDigit1		EQU	0x1
_FlashDigit2		EQU	0x2
_ADC_ResultUpdated	EQU	0x3
_FlashFlag		EQU	0x4

LED_FlashCounterH	EQU	BASERAM+0x2E
LED_FlashCounterL	EQU	BASERAM+0x2F

VoltageH		EQU	BASERAM+0x30
VoltageL		EQU	BASERAM+0x31

TimeoutG		EQU	BASERAM+0x32
TimeoutH		EQU	BASERAM+0x33
TimeoutL		EQU	BASERAM+0x34
ElapsedTimeG		EQU	BASERAM+0x35
ElapsedTimeH		EQU	BASERAM+0x36
ElapsedTimeL		EQU	BASERAM+0x37

MainProcessState	EQU	BASERAM+0x38
;IntervalCounterHigh	EQU	BASERAM+0x39
;IntervalCounterLow	EQU	BASERAM+0x3A

Flag			EQU	BASERAM+0x3B
_FirstEntry		EQU	0x0
_FirstEntryC		EQU	0x1
_Direction		EQU	0x2
_HighVoltageShutoff	EQU	0x3

ButtonTimeoutH		EQU	BASERAM+0x3C
ButtonTimeoutL		EQU	BASERAM+0x3D

ActualVoltageH		EQU	BASERAM+0x3E
ActualVoltageL		EQU	BASERAM+0x3F
MaxVoltageH		EQU	BASERAM+0x40
MaxVoltageL		EQU	BASERAM+0x41

OffTimeCountdownH	EQU	BASERAM+0x42
OffTimeCountdownL	EQU	BASERAM+0x43

BrightnessLevel		EQU	BASERAM+0x44
MaxRefreshValue		EQU	BASERAM+0x45
RefreshValue		EQU	BASERAM+0x46
