#if PIC16F870
; 20..7F - register file
BASERAM		EQU	0x20
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02

temp			EQU	BASERAM+0x03
Offset			EQU	BASERAM+0x04
BCD_temp		EQU	BASERAM+0x05

InputData		EQU	BASERAM+0x06
LED_Data0		EQU	BASERAM+0x07
LED_Data1		EQU	BASERAM+0x08

TempData		EQU	BASERAM+0x09
LED_Digit		EQU	BASERAM+0x0A
LED_RefreshCounter	EQU	BASERAM+0x0B

Data0			EQU	BASERAM+0x0C
Data1			EQU	BASERAM+0x0D

Flag			EQU	BASERAM+0x0E
_Success		EQU	0x0
_Button0_Flag		EQU	0x1
_Button1_Flag		EQU	0x2

; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x10	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x11	;
ButtonCounterL			EQU	BASERAM+0x12	;

Button0_Stage			EQU	BASERAM+0x13	;
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x14
Button0_CounterL		EQU	BASERAM+0x15

Button1_Stage			EQU	BASERAM+0x16	;
Button1_Flags			EQU	Button1_Stage
Button1_CounterH		EQU	BASERAM+0x17
Button1_CounterL		EQU	BASERAM+0x18

ButtonMask			EQU	BASERAM+0x19
ErrorCode			EQU	BASERAM+0x1A

#endif
