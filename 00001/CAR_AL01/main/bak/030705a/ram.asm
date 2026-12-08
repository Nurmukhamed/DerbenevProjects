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
_FlashLEDonRing		EQU	0x1

ME_Flags		EQU	BASERAM+0x21
_RingDetected		EQU	0x0
_AnswerNeeded		EQU	0x1

RAM_ChecksumH		EQU	BASERAM+0x22
RAM_ChecksumL		EQU	BASERAM+0x23

; used by SendCommandToME
CommandNumber		EQU	BASERAM+0x24
StringAddressH		EQU	BASERAM+0x25
StringAddressL		EQU	BASERAM+0x26

HexValue		EQU	BASERAM+0x27

LED_ElapsedTimeG	EQU	BASERAM+0x28
LED_ElapsedTimeH	EQU	BASERAM+0x29
LED_ElapsedTimeL	EQU	BASERAM+0x2A

LED_TimeoutG		EQU	BASERAM+0x2B
LED_TimeoutH		EQU	BASERAM+0x2C
LED_TimeoutL		EQU	BASERAM+0x2D

; used by RingDetect
RingLED_CounterG	EQU	BASERAM+0x2E
RingLED_CounterH	EQU	BASERAM+0x2F
RingLED_CounterL	EQU	BASERAM+0x30
RingLED_FlashCounterH	EQU	BASERAM+0x31
RingLED_FlashCounterL	EQU	BASERAM+0x32

ME_ProcessState		EQU	BASERAM+0x33

ME_ElapsedTimeG		EQU	BASERAM+0x34
ME_ElapsedTimeH		EQU	BASERAM+0x35
ME_ElapsedTimeL		EQU	BASERAM+0x36

ME_TimeoutG		EQU	BASERAM+0x37
ME_TimeoutH		EQU	BASERAM+0x38
ME_TimeoutL		EQU	BASERAM+0x39

Offset			EQU	BASERAM+0x3A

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

