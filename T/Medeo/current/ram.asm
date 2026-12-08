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

#if 0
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
#endif

;--------------------------------------------------------------------
KeepW_Send                      EQU     BASERAM+0x18
Flag                            EQU     BASERAM+0x19
_InterruptsEnabled      	EQU     0x0
_RX_Performance                 EQU     0x1
_RX_Error                       EQU     0x2
_E_EnableStart			EQU	0x3
_ValidResult			EQU	0x4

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
StatusLED_State			EQU	BASERAM+0x62
StatusLED_StatePrev		EQU	BASERAM+0x63

;--------------------------------------------------------------------
StatusLED_TimeoutG		EQU	BASERAM+0x64
StatusLED_TimeoutH		EQU	BASERAM+0x65
StatusLED_TimeoutL		EQU	BASERAM+0x66
StatusLED_ElapsedTimeG		EQU	BASERAM+0x67
StatusLED_ElapsedTimeH		EQU	BASERAM+0x68
StatusLED_ElapsedTimeL		EQU	BASERAM+0x69

;--------------------------------------------------------------------
ClockFlag			EQU	BASERAM+0x6A
_Alarm				EQU	0x0

;--------------------------------------------------------------------
iEE_AddressH			EQU	BASERAM+0x6B
iEE_AddressL			EQU	BASERAM+0x6C

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonState                     EQU     BASERAM+0x6D    ;
ButtonFlags                     EQU     ButtonState     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x6E    ;
ButtonCounterL                  EQU     BASERAM+0x6F    ;

ButtonMask                      EQU     BASERAM+0x70

; define your button(s)
ManualButtonState               EQU     BASERAM+0x71
ManualButtonFlags               EQU     ManualButtonState
ManualButtonCounterH            EQU     BASERAM+0x72
ManualButtonCounterL            EQU     BASERAM+0x73

Z1_ButtonState                  EQU     BASERAM+0x74
Z1_ButtonFlags                  EQU     Z1_ButtonState
Z1_ButtonCounterH               EQU     BASERAM+0x75
Z1_ButtonCounterL               EQU     BASERAM+0x76

Z2_ButtonState                  EQU     BASERAM+0x77
Z2_ButtonFlags                  EQU     Z2_ButtonState
Z2_ButtonCounterH               EQU     BASERAM+0x78
Z2_ButtonCounterL               EQU     BASERAM+0x79

HWP_ButtonState                 EQU     BASERAM+0x7A
HWP_ButtonFlags                 EQU     HWP_ButtonState
HWP_ButtonCounterH              EQU     BASERAM+0x7B
HWP_ButtonCounterL              EQU     BASERAM+0x7C

HeaterButtonState               EQU     BASERAM+0x7D
HeaterButtonFlags               EQU     HeaterButtonState
HeaterButtonCounterH            EQU     BASERAM+0x7E
HeaterButtonCounterL            EQU     BASERAM+0x7F

StartButtonState                EQU     BASERAM+0x80
StartButtonFlags                EQU     StartButtonState
StartButtonCounterH             EQU     BASERAM+0x81
StartButtonCounterL             EQU     BASERAM+0x82

ManualButtonLongPressCountH	EQU     BASERAM+0x83
ManualButtonLongPressCountL	EQU     BASERAM+0x84
Z1_ButtonLongPressCountH	EQU     BASERAM+0x85
Z1_ButtonLongPressCountL	EQU     BASERAM+0x86
Z2_ButtonLongPressCountH	EQU     BASERAM+0x87
Z2_ButtonLongPressCountL	EQU     BASERAM+0x88
HWP_ButtonLongPressCountH	EQU     BASERAM+0x89
HWP_ButtonLongPressCountL	EQU     BASERAM+0x8A
HeaterButtonLongPressCountH	EQU     BASERAM+0x8B
HeaterButtonLongPressCountL	EQU     BASERAM+0x8C
StartButtonLongPressCountH	EQU     BASERAM+0x8D
StartButtonLongPressCountL	EQU     BASERAM+0x8E

Button_LongPressCountH		EQU     BASERAM+0x8F
Button_LongPressCountL		EQU     BASERAM+0x90
ProcessMainOffsetH		EQU     BASERAM+0x91
ProcessMainOffsetL		EQU     BASERAM+0x92

;ButtonFlag			EQU     BASERAM+0x93

;--------------------------------------------------------------------
CMD_TempChar1			EQU     BASERAM+0x94

KeepEE_AddressH			EQU     BASERAM+0x95
KeepEE_AddressL			EQU     BASERAM+0x96

;--------------------------------------------------------------------
;TerminalProcessOffsetL		EQU     BASERAM+0x97
;TerminalProcessOffsetH		EQU     BASERAM+0x98
;TerminalProcessState		EQU     BASERAM+0x99

;--------------------------------------------------------------------
;SPBRG_ValueH			EQU     BASERAM+0x9A
;SPBRG_ValueL			EQU     BASERAM+0x9B

ButtonFlag			EQU	BASERAM+0x9C
;--------------------------------------------------------------------
;NewStatus			EQU	BASERAM+0x9D

;--------------------------------------------------------------------
REG_DD8				EQU	BASERAM+0x9E

;--------------------------------------------------------------------
MinutesCountdown		EQU	BASERAM+0xA0
SecondsCountdown		EQU	BASERAM+0xA1

;--------------------------------------------------------------------
CorrectionFlag			EQU 	BASERAM+0xA2
_FirstEntryC			EQU	0x0
_Direction			EQU	0x1

;--------------------------------------------------------------------
Hours				EQU 	BASERAM+0xA3
Minutes				EQU 	BASERAM+0xA4

;--------------------------------------------------------------------
SkipCounter			EQU 	BASERAM+0xA5

SrcLevel			EQU 	BASERAM+0xA6

;--------------------------------------------------------------------
Addr_temp			EQU 	BASERAM+0xA7
H_temp				EQU 	BASERAM+0xA8
L_temp				EQU 	BASERAM+0xA9
W_temp				EQU 	BASERAM+0xAA
P_temp				EQU 	BASERAM+0xAB

;--------------------------------------------------------------------
BinH				EQU 	BASERAM+0xAC
BinL				EQU 	BASERAM+0xAD
bcd1				EQU 	BASERAM+0xAE
bcd2				EQU 	BASERAM+0xAF
bcd3				EQU 	BASERAM+0xB0
;--------------------------------------------------------------------
TimingCounterTemp		EQU 	BASERAM+0xB1
MinutesCounterTemp		EQU 	BASERAM+0xB2

;--------------------------------------------------------------------
Digit16H			EQU 	BASERAM+0xB3
Digit16L			EQU 	BASERAM+0xB4

;--------------------------------------------------------------------
BCD_H				EQU 	BASERAM+0xB5
BCD_L				EQU 	BASERAM+0xB6

bcd_temp1			EQU 	BASERAM+0xB7
bcd_temp2			EQU 	BASERAM+0xB8
bcd_temp3			EQU 	BASERAM+0xB9

EE_temp				EQU 	BASERAM+0xBA
ProcessNumberTemp		EQU 	BASERAM+0xBB

;--------------------------------------------------------------------
iFreqCounterH			EQU 	BASERAM+0xBC
iFreqCounterL			EQU 	BASERAM+0xBD
iLoopCounter			EQU	BASERAM+0xBE
iFlag				EQU	BASERAM+0xBF
_MeasureCompleted		EQU	0x0
;--------------------------------------------------------------------
FreqCounterH			EQU 	BASERAM+0xC0
FreqCounterL			EQU 	BASERAM+0xC1

#if 1
Quotient			EQU 	BASERAM+0xC2	; word
;Count				EQU 	BASERAM+0xC4	; word
Temp				EQU 	BASERAM+0xCA	; byte
#endif

;--------------------------------------------------------------------
DstLevel			EQU 	BASERAM+0xCB
;--------------------------------------------------------------------
Temperature			EQU 	BASERAM+0xCC
SkipLevelCounter		EQU 	BASERAM+0xCD
SkipAutoOffCounter		EQU 	BASERAM+0xCE

;--------------------------------------------------------------------
SrcTimerG			EQU 	BASERAM+0xCF
SrcTimerH			EQU 	BASERAM+0xD0
SrcTimerL			EQU 	BASERAM+0xD1
;--------------------------------------------------------------------
DstTimerG			EQU 	BASERAM+0xD2
DstTimerH			EQU 	BASERAM+0xD3
DstTimerL			EQU 	BASERAM+0xD4
;--------------------------------------------------------------------
RegTemp				EQU 	BASERAM+0xD5
MaxTemperature			EQU 	BASERAM+0xD6
;--------------------------------------------------------------------

Dividend			EQU 	BASERAM+0xE0	; word
Divisor				EQU 	BASERAM+0xE2	; word
Remainder			EQU	BASERAM+0xE4	;word
LOOPCOUNT			EQU	BASERAM+0xE6	;byte

;--------------------------------------------------------------------
;TX_DataBuffer                   EQU     0x100
;TX_DataBufferEnd                EQU     0x1FF
;_TX_DataBufferLength            EQU     TX_DataBufferEnd-TX_DataBuffer+1

;--------------------------------------------------------------------
;RX_DataBuffer                   EQU     0x200
;RX_DataBufferEnd                EQU     0x2FF
;_RX_DataBufferLength            EQU     RX_DataBufferEnd-RX_DataBuffer+1

;--------------------------------------------------------------------
;CommandStringBuffer             EQU     0x300
;CommandStringBufferEnd          EQU     0x3FE
;_CommandStringBufferLength      EQU     (CommandStringBufferEnd-CommandStringBuffer)+1

;--------------------------------------------------------------------
;XmodemReadBuffer                EQU     0x400   ; 128 bytes
