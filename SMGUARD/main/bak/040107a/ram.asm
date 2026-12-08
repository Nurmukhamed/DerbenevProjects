#if PIC18F252
; 00..FF	
BASERAM				EQU	0x00
#endif

RAM_ChecksumH			EQU	BASERAM+0x00
RAM_ChecksumL			EQU	BASERAM+0x01

ElapsedTimeG			EQU	BASERAM+0x02
ElapsedTimeH			EQU	BASERAM+0x03
ElapsedTimeL			EQU	BASERAM+0x04

TimeoutG			EQU	BASERAM+0x05
TimeoutH			EQU	BASERAM+0x06
TimeoutL			EQU	BASERAM+0x07

; used by rs232sw.asm
TempChar			EQU	BASERAM+0x08
RX_TempChar			EQU	TempChar
temp				EQU	BASERAM+0x09

BatteryVoltageI_Prev		EQU	BASERAM+0x0A
BatteryVoltageD_Prev		EQU	BASERAM+0x0B
BatteryVoltageCheckInterval	EQU	BASERAM+0x0C
;TimeoutG			EQU	BASERAM+0x0A
;TimeoutH			EQU	BASERAM+0x0B
;TimeoutL			EQU	BASERAM+0x0C

DelayValueL			EQU	BASERAM+0x0D
DelayValueH			EQU	BASERAM+0x0E

RX_ErrorCode			EQU	BASERAM+0x0F
RX_TimeoutCounterG		EQU	BASERAM+0x10
RX_TimeoutCounterH		EQU	BASERAM+0x11
RX_TimeoutCounterL		EQU	BASERAM+0x12

; used by Battery Charger
TemperatureIntervalCounter	EQU	BASERAM+0x13

; used by RingDetect
RingDetectStatus		EQU	BASERAM+0x14
RingsCounter			EQU	BASERAM+0x15
RingDataTemp			EQU	BASERAM+0x16

ReceivedByte			EQU	BASERAM+0x17
ErrorCode			EQU	BASERAM+0x18

Flag				EQU	BASERAM+0x19
_RX_Error			EQU	0x0
_DisplayCallingPartyNumber	EQU	0x1
_Success			EQU	0x2
_ArmDisarmButtonEntry		EQU	0x3
_ME_RX_Performance		EQU	0x4
; used in AT command communications
_ME_AnswerOK			EQU	0x5
_ME_AnswerRing			EQU	0x6
_DS1820_TemperatureValid	EQU	0x7

ME_Flags			EQU	BASERAM+0x1A
_RingDetected			EQU	0x0
_AnswerNeeded			EQU	0x1
_CallingPartyIdentified		EQU	0x2
_ResponseReceived		EQU	0x3
_Passed				EQU	0x4
_LowOrHigh			EQU	0x5
_Exit				EQU	0x6	; used by PDU_Decode
_DoNotSendSMS			EQU	0x7	; for testing

; used by SendCommandToME
CommandNumber			EQU	BASERAM+0x1B
StringAddressH			EQU	BASERAM+0x1C
StringAddressL			EQU	BASERAM+0x1D

HexValue			EQU	BASERAM+0x1E

ME_LED_ElapsedTimeG		EQU	BASERAM+0x1F
ME_LED_ElapsedTimeH		EQU	BASERAM+0x20
ME_LED_ElapsedTimeL		EQU	BASERAM+0x21

ME_LED_TimeoutG			EQU	BASERAM+0x22
ME_LED_TimeoutH			EQU	BASERAM+0x23
ME_LED_TimeoutL			EQU	BASERAM+0x24

USER_LED_ElapsedTimeG		EQU	BASERAM+0x25
USER_LED_ElapsedTimeH		EQU	BASERAM+0x26
USER_LED_ElapsedTimeL		EQU	BASERAM+0x27

USER_LED_TimeoutG		EQU	BASERAM+0x28
USER_LED_TimeoutH		EQU	BASERAM+0x29
USER_LED_TimeoutL		EQU	BASERAM+0x2A

;--------------------------------------------------------------------
DSSIGN				EQU	BASERAM+0x2B
DSMAG				EQU	BASERAM+0x2C
DS1820_DelayValue		EQU	BASERAM+0x2D
DS1820_ProcessState		EQU	BASERAM+0x2E	; *
InterruptDS1820_Temp		EQU	BASERAM+0x2F

;--------------------------------------------------------------------
ME_ProcessState			EQU	BASERAM+0x30
ME_ProcessStatePrev		EQU	BASERAM+0x31

ME_ElapsedTimeG			EQU	BASERAM+0x32
ME_ElapsedTimeH			EQU	BASERAM+0x33
ME_ElapsedTimeL			EQU	BASERAM+0x34

ME_TimeoutG			EQU	BASERAM+0x35
ME_TimeoutH			EQU	BASERAM+0x36
ME_TimeoutL			EQU	BASERAM+0x37
;--------------------------------------------------------------------
ME_LED_State			EQU	BASERAM+0x38
_ME_LED_Off			EQU	0x00
_NoME_Response			EQU	0x01
_WaitingPIN			EQU	_NoME_Response
_ME_ConfigError			EQU	0x02
_UnsupportedME			EQU	0x03
_WaitingNetwork			EQU	0x04
_ConnectedToNetwork		EQU	0x05
_Ring				EQU	0x06
_MaxME_LED_State		EQU	0x07
ME_LED_StatePrev		EQU	BASERAM+0x39

OffsetL				EQU	BASERAM+0x3A
;
TTX_DataPointerH		EQU	BASERAM+0x3B
TTX_DataPointerL		EQU	BASERAM+0x3C
TTX_ByteCounterH		EQU	BASERAM+0x3D
TTX_ByteCounterL		EQU	BASERAM+0x3E

;--------------------------------------------------------------------
USER_ElapsedTimeG		EQU	BASERAM+0x3F
USER_ElapsedTimeH		EQU	BASERAM+0x40
USER_ElapsedTimeL		EQU	BASERAM+0x41

USER_TimeoutG			EQU	BASERAM+0x42
USER_TimeoutH			EQU	BASERAM+0x43
USER_TimeoutL			EQU	BASERAM+0x44

;--------------------------------------------------------------------
USER_LED_State			EQU	BASERAM+0x45
_USER_LED_Off			EQU	0x00
_USER_LED_Ready			EQU	0x01
_USER_LED_Activated		EQU	0x02
_USER_LED_Armed			EQU	0x03
_USER_LED_PreAlarm		EQU	0x04
_USER_LED_Alarm			EQU	0x05
_USER_LED_Panic			EQU	0x06
_MaxUSER_LED_State		EQU	0x07
USER_LED_StatePrev		EQU	BASERAM+0x46

;--------------------------------------------------------------------
USER_ProcessState		EQU	BASERAM+0x47
;--------------------------------------------------------------------
ADC_CounterH			EQU	BASERAM+0x48
ADC_CounterL			EQU	BASERAM+0x49

InputVoltageI			EQU	BASERAM+0x4A
InputVoltageD			EQU	BASERAM+0x4B

ADC_DataH			EQU	BASERAM+0x4C
ADC_DataL			EQU	BASERAM+0x4D

;--------------------------------------------------------------------
AlarmFlags			EQU	BASERAM+0x4E
_EnableSMS			EQU	0x0
_EnableCalls			EQU	0x1
_SMS_SentOK			EQU	0x2
_BusyOnDS1820			EQU	0x3
_DoNotDisableInterrupts		EQU	0x4

;--------------------------------------------------------------------
CallLengthH			EQU	BASERAM+0x4F
CallLengthL			EQU	BASERAM+0x50

;--------------------------------------------------------------------
; used by ser_hw02.asm
KeepFSR2H			EQU	BASERAM+0x51
KeepFSR2L			EQU	BASERAM+0x52

TX_DataPointerH			EQU	BASERAM+0x53
TX_DataPointerL			EQU	BASERAM+0x54
TX_ByteCounterH			EQU	BASERAM+0x55
TX_ByteCounterL			EQU	BASERAM+0x56

RX_DataPointerH			EQU	BASERAM+0x57
RX_DataPointerL			EQU	BASERAM+0x58
RX_ByteCounterH			EQU	BASERAM+0x59
RX_ByteCounterL			EQU	BASERAM+0x5A

InterruptTemp			EQU	BASERAM+0x5B	;

; used by GetNumberOfCallingParty
GNCP_CharOffset			EQU	BASERAM+0x5C
GNCP_Temp			EQU	BASERAM+0x5D
GNCP_NumberLength		EQU	BASERAM+0x5E
GNCP_ProcessState		EQU	BASERAM+0x5F

; used by PrintCallingPartyNumber and SendSMS_UserData and ...
ByteCounter			EQU	BASERAM+0x60

; used by ME_VerifyAnswer
StringNumber			EQU	BASERAM+0x61
CharOffset			EQU	BASERAM+0x62
ME_TempChar			EQU	BASERAM+0x63
StringLength			EQU	BASERAM+0x64

; used by ParseNetworkReg
CurrentLAC			EQU	BASERAM+0x65	; word
CurrentCID			EQU	BASERAM+0x67	; word
; used by ParseNetworkReg
PNR_CharOffset			EQU	BASERAM+0x69
PNR_State			EQU	BASERAM+0x6A
;_PNR_ParsePrefix		EQU	0x00
;_PNR_ParseFirstParam		EQU	0x01
;_PNR_ParseNetRegStatus		EQU	0x02
;_PNR_ParseLAC			EQU	0x03
;_PNR_ParseCID			EQU	0x04
;_PNR_ParseFinishedErr		EQU	0x05
;_PNR_ParseFinished		EQU	0x06
;_PNR_ParseFinishedAll		EQU	0x07
PNR_TempChar			EQU	BASERAM+0x6B
FirstParam			EQU	BASERAM+0x6C
NetRegStatus			EQU	BASERAM+0x6D
QuoteCount			EQU	BASERAM+0x6E	; not used for now
; used by ParseParamDecimal8
Digit8				EQU	BASERAM+0x6F
; used by ParseParamHex16
Hex16L				EQU	BASERAM+0x70
Hex16H				EQU	BASERAM+0x71
CID_ValidityCounterH		EQU	BASERAM+0x72
CID_ValidityCounterL		EQU	BASERAM+0x73
;--------------------------------------------------------------------
LastValidLAC			EQU	BASERAM+0x74 ; word
LastValidCID			EQU	BASERAM+0x76 ; word
;--------------------------------------------------------------------
V_Batt_In_ADC_H			EQU	BASERAM+0x78
V_Batt_In_ADC_L			EQU	BASERAM+0x79

V_Batt_ADC_H			EQU	BASERAM+0x7A
V_Batt_ADC_L			EQU	BASERAM+0x7B

V_SourceADC_H			EQU	BASERAM+0x7C
V_SourceADC_L			EQU	BASERAM+0x7D

ADC_SampleCounter		EQU	BASERAM+0x7E

BATTERY_ProcessState		EQU	BASERAM+0x7F

BATTERY_ElapsedTimeG		EQU	BASERAM+0x80
BATTERY_ElapsedTimeH		EQU	BASERAM+0x81
BATTERY_ElapsedTimeL		EQU	BASERAM+0x82

BATTERY_TimeoutG		EQU	BASERAM+0x83
BATTERY_TimeoutH		EQU	BASERAM+0x84
BATTERY_TimeoutL		EQU	BASERAM+0x85

SumV_Batt_In_ADC_G		EQU	BASERAM+0x86
SumV_Batt_In_ADC_H		EQU	BASERAM+0x87
SumV_Batt_In_ADC_L		EQU	BASERAM+0x88

SumV_Batt_ADC_G			EQU	BASERAM+0x89
SumV_Batt_ADC_H			EQU	BASERAM+0x8A
SumV_Batt_ADC_L			EQU	BASERAM+0x8B

SumV_SourceADC_G		EQU	BASERAM+0x8C
SumV_SourceADC_H		EQU	BASERAM+0x8D
SumV_SourceADC_L		EQU	BASERAM+0x8E

BatteryChargeCurrentH		EQU	BASERAM+0x8F
BatteryChargeCurrentL		EQU	BASERAM+0x90

BatteryChargeTimerH		EQU	BASERAM+0x91
BatteryChargeTimerL		EQU	BASERAM+0x92

;BatteryStatus			EQU	BASERAM+0x93

BATTERY_LED_ElapsedTimeG	EQU	BASERAM+0x94
BATTERY_LED_ElapsedTimeH	EQU	BASERAM+0x95
BATTERY_LED_ElapsedTimeL	EQU	BASERAM+0x96

BATTERY_LED_TimeoutG		EQU	BASERAM+0x97
BATTERY_LED_TimeoutH		EQU	BASERAM+0x98
BATTERY_LED_TimeoutL		EQU	BASERAM+0x99

BATTERY_LED_State		EQU	BASERAM+0x9A
_BATTERY_LED_Off		EQU	0x00
_BATTERY_LED_Ready		EQU	0x01
_BATTERY_LED_Overcharged	EQU	0x02
_BATTERY_LED_Overdischarged	EQU	0x03
_BATTERY_LED_OnBatteryOk	EQU	0x04
_BATTERY_LED_OnBatteryLow	EQU	0x05
_BATTERY_LED_ReplaceBattery	EQU	0x06
_BATTERY_LED_ChargingHigh	EQU	0x07
_BATTERY_LED_ChargingLow	EQU	0x08
_BATTERY_LED_ChargeError	EQU	0x09
_MaxBATTERY_LED_State		EQU	0x0A
BATTERY_LED_StatePrev		EQU	BASERAM+0x9B

;--------------------------------------------------------------------
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x9C	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x9D	;
ButtonCounterL			EQU	BASERAM+0x9E	;

ButtonMask			EQU	BASERAM+0x9F

; define your button(s)
ArmDisarmButtonStage		EQU	BASERAM+0xA0
ArmDisarmButtonFlags		EQU	ArmDisarmButtonStage
ArmDisarmButtonCounterH		EQU	BASERAM+0xA1
ArmDisarmButtonCounterL		EQU	BASERAM+0xA2
;--------------------------------------------------------------------
TraceToTerminalFlag		EQU	BASERAM+0xA3
_TraceME_CommandsFlag		EQU	0x0
_TraceME_ResponsesFlag		EQU	0x1
_TraceME_ProcessChangeFlag	EQU	0x2
_TraceBatteryProcessChangeFlag	EQU	0x3
_TraceBatteryParametersFlag	EQU	0x4
_TraceDebugMessagesFlag		EQU	0x5
_TRX_PortStatePrev		EQU	0x7

;--------------------------------------------------------------------
; used by Bin2BCD
bcd1				EQU	BASERAM+0xA4
bcd2				EQU	BASERAM+0xA5
bcd3				EQU	BASERAM+0xA6
BinH				EQU	BASERAM+0xA7	;
BinL				EQU	BASERAM+0xA8	;
;--------------------------------------------------------------------
NumberOfAttemptsToCall		EQU	BASERAM+0xA9	;
NumberOfAttemptsToSendSMS	EQU	BASERAM+0xAA

;--------------------------------------------------------------------
; used by ParseSMS
SMS_TempChar			EQU	BASERAM+0xAB
SMS_LengthOfSMSC_Info		EQU	BASERAM+0xAC
;SMS_ServCenterNumber		EQU	BASERAM+0xNN	; char buffer
;_SMS_ServCenterNumberLength	EQU	D'16'
SMS_SenderNumberLength		EQU	BASERAM+0xAD
SMS_TypeOfAddressOfSenderNumber	EQU	BASERAM+0xAE

;SMS_SenderNumber		EQU	BASERAM+0xNN
;_SMS_SenderNumberLength	EQU	D'16'
;CallingPartyNumberBuffer	EQU	BASERAM+0xNN
;_CallingPartyNumberBufferLength	EQU	D'16'
; TP-PID. Protocol identifier.

;--------------------------------------------------------------------
SMS_TP_PID			EQU	BASERAM+0xAF
; TP-DCS. Data coding scheme
SMS_TP_DCS			EQU	BASERAM+0xB0
; Time stamp
;SMS_TP_SCTS			EQU	BASERAM+0xB1 	; 7 bytes
SMS_TP_SCTS_YY			EQU	BASERAM+0xB1	; year
SMS_TP_SCTS_MM			EQU	BASERAM+0xB2	; month
SMS_TP_SCTS_DD			EQU	BASERAM+0xB3	; day
SMS_TP_SCTS_HH			EQU	BASERAM+0xB4	; hours
SMS_TP_SCTS_MIN			EQU	BASERAM+0xB5	; minutes
SMS_TP_SCTS_SS			EQU	BASERAM+0xB6	; seconds
SMS_TP_SCTS_TZ			EQU	BASERAM+0xB7	; timezone

; TP-UDL. User data length, length of message
SMS_TP_UDL			EQU	BASERAM+0xB8

SMS_ParseState			EQU	BASERAM+0xB9
; also used by ParseSMS
;--------------------------------------------------------------------
SMS_CharOffset			EQU	BASERAM+0xBA

SMS_Index			EQU	BASERAM+0xBB
SMS_Stat			EQU	BASERAM+0xBC
SMS_Alpha			EQU	BASERAM+0xBD
SMS_Length			EQU	BASERAM+0xBE
;--------------------------------------------------------------------
; used by ParseSMS_Storage
SMSS_TempChar			EQU	SMS_TempChar
SMSS_ParseState			EQU	SMS_ParseState
SMSS_CharOffset			EQU	SMS_CharOffset
SMSS_StringLength		EQU	SMS_Length
SMSS_String			EQU	BASERAM+0xC3	; 2 bytes

SMSS_Mem1_Used			EQU	BASERAM+0xC5
SMSS_Mem1_Total			EQU	BASERAM+0xC6
SMSS_Mem2_Used			EQU	BASERAM+0xC7
SMSS_Mem2_Total			EQU	BASERAM+0xC8
SMSS_Mem3_Used			EQU	BASERAM+0xC9
SMSS_Mem3_Total			EQU	BASERAM+0xCA

;--------------------------------------------------------------------
SMS_ReadIndex			EQU	BASERAM+0xCB

;--------------------------------------------------------------------
; used by ParseReadSMS_Response
SMSR_TempChar			EQU	SMS_TempChar
SMSR_ParseState			EQU	SMS_ParseState
SMSR_CharOffset			EQU	SMS_CharOffset
SMSR_TempLength			EQU	BASERAM+0xCF
SMSR_SC_NumLength		EQU	BASERAM+0xD0

;--------------------------------------------------------------------
PDU_DataBufferPointerH		EQU	BASERAM+0xD1
PDU_DataBufferPointerL		EQU	BASERAM+0xD2

PDU_Offset			EQU	BASERAM+0xD3
;--------------------------------------------------------------------
; for encoding/decoding user data
PDU_BinaryDataBlock		EQU	BASERAM+0xD4
_PDU_BinaryDataBlockLength	EQU	D'7'
PDU_CharDataBlock		EQU	BASERAM+0xDB
_PDU_CharDataBlockLength	EQU	D'8'
; length of SMS user encoded data
SMS_UserDataLength		EQU	BASERAM+0xE3

PDU_DecKeepFSR2H		EQU	BASERAM+0xE4
PDU_DecKeepFSR2L		EQU	BASERAM+0xE5
PDU_DecUDL_Counter		EQU	BASERAM+0xE6
;--------------------------------------------------------------------
BatteryMainProcessState		EQU	BASERAM+0xE7

;--------------------------------------------------------------------
SourceVoltageI			EQU	BASERAM+0xE8
SourceVoltageD			EQU	BASERAM+0xE9

BatteryInVoltageI		EQU	BASERAM+0xEA
BatteryInVoltageD		EQU	BASERAM+0xEB

BatteryVoltageI			EQU	BASERAM+0xEC
BatteryVoltageD			EQU	BASERAM+0xED

BatteryInVoltageBinH		EQU	BASERAM+0xEE
BatteryInVoltageBinL		EQU	BASERAM+0xEF
BatteryVoltageBinH		EQU	BASERAM+0xF0
BatteryVoltageBinL		EQU	BASERAM+0xF1

ChargeCurrentH			EQU	BASERAM+0xF2
ChargeCurrentL			EQU	BASERAM+0xF3

temp1				EQU	BASERAM+0xF4
BCD_H				EQU	BASERAM+0xF5
BCD_L				EQU	BASERAM+0xF6
PWM_Level			EQU	BASERAM+0xF7

BatteryMainProcessStatePrev	EQU	BASERAM+0xF8

BatteryTimeoutCounter		EQU	BASERAM+0xF9

;--------------------------------------------------------------------
T_Batt_ADC_H			EQU	BASERAM+0xFA
T_Batt_ADC_L			EQU	BASERAM+0xFB
SumT_Batt_ADC_L			EQU	BASERAM+0xFC
SumT_Batt_ADC_H			EQU	BASERAM+0xFD
SumT_Batt_ADC_G			EQU	BASERAM+0xFE

OffsetH				EQU	BASERAM+0xFF

;--------------------------------------------------------------------
ME_BatteryStatus		EQU	0x100
; should be in page 1
ME_BatteryChargeLevelTemp	EQU	0x101
ME_StateNext			EQU	0x102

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
PCBC_State			EQU	PNR_State	; reuse
PCBC_TempChar			EQU	PNR_TempChar
PCBC_CharOffset			EQU	PNR_CharOffset

SMS_SendAttemptsCounter		EQU	RingsCounter

;--------------------------------------------------------------------
; Time from ME
ME_TimeYY			EQU	SMS_TP_SCTS_YY	; year - reuse
ME_TimeMM			EQU	SMS_TP_SCTS_MM	; month - reuse
ME_TimeDD			EQU	SMS_TP_SCTS_DD	; day - reuse
ME_TimeHours			EQU	SMS_TP_SCTS_HH	; hours - reuse
ME_TimeMinutes			EQU	SMS_TP_SCTS_MIN	; minutes - reuse
ME_TimeSeconds			EQU	SMS_TP_SCTS_SS	; seconds - reuse

;--------------------------------------------------------------------
GPN_KeepFSR2H			EQU	PDU_DecKeepFSR2H
GPN_KeepFSR2L			EQU	PDU_DecKeepFSR2L

;--------------------------------------------------------------------
; used by ParseTimeString
PTS_TempChar			EQU	PNR_TempChar
PTS_CharOffset			EQU	PNR_CharOffset
PTS_State			EQU	PNR_State	; reuse
_PTS_ParsePrefix		EQU	0x00

GPN_TextAddrH			EQU	0x10A
GPN_TextAddrL			EQU	0x10B

; should be in bank with BatteryLevelLow etc.
BatteryCapacity			EQU	0x10C	; for Li-Ion battery (in percents)
BatteryTemperatureI		EQU	0x10D

; used by EEPROM write routine
PollCounter			EQU	0x10E
;--------------------------------------------------------------------
; received message data
SMS_MessageData			EQU	0x110
_SMS_MessageDataLength		EQU	D'160'+1	; 0xA0+1

ME_TimeString			EQU	0x1B1
_ME_TimeStringLength		EQU	D'18'	; 0x12 max (incl.zero-termination)
;--------------------------------------------------------------------
DS1820_BitCounter		EQU	0x1C4
DS1820_Command			EQU	0x1C5
DS1820_ReadData			EQU	0x1C6

DS1820_Counter			EQU	0x1C7

;--------------------------------------------------------------------
EE_Address			EQU	0x1C8
EE_AddressH			EQU	0x1C9
EE_AddressL			EQU	0x1CA
EE_Data				EQU	0x1CB
EE_Command			EQU	temp	; should be in page 0
;--------------------------------------------------------------------
ParameterType			EQU	0x1CC

;-------------------------------------------------------------------
EnvTemperatureI			EQU	0x1CD
EnvTemperatureD			EQU	0x1CE
EnvKeepFSR1H			EQU	0x1CF
EnvKeepFSR1L			EQU	0x1D0
EnvTemperatureText		EQU	0x1D1		; "+nnn.n",0x00 - 7 bytes length

;--------------------------------------------------------------------
; used by SourcePowerMonitor
; all variables should be within single RAM page
PowerMonitorFlag		EQU	0x1E0
_NotifyOnPowerLoss		EQU	0x0
_NotifyOnPowerLossDone		EQU	0x1
_NotifyOnPowerRestore		EQU	0x2
_NotifyOnPowerRestoreDone	EQU	0x3
_SourcePowerPresent		EQU	0x4
PowerLossCountdownTemp		EQU	0x1E1
PowerRestoreCountdownTemp	EQU	0x1E2
PowerLossCountdown		EQU	0x1E3
PowerRestoreCountdown		EQU	0x1E4
;--------------------------------------------------------------------
; used by BatteryPowerMonitor
; all variables should be within single RAM page
BatteryPowerMonitorFlag		EQU	0x1E5
_NotifyOnLowBattery		EQU	0x0
_NotifyOnLowBatteryDone		EQU	0x1
BatteryLevelLow			EQU	0x1E6
BatteryLevelMinOk		EQU	0x1E7
;--------------------------------------------------------------------
; used by ME_BatteryMonitor
; all variables should be within single RAM page
ME_BatteryMonitorFlag		EQU	0x1E8
_NotifyOnLowME_Battery		EQU	0x0
_NotifyOnLowME_BatteryDone	EQU	0x1
ME_BatteryLevelLow		EQU	0x1E9
ME_BatteryLevelMinOk		EQU	0x1EA

;--------------------------------------------------------------------
; used by EnvTemperatureMonitor
; all variables should be within single RAM page
EnvTemperatureMonitorFlag	EQU	0x1EB
_NotifyOnLowEnvTemperature	EQU	0x0
_NotifyOnLowEnvTemperatureDone	EQU	0x1
_NotifyOnHighEnvTemperature	EQU	0x2
_NotifyOnHighEnvTemperatureDone	EQU	0x3
TemperatureThresholdLow		EQU	0x1EC
TemperatureThresholdHigh	EQU	0x1ED
TemperatureDelta		EQU	0x1EE
EnvTemperature			EQU	0x1EF

;--------------------------------------------------------------------
; used by CriticalError
ErrorCodePrev			EQU	0x1F0

;--------------------------------------------------------------------
CharTemp1			EQU	0x1F1
CharTemp2			EQU	0x1F2
;--------------------------------------------------------------------
; used by ProcessUser
AlarmSensorFlags		EQU	0x1F3
_Sensor0_Enabled		EQU	0x0
_Sensor1_Enabled		EQU	0x1
_Sensor2_Enabled		EQU	0x2
_Sensor0_Event			EQU	0x3
_Sensor1_Event			EQU	0x4
_Sensor2_Event			EQU	0x5

AlarmSensorFlags1		EQU	0x1F4
_Sensor0_ActiveLevel		EQU	0x0
_Sensor1_ActiveLevel		EQU	0x1
_Sensor2_ActiveLevel		EQU	0x2

AlarmMessageFlags		EQU	0x1F5
_ActivateAlarmSMS0		EQU	0x0
_ActivateAlarmSMS1		EQU	0x1
_ActivateAlarmSMS2		EQU	0x2
_AlarmSMS0_Sent			EQU	0x3
_AlarmSMS1_Sent			EQU	0x4
_AlarmSMS2_Sent			EQU	0x5

;--------------------------------------------------------------------
ReportNumberLength		EQU	0x1F6
CMGS_MessageLength		EQU	0x1F7

;--------------------------------------------------------------------
ME_BatteryChargeLevel		EQU	0x1F8

Sensor0_AlarmDelay		EQU	0x1F9
ActivationDelay			EQU	0x1FA

;--------------------------------------------------------------------
BatteryTemperatureI_Prev	EQU	0x1FB

;--------------------------------------------------------------------
TTX_DataBuffer			EQU	0x200
_TTX_DataBufferLength		EQU	0x7F

TX_DataBuffer			EQU	0x280	; 
_TX_DataBufferLength		EQU	0x3BF-TX_DataBuffer	; D'320'

RX_DataBuffer			EQU	0x3C0	; 
_RX_DataBufferLength		EQU	0x4CF-0x3C0

;--------------------------------------------------------------------
PDU_BinaryDataBuffer		EQU	0x500
_PDU_BinaryDataBufferLength	EQU	D'256'

;--------------------------------------------------------------------
SMS_SenderNumber		EQU	0x4D0
_SMS_SenderNumberLength		EQU	D'16'
CallingPartyNumberBuffer	EQU	0x4E0
_CallingPartyNumberBufferLength	EQU	D'16'
SMS_ServCenterNumber		EQU	0x4F0	; char buffer
_SMS_ServCenterNumberLength	EQU	D'16'

;--------------------------------------------------------------------
TerminalTextBuffer		EQU	0x500
_TerminalTextBufferLength	EQU	D'64'


