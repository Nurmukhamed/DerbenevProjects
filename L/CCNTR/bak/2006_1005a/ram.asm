#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM                 EQU     0x20
#endif

;--------------------------------------------------------------------

RAMportA                EQU     BASERAM+0x01
RAMportB                EQU     BASERAM+0x02
RAMportC                EQU     BASERAM+0x03

ActLED_State            EQU     BASERAM+0x04

ActLED_TimeoutG         EQU     BASERAM+0x05
ActLED_TimeoutH         EQU     BASERAM+0x06
ActLED_TimeoutL         EQU     BASERAM+0x07

ActLED_ElapsedTimeG     EQU     BASERAM+0x08
ActLED_ElapsedTimeH     EQU     BASERAM+0x09
ActLED_ElapsedTimeL     EQU     BASERAM+0x0A

ActLED_StatePrev        EQU     BASERAM+0x0B

OffsetH                 EQU     BASERAM+0x0C
OffsetL                 EQU     BASERAM+0x0D

;--------------------------------------------------------------------
RT_CounterL             EQU     BASERAM+0x0E
RT_CounterH             EQU     BASERAM+0x0F

;--------------------------------------------------------------------
RX_ByteCounter          EQU     BASERAM+0x10
TX_ByteCounter          EQU     BASERAM+0x11
RX_DataPointer          EQU     BASERAM+0x12
TX_DataPointer          EQU     BASERAM+0x13

RX_ErrorCode            EQU     BASERAM+0x14

iTemp                   EQU     BASERAM+0x15

Flag                    EQU     BASERAM+0x16
_RX_Error               EQU     0x0
_Zero                   EQU     0x1

temp                    EQU     BASERAM+0x17
WREG_TEMP               EQU     BASERAM+0x18
STATUS_TEMP             EQU     BASERAM+0x19
PCLATH_TEMP             EQU     BASERAM+0x1A
IntKeepFSR              EQU     BASERAM+0x1B
ReceivedByte            EQU     BASERAM+0x1C

;--------------------------------------------------------------------
State                   EQU     BASERAM+0x1D
Offset                  EQU     BASERAM+0x1E

;--------------------------------------------------------------------
ElapsedTimeG            EQU     BASERAM+0x1F
ElapsedTimeH            EQU     BASERAM+0x20
ElapsedTimeL            EQU     BASERAM+0x21

TimeoutG                EQU     BASERAM+0x22
TimeoutH                EQU     BASERAM+0x23
TimeoutL                EQU     BASERAM+0x24

;--------------------------------------------------------------------
DelayVal01              EQU     BASERAM+0x25
DelayVal02              EQU     BASERAM+0x26

;--------------------------------------------------------------------
ObjectCounterG          EQU     BASERAM+0x27
ObjectCounterH          EQU     BASERAM+0x28
ObjectCounterL          EQU     BASERAM+0x29

;--------------------------------------------------------------------
DataPointer             EQU     BASERAM+0x2A
DataCounter             EQU     BASERAM+0x2B

DataSetAddrH            EQU     BASERAM+0x2C
DataSetAddrL            EQU     BASERAM+0x2D
DataSetLength           EQU     BASERAM+0x2E
ByteCounter             EQU     BASERAM+0x2F

TempChar                EQU     BASERAM+0x30

;--------------------------------------------------------------------
RT_SecondsValueL        EQU     BASERAM+0x31
RT_SecondsValueH        EQU     BASERAM+0x32
RT_SecondsValueG        EQU     BASERAM+0x33

HexValue                EQU     BASERAM+0x34
Data01                  EQU     BASERAM+0x35
Data02                  EQU     BASERAM+0x36
Data03                  EQU     BASERAM+0x37

;--------------------------------------------------------------------
BinG                    EQU     BASERAM+0x38
BinH                    EQU     BASERAM+0x39
BinL                    EQU     BASERAM+0x3A
bcd1                    EQU     BASERAM+0x3B
bcd2                    EQU     BASERAM+0x3C
bcd3                    EQU     BASERAM+0x3D
bcd4                    EQU     BASERAM+0x3E

temp1                   EQU     BASERAM+0x3F

;--------------------------------------------------------------------
Multiplicand            EQU     BASERAM+0x40    ; 2
Multiplier              EQU     BASERAM+0x42    ; 2
Product                 EQU     BASERAM+0x44    ; 4
Mul_Temp                EQU     BASERAM+0x48    ; 4

BitCount                EQU     TempChar

IntervalCounter         EQU     BASERAM+0x4C

;--------------------------------------------------------------------
SettingTimeH            EQU     BASERAM+0x4D    ;
SettingTimeL            EQU     BASERAM+0x4E

EventCounter            EQU     BASERAM+0x4F

ErrorCode               EQU     temp1

;--------------------------------------------------------------------
SettingTimeL            EQU     BASERAM+0x4E

;--------------------------------------------------------------------
ElapsedTimeG1           EQU     BASERAM+0x50
ElapsedTimeH1           EQU     BASERAM+0x51
ElapsedTimeL1           EQU     BASERAM+0x52
TimeoutG1               EQU     BASERAM+0x53
TimeoutH1               EQU     BASERAM+0x54
TimeoutL1               EQU     BASERAM+0x55

;--------------------------------------------------------------------
CommandBuffer           EQU     0xA0
CommandBufferEnd        EQU     0xBF
CommandBufferLength     EQU     CommandBufferEnd-CommandBuffer
;--------------------------------------------------------------------
RX_DataBuffer           EQU     0xC0
RX_DataBufferEnd        EQU     0xD7
_RX_DataBufferLength    EQU     (RX_DataBufferEnd-RX_DataBuffer+1)
TX_DataBuffer           EQU     0xD8
TX_DataBufferEnd        EQU     0xEF
_TX_DataBufferLength    EQU     (TX_DataBufferEnd-TX_DataBuffer+1)

