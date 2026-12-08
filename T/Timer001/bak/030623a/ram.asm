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
RT_CounterH			EQU	BASERAM+0x07
RT_CounterL			EQU	BASERAM+0x08

Digit0				EQU	BASERAM+0x09
Digit1				EQU	BASERAM+0x0A

RefreshCounter			EQU	BASERAM+0x0B

; used by LED_MUX
Offset				EQU	BASERAM+0x0C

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

Button1_Stage			EQU	BASERAM+0x1A
Button1_Flags			EQU	Button1_Stage
Button1_CounterH		EQU	BASERAM+0x1B
Button1_CounterL		EQU	BASERAM+0x1C

Button2_Stage			EQU	BASERAM+0x1D
Button2_Flags			EQU	Button2_Stage
Button2_CounterH		EQU	BASERAM+0x1E
Button2_CounterL		EQU	BASERAM+0x1F

Flag				EQU	BASERAM+0x20
_DirectionUp			EQU	0x0
_StartButtonEntry		EQU	0x1
_StopButtonEntry		EQU	0x2
_SetupButtonEntry		EQU	0x3
_MinutesUpdated			EQU	0x4
_SecondsUpdated			EQU	0x5

TimerMinutes			EQU	BASERAM+0x21

