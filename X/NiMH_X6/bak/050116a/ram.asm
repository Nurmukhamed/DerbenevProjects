#if PIC16F819
; PIC 16F819
; 20..7F - register file
BASERAM		EQU	0x20
BASERAM_P1	EQU	(0x80+0x20)
#else
; PIC 16F88
; 20..7F - register file
BASERAM		EQU	0x20
BASERAM_P1	EQU	(0x80+0x20)
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
DelayVal01		EQU	BASERAM+0x02
DelayVal02		EQU	BASERAM+0x03

TempChar		EQU	BASERAM+0x04
RX_TempChar		EQU	BASERAM+0x05
temp			EQU	BASERAM+0x06
TimeoutG		EQU	BASERAM+0x07
TimeoutH		EQU	BASERAM+0x08
TimeoutL		EQU	BASERAM+0x09

BATTERY_LED_State		EQU	BASERAM+0x0A
_BATTERY_LED_Off		EQU	0x00
_BATTERY_LED_Ready		EQU	0x01
_BATTERY_LED_Overcharged	EQU	0x02
_BATTERY_LED_Overdischarged	EQU	0x03
_BATTERY_LED_ChargingHigh	EQU	0x04
_BATTERY_LED_ChargingLow	EQU	0x05
_BATTERY_LED_ChargeError	EQU	0x06
_BATTERY_LED_BadSourceVoltage	EQU	0x07
_MaxBATTERY_LED_State		EQU	0x08

BATTERY_LED_StatePrev		EQU	BASERAM+0x0B

BATTERY_LED_TimeoutL		EQU	BASERAM+0x0C
BATTERY_LED_TimeoutH		EQU	BASERAM+0x0D
BATTERY_LED_TimeoutG		EQU	BASERAM+0x0E

BATTERY_LED_ElapsedTimeG	EQU	BASERAM+0x0F
BATTERY_LED_ElapsedTimeH	EQU	BASERAM+0x10
BATTERY_LED_ElapsedTimeL	EQU	BASERAM+0x11

BATTERY_LED_Mask		EQU	BASERAM+0x12

ProcessBatteryOffset		EQU	BASERAM+0x13
BATTERY_ProcessState		EQU	BASERAM+0x14

BatteryTemperatureI		EQU	BASERAM+0x15
BatteryTemperatureD		EQU	BASERAM+0x16

V_SourceADC_H			EQU	BASERAM+0x17
V_SourceADC_L			EQU	BASERAM+0x18
HexValue			EQU	BASERAM+0x19

SourceVoltageI			EQU	BASERAM+0x1A
SourceVoltageD			EQU	BASERAM+0x1B

BinH				EQU	BASERAM+0x1C
BinL				EQU	BASERAM+0x1D

bcd1				EQU	BASERAM+0x1E
bcd2				EQU	BASERAM+0x1F
bcd3				EQU	BASERAM+0x20

TempResult0		SET	BASERAM+0x21	; word
TempArg0		SET	BASERAM+0x23	; word
TempResult1		SET	BASERAM+0x25	; word
TempArg1		SET	BASERAM+0x27	; word
TempByte0		SET	BASERAM+0x29
TempByte1		SET	bcd1
TempByte2		SET	bcd2
TempByte3		SET	bcd3
TempByte4		SET	BinL

ADC_DataH			EQU	BASERAM+0x2A
ADC_DataL			EQU	BASERAM+0x2B
ADC_SampleCounter		EQU	BASERAM+0x2C

SumV_SourceADC_L		EQU	BASERAM+0x2D
SumV_SourceADC_H		EQU	BASERAM+0x2E
SumV_SourceADC_G		EQU	BASERAM+0x2F

V_Batt_In_ADC_L			EQU	BASERAM+0x30
V_Batt_In_ADC_H			EQU	BASERAM+0x31
SumV_Batt_In_ADC_L		EQU	BASERAM+0x32
SumV_Batt_In_ADC_H		EQU	BASERAM+0x33
SumV_Batt_In_ADC_G		EQU	BASERAM+0x34

V_Batt_ADC_L			EQU	BASERAM+0x35
V_Batt_ADC_H			EQU	BASERAM+0x36
SumV_Batt_ADC_G			EQU	BASERAM+0x37
SumV_Batt_ADC_H			EQU	BASERAM+0x38
SumV_Batt_ADC_L			EQU	BASERAM+0x39

T_Batt_ADC_L			EQU	BASERAM+0x3A
T_Batt_ADC_H			EQU	BASERAM+0x3B
SumT_Batt_ADC_G			EQU	BASERAM+0x3C
SumT_Batt_ADC_H			EQU	BASERAM+0x3D
SumT_Batt_ADC_L			EQU	BASERAM+0x3E

BatteryInVoltageI		EQU	BASERAM+0x3F
BatteryInVoltageD		EQU	BASERAM+0x40
BatteryVoltageI			EQU	BASERAM+0x41
BatteryVoltageD			EQU	BASERAM+0x42

ErrorCode			EQU	BASERAM+0x43

BatteryMainProcessState		EQU	BASERAM+0x44
BatteryMainProcessStatePrev	EQU	BASERAM+0x45
;BatteryCapacity			EQU	BASERAM+0x46	; might not be needed
KeepPWM_Level			EQU	BASERAM+0x46

BatteryVoltageI_Prev		EQU	BASERAM+0x47
BatteryVoltageD_Prev		EQU	BASERAM+0x48

BatteryChargeTimerH		EQU	BASERAM+0x49
BatteryChargeTimerL		EQU	BASERAM+0x4A
OffsetL				EQU	BASERAM+0x4B

BCD_H				EQU	BASERAM+0x4C
BCD_L				EQU	BASERAM+0x4D

ChargeCurrentH			EQU	BASERAM+0x4E
ChargeCurrentL			EQU	BASERAM+0x4F

PWM_Level			EQU	BASERAM+0x50
BatteryLoopCounter		EQU	BASERAM+0x51
BatteryVoltageCheckInterval	EQU	BASERAM+0x52

BatteryTemperatureI_Prev	EQU	BASERAM+0x53
TemperatureIntervalCounter	EQU	BASERAM+0x54
temp1				EQU	BASERAM+0x55

BatteryVoltageBinH		EQU	BASERAM+0x56
BatteryVoltageBinL		EQU	BASERAM+0x57

BatteryInVoltageBinH		EQU	BASERAM+0x58
BatteryInVoltageBinL		EQU	BASERAM+0x59

;BatteryVoltageI_NC		EQU	BASERAM+0x5A
;BatteryVoltageD_NC		EQU	BASERAM+0x5B
;WaitCounter			EQU	BASERAM+0x5C
ADC_L_Test		EQU	BASERAM+0x5A
ADC_H_Test		EQU	BASERAM+0x5B

V_Batt_NC_ADC_H			EQU	BASERAM+0x5D
V_Batt_NC_ADC_L			EQU	BASERAM+0x5E
MyPCLATH			EQU	BASERAM+0x5F

; memory locations in page 1 (!!!)
; 0xA0..0xBF
;SumV_Batt_NC_ADC_G		EQU	BASERAM_P1+0x00
;SumV_Batt_NC_ADC_H		EQU	BASERAM_P1+0x01
;SumV_Batt_NC_ADC_L		EQU	BASERAM_P1+0x02
V_Batt_NC_PrevH			EQU	BASERAM_P1+0x03
V_Batt_NC_PrevL			EQU	BASERAM_P1+0x04
V_Batt_NC_CurrentH		EQU	BASERAM_P1+0x05
V_Batt_NC_CurrentL		EQU	BASERAM_P1+0x06
V_Batt_NC_DeltaH		EQU	BASERAM_P1+0x07
V_Batt_NC_DeltaL		EQU	BASERAM_P1+0x08
DeltaCounter			EQU	BASERAM_P1+0x09
DeltaProcessState		EQU	BASERAM_P1+0x0A
_CountPrev			EQU	0x0
_CountCurrent			EQU	0x1

