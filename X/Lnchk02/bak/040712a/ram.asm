#if PIC18F252
BASERAM			EQU	0x00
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

;ActLED_State		EQU	BASERAM+0x0D
;ActLED_StatePrev	EQU	BASERAM+0x0E

;--------------------------------------------------------------------
;RX_Buffer		EQU	0xA0
;_RX_BufferLength	EQU	0xFF-RX_Buffer+1
;TX_Buffer		EQU	0x50
;_TX_BufferLength	EQU	0x6F-TX_Buffer+1
;--------------------------------------------------------------------

temp			EQU	BASERAM+0x0F

RX_ErrorCode		EQU	BASERAM+0x10
ReceivedByte		EQU	BASERAM+0x11

Flag			EQU	BASERAM+0x12
_RX_Error		EQU	0x0
_RX_Performance		EQU	0x1
_LowToHigh		EQU	0x2
_HighToLow		EQU	0x3
_ResponseReceived	EQU	0x4
_Passed			EQU	0x5
_OK			EQU	0x6
_ME_RX_Performance	EQU	0x7

QTX_KeepWREG		EQU	BASERAM+0x13
TX_Temp			EQU	BASERAM+0x14
RXQ_Temp		EQU	BASERAM+0x15
RX_DataPointer		EQU	BASERAM+0x16
RX_ByteCounter		EQU	BASERAM+0x17
TX_DataPointer		EQU	BASERAM+0x18
TX_ByteCounter		EQU	BASERAM+0x19

;--------------------------------------------------------------------
SensorProcessState	EQU	BASERAM+0x1A
SensorProcessFlags	EQU	SensorProcessState

WREG_TEMP		EQU	BASERAM+0x1B
PCLATH_TEMP		EQU	BASERAM+0x1C
STATUS_TEMP		EQU	BASERAM+0x1D

HexValue		EQU	BASERAM+0x1E
KeepW_Send		EQU	BASERAM+0x1F
ErrorCode		EQU	BASERAM+0x20

ModemProcessState	EQU	BASERAM+0x21
ParseAnswerOnCounter	EQU	BASERAM+0x22
ParseAnswerOffCounter	EQU	BASERAM+0x23
KeepW			EQU	BASERAM+0x24

SensorNumber		EQU	BASERAM+0x25

TimeoutG		EQU	BASERAM+0x26
TimeoutH		EQU	BASERAM+0x27
TimeoutL		EQU	BASERAM+0x28

ElapsedTimeG		EQU	BASERAM+0x29
ElapsedTimeH		EQU	BASERAM+0x2A
ElapsedTimeL		EQU	BASERAM+0x2B
ParseAnswerOkCounter	EQU	BASERAM+0x2C

Int_KeepSTATUS		EQU	BASERAM+0x30
Int_KeepWREG		EQU	BASERAM+0x31
Int_KeepBSR		EQU	BASERAM+0x32
Int_KeepPCLATU		EQU	BASERAM+0x33
Int_KeepPCLATH		EQU	BASERAM+0x34
Int_KeepFSR2H		EQU	BASERAM+0x35
Int_KeepFSR2L		EQU	BASERAM+0x36

TX_DataPointerH		EQU	BASERAM+0x37
TX_DataPointerL		EQU	BASERAM+0x38
TX_ByteCounterH		EQU	BASERAM+0x39
TX_ByteCounterL		EQU	BASERAM+0x3A
RX_DataPointerH		EQU	BASERAM+0x3B
RX_DataPointerL		EQU	BASERAM+0x3C
RX_ByteCounterH		EQU	BASERAM+0x3D
RX_ByteCounterL		EQU	BASERAM+0x3E

USER_LED_ElapsedTimeG	EQU	BASERAM+0x3F
USER_LED_ElapsedTimeH	EQU	BASERAM+0x40
USER_LED_ElapsedTimeL	EQU	BASERAM+0x41
USER_LED_TimeoutG	EQU	BASERAM+0x42
USER_LED_TimeoutH	EQU	BASERAM+0x43
USER_LED_TimeoutL	EQU	BASERAM+0x44
USER_LED_State		EQU	BASERAM+0x45
_USER_LED_Off			EQU	0x00
_USER_LED_Ready			EQU	0x01
_USER_LED_Activated		EQU	0x02
_USER_LED_Armed			EQU	0x03
_USER_LED_PreAlarm		EQU	0x04
_USER_LED_Alarm			EQU	0x05
_USER_LED_Panic			EQU	0x06
_MaxUSER_LED_State		EQU	0x07

USER_LED_StatePrev	EQU	BASERAM+0x46

;--------------------------------------------------------------------
ExpectOK_Pointer	EQU	BASERAM+0x47
KeepW_01		EQU	BASERAM+0x48

ME_ElapsedTimeG		EQU	BASERAM+0x49
ME_ElapsedTimeH		EQU	BASERAM+0x4A
ME_ElapsedTimeL		EQU	BASERAM+0x4B

ME_TimeoutG		EQU	BASERAM+0x4C
ME_TimeoutH		EQU	BASERAM+0x4D
ME_TimeoutL		EQU	BASERAM+0x4E

ME_PauseStateToKeep	EQU	BASERAM+0x4F
ExpectConnectPointer	EQU	BASERAM+0x50

PasswordBuffer		EQU	BASERAM+0x50
PasswordBufferEnd	EQU	BASERAM+0x5F
;
DialStringBuffer	EQU	BASERAM+0x60
DialStringBufferEnd	EQU	BASERAM+0x7F

ParseAnswerShCounter	EQU	BASERAM+0x80
EE_Data			EQU	BASERAM+0x81
TempChar		EQU	BASERAM+0x83
StringAddressH		EQU	BASERAM+0x84
StringAddressL		EQU	BASERAM+0x85
EE_AddressH		EQU	BASERAM+0x86
EE_AddressL		EQU	BASERAM+0x87
iEE_Address		EQU	EE_AddressL
ParameterType		EQU	BASERAM+0x88

GPN_KeepFSR2H		EQU	BASERAM+0x89
GPN_KeepFSR2L		EQU	BASERAM+0x8A
StringNumber		EQU	BASERAM+0x8B
ByteCounter		EQU	BASERAM+0x8C
Digit8			EQU	BASERAM+0x8D
StringLength		EQU	BASERAM+0x8E

DialoutRetryCounter	EQU	BASERAM+0x8F
ParameterLength		EQU	BASERAM+0x90
;--------------------------------------------------------------------
RX_DataBuffer		EQU	0x91
RX_DataBufferEnd	EQU	0xAF
_RX_DataBufferLength	EQU	RX_DataBufferEnd-RX_DataBuffer+1	;

TX_DataBuffer		EQU	BASERAM+0xB0
TX_DataBufferEnd	EQU	BASERAM+0xDF
_TX_DataBufferLength		EQU	TX_DataBufferEnd-TX_DataBuffer+1	;

;--------------------------------------------------------------------
; Sensor states (for indirect addressing)

SensorData		EQU	BASERAM+0xE0

SensorState0		EQU	SensorData+0x00
SensorFlags0		EQU	SensorState0
; SensorState - bits 0,1,2,3
; SensorFlags:

;--------------------------------------------------------------------
TerminalTextBuffer	EQU	0x100
_TerminalTextBufferLength	EQU	D'64'

