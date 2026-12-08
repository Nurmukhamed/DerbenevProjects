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

#endif
