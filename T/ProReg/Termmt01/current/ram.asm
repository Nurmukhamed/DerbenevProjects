; PIC16F628
; 20..7Fh

BASERAM			EQU	0x20	;
; port mirror variables 
RAMportA		EQU	BASERAM+0x00	; Memory register for PortA
RAMportB		EQU	BASERAM+0x01	; Memory register for PortB
RAMportC		EQU	BASERAM+0x02	; Memory register for PortB
temp			EQU	BASERAM+0x03

ErrorCode		EQU	BASERAM+0x04	; used by CriticalError
TempChar		EQU	BASERAM+0x05

ADC_DataH		EQU	BASERAM+0x06
ADC_DataL		EQU	BASERAM+0x07

ADC_DataH_temp		EQU	BASERAM+0x08
ADC_DataL_temp		EQU	BASERAM+0x09

ADC_CounterH		EQU	BASERAM+0x0A
ADC_CounterL		EQU	BASERAM+0x0B
SampleCounter		EQU	BASERAM+0x0C

LED_Digit		EQU	BASERAM+0x0D
Offset			EQU	BASERAM+0x0E

Digit0			EQU	BASERAM+0x0F
Digit1			EQU	BASERAM+0x10
Digit2			EQU	BASERAM+0x11
Digit3			EQU	BASERAM+0x12

RefreshCounter		EQU	BASERAM+0x13

DelayValH		EQU	BASERAM+0x14
DelayValL		EQU	BASERAM+0x15

TempChar1		EQU	BASERAM+0x16
; BIN2BCD
bcd1			EQU	BASERAM+0x17
bcd2			EQU	BASERAM+0x18
bcd3			EQU	BASERAM+0x19

ButtonState		EQU	BASERAM+0x1A

EE_AddressH		EQU	BASERAM+0x1B
EE_AddressL		EQU	BASERAM+0x1C
EE_DataL		EQU	BASERAM+0x1D
EE_Command		EQU	BASERAM+0x1E
ByteCounter		EQU	BASERAM+0x1F
PollCounter		EQU	BASERAM+0x20

Flag			EQU	BASERAM+0x21
_Success		EQU	0x0
_Direction		EQU	0x1
_Button0_Flag		EQU	0x2
_Button1_Flag		EQU	0x3
_ADC_Overflow		EQU	0x4
_ResultIsInRange	EQU	0x5

; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x22	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x23	;
ButtonCounterL			EQU	BASERAM+0x24	;

ButtonMask		EQU	BASERAM+0x25

Button0_Stage		EQU	BASERAM+0x26
Button0_Flags		EQU	Button0_Stage
Button0_CounterH	EQU	BASERAM+0x27
Button0_CounterL	EQU	BASERAM+0x28

Button1_Stage		EQU	BASERAM+0x29
Button1_Flags		EQU	Button1_Stage
Button1_CounterH	EQU	BASERAM+0x2A
Button1_CounterL	EQU	BASERAM+0x2B

LowLevelH		EQU	BASERAM+0x2C
LowLevelL		EQU	BASERAM+0x2D
HighLevelH		EQU	BASERAM+0x2E
HighLevelL		EQU	BASERAM+0x2F

; for internal EEPROM
EE_Address		EQU	BASERAM+0x30
EE_Data			EQU	BASERAM+0x31

TableTemperatureH	EQU	BASERAM+0x32
TableTemperatureL	EQU	BASERAM+0x33
TempH			EQU	BASERAM+0x34
TempL			EQU	BASERAM+0x35

DelayValP		EQU	BASERAM+0x36

