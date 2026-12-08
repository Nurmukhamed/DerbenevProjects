;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG, used by Delay5ms,

; Used by DisplayGreetings
Dly_temp		EQU	0fh
Offset1:		EQU	10h

temp12			EQU	11h	; used by RS232_PutChar1


		CBLOCK	0x12
			TxReg			; Transmit Data Holding/Shift Reg
			RxReg			; Rcv Data Holding Reg
                        RxTemp
			SerialStatus		; Txmt & Rev Status/Control Reg
			BitCount
			ExtraBitCount		; Parity & Stop Bit Count
			SaveWReg		; temp hold reg of WREG on INT
                        SaveStatus		; temp hold reg of STATUS Reg on INT
		ENDC

Flag			EQU	1ah		;
_Overflow		EQU	1		; bit 1
_StoreZeroState		EQU	2		; bit 2
_StoreHighState		EQU	3		; bit 3
_DoEverything		EQU	4

TimeCounterH		EQU	1bh			
TimeCounterL		EQU	1ch

;Value1			EQU	1dh	; for comparing results
;Value2			EQU	1eh

Mode			EQU	1fh

DelayValue		EQU	20h	; delay value
SkipValue		EQU	21h	; how many pulses to skip
DataBuf			EQU	22h
DataBufEnd		EQU	4FH

