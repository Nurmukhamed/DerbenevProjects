;--------------------------------------------------------------------
#if PIC16F819
; 20..7F - register file
BASERAM				EQU	0x20
#endif

RAMportA			EQU	BASERAM+0x00
RAMportB			EQU	BASERAM+0x01
RAMportAtemp			EQU	BASERAM+0x02
RAMportBtemp			EQU	BASERAM+0x03

temp				EQU	BASERAM+0x04
BCD_Minutes			EQU	BASERAM+0x05
BCD_Seconds			EQU	BASERAM+0x06
BCD_SecondsH			EQU	BASERAM+0x07

Digit0				EQU	BASERAM+0x08
Digit1				EQU	BASERAM+0x09

RefreshCounter			EQU	BASERAM+0x0A

; used by LED_MUX
Offset				EQU	BASERAM+0x0B
LED_Counter			EQU	BASERAM+0x0C
LED_StateH			EQU	BASERAM+0x0D
LED_StateL			EQU	BASERAM+0x0E

MinutesValue			EQU	BASERAM+0x0E
ErrorCode			EQU	BASERAM+0x0F

LED_Digit			EQU	BASERAM+0x10
State				EQU	BASERAM+0x11

HexValue			EQU	BASERAM+0x12

;--------------------------------------------------------------------
ButtonStage			EQU	BASERAM+0x13	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x14	;
ButtonCounterL			EQU	BASERAM+0x15	;

ButtonMask			EQU	BASERAM+0x16

; define your button(s)
Button0_Stage			EQU	BASERAM+0x17
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x18
Button0_CounterL		EQU	BASERAM+0x19

