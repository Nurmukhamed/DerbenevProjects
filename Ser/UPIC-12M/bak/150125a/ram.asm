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
