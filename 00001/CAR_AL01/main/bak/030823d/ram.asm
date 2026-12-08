#if PIC18F252
; 00..FF	
BASERAM				EQU	0x00
#endif

ElapsedTimeG			EQU	BASERAM+0x06
ElapsedTimeH			EQU	BASERAM+0x07
ElapsedTimeL			EQU	BASERAM+0x08

TimeoutG			EQU	BASERAM+0x09
TimeoutH			EQU	BASERAM+0x0A
TimeoutL			EQU	BASERAM+0x0B

; used by rs232sw.asm
TempChar			EQU	BASERAM+0x0C
RX_TempChar			EQU	BASERAM+0x0D
temp				EQU	BASERAM+0x0E
;TimeoutG			EQU	BASERAM+0x0F
;TimeoutH			EQU	BASERAM+0x10
;TimeoutL			EQU	BASERAM+0x11

DelayValueL			EQU	BASERAM+0x12
DelayValueH			EQU	BASERAM+0x13

RX_ErrorCode			EQU	BASERAM+0x14
RX_TimeoutCounterG		EQU	BASERAM+0x15
RX_TimeoutCounterH		EQU	BASERAM+0x16
RX_TimeoutCounterL		EQU	BASERAM+0x17

TestByte			EQU	BASERAM+0x18
; used by RingDetect
RingDetectStatus		EQU	BASERAM+0x19
RingsCounter			EQU	BASERAM+0x1A
RingDataTemp			EQU	BASERAM+0x1B

; used by ME_BatteryCheck
PrevRX_ByteCounterH		EQU	BASERAM+0x1C
PrevRX_ByteCounterL		EQU	BASERAM+0x1D

ReceivedByte			EQU	BASERAM+0x1E
ErrorCode			EQU	BASERAM+0x1F

Flag				EQU	BASERAM+0x20
_RX_Error			EQU	0x0
_DisplayCallingPartyNumber	EQU	0x1
_Success			EQU	0x2
_ArmDisarmButtonEntry		EQU	0x3
_ME_RX_Performance		EQU	0x4
; used in AT command communications
_ME_AnswerOK			EQU	0x5
_ME_AnswerRing			EQU	0x6
_InputVoltageMeasured		EQU	0x7

ME_Flags			EQU	BASERAM+0x21
_RingDetected			EQU	0x0
_AnswerNeeded			EQU	0x1
_CallingPartyIdentified		EQU	0x2
_ResponseReceived		EQU	0x3
_Passed				EQU	0x4
_LowOrHigh			EQU	0x5
_Exit				EQU	0x6	; used by PDU_Decode

RAM_ChecksumH			EQU	BASERAM+0x22
RAM_ChecksumL			EQU	BASERAM+0x23

; used by SendCommandToME
CommandNumber			EQU	BASERAM+0x24
StringAddressH			EQU	BASERAM+0x25
StringAddressL			EQU	BASERAM+0x26

HexValue			EQU	BASERAM+0x27

ME_LED_ElapsedTimeG		EQU	BASERAM+0x28
ME_LED_ElapsedTimeH		EQU	BASERAM+0x29
ME_LED_ElapsedTimeL		EQU	BASERAM+0x2A

ME_LED_TimeoutG			EQU	BASERAM+0x2B
ME_LED_TimeoutH			EQU	BASERAM+0x2C
ME_LED_TimeoutL			EQU	BASERAM+0x2D

USER_LED_ElapsedTimeG		EQU	BASERAM+0x2E
USER_LED_ElapsedTimeH		EQU	BASERAM+0x2F
USER_LED_ElapsedTimeL		EQU	BASERAM+0x30

USER_LED_TimeoutG		EQU	BASERAM+0x31
USER_LED_TimeoutH		EQU	BASERAM+0x32
USER_LED_TimeoutL		EQU	BASERAM+0x33

; used by RingDetect
RingLED_CounterG		EQU	BASERAM+0x34
RingLED_CounterH		EQU	BASERAM+0x35
RingLED_CounterL		EQU	BASERAM+0x36
RingLED_FlashCounterH		EQU	BASERAM+0x37
RingLED_FlashCounterL		EQU	BASERAM+0x38

;--------------------------------------------------------------------
ME_ProcessState			EQU	BASERAM+0x39
ME_ProcessStatePrev		EQU	BASERAM+0x3A

ME_ElapsedTimeG			EQU	BASERAM+0x3B
ME_ElapsedTimeH			EQU	BASERAM+0x3C
ME_ElapsedTimeL			EQU	BASERAM+0x3D

ME_TimeoutG			EQU	BASERAM+0x3E
ME_TimeoutH			EQU	BASERAM+0x3F
ME_TimeoutL			EQU	BASERAM+0x40
;--------------------------------------------------------------------
ME_LED_State			EQU	BASERAM+0x41
_NoME_Response			EQU	0x00
_WaitingPIN			EQU	0x00	; _NoME_Response
_UnuseableME			EQU	0x01
_UnsupportedME			EQU	0x02
_WaitingNetwork			EQU	0x03
_ConnectedToNetwork		EQU	0x04
_Ring				EQU	0x05
_MaxME_LED_State		EQU	0x06
ME_LED_StatePrev		EQU	BASERAM+0x42

Offset				EQU	BASERAM+0x43
;
TTX_DataPointerH		EQU	BASERAM+0x44
TTX_DataPointerL		EQU	BASERAM+0x45
TTX_ByteCounterH		EQU	BASERAM+0x46
TTX_ByteCounterL		EQU	BASERAM+0x47

;--------------------------------------------------------------------
USER_ElapsedTimeG		EQU	BASERAM+0x48
USER_ElapsedTimeH		EQU	BASERAM+0x49
USER_ElapsedTimeL		EQU	BASERAM+0x4A

USER_TimeoutG			EQU	BASERAM+0x4B
USER_TimeoutH			EQU	BASERAM+0x4C
USER_TimeoutL			EQU	BASERAM+0x4D

;--------------------------------------------------------------------
ADC_CounterH			EQU	BASERAM+0x4E
ADC_CounterL			EQU	BASERAM+0x4F

InputVoltageI			EQU	BASERAM+0x50
InputVoltageD			EQU	BASERAM+0x51

ADC_DataH			EQU	BASERAM+0x52
ADC_DataL			EQU	BASERAM+0x53

;--------------------------------------------------------------------
AlarmFlags			EQU	BASERAM+0x54
_EnableSMS			EQU	0x0
_EnableCalls			EQU	0x1
_StatusSMS_SentOK			EQU	0x2

;--------------------------------------------------------------------
CallLengthH			EQU	BASERAM+0x55
CallLengthL			EQU	BASERAM+0x56

;--------------------------------------------------------------------
; used by ser_hw02.asm
KeepFSR2H			EQU	BASERAM+0x57
KeepFSR2L			EQU	BASERAM+0x58

TX_DataPointerH			EQU	BASERAM+0x59
TX_DataPointerL			EQU	BASERAM+0x5A
TX_ByteCounterH			EQU	BASERAM+0x5B
TX_ByteCounterL			EQU	BASERAM+0x5C

RX_DataPointerH			EQU	BASERAM+0x5D
RX_DataPointerL			EQU	BASERAM+0x5E
RX_ByteCounterH			EQU	BASERAM+0x5F
RX_ByteCounterL			EQU	BASERAM+0x60

KeepW_Send			EQU	BASERAM+0x61

; used by GetNumberOfCallingParty
GNCP_CharOffset			EQU	BASERAM+0x62
GNCP_Temp			EQU	BASERAM+0x63
GNCP_NumberLength		EQU	BASERAM+0x64
GNCP_ProcessState		EQU	BASERAM+0x65

; used by PrintCallingPartyNumber and SendSMS_UserData
ByteCounter			EQU	BASERAM+0x66

; used by ME_VErifyAnswer
StringNumber			EQU	BASERAM+0x67
CharOffset			EQU	BASERAM+0x68
ME_TempChar			EQU	BASERAM+0x69
StringLength			EQU	BASERAM+0x6A

; used by ParseNetworkReg
CurrentLAC			EQU	BASERAM+0x6C	; word
CurrentCID			EQU	BASERAM+0x6E	; word
; used by ParseNetworkReg
PNR_CharOffset			EQU	BASERAM+0x70
PNR_State			EQU	BASERAM+0x71
_PNR_ParsePrefix		EQU	0x00
_PNR_ParseFirstParam		EQU	0x01
_PNR_ParseNetRegStatus		EQU	0x02
_PNR_ParseLAC			EQU	0x03
_PNR_ParseCID			EQU	0x04
_PNR_ParseFinishedErr		EQU	0x05
_PNR_ParseFinished		EQU	0x06
_PNR_ParseFinishedAll		EQU	0x07
PNR_TempChar			EQU	BASERAM+0x72
FirstParam			EQU	BASERAM+0x73
NetRegStatus			EQU	BASERAM+0x74
QuoteCount			EQU	BASERAM+0x75	; not used for now
; used by ParseParamDecimal8
Digit8				EQU	BASERAM+0x76
; used by ParseParamHex16
Hex16L				EQU	BASERAM+0x77
Hex16H				EQU	BASERAM+0x78
CID_ValidityCounterH		EQU	BASERAM+0x79
CID_ValidityCounterL		EQU	BASERAM+0x7A
;--------------------------------------------------------------------
LastValidLAC			EQU	BASERAM+0x7B ; word
LastValidCID			EQU	BASERAM+0x7D ; word
;--------------------------------------------------------------------
; used by ParseSMS
SMS_TempChar			EQU	BASERAM+0x7E
SMS_LengthOfSMSC_Info		EQU	BASERAM+0x7F
SMS_ServCenterNumber		EQU	BASERAM+0x80	; char buffer
_SMS_ServCenterNumberLength	EQU	D'16'
SMS_SenderNumberLength		EQU	BASERAM+0x90
SMS_TypeOfAddressOfSenderNumber	EQU	BASERAM+0x91

;SMS_SenderNumber		EQU	BASERAM+0x92
;_SMS_SenderNumberLength		EQU	D'16'
;CallingPartyNumberBuffer	EQU	BASERAM+0xA2
;_CallingPartyNumberBufferLength	EQU	D'16'
; TP-PID. Protocol identifier.

;--------------------------------------------------------------------
V_Batt_In_ADC_H			EQU	BASERAM+0x92
V_Batt_In_ADC_L			EQU	BASERAM+0x93

V_Batt_ADC_H			EQU	BASERAM+0x94
V_Batt_ADC_L			EQU	BASERAM+0x95

V_SourceADC_H			EQU	BASERAM+0x96
V_SourceADC_L			EQU	BASERAM+0x97

ADC_SampleCounter		EQU	BASERAM+0x98

BATTERY_ProcessState		EQU	BASERAM+0x99

BATTERY_ElapsedTimeG		EQU	BASERAM+0x9A
BATTERY_ElapsedTimeH		EQU	BASERAM+0x9B
BATTERY_ElapsedTimeL		EQU	BASERAM+0x9C

BATTERY_TimeoutG		EQU	BASERAM+0x9D
BATTERY_TimeoutH		EQU	BASERAM+0x9E
BATTERY_TimeoutL		EQU	BASERAM+0x9F

SumV_Batt_In_ADC_G		EQU	BASERAM+0xA0
SumV_Batt_In_ADC_H		EQU	BASERAM+0xA1
SumV_Batt_In_ADC_L		EQU	BASERAM+0xA2

SumV_Batt_ADC_G			EQU	BASERAM+0xA3
SumV_Batt_ADC_H			EQU	BASERAM+0xA4
SumV_Batt_ADC_L			EQU	BASERAM+0xA5

SumV_SourceADC_G		EQU	BASERAM+0xA6
SumV_SourceADC_H		EQU	BASERAM+0xA7
SumV_SourceADC_L		EQU	BASERAM+0xA8

BATTERY_LED_ElapsedTimeG	EQU	BASERAM+0xA9
BATTERY_LED_ElapsedTimeH	EQU	BASERAM+0xAA
BATTERY_LED_ElapsedTimeL	EQU	BASERAM+0xAB

BATTERY_LED_TimeoutG		EQU	BASERAM+0xAC
BATTERY_LED_TimeoutH		EQU	BASERAM+0xAD
BATTERY_LED_TimeoutL		EQU	BASERAM+0xAE

BATTERY_LED_State		EQU	BASERAM+0xAF
BATTERY_LED_StatePrev		EQU	BASERAM+0xB0

; >>>>>>>>>>>>>> FREE SPACE <<<<<<<<<<

;--------------------------------------------------------------------
SMS_TP_PID			EQU	BASERAM+0xB2
; TP-DCS. Data coding scheme
SMS_TP_DCS			EQU	BASERAM+0xB3
; Time stamp
;SMS_TP_SCTS			EQU	BASERAM+0xB4 ; 7 bytes
SMS_TP_SCTS_YY			EQU	BASERAM+0xB4	; year
SMS_TP_SCTS_MM			EQU	BASERAM+0xB5	; month
SMS_TP_SCTS_DD			EQU	BASERAM+0xB6	; day
SMS_TP_SCTS_HH			EQU	BASERAM+0xB7	; hours
SMS_TP_SCTS_MIN			EQU	BASERAM+0xB8	; minutes
SMS_TP_SCTS_SS			EQU	BASERAM+0xB9	; seconds
SMS_TP_SCTS_TZ			EQU	BASERAM+0xBA	; timezone

; TP-UDL. User data length, length of message
SMS_TP_UDL			EQU	BASERAM+0xBB

SMS_ParseState			EQU	BASERAM+0xBC
; also used by ParseSMS
;--------------------------------------------------------------------
SMS_CharOffset			EQU	BASERAM+0xBD

SMS_Index			EQU	BASERAM+0xBE
SMS_Stat			EQU	BASERAM+0xBF
SMS_Alpha			EQU	BASERAM+0xC0
SMS_Length			EQU	BASERAM+0xC1
;--------------------------------------------------------------------
; used by ParseSMS_Storage
SMSS_TempChar			EQU	SMS_TempChar
SMSS_ParseState			EQU	SMS_ParseState
SMSS_CharOffset			EQU	SMS_CharOffset
SMSS_StringLength		EQU	SMS_Length
SMSS_String			EQU	BASERAM+0xC2	; 2 bytes

SMSS_Mem1_Used			EQU	BASERAM+0xC4
SMSS_Mem1_Total			EQU	BASERAM+0xC5
SMSS_Mem2_Used			EQU	BASERAM+0xC6
SMSS_Mem2_Total			EQU	BASERAM+0xC7
SMSS_Mem3_Used			EQU	BASERAM+0xC8
SMSS_Mem3_Total			EQU	BASERAM+0xC9

;--------------------------------------------------------------------
USER_LED_State			EQU	BASERAM+0xCA
_USER_LED_Off			EQU	0x00
_USER_LED_Ready			EQU	0x01
_USER_LED_Activated		EQU	0x02
_USER_LED_Armed			EQU	0x03
_USER_LED_PreAlarm		EQU	0x04
_USER_LED_Alarm			EQU	0x05
_USER_LED_Panic			EQU	0x06
_MaxUSER_LED_State		EQU	0x07
USER_LED_StatePrev		EQU	BASERAM+0xCB

;--------------------------------------------------------------------
USER_ProcessState		EQU	BASERAM+0xCC
;--------------------------------------------------------------------
SMS_ReadIndex			EQU	BASERAM+0xCD
SMS_StateBuffer			EQU	BASERAM+0xD0
_SMS_StateBufferLength		EQU	D'10'
; states:
_SMS_Unknown			EQU	0xFF
_SMS_Empty			EQU	0x00
_SMS_Read			EQU	0x01
_SMS_Deleted			EQU	0x02

;--------------------------------------------------------------------
; used by ParseReadSMS_Response
SMSR_TempChar			EQU	SMS_TempChar
SMSR_ParseState			EQU	SMS_ParseState
SMSR_CharOffset			EQU	SMS_CharOffset
SMSR_TempLength			EQU	BASERAM+0xDB
SMSR_SC_NumLength		EQU	BASERAM+0xDC

;--------------------------------------------------------------------
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0xDD	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0xDE	;
ButtonCounterL			EQU	BASERAM+0xDF	;

ButtonMask			EQU	BASERAM+0xE0

; define your button(s)
ArmDisarmButtonStage		EQU	BASERAM+0xE1
ArmDisarmButtonFlags		EQU	ArmDisarmButtonStage
ArmDisarmButtonCounterH		EQU	BASERAM+0xE2
ArmDisarmButtonCounterL		EQU	BASERAM+0xE3
;--------------------------------------------------------------------
TraceToTerminalFlag		EQU	BASERAM+0xE4
_TraceME_Commands		EQU	0x0
_TraceME_Responses		EQU	0x1
_TraceME_ProcessChange		EQU	0x2

;--------------------------------------------------------------------
PDU_DataBufferPointerH		EQU	BASERAM+0xE5
PDU_DataBufferPointerL		EQU	BASERAM+0xE6

PDU_Offset			EQU	BASERAM+0xE7
;--------------------------------------------------------------------
; for encoding/decoding user data
PDU_BinaryDataBlock		EQU	BASERAM+0xE8
_PDU_BinaryDataBlockLength	EQU	D'7'
PDU_CharDataBlock		EQU	BASERAM+0xEF
_PDU_CharDataBlockLength	EQU	D'8'
; length of SMS user encoded data
SMS_UserDataLength		EQU	BASERAM+0xF7

PDU_DecKeepFSR2H		EQU	BASERAM+0xF8
PDU_DecKeepFSR2L		EQU	BASERAM+0xF9
PDU_DecUDL_Counter		EQU	BASERAM+0xFA
;--------------------------------------------------------------------
NumberOfAttemptsToCall		EQU	BASERAM+0xFB
NumberOfAttemptsToSendSMS	EQU	BASERAM+0xFC
;--------------------------------------------------------------------
; used by Bin2BCD
bcd1				EQU	BASERAM+0xFD
bcd2				EQU	BASERAM+0xFE
bcd3				EQU	BASERAM+0xFF
BinH				EQU	SMS_Index	; reuse
BinL				EQU	SMS_Stat	; reuse
;--------------------------------------------------------------------

; received message data
SMS_MessageData			EQU	BASERAM+0x100
_SMS_MessageDataLength		EQU	D'160'+1	;

TTX_DataBuffer			EQU	SMS_MessageData+_SMS_MessageDataLength
_TTX_DataBufferLength		EQU	0x280-TTX_DataBuffer

TX_DataBuffer			EQU	0x280	; 
_TX_DataBufferLength		EQU	D'128'

RX_DataBuffer			EQU	0x300	; 
_RX_DataBufferLength		EQU	D'256'+D'128'	; D'256'*3

PDU_BinaryDataBuffer		EQU	0x500
_PDU_BinaryDataBufferLength	EQU	D'256'

;--------------------------------------------------------------------
SMS_SenderNumber		EQU	0x480
_SMS_SenderNumberLength		EQU	D'16'
CallingPartyNumberBuffer	EQU	0x490
_CallingPartyNumberBufferLength	EQU	D'16'

