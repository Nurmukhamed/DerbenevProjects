;PIC 16F84
;0C..2F - register file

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

; 0,1,2 -segment counter
; 4,5 - digit counter
; 7 - init flag
_Init_LED_Flag		EQU	.7
LED_Flag		EQU	1Dh	;


State:			EQU	1Eh	;State of the program
ChargeCounterL		EQU	1Fh	;Charge counter low byte
ChargeCounterH		EQU	20h
DischargeCounterL	EQU	21h	;Discharge counter low byte
DischargeCounterH	EQU	22h	;Discharge counter low byte

ACCaLO			EQU	23h
ACCaHI			EQU	24h
ACCbLO			EQU	25h
ACCbHI			EQU	26h
ACCcLO			EQU	27h
ACCcHI			EQU	28h
ACCdLO			EQU	29h
ACCdHI			EQU	2Ah
ACCeLO			EQU	2Bh
ACCeHI			EQU	2Ch
temp			EQU	2Dh
ErrorCode		EQU	2Eh

LowBorderL		EQU	2Fh	; Operating range
LowBorderH		EQU	30h
HighBorderL		EQU	31h
HighBorderH		EQU	32h

BCD_temp		EQU	33h
BCD_Result		EQU	34h

