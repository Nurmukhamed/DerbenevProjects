;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA

RAM_RG1			EQU	0eh	; Memory register for RG1
RAM_RG2			EQU	0fh	; Memory register for RG2
RAM_RG3			EQU	10h	; Memory register for RG3
RAM_T			EQU	11h	; Memory Register for 4-bits trigger latch

LineStateBuf		EQU	12h	; for 11 channells
LineStateCountersBuff	EQU	1Dh	; for 11 channels

Channel			EQU	29h	; Channel number
State			EQU	2Ah
CurrentLineState	EQU	2Bh
CurrentLineStateCounter	EQU	2Ch

RAMportTemp		EQU	2Dh	; temp register for WREG, used by Delay5ms,

Dly_temp		EQU	2Eh
Offset1:		EQU	2Fh

temp12			EQU	30h	; used by RS232_PutChar1


		CBLOCK	0x31
			TxReg			; Transmit Data Holding/Shift Reg
			RxReg			; Rcv Data Holding Reg
                        RxTemp
			SerialStatus		; Txmt & Rev Status/Control Reg
			BitCount
			ExtraBitCount		; Parity & Stop Bit Count
			SaveWReg		; temp hold reg of WREG on INT
                        SaveStatus		; temp hold reg of STATUS Reg on INT
		ENDC

Flag			EQU	39h		;
_GreenLEDon		EQU	1		; bit 1
_RedLEDon		EQU	2		; bit 2

TimeCounterH		EQU	3Ah			
TimeCounterL		EQU	3Bh

Mode			EQU	3Ch

DelayValue		EQU	3Dh	; delay value
Offset			EQU	3Eh	; for Branch

BeepTemp1		EQU	3fh
BeepTemp2		EQU	40h
TempFreq		EQU	41h
BeepLengthH		EQU	42h
BeepLengthL		EQU	43h
Freq			EQU	44h
ErrorCode		EQU	45h

ResultCode		EQU	46h	; used by GetLineStatus
KeepPA			EQU	47h	; used by UpdateRegisters
KeepPB			EQU	48h	; used by UpdateRegisters

