#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM		EQU	0x20
#endif

RAMportA	EQU	BASERAM+0x00
RAMportB	EQU	BASERAM+0x01

temp		EQU	BASERAM+0x02
DelayVal01	EQU	BASERAM+0x03
DelayVal02	EQU	BASERAM+0x04

TimingValue	EQU	BASERAM+0x05

MotorFlags	EQU	BASERAM+0x06
_HighTorque	EQU	0x0
_Direction	EQU	0x1

StepNumber	EQU	BASERAM+0x07

Offset		EQU	BASERAM+0x08

