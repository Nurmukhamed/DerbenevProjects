;PIC 16F84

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

State:			EQU	1Dh	;State of the program
ChargeCounterL		EQU	1Eh	;Charge counter low byte
DischargeCounterL	EQU	1Fh	;Discharge counter low byte

