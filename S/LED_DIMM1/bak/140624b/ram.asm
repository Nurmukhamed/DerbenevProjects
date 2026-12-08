#if PIC16F819
; PIC 16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

;--------------------------------------------------------------------
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01

;--------------------------------------------------------------------
ActLED_ElapsedTimeG	EQU	BASERAM+0x02
ActLED_ElapsedTimeH	EQU	BASERAM+0x03
ActLED_ElapsedTimeL	EQU	BASERAM+0x04
ActLED_TimeoutG		EQU	BASERAM+0x05
ActLED_TimeoutH		EQU	BASERAM+0x06
ActLED_TimeoutL		EQU	BASERAM+0x07

;--------------------------------------------------------------------
DelayVal01		EQU	BASERAM+0x08
DelayVal02		EQU	BASERAM+0x09

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonState			EQU	BASERAM+0x0A	;
ButtonFlags			EQU	ButtonState	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x0B	;
ButtonCounterL			EQU	BASERAM+0x0C	;

ButtonMask			EQU	BASERAM+0x0D

;--------------------------------------------------------------------
; define your button(s)
ButtonMinus_State		EQU	BASERAM+0x0E
ButtonMinus_Flags		EQU	ButtonMinus_State
ButtonMinus_CounterH		EQU	BASERAM+0x0F
ButtonMinus_CounterL		EQU	BASERAM+0x10

; define your button(s)
ButtonPlus_State		EQU	BASERAM+0x11
ButtonPlus_Flags		EQU	ButtonPlus_State
ButtonPlus_CounterH		EQU	BASERAM+0x12
ButtonPlus_CounterL		EQU	BASERAM+0x13

;--------------------------------------------------------------------
Offset				EQU     BASERAM+0x14
State				EQU     BASERAM+0x15

OffsetH				EQU     BASERAM+0x16
OffsetL				EQU     BASERAM+0x17

PWM_Value			EQU     BASERAM+0x18
ErrorLoopCounter		EQU     BASERAM+0x19

;--------------------------------------------------------------------
TimeoutG			EQU     BASERAM+0x1A
TimeoutH			EQU     BASERAM+0x1B
TimeoutL			EQU     BASERAM+0x1C
ElapsedTimeG			EQU     BASERAM+0x1D
ElapsedTimeH			EQU     BASERAM+0x1E
ElapsedTimeL			EQU     BASERAM+0x1F

ActLED_State			EQU     BASERAM+0x20
ActLED_StatePrev		EQU     BASERAM+0x21

State2				EQU     BASERAM+0x22
Brightness			EQU     BASERAM+0x23

Flag				EQU     BASERAM+0x24
_FirstEntry			EQU	0

