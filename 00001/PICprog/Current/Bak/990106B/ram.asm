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

RxCounter		EQU	21h	; Received bytes counter
RxCheckSum		EQU	22h	; 

ErrorCode		EQU	23h

AddressCounterH		EQU	24h
AddressCounterL		EQU	25h
CheckSumH		EQU	26h
CheckSumL		EQU	27h

CommandCode		EQU	28h
Offset			EQU	29h
Flag			EQU	2Ah
_AdvancedMode		EQU	0	; bit 1
_RxError		EQU	1
_Echo			EQU	2
_ProgramDataAreaFlag	EQU	3	; bit 3
_EchoSent		EQU	4	; BIT 4

DataTempH		EQU	2Bh
DataTempL		EQU	2Ch
BitCounter		EQU	2Dh
ProgFlagsH		EQU	2Eh
ProgFlagsL		EQU	2Fh

LastReceivedChar	EQU	30h
TempChar		EQU	31h

DataBuf:		EQU	40h	; 40-4Fh
_DataBufLength		EQU	.6


