; 20..7F - register file
BASERAM		EQU	0x20

RAMportA	EQU	BASERAM+0x00
RAMportB	EQU	BASERAM+0x01
RAMportC	EQU	BASERAM+0x02
RAMportAtemp	EQU	BASERAM+0x03
RAMportBtemp	EQU	BASERAM+0x04
RAMportCtemp	EQU	BASERAM+0x05
LED_Digit	EQU	BASERAM+0x06
Offset		EQU	BASERAM+0x07

Digit0		EQU	BASERAM+0x08
Digit1		EQU	BASERAM+0x09
Digit2		EQU	BASERAM+0x0A
Digit3		EQU	BASERAM+0x0B
Digit4		EQU	BASERAM+0x0C
Digit5		EQU	BASERAM+0x0D

ErrorCode	EQU	BASERAM+0x0E
RefreshCounter	EQU	BASERAM+0x0F

temp		EQU	BASERAM+0x10
RX_TempChar	EQU	BASERAM+0x11

Flag		EQU	BASERAM+0x12
_IntComplete	EQU	0x0
_PowerOn	EQU	0x1
_Success	EQU	0x2
_TimeChanged	EQU	0x3
_ProgramOperatingMode	EQU	4
_HalfBright	EQU	0x5

IR_Data		EQU	BASERAM+0x13

KeepW		EQU	BASERAM+0x14
KeepSTATUS	EQU	BASERAM+0x15
TimeoutG	EQU	BASERAM+0x16
TimeoutH	EQU	BASERAM+0x17
TimeoutL	EQU	BASERAM+0x18

State		EQU	BASERAM+0x19

Hours		EQU	BASERAM+0x1A
Minutes		EQU	BASERAM+0x1B
Seconds		EQU	BASERAM+0x1C
PCF_Address	EQU	BASERAM+0x1D
PCF_Data	EQU	BASERAM+0x1E
PCF_Command	EQU	BASERAM+0x1F

ByteCounter	EQU	BASERAM+0x20

KeepPCLATH	EQU	BASERAM+0x21
CurrentStageNumber	EQU	BASERAM+0x22
temp1		EQU	BASERAM+0x23
OldValue	EQU	BASERAM+0x24
BCD_temp	EQU	BASERAM+0x25

TimeBuffer	EQU	BASERAM+0x30
; interval 0 nn nn nn nn
; interval 0 nn nn nn nn
_NumberOfStages	EQU	D'9'

