;PIC 16F84
;0C..4F - register file

Offset			EQU	12h

; used by interrupt routine to count once per second
ElapsedTimeL		EQU	16h	; Low byte of Timeout value
ElapsedTimeH		EQU	17h	; High byte of timeout value
ElapsedTimeG		EQU	18h	; Third byte of timeout value

BitMask			EQU	19h	;used by LED_OutDigit
LED_Digit		EQU	1Ah	;used by LED_OutDigit
LED_Byte		EQU	1Bh	;
;LED_DigitsCounter	EQU	1Ch	;current digit number (Used by LED_OutDigit)
LED_Data		EQU	1Dh	;7-segment code

State			EQU	1Fh	;State of the program

CurrentDigit		EQU	20h
DelayValue		EQU	21h
DelayTemp		EQU	22h

KeepW			EQU	23h
KeepSTATUS		EQU	24h

TimeoutG		EQU	25h
TimeoutH		EQU	26h
TimeoutL		EQU	27h

Mode			EQU	28h

Flag			EQU	29h
_ButtonPressed		EQU	0
_Timeout		EQU	1
_TimeUpdated		EQU	2

select_temp		EQU	2Ah
temp			EQU	36h

; Variables for interrupt handle procedures
RAMportA		EQU	37h	; Memory register for PortA
RAMportAtemp		EQU	38h	; temp for WREG
RAMportB		EQU	39h	; Memory register for PortB
RAMportBtemp		EQU	3Ah	; temp for WREG

temp12			EQU	47h	; used by RS232_PutChar1

		CBLOCK	0x48
			TxReg			; Transmit Data Holding/Shift Reg
			RxReg			; Rcv Data Holding Reg
                        RxTemp
			SerialStatus		; Txmt & Rev Status/Control Reg
			BitCount
			ExtraBitCount		; Parity & Stop Bit Count
			SaveWReg		; temp hold reg of WREG on INT
                        SaveStatus		; temp hold reg of STATUS Reg on INT
		ENDC

