#if PIC18F452
; 00..FF        
BASERAM                         EQU     0x00
#endif

;--------------------------------------------------------------------
RAM_ChecksumH                   EQU     BASERAM+0x00
RAM_ChecksumL                   EQU     BASERAM+0x01

;--------------------------------------------------------------------
MainProcessState                EQU     BASERAM+0x02
MainProcessStatePrev            EQU     BASERAM+0x03

;--------------------------------------------------------------------
TimeoutG                        EQU     BASERAM+0x04
TimeoutH                        EQU     BASERAM+0x05
TimeoutL                        EQU     BASERAM+0x06

ElapsedTimeG                    EQU     BASERAM+0x07
ElapsedTimeH                    EQU     BASERAM+0x08
ElapsedTimeL                    EQU     BASERAM+0x09

;--------------------------------------------------------------------
RX_DataPointerH                 EQU     BASERAM+0x0A
RX_DataPointerL                 EQU     BASERAM+0x0B
RX_ByteCounterH                 EQU     BASERAM+0x0C
RX_ByteCounterL                 EQU     BASERAM+0x0D

;--------------------------------------------------------------------
TX_DataPointerH                 EQU     BASERAM+0x0E
TX_DataPointerL                 EQU     BASERAM+0x0F
TX_ByteCounterH                 EQU     BASERAM+0x10
TX_ByteCounterL                 EQU     BASERAM+0x11

;--------------------------------------------------------------------
ReceivedByte                    EQU     BASERAM+0x12
RX_ErrorCode                    EQU     BASERAM+0x13
RX_Temp                         EQU     BASERAM+0x14
RXQ_Temp                        EQU     BASERAM+0x15
QTX_KeepWREG                    EQU     BASERAM+0x16
TX_Temp                         EQU     BASERAM+0x17

;--------------------------------------------------------------------
KeepW_Send                      EQU     BASERAM+0x18
Flag                            EQU     BASERAM+0x19
_RX_Performance                 EQU     0x0
_RX_Error                       EQU     0x1

;--------------------------------------------------------------------
ME_ElapsedTimeG                 EQU     BASERAM+0x1A
ME_ElapsedTimeH                 EQU     BASERAM+0x1B
ME_ElapsedTimeL                 EQU     BASERAM+0x1C

ME_TimeoutG                     EQU     BASERAM+0x1D
ME_TimeoutH                     EQU     BASERAM+0x1E
ME_TimeoutL                     EQU     BASERAM+0x1F

;--------------------------------------------------------------------
ByteCounter                     EQU     BASERAM+0x20
CMD_RDR_ByteCounter             EQU     BASERAM+0x21
CMD_TempChar                    EQU     BASERAM+0x22
HexValue                        EQU     BASERAM+0x23
TempChar                        EQU     BASERAM+0x24

;--------------------------------------------------------------------
CMD_RDR_KeepFSR1H               EQU     BASERAM+0x25
CMD_RDR_KeepFSR1L               EQU     BASERAM+0x26

ActLED_ElapsedTimeG             EQU     BASERAM+0x27
ActLED_ElapsedTimeH             EQU     BASERAM+0x28
ActLED_ElapsedTimeL             EQU     BASERAM+0x29
ActLED_TimeoutG                 EQU     BASERAM+0x2A
ActLED_TimeoutH                 EQU     BASERAM+0x2B
ActLED_TimeoutL                 EQU     BASERAM+0x2C
ActLED_State                    EQU     BASERAM+0x2D
ActLED_StatePrev                EQU     BASERAM+0x2E

GPN_KeepFSR2H                   EQU     BASERAM+0x2F
GPN_KeepFSR2L                   EQU     BASERAM+0x30
StringNumber                    EQU     BASERAM+0x31
StringAddressH                  EQU     BASERAM+0x32
StringAddressL                  EQU     BASERAM+0x33

iEE_AddressL                    EQU     BASERAM+0x34
temp                            EQU     BASERAM+0x35
ParameterType                   EQU     BASERAM+0x36
ParameterLength                 EQU     BASERAM+0x37
Digit8                          EQU     BASERAM+0x38
StringLength                    EQU     BASERAM+0x39
EE_Data                         EQU     BASERAM+0x3A

;--------------------------------------------------------------------
MainProcessOffsetH              EQU     BASERAM+0x3B
MainProcessOffsetL              EQU     BASERAM+0x3C

;--------------------------------------------------------------------
ADC_DataS                       EQU     BASERAM+0x3D    ; word (2 bytes)
ResultS                         EQU     BASERAM+0x3F    ; word (2 bytes)
ADC_DataL                       EQU     BASERAM+0x41    ; long (4 bytes)
TempArg0                        EQU     BASERAM+0x45    ; word (2 bytes)
TempArg1                        EQU     BASERAM+0x47    ; word (2 bytes)
TempResult0                     EQU     BASERAM+0x49    ; word (2 bytes)
TempByte0                       EQU     BASERAM+0x4B    ;
TempByte1                       EQU     BASERAM+0x4C    ;
TempByte2                       EQU     BASERAM+0x4D    ;
TempByte3                       EQU     BASERAM+0x4E    ;
TempByte4                       EQU     BASERAM+0x4F    ;
ResultL                         EQU     BASERAM+0x50    ; long (4 bytes)
TempResult1                     EQU     BASERAM+0x55    ; word
ResultD                         EQU     BASERAM+0x57    ; word

;--------------------------------------------------------------------
ADC_ResultH                     EQU     BASERAM+0x59
ADC_ResultL                     EQU     BASERAM+0x5A

;--------------------------------------------------------------------
DelayVal01                      EQU     BASERAM+0x5B
DelayVal02                      EQU     BASERAM+0x5C

;--------------------------------------------------------------------
DTMF_Code                       EQU     BASERAM+0x5D
BitMask                         EQU     BASERAM+0x5E
ScanMask                        EQU     BASERAM+0x5F

OffsetH                         EQU     BASERAM+0x60
OffsetL                         EQU     BASERAM+0x61

;--------------------------------------------------------------------
ErrorCode                       EQU     BASERAM+0x62

;--------------------------------------------------------------------
DropoutTimeL                    EQU     BASERAM+0x63
DropoutTimeH                    EQU     BASERAM+0x64
TempCount                       EQU     BASERAM+0x65
CurrentDigit                    EQU     BASERAM+0x66

;--------------------------------------------------------------------
TX_DataBuffer                   EQU     0x100
TX_DataBufferEnd                EQU     0x1FF
_TX_DataBufferLength            EQU     TX_DataBufferEnd-TX_DataBuffer

;--------------------------------------------------------------------
RX_DataBuffer                   EQU     0x200
RX_DataBufferEnd                EQU     0x2FF
_RX_DataBufferLength            EQU     RX_DataBufferEnd-RX_DataBuffer

;--------------------------------------------------------------------
CommandStringBuffer             EQU     0x300
CommandStringBufferEnd          EQU     0x3FF
_CommandStringBufferLength      EQU     (CommandStringBufferEnd-CommandStringBuffer)
