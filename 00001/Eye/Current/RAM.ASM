;PIC 16F84
;0C..4F - register file

TimeToChargeL		EQU	0Ch	; Used by SelfTest
TimeToChargeH		EQU	0Dh	; Used by SelfTest
TimeToDischargeL	EQU	0Eh	; Used by SelfTest
TimeToDischargeH	EQU	0Fh	; Used by SelfTest

ResultH			EQU	10h	; Value to display
ResultL			EQU	11h	;

Offset			EQU	12h

ElapsedTimeL		EQU	13h	; Low byte of ElapsedTime Count
ElapsedTimeH		EQU	14h	; High byte of ElapsedTime Count
ElapsedTimeG		EQU	15h	; Third byte of ElapsedTime Count
TimeoutL		EQU	16h	; Low byte of Timeout value
TimeoutH		EQU	17h	; High byte of timeout value
TimeoutG		EQU	18h	; Third byte of timeout value

BitMask			EQU	19h	;used by LED_OutDigit
LED_Digit		EQU	1Ah	;used by LED_OutDigit
LED_Byte		EQU	1Bh	;
LED_DigitsCounter	EQU	1Ch	;current digit number (Used by LED_OutDigit)
LED_Data		EQU	1Dh	;7-segment code

; 0,1,2 -segment counter
; 4,5 - digit counter
; 7 - init flag
_Init_LED_Flag		EQU	.7
_LowerDigit		EQU	.6	; 1, if lower digit is being updated
LED_Flag		EQU	1Eh	;

LED_Task		EQU	0ch
; 1-display byte (LED_Byte), 2-display '--', 3-display 'oo'
_DisplayByteFlag	EQU	1
_DisplayMinusFlag	EQU	2
_DisplayCircleFlag	EQU	3

State:			EQU	1Fh	;State of the program
ChargeCounterL		EQU	20h	;Charge counter low byte
ChargeCounterH		EQU	21h
MeasureCount		EQU	22h	; used by Interrupt Handle
MeasureCountTemp	EQU	23h	; 

MaximumH		EQU	24h
MaximumL		EQU	25h

;ACCaLO			EQU	24h
;ACCaHI			EQU	25h
;ACCbLO			EQU	26h
;ACCbHI			EQU	27h
TempH			EQU	26h
TempL			EQU	27h

ACCcLO			EQU	28h
ACCcHI			EQU	29h
ACCdLO			EQU	2Ah
ACCdHI			EQU	2Bh
ACCeLO			EQU	2Ch
ACCeHI			EQU	2Dh
temp			EQU	2Eh
ErrorCode		EQU	2Fh

LowBorderL		EQU	30h	; Operating range
LowBorderH		EQU	31h
HighBorderL		EQU	32h
HighBorderH		EQU	33h

BCD_temp		EQU	34h
BCD_Result		EQU	35h

; Variables for interrupt handle procedures
RAMportA		EQU	36h	; Memory register for PortA
RAMportAtemp		EQU	37h	; temp for WREG

MeasureFlag		EQU	38h
_Finished		EQU	0	; bit 0
_CriticalError		EQU	1	; bit 1
_EdgeSelect		EQU	2	; bit 2 - rising or falling edge for Interrupt
_HaltRequest		EQU	3	; bit 3 - Request Interrupt Halt
_HaltConfirm		EQU	4	; bit 4 - Confirm Interrupt Halt
_GetRawValues		EQU	5	; bit 5 - Get Raw Measured Values
_ButtonCurrentlyPressed	EQU	6	; bit 6 - Set if key currently pressed
_ButtonPressed		EQU	7	; bit 7 - Set if button pressed, should be reset manually

; bits 0..3 - number of key presses
; bits 4..6 - PulseCountState for button
ButtonFlag		EQU	39h	; used by StandBy
_ButtonDefinetlyPressed	EQU	.7

PressedTimeCount	EQU	ErrorCode	; used by Standby

; Result data
MeasureH		EQU	3Ah
MeasureL		EQU	3Bh
KeepW			EQU	3Ch	; temp for WREG
KeepSTATUS		EQU	3Dh	; temp for STATUS Reg
PrescalerValue		EQU	3Eh	; Prescaler value

MeasureCounter		EQU	3Fh	; used by GetInitialValue

Flag1			EQU	40h
_DataIsReady		EQU	.0	; 
_RememberInitial	EQU	.1

Flag2			EQU	41h
_BeginMeasure		EQU	.0
_PushInProcess		EQU	.1
_MeasurePoint		EQU	.2
_ReleaseInProcess	EQU	.3
_MeasureFinishedOk	EQU	.4
_MeasuredDataError	EQU	.5
_MeasureTimeoutError	EQU	.6

DeltaH			EQU	41h
DeltaL			EQU	42h
StartPointH		EQU	43h
StartPointL		EQU	44h
PreviousValueH		EQU	45h
PreviousValueL		EQU	46h
PeakValueH		EQU	47h
PeakValueL		EQU	48h

TempCount		EQU	4Bh
SumH			EQU	4Ch
SumL			EQU	4Dh
InitialResultH		EQU	4Eh	;
InitialResultL		EQU	4Fh

