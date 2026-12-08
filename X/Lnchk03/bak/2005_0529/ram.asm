;--------------------------------------------------------------------
; Memory locations definitions

BASERAM			EQU	0x00

temp			EQU	BASERAM+0x00

DelayVal01		EQU	BASERAM+0x01
DelayVal02		EQU	BASERAM+0x02
;--------------------------------------------------------------------
TX1_DataPointerH	EQU	BASERAM+0x03
TX1_DataPointerL	EQU	BASERAM+0x04
TX1_ByteCounterH	EQU	BASERAM+0x05
TX1_ByteCounterL	EQU	BASERAM+0x06

RX1_DataPointerH	EQU	BASERAM+0x07
RX1_DataPointerL	EQU	BASERAM+0x08
RX1_ByteCounterH	EQU	BASERAM+0x09
RX1_ByteCounterL	EQU	BASERAM+0x0A

TX2_DataPointerH	EQU	BASERAM+0x0B
TX2_DataPointerL	EQU	BASERAM+0x0C
TX2_ByteCounterH	EQU	BASERAM+0x0D
TX2_ByteCounterL	EQU	BASERAM+0x0E

RX2_DataPointerH	EQU	BASERAM+0x0F
RX2_DataPointerL	EQU	BASERAM+0x10
RX2_ByteCounterH	EQU	BASERAM+0x11
RX2_ByteCounterL	EQU	BASERAM+0x12

;--------------------------------------------------------------------
Flag			EQU	BASERAM+0x13
_InterruptsEnabled	EQU	0x0
_RX1_Error		EQU	0x1
_RX2_Error		EQU	0x2
_ME_RX1_Performance	EQU	0x3

ReceivedByte1		EQU	BASERAM+0x14
RX1_ErrorCode		EQU	BASERAM+0x15

WREG_TEMP		EQU	BASERAM+0x16	;variable used for context saving 
STATUS_TEMP		EQU	BASERAM+0x17	;variable used for context saving
BSR_TEMP		EQU	BASERAM+0x18	;variable used for context saving

;--------------------------------------------------------------------
Int_KeepSTATUS		EQU	BASERAM+0x19
Int_KeepWREG		EQU	BASERAM+0x1A
Int_KeepBSR		EQU	BASERAM+0x1B
Int_KeepPCLATU		EQU	BASERAM+0x1C
Int_KeepPCLATH		EQU	BASERAM+0x1D
Int_KeepFSR2H		EQU	BASERAM+0x1E
Int_KeepFSR2L		EQU	BASERAM+0x1F

RXQ_Temp1		EQU	BASERAM+0x20
RXQ_Temp2		EQU	BASERAM+0x21

TX1_Temp		EQU	BASERAM+0x22
QTX1_KeepWREG		EQU	BASERAM+0x23
KeepW1_Send		EQU	BASERAM+0x24

;--------------------------------------------------------------------
ME_ElapsedTimeG		EQU	BASERAM+0x25
ME_ElapsedTimeH		EQU	BASERAM+0x26
ME_ElapsedTimeL		EQU	BASERAM+0x27

ME_TimeoutG		EQU	BASERAM+0x28
ME_TimeoutH		EQU	BASERAM+0x29
ME_TimeoutL		EQU	BASERAM+0x2A

TimeoutG		EQU	BASERAM+0x2B
TimeoutH		EQU	BASERAM+0x2C
TimeoutL		EQU	BASERAM+0x2D

;--------------------------------------------------------------------
TX1_DataBuffer		EQU	BASERAM+0x100
TX1_DataBufferEnd	EQU	BASERAM+0x1Ff
_TX1_DataBufferLength	EQU	TX1_DataBufferEnd-TX1_DataBuffer+1

RX1_DataBuffer		EQU	BASERAM+0x200
RX1_DataBufferEnd	EQU	BASERAM+0x2FF
_RX1_DataBufferLength	EQU	RX1_DataBufferEnd-RX1_DataBuffer+1

TX2_DataBuffer		EQU	BASERAM+0x100
RX2_DataBuffer		EQU	BASERAM+0x200
