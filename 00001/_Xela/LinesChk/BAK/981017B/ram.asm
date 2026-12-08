;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA

RAM_RG1			EQU	0eh	; Memory register for RG1
RAM_RG2			EQU	0fh	; Memory register for RG2
RAM_RG3			EQU	10h	; Memory register for RG3
RAM_T			EQU	11h	; Memory Register for 4-bits trigger latch

;---------------------------------------------------------------
;		H		L	
;	7654 3210	7654 3210
;	nnnn =State
;	     mmmm	mmmm mmmm = TimeCount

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
;---------------------------------------------------------------
Channel			EQU	2Ah	; Channel number
;State			EQU	2Bh
CurrentLineStateBuf	EQU	2Ch	; &2dh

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

Flag				EQU	39h		;
_GreenLEDon			EQU	1		; bit 1
_RedLEDon			EQU	2		; bit 2
_TalkTimeCounterOverflow	EQU	3		; bit 3
_TalkTimeTimeout		EQU	4		; bit 4
_ThisIsActiveChannel		EQU	5		; bit 5
_RelayIsOn			EQU	6		; bit 6
_LineConnected			EQU	7		; bit 7

ElapsedTimeG		EQU	3Ah
ElapsedTimeH		EQU	3Bh			
ElapsedTimeL		EQU	3Ch

ActiveChannel		EQU	3Dh

DelayValue		EQU	3Eh	; delay value

Offset			EQU	3Fh	; for Branch
ErrorCode		EQU	3Fh

BeepTemp1		EQU	40h
BeepTemp2		EQU	41h
TempFreq		EQU	42h
BeepLengthH		EQU	43h
BeepLengthL		EQU	44h
Freq			EQU	45h

ResultCode		EQU	46h	; used by GetLineStatus
KeepPA			EQU	47h	; used by UpdateRegisters
KeepPB			EQU	48h	; used by UpdateRegisters

TimeoutG		EQU	49h	;
TimeoutH		EQU	4Ah	;
TimeoutL		EQU	4Bh	;

HighMessageAddr		EQU	4Ch	; used by SendMessage
LowMessageAddr		EQU	4Dh	;
CharCounter		EQU	4Eh	;
FlashCounter		EQU	4eh

MainState:		EQU	4Dh	;
CurrentChannelState	EQU	4fh	;
