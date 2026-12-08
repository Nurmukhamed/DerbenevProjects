#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM                 EQU     0x20
#endif

;--------------------------------------------------------------------
temp                    EQU     BASERAM+0x01
RAMportA                EQU     BASERAM+0x02
RAMportB                EQU     BASERAM+0x03

;--------------------------------------------------------------------
Flag                    EQU     BASERAM+0x04
_RX_Performance         EQU     0x1
_RX_Error               EQU     0x2
_FirstEntry             EQU     0x3

ReceivedByte            EQU     BASERAM+0x05
RX_ErrorCode            EQU     BASERAM+0x06

CommandCode             EQU     BASERAM+0x07
;--------------------------------------------------------------------
DeviceStatus            EQU     BASERAM+0x08
_DeviceON               EQU     0x0

;--------------------------------------------------------------------
DelayVal01              EQU     BASERAM+0x09
DelayVal02              EQU     BASERAM+0x0A

LoopCounter             EQU     BASERAM+0x0B

CurrentData             EQU     BASERAM+0x0C

;--------------------------------------------------------------------
DataToSend              EQU     BASERAM+0x0D
State                   EQU     BASERAM+0x0E
Offset                  EQU     BASERAM+0x0F

BCD_Temp                EQU     BASERAM+0x10

BrightnessLevel         EQU     BASERAM+0x11

;--------------------------------------------------------------------
EE_Address              EQU     BASERAM+0x12
EE_Data                 EQU     BASERAM+0x13

;--------------------------------------------------------------------
DetectionStatus         EQU     BASERAM+0x14

DeviceID                EQU     BASERAM+0x15

;--------------------------------------------------------------------
iTemp                   EQU     BASERAM+0x1F

WREG_TEMP               EQU     BASERAM+0x20
STATUS_TEMP             EQU     BASERAM+0x21
PCLATH_TEMP             EQU     BASERAM+0x22

TestValueH              EQU     BASERAM+0x23
TestValueL              EQU     BASERAM+0x24

RX_DataPointer          EQU     BASERAM+0x25
RX_ByteCounter          EQU     BASERAM+0x26
TX_DataPointer          EQU     BASERAM+0x27
TX_ByteCounter          EQU     BASERAM+0x28

IntKeepFSR              EQU     BASERAM+0x29

;--------------------------------------------------------------------
RX_DataBuffer           EQU     0xA0
RX_DataBufferEnd        EQU     0xBF
_RX_DataBufferLength    EQU     (RX_DataBufferEnd-RX_DataBuffer+1)
TX_DataBuffer           EQU     0x50
TX_DataBufferEnd        EQU     0x6F
_TX_DataBufferLength    EQU     (TX_DataBufferEnd-TX_DataBuffer+1)
