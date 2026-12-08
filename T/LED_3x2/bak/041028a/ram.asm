#if PIC16F870
; 20..7F - register file
BASERAM			EQU	0x20
#endif
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02

;--------------------------------------------------------------------
LED_Digit		EQU	BASERAM+0x03
Offset			EQU	BASERAM+0x04
RefreshCounter		EQU	BASERAM+0x05

LED_Digit0		EQU	BASERAM+0x06
LED_Digit1		EQU	BASERAM+0x07
LED_Digit2		EQU	BASERAM+0x08
LED_Digit3		EQU	BASERAM+0x09
LED_Digit4		EQU	BASERAM+0x0A
LED_Digit5		EQU	BASERAM+0x0B

;--------------------------------------------------------------------
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x0C	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x0D	;
ButtonCounterL			EQU	BASERAM+0x0E	;

ButtonMask			EQU	BASERAM+0x0F

; define your button(s)
Button0_Stage			EQU	BASERAM+0x10
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x11
Button0_CounterL		EQU	BASERAM+0x12

Button1_Stage			EQU	BASERAM+0x13
Button1_Flags			EQU	Button0_Stage
Button1_CounterH		EQU	BASERAM+0x14
Button1_CounterL		EQU	BASERAM+0x15

temp				EQU	BASERAM+0x16
;--------------------------------------------------------------------
ErrorCode			EQU	BASERAM+0x17

