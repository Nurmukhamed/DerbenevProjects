;--------------------------------------------------------------------
; Memory locations definitions

BASERAM                 EQU     0x00
;--------------------------------------------------------------------
TX1_DataPointerH        EQU     BASERAM+0x03    ;
TX1_DataPointerL        EQU     BASERAM+0x04    ;
TX1_ByteCounterH        EQU     BASERAM+0x05    ;
TX1_ByteCounterL        EQU     BASERAM+0x06    ;

RX1_DataPointerH        EQU     BASERAM+0x07    ; 
RX1_DataPointerL        EQU     BASERAM+0x08    ; 
RX1_ByteCounterH        EQU     BASERAM+0x09    ; 
RX1_ByteCounterL        EQU     BASERAM+0x0A    ; 

TX2_DataPointerH        EQU     BASERAM+0x0B
TX2_DataPointerL        EQU     BASERAM+0x0C
TX2_ByteCounterH        EQU     BASERAM+0x0D
TX2_ByteCounterL        EQU     BASERAM+0x0E

RX2_DataPointerH        EQU     BASERAM+0x0F
RX2_DataPointerL        EQU     BASERAM+0x10
RX2_ByteCounterH        EQU     BASERAM+0x11
RX2_ByteCounterL        EQU     BASERAM+0x12

;--------------------------------------------------------------------
Flag                    EQU     BASERAM+0x13    ; 
_InterruptsEnabled      EQU     0x0
_RX1_Error              EQU     0x1
_RX2_Error              EQU     0x2
_RX1_Performance        EQU     0x3
_Success                EQU     0x4
_Passed                 EQU     0x5
_RX2_Performance        EQU     0x6
_Quit                   EQU     0x7

ReceivedByte1           EQU     BASERAM+0x14    ; 
RX1_ErrorCode           EQU     BASERAM+0x15    ; 

Flag1                   EQU     BASERAM+0x16
ER_iTemp                EQU     BASERAM+0x17
temp                    EQU     BASERAM+0x18
ser_temp                EQU     BASERAM+0x19
iFlag                   EQU     BASERAM+0x1A

RXQ_Temp1               EQU     BASERAM+0x20    ; do not modify this address. Bldr

TX1_Temp                EQU     BASERAM+0x22
QTX1_KeepWREG           EQU     BASERAM+0x23
KeepW1_Send             EQU     BASERAM+0x24

;--------------------------------------------------------------------
TimeoutG                EQU     BASERAM+0x2B
TimeoutH                EQU     BASERAM+0x2C
TimeoutL                EQU     BASERAM+0x2D


;--------------------------------------------------------------------
StatusLED_State         EQU     BASERAM+0x56    ; do not modify this address. Bldr
StatusLED_StatePrev     EQU     BASERAM+0x57    ; do not modify this address. Bldr

StatusLED_TimeoutG      EQU     BASERAM+0x58
StatusLED_TimeoutH      EQU     BASERAM+0x59
StatusLED_TimeoutL      EQU     BASERAM+0x5A

StatusLED_ElapsedTimeG  EQU     BASERAM+0x5B
StatusLED_ElapsedTimeH  EQU     BASERAM+0x5C
StatusLED_ElapsedTimeL  EQU     BASERAM+0x5D

;--------------------------------------------------------------------
MainProcessState        EQU     BASERAM+0x62
MainProcessStatePrev    EQU     BASERAM+0x63
MainProcessLocOffsetL   EQU     BASERAM+0x64
MainProcessLocOffsetH   EQU     BASERAM+0x65

;--------------------------------------------------------------------
LED_Digit		EQU     BASERAM+0x66
Offset			EQU     BASERAM+0x67

LED_Digit0		EQU     BASERAM+0x68
LED_Digit1		EQU     BASERAM+0x69
LED_Digit2		EQU     BASERAM+0x6A
LED_Digit3		EQU     BASERAM+0x6B
LED_Digit4		EQU     BASERAM+0x6C
LED_Digit5		EQU     BASERAM+0x6D

RefreshCounter		EQU     BASERAM+0x6E
OffsetH			EQU     BASERAM+0x6F
OffsetL			EQU     BASERAM+0x70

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
TX1_DataBuffer          EQU     BASERAM+0x100   ; 
TX1_DataBufferEnd       EQU     BASERAM+0x1FF   ; 
_TX1_DataBufferLength   EQU     TX1_DataBufferEnd-TX1_DataBuffer+1   

RX1_DataBuffer          EQU     BASERAM+0x200   ; 
RX1_DataBufferEnd       EQU     BASERAM+0x2FF   ; 
_RX1_DataBufferLength   EQU     RX1_DataBufferEnd-RX1_DataBuffer+1   

TX2_DataBuffer          EQU     BASERAM+0x400
TX2_DataBufferEnd       EQU     BASERAM+0x4FF
_TX2_DataBufferLength   EQU     TX2_DataBufferEnd-TX2_DataBuffer+1

RX2_DataBuffer          EQU     BASERAM+0x300
RX2_DataBufferEnd       EQU     BASERAM+0x3FF
_RX2_DataBufferLength   EQU     RX2_DataBufferEnd-RX2_DataBuffer+1

;--------------------------------------------------------------------
TerminalTextBuffer              EQU     0x600
_TerminalTextBufferLength       EQU     D'64'

