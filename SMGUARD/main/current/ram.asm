#if PIC18F2620
; 00..FF        
BASERAM                         EQU     0x00
#endif

;--------------------------------------------------------------------
RAM_ChecksumH                   EQU     BASERAM+0x00
RAM_ChecksumL                   EQU     BASERAM+0x01

;--------------------------------------------------------------------
EE_AddressH                     EQU     BASERAM+0x02
EE_AddressL                     EQU     BASERAM+0x03
EE_Command                      EQU     BASERAM+0x04

;--------------------------------------------------------------------
ME_ProcessState                 EQU     BASERAM+0x05
ME_ProcessStatePrev             EQU     BASERAM+0x06

ME_ElapsedTimeG                 EQU     BASERAM+0x07
ME_ElapsedTimeH                 EQU     BASERAM+0x08
ME_ElapsedTimeL                 EQU     BASERAM+0x09

ME_TimeoutG                     EQU     BASERAM+0x0A
ME_TimeoutH                     EQU     BASERAM+0x0B
ME_TimeoutL                     EQU     BASERAM+0x0C
;--------------------------------------------------------------------
; used by rs232sw (GetByteFromTerm)
ElapsedTimeG                    EQU     ME_ElapsedTimeG
ElapsedTimeH                    EQU     ME_ElapsedTimeH
ElapsedTimeL                    EQU     ME_ElapsedTimeL

; used by bootldr code
TimeoutG                        EQU     ME_TimeoutG
TimeoutH                        EQU     ME_TimeoutH
TimeoutL                        EQU     ME_TimeoutL

;--------------------------------------------------------------------
; used by rs232sw.asm
TempChar                        EQU     BASERAM+0x0D
; used by bootldr, rs232sw
RX_TempChar                     EQU     BASERAM+0x0E
temp                            EQU     BASERAM+0x0F

DelayValueL                     EQU     BASERAM+0x10
DelayValueH                     EQU     BASERAM+0x11

RX_ErrorCode                    EQU     BASERAM+0x12

ReceivedByte                    EQU     BASERAM+0x13
ErrorCode                       EQU     BASERAM+0x14

Flag                            EQU     BASERAM+0x15    ; should be in page 0
_RX_Error                       EQU     0x0
_Passed                         EQU     0x1
_Success                        EQU     0x2
_ArmDisarmButtonEntry           EQU     0x3
_ME_RX_Performance              EQU     0x4
_LowOrHigh                      EQU     0x5
_Exit                           EQU     0x6     ; used by PDU_Decode etc
_DS1820_TemperatureValid        EQU     0x7

ME_Flags                        EQU     BASERAM+0x16
_RingDetected                   EQU     0x0
_AnswerNeeded                   EQU     0x1
_CallingPartyIdentified         EQU     0x2
_ResponseReceived               EQU     0x3
_ME_VerifySuccess               EQU     0x4
_ME_AnswerOK                    EQU     0x5
_ME_AnswerRing                  EQU     0x6
_DoNotSendSMS                   EQU     0x7     ; for testing

BatteryLoopCounter              EQU     BASERAM+0x17

HexValue                        EQU     BASERAM+0x18

ME_LED_ElapsedTimeG             EQU     BASERAM+0x19
ME_LED_ElapsedTimeH             EQU     BASERAM+0x1A
ME_LED_ElapsedTimeL             EQU     BASERAM+0x1B

ME_LED_TimeoutG                 EQU     BASERAM+0x1C
ME_LED_TimeoutH                 EQU     BASERAM+0x1D
ME_LED_TimeoutL                 EQU     BASERAM+0x1E

USER_LED_ElapsedTimeG           EQU     BASERAM+0x1F
USER_LED_ElapsedTimeH           EQU     BASERAM+0x20
USER_LED_ElapsedTimeL           EQU     BASERAM+0x21

USER_LED_TimeoutG               EQU     BASERAM+0x22
USER_LED_TimeoutH               EQU     BASERAM+0x23
USER_LED_TimeoutL               EQU     BASERAM+0x24

;--------------------------------------------------------------------
DSSIGN                          EQU     BASERAM+0x25
DSMAG                           EQU     BASERAM+0x26
DS1820_DelayValue               EQU     BASERAM+0x27
DS1820_ProcessState             EQU     BASERAM+0x28
InterruptDS1820_Temp            EQU     BASERAM+0x29

;--------------------------------------------------------------------
ME_LED_State                    EQU     BASERAM+0x2A
_ME_LED_Off                     EQU     0x00
_NoME_Response                  EQU     0x01
_WaitingPIN                     EQU     _NoME_Response
_ME_ConfigError                 EQU     0x02
_UnsupportedME                  EQU     0x03
_WaitingNetwork                 EQU     0x04
_ConnectedToNetwork             EQU     0x05
_Ring                           EQU     0x06
_MaxME_LED_State                EQU     0x07

ME_LED_StatePrev                EQU     BASERAM+0x2B

; variables used for calculating branch address
OffsetL                         EQU     BASERAM+0x2C    ; 
ProcessME_OffsetL               EQU     OffsetL
ProcessME_OffsetH               EQU     BASERAM+0x2D
ProcessBatteryOffset            EQU     OffsetL
ProcessUserOffset               EQU     OffsetL
ButtonOffsetL                   EQU     OffsetL

PNR_Offset                      EQU     OffsetL
PTS_Offset                      EQU     OffsetL
PCBC_Offset                     EQU     OffsetL
SMSR_Offset                     EQU     OffsetL
SMSS_Offset                     EQU     OffsetL
GNCP_Offset                     EQU     OffsetL
SMSB_Offset                     EQU     OffsetL
;
TTX_DataPointerH                EQU     BASERAM+0x2E
TTX_DataPointerL                EQU     BASERAM+0x2F
TTX_ByteCounterH                EQU     BASERAM+0x30
TTX_ByteCounterL                EQU     BASERAM+0x31

;--------------------------------------------------------------------
USER_ElapsedTimeG               EQU     BASERAM+0x32
USER_ElapsedTimeH               EQU     BASERAM+0x33
USER_ElapsedTimeL               EQU     BASERAM+0x34

USER_TimeoutG                   EQU     BASERAM+0x35
USER_TimeoutH                   EQU     BASERAM+0x36
USER_TimeoutL                   EQU     BASERAM+0x37

;--------------------------------------------------------------------
USER_LED_State                  EQU     BASERAM+0x38
_USER_LED_Off                   EQU     0x00
_USER_LED_Ready                 EQU     0x01
_USER_LED_Activated             EQU     0x02
_USER_LED_Armed                 EQU     0x03
_USER_LED_PreAlarm              EQU     0x04
_USER_LED_Alarm                 EQU     0x05
_USER_LED_Panic                 EQU     0x06
_MaxUSER_LED_State              EQU     0x07

USER_LED_StatePrev              EQU     BASERAM+0x39

;--------------------------------------------------------------------
USER_ProcessState               EQU     BASERAM+0x3A

;--------------------------------------------------------------------
ADC_CounterH                    EQU     BASERAM+0x3B
ADC_CounterL                    EQU     BASERAM+0x3C

InputVoltageI                   EQU     BASERAM+0x3D
InputVoltageD                   EQU     BASERAM+0x3E

ADC_DataH                       EQU     BASERAM+0x3F
ADC_DataL                       EQU     BASERAM+0x40

;--------------------------------------------------------------------
AlarmFlags                      EQU     BASERAM+0x41
_EnableCalls                    EQU     0x1
_SMS_SentOK                     EQU     0x2
_BusyOnDS1820                   EQU     0x3
_DoNotDisableInterrupts         EQU     0x4

;--------------------------------------------------------------------
; used by ser_hw02.asm
KeepFSR2H                       EQU     BASERAM+0x42
KeepFSR2L                       EQU     BASERAM+0x43

TX_DataPointerH                 EQU     BASERAM+0x44
TX_DataPointerL                 EQU     BASERAM+0x45
TX_ByteCounterH                 EQU     BASERAM+0x46
TX_ByteCounterL                 EQU     BASERAM+0x47

RX_DataPointerH                 EQU     BASERAM+0x48
RX_DataPointerL                 EQU     BASERAM+0x49
RX_ByteCounterH                 EQU     BASERAM+0x4A
RX_ByteCounterL                 EQU     BASERAM+0x4B

ExpectOK_Pointer                EQU     BASERAM+0x4C
;--------------------------------------------------------------------
BATTERY_ProcessState            EQU     BASERAM+0x4D

BatteryMainProcessState         EQU     BASERAM+0x4E
BatteryMainProcessStatePrev     EQU     BASERAM+0x4F

PWM_Level                       EQU     BASERAM+0x50
;--------------------------------------------------------------------
SourceVoltageI                  EQU     BASERAM+0x51
SourceVoltageD                  EQU     BASERAM+0x52

BatteryInVoltageI               EQU     BASERAM+0x53
BatteryInVoltageD               EQU     BASERAM+0x54

BatteryVoltageI                 EQU     BASERAM+0x55
BatteryVoltageD                 EQU     BASERAM+0x56
BatteryVoltageI_Prev            EQU     BASERAM+0x57
BatteryVoltageD_Prev            EQU     BASERAM+0x58

; used by Battery Charger
TemperatureIntervalCounter      EQU     BASERAM+0x59

BatteryVoltageCheckInterval     EQU     BASERAM+0x5A

BatteryInVoltageBinH            EQU     BASERAM+0x5B
BatteryInVoltageBinL            EQU     BASERAM+0x5C
BatteryVoltageBinH              EQU     BASERAM+0x5D
BatteryVoltageBinL              EQU     BASERAM+0x5E

ChargeCurrentH                  EQU     BASERAM+0x5F
ChargeCurrentL                  EQU     BASERAM+0x60
;--------------------------------------------------------------------
V_Batt_In_ADC_H                 EQU     BASERAM+0x61
V_Batt_In_ADC_L                 EQU     BASERAM+0x62

V_Batt_ADC_H                    EQU     BASERAM+0x63
V_Batt_ADC_L                    EQU     BASERAM+0x64

V_SourceADC_H                   EQU     BASERAM+0x65
V_SourceADC_L                   EQU     BASERAM+0x66

ADC_SampleCounter               EQU     BASERAM+0x67

DeltaProcessState               EQU     BASERAM+0x68
_CountPrev                      EQU     0x0
_CountCurrent                   EQU     0x1

T_Batt_ADC_H                    EQU     BASERAM+0x69
T_Batt_ADC_L                    EQU     BASERAM+0x6A
SumT_Batt_ADC_L                 EQU     BASERAM+0x6B
SumT_Batt_ADC_H                 EQU     BASERAM+0x6C
SumT_Batt_ADC_G                 EQU     BASERAM+0x6D


BATTERY_ElapsedTimeG            EQU     BASERAM+0x6E
BATTERY_ElapsedTimeH            EQU     BASERAM+0x6F
BATTERY_ElapsedTimeL            EQU     BASERAM+0x70

BATTERY_TimeoutG                EQU     BASERAM+0x71
BATTERY_TimeoutH                EQU     BASERAM+0x72
BATTERY_TimeoutL                EQU     BASERAM+0x73

SumV_Batt_In_ADC_G              EQU     BASERAM+0x74
SumV_Batt_In_ADC_H              EQU     BASERAM+0x75
SumV_Batt_In_ADC_L              EQU     BASERAM+0x76

SumV_Batt_ADC_G                 EQU     BASERAM+0x77
SumV_Batt_ADC_H                 EQU     BASERAM+0x78
SumV_Batt_ADC_L                 EQU     BASERAM+0x79

SumV_SourceADC_G                EQU     BASERAM+0x7A
SumV_SourceADC_H                EQU     BASERAM+0x7B
SumV_SourceADC_L                EQU     BASERAM+0x7C

BatteryChargeCurrentH           EQU     BASERAM+0x7D
BatteryChargeCurrentL           EQU     BASERAM+0x7E

BatteryChargeTimerH             EQU     BASERAM+0x7F
BatteryChargeTimerL             EQU     BASERAM+0x80

;--------------------------------------------------------------------
BATTERY_LED_ElapsedTimeG        EQU     BASERAM+0x81
BATTERY_LED_ElapsedTimeH        EQU     BASERAM+0x82
BATTERY_LED_ElapsedTimeL        EQU     BASERAM+0x83

BATTERY_LED_TimeoutG            EQU     BASERAM+0x84
BATTERY_LED_TimeoutH            EQU     BASERAM+0x85
BATTERY_LED_TimeoutL            EQU     BASERAM+0x86

BATTERY_LED_State               EQU     BASERAM+0x87
_BATTERY_LED_Off                EQU     0x00
_BATTERY_LED_Ready              EQU     0x01
_BATTERY_LED_Overcharged        EQU     0x02
_BATTERY_LED_Overdischarged     EQU     0x03
_BATTERY_LED_OnBatteryOk        EQU     0x04
_BATTERY_LED_OnBatteryLow       EQU     0x05
_BATTERY_LED_ReplaceBattery     EQU     0x06
_BATTERY_LED_ChargingHigh       EQU     0x07
_BATTERY_LED_ChargingLow        EQU     0x08
_BATTERY_LED_ChargeError        EQU     0x09
_MaxBATTERY_LED_State           EQU     0x0A

BATTERY_LED_StatePrev           EQU     BASERAM+0x88

;--------------------------------------------------------------------
; begin - do not modify the following order
ButtonStage                     EQU     BASERAM+0x89    ;
ButtonFlags                     EQU     ButtonStage     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x8A    ;
ButtonCounterL                  EQU     BASERAM+0x8B    ;

; ButtonMask - not used here

; define your button(s)
ArmDisarmButtonStage            EQU     ButtonStage     ; BASERAM+0xA0
ArmDisarmButtonFlags            EQU     ButtonFlags     ; ArmDisarmButtonStage
ArmDisarmButtonCounterH         EQU     ButtonCounterH  ; BASERAM+0xA1
ArmDisarmButtonCounterL         EQU     ButtonCounterL  ; BASERAM+0xA2

;--------------------------------------------------------------------
; used by Bin2BCD
bcd1                            EQU     BASERAM+0x8C
bcd2                            EQU     BASERAM+0x8D
bcd3                            EQU     BASERAM+0x8E
BinH                            EQU     BASERAM+0x8F    ;
BinL                            EQU     BASERAM+0x90    ;
;--------------------------------------------------------------------
LastValidLAC                    EQU     BASERAM+0x91 ; word
LastValidCID                    EQU     BASERAM+0x93 ; word

;--------------------------------------------------------------------
TraceToTerminalFlag             EQU     BASERAM+0x95
_TraceME_CommandsFlag           EQU     0x0
_TraceME_ResponsesFlag          EQU     0x1
_TraceME_ProcessChangeFlag      EQU     0x2
_TraceBatteryProcessChangeFlag  EQU     0x3
_TraceBatteryParametersFlag     EQU     0x4
_TraceDebugMessagesFlag         EQU     0x5
_TRX_PortState                  EQU     0x6
_TRX_PortStatePrev              EQU     0x7
;--------------------------------------------------------------------
; used by RingDetect
RingDetectStatus                EQU     BASERAM+0x96
RingsCounter                    EQU     BASERAM+0x97
RingDataTemp                    EQU     BASERAM+0x98

;--------------------------------------------------------------------
CallLengthH                     EQU     BASERAM+0x99
CallLengthL                     EQU     BASERAM+0x9A

;--------------------------------------------------------------------
NumberOfAttemptsToCall          EQU     BASERAM+0x9B    ;
NumberOfAttemptsToSendSMS       EQU     BASERAM+0x9C

; used by PrintCallingPartyNumber and SendSMS_UserData and ...
ByteCounter                     EQU     BASERAM+0x9D

; used by GetNumberOfCallingParty
GNCP_CharOffset                 EQU     BASERAM+0x9E    
GNCP_Temp                       EQU     BASERAM+0x9F
GNCP_NumberLength               EQU     BASERAM+0xA0
GNCP_ProcessState               EQU     BASERAM+0xA1

; used by SendCommandToME
CommandNumber                   EQU     BASERAM+0xA2
StringAddressH                  EQU     BASERAM+0xA3    ; should be in page 0
StringAddressL                  EQU     BASERAM+0xA4    ; should be in page 0

; used by ME_VerifyAnswer
StringNumber                    EQU     BASERAM+0xA5
CharOffset                      EQU     BASERAM+0xA6    ; should be in page 0
ME_TempChar                     EQU     BASERAM+0xA7
StringLength                    EQU     BASERAM+0xA8

; used by ParseNetworkReg
CurrentLAC                      EQU     BASERAM+0xA9    ; word
CurrentCID                      EQU     BASERAM+0xAB    ; word
; used by ParseNetworkReg
PNR_CharOffset                  EQU     BASERAM+0xAD
PNR_State                       EQU     BASERAM+0xAE
PNR_TempChar                    EQU     BASERAM+0xAF
FirstParam                      EQU     BASERAM+0xB0
NetRegStatus                    EQU     BASERAM+0xB1
QuoteCount                      EQU     BASERAM+0xB2    ; not used for now
; used by ParseParamDecimal8
Digit8                          EQU     BASERAM+0xB3
; used by ParseParamHex16
Hex16L                          EQU     BASERAM+0xB4
Hex16H                          EQU     BASERAM+0xB5
;CID_ValidityCounterH           EQU     BASERAM+0xB6    ; not used for now
;CID_ValidityCounterL           EQU     BASERAM+0xB7

;--------------------------------------------------------------------
; used by ParseSMS
SMS_TempChar                    EQU     BASERAM+0xB8
SMS_LengthOfSMSC_Info           EQU     BASERAM+0xB9
;SMS_ServCenterNumber           EQU     BASERAM+0xNN    ; char buffer
;_SMS_ServCenterNumberLength    EQU     D'16'
SMS_SenderNumberLength          EQU     BASERAM+0xBA
SMS_TypeOfAddressOfSenderNumber EQU     BASERAM+0xBB

;SMS_SenderNumber               EQU     BASERAM+0xNN
;_SMS_SenderNumberLength        EQU     D'16'
;CallingPartyNumberBuffer       EQU     BASERAM+0xNN
;_CallingPartyNumberBufferLength        EQU     D'16'
; TP-PID. Protocol identifier.

;--------------------------------------------------------------------
SMS_TP_PID                      EQU     BASERAM+0xBC
; TP-DCS. Data coding scheme
SMS_TP_DCS                      EQU     BASERAM+0xBD
; Time stamp
;SMS_TP_SCTS                    EQU     BASERAM+0xBE    ; 7 bytes
SMS_TP_SCTS_YY                  EQU     BASERAM+0xBF    ; year
SMS_TP_SCTS_MM                  EQU     BASERAM+0xC0    ; month
SMS_TP_SCTS_DD                  EQU     BASERAM+0xC1    ; day
SMS_TP_SCTS_HH                  EQU     BASERAM+0xC2    ; hours
SMS_TP_SCTS_MIN                 EQU     BASERAM+0xC3    ; minutes
SMS_TP_SCTS_SS                  EQU     BASERAM+0xC4    ; seconds
SMS_TP_SCTS_TZ                  EQU     BASERAM+0xC5    ; timezone

; TP-UDL. User data length, length of message
SMS_TP_UDL                      EQU     BASERAM+0xC6

;--------------------------------------------------------------------
SMS_ParseState                  EQU     BASERAM+0xC7
SMS_CharOffset                  EQU     BASERAM+0xC8

SMS_Index                       EQU     BASERAM+0xC9
SMS_Stat                        EQU     BASERAM+0xCA
SMS_Alpha                       EQU     BASERAM+0xCB
SMS_Length                      EQU     BASERAM+0xCC
;--------------------------------------------------------------------
; used by ParseSMS_Storage
SMSS_TempChar                   EQU     SMS_TempChar
SMSS_ParseState                 EQU     SMS_ParseState
SMSS_CharOffset                 EQU     SMS_CharOffset
SMSS_StringLength               EQU     SMS_Length
SMSS_String                     EQU     BASERAM+0xCD    ; 2 bytes

SMSS_Mem1_Used                  EQU     BASERAM+0xCF
SMSS_Mem1_Total                 EQU     BASERAM+0xD0
SMSS_Mem2_Used                  EQU     BASERAM+0xD1
SMSS_Mem2_Total                 EQU     BASERAM+0xD2
SMSS_Mem3_Used                  EQU     BASERAM+0xD3
SMSS_Mem3_Total                 EQU     BASERAM+0xD4

;--------------------------------------------------------------------
SMS_ReadIndex                   EQU     BASERAM+0xD5

;--------------------------------------------------------------------
; used by ParseReadSMS_Response
SMSR_TempChar                   EQU     SMS_TempChar
SMSR_ParseState                 EQU     SMS_ParseState
SMSR_CharOffset                 EQU     SMS_CharOffset
SMSR_TempLength                 EQU     BASERAM+0xD6
SMSR_SC_NumLength               EQU     BASERAM+0xD7

;--------------------------------------------------------------------
PDU_DataBufferPointerH          EQU     BASERAM+0xD8
PDU_DataBufferPointerL          EQU     BASERAM+0xD9

PDU_Offset                      EQU     BASERAM+0xDA
;--------------------------------------------------------------------
; for encoding/decoding user data
PDU_BinaryDataBlock             EQU     BASERAM+0xDB
_PDU_BinaryDataBlockLength      EQU     D'7'
PDU_CharDataBlock               EQU     BASERAM+0xE3
_PDU_CharDataBlockLength        EQU     D'8'
; length of SMS user encoded data
SMS_UserDataLength              EQU     BASERAM+0xEB

PDU_DecKeepFSR2H                EQU     BASERAM+0xEC
PDU_DecKeepFSR2L                EQU     BASERAM+0xED
PDU_DecUDL_Counter              EQU     BASERAM+0xEE

temp1                           EQU     BASERAM+0xEF
BCD_H                           EQU     BASERAM+0xF0
BCD_L                           EQU     BASERAM+0xF1
;--------------------------------------------------------------------
TX_QueueTemp                    EQU     BASERAM+0xF2    ; temp
TTX_QueueTemp                   EQU     BASERAM+0xF3    ; temp

;--------------------------------------------------------------------
; Time from ME
ME_TimeYY                       EQU     SMS_TP_SCTS_YY  ; year - reuse
ME_TimeMM                       EQU     SMS_TP_SCTS_MM  ; month - reuse
ME_TimeDD                       EQU     SMS_TP_SCTS_DD  ; day - reuse
ME_TimeHours                    EQU     SMS_TP_SCTS_HH  ; hours - reuse
ME_TimeMinutes                  EQU     SMS_TP_SCTS_MIN ; minutes - reuse
ME_TimeSeconds                  EQU     SMS_TP_SCTS_SS  ; seconds - reuse

;--------------------------------------------------------------------
; used by ParseTimeString
PTS_TempChar                    EQU     PNR_TempChar
PTS_CharOffset                  EQU     PNR_CharOffset
PTS_State                       EQU     PNR_State       ; reuse

;--------------------------------------------------------------------
GPN_KeepFSR2H                   EQU     PDU_DecKeepFSR2H
GPN_KeepFSR2L                   EQU     PDU_DecKeepFSR2L

;--------------------------------------------------------------------
PCBC_State                      EQU     PNR_State       ; reuse
PCBC_TempChar                   EQU     PNR_TempChar
PCBC_CharOffset                 EQU     PNR_CharOffset

SMS_SendAttemptsCounter         EQU     RingsCounter

;--------------------------------------------------------------------
;ME_VerifyAnswerFlag            EQU     BASERAM+0xF5
;_ME_VerifySuccess              EQU     0x0

;--------------------------------------------------------------------
NumberOfSMS_Used                EQU     BASERAM+0xF6
NumberOfSMS_Total               EQU     BASERAM+0xF7
SMS_StorageSelector             EQU     BASERAM+0xF8
SMS_KeepState                   EQU     BASERAM+0xF9

Flag1                           EQU     BASERAM+0xFA    ; not currently used
_DoNotNotifyOnStartup           EQU     0x0
_Success1                       EQU     0x1
_Keep                           EQU     0x2

ME_PauseStateToKeep             EQU     BASERAM+0xFB    ; any page

QTTX_KeepWREG                   EQU     BASERAM+0xFC    ; any page
; used by ExpectOK
KeepW_01                        EQU     BASERAM+0xFD

V_Batt_NC_DeltaH                EQU     BASERAM+0xFE
V_Batt_NC_DeltaL                EQU     BASERAM+0xFF

;--------------------------------------------------------------------
; ======================= PAGE 01 ===================================
;--------------------------------------------------------------------
ME_BatteryStatus                EQU     0x100
; should be in page 1
ME_BatteryChargeLevelTemp       EQU     0x101
ME_StateNext                    EQU     0x102

;--------------------------------------------------------------------
; used by Interrupt Handle
Int_KeepFSR2H                   EQU     0x103
Int_KeepFSR2L                   EQU     0x104
Int_KeepSTATUS                  EQU     0x105
Int_KeepWREG                    EQU     0x106
Int_KeepBSR                     EQU     0x107
Int_KeepPCLATH                  EQU     0x108
Int_KeepPCLATU                  EQU     0x109


GPN_TextAddrH                   EQU     0x10A
GPN_TextAddrL                   EQU     0x10B

; should be in bank with BatteryLevelLow etc.
BatteryCapacity                 EQU     0x10C   ; for Li-Ion or Ni-Mh battery (in percents)
BatteryTemperatureI             EQU     0x10D
BatteryTemperatureI_Prev        EQU     0x10E

;--------------------------------------------------------------------
; used by PutByteToRX_Queue
RXQ_Temp                        EQU     0x10F   ; any page

;--------------------------------------------------------------------
; received message data
SMS_MessageData                 EQU     0x110
_SMS_MessageDataLength          EQU     D'160'+1        ; 0xA0+1

ME_TimeString                   EQU     0x1B1
_ME_TimeStringLength            EQU     D'18'   ; 0x12 max (incl.zero-termination)
;--------------------------------------------------------------------
DS1820_BitCounter               EQU     0x1C4
DS1820_Command                  EQU     0x1C5
DS1820_ReadData                 EQU     0x1C6
DS1820_Counter                  EQU     0x1C7

;--------------------------------------------------------------------
EE_Data                         EQU     0x1C8
iEE_Address                     EQU     EE_AddressL     ;0x1C9
;iEE_Data                       EQU     0x1CA
;--------------------------------------------------------------------
ME_StateNumTail                 EQU     0x1CB   ; any page
;ME_StateNumError               EQU     ME_StateNumTail
;--------------------------------------------------------------------
ME_StateNumTailPrev             EQU     0x1CC
ME_StateNumErrorPrev            EQU     ME_StateNumTailPrev
;-------------------------------------------------------------------
EnvTemperatureI                 EQU     0x1CD
EnvTemperatureD                 EQU     0x1CE
EnvKeepFSR1H                    EQU     0x1CF
EnvKeepFSR1L                    EQU     0x1D0
EnvTemperatureText              EQU     0x1D1           ; "+nnn.n",0x00 - 7 bytes length
;--------------------------------------------------------------------
; used by CriticalError
ErrorCodePrev0                  EQU     0x1D8
;--------------------------------------------------------------------
OutputVoltageI                  EQU     0x1D9
OutputVoltageD                  EQU     0x1DA
SumV_SecondaryADC_G             EQU     0x1DB
SumV_SecondaryADC_H             EQU     0x1DC
SumV_SecondaryADC_L             EQU     0x1DD
V_SecondaryADC_H                EQU     0x1DE
V_SecondaryADC_L                EQU     0x1DF
;--------------------------------------------------------------------
; used by SourcePowerMonitor
; all variables should be within single RAM page
PowerMonitorFlag                EQU     0x1E0
_NotifyOnPowerLoss              EQU     0x0
_NotifyOnPowerLossDone          EQU     0x1
_NotifyOnPowerRestore           EQU     0x2
_NotifyOnPowerRestoreDone       EQU     0x3
_SourcePowerPresent             EQU     0x4
PowerLossCountdownTemp          EQU     0x1E1
PowerRestoreCountdownTemp       EQU     0x1E2
PowerLossCountdown              EQU     0x1E3
PowerRestoreCountdown           EQU     0x1E4
;--------------------------------------------------------------------
; used by BatteryPowerMonitor
; all variables should be within single RAM page
BatteryPowerMonitorFlag         EQU     0x1E5
_NotifyOnLowBattery             EQU     0x0
_NotifyOnLowBatteryDone         EQU     0x1
BatteryLevelLow                 EQU     0x1E6
BatteryLevelMinOk               EQU     0x1E7
;--------------------------------------------------------------------
; used by ME_BatteryMonitor
; all variables should be within single RAM page
ME_BatteryMonitorFlag           EQU     0x1E8
_NotifyOnLowME_Battery          EQU     0x0
_NotifyOnLowME_BatteryDone      EQU     0x1
ME_BatteryLevelLow              EQU     0x1E9
ME_BatteryLevelMinOk            EQU     0x1EA

;--------------------------------------------------------------------
; used by EnvTemperatureMonitor
; all variables should be within single RAM page
EnvTemperatureMonitorFlag       EQU     0x1EB
_NotifyOnLowEnvTemperature      EQU     0x0
_NotifyOnLowEnvTemperatureDone  EQU     0x1
_NotifyOnHighEnvTemperature     EQU     0x2
_NotifyOnHighEnvTemperatureDone EQU     0x3
TemperatureThresholdLow         EQU     0x1EC
TemperatureThresholdHigh        EQU     0x1ED
TemperatureDelta                EQU     0x1EE
EnvTemperature                  EQU     0x1EF

;--------------------------------------------------------------------
; used by CriticalError
ErrorCodePrev                   EQU     0x1F0

;--------------------------------------------------------------------
CharTemp1                       EQU     0x1F1
CharTemp2                       EQU     0x1F2
;--------------------------------------------------------------------
; used by ProcessUser
AlarmSensorFlags                EQU     0x1F3
_Sensor0_Enabled                EQU     0x0
_Sensor1_Enabled                EQU     0x1
_Sensor2_Enabled                EQU     0x2
_Sensor0_Event                  EQU     0x3
_Sensor1_Event                  EQU     0x4
_Sensor2_Event                  EQU     0x5
_AllowButtonDisarm              EQU     0x6

AlarmSensorFlags1               EQU     0x1F4
_Sensor0_ActiveLevel            EQU     0x0
_Sensor1_ActiveLevel            EQU     0x1
_Sensor2_ActiveLevel            EQU     0x2

AlarmMessageFlags               EQU     0x1F5
_ActivateAlarmSMS0              EQU     0x0
_ActivateAlarmSMS1              EQU     0x1
_ActivateAlarmSMS2              EQU     0x2
_AlarmSMS0_Sent                 EQU     0x3
_AlarmSMS1_Sent                 EQU     0x4
_AlarmSMS2_Sent                 EQU     0x5

;--------------------------------------------------------------------
ReportNumberLength              EQU     0x1F6
CMGS_MessageLength              EQU     0x1F7

;--------------------------------------------------------------------
ME_BatteryChargeLevel           EQU     0x1F8

Sensor0_AlarmDelay              EQU     0x1F9
ActivationDelay                 EQU     0x1FA

;--------------------------------------------------------------------
; used by EEPROM write routine
PollCounter                     EQU     0x1FB

;--------------------------------------------------------------------
PDU_DecodeTemp                  EQU     0x1FC
;--------------------------------------------------------------------
; used by PutByteToTX_Queue
QTX_KeepWREG                    EQU     0x1FD   ; any page
; used by GetByteFromTX_Queue
TX_Temp                         EQU     0x1FE   ; any page
; used by PutByteToTTX_Queue
TTX_Temp                        EQU     temp    ; any page

;--------------------------------------------------------------------
ParameterType                   EQU     0x1FF

;--------------------------------------------------------------------
V_Batt_NC_CurrentH              EQU     0x200
V_Batt_NC_CurrentL              EQU     0x201
V_Batt_NC_PrevH                 EQU     0x202
V_Batt_NC_PrevL                 EQU     0x203

;--------------------------------------------------------------------
TTX_DataBuffer                  EQU     0x204   ; any page, also used by bootloader
;TTX_DataBufferEnd              EQU     0x27F
TTX_DataBufferEnd               EQU     0x237   ; for NotifyTimeTableTemp
_TTX_DataBufferLength           EQU     TTX_DataBufferEnd-TTX_DataBuffer+1      ;

TX_DataBuffer                   EQU     0x280   ; 
TX_DataBufferEnd                EQU     0x3AF   ; adjust this if needed
_TX_DataBufferLength            EQU     TX_DataBufferEnd-TX_DataBuffer+1        ; D'304'

RX_DataBuffer                   EQU     TX_DataBufferEnd+1
RX_DataBufferEnd                EQU     0x4CF
_RX_DataBufferLength            EQU     RX_DataBufferEnd-RX_DataBuffer+1        ;

;--------------------------------------------------------------------
SMS_SenderNumber                EQU     0x4D0
_SMS_SenderNumberLength         EQU     D'16'
CallingPartyNumberBuffer        EQU     0x4E0
_CallingPartyNumberBufferLength EQU     D'16'
SMS_ServCenterNumber            EQU     0x4F0   ; char buffer
_SMS_ServCenterNumberLength     EQU     D'16'

;--------------------------------------------------------------------
PDU_BinaryDataBuffer            EQU     0x500
_PDU_BinaryDataBufferLength     EQU     D'256'

;--------------------------------------------------------------------
TerminalTextBuffer              EQU     0x500
_TerminalTextBufferLength       EQU     D'64'

;--------------------------------------------------------------------
; RAM copy of TimeTable for operations
; length is _NumberOfTimeTableEntries*3=D'72'
NotifyTimeTable                 EQU     0x238

; should be in page 0
dd_Value                        EQU     QuoteCount
hh_Value                        EQU     DelayValueH
mm_Value                        EQU     DelayValueL

NotifyTempChar                  EQU     DSSIGN          ; for config
NotifyTimeTableFree             EQU     PNR_TempChar
hh_Value1                       EQU     InterruptDS1820_Temp
mm_Value1                       EQU     DSMAG

