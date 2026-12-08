#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM         		EQU     0x20
#endif

;--------------------------------------------------------------------
RAMportA        		EQU     BASERAM+0x01
RAMportB        		EQU     BASERAM+0x02
RAMportC        		EQU     BASERAM+0x03

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonState			EQU	BASERAM+0x04	;
ButtonFlags			EQU	ButtonState	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x05	;
ButtonCounterL			EQU	BASERAM+0x06	;

ButtonMask			EQU	BASERAM+0x07

; define your button(s)
Button0_State			EQU	BASERAM+0x08
Button0_Flags			EQU	Button0_State
Button0_CounterH		EQU	BASERAM+0x09
Button0_CounterL		EQU	BASERAM+0x0A

;--------------------------------------------------------------------
Offset				EQU     BASERAM+0x0B
State				EQU     BASERAM+0x0C

;--------------------------------------------------------------------
ActLED_ElapsedTimeG		EQU     BASERAM+0x0E
ActLED_ElapsedTimeH		EQU     BASERAM+0x0F
ActLED_ElapsedTimeL		EQU     BASERAM+0x10
ActLED_TimeoutG			EQU     BASERAM+0x11
ActLED_TimeoutH			EQU     BASERAM+0x12
ActLED_TimeoutL			EQU     BASERAM+0x13
ActLED_State			EQU     BASERAM+0x14
ActLED_StatePrev		EQU     BASERAM+0x15

OffsetH				EQU     BASERAM+0x16
OffsetL				EQU     BASERAM+0x17

;--------------------------------------------------------------------
DelayVal01			EQU     BASERAM+0x18
DelayVal02			EQU     BASERAM+0x19
ErrorLoopCounter		EQU     BASERAM+0x1A

;--------------------------------------------------------------------
PWM_Value			EQU     BASERAM+0x1B

;--------------------------------------------------------------------
ElapsedTimeG			EQU     BASERAM+0x1C
ElapsedTimeH			EQU     BASERAM+0x1D
ElapsedTimeL			EQU     BASERAM+0x1E
TimeoutG			EQU     BASERAM+0x1F
TimeoutH			EQU     BASERAM+0x20
TimeoutL			EQU     BASERAM+0x21
