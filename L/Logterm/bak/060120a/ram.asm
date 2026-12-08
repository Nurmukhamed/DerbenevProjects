#if PIC18F252
#define             BASERAM 0x00
#else
    ERROR   "Verify PIC type"
#endif
;--------------------------------------------------------------------

RAM_ChecksumH       EQU BASERAM+0x00
RAM_ChecksumL       EQU BASERAM+0x01

ErrorCode           EQU BASERAM+0x02

;--------------------------------------------------------------------
PCF_Address         EQU BASERAM+0x03
PCF_Data            EQU BASERAM+0x04
PCF_Command         EQU BASERAM+0x05
ByteCounter         EQU BASERAM+0x06

SecondsRT           EQU BASERAM+0x07
Seconds             EQU BASERAM+0x08
Minutes             EQU BASERAM+0x09
Hours               EQU BASERAM+0x0A
Years               EQU BASERAM+0x0B

OldSeconds          EQU BASERAM+0x0C
OldMinutes          EQU BASERAM+0x0D

Flag                EQU BASERAM+0x0E
_SecondsChanged     EQU 0x0
_MinutesChanged     EQU 0x1
_Success            EQU 0x2

DS1820_BitCounter   EQU BASERAM+0x0F
DS1820_Command      EQU BASERAM+0x10

DSMAG               EQU BASERAM+0x11
DSSIGN              EQU BASERAM+0x12

DS1820_ReadData     EQU BASERAM+0x13

HexValue            EQU BASERAM+0x14

EnvTemperatureI     EQU BASERAM+0x15
EnvTemperatureD     EQU BASERAM+0x16

Offset              EQU BASERAM+0x17
DataSetAddrH        EQU BASERAM+0x18
DataSetAddrL        EQU BASERAM+0x19

SensorPresenseFlag  EQU BASERAM+0x1A
_FirstEntry         EQU 0x0

;--------------------------------------------------------------------
EE_AddressH         EQU BASERAM+0x1B
EE_AddressL         EQU BASERAM+0x1C
EE_DataL            EQU BASERAM+0x1D
EE_Command          EQU BASERAM+0x1E
PollCounter         EQU BASERAM+0x1F

EnvTemperatureText  EQU BASERAM+0x40    ; ??? bytes

TerminalTextBuffer          EQU 0x100
TerminalTextBufferEnd       EQU 0x1FF
_TerminalTextBufferLength   EQU TerminalTextBufferEnd-TerminalTextBuffer



