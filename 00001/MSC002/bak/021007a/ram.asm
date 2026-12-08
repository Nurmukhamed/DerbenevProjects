#if PIC16F628
; PIC 16F84
; 20..7F - register file
#else
; PIC 12C508A
; 07..1F - register file
#endif

#if PIC16F628
BASERAM		EQU	0x20	;
#else
BASERAM		EQU	0x07	;
#endif

#if PIC16F628
RAMportB		EQU	BASERAM+0x00	;
#else
RAM_GPIO		EQU	BASERAM+0x00	;
#endif

;temp			EQU	BASERAM+0x01
RT_AdjustCounter	EQU	BASERAM+0x02

FuncValueH		EQU	BASERAM+0x03
FuncValueL		EQU	BASERAM+0x04

Flag			EQU	BASERAM+0x05
_SensorStatus		EQU	0x0
_FuncResult		EQU	0x1
_ButtonStatus		EQU	0x2
_OutControl		EQU	0x3
_OutSignalType		EQU	0x4
_LED_Control		EQU	0x5
_ActiveInterval		EQU	0x6
_ActiveIntervalM	EQU	0x7

State			EQU	BASERAM+0x06

DelayVal01		EQU	BASERAM+0x07
DelayVal02		EQU	BASERAM+0x08

LED_Counter		EQU	BASERAM+0x09

LoopCounter		EQU	BASERAM+0x0A
LoopCounterM		EQU	BASERAM+0x0B

PressedTimeCounter	EQU	BASERAM+0x0C

ActiveTimeCounter	EQU	BASERAM+0x0D
PassiveTimeCounter	EQU	BASERAM+0x0E
TimeCounter		EQU	BASERAM+0x0F
Period			EQU	BASERAM+0x10

TimeCounterM		EQU	BASERAM+0x11
DelayTemp		EQU	BASERAM+0x12

CounterBeforeSleep	EQU	BASERAM+0x13

