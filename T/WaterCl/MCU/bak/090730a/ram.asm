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

RXQ_Temp1               EQU     BASERAM+0x20    ;

TX1_Temp                EQU     BASERAM+0x22
QTX1_KeepWREG           EQU     BASERAM+0x23
KeepW1_Send             EQU     BASERAM+0x24

;--------------------------------------------------------------------
ElapsedTimeG		EQU     BASERAM+0x25
ElapsedTimeH		EQU     BASERAM+0x26
ElapsedTimeL		EQU     BASERAM+0x27

;--------------------------------------------------------------------
TimeoutG                EQU     BASERAM+0x2B
TimeoutH                EQU     BASERAM+0x2C
TimeoutL                EQU     BASERAM+0x2D

;--------------------------------------------------------------------
SPBRG_ValueH		EQU     BASERAM+0x2E
SPBRG_ValueL		EQU     BASERAM+0x2F

;--------------------------------------------------------------------
StatusLED_State         EQU     BASERAM+0x30    ;
StatusLED_StatePrev     EQU     BASERAM+0x31    ;

StatusLED_TimeoutG      EQU     BASERAM+0x32
StatusLED_TimeoutH      EQU     BASERAM+0x33
StatusLED_TimeoutL      EQU     BASERAM+0x34

StatusLED_ElapsedTimeG  EQU     BASERAM+0x35
StatusLED_ElapsedTimeH  EQU     BASERAM+0x36
StatusLED_ElapsedTimeL  EQU     BASERAM+0x37

;--------------------------------------------------------------------
MainProcessState        EQU     BASERAM+0x38
MainProcessStatePrev    EQU     BASERAM+0x39
MainProcessOffsetL   	EQU     BASERAM+0x3A
MainProcessOffsetH   	EQU     BASERAM+0x3B

;--------------------------------------------------------------------
LED_Digit		EQU     BASERAM+0x3C
Offset			EQU     BASERAM+0x3D

LED_Digit0		EQU     BASERAM+0x3E
LED_Digit1		EQU     BASERAM+0x3F
LED_Digit2		EQU     BASERAM+0x40
LED_Digit3		EQU     BASERAM+0x41
LED_Digit4		EQU     BASERAM+0x42
LED_Digit5		EQU     BASERAM+0x43

RefreshCounter		EQU     BASERAM+0x44
OffsetH			EQU     BASERAM+0x45
OffsetL			EQU     BASERAM+0x46

LED_FlashFlag		EQU	BASERAM+0x47
LED_EnableFlashFlags	EQU	BASERAM+0x48

LED_FlashCounterH	EQU	BASERAM+0x49
LED_FlashCounterL	EQU	BASERAM+0x4A

;--------------------------------------------------------------------
; Output_Registers:
REG_DD17			EQU	BASERAM+0x4B

REG_DD18			EQU	BASERAM+0x4C

REG_DD19			EQU	BASERAM+0x4D
REG_DD20			EQU	BASERAM+0x4E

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
iEE_AddressH			EQU	BASERAM+0x5F
iEE_AddressL			EQU	BASERAM+0x60
EE_Data				EQU	BASERAM+0x61
RX2_ErrorCode			EQU	BASERAM+0x62
ReceivedByte2			EQU	BASERAM+0x63

;--------------------------------------------------------------------
TerminalProcessState		EQU	BASERAM+0x64
TerminalProcessOffsetL		EQU	BASERAM+0x65
TerminalProcessOffsetH		EQU	BASERAM+0x66

CMD_TempChar			EQU	BASERAM+0x67
CMD_RDR_KeepFSR1H		EQU	BASERAM+0x68
CMD_RDR_KeepFSR1L		EQU	BASERAM+0x69
CMD_RDR_ByteCounter		EQU	BASERAM+0x6A
TempChar			EQU	BASERAM+0x6B
CMD_TempChar1			EQU	BASERAM+0x6C

HexValue			EQU	BASERAM+0x6D

StringAddressH			EQU	BASERAM+0x6E
StringAddressL			EQU	BASERAM+0x6F

XmodemByteCounter		EQU	BASERAM+0x70

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonState                     EQU     BASERAM+0x71    ;
ButtonFlags                     EQU     ButtonState     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x72    ;
ButtonCounterL                  EQU     BASERAM+0x73    ;

ButtonMask                      EQU     BASERAM+0x74

; define your button(s)
ManualButtonState               EQU     BASERAM+0x75
ManualButtonFlags               EQU     ManualButtonState
ManualButtonCounterH            EQU     BASERAM+0x76
ManualButtonCounterL            EQU     BASERAM+0x77

N1_ButtonState                  EQU     BASERAM+0x78
N1_ButtonFlags                  EQU     N1_ButtonState
N1_ButtonCounterH               EQU     BASERAM+0x79
N1_ButtonCounterL               EQU     BASERAM+0x7A

K3_ButtonState                  EQU     BASERAM+0x7B
K3_ButtonFlags                  EQU     K3_ButtonState
K3_ButtonCounterH               EQU     BASERAM+0x7C
K3_ButtonCounterL               EQU     BASERAM+0x7D

K2_ButtonState                  EQU     BASERAM+0x7E
K2_ButtonFlags                  EQU     K2_ButtonState
K2_ButtonCounterH               EQU     BASERAM+0x7F
K2_ButtonCounterL               EQU     BASERAM+0x80

K1_ButtonState                  EQU     BASERAM+0x81
K1_ButtonFlags                  EQU     K1_ButtonState
K1_ButtonCounterH               EQU     BASERAM+0x82
K1_ButtonCounterL               EQU     BASERAM+0x83

K9_ButtonState                  EQU     BASERAM+0x84
K9_ButtonFlags                  EQU     K9_ButtonState
K9_ButtonCounterH               EQU     BASERAM+0x85
K9_ButtonCounterL               EQU     BASERAM+0x86

StopButtonState                 EQU     BASERAM+0x87
StopButtonFlags                 EQU     StopButtonState
StopButtonCounterH              EQU     BASERAM+0x88
StopButtonCounterL              EQU     BASERAM+0x89

StartButtonState                EQU     BASERAM+0x8A
StartButtonFlags                EQU     StartButtonState
StartButtonCounterH             EQU     BASERAM+0x8B
StartButtonCounterL             EQU     BASERAM+0x8C

ManualButtonLongPressCountH	EQU     BASERAM+0x8D
ManualButtonLongPressCountL	EQU     BASERAM+0x8E
N1_ButtonLongPressCountH	EQU     BASERAM+0x8F
N1_ButtonLongPressCountL	EQU     BASERAM+0x90
K3_ButtonLongPressCountH	EQU     BASERAM+0x91
K3_ButtonLongPressCountL	EQU     BASERAM+0x92
K2_ButtonLongPressCountH	EQU     BASERAM+0x93
K2_ButtonLongPressCountL	EQU     BASERAM+0x94
K1_ButtonLongPressCountH	EQU     BASERAM+0x95
K1_ButtonLongPressCountL	EQU     BASERAM+0x96
K9_ButtonLongPressCountH	EQU     BASERAM+0x97
K9_ButtonLongPressCountL	EQU     BASERAM+0x98
StopButtonLongPressCountH	EQU     BASERAM+0x99
StopButtonLongPressCountL	EQU     BASERAM+0x9A
StartButtonLongPressCountH	EQU     BASERAM+0x9B
StartButtonLongPressCountL	EQU     BASERAM+0x9C

Button_LongPressCountH		EQU     BASERAM+0x9D
Button_LongPressCountL		EQU     BASERAM+0x9E
ProcessMainOffsetH		EQU     BASERAM+0x9F
ProcessMainOffsetL		EQU     BASERAM+0xA0

ButtonFlag			EQU     BASERAM+0xA1
;--------------------------------------------------------------------
ErrorCode			EQU     BASERAM+0xA2

;--------------------------------------------------------------------
PCF_Address             	EQU 	BASERAM+0xA3
PCF_Data                	EQU 	BASERAM+0xA4
PCF_Command             	EQU 	BASERAM+0xA5
ByteCounter             	EQU 	BASERAM+0xA6

SecondsRT               	EQU 	BASERAM+0xA7
Seconds                 	EQU 	BASERAM+0xA8
Minutes                 	EQU 	BASERAM+0xA9
Hours                   	EQU 	BASERAM+0xAA
Days                    	EQU 	BASERAM+0xAB
Months                  	EQU 	BASERAM+0xAC
Years                    	EQU 	BASERAM+0xAD
PCF_Years                   	EQU 	BASERAM+0xAE

OldSeconds              	EQU 	BASERAM+0xAF
OldMinutes              	EQU 	BASERAM+0xB0

ClockFlag                    	EQU 	BASERAM+0xB1
_SecondsChanged         	EQU 	0x0
_MinutesChanged         	EQU 	0x1
_Alarm				EQU 	0x2

PCF_Retries             	EQU 	BASERAM+0xB2
PCF_KeepWreg            	EQU 	BASERAM+0xB3
WDT_Counter             	EQU 	BASERAM+0xB4

;--------------------------------------------------------------------
KeepEE_AddressH			EQU 	BASERAM+0xB5
KeepEE_AddressL			EQU 	BASERAM+0xB6

GPN_KeepFSR2H			EQU 	BASERAM+0xB7
GPN_KeepFSR2L			EQU 	BASERAM+0xB8
StringNumber			EQU 	BASERAM+0xB9

XmodemTempChar			EQU 	BASERAM+0xBA
ParameterType			EQU 	BASERAM+0xBB
ParameterLength			EQU 	BASERAM+0xBC
Digit8				EQU 	BASERAM+0xBD
StringLength			EQU 	BASERAM+0xBE

;--------------------------------------------------------------------
ADC_ProcessState		EQU 	BASERAM+0xBF
ADC_ProcessOffsetH		EQU 	BASERAM+0xC0
ADC_ProcessOffsetL		EQU 	BASERAM+0xC1

ADC_MaxH_A			EQU 	BASERAM+0xC2
ADC_MaxL_A			EQU 	BASERAM+0xC3
ADC_MaxH_B			EQU 	BASERAM+0xC4
ADC_MaxL_B			EQU 	BASERAM+0xC5
ADC_MaxH_C			EQU 	BASERAM+0xC6
ADC_MaxL_C			EQU 	BASERAM+0xC7

ADC_CounterH			EQU 	BASERAM+0xC8
ADC_CounterL			EQU 	BASERAM+0xC9
ADC_IntervalCounterH		EQU 	BASERAM+0xCA
ADC_IntervalCounterL		EQU 	BASERAM+0xCB

ADC_DataH			EQU 	BASERAM+0xCC
ADC_DataL			EQU 	BASERAM+0xCD

VoltageH_A			EQU 	BASERAM+0xCE
VoltageL_A			EQU 	BASERAM+0xCF
VoltageH_B			EQU 	BASERAM+0xD0
VoltageL_B			EQU 	BASERAM+0xD1
VoltageH_C			EQU 	BASERAM+0xD2
VoltageL_C			EQU 	BASERAM+0xD3

;--------------------------------------------------------------------
BinH				EQU 	BASERAM+0xD4
BinL				EQU 	BASERAM+0xD5
bcd1				EQU 	BASERAM+0xD6
bcd2				EQU 	BASERAM+0xD7
bcd3				EQU 	BASERAM+0xD8
bin1				EQU 	BASERAM+0xD9
bin2				EQU 	BASERAM+0xDA

;--------------------------------------------------------------------
CorrectionFlag			EQU 	BASERAM+0xDB
_FirstEntryC			EQU	0x0
_Direction			EQU	0x1

;--------------------------------------------------------------------
MinutesCounter			EQU	BASERAM+0xDC
MinutesPrev			EQU	BASERAM+0xDD
SkipCounter			EQU	BASERAM+0xDE
temp1				EQU	BASERAM+0xDF

ExpectET_Status			EQU	BASERAM+0xE0
ExpectET_Temp			EQU	BASERAM+0xE1

;--------------------------------------------------------------------
DestinationNumber		EQU	BASERAM+0xE2

;--------------------------------------------------------------------
E_Number			EQU	BASERAM+0xE3

MP_UpdateSkipCounter		EQU	BASERAM+0xE4
CU_Flags			EQU	BASERAM+0xE5
_CU_FlagsResponseReceived	EQU	0x0

ExpectOK_Pointer		EQU	BASERAM+0xE6
KeepW_01			EQU	BASERAM+0xE7
CommandNumber			EQU	BASERAM+0xE8

;--------------------------------------------------------------------
CU_Status			EQU	BASERAM+0xE9
ParseCU_State			EQU	BASERAM+0xEA
ParseCU_CharOffset		EQU	BASERAM+0xEB
FirstParam			EQU	BASERAM+0xEC
ParseCU_TempChar		EQU	BASERAM+0xED
Hex8				EQU	BASERAM+0xEE

;--------------------------------------------------------------------
MainPauseStateToKeep		EQU	BASERAM+0xEF

SecondsPrev			EQU	BASERAM+0xF0

MP_SkipCounter			EQU	BASERAM+0xF1

;--------------------------------------------------------------------
PowerFlags			EQU	BASERAM+0xF2
_HighVoltageShutoff		EQU	0x0
MaxVoltageH			EQU	BASERAM+0xF3
MaxVoltageL			EQU	BASERAM+0xF4

;--------------------------------------------------------------------
Digit16H			EQU	BASERAM+0xF5
Digit16L			EQU	BASERAM+0xF6

;--------------------------------------------------------------------
;InputPortsArea          EQU     BASERAM+0xE8
; 4 bytes for main board
; 4 bytes for ext. board
; 
;RelayRegisterArea       EQU     BASERAM+0xF0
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
_TerminalTextBufferLength       EQU     D'256'

;--------------------------------------------------------------------
CommandStringBuffer             EQU     0xA00
CommandStringBufferEnd          EQU     CommandStringBuffer+D'78' ;  !
_CommandStringBufferLength      EQU     CommandStringBufferEnd-CommandStringBuffer+1

;--------------------------------------------------------------------
XmodemReadBuffer                EQU     0xB00   ; 128 bytes


