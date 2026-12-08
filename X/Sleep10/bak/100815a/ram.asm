#if PIC10F200
; 10..1F - register file
BASERAM		EQU	0x10
#endif

RAM_GPIO		EQU	BASERAM+0x00
temp			EQU	BASERAM+0x01
;OutputState		EQU	BASERAM+0x02
InputState		EQU	BASERAM+0x03
Counter			EQU	BASERAM+0x04
DelayValue1		EQU	BASERAM+0x05
DelayValue2		EQU	BASERAM+0x06
ChecksumValueH		EQU	BASERAM+0x07
ChecksumValueL		EQU	BASERAM+0x08
