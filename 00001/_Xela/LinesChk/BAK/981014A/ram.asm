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
;#00: 12 13
;#01: 14 15
;#02: 16 17
;#03: 18 19
;#04: 1A 1B
;#05: 1C 1D
;#06: 1E 1F
;#07: 20 21
;#08: 22 23
;#09: 24 25
;#0A: 26 27
;#0B: 28 29
Channel			EQU	2Ah	; Channel number
State			EQU	2Bh
CurrentLineState	EQU	2Ch
CurrentLineStateCounter	EQU	2Dh

RAMportTemp		EQU	2Eh	; temp register for WREG, used by Delay5ms,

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

ElapsedTimeG		EQU	3Ah
ElapsedTimeH		EQU	3Bh			
ElapsedTimeL		EQU	3Ch

Mode			EQU	3Dh

DelayValue		EQU	3Eh	; delay value
Offset			EQU	3Fh	; for Branch

BeepTemp1		EQU	40h
BeepTemp2		EQU	41h
TempFreq		EQU	42h
BeepLengthH		EQU	43h
BeepLengthL		EQU	44h
Freq			EQU	45h
ErrorCode		EQU	46h

ResultCode		EQU	47h	; used by GetLineStatus
KeepPA			EQU	48h	; used by UpdateRegisters
KeepPB			EQU	49h	; used by UpdateRegisters

TimeoutG		EQU	4Ah	;
TimeoutH		EQU	4Bh	;
TimeoutL		EQU	4Ch	;

HighMessageAddr		EQU	4dh	; used by SendMessage
LowMessageAddr		EQU	4eh	;
CharCounter		EQU	4fh	;
