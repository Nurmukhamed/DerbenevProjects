#if PIC18F252
; 00..FF	
BASERAM				EQU	0x00
#endif

;--------------------------------------------------------------------
RAM_ChecksumH			EQU	BASERAM+0x00
RAM_ChecksumL			EQU	BASERAM+0x01

;--------------------------------------------------------------------
EE_AddressH			EQU	BASERAM+0x02
EE_AddressL			EQU	BASERAM+0x03
EE_Command			EQU	BASERAM+0x04

;--------------------------------------------------------------------
ME_ProcessState			EQU	BASERAM+0x05
ME_ProcessStatePrev		EQU	BASERAM+0x06

ME_ElapsedTimeG			EQU	BASERAM+0x07
ME_ElapsedTimeH			EQU	BASERAM+0x08
ME_ElapsedTimeL			EQU	BASERAM+0x09

ME_TimeoutG			EQU	BASERAM+0x0A
ME_TimeoutH			EQU	BASERAM+0x0B
ME_TimeoutL			EQU	BASERAM+0x0C
;--------------------------------------------------------------------
; used by rs232sw (GetByteFromTerm)
ElapsedTimeG			EQU	ME_ElapsedTimeG
ElapsedTimeH			EQU	ME_ElapsedTimeH
ElapsedTimeL			EQU	ME_ElapsedTimeL

; used by bootldr code
TimeoutG			EQU	ME_TimeoutG
TimeoutH			EQU	ME_TimeoutH
TimeoutL			EQU	ME_TimeoutL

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
_Passed				EQU	0x1
_Success			EQU	0x2
_BusyTonePause			EQU	0x3
_ME_RX_Performance		EQU	0x4
_LowOrHigh			EQU	0x5	; used by FBUS checksum calculations
_LowOrHighAck			EQU	0x6

ME_Flags			EQU	BASERAM+0x16
_RingDetected			EQU	0x0
_AnswerNeeded			EQU	0x1
_CallingPartyIdentified		EQU	0x2
_ResponseReceived		EQU	0x3
_GotAckFromME			EQU	0x4
_ME_AnswerOK			EQU	0x5
_ME_AnswerRing			EQU	0x6

BatteryLoopCounter		EQU	BASERAM+0x17

HexValue			EQU	BASERAM+0x18

ME_LED_ElapsedTimeG		EQU	BASERAM+0x19
ME_LED_ElapsedTimeH		EQU	BASERAM+0x1A
ME_LED_ElapsedTimeL		EQU	BASERAM+0x1B

ME_LED_TimeoutG			EQU	BASERAM+0x1C
ME_LED_TimeoutH			EQU	BASERAM+0x1D
ME_LED_TimeoutL			EQU	BASERAM+0x1E

USER_LED_ElapsedTimeG		EQU	BASERAM+0x1F
USER_LED_ElapsedTimeH		EQU	BASERAM+0x20
USER_LED_ElapsedTimeL		EQU	BASERAM+0x21

USER_LED_TimeoutG		EQU	BASERAM+0x22
USER_LED_TimeoutH		EQU	BASERAM+0x23
USER_LED_TimeoutL		EQU	BASERAM+0x24

;--------------------------------------------------------------------
QTX_KeepWREG			EQU	BASERAM+0x25
TX_Temp				EQU	BASERAM+0x26
RXQ_Temp			EQU	BASERAM+0x27

ByteCounter			EQU	BASERAM+0x28

;--------------------------------------------------------------------
OH_DetCounter			EQU	BASERAM+0x29

DropoutTimeH			EQU	BASERAM+0x2A
DropoutTimeL			EQU	BASERAM+0x2B
TempCount			EQU	BASERAM+0x2C
CurrentDigit			EQU	BASERAM+0x2D

;--------------------------------------------------------------------
USER_LED_State			EQU	BASERAM+0x2E
_USER_LED_Off			EQU	0x00
_USER_LED_Ready			EQU	0x01
_USER_LED_Ringing		EQU	0x02	;
_USER_LED_Talk			EQU	0x03	;
_USER_LED_Busy			EQU	0x04	;
_USER_LED_Error			EQU	0x05	;
_MaxUSER_LED_State		EQU	0x06

USER_LED_StatePrev		EQU	BASERAM+0x2F

;--------------------------------------------------------------------
KeepW_Send			EQU	BASERAM+0x30

BlockLength			EQU	BASERAM+0x31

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

ExpectAckPointer		EQU	BASERAM+0x4C

TTX_DataPointerH		EQU	BASERAM+0x4D
TTX_DataPointerL		EQU	BASERAM+0x4E
TTX_ByteCounterH		EQU	BASERAM+0x4F
TTX_ByteCounterL		EQU	BASERAM+0x50
QTTX_KeepWREG			EQU	BASERAM+0x51
TTX_Temp			EQU	BASERAM+0x52
ProcessME_OffsetH		EQU	BASERAM+0x53
ProcessME_OffsetL		EQU	BASERAM+0x54

ME_LED_State			EQU	BASERAM+0x55
CommandNumber			EQU	BASERAM+0x56
StringAddressH			EQU	BASERAM+0x57
StringAddressL			EQU	BASERAM+0x58
CommandDataLengthH		EQU	BASERAM+0x59
CommandDataLengthL		EQU	BASERAM+0x5A

FBUS_PacketNumber		EQU	BASERAM+0x5B
FBUS_ChecksumH			EQU	BASERAM+0x5C
FBUS_ChecksumL			EQU	BASERAM+0x5D

RingsCounter			EQU	BASERAM+0x5E
TraceToTerminalFlag		EQU	BASERAM+0x5F
_TRX_PortState			EQU	0x0
_TRX_PortStatePrev		EQU	0x1

Counter0x55			EQU	BASERAM+0x60
;--------------------------------------------------------------------
;ExpectAckPointer		EQU	BASERAM+0x61
AckChecksumH			EQU	BASERAM+0x62
AckChecksumL			EQU	BASERAM+0x63
KeepW_01			EQU	BASERAM+0x64

OffsetL				EQU	BASERAM+0x65

ME_StateNext			EQU	BASERAM+0x66
ME_StateBack			EQU	BASERAM+0x67

DialtoneDelayVal		EQU	BASERAM+0x68
;--------------------------------------------------------------------
DialoutNumberLength		EQU	BASERAM+0x69

BusyToneLength			EQU	BASERAM+0x6A
DialoutRetryCounter		EQU	BASERAM+0x6B

;--------------------------------------------------------------------
; for parsing FBUS packet from ME
PMR_FBUS_PacketNumber		EQU	BASERAM+0x6C
PMR_FBUS_ChecksumH		EQU	BASERAM+0x6D
PMR_FBUS_ChecksumL		EQU	BASERAM+0x6E
PMR_State			EQU	BASERAM+0x6F
PMR_CharOffset			EQU	BASERAM+0x70
PMR_TempChar			EQU	BASERAM+0x71
PRM_Offset			EQU	BASERAM+0x72
PMR_DataLength			EQU	BASERAM+0x73
PMR_CmdType			EQU	BASERAM+0x74

BlockSize			EQU	BASERAM+0x75	; temp
PMR_Offset			EQU	BASERAM+0x76	; temp
PMR_FBUS_ChecksumH_C		EQU	BASERAM+0x77
PMR_FBUS_ChecksumL_C		EQU	BASERAM+0x78
PMR_Flag			EQU	BASERAM+0x79
_FirstEntry			EQU	0x0
_PaddingBytePresent		EQU	0x1
;_LowOrHigh			EQU	0x5
;--------------------------------------------------------------------
; used by SendCommandToME
PacketLength			EQU	BASERAM+0x7A
PacketLengthPosition		EQU	BASERAM+0x7B

;--------------------------------------------------------------------
CommandCode			EQU	BASERAM+0x7C

DataByte01			EQU	BASERAM+0x7D
DataByte02			EQU	BASERAM+0x7E
DataByte03			EQU	BASERAM+0x7F
DataByte04			EQU	BASERAM+0x80

;--------------------------------------------------------------------
ME_KeyboardData			EQU	BASERAM+0x81
ME_KeyboardCounter		EQU	BASERAM+0x82
ME_KeyboardData01		EQU	BASERAM+0x83
ME_KeyboardDelayValue		EQU	BASERAM+0x84

;--------------------------------------------------------------------
; used by Interrupt Handle
Int_KeepFSR2H			EQU	0x103
Int_KeepFSR2L			EQU	0x104
Int_KeepSTATUS			EQU	0x105
Int_KeepWREG			EQU	0x106
Int_KeepBSR			EQU	0x107
Int_KeepPCLATH			EQU	0x108
Int_KeepPCLATU			EQU	0x109


;--------------------------------------------------------------------
DialoutNumberBuffer		EQU	0x110
_DialoutNumberBufferLength	EQU	D'15'

;--------------------------------------------------------------------
VersionString			EQU	0x120
_VersionStringLength		EQU	0x3F

;--------------------------------------------------------------------
ME_Data				EQU	0x160
_ME_DataLength			EQU	0x200-0x160

;--------------------------------------------------------------------
TTX_DataBuffer			EQU	0x200	; any page, also used by bootloader
;TTX_DataBufferEnd		EQU	0x27F
TTX_DataBufferEnd		EQU	0x27F	; for NotifyTimeTableTemp
_TTX_DataBufferLength		EQU	TTX_DataBufferEnd-TTX_DataBuffer+1	;

TX_DataBuffer			EQU	0x280	; 
TX_DataBufferEnd		EQU	0x480	; adjust this if needed
_TX_DataBufferLength		EQU	TX_DataBufferEnd-TX_DataBuffer+1	; D'304'

RX_DataBuffer			EQU	0x480
RX_DataBufferEnd		EQU	0x5FF
_RX_DataBufferLength		EQU	RX_DataBufferEnd-RX_DataBuffer+1	;

