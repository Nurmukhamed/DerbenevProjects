#if !PIC16F648A
	ERROR	"Not supported PIC"
#else
BASERAM			EQU	0x20
; 20..7Fh
#endif
; port mirror variables 
RAMportA                EQU     BASERAM+0x00	; Memory register for PortA
RAMportB                EQU     BASERAM+0x01	; Memory register for PortB
KeepW                   EQU     BASERAM+0x02

temp                    EQU     BASERAM+0x03

#if 1
; used by HW RX/TX support
RX_Buffer               EQU     0xA0
_RX_BufferLength        EQU     0xFF-RX_Buffer+1
TX_Buffer               EQU     0x50
_TX_BufferLength        EQU     0x6F-TX_Buffer+1
RX_ByteCounter          EQU     BASERAM+0x04
TX_ByteCounter          EQU     BASERAM+0x05
RX_DataPointer          EQU     BASERAM+0x06
TX_DataPointer          EQU     BASERAM+0x07
#endif

; used by terminal software
DataSetAddrH            EQU     BASERAM+0x08
DataSetAddrL            EQU     BASERAM+0x09
DataSetLength           EQU     BASERAM+0x0A
Offset			EQU     BASERAM+0x0B
ByteCounter             EQU     BASERAM+0x0C

TimeoutG                EQU     BASERAM+0x0D
TimeoutH                EQU     BASERAM+0x0E
TimeoutL                EQU     BASERAM+0x0F

ElapsedTimeG            EQU     BASERAM+0x10
ElapsedTimeH            EQU     BASERAM+0x11
ElapsedTimeL            EQU     BASERAM+0x12

;--------------------------------------------------------------------
RX_TempChar             EQU     BASERAM+0x13
TempChar                EQU     BASERAM+0x14

DelayVal01              EQU     BASERAM+0x15
DelayVal02              EQU     BASERAM+0x16

Flag                    EQU     BASERAM+0x17
_TRX_PortState          EQU     0x0
_TRX_PortStatePrev      EQU     0x1

DropoutTimeH            EQU     BASERAM+0x18
DropoutTimeL            EQU     BASERAM+0x19

TempCount               EQU     BASERAM+0x1A
CurrentDigit            EQU     BASERAM+0x1B

ActLED_State            EQU     BASERAM+0x1C
_ActLED_Off             EQU     0x0
_ActLED_ME_NotConnected EQU     0x1
_ActLED_Ready           EQU     0x2
_ActLED_WaitForNumber   EQU     0x3
_ActLED_Talk            EQU     0x4
_ActLED_Busy            EQU     0x5
_ActLED_Error           EQU     0x6
_MaxActLED_State        EQU     0x07

ActLED_TimeoutG         EQU     BASERAM+0x1D
ActLED_TimeoutH         EQU     BASERAM+0x1E
ActLED_TimeoutL         EQU     BASERAM+0x1F
ActLED_ElapsedTimeG     EQU     BASERAM+0x20
ActLED_ElapsedTimeH     EQU     BASERAM+0x21
ActLED_ElapsedTimeL     EQU     BASERAM+0x22

temp1                   EQU     BASERAM+0x23
MyPCLATH                EQU     BASERAM+0x24
ActLED_StatePrev        EQU     BASERAM+0x25

ME_ProcessState         EQU     BASERAM+0x26

;DATA00                  EQU     BASERAM+0x03
;DATA01                  EQU     BASERAM+0x04
;DATA02                  EQU     BASERAM+0x05

;--------------------------------------------------------------------
#if 0
Offset                  EQU     BASERAM+0x06

Flag                    EQU     BASERAM+0x07
_Parity                 EQU     0x0    ; do not change
_Success                EQU     0x1
_DTMF_Dial              EQU     0x1
_EnableTone             EQU     0x2
_CheckDigitTimeout      EQU     0x3
_CheckFor8              EQU     0x4
_ReadPacketNumber       EQU     0x5
_FlashLED               EQU     0x6
_NoDataCompare          EQU     0x7

DelayTemp1              EQU     BASERAM+0x08
DelayTemp2              EQU     BASERAM+0x09
DelayTemp3              EQU     BASERAM+0x0A

TempChar                EQU     BASERAM+0x0B
RX_TempChar             EQU     BASERAM+0x0C

; communication variables
PacketNumberW           EQU     BASERAM+0x0D
PacketNumberR           EQU     BASERAM+0x0E
ChecksumW               EQU     BASERAM+0x0F
ChecksumR               EQU     BASERAM+0x10

TimeoutG                EQU     BASERAM+0x11
TimeoutH                EQU     BASERAM+0x12
TimeoutL                EQU     BASERAM+0x13

ElapsedTimeH            EQU     BASERAM+0x14
ElapsedTimeL            EQU     BASERAM+0x15
ElapsedTimeG            EQU     BASERAM+0x16

TxData                  EQU     BASERAM+0x17

State                   EQU     BASERAM+0x19

TempCount               EQU     BASERAM+0x1A
CurrentDigit            EQU     BASERAM+0x1B
DigitsCounter           EQU     BASERAM+0x1C
WaitCounter             EQU     BASERAM+0x1D

FlashCountH             EQU     BASERAM+0x1E
FlashCountL             EQU     BASERAM+0x1F

DataSetAddrH            EQU     BASERAM+0x20
DataSetAddrL            EQU     BASERAM+0x21
DataSetLength           EQU     BASERAM+0x22
ByteCounter             EQU     BASERAM+0x23
DataTemp                EQU     BASERAM+0x24
InitConnectionCounter   EQU     BASERAM+0x25

RT_TalkTimeCounterL     EQU     BASERAM+0x26
RT_TalkTimeCounterH     EQU     BASERAM+0x27
TalkTimeCounterL        EQU     BASERAM+0x28
TalkTimeCounterH        EQU     BASERAM+0x29
EE_AddressL             EQU     BASERAM+0x2A
EE_Command              EQU     BASERAM+0x2B
EE_DataH                EQU     BASERAM+0x2C
EE_DataL                EQU     BASERAM+0x2D

HexValue                EQU     BASERAM+0x2F     ; used by CriticalError
SelectionChar           EQU    HexValue

; used by Bin2BCD
bin1                    EQU     RT_TalkTimeCounterL
bin2                    EQU     RT_TalkTimeCounterH
bcd1                    EQU     EE_DataH
bcd2                    EQU     EE_DataL
bcd3                    EQU     EE_Command

#if 0
NumberBuffer            EQU     BASERAM+0x30
; for 7+3 digits
_NumberBufferLength     EQU     D'10'	; do not change
nGSM_PR0                EQU     BASERAM+0x3A
nGSM_PR1                EQU     BASERAM+0x3B
nGSM_PR2                EQU     BASERAM+0x3C
#endif

DiallingPrefixLength    EQU     BASERAM+0x3D
DataLength              EQU     BASERAM+0x3E
CurrentFSR              EQU     BASERAM+0x3F

EE_Buffer               EQU     BASERAM+0x40
EE_BufferEnd            EQU     EE_Buffer+0x0F
; GSM provider number as chars
GSM_PR0                 EQU     EE_Buffer+4
GSM_PR1                 EQU     EE_Buffer+5
GSM_PR2                 EQU     EE_Buffer+6
DiallingPrefix          EQU     EE_Buffer+7
DiallingPrefixEnd       EQU     EE_Buffer+0xD
LogFlag                 EQU     EE_Buffer+0xF
_DoLogging              EQU     0x0
_ME_Log                 EQU     0x1
_ProviderRestricted     EQU     0x4
_UseTermination         EQU     0x5
_TermCode               EQU     0x6	; 0=='*', 1=='#'
_DirectDial             EQU     0x7

DialNumberBuffer        EQU     BASERAM+0x50
DialNumberBufferEnd     EQU     DialNumberBuffer+0x0E

; in page 01
Flag1                   EQU     BASERAM+0x00
_LastCallMade           EQU     0x0
IntervalCounter         EQU     BASERAM+0x01
ShortTimeCallCounter    EQU     BASERAM+0x02
#endif
