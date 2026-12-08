#if PIC18F252
; 00..FF	
BASERAM			EQU	0x00
#endif

;--------------------------------------------------------------------
ActLED_State            EQU     BASERAM+0x10
_ActLED_Off             EQU     0x00
_ActLED_Connected       EQU     0x01
_ActLED_Ready           EQU     0x02
_ActLED_Ring            EQU     0x03
_MaxActLED_State        EQU     0x04

ActLED_StatePrev        EQU     BASERAM+0x11

ActLED_ElapsedTimeG	EQU     BASERAM+0x12
ActLED_ElapsedTimeH	EQU     BASERAM+0x13
ActLED_ElapsedTimeL	EQU     BASERAM+0x14
ActLED_TimeoutG		EQU     BASERAM+0x15
ActLED_TimeoutH		EQU     BASERAM+0x16
ActLED_TimeoutL		EQU     BASERAM+0x17

;--------------------------------------------------------------------
LED_Digit		EQU	BASERAM+0x18
RefreshCounter		EQU	BASERAM+0x19
LED_Digit0		EQU	BASERAM+0x1A
LED_Digit1		EQU	BASERAM+0x1B
LED_Digit2		EQU	BASERAM+0x1D
LED_Digit3		EQU	BASERAM+0x1E
LED_Digit4		EQU	BASERAM+0x1F

Offset			EQU	BASERAM+0x20
OffsetL			EQU	BASERAM+0x21
OffsetH			EQU	BASERAM+0x22

MainProcessOffsetL	EQU	BASERAM+0x23
MainProcessOffsetH	EQU	BASERAM+0x24
MainProcessState	EQU	BASERAM+0x25

;--------------------------------------------------------------------
CounterValueH		EQU	BASERAM+0x26
CounterValueL		EQU	BASERAM+0x27

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonState                     EQU     BASERAM+0x28    ;
ButtonFlags                     EQU     ButtonState     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x29    ;
ButtonCounterL                  EQU     BASERAM+0x2A    ;

ButtonMask                      EQU     BASERAM+0x2B
Button_LongPressCountH		EQU     BASERAM+0x2C
Button_LongPressCountL		EQU     BASERAM+0x2D

; define your button(s)
BTN_ButtonState               	EQU     BASERAM+0x2E
BTN_ButtonFlags               	EQU     BTN_ButtonState
BTN_ButtonCounterH            	EQU     BASERAM+0x2F
BTN_ButtonCounterL      	EQU     BASERAM+0x30

ProcessMainOffsetH		EQU     BASERAM+0x31
ProcessMainOffsetL		EQU     BASERAM+0x32

BTN_ButtonLongPressCountH	EQU     BASERAM+0x33
BTN_ButtonLongPressCountL	EQU     BASERAM+0x34

temp				EQU     BASERAM+0x35

;--------------------------------------------------------------------
PulseCounterValueH		EQU	BASERAM+0x36
PulseCounterValueL		EQU	BASERAM+0x37
TMR0_ValueH			EQU	BASERAM+0x38
TMR0_ValueL			EQU	BASERAM+0x39


ErrorCode			EQU	BASERAM+0x3A

;--------------------------------------------------------------------
Int_KeepPCLATH			EQU	BASERAM+0x3B
Int_KeepPCLATU			EQU	BASERAM+0x3C
Int_KeepBSR			EQU	BASERAM+0x3D
Int_KeepWREG			EQU	BASERAM+0x3E
Int_KeepSTATUS			EQU	BASERAM+0x3F

ValueH				EQU	BASERAM+0x40
ValueL				EQU	BASERAM+0x41

;--------------------------------------------------------------------
;SumH				EQU	BASERAM+0x42
;SumL				EQU	BASERAM+0x43

;--------------------------------------------------------------------
UnitCounterH			EQU	BASERAM+0x44
UnitCounterL			EQU	BASERAM+0x45
CalibrationValueH		EQU	BASERAM+0x46
CalibrationValueL		EQU	BASERAM+0x47

;--------------------------------------------------------------------
Product				EQU	BASERAM+0xA0	; 4 bytes
Mul_Temp			EQU	BASERAM+0xA4	; 4 bytes
Multiplicand			EQU	BASERAM+0xA8	; 2 bytes
Multiplier			EQU	BASERAM+0xAA	; 2 bytes
BitCount			EQU	BASERAM+0xAC	; 1 byte
;--------------------------------------------------------------------
