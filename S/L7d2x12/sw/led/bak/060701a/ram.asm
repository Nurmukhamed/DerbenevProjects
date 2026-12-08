#if PIC16F628A
; PIC 16F628A
; 20..7F - register file
BASERAM                 EQU     0x20
#endif
temp                    EQU     BASERAM+0x01
RAMportA                EQU     BASERAM+0x02
RAMportB                EQU     BASERAM+0x03

LED_Digit               EQU     BASERAM+0x04
Offset                  EQU     BASERAM+0x05

LED_Flags               EQU     BASERAM+0x06
_EnableFlashH           EQU     0x0
_EnableFlashL           EQU     0x1
_FlashActive            EQU     0x2

TestData                EQU     BASERAM+0x07
;--------------------------------------------------------------------
DataToDisplay           EQU     BASERAM+0x08

DelayValueH             EQU     BASERAM+0x09
DelayValueL             EQU     BASERAM+0x0A

BrightnessLevel         EQU     BASERAM+0x0B
FlashCounter            EQU     BASERAM+0x0C

;--------------------------------------------------------------------
WREG_TEMP               EQU     BASERAM+0x20
STATUS_TEMP             EQU     BASERAM+0x21
PCLATH_TEMP             EQU     BASERAM+0x22

RX_DataPointer          EQU     BASERAM+0x23
RX_ByteCounter          EQU     BASERAM+0x24

TestValueH              EQU     BASERAM+0x25
TestValueL              EQU     BASERAM+0x26

;--------------------------------------------------------------------
RX_DataBuffer           EQU     BASERAM+0x30
RX_DataBufferEnd        EQU     BASERAM+0x3F
_RX_DataBufferLength    EQU     (RX_DataBufferEnd-RX_DataBuffer+1)

#if 0
;--------------------------------------------------------------------
TX_DataBuffer           EQU     0x300
TX_DataBufferEnd        EQU     0x3FF
_TX_DataBufferLength    EQU     (TX_DataBufferEnd-TX_DataBuffer+1)
#endif
