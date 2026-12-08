#if PIC12F629
; PIC 12F629
; 20..5F - register file
BASERAM			EQU	0x20

RAM_GPIO		EQU	BASERAM+0x00
ActLED_Counter1		EQU	BASERAM+0x01
ActLED_Counter2		EQU	BASERAM+0x02
ActLED_Counter		EQU	BASERAM+0x03

Flag			EQU	BASERAM+0x04
_RingDetected		EQU	0x0
RingLowCounter		EQU	BASERAM+0x05
RingHighCounter		EQU	BASERAM+0x06

DelayValueH		EQU	BASERAM+0x07
DelayValueL		EQU	BASERAM+0x08

RingTimeoutCounterH	EQU	BASERAM+0x09
RingTimeoutCounterL	EQU	BASERAM+0x0A

temp			EQU	BASERAM+0x0B

#endif
