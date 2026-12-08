;PIC 16F84
;0C..2F - register file

LED_Counter		EQU	10h
LED_tmp			EQU	11h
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
DischargeCounterL	EQU	20h	;Discharge counter low byte

TimeToChargeL		EQU	21h	;Used by SelfTest
TimeToChargeH		EQU	22h	;Used by SelfTest
TimeToDischargeL	EQU	23h	;Used by SelfTest
TimeToDischargeH	EQU	24h	;Used by SelfTest

ACCaLO			EQU	25h
ACCaHI			EQU	26h
ACCbLO			EQU	27h
ACCbHI			EQU	28h
ACCcLO			EQU	29h
ACCcHI			EQU	2Ah
ACCdLO			EQU	2Bh
ACCdHI			EQU	2Ch
temp			EQU	2Dh
