#if PIC12F629
; PIC 12F629
; 20..5F - register file
BASERAM			EQU	0x20

RAM_GPIO		EQU	BASERAM+0x00

RT_AdjustCounter	EQU	BASERAM+0x01

TimingCounterH		EQU	BASERAM+0x02
TimingCounterL		EQU	BASERAM+0x03

LED_TimingCounterH	EQU	BASERAM+0x04
LED_TimingCounterL	EQU	BASERAM+0x05

DelayCounter		EQU	BASERAM+0x06

ElapsedTimeH		EQU	BASERAM+0x07
ElapsedTimeL		EQU	BASERAM+0x08

TimeoutH		EQU	BASERAM+0x09
TimeoutL		EQU	BASERAM+0x0A

LED_TimeCounterOn	EQU	BASERAM+0x0B
LED_TimeCounterOff	EQU	BASERAM+0x0C

Flag			EQU	BASERAM+0x0D
_Success		EQU	0x0

DelayValue		EQU	BASERAM+0x0E
#endif
