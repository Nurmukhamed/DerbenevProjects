#if PIC16F877
; 00..FF	
BASERAM				EQU	0x20
#endif

;--------------------------------------------------------------------
RAM_ChecksumH			EQU	BASERAM+0x00
RAM_ChecksumL			EQU	BASERAM+0x01

;--------------------------------------------------------------------
RAMportA			EQU	BASERAM+0x02
RAMportB			EQU	BASERAM+0x03
RAMportC			EQU	BASERAM+0x04
;--------------------------------------------------------------------
MainProcessState		EQU	BASERAM+0x05
MainProcessStatePrev		EQU	BASERAM+0x06

;--------------------------------------------------------------------
DataSetAddrH			EQU	BASERAM+0x07
DataSetAddrL			EQU	BASERAM+0x08
DataSetLength			EQU	BASERAM+0x09
ByteCounter			EQU	BASERAM+0x0A

Offset				EQU	BASERAM+0x0B
;--------------------------------------------------------------------
; used by rs232sw.asm
TempChar			EQU	BASERAM+0x0D
; used by bootldr, rs232sw
RX_TempChar			EQU	BASERAM+0x0E
temp				EQU	BASERAM+0x0F

DelayValueL			EQU	BASERAM+0x10
DelayValueH			EQU	BASERAM+0x11

RX_ErrorCode			EQU	BASERAM+0x12

ReceivedByte			EQU	BASERAM+0x13
ErrorCode			EQU	BASERAM+0x14

HexValue			EQU	BASERAM+0x15

ActLED_ElapsedTimeG		EQU	BASERAM+0x16
ActLED_ElapsedTimeH		EQU	BASERAM+0x17
ActLED_ElapsedTimeL		EQU	BASERAM+0x18

ActLED_TimeoutG			EQU	BASERAM+0x19
ActLED_TimeoutH			EQU	BASERAM+0x1A
ActLED_TimeoutL			EQU	BASERAM+0x1B

;--------------------------------------------------------------------
BitMask				EQU	BASERAM+0x1C
ScanMask			EQU	BASERAM+0x1D
DTMF_Code			EQU	BASERAM+0x1E

; used by CriticalError
LED_FlashCounter		EQU	BASERAM+0x1F

;--------------------------------------------------------------------
ActLED_State			EQU	BASERAM+0x20
ActLED_StatePrev		EQU	BASERAM+0x21

; variables used for calculating branch address
OffsetL				EQU	BASERAM+0x22	; 
OffsetH				EQU	BASERAM+0x23	; 

;--------------------------------------------------------------------
ADC_CounterH			EQU	BASERAM+0x24
ADC_CounterL			EQU	BASERAM+0x25

LineVoltageI			EQU	BASERAM+0x26

NumberLength			EQU	BASERAM+0x27

ADC_DataH			EQU	BASERAM+0x28
ADC_DataL			EQU	BASERAM+0x29

;--------------------------------------------------------------------
; used by Bin2BCD
bcd1				EQU	BASERAM+0x2A
bcd2				EQU	BASERAM+0x2B
bcd3				EQU	BASERAM+0x2C
BinH				EQU	BASERAM+0x2D	;
BinL				EQU	BASERAM+0x2E	;

DropoutTimeH			EQU	BinH
DropoutTimeL			EQU	BinL
;--------------------------------------------------------------------
ElapsedTimeG			EQU	BASERAM+0x2F
ElapsedTimeH			EQU	BASERAM+0x30
ElapsedTimeL			EQU	BASERAM+0x31

TimeoutG			EQU	BASERAM+0x32
TimeoutH			EQU	BASERAM+0x33
TimeoutL			EQU	BASERAM+0x34

CallAttemptsRetryCounter	EQU	BASERAM+0x35

;--------------------------------------------------------------------
PCF_Address			EQU	BASERAM+0x36
PCF_Data			EQU	BASERAM+0x37
PCF_Command			EQU	BASERAM+0x38

DigitsCounter			EQU	BASERAM+0x39

SecondsRT			EQU	BASERAM+0x3A
Seconds				EQU	BASERAM+0x3B
Minutes				EQU	BASERAM+0x3C
Hours				EQU	BASERAM+0x3D
Years				EQU	BASERAM+0x3E

OldSeconds			EQU	BASERAM+0x3F
OldMinutes			EQU	BASERAM+0x40

Flag				EQU	BASERAM+0x41
_Success			EQU	0x0
_SecondsChanged			EQU	0x1
_MinutesChanged			EQU	0x2
_EnableLogging			EQU	0x3
_RingTest			EQU	0x4

RAMportD			EQU	BASERAM+0x42
RAMportE			EQU	BASERAM+0x43
;--------------------------------------------------------------------
CurrentDigit			EQU	BASERAM+0x44
TempCount			EQU	BASERAM+0x45

KeepFSR				EQU	BASERAM+0x46
StringNumber			EQU	BASERAM+0x47
StringAddressH			EQU	BASERAM+0x48
StringAddressL			EQU	BASERAM+0x49

LineVoltage			EQU	BASERAM+0x4A
;--------------------------------------------------------------------

TempResult0		EQU	BASERAM+0x4B	; word
TempArg0		EQU	BASERAM+0x4D	; word
TempResult1		EQU	BASERAM+0x4F	; word
TempArg1		EQU	BASERAM+0x51	; word
TempByte0		EQU	BASERAM+0x53
TempByte1		EQU	BASERAM+0x54
TempByte2		EQU	BASERAM+0x55
TempByte3		EQU	BASERAM+0x56
TempByte4		EQU	BASERAM+0x57

;--------------------------------------------------------------------
iEE_Address			EQU	BASERAM+0x58
iEE_Data			EQU	BASERAM+0x59

;--------------------------------------------------------------------
ParameterType			EQU	BASERAM+0x5A
Digit8				EQU	BASERAM+0x5B
StringLength			EQU	BASERAM+0x5C

;--------------------------------------------------------------------
Hex16H				EQU	TempByte3
Hex16L				EQU	TempByte4

;--------------------------------------------------------------------
ProgMemPtrH			EQU	BASERAM+0x5D
ProgMemPtrL			EQU	BASERAM+0x5E
ParameterLength			EQU	BASERAM+0x5F

;--------------------------------------------------------------------
;CallLengthH			EQU	BASERAM+0x36
;CallLengthL			EQU	BASERAM+0x37

;--------------------------------------------------------------------
;TX_QueueTemp			EQU	BASERAM+0x34	; temp
;TTX_QueueTemp			EQU	BASERAM+0x35	; temp

;--------------------------------------------------------------------
TerminalTextBuffer		EQU	0xA0	; +0xA0..+0xDF
_TerminalTextBufferLength	EQU	0x40

;--------------------------------------------------------------------
NumberBuffer			EQU	0xE0
_NumberBufferLength		EQU	D'16'	; max

OperatorNumber			EQU	0xF0
_OperatorNumberLength		EQU	D'16'	; max

