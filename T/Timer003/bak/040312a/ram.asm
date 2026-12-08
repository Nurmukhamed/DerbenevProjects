#if PIC12F629
; PIC 12F629
; 20..5F - register file
BASERAM			EQU	0x20
;--------------------------------------------------------------------
RAM_GPIO		EQU	BASERAM+0x00

; begin - do not modify the following order
ButtonStage		EQU	BASERAM+0x01	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	BASERAM+0x02	;
ButtonCounterL		EQU	BASERAM+0x03	;

ButtonMask		EQU	BASERAM+0x04

; define your button(s)
Button0_Stage		EQU	BASERAM+0x05
Button0_Flags		EQU	Button0_Stage
Button0_CounterH	EQU	BASERAM+0x06
Button0_CounterL	EQU	BASERAM+0x07
;--------------------------------------------------------------------
temp			EQU	BASERAM+0x08
Offset			EQU	BASERAM+0x09
;--------------------------------------------------------------------
EE_Address		EQU	BASERAM+0x0A
EE_Data			EQU	BASERAM+0x0B

DelayVal01		EQU	BASERAM+0x0C
DelayVal02		EQU	BASERAM+0x0D
;--------------------------------------------------------------------
ModeLED_Counter		EQU	BASERAM+0x0E
ModeLED_TimeoutG	EQU	BASERAM+0x0F
ModeLED_TimeoutH	EQU	BASERAM+0x10
ModeLED_TimeoutL	EQU	BASERAM+0x11
ModeLED_ElapsedTimeG	EQU	BASERAM+0x12
ModeLED_ElapsedTimeH	EQU	BASERAM+0x13
ModeLED_ElapsedTimeL	EQU	BASERAM+0x14

;--------------------------------------------------------------------
State			EQU	BASERAM+0x15

Flag			EQU	BASERAM+0x16
_ButtonEntry		EQU	0x0
_NeedToUpdateEEPROM	EQU	0x1

;--------------------------------------------------------------------
TimeSetting		EQU	BASERAM+0x17

;--------------------------------------------------------------------
FinCounterH		EQU	BASERAM+0x18
FinCounterL		EQU	BASERAM+0x19

;--------------------------------------------------------------------
TimeCountdownH		EQU	BASERAM+0x1A
TimeCountdownL		EQU	BASERAM+0x1B

SecondsCountdown	EQU	BASERAM+0x1C
MinutesCountdown	EQU	BASERAM+0x1D
#endif

