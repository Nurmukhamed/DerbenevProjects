;PIC 16F84
;0C..4F - register file

Offset			EQU	0x0C

; used by interrupt routine to count once per second

ElapsedTimeL		EQU	0x0D	; Low byte of Timeout value
ElapsedTimeH		EQU	0x0E	; High byte of timeout value
ElapsedTimeG		EQU	0x0F	; Third byte of timeout value

BitMask			EQU	0x10	;used by LED_OutDigit
LED_Digit		EQU	0x11	;used by LED_OutDigit
LED_Byte		EQU	0x12	;
LED_DigitsCounter	EQU	0x13	;current digit number (Used by LED_OutDigit)
LED_Data		EQU	0x14	;7-segment code
int_temp		EQU	0x15	; used by IntHandle

State			EQU	0x16	;State of the program

CurrentDigit		EQU	0x17
DelayValue		EQU	0x18
DelayTemp		EQU	0x19

KeepW			EQU	0x1A
KeepSTATUS		EQU	0x1B

TimeoutG		EQU	0x1C
TimeoutH		EQU	0x1D
TimeoutL		EQU	0x1E

Flag			EQU	0x1F
_SetButtonPressed	EQU	0
_PlusButtonPressed	EQU	1
_MinusButtonPressed	EQU	2
_StartButtonPressed	EQU	3
_StopButtonPressed	EQU	4
_Timeout		EQU	5
_TimeUpdated		EQU	6
_HalfSecond		EQU	7
	
Flag1			EQU	0x20
_EnableTimeCount	EQU	0
_StageNumberFlash	EQU	1
_StageValueFlash	EQU	2
_StageUpdated		EQU	3
;_ButtonPressed		EQU	4

select_temp		EQU	0x21
RT_Counter0		EQU	0x22
RT_Counter1		EQU	0x23
RT_Second		EQU	0x24
RT_Minute		EQU	0x25

SetButtonFlags		EQU	0x26
_ButtonPressed		EQU	0
_ButtonCurrentlyPressed	EQU	1
_ButtonReleased		EQU	2
_ButtonTimeout		EQU	3

DisplayDigit0		EQU	0x27
DisplayDigit1		EQU	0x28
DisplayDigit2		EQU	0x29
DisplayDigit3		EQU	0x2A

CurrentStageDecimal	EQU	0x2B
CurrentValueDecimal	EQU	0x2C

TimeSetting		EQU	0x2D
int_temp1		EQU	0x2E

; used by Bin2BCD
BCD_temp		EQU	0x2F
BCD_Result		EQU	0x30
temp			EQU	0x31

; Variables for interrupt handle procedures
RAMportA		EQU	0x32	; Memory register for PortA
RAMportAtemp		EQU	0x33	; temp for WREG
RAMportB		EQU	0x34	; Memory register for PortB
RAMportBtemp		EQU	0x35	; temp for WREG

Button0_CounterL	EQU	0x36
Button0_CounterH	EQU	0x37
ButtonCounterL		EQU	0x36	; !!!
ButtonCounterH		EQU	0x37	; !!!

Button1_CounterL	EQU	0x38
Button1_CounterH	EQU	0x39

SetButtonStage		EQU	0x3A	;

ChecksumH		EQU	0x3B
ChecksumL		EQU	0x3C
Memory			EQU	0x3D

ButtonsPrevState	EQU	0x3E
Button2_CounterH	EQU	0x3F
Button2_CounterL	EQU	0x40

Button3_CounterH	EQU	0x41
Button3_CounterL	EQU	0x42

CurrentStage		EQU	44h
CurrentStageValue	EQU	45h

StageTimeValues		EQU	46h
;			EQU	47h
;			EQU	48h
;			EQU	49h
;			EQU	4Ah
;			EQU	4Bh
;			EQU	4Ch
;			EQU	4Dh
;			EQU	4Eh
StageTimeValuesEnd	EQU	4Fh

