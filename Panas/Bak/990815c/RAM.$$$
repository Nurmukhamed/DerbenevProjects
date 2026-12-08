;PIC 16F84
;0C..4F - register file

CycleCounter		EQU	0Ch
WaitTimeCounter		EQU	0dh
SkipTimeCounter		EQU	0eh
TimeCounter25_6		EQU	10h
send_temp		EQU	11h
ByteCode		EQU	12h

ElapsedTimeL		EQU	16h	; Low byte of Timeout value
ElapsedTimeH		EQU	17h	; High byte of timeout value
ElapsedTimeG		EQU	18h	; Third byte of timeout value

BitMask			EQU	19h	;
ByteCounter		EQU	1Ah
SkipTimeCounter1	EQU	1Bh

State			EQU	1Fh	;State of the program

CurrentDigit		EQU	20h
DelayValue		EQU	21h
DelayTemp		EQU	22h

KeepW			EQU	23h
KeepSTATUS		EQU	24h

TimeoutG		EQU	25h
TimeoutH		EQU	26h
TimeoutL		EQU	27h

Flag			EQU	29h
_ButtonPressed		EQU	0
_Timeout		EQU	1
_TimeUpdated		EQU	2
_Error			EQU	3
_Confirmation		EQU	4
_EQ			EQU	5
_RedTest		EQU	6
_Pulse			EQU	7

CharCounter		EQU	2Ah
temp			EQU	2Bh

; Variables for interrupt handle procedures
RAMportA		EQU	2Ch	; Memory register for PortA
RAMportAtemp		EQU	2Dh	; temp for WREG
RAMportB		EQU	2Eh	; Memory register for PortB
RAMportBtemp		EQU	2Fh	; temp for WREG

; Data Buffer
DataBuf			EQU	30h
PhoneDataBuf		EQU	30h	; for 19 bits
;			EQU	31h
;			EQU	32h
PBXdataBuf		EQU	33h	; for 48 bits
;			EQU	34h
;			EQU	35h
;			EQU	36h
;			EQU	37h
;			EQU	38h

dly_temp		EQU	44h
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

