;--------------------------------------------------------------------
; Memory locations definitions

BASERAM                 EQU     0x00

temp                    EQU     BASERAM+0x00

DelayVal01              EQU     BASERAM+0x01
DelayVal02              EQU     BASERAM+0x02
;--------------------------------------------------------------------
TX1_DataPointerH        EQU     BASERAM+0x03
TX1_DataPointerL        EQU     BASERAM+0x04
TX1_ByteCounterH        EQU     BASERAM+0x05
TX1_ByteCounterL        EQU     BASERAM+0x06

RX1_DataPointerH        EQU     BASERAM+0x07
RX1_DataPointerL        EQU     BASERAM+0x08
RX1_ByteCounterH        EQU     BASERAM+0x09
RX1_ByteCounterL        EQU     BASERAM+0x0A

TX2_DataPointerH        EQU     BASERAM+0x0B
TX2_DataPointerL        EQU     BASERAM+0x0C
TX2_ByteCounterH        EQU     BASERAM+0x0D
TX2_ByteCounterL        EQU     BASERAM+0x0E

RX2_DataPointerH        EQU     BASERAM+0x0F
RX2_DataPointerL        EQU     BASERAM+0x10
RX2_ByteCounterH        EQU     BASERAM+0x11
RX2_ByteCounterL        EQU     BASERAM+0x12

;--------------------------------------------------------------------
Flag                    EQU     BASERAM+0x13
_InterruptsEnabled      EQU     0x0
_RX1_Error              EQU     0x1
_RX2_Error              EQU     0x2
_RX1_Performance        EQU     0x3
_Success                EQU     0x4
_Passed                 EQU     0x5
_RX2_Performance        EQU     0x6

ReceivedByte1           EQU     BASERAM+0x14
RX1_ErrorCode           EQU     BASERAM+0x15

WREG_TEMP               EQU     BASERAM+0x16    ;variable used for context saving 
STATUS_TEMP             EQU     BASERAM+0x17    ;variable used for context saving
BSR_TEMP                EQU     BASERAM+0x18    ;variable used for context saving

;--------------------------------------------------------------------
Int_KeepSTATUS          EQU     BASERAM+0x19
Int_KeepWREG            EQU     BASERAM+0x1A
Int_KeepBSR             EQU     BASERAM+0x1B
Int_KeepPCLATU          EQU     BASERAM+0x1C
Int_KeepPCLATH          EQU     BASERAM+0x1D
Int_KeepFSR2H           EQU     BASERAM+0x1E
Int_KeepFSR2L           EQU     BASERAM+0x1F

RXQ_Temp1               EQU     BASERAM+0x20

;--------------------------------------------------------------------
XmodemRetryCounter      EQU     BASERAM+0x21

TX1_Temp                EQU     BASERAM+0x22
QTX1_KeepWREG           EQU     BASERAM+0x23
KeepW1_Send             EQU     BASERAM+0x24

;--------------------------------------------------------------------
ME_ElapsedTimeG         EQU     BASERAM+0x25
ME_ElapsedTimeH         EQU     BASERAM+0x26
ME_ElapsedTimeL         EQU     BASERAM+0x27

ME_TimeoutG             EQU     BASERAM+0x28
ME_TimeoutH             EQU     BASERAM+0x29
ME_TimeoutL             EQU     BASERAM+0x2A

TimeoutG                EQU     BASERAM+0x2B
TimeoutH                EQU     BASERAM+0x2C
TimeoutL                EQU     BASERAM+0x2D

TempChar                EQU     BASERAM+0x2E
StringAddressH          EQU     BASERAM+0x2F
StringAddressL          EQU     BASERAM+0x30

;EE_AddressH            EQU     BASERAM+0x31
;EE_AddressL            EQU     BASERAM+0x32

StringNumber            EQU     BASERAM+0x33
GPN_KeepFSR2H           EQU     BASERAM+0x34
GPN_KeepFSR2L           EQU     BASERAM+0x35

;--------------------------------------------------------------------
ParameterType           EQU     BASERAM+0x36
ParameterLength         EQU     BASERAM+0x37
ByteCounter             EQU     BASERAM+0x38

Digit8                  EQU     BASERAM+0x39

StringLength            EQU     BASERAM+0x3A
HexValue                EQU     BASERAM+0x3B

;--------------------------------------------------------------------
SRAM_AddressG           EQU     BASERAM+0x3C
SRAM_AddressH           EQU     BASERAM+0x3D
SRAM_AddressL           EQU     BASERAM+0x3E
SRAM_Data               EQU     BASERAM+0x3F
SRAM_TestCounter        EQU     BASERAM+0x40
SRAM_DataV              EQU     BASERAM+0x41


;--------------------------------------------------------------------
ErrorCode:              EQU     BASERAM+0x42

;--------------------------------------------------------------------
EE_Data                 EQU     BASERAM+0x43
iEE_AddressH            EQU     BASERAM+0x44
iEE_AddressL            EQU     BASERAM+0x45

;--------------------------------------------------------------------
ModemData               EQU     BASERAM+0x46

;--------------------------------------------------------------------
RelayNumber             EQU     BASERAM+0x47
SelectedRelay           EQU     BASERAM+0x48
Offset                  EQU     BASERAM+0x49
ByteNumber              EQU     BASERAM+0x4A

;--------------------------------------------------------------------
RelayNumberTest         EQU     BASERAM+0x4B
FailuresCounter         EQU     BASERAM+0x4C
SuccessesCounter        EQU     BASERAM+0x4D

;--------------------------------------------------------------------
; used by Bin2BCD
BinH                    EQU     BASERAM+0x4E
BinL                    EQU     BASERAM+0x4F
bin1                    EQU     BASERAM+0x50
bin2                    EQU     BASERAM+0x51
bcd1                    EQU     BASERAM+0x52
bcd2                    EQU     BASERAM+0x53
bcd3                    EQU     BASERAM+0x54

;--------------------------------------------------------------------
PasswordAttemptRetries  EQU     BASERAM+0x55

StatusLED_State         EQU     BASERAM+0x56
StatusLED_StatePrev     EQU     BASERAM+0x57

StatusLED_TimeoutG      EQU     BASERAM+0x58
StatusLED_TimeoutH      EQU     BASERAM+0x59
StatusLED_TimeoutL      EQU     BASERAM+0x5A

StatusLED_ElapsedTimeG  EQU     BASERAM+0x5B
StatusLED_ElapsedTimeH  EQU     BASERAM+0x5C
StatusLED_ElapsedTimeL  EQU     BASERAM+0x5D

;--------------------------------------------------------------------
SensorNumber            EQU     BASERAM+0x5E
SensorAction            EQU     BASERAM+0x5F

;--------------------------------------------------------------------
BitMask                 EQU     BASERAM+0x60

RX1_Temp                EQU     BASERAM+0x61

;--------------------------------------------------------------------
LocalProcessState       EQU     BASERAM+0x62
LocalProcessStatePrev   EQU     BASERAM+0x63
ProcessLocOffsetL       EQU     BASERAM+0x64
ProcessLocOffsetH       EQU     BASERAM+0x65

;--------------------------------------------------------------------
PasswordBuffer          EQU     BASERAM+0x70    ; 8 bytes
;--------------------------------------------------------------------
ReenterPasswordBuffer   EQU     BASERAM+0x80    ; 8 bytes

;--------------------------------------------------------------------
ER_DataCounterG         EQU     BASERAM+0x90
ER_DataCounterH         EQU     BASERAM+0x91
ER_DataCounterL         EQU     BASERAM+0x92

ER_DataPointerG         EQU     BASERAM+0x93
ER_DataPointerH         EQU     BASERAM+0x94
ER_DataPointerL         EQU     BASERAM+0x95

ER_KeepWREG             EQU     BASERAM+0x96

;--------------------------------------------------------------------
ModemProcessState       EQU     BASERAM+0x97
ModemProcessStatePrev   EQU     BASERAM+0x98
ProcessMdmOffsetH       EQU     BASERAM+0x99
ProcessMdmOffsetL       EQU     BASERAM+0x9A

CommandNumber           EQU     BASERAM+0x9B
ExpectOK_Pointer        EQU     BASERAM+0x9C
KeepW_01                EQU     BASERAM+0x9D    ; any page

;--------------------------------------------------------------------
ModemFlags              EQU     BASERAM+0x9E
_ResponseReceived       EQU     0x0
_RingDetected           EQU     0x1
_AnswerNeeded           EQU     0x2

;--------------------------------------------------------------------
ModemTimeoutG           EQU     BASERAM+0x9F
ModemTimeoutH           EQU     BASERAM+0xA0
ModemTimeoutL           EQU     BASERAM+0xA1

ModemElapsedTimeG       EQU     BASERAM+0xA2
ModemElapsedTimeH       EQU     BASERAM+0xA3
ModemElapsedTimeL       EQU     BASERAM+0xA4

OffsetL                 EQU     BASERAM+0xA5
MTX_KeepWREG            EQU     BASERAM+0xA6
MTX_ByteCounterH        EQU     BASERAM+0xA7
MTX_ByteCounterL        EQU     BASERAM+0xA8
MTX_DataPointerH        EQU     BASERAM+0xA9
MTX_DataPointerL        EQU     BASERAM+0xAA
MTX_Temp                EQU     BASERAM+0xAB

MRX_ByteCounterH        EQU     BASERAM+0xAC
MRX_ByteCounterL        EQU     BASERAM+0xAD
MRX_DataPointerH        EQU     BASERAM+0xAE
MRX_DataPointerL        EQU     BASERAM+0xAF
MRX_KeepWREG            EQU     BASERAM+0xB0
MRX_Temp                EQU     BASERAM+0xB1

;--------------------------------------------------------------------
SensorNumberTemp        EQU     BASERAM+0xB2
SensorNumberTemp2       EQU     BASERAM+0xB3
temp1                   EQU     BASERAM+0xB4

RingsCounter            EQU     BASERAM+0xB5
ExpectRingStatus        EQU     BASERAM+0xB6
ExpectRingTemp          EQU     BASERAM+0xB7

;--------------------------------------------------------------------
ReceivedByte2           EQU     BASERAM+0xB8
RX2_ErrorCode           EQU     BASERAM+0xB9
;RX2_Temp                EQU    BASERAM+0xNN

;--------------------------------------------------------------------
EC_State                EQU     BASERAM+0xBA
EC_CharOffset           EQU     BASERAM+0xBB
StringBuffer            EQU     BASERAM+0xBC
StringBufferEnd         EQU     BASERAM+0xC5
_StringBufferLength     EQU     StringBufferEnd-StringBuffer
EC_TempChar             EQU     BASERAM+0xC6
EC_Offset               EQU     BASERAM+0xC7
ModemPauseStateToKeep   EQU     BASERAM+0xC8    ; any page

;--------------------------------------------------------------------
CMD_RDR_ByteCounter     EQU     BASERAM+0xC9
CMD_TempChar            EQU     BASERAM+0xCA
CMD_OutputDevice        EQU     BASERAM+0xCB
CMD_RDR_KeepFSR1H       EQU     BASERAM+0xCC
CMD_RDR_KeepFSR1L       EQU     BASERAM+0xCD
CMD_TempChar1           EQU     BASERAM+0xCE

;--------------------------------------------------------------------
ModemProcessFlags       EQU     BASERAM+0xCF
_InitiateOutgoingCall   EQU     0x0

;--------------------------------------------------------------------
ExpectBusyTemp          EQU     ExpectRingTemp
ExpectNoDialtoneTemp    EQU     ExpectRingTemp
ExpectBusyStatus        EQU     BASERAM+0xD0
ExpectNoCarrierStatus   EQU     BASERAM+0xD1
ExpectNoDialtoneStatus  EQU     BASERAM+0xD2

ExpectOK_FromSEB_Pointer EQU     BASERAM+0xD3
ExpectPassStringStatus  EQU     BASERAM+0xD4
ExpectPassStringTemp    EQU     ExpectRingTemp

;--------------------------------------------------------------------
MTX_KeepFSR2H           EQU     BASERAM+0xD5    ; any page
MTX_KeepFSR2L           EQU     BASERAM+0xD6    ; any page

;--------------------------------------------------------------------
ExpectNoCarrierTemp     EQU     BASERAM+0xD7
;--------------------------------------------------------------------
ExpectET_Status         EQU     BASERAM+0xD8
ExpectET_Temp           EQU     BASERAM+0xD9

;--------------------------------------------------------------------
CMD_Flags               EQU     BASERAM+0xDA
_CMD_Transparent        EQU     0x0

;--------------------------------------------------------------------
DialoutRetries          EQU     BASERAM+0xDB

;--------------------------------------------------------------------
ExpectPasswordStatus            EQU     BASERAM+0xDC
ExpectPasswordStatusTemp        EQU     BASERAM+0xDD

;--------------------------------------------------------------------
XmodemProcessState      EQU     BASERAM+0xDE
;--------------------------------------------------------------------
XmodemTempChar          EQU     BASERAM+0xDF
XmodemBlockNumber       EQU     BASERAM+0xE0
XmodemChecksum          EQU     BASERAM+0xE1
XmodemByteCounter       EQU     BASERAM+0xE2
XmodemBufferAddrH       EQU     BASERAM+0xE3
XmodemBufferAddrL       EQU     BASERAM+0xE4
XmodemBlockNumberPrev   EQU     BASERAM+0xE5

;--------------------------------------------------------------------
; used by bldr.asm
AddressG                EQU     BASERAM+0xE6
AddressH                EQU     BASERAM+0xE7
AddressL                EQU     BASERAM+0xE8
BlockNumberH            EQU     BASERAM+0xE9
BlockNumberL            EQU     BASERAM+0xEA

BldrKeepFSR2H           EQU     BASERAM+0xC00   ; any page
BldrKeepFSR2L           EQU     BASERAM+0xC01   ; any page
WriteEnableFlag         EQU     BASERAM+0xC02   ; any page
CounterH                EQU     BASERAM+0xC03   ; any page
CounterL                EQU     BASERAM+0xC04   ; any page

;--------------------------------------------------------------------
InputPortsArea          EQU     BASERAM+0xE8
; 4 bytes for main board
; 4 bytes for ext. board
; 
RelayRegisterArea       EQU     BASERAM+0xF0
;RelayRegister0         EQU     RelayRegisterArea
;RelayRegister1         EQU     RelayRegisterArea+1     ; main board
;RelayRegister2         EQU     RelayRegisterArea+2
;RelayRegister3         EQU     RelayRegisterArea+3
;RelayRegister4         EQU     RelayRegisterArea+4     ; ext.board
;RelayRegister5         EQU     RelayRegisterArea+5
;RelayRegister6         EQU     RelayRegisterArea+6
;RelayRegister7         EQU     RelayRegisterArea+7

TempCounter             EQU     BASERAM+0xF8

RXQ_Temp2               EQU     BASERAM+0xF9            ; any page
QTX2_KeepWREG           EQU     BASERAM+0xFA            ; any page
KeepW2_Send             EQU     BASERAM+0xFB
RX2_Temp                EQU     BASERAM+0xFC
TX2_Temp                EQU     BASERAM+0xFD
QTX2_Temp               EQU     BASERAM+0xFE

;--------------------------------------------------------------------
KeepSPBRG               EQU     BASERAM+0xFF            ; any page

;--------------------------------------------------------------------
TX1_DataBuffer          EQU     BASERAM+0x100
TX1_DataBufferEnd       EQU     BASERAM+0x1FF
_TX1_DataBufferLength   EQU     TX1_DataBufferEnd-TX1_DataBuffer+1

RX1_DataBuffer          EQU     BASERAM+0x200
RX1_DataBufferEnd       EQU     BASERAM+0x2FF
_RX1_DataBufferLength   EQU     RX1_DataBufferEnd-RX1_DataBuffer+1

TX2_DataBuffer          EQU     BASERAM+0x300
TX2_DataBufferEnd       EQU     BASERAM+0x4FF
_TX2_DataBufferLength   EQU     TX2_DataBufferEnd-TX2_DataBuffer+1

RX2_DataBuffer          EQU     BASERAM+0x500
RX2_DataBufferEnd       EQU     BASERAM+0x5FF
_RX2_DataBufferLength   EQU     RX2_DataBufferEnd-RX2_DataBuffer+1

;--------------------------------------------------------------------
TerminalTextBuffer              EQU     0x600
_TerminalTextBufferLength       EQU     D'64'

;--------------------------------------------------------------------
CurrentSensorStateBuffer        EQU     0x680   ; 4 bytes for 32 channels
PrevSensorStateBuffer           EQU     0x688   ; 4 bytes for 32 channels
SensorActionArea                EQU     0x690   ; 32 bytes - one byte for each sensor
SensorResultFlags               EQU     0x6B0   ; 32 bytes - one byte for each sensor
SensorDiffFlags                 EQU     0x6D0   ; 4 bytes for 32 channels

;--------------------------------------------------------------------
SensorCounters                  EQU     0x700   ; 32 bytes

;--------------------------------------------------------------------
MTX_DataBuffer                  EQU     0x800   ; 
MTX_DataBufferEnd               EQU     0x8FF   ; adjust this if needed
_MTX_DataBufferLength           EQU     MTX_DataBufferEnd-MTX_DataBuffer+1      ; D'304'
MRX_DataBuffer                  EQU     MTX_DataBufferEnd+1
MRX_DataBufferEnd               EQU     0x9FF
_MRX_DataBufferLength           EQU     MRX_DataBufferEnd-MRX_DataBuffer+1      ;

;--------------------------------------------------------------------
CommandStringBuffer             EQU     0xA00
CommandStringBufferEnd          EQU     CommandStringBuffer+D'78' ; 0x9FE   ; !
_CommandStringBufferLength      EQU     CommandStringBufferEnd-CommandStringBuffer+1

;--------------------------------------------------------------------
XmodemReadBuffer                EQU     0xB00   ; 128 bytes

; 0xC00..0xCFF - reserved for variables
KeepEE_AddressH                 EQU     0xC00
KeepEE_AddressL                 EQU     0xC01
CurrentOperationMode            EQU     0xC02
