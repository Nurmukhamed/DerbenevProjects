#if PIC18F46K22
; 00..FF        
BASERAM                         EQU     0x00
#endif

; NOTE: These variables should be ONLY in BANK 0
;--------------------------------------------------------------------
temp				EQU     BASERAM+0x00
Offset				EQU     BASERAM+0x01
;--------------------------------------------------------------------
ButtonProcessOffsetH            EQU     BASERAM+0x02
ButtonProcessOffsetL            EQU     BASERAM+0x03

;--------------------------------------------------------------------
EncoderStateR			EQU     BASERAM+0x04
EncoderStateL			EQU     BASERAM+0x05

; NOTE: END OF BANK 0

;--------------------------------------------------------------------
RAM_ChecksumH                   EQU     BASERAM+0x06
RAM_ChecksumL                   EQU     BASERAM+0x07

;--------------------------------------------------------------------
MainProcessState                EQU     BASERAM+0x08
MainProcessStatePrev            EQU     BASERAM+0x09

;--------------------------------------------------------------------
TimeoutG                        EQU     BASERAM+0x0A
TimeoutH                        EQU     BASERAM+0x0B
TimeoutL                        EQU     BASERAM+0x0C

ElapsedTimeG                    EQU     BASERAM+0x0D
ElapsedTimeH                    EQU     BASERAM+0x0E
ElapsedTimeL                    EQU     BASERAM+0x0F

;--------------------------------------------------------------------
EE_Data				SET     EE_DATA

Addr_temp			EQU     BASERAM+0x11
H_temp				EQU     BASERAM+0x12
L_temp				EQU     BASERAM+0x13
W_temp				EQU     BASERAM+0x14
P_temp				EQU     BASERAM+0x15

ADC_CounterH			EQU     BASERAM+0x16
ADC_CounterL			EQU     BASERAM+0x17
ButtonFlag			EQU     BASERAM+0x18

TempCounter			EQU     BASERAM+0x19

Flag                            EQU     BASERAM+0x1A
_InterruptsEnabled      	EQU     0x0
_SpaceRequired			EQU	0x1
_ShowUpTime			EQU	0x2

ByteCounter                     EQU     BASERAM+0x1B

;--------------------------------------------------------------------
LCD_Address			EQU	BASERAM+0x1C
LCD_Data			EQU	BASERAM+0x1D
;--------------------------------------------------------------------
DelayVal01			EQU	BASERAM+0x1E
DelayVal02			EQU	BASERAM+0x1F
LCD_Addr			EQU	BASERAM+0x20
LCDbyte				EQU	BASERAM+0x21
LCDdataW			EQU	BASERAM+0x22
PortDstatus			EQU	BASERAM+0x23
RAMportTemp			EQU	BASERAM+0x24
Char				EQU	BASERAM+0x25
Temp				EQU	BASERAM+0x26
PortEstatus			EQU	BASERAM+0x27
KeepPortEstatus			EQU	BASERAM+0x28

;--------------------------------------------------------------------
EncoderRotationFlags		EQU	BASERAM+0x29
_MovedL				EQU	0x0
_MovedR				EQU	0x1
EncoderCurrentState		EQU	BASERAM+0x2A
EncoderPrevState		EQU	BASERAM+0x2B

HexValue			EQU	BASERAM+0x2C

EncoderSignalStateA		EQU	BASERAM+0x2D
EncoderSignalStateB		EQU	BASERAM+0x2E

;--------------------------------------------------------------------
MainProcessOffsetH              EQU     BASERAM+0x2F
MainProcessOffsetL              EQU     BASERAM+0x30

;--------------------------------------------------------------------
ErrorCode                       EQU     BASERAM+0x31
DelayKeepWreg			EQU     BASERAM+0x32

;--------------------------------------------------------------------
Int_KeepSTATUS			EQU	BASERAM+0x33
Int_KeepWREG			EQU	BASERAM+0x34
Int_KeepBSR			EQU	BASERAM+0x35
Int_KeepPCLATU			EQU	BASERAM+0x36
Int_KeepPCLATH			EQU	BASERAM+0x37
Int_KeepFSR2H			EQU	BASERAM+0x38
Int_KeepFSR2L			EQU	BASERAM+0x39
Int_KeepLATB			EQU	BASERAM+0x3A
Int_KeepLATC			EQU	BASERAM+0x3B
Int_KeepLATD			EQU	BASERAM+0x3C
Int_KeepLATE			EQU	BASERAM+0x3D
Int_KeepTRISB			EQU	BASERAM+0x3E
Int_KeepTRISC			EQU	BASERAM+0x3F
Int_KeepTRISD			EQU	BASERAM+0x40
Int_KeepTRISE			EQU	BASERAM+0x41
Int_KeepTBLPTRH			EQU	BASERAM+0x42
Int_KeepTBLPTRL			EQU	BASERAM+0x43
Int_KeepTABLAT			EQU	BASERAM+0x44

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonState                     EQU     BASERAM+0x45    ;
ButtonFlags                     EQU     ButtonState     ;
_ButtonPressed                  EQU     4
_ButtonCurrentlyPressed         EQU     5
_ButtonReleased                 EQU     6
_ButtonTimeout                  EQU     7
ButtonCounterH                  EQU     BASERAM+0x46    ;
ButtonCounterL                  EQU     BASERAM+0x47    ;

ButtonMask                      EQU     BASERAM+0x48

ButtonLongPressCountH		EQU     BASERAM+0x49
ButtonLongPressCountL		EQU     BASERAM+0x4A

; define your button(s)
EncoderButtonState              EQU     BASERAM+0x4B
EncoderButtonFlags              EQU     EncoderButtonState
EncoderButtonCounterH           EQU     BASERAM+0x4C
EncoderButtonCounterL           EQU     BASERAM+0x4D
EncoderButtonLongPressCountH	EQU     BASERAM+0x4E
EncoderButtonLongPressCountL	EQU     BASERAM+0x4F

; define your button(s)
StartStopButtonState            EQU     BASERAM+0x50
StartStopButtonFlags            EQU     StartStopButtonState
StartStopButtonCounterH         EQU     BASERAM+0x51
StartStopButtonCounterL         EQU     BASERAM+0x52
StartStopButtonLongPressCountH	EQU     BASERAM+0x53
StartStopButtonLongPressCountL	EQU     BASERAM+0x54

;--------------------------------------------------------------------
DAC_Data			EQU	BASERAM+0x55
;--------------------------------------------------------------------
LCD_Status			EQU	BASERAM+0x56

;--------------------------------------------------------------------
RTC_Minutes			EQU	BASERAM+0x57
RTC_Seconds			EQU	BASERAM+0x58
RTC_Hours			EQU	BASERAM+0x59
SCRATCH				EQU	BASERAM+0x5A

;--------------------------------------------------------------------
LCD_X				EQU	BASERAM+0x5B
LCD_Y				EQU	BASERAM+0x5C
LCD_DDRAM_Address		EQU	BASERAM+0x5D

;--------------------------------------------------------------------
RTC_Flags			EQU	BASERAM+0x5E
_TimeUpdated			EQU	0
_NoRTC_Battery			EQU	1
SQW_PrevState			EQU	BASERAM+0x5F
SQW_CurrentState		EQU	BASERAM+0x60

;--------------------------------------------------------------------
SignalLevel			EQU	BASERAM+0x61
TempLevel			EQU	BASERAM+0x62
;--------------------------------------------------------------------
ClockFlag			EQU	BASERAM+0x63
_Alarm				EQU	0x0

;--------------------------------------------------------------------
iEE_AddressH			EQU	BASERAM+0x64
iEE_AddressL			EQU	BASERAM+0x65

;--------------------------------------------------------------------
; Relative number for selected frequency
FreqNumber			EQU	BASERAM+0x66
FreqNumberH			EQU	BASERAM+0x67
FreqNumberL			EQU	BASERAM+0x68

FreqTmrValueH			EQU	BASERAM+0x69
FreqTmrValueL			EQU	BASERAM+0x6A

;--------------------------------------------------------------------
CurrentProfileNumber		EQU	BASERAM+0x6B
CurrentProfileMinutes		EQU	BASERAM+0x6C
CurrentProfileSeconds		EQU	BASERAM+0x6D
;CurrentProfileFrequency		EQU	BASERAM+0x6E
CurrentProfileFrequencyH	EQU	BASERAM+0x6F
CurrentProfileFrequencyL	EQU	BASERAM+0x70

CurrentProfileAmplitude		EQU	BASERAM+0x71
;--------------------------------------------------------------------
MinutesCountdown		EQU	BASERAM+0x72
SecondsCountdown		EQU	BASERAM+0x73
RTC_SecondsPrev			EQU	BASERAM+0x74

;--------------------------------------------------------------------
MinimumBatteryVoltageH		EQU	BASERAM+0x75
MinimumBatteryVoltageL		EQU	BASERAM+0x76
BatteryLowCounter		EQU	BASERAM+0x77

;--------------------------------------------------------------------
StatusLED_State			EQU	BASERAM+0x83
StatusLED_StatePrev		EQU	BASERAM+0x84
StatusLED_TimeoutG		EQU	BASERAM+0x85
StatusLED_TimeoutH		EQU	BASERAM+0x86
StatusLED_TimeoutL		EQU	BASERAM+0x87
StatusLED_ElapsedTimeG		EQU	BASERAM+0x88
StatusLED_ElapsedTimeH		EQU	BASERAM+0x89
StatusLED_ElapsedTimeL		EQU	BASERAM+0x8A

;--------------------------------------------------------------------
SinCounter			EQU	BASERAM+0x8B

;--------------------------------------------------------------------
ADC_ProcessState		EQU	BASERAM+0x8C
ADC_ProcessOffsetH		EQU	BASERAM+0x8D
ADC_ProcessOffsetL		EQU	BASERAM+0x8E
ADC_DataH			EQU	BASERAM+0x8F
ADC_DataL			EQU	BASERAM+0x90
ADC_MaxH_A			EQU	BASERAM+0x91
ADC_MaxL_A			EQU	BASERAM+0x92
VoltageH_A			EQU	BASERAM+0x93
VoltageL_A			EQU	BASERAM+0x94
TempH				EQU	BASERAM+0x95
TempL				EQU	BASERAM+0x96
ADC_IntervalCounterH		EQU	BASERAM+0x97
ADC_IntervalCounterL		EQU	BASERAM+0x98
ADC_MaxH_B			EQU	BASERAM+0x99
ADC_MaxL_B			EQU	BASERAM+0x9A
VoltageH_B			EQU	BASERAM+0x9B
VoltageL_B			EQU	BASERAM+0x9C

;--------------------------------------------------------------------
IntTemp				EQU	BASERAM+0x9D

;--------------------------------------------------------------------
_tmp				EQU	BASERAM+0x9E
_i2c_byte			EQU	BASERAM+0x9F
EE_ADDR				EQU	BASERAM+0xA0
EE_DATA				EQU	BASERAM+0xA1

;--------------------------------------------------------------------
CorrectionFlag			EQU 	BASERAM+0xA2
;_FirstEntryC			EQU	0x0
_Direction			EQU	0x1
;_MenuFirstEntry			EQU	0x2

;--------------------------------------------------------------------
Hours				EQU 	BASERAM+0xA3
Minutes				EQU 	BASERAM+0xA4

;--------------------------------------------------------------------
SkipCounter			EQU 	BASERAM+0xA5

;--------------------------------------------------------------------
;TempH				EQU     BASERAM+0xA6
;TempL				EQU     BASERAM+0xA7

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
BinH1				EQU 	BASERAM+0xB5
BinL1				EQU 	BASERAM+0xB6

bcd_temp1			EQU 	BASERAM+0xB7
bcd_temp2			EQU 	BASERAM+0xB8
bcd_temp3			EQU 	BASERAM+0xB9

EE_temp				EQU 	BASERAM+0xBA
;--------------------------------------------------------------------
UT_WriteCounter			EQU 	BASERAM+0xBB
UpTimeSeconds			EQU 	BASERAM+0xBC
UpTimeMinutes			EQU 	BASERAM+0xBD
UpTimeHoursL			EQU 	BASERAM+0xBE
UpTimeHoursH			EQU 	BASERAM+0xBF

UT_WriteCounterTemp		EQU 	BASERAM+0xC0
UpTimeSecondsTemp		EQU 	BASERAM+0xC1
UpTimeMinutesTemp		EQU 	BASERAM+0xC2
UpTimeHoursL_Temp		EQU 	BASERAM+0xC3
UpTimeHoursH_Temp		EQU 	BASERAM+0xC4

;--------------------------------------------------------------------
t1				EQU 	BASERAM+0xC5
t2				EQU 	BASERAM+0xC6
t3				EQU 	BASERAM+0xC7
t4				EQU 	BASERAM+0xC8
k1				EQU 	BASERAM+0xC9
k2				EQU 	BASERAM+0xCA
k3				EQU 	BASERAM+0xCB
k4				EQU 	BASERAM+0xCC
p1				EQU 	BASERAM+0xCD
p2				EQU 	BASERAM+0xCE
d1				EQU 	BASERAM+0xCF
d2				EQU 	BASERAM+0xD0
d3				EQU 	BASERAM+0xD1
d4				EQU 	BASERAM+0xD2
cs1				EQU 	BASERAM+0xD3
cs2				EQU 	BASERAM+0xD4
cs3				EQU 	BASERAM+0xD5
cs4				EQU 	BASERAM+0xD6
cs5				EQU 	BASERAM+0xD7
TKP_Pointer			EQU 	BASERAM+0xD8
KeyPointer			EQU 	BASERAM+0xD9
MaxUpTimeH			EQU 	BASERAM+0xDA
MaxUpTimeL			EQU 	BASERAM+0xDB
CurrentKeyNumber		EQU 	BASERAM+0xDC
;--------------------------------------------------------------------
BCD_temp			EQU 	BASERAM+0xDD
BCD_ProcessOffsetH              EQU     BASERAM+0xDE
BCD_ProcessOffsetL              EQU     BASERAM+0xDF
A1				EQU     BASERAM+0xE0
;--------------------------------------------------------------------
BCD_H				EQU     BASERAM+0xE1
BCD_L				EQU     BASERAM+0xE2

