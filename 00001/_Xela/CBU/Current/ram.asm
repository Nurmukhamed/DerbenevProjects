; PIC16F873
; 20..7Fh
; port mirror variables 
temp			EQU	0x20
DelayCounterH		EQU	0x21
DelayCounterL		EQU	0x22
TempChar		EQU	0x23
RX_TempChar		EQU	0x24

DTMF_Code		EQU	0x25
BitMask			EQU	0x26
ScanMask		EQU	0x27

; Variables for interrupt handle procedures
RAMportA		EQU	0x28	; Memory register for PortA
RAMportAtemp		EQU	0x29	; temp for WREG
RAMportB		EQU	0x2A	; Memory register for PortB
RAMportBtemp		EQU	0x2B	; temp for WREG

SelectCode		EQU	0x2C

TimeoutG		EQU	0x2D
TimeoutH		EQU	0x2E
TimeoutL		EQU	0x2F
ElapsedTimeG		EQU	0x30
ElapsedTimeH		EQU	0x31
ElapsedTimeL		EQU	0x32

DataSetAddrH		EQU	0x33
DataSetAddrL		EQU	0x34
DataSetLength		EQU	0x35
ByteCounter		EQU	0x36

Offset			EQU	0x38

LED_CounterH		EQU	0x39
LED_CounterL		EQU	0x3A

EE_Address		EQU	0x3B
EE_Data			EQU	0x3C

L_DelayCounterH		EQU	0x3D
L_DelayCounterL		EQU	0x3E

DelayTemp1		EQU	0x3F

DelayVal01		EQU	0x40
DelayVal02		EQU	0x41

Flag			EQU	0x42
_FlashLED		EQU	0x0
_ToneGen		EQU	0x1
_ToneDetect		EQU	0x2
_EnterPassword		EQU	0x3
_T1_LED			EQU	0x4	; LED is used either for T1 or T2
_DTMF_Error		EQU	0x5
_EnableDialLastDigit	EQU	0x6

TempCount		EQU	0x43
CurrentDigit		EQU	0x44
ErrorCode		EQU	0x45
HexValue		EQU	0x46
BeginAddr		EQU	0x47
MaxAddr			EQU	0x48

StateDI			EQU	0x49
CounterDI_H		EQU	0x4A
CounterDI_L		EQU	0x4B

FlagD			EQU	0x4C
_DialoutStart		EQU	0x0
_DO_DigitInterval	EQU	0x1
_DO_PauseInterval	EQU	0x2

StateDO			EQU	0x4D
CounterDO_H		EQU	0x4E
CounterDO_L		EQU	0x4F
DO_Task			EQU	0x50
_DO_Provider		EQU	0x0
_DO_ProviderL		EQU	0x1
_DO_Subscriber		EQU	0x2
_DO_UserNumber		EQU	0x3

KeepW			EQU	0x51

OutgoingDigitsCounter	EQU	0x52

DialinDigitsCounter	EQU	0x53
RingPulseCounter	EQU	0x54
PasswordCharsCounter	EQU	0x54	; the same

PrevSignalLevel		EQU	0x55
CurrentSignalLevel	EQU	0x56
SignalTransitionCounter	EQU	0x57

State1			EQU	0x58
Flags1			EQU	0x59

State2			EQU	0x5A
Flags2			EQU	0x5B
_LineIsOk		EQU	0x0

TempCounter1		EQU	0x5C
LastDialledFSR		EQU	0x5D
TempFSR			EQU	0x5E
HUP_Counter		EQU	0x5F

; in BANK 1
EE_Buffer		EQU	0xA0	; for
EE_Signature		EQU	0x00
DialoutBuffer		EQU	0x02
_DialoutBufferLength	EQU	0x15	; D'21' - for 20 symbols and zero-term
SubscriberID		EQU	DialoutBuffer+_DialoutBufferLength
_SubscriberID_Length	EQU	0x4	; D'4' - for 3 symbols and zero-term
Prefix			EQU	SubscriberID+_SubscriberID_Length
_PrefixLength		EQU	0x4	; 3+zero-term
Password		EQU	Prefix+_PrefixLength
_PasswordLength		EQU	0x08	; 7+0x00
_EE_BufferLength	EQU	0x2+_DialoutBufferLength+_SubscriberID_Length+_PrefixLength+_PasswordLength

; BANK 1
DialinNumberBuffer	EQU	0xC0	; 16 chars
_DialinNumberBufferLength	EQU	D'15'	; +1 - zero term.

PasswordBuffer		EQU	DialinNumberBuffer+_DialinNumberBufferLength
_PasswordLength		EQU	0x8
TempBuffer		EQU	PasswordBuffer+_PasswordLength

