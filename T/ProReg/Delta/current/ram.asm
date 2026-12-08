#if PIC16F628
; PIC 16F628
; 20..7F - register file
BASERAM				EQU	0x20
#endif

RAMportA			EQU	BASERAM+0x00
RAMportB			EQU	BASERAM+0x01

DelayVal01			EQU	BASERAM+0x02
DelayVal02			EQU	BASERAM+0x03

Button0_Stage			EQU	BASERAM+0x04
Button0_Flags			EQU	Button0_Stage	;
Button0_CounterH		EQU	BASERAM+0x05
Button0_CounterL		EQU	BASERAM+0x06

ButtonMask			EQU	BASERAM+0x07
ButtonStage			EQU	BASERAM+0x08	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x09	;
ButtonCounterL			EQU	BASERAM+0x0A	;

ButtonState			EQU	BASERAM+0x0B

RAMportAtemp			EQU	BASERAM+0x0C
RAMportBtemp			EQU	BASERAM+0x0D

DelayVal			EQU	BASERAM+0x0E

DeltaSetting			EQU	BASERAM+0x0F
Flag				EQU	BASERAM+0x10
_FirstEntry			EQU	0x0
_EnableToReadData		EQU	0x1

temp				EQU	BASERAM+0x11
TempChar			EQU	BASERAM+0x12

TimeoutG			EQU	BASERAM+0x13
TimeoutH			EQU	BASERAM+0x14
TimeoutL			EQU	BASERAM+0x15
RX_TempChar			EQU	BASERAM+0x16

BCD_TemperatureH		EQU	BASERAM+0x17
BCD_TemperatureL		EQU	BASERAM+0x18

PrevTemperatureH		EQU	BASERAM+0x19
PrevTemperatureL		EQU	BASERAM+0x1A

Counter				EQU	BASERAM+0x1B

TemperatureH			EQU	BASERAM+0x1C
TemperatureL			EQU	BASERAM+0x1D
tempH				EQU	BASERAM+0x1E
tempL				EQU	BASERAM+0x1F

DeltaH				EQU	BASERAM+0x20
DeltaL				EQU	BASERAM+0x21

KeepW				EQU	BASERAM+0x22

