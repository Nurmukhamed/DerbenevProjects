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
_MinutesChanged	EQU	0x3
_SecondsChanged	EQU	0x4
_ProgramOperatingMode	EQU	5	; enables control by timer
_PowerOnAuto	EQU	0x6	; activated by timer
_Return		EQU	0x7

Flag1		EQU	BASERAM+0x13
_ShowSeconds	EQU	0x0
_TimeModified	EQU	0x1
_AlarmOn	EQU	0x2
_AlarmOccured	EQU	0x3
_Speaker	EQU	0x4
_HalfBright	EQU	0x5
_HalfBrightKeep	EQU	0x6

IR_Data		EQU	BASERAM+0x14

KeepW		EQU	BASERAM+0x15
KeepSTATUS	EQU	BASERAM+0x16
TimeoutG	EQU	BASERAM+0x17
TimeoutH	EQU	BASERAM+0x18
TimeoutL	EQU	BASERAM+0x19

State		EQU	BASERAM+0x1A

Hours		EQU	BASERAM+0x1B
Minutes		EQU	BASERAM+0x1C
Seconds		EQU	BASERAM+0x1D
PCF_Address	EQU	BASERAM+0x1E
PCF_Data	EQU	BASERAM+0x1F
PCF_Command	EQU	BASERAM+0x20

TempHours	EQU	BASERAM+0x21	; do not modify
TempMinutes	EQU	BASERAM+0x22	; this order

ByteCounter	EQU	BASERAM+0x23

KeepPCLATH	EQU	BASERAM+0x24
CurrentStageNumber	EQU	BASERAM+0x25
temp1		EQU	BASERAM+0x26
BCD_temp	EQU	BASERAM+0x27
TempW		EQU	BASERAM+0x28

ExitCode	EQU	BASERAM+0x29
OldMinutes	EQU	BASERAM+0x2A

AlarmHours	EQU	BASERAM+0x2B
AlarmMinutes	EQU	BASERAM+0x2C
LoopCounter	EQU	BASERAM+0x2D
AlarmLoopCounter	EQU	BASERAM+0x2E
OldSeconds	EQU	BASERAM+0x2F

KeepFSR		EQU	BASERAM+0x30
EE_Address	EQU	BASERAM+0x31
EE_Data		EQU	BASERAM+0x32

TimeBuffer	EQU	BASERAM+0x3B
; interval 0 nn nn nn nn
; interval 1 nn nn nn nn
; interval 2 nn nn nn nn
; interval 3 nn nn nn nn
; interval 4 nn nn nn nn
; interval 5 nn nn nn nn
; interval 6 nn nn nn nn
; interval 7 nn nn nn nn
; interval 8 nn nn nn nn
_NumberOfStages	EQU	D'9'

;--------------------------------------------------------------------
_PCF_Flags		EQU	0x1D
_PCF_AlarmHours1	EQU	0x1E
_PCF_AlarmMinutes1	EQU	0x1F

_PCF_TimeBuffer		EQU	0x20

