;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG, used by Delay5ms,

CommandWord		EQU	0Fh	;

; Used
Dly_temp		EQU	10h
Offset1:		EQU	11h
temp1			EQU	12h

; Used by Delay
DelayValue		EQU	13h	; delay value

Count			EQU	14h

		CBLOCK	0x15
			TxReg			; Transmit Data Holding/Shift Reg
			RxReg			; Rcv Data Holding Reg
                        RxTemp
			SerialStatus		; Txmt & Rev Status/Control Reg
			BitCount
			ExtraBitCount		; Parity & Stop Bit Count
			SaveWReg		; temp hold reg of WREG on INT
                        SaveStatus		; temp hold reg of STATUS Reg on INT
		ENDC

DataL			EQU	1Dh	;
DataH			EQU	1Eh	;

ReadDataL		EQU	1Fh	;
ReadDataH		EQU	20h	;
DataBuf:		EQU	30h	;

