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
temp				EQU     BASERAM+0x0A
Offset				EQU     BASERAM+0x0B

;--------------------------------------------------------------------
ButtonProcessOffsetH            EQU     BASERAM+0x0C
ButtonProcessOffsetL            EQU     BASERAM+0x0D

;--------------------------------------------------------------------
EE_Data				EQU     BASERAM+0x0E
Addr_temp			EQU     BASERAM+0x0F
H_temp				EQU     BASERAM+0x10
L_temp				EQU     BASERAM+0x11
W_temp				EQU     BASERAM+0x12
P_temp				EQU     BASERAM+0x13

ADC_CounterH			EQU     BASERAM+0x14
ADC_CounterL			EQU     BASERAM+0x15
ButtonFlag			EQU     BASERAM+0x16

TempCounter			EQU     BASERAM+0x17

Flag                            EQU     BASERAM+0x19
_InterruptsEnabled      	EQU     0x0

ByteCounter                     EQU     BASERAM+0x1A

;--------------------------------------------------------------------
LCD_Address			EQU	BASERAM+0x1B
LCD_Data			EQU	BASERAM+0x1C
;--------------------------------------------------------------------
DelayVal01			EQU	BASERAM+0x1D
DelayVal02			EQU	BASERAM+0x1E
LCD_Addr			EQU	BASERAM+0x1F
LCDbyte				EQU	BASERAM+0x20
LCDdataW			EQU	BASERAM+0x21
PortDstatus			EQU	BASERAM+0x22
RAMportTemp			EQU	BASERAM+0x23
Char				EQU	BASERAM+0x24
Temp				EQU	BASERAM+0x25
PortEstatus			EQU	BASERAM+0x26
KeepPortEstatus			EQU	BASERAM+0x27

;--------------------------------------------------------------------
EncoderRotationFlags		EQU	BASERAM+0x28
_MovedL				EQU	0x0
_MovedR				EQU	0x1
EncoderCurrentState		EQU	BASERAM+0x29
EncoderPrevState		EQU	BASERAM+0x2A

HexValue			EQU	BASERAM+0x2B

EncoderSignalStateA		EQU	BASERAM+0x2C
EncoderSignalStateB		EQU	BASERAM+0x2D

;--------------------------------------------------------------------
MainProcessOffsetH              EQU     BASERAM+0x2E
MainProcessOffsetL              EQU     BASERAM+0x2F

;--------------------------------------------------------------------
ErrorCode                       EQU     BASERAM+0x30
DelayKeepWreg			EQU     BASERAM+0x31

;--------------------------------------------------------------------
Int_KeepSTATUS			EQU	BASERAM+0x32
Int_KeepWREG			EQU	BASERAM+0x40
Int_KeepBSR			EQU	BASERAM+0x41
Int_KeepPCLATU			EQU	BASERAM+0x42
Int_KeepPCLATH			EQU	BASERAM+0x43
Int_KeepFSR2H			EQU	BASERAM+0x44
Int_KeepFSR2L			EQU	BASERAM+0x45
Int_KeepLATB			EQU	BASERAM+0x46
Int_KeepLATC			EQU	BASERAM+0x47
Int_KeepLATE			EQU	BASERAM+0x48
Int_KeepTRISB			EQU	BASERAM+0x49
Int_KeepTRISC			EQU	BASERAM+0x4A
Int_KeepTRISE			EQU	BASERAM+0x4B
Int_KeepTBLPTRH			EQU	BASERAM+0x4C
Int_KeepTBLPTRL			EQU	BASERAM+0x4D
Int_KeepTABLAT			EQU	BASERAM+0x4E

;--------------------------------------------------------------------
LCD_Status			EQU	BASERAM+0x4F

;--------------------------------------------------------------------
MINUTES				EQU	BASERAM+0x50
SECONDS				EQU	BASERAM+0x51
HOURS				EQU	BASERAM+0x52
SCRATCH				EQU	BASERAM+0x53

;--------------------------------------------------------------------
StatusLED_State			EQU	BASERAM+0x54
StatusLED_StatePrev		EQU	BASERAM+0x55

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

ButtonLongPressCountH		EQU     BASERAM+0x71
ButtonLongPressCountL		EQU     BASERAM+0x72

; define your button(s)
EncoderButtonState              EQU     BASERAM+0x73
EncoderButtonFlags              EQU     EncoderButtonState
EncoderButtonCounterH           EQU     BASERAM+0x74
EncoderButtonCounterL           EQU     BASERAM+0x75
EncoderButtonLongPressCountH	EQU     BASERAM+0x76
EncoderButtonLongPressCountL	EQU     BASERAM+0x77

; begin - do not modify the following order
EncoderState                    EQU     BASERAM+0x78    ;
EncoderFlags                    EQU     EncoderState     ;
_LowLevel                       EQU     4
EncoderMask                     EQU     BASERAM+0x79
EncoderCounterH			EQU     BASERAM+0x7A
EncoderCounterL			EQU     BASERAM+0x7B

;--------------------------------------------------------------------
EncoderStateR			EQU     BASERAM+0x7C
EncoderStateL			EQU     BASERAM+0x7D

;--------------------------------------------------------------------
NewStatus			EQU	BASERAM+0x9D

;--------------------------------------------------------------------
_tmp				EQU	BASERAM+0x9E
_i2c_byte			EQU	BASERAM+0x9f
EE_ADDR				EQU	BASERAM+0xA0
EE_DATA				EQU	BASERAM+0xA1

;--------------------------------------------------------------------
CorrectionFlag			EQU 	BASERAM+0xA2
_FirstEntryC			EQU	0x0
_Direction			EQU	0x1

;--------------------------------------------------------------------
Hours				EQU 	BASERAM+0xA3
Minutes				EQU 	BASERAM+0xA4

;--------------------------------------------------------------------
SkipCounter			EQU 	BASERAM+0xA5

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
