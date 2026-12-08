;PIC 16F84
;0C..4F - register file


Offset			EQU	0x13
KeepW			EQU	0x14
KeepSTATUS		EQU	0x15

temp			EQU	0x17

; Variables for interrupt handle procedures
RAMportA		EQU	0x18	; Memory register for PortA
RAMportAtemp		EQU	0x19	; temp for WREG
RAMportB		EQU	0x1A	; Memory register for PortB
RAMportBtemp		EQU	0x1B	; temp for WREG

FlashCounterH		EQU	0x1C
FlashCounterL		EQU	0x1D
PowerLevelCounter	EQU	0x1E

PowerLevel0		EQU	0x20	;
PowerLevel1		EQU	0x21	;
PowerLevel2		EQU	0x22	;
PowerLevel3		EQU	0x23	;
PowerLevel4		EQU	0x24	;
PowerLevel5		EQU	0x25	;
PowerLevel6		EQU	0x26	;

EE_Buffer		EQU	0x30

