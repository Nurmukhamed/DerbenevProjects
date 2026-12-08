#if PIC18F252
#define                 BASERAM 0x00
#else
    ERROR   "Verify PIC type"
#endif
;--------------------------------------------------------------------

RAM_ChecksumH           EQU BASERAM+0x00
RAM_ChecksumL           EQU BASERAM+0x01

ErrorCode               EQU BASERAM+0x02

;--------------------------------------------------------------------
PCF_Address             EQU BASERAM+0x03
PCF_Data                EQU BASERAM+0x04
PCF_Command             EQU BASERAM+0x05
ByteCounter             EQU BASERAM+0x06

SecondsRT               EQU BASERAM+0x07
Seconds                 EQU BASERAM+0x08
Minutes                 EQU BASERAM+0x09
Hours                   EQU BASERAM+0x0A
Years                   EQU BASERAM+0x0B

OldSeconds              EQU BASERAM+0x0C
OldMinutes              EQU BASERAM+0x0D

Flag                    EQU BASERAM+0x0E
_SecondsChanged         EQU 0x0
_MinutesChanged         EQU 0x1
_Success                EQU 0x2
_RX_Error               EQU 0x3
_RX_Performance         EQU 0x4
_TimeEventActive        EQU 0x5

;--------------------------------------------------------------------
DS1820_BitCounter       EQU BASERAM+0x0F
DS1820_Command          EQU BASERAM+0x10

DSMAG                   EQU BASERAM+0x11
DSSIGN                  EQU BASERAM+0x12

DS1820_ReadData         EQU BASERAM+0x13

HexValue                EQU BASERAM+0x14

EnvTemperatureI         EQU BASERAM+0x15
EnvTemperatureD         EQU BASERAM+0x16

Offset                  EQU BASERAM+0x17
DataSetAddrH            EQU BASERAM+0x18
DataSetAddrL            EQU BASERAM+0x19

SensorPresenseFlag      EQU BASERAM+0x1A
_FirstEntry             EQU 0x0

;--------------------------------------------------------------------
EE_AddressH             EQU BASERAM+0x1B
EE_AddressL             EQU BASERAM+0x1C
EE_DataL                EQU BASERAM+0x1D
EE_Command              EQU BASERAM+0x1E
PollCounter             EQU BASERAM+0x1F

;--------------------------------------------------------------------
ActLED_State            EQU BASERAM+0x20
ActLED_StatePrev        EQU BASERAM+0x21
ActLED_ElapsedTimeG     EQU BASERAM+0x22
ActLED_ElapsedTimeH     EQU BASERAM+0x23
ActLED_ElapsedTimeL     EQU BASERAM+0x24
ActLED_TimeoutG         EQU BASERAM+0x25
ActLED_TimeoutH         EQU BASERAM+0x26
ActLED_TimeoutL         EQU BASERAM+0x27

TX_DataPointerH         EQU BASERAM+0x28
TX_DataPointerL         EQU BASERAM+0x29
TX_ByteCounterH         EQU BASERAM+0x2A
TX_ByteCounterL         EQU BASERAM+0x2B
RX_DataPointerH         EQU BASERAM+0x2C
RX_DataPointerL         EQU BASERAM+0x2D
RX_ByteCounterH         EQU BASERAM+0x2E
RX_ByteCounterL         EQU BASERAM+0x2F

;--------------------------------------------------------------------
DelayVal01              EQU     BASERAM+0x30
DelayVal02              EQU     BASERAM+0x31

;--------------------------------------------------------------------
RXQ_Temp                EQU BASERAM+0x33

TimeoutG                EQU BASERAM+0x34
TimeoutH                EQU BASERAM+0x35
TimeoutL                EQU BASERAM+0x36

TX_Temp                 EQU BASERAM+0x37
RX_Temp                 EQU BASERAM+0x38
KeepW_Send              EQU BASERAM+0x39
QTX_KeepWREG            EQU BASERAM+0x3A
RX_ErrorCode            EQU BASERAM+0x3B
ReceivedByte            EQU BASERAM+0x3C

ME_TimeoutG             EQU BASERAM+0x3D
ME_TimeoutH             EQU BASERAM+0x3E
ME_TimeoutL             EQU BASERAM+0x3F
ME_ElapsedTimeG         EQU BASERAM+0x40
ME_ElapsedTimeH         EQU BASERAM+0x41
ME_ElapsedTimeL         EQU BASERAM+0x42

;--------------------------------------------------------------------
CMD_RDR_ByteCounter     EQU BASERAM+0x43
CMD_RDR_KeepFSR1H       EQU BASERAM+0x44
CMD_RDR_KeepFSR1L       EQU BASERAM+0x45
TempChar                EQU BASERAM+0x46
CMD_TempChar            EQU BASERAM+0x47
EE_Verify               EQU BASERAM+0x48

;--------------------------------------------------------------------
DelayValueH             EQU BASERAM+0x49
DelayValueL             EQU BASERAM+0x4A

;--------------------------------------------------------------------
EnvKeepFSR1H            EQU BASERAM+0x4B
EnvKeepFSR1L            EQU BASERAM+0x4C

;--------------------------------------------------------------------
EnvKeepFSR2H            EQU BASERAM+0x4D
EnvKeepFSR2L            EQU BASERAM+0x4E

;--------------------------------------------------------------------
temp                    EQU BASERAM+0x4F
FlashCounter            EQU BASERAM+0x50

;--------------------------------------------------------------------
PCF_Retries             EQU BASERAM+0x51

;--------------------------------------------------------------------
RT_MinutesPrev          EQU BASERAM+0x52

;--------------------------------------------------------------------
StringAddressH          EQU BASERAM+0x53
StringAddressL          EQU BASERAM+0x54
StringNumber            EQU BASERAM+0x55
GPN_KeepFSR2H           EQU BASERAM+0x56
GPN_KeepFSR2L           EQU BASERAM+0x57
ParameterType           EQU BASERAM+0x58
ParameterLength         EQU BASERAM+0x59

;--------------------------------------------------------------------
;iEE_AddressH            EQU BASERAM+0x5A
iEE_AddressL            EQU BASERAM+0x5B
iEE_Address             EQU iEE_AddressL
EE_Data                 EQU BASERAM+0x5D

;--------------------------------------------------------------------
Digit8                  EQU BASERAM+0x5E
StringLength            EQU BASERAM+0x5F

;--------------------------------------------------------------------
NewTimeHH               EQU BASERAM+0x60
NewTimeMM               EQU BASERAM+0x61
NewTimeSS               EQU BASERAM+0x62

;--------------------------------------------------------------------
NewDateYY               EQU BASERAM+0x63
NewDateMM               EQU BASERAM+0x64
NewDateDD               EQU BASERAM+0x65

PCF_Days                EQU BASERAM+0x66
PCF_Months              EQU BASERAM+0x67
PCF_Years               EQU BASERAM+0x68
Days                    EQU BASERAM+0x69
Months                  EQU BASERAM+0x6A

;--------------------------------------------------------------------
S0_DSSIGN               EQU BASERAM+0x6B
S0_DSMAG                EQU BASERAM+0x6C
S1_DSSIGN               EQU BASERAM+0x6D
S1_DSMAG                EQU BASERAM+0x6E

;--------------------------------------------------------------------
TempCounterH            EQU BASERAM+0x6F
TempCounterL            EQU BASERAM+0x70
LogCounterH             EQU BASERAM+0x71
LogCounterL             EQU BASERAM+0x72

;--------------------------------------------------------------------
Int_KeepFSR2H           EQU BASERAM+0xD0
Int_KeepFSR2L           EQU BASERAM+0xD1
Int_KeepPCLATH          EQU BASERAM+0xD2
Int_KeepPCLATU          EQU BASERAM+0xD3
Int_KeepBSR             EQU BASERAM+0xD4
Int_KeepWREG            EQU BASERAM+0xD5
Int_KeepSTATUS          EQU BASERAM+0xD6

PCF_KeepWreg            EQU BASERAM+0xD7

;--------------------------------------------------------------------
EnvTemperatureText      EQU BASERAM+0xE0    ; ??? bytes

TerminalTextBuffer          EQU 0x100
TerminalTextBufferEnd       EQU 0x1FE
_TerminalTextBufferLength   EQU (TerminalTextBufferEnd-TerminalTextBuffer+1)


;--------------------------------------------------------------------
RX_DataBuffer           EQU     0x200
RX_DataBufferEnd        EQU     0x2FF
_RX_DataBufferLength    EQU     (RX_DataBufferEnd-RX_DataBuffer+1)

;--------------------------------------------------------------------
TX_DataBuffer           EQU     0x300
TX_DataBufferEnd        EQU     0x3FF
_TX_DataBufferLength    EQU     (TX_DataBufferEnd-TX_DataBuffer+1)

;--------------------------------------------------------------------
CommandStringBuffer             EQU     0x400
CommandStringBufferEnd          EQU     0x4FE
_CommandStringBufferLength      EQU     (CommandStringBufferEnd-CommandStringBuffer+1)

