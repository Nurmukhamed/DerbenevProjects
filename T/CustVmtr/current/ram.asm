;--------------------------------------------------------------------
#if PIC16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

ADC_DataH		EQU	BASERAM+0x00
ADC_DataL		EQU	BASERAM+0x01

MaxVoltageH		EQU	BASERAM+0x02
MaxVoltageL		EQU	BASERAM+0x03

ResultH			EQU	BASERAM+0x04
ResultL			EQU	BASERAM+0x05

Flag			EQU	BASERAM+0x06
_DirectCurrent		EQU	0x0
_ADC_Start		EQU	0x1
_ADC_Init		EQU	0x2
_ADC_Done		EQU	0x3
_ADC_Overflow		EQU	0x4
_SettingButtonFlag	EQU	0x5
;_ModeButtonFlag		EQU	0x6
_Direction		EQU	0x7

BinH			EQU	BASERAM+0x07
BinL			EQU	BASERAM+0x08

bcd1			EQU	BASERAM+0x09
bcd2			EQU	BASERAM+0x0A
bcd3			EQU	BASERAM+0x0B

bin1			EQU	BASERAM+0x0C
bin2			EQU	BASERAM+0x0D
temp			EQU	BASERAM+0x0E

ADC_CounterH		EQU	BASERAM+0x0F
ADC_CounterL		EQU	BASERAM+0x10

Digit0			EQU	BASERAM+0x11
Digit1			EQU	BASERAM+0x12
Digit2			EQU	BASERAM+0x13
Digit3			EQU	BASERAM+0x14

LED_Digit		EQU	BASERAM+0x15
Offset			EQU	BASERAM+0x16
RefreshCounter		EQU	BASERAM+0x17

;--------------------------------------------------------------------
RAMportA		EQU	BASERAM+0x18
RAMportB		EQU	BASERAM+0x19

FinResultH		EQU	BASERAM+0x1A
FinResultL		EQU	BASERAM+0x1B
;--------------------------------------------------------------------
IntKeepW		EQU	BASERAM+0x1C
IntKeepStatus		EQU	BASERAM+0x1D
IntKeepPCLATH		EQU	BASERAM+0x1E

RefreshOffset		EQU	BASERAM+0x1F
;--------------------------------------------------------------------
Multiplicand		EQU	BASERAM+0x20	; 2
Multiplier		EQU	BASERAM+0x22	; 2
Product			EQU	BASERAM+0x24	; 4
Mul_Temp		EQU	BASERAM+0x28	; 4
BitCount		EQU	BASERAM+0x2C
ErrorCodeHex		EQU	BASERAM+0x2D

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x2E	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x2F	;
ButtonCounterL			EQU	BASERAM+0x30	;

ButtonMask			EQU	BASERAM+0x31

; define your button(s)
Button0_Stage			EQU	BASERAM+0x32
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x33
Button0_CounterL		EQU	BASERAM+0x34
ModeButtonFlags			EQU	Button0_Flags

Button1_Stage			EQU	BASERAM+0x35
Button1_Flags			EQU	Button1_Stage
Button1_CounterH		EQU	BASERAM+0x36
Button1_CounterL		EQU	BASERAM+0x37
SettingButtonFlags		EQU	Button1_Flags
SettingButtonCounterH		EQU	Button1_CounterH
SettingButtonCounterL		EQU	Button1_CounterL

ButtonState			EQU	BASERAM+0x38

;--------------------------------------------------------------------
ADC_ResultH			EQU	BASERAM+0x39
ADC_ResultL			EQU	BASERAM+0x3A
;--------------------------------------------------------------------
ADC_SumG			EQU	BASERAM+0x3B
ADC_SumH			EQU	BASERAM+0x3C
ADC_SumL			EQU	BASERAM+0x3D
ADC_DataG			EQU	BASERAM+0x3E

ADC_SamplesCounter		EQU	BASERAM+0x3F

;--------------------------------------------------------------------
DividendG		EQU	BASERAM+0x40
DividendH		EQU	BASERAM+0x41
DividendL		EQU	BASERAM+0x42
LoopCounter		EQU	BASERAM+0x43
DivisorH		EQU	BASERAM+0x44
DivisorL		EQU	BASERAM+0x45
RemainderH		EQU	BASERAM+0x46
RemainderL		EQU	BASERAM+0x47

;--------------------------------------------------------------------
DelayVal01		EQU	BASERAM+0x48
DelayVal02		EQU	BASERAM+0x49
;--------------------------------------------------------------------
DecimalPoint		EQU	BASERAM+0x4A
EE_Address		EQU	BASERAM+0x4B
EE_Data			EQU	BASERAM+0x4C

;--------------------------------------------------------------------
ZeroChar		EQU	BASERAM+0x4D
;--------------------------------------------------------------------
TempDigit0		EQU	BASERAM+0x4E
TempDigit1		EQU	BASERAM+0x4F
TempDigit2		EQU	BASERAM+0x50

;--------------------------------------------------------------------
MaxADC_DataH		EQU	BASERAM+0x51
MaxADC_DataL		EQU	BASERAM+0x52
MaxCounterH		EQU	BASERAM+0x53
MaxCounterL		EQU	BASERAM+0x54

;--------------------------------------------------------------------
; Addresses of parameters in internal EEPROM
_iEE_ChecksumH		EQU	0x00
_iEE_ChecksumL		EQU	0x01
_iEE_VoltageSettingH	EQU	0x02
_iEE_VoltageSettingL	EQU	0x03
_iEE_DecimalPoint	EQU	0x04
_iEE_ModeSetting	EQU	0x05

