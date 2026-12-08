#if PIC16F870
; 20..7F - register file
BASERAM			EQU	0x20
#endif
;--------------------------------------------------------------------

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02

DelayValueH		EQU	BASERAM+0x03
DelayValueL		EQU	BASERAM+0x04

ActLED_TimeoutG		EQU	BASERAM+0x05
ActLED_TimeoutH		EQU	BASERAM+0x06
ActLED_TimeoutL		EQU	BASERAM+0x07

ActLED_ElapsedTimeG	EQU	BASERAM+0x08
ActLED_ElapsedTimeH	EQU	BASERAM+0x09
ActLED_ElapsedTimeL	EQU	BASERAM+0x0A

OffsetH			EQU	BASERAM+0x0B
OffsetL			EQU	BASERAM+0x0C

ActLED_State		EQU	BASERAM+0x0D
ActLED_StatePrev	EQU	BASERAM+0x0E

;--------------------------------------------------------------------
;RX_Buffer		EQU	0xA0
;_RX_BufferLength	EQU	0xFF-RX_Buffer+1
;TX_Buffer		EQU	0x50
;_TX_BufferLength	EQU	0x6F-TX_Buffer+1
;--------------------------------------------------------------------

temp			EQU	BASERAM+0x13

RX_ErrorCode		EQU	BASERAM+0x14
ReceivedByte		EQU	BASERAM+0x15

Flag			EQU	BASERAM+0x16
_RX_Error		EQU	0x0
_RX_Performance		EQU	0x1
_LowToHigh		EQU	0x2
_HighToLow		EQU	0x3
_ResponseReceived	EQU	0x4
_Passed			EQU	0x5
_OK			EQU	0x6

QTX_KeepWREG		EQU	BASERAM+0x17
TX_Temp			EQU	BASERAM+0x18
RXQ_Temp		EQU	BASERAM+0x19
RX_DataPointer		EQU	BASERAM+0x1A
RX_ByteCounter		EQU	BASERAM+0x1B
TX_DataPointer		EQU	BASERAM+0x1C
TX_ByteCounter		EQU	BASERAM+0x1D

;--------------------------------------------------------------------
SensorProcessState	EQU	BASERAM+0x19
SensorProcessFlags	EQU	SensorProcessState

WREG_TEMP		EQU	BASERAM+0x1A
PCLATH_TEMP		EQU	BASERAM+0x1B
STATUS_TEMP		EQU	BASERAM+0x1C

HexValue		EQU	BASERAM+0x1D
KeepW_Send		EQU	BASERAM+0x1E
ErrorCode		EQU	BASERAM+0x1F

ModemProcessState	EQU	BASERAM+0x20
ParseAnswerOnCounter	EQU	BASERAM+0x21
ParseAnswerOffCounter	EQU	BASERAM+0x22
KeepW			EQU	BASERAM+0x23

SensorNumber		EQU	BASERAM+0x24

TimeoutG		EQU	BASERAM+0x25
TimeoutH		EQU	BASERAM+0x26
TimeoutL		EQU	BASERAM+0x27

ElapsedTimeG		EQU	BASERAM+0x28
ElapsedTimeH		EQU	BASERAM+0x29
ElapsedTimeL		EQU	BASERAM+0x2A
ParseAnswerOkCounter	EQU	BASERAM+0x2B

;--------------------------------------------------------------------
RX_DataBuffer		EQU	0xA0
RX_DataBufferEnd	EQU	0xBF
_RX_DataBufferLength	EQU	RX_DataBufferEnd-RX_DataBuffer+1	;

TX_DataBuffer		EQU	BASERAM+0x30
TX_DataBufferEnd	EQU	BASERAM+0x4F
_TX_DataBufferLength		EQU	TX_DataBufferEnd-TX_DataBuffer+1	;

;--------------------------------------------------------------------
; Sensor states (for indirect addressing)

SensorData		EQU	BASERAM+0x2C

SensorState0		EQU	SensorData+0x00
SensorFlags0		EQU	SensorState0
; SensorState - bits 0,1,2,3
; SensorFlags:

;--------------------------------------------------------------------

