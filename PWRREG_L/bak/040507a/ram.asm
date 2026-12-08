#if PIC16F630
; 20..5F - register file
BASERAM			EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportC		EQU	BASERAM+0x01
LED_StateH		EQU	BASERAM+0x02
LED_StateL		EQU	BASERAM+0x03
LED_Counter		EQU	BASERAM+0x04
Offset			EQU	BASERAM+0x05

Flag			EQU	BASERAM+0x06
_LED			EQU	0x0
_SetPower		EQU	0x1
_ButtonPressed		EQU	0x2
_PressFlag		EQU	0x3
_FirstEntryDone		EQU	0x4
_Direction		EQU	0x5

LED_CounterH		EQU	BASERAM+0x07
LED_CounterL		EQU	BASERAM+0x08

EE_Address		EQU	BASERAM+0x09
EE_Data			EQU	BASERAM+0x0A

SetPowerCounter		EQU	BASERAM+0x0B
LED_PowerCounter	EQU	BASERAM+0x0C
PowerLevelS		EQU	BASERAM+0x0D
TimeoutCounterH		EQU	BASERAM+0x0E
TimeoutCounterL		EQU	BASERAM+0x0F

PowerLevel		EQU	BASERAM+0x10
CalibratedDelayValue	EQU	BASERAM+0x11
ButtonEnableCounter	EQU	BASERAM+0x12

ZeroDetPulseLength	EQU	BASERAM+0x13

