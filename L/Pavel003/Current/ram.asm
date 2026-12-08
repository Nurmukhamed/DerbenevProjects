#if PIC16F870
; 20..7F - register file
BASERAM				EQU	0x20
#endif
;--------------------------------------------------------------------
RAMportA			EQU	BASERAM+0x00
RAMportB			EQU	BASERAM+0x01
RAMportC			EQU	BASERAM+0x02

Flag				EQU	BASERAM+0x03
_ButtonPort2			EQU	0x0
_PlusButtonPressed		EQU	0x1
_MinusButtonPressed		EQU	0x2
_SettingTimeModified		EQU	0x3

;--------------------------------------------------------------------
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x04	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x05	;
ButtonCounterL			EQU	BASERAM+0x06	;

ButtonMask			EQU	BASERAM+0x07

; define your button(s)
ButtonPlus_Stage		EQU	BASERAM+0x08
ButtonPlus_Flags		EQU	ButtonPlus_Stage
ButtonPlus_CounterH		EQU	BASERAM+0x09
ButtonPlus_CounterL		EQU	BASERAM+0x0A

ButtonMinus_Stage		EQU	BASERAM+0x0B
ButtonMinus_Flags		EQU	ButtonMinus_Stage
ButtonMinus_CounterH		EQU	BASERAM+0x0C
ButtonMinus_CounterL		EQU	BASERAM+0x0D

ButtonStop_Stage		EQU	BASERAM+0x0E
ButtonStop_Flags		EQU	ButtonStop_Stage
ButtonStop_CounterH		EQU	BASERAM+0x0F
ButtonStop_CounterL		EQU	BASERAM+0x10

ButtonLeft_Stage		EQU	BASERAM+0x11
ButtonLeft_Flags		EQU	ButtonLeft_Stage
ButtonLeft_CounterH		EQU	BASERAM+0x12
ButtonLeft_CounterL		EQU	BASERAM+0x13

ButtonRight_Stage		EQU	BASERAM+0x14
ButtonRight_Flags		EQU	ButtonRight_Stage
ButtonRight_CounterH		EQU	BASERAM+0x15
ButtonRight_CounterL		EQU	BASERAM+0x16

;--------------------------------------------------------------------
temp				EQU	BASERAM+0x17

Offset				EQU	BASERAM+0x18
ErrorCode			EQU	BASERAM+0x19
LED_Digit			EQU	BASERAM+0x1A
RefreshCounter			EQU	BASERAM+0x1B

;--------------------------------------------------------------------
Digit0				EQU	BASERAM+0x1C
Digit1				EQU	BASERAM+0x1D
Digit2				EQU	BASERAM+0x1E
Digit3				EQU	BASERAM+0x1F

State				EQU	BASERAM+0x20
;--------------------------------------------------------------------
TimeMinutes			EQU	BASERAM+0x21
TimeSeconds			EQU	BASERAM+0x22

EE_Address			EQU	BASERAM+0x23
EE_Data				EQU	BASERAM+0x24

SettingTimeMinutes		EQU	BASERAM+0x25
SettingTimeSeconds		EQU	BASERAM+0x26

DelayValueH			EQU	BASERAM+0x27
DelayValueL			EQU	BASERAM+0x28

CycleCounter			EQU	BASERAM+0x29
CycleCounter1			EQU	BASERAM+0x2A

;--------------------------------------------------------------------
EE_SettingTimeMinutes		EQU	0x3E		; in EEPROM
EE_SettingTimeSeconds		EQU	0x3F		; in EEPROM

