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
RX_Buffer		EQU	0xA0
_RX_BufferLength	EQU	0xFF-RX_Buffer+1
TX_Buffer		EQU	0x50
_TX_BufferLength	EQU	0x6F-TX_Buffer+1
RX_ByteCounter		EQU	BASERAM+0x0F
TX_ByteCounter		EQU	BASERAM+0x10
RX_DataPointer		EQU	BASERAM+0x11
TX_DataPointer		EQU	BASERAM+0x12
;--------------------------------------------------------------------

temp			EQU	BASERAM+0x13

;--------------------------------------------------------------------
SensorProcessState	EQU	BASERAM+0x14
SensorProcessFlags	EQU	SensorProcessState

;--------------------------------------------------------------------
; Sensor states (for indirect addressing)

SensorData		EQU	0xA0

SensorState0		EQU	SensorData+0x00
SensorFlags0		EQU	SensorState0
; SensorState - bits 0,1,2,3
; SensorFlags:
_LowToHigh		EQU	0x4
_HighToLow		EQU	0x5

;--------------------------------------------------------------------

