; PIC12F675
; 20..5F - register file
BASERAM			EQU	0x20

RAM_GPIO		EQU	BASERAM+0x00
RAM_GPIOtemp		EQU	BASERAM+0x01
Offset			EQU	BASERAM+0x02
Flag			EQU	BASERAM+0x03
_ButtonPressed		EQU	0x0
_Finish			EQU	0x1

DelayValH		EQU	BASERAM+0x04
DelayValL		EQU	BASERAM+0x05

EE_Address		EQU	BASERAM+0x06
EE_Data			EQU	BASERAM+0x07

Checksum		EQU	BASERAM+0x08
temp			EQU	BASERAM+0x09
BitMask			EQU	BASERAM+0x0A

FreqCounterA_H		EQU	BASERAM+0x0B
FreqCounterA_L		EQU	BASERAM+0x0C

FreqCounterB_H		EQU	BASERAM+0x0D
FreqCounterB_L		EQU	BASERAM+0x0E

PowerLevel		EQU	BASERAM+0x0F
CalibratedDelayValue	EQU	BASERAM+0x10

; bits area to keep device status (on/off)
EE_PowerArea		EQU	0x30		; in EEPROM
_EE_PowerAreaLength	EQU	0x0F+1
