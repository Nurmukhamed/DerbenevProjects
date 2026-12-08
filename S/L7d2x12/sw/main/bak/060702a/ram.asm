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
_Poweron                EQU     0x00
_RX_Performance         EQU     0x01
_RX_Error               EQU     0x02

ReceivedByte            EQU     BASERAM+0x05
RX_ErrorCode            EQU     BASERAM+0x06

CommandCode             EQU     BASERAM+0x07

;--------------------------------------------------------------------
DelayVal01              EQU     BASERAM+0x08
DelayVal02              EQU     BASERAM+0x09

LoopCounter             EQU     BASERAM+0x0A

;--------------------------------------------------------------------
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
RX_DataBufferEnd        EQU     0xA5
_RX_DataBufferLength    EQU     (RX_DataBufferEnd-RX_DataBuffer+1)
TX_DataBuffer           EQU     0x50
TX_DataBufferEnd        EQU     0x55
_TX_DataBufferLength    EQU     (TX_DataBufferEnd-TX_DataBuffer+1)
