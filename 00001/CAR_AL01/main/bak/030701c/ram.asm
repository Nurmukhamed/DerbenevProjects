#if PIC18F252
; 00..7F	
BASERAM			EQU	0x00
#endif
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02
RAMportAtemp		EQU	BASERAM+0x03
RAMportBtemp		EQU	BASERAM+0x04
RAMportCtemp		EQU	BASERAM+0x05

ElapsedTimeG		EQU	BASERAM+0x06
ElapsedTimeH		EQU	BASERAM+0x07
ElapsedTimeL		EQU	BASERAM+0x08

TimeoutG		EQU	BASERAM+0x09
TimeoutH		EQU	BASERAM+0x0A
TimeoutL		EQU	BASERAM+0x0B

; used by rs232sw.asm
TempChar		EQU	BASERAM+0x0C
RX_TempChar		EQU	BASERAM+0x0D
temp			EQU	BASERAM+0x0E
;TimeoutG		EQU	BASERAM+0x0F
;TimeoutH		EQU	BASERAM+0x10
;TimeoutL		EQU	BASERAM+0x11

DelayValueL		EQU	BASERAM+0x12
DelayValueH		EQU	BASERAM+0x13

RX_ErrorCode		EQU	BASERAM+0x14
RX_TimeoutCounterG	EQU	BASERAM+0x15
RX_TimeoutCounterH	EQU	BASERAM+0x16
RX_TimeoutCounterL	EQU	BASERAM+0x17

TestByte		EQU	BASERAM+0x18
; used by RingDetect
RingDetectStatus	EQU	BASERAM+0x19
RingsCounter		EQU	BASERAM+0x1A
RingDataTemp		EQU	BASERAM+0x1B

; used by ME_BatteryCheck
PrevRX_ByteCounterH	EQU	BASERAM+0x1C
PrevRX_ByteCounterL	EQU	BASERAM+0x1D

ReceivedByte		EQU	BASERAM+0x1E
ErrorCode		EQU	BASERAM+0x1F

Flag			EQU	BASERAM+0x20
_RX_Error		EQU	0x0

RAM_ChecksumH		EQU	BASERAM+0x21
RAM_ChecksumL		EQU	BASERAM+0x22

; used by ser_hw02.asm
KeepFSR2H		EQU	BASERAM+0x57
KeepFSR2L		EQU	BASERAM+0x58

TX_DataPointerH		EQU	BASERAM+0x59
TX_DataPointerL		EQU	BASERAM+0x5A
TX_ByteCounterH		EQU	BASERAM+0x5B
TX_ByteCounterL		EQU	BASERAM+0x5C

RX_DataPointerH		EQU	BASERAM+0x5D
RX_DataPointerL		EQU	BASERAM+0x5E
RX_ByteCounterH		EQU	BASERAM+0x5F
RX_ByteCounterL		EQU	BASERAM+0x60

KeepW_Send		EQU	BASERAM+0x61

TX_DataBuffer		EQU	0x200	; 
_TX_DataBufferLength	EQU	D'256'

RX_DataBuffer		EQU	0x300	; 
_RX_DataBufferLength	EQU	D'256'+D'16'	;D'256'*3

