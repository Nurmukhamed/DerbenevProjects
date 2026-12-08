;PIC 16F84
;0C..4F - register file

CycleCounter		EQU	0Ch
TimeCounter26		EQU	0dh
send_temp		EQU	0eh
ByteCode		EQU	0fh

BitMask			EQU	10h	;
ByteCounter		EQU	11h

CurrentDigit		EQU	12h
DelayValue		EQU	13h
DelayTemp		EQU	14h

KeepW			EQU	15h
KeepSTATUS		EQU	16h

Flag			EQU	17h
_ButtonPressed		EQU	0
_Timeout		EQU	1
_Parity			EQU	2
_Error			EQU	3
_Confirmation		EQU	4
_EQ			EQU	5
_RedTest		EQU	6
_Pulse			EQU	7

CharCounter		EQU	18h
temp			EQU	19h

; Variables for interrupt handle procedures
RAMportA		EQU	1ah	; Memory register for PortA
RAMportAtemp		EQU	1bh	; temp for WREG
RAMportB		EQU	1ch	; Memory register for PortB
RAMportBtemp		EQU	1dh	; temp for WREG

; for data to be displayed on a telephone
LCD_DataBuf		EQU	20h
;			EQU	20h..2fh 16x1 symbols

; Data Buffer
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

