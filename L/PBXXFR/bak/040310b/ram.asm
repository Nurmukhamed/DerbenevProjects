#if PIC16F877
; 00..FF	
BASERAM				EQU	0x20
#endif

;--------------------------------------------------------------------
RAM_ChecksumH			EQU	BASERAM+0x00
RAM_ChecksumL			EQU	BASERAM+0x01

;--------------------------------------------------------------------
RAMportA			EQU	BASERAM+0x02
RAMportB			EQU	BASERAM+0x03
RAMportC			EQU	BASERAM+0x04
;--------------------------------------------------------------------
MainProcessState		EQU	BASERAM+0x05
MainProcessStatePrev		EQU	BASERAM+0x06

;--------------------------------------------------------------------
DataSetAddrH			EQU	BASERAM+0x07
DataSetAddrL			EQU	BASERAM+0x08
DataSetLength			EQU	BASERAM+0x09
ByteCounter			EQU	BASERAM+0x0A

Offset				EQU	BASERAM+0x0B
;--------------------------------------------------------------------
; used by rs232sw.asm
TempChar			EQU	BASERAM+0x0D
; used by bootldr, rs232sw
RX_TempChar			EQU	BASERAM+0x0E
temp				EQU	BASERAM+0x0F

DelayValueL			EQU	BASERAM+0x10
DelayValueH			EQU	BASERAM+0x11

RX_ErrorCode			EQU	BASERAM+0x12

ReceivedByte			EQU	BASERAM+0x13
ErrorCode			EQU	BASERAM+0x14

Flag				EQU	BASERAM+0x15	; should be in page 0
_RX_Error			EQU	0x0
_DisplayCallingPartyNumber	EQU	0x1
_Success			EQU	0x2
_ArmDisarmButtonEntry		EQU	0x3
_ME_RX_Performance		EQU	0x4
; used in AT command communications
_ME_AnswerOK			EQU	0x5
_ME_AnswerRing			EQU	0x6
_DS1820_TemperatureValid	EQU	0x7

ME_Flags			EQU	BASERAM+0x16
_RingDetected			EQU	0x0
_AnswerNeeded			EQU	0x1
_CallingPartyIdentified		EQU	0x2
_ResponseReceived		EQU	0x3
_Passed				EQU	0x4
_LowOrHigh			EQU	0x5
_Exit				EQU	0x6	; used by 
_DoNotSendSMS			EQU	0x7	; for testing

HexValue			EQU	BASERAM+0x17

ActLED_ElapsedTimeG		EQU	BASERAM+0x18
ActLED_ElapsedTimeH		EQU	BASERAM+0x19
ActLED_ElapsedTimeL		EQU	BASERAM+0x1A

ActLED_TimeoutG			EQU	BASERAM+0x1B
ActLED_TimeoutH			EQU	BASERAM+0x1C
ActLED_TimeoutL			EQU	BASERAM+0x1D

;--------------------------------------------------------------------
ActLED_State			EQU	BASERAM+0x29
;_ActLED_Off			EQU	0x00
;_ActLED_Ringing			EQU	0x01
;_ActLED_GreetingMessage		EQU	0x02
;_ActLED_Error			EQU	0x03
;_MaxActLED_State		EQU	0x04

ActLED_StatePrev		EQU	BASERAM+0x2A

; variables used for calculating branch address
OffsetL				EQU	BASERAM+0x2B	; 
OffsetH				EQU	BASERAM+0x2C	; 
;
;TTX_DataPointerH		EQU	BASERAM+0x2D
;TTX_DataPointerL		EQU	BASERAM+0x2E
;TTX_ByteCounterH		EQU	BASERAM+0x2F
;TTX_ByteCounterL		EQU	BASERAM+0x30

;--------------------------------------------------------------------
ADC_CounterH			EQU	BASERAM+0x3B
ADC_CounterL			EQU	BASERAM+0x3C

LineVoltageI			EQU	BASERAM+0x3D
LineVoltageD			EQU	BASERAM+0x3E

ADC_DataH			EQU	BASERAM+0x3F
ADC_DataL			EQU	BASERAM+0x40

;--------------------------------------------------------------------
; used by ser_hw02.asm
KeepFSR2H			EQU	BASERAM+0x42
KeepFSR2L			EQU	BASERAM+0x43

TX_DataPointerH			EQU	BASERAM+0x44
TX_DataPointerL			EQU	BASERAM+0x45
TX_ByteCounterH			EQU	BASERAM+0x46
TX_ByteCounterL			EQU	BASERAM+0x47

RX_DataPointerH			EQU	BASERAM+0x48
RX_DataPointerL			EQU	BASERAM+0x49
RX_ByteCounterH			EQU	BASERAM+0x4A
RX_ByteCounterL			EQU	BASERAM+0x4B

;--------------------------------------------------------------------
; used by Bin2BCD
bcd1				EQU	BASERAM+0x8C
bcd2				EQU	BASERAM+0x8D
bcd3				EQU	BASERAM+0x8E
BinH				EQU	BASERAM+0x8F	;
BinL				EQU	BASERAM+0x90	;
;--------------------------------------------------------------------

;--------------------------------------------------------------------
; used by RingDetect
RingDetectStatus		EQU	BASERAM+0x96
RingsCounter			EQU	BASERAM+0x97
RingDataTemp			EQU	BASERAM+0x98

;--------------------------------------------------------------------
CallLengthH			EQU	BASERAM+0x99
CallLengthL			EQU	BASERAM+0x9A

;--------------------------------------------------------------------
NumberOfAttemptsToCall		EQU	BASERAM+0x9B	;

;--------------------------------------------------------------------
TX_QueueTemp			EQU	BASERAM+0xF2	; temp
TTX_QueueTemp			EQU	BASERAM+0xF3	; temp

;--------------------------------------------------------------------
; used by PutByteToRX_Queue
;RXQ_Temp			EQU	BASERAM+0xF4

;--------------------------------------------------------------------
;EE_Data				EQU	BASERAM+0xF5
;iEE_Address			EQU	BASERAM+0xF6
;iEE_Data			EQU	BASERAM+0xF7

;--------------------------------------------------------------------
TTX_DataBuffer			EQU	0x200	; any page
TTX_DataBufferEnd		EQU	0x27F
_TTX_DataBufferLength		EQU	TTX_DataBufferEnd-TTX_DataBuffer+1	;

TX_DataBuffer			EQU	0x280	; 
TX_DataBufferEnd		EQU	0x3AF	; adjust this if needed
_TX_DataBufferLength		EQU	TX_DataBufferEnd-TX_DataBuffer+1	; D'304'

RX_DataBuffer			EQU	TX_DataBufferEnd+1
RX_DataBufferEnd		EQU	0x4CF
_RX_DataBufferLength		EQU	RX_DataBufferEnd-RX_DataBuffer+1	;

;--------------------------------------------------------------------
TerminalTextBuffer		EQU	0x500
_TerminalTextBufferLength	EQU	D'64'


