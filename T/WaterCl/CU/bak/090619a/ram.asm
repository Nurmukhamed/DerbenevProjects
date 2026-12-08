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
ErrorCode                       EQU     BASERAM+0x3D

;--------------------------------------------------------------------
LED_Digit			EQU     BASERAM+0x3E
Offset				EQU     BASERAM+0x3F

LED_Digit0			EQU     BASERAM+0x40
LED_Digit1			EQU     BASERAM+0x41
LED_Digit2			EQU     BASERAM+0x42
LED_Digit3			EQU     BASERAM+0x43
LED_Digit4			EQU     BASERAM+0x44
LED_Digit5			EQU     BASERAM+0x45

RefreshCounter			EQU     BASERAM+0x46
OffsetH				EQU     BASERAM+0x47
OffsetL				EQU     BASERAM+0x48

LED_FlashFlag			EQU	BASERAM+0x49
LED_EnableFlashFlags		EQU	BASERAM+0x4A

LED_FlashCounterH		EQU	BASERAM+0x4B
LED_FlashCounterL		EQU	BASERAM+0x4C

;--------------------------------------------------------------------
Int_KeepSTATUS			EQU	BASERAM+0x4F
Int_KeepWREG			EQU	BASERAM+0x50
Int_KeepBSR			EQU	BASERAM+0x51
Int_KeepPCLATU			EQU	BASERAM+0x52
Int_KeepPCLATH			EQU	BASERAM+0x53
Int_KeepFSR2H			EQU	BASERAM+0x54
Int_KeepFSR2L			EQU	BASERAM+0x55
Int_KeepLATB			EQU	BASERAM+0x56
Int_KeepLATC			EQU	BASERAM+0x57
Int_KeepLATE			EQU	BASERAM+0x58
Int_KeepTRISB			EQU	BASERAM+0x59
Int_KeepTRISC			EQU	BASERAM+0x5A
Int_KeepTRISE			EQU	BASERAM+0x5B
Int_KeepTBLPTRH			EQU	BASERAM+0x5C
Int_KeepTBLPTRL			EQU	BASERAM+0x5D
Int_KeepTABLAT			EQU	BASERAM+0x5E

;--------------------------------------------------------------------
ADC_CounterH			EQU	BASERAM+0x5F
ADC_CounterL			EQU	BASERAM+0x60
TempCounter			EQU	BASERAM+0x61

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
