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
temp			EQU	2Bh

; Variables for interrupt handle procedures
RAMportA		EQU	2Ch	; Memory register for PortA
RAMportAtemp		EQU	2Dh	; temp for WREG
RAMportB		EQU	2Eh	; Memory register for PortB
RAMportBtemp		EQU	2Fh	; temp for WREG

; Data Buffer
DataBuf			EQU	30	; 30-3Fh (19+47)/8=9 bytes really?
DataBufEnd		EQU	3Fh
BufferLength		EQU	.20	;DataBufEnd-DataBuf

TimeCounter		EQU	45h	; 
BitCounter		EQU	46h	; 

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

