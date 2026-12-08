#if PIC16F876
; 20..7F - register file
BASERAM			EQU	0x20

RAM_ChecksumH		EQU	BASERAM+0x00
RAM_ChecksumL		EQU	BASERAM+0x01

RAMportA		EQU	BASERAM+0x02
RAMportB		EQU	BASERAM+0x03
RAMportC		EQU	BASERAM+0x04

RAMportAtemp		EQU	BASERAM+0x05
RAMportBtemp		EQU	BASERAM+0x06
RAMportCtemp		EQU	BASERAM+0x07

; memory locations for LED Registers
LED_RamReg0		EQU	BASERAM+0x08
LED_RamReg1		EQU	BASERAM+0x09
LED_RamReg2		EQU	BASERAM+0x0A
LED_RamReg3		EQU	BASERAM+0x0B

;
ConnectRelayRamReg0	EQU	BASERAM+0x0C
ConnectRelayRamReg1	EQU	BASERAM+0x0D
DisconnectRelayRamReg0	EQU	BASERAM+0x0E
DisconnectRelayRamReg1	EQU	BASERAM+0x0F

DelayVal0		EQU	BASERAM+0x10

ErrorCode		EQU	BASERAM+0x11
LED_Number		EQU	BASERAM+0x12
BitNumber		EQU	BASERAM+0x13
RegisterNumber		EQU	BASERAM+0x14
Offset			EQU	BASERAM+0x15
BitMask			EQU	BASERAM+0x16
ChannelNumber		EQU	BASERAM+0x17

Flag			EQU	BASERAM+0x18
_Success		EQU	0x0
; used by PCF8583
_SecondsChanged		EQU	0x1
_MinutesChanged		EQU	0x2
_FirstEntry		EQU	0x3
_RedLed			EQU	0x4

; for rs232sw.asm
TempChar		EQU	BASERAM+0x19
RX_TempChar		EQU	BASERAM+0x1A
temp			EQU	BASERAM+0x1B
TimeoutG		EQU	BASERAM+0x1C
TimeoutH		EQU	BASERAM+0x1D
TimeoutL		EQU	BASERAM+0x1E

DelayVal01		EQU	BASERAM+0x1F
DelayVal02		EQU	BASERAM+0x20
NumberOfSeconds		EQU	BASERAM+0x21

ConnectRelayRamReg	EQU	BASERAM+0x22

; used by PCF8583
PCF_Address		EQU	BASERAM+0x23
PCF_Data		EQU	BASERAM+0x24
PCF_Command		EQU	BASERAM+0x25
ByteCounter		EQU	BASERAM+0x26

SecondsRT		EQU	BASERAM+0x27
Seconds			EQU	BASERAM+0x28
Minutes			EQU	BASERAM+0x29
Hours			EQU	BASERAM+0x2A
Years			EQU	BASERAM+0x2B

OldSeconds		EQU	BASERAM+0x2C
OldMinutes		EQU	BASERAM+0x2D

; used by DisplayHexValue
HexValue		EQU	BASERAM+0x2E

; used by terminal routines
ElapsedTimeG		EQU	BASERAM+0x2F
ElapsedTimeH		EQU	BASERAM+0x30
ElapsedTimeL		EQU	BASERAM+0x31
;TimeoutG		EQU	BASERAM+0x32
;TimeoutH		EQU	BASERAM+0x33
;TimeoutL		EQU	BASERAM+0x34
DataSetAddrH		EQU	BASERAM+0x35
DataSetAddrL		EQU	BASERAM+0x36
DataSetLength		EQU	BASERAM+0x37

CharCode		EQU	BASERAM+0x38

; used by ADC routines
ADC_DataH_temp		EQU	BASERAM+0x39
ADC_DataL_temp		EQU	BASERAM+0x3A
SampleCounter		EQU	BASERAM+0x3B
ADC_CounterH		EQU	BASERAM+0x3C
ADC_CounterL		EQU	BASERAM+0x3D
ADC_DataS		EQU	BASERAM+0x3E ; word (+0=L, +1=H)

; used by mathematical routines
TempArg1		EQU	BASERAM+0x40	; 2 bytes
TempArg0		EQU	BASERAM+0x42	; 2 bytes
TempResult0		EQU	BASERAM+0x44	; 2 bytes
TempResult1		EQU	BASERAM+0x46	; 2 bytes

ResultS			EQU	BASERAM+0x48	; 2 bytes
TempByte0		EQU	BASERAM+0x4A
TempByte1		EQU	BASERAM+0x4B
TempByte2		EQU	BASERAM+0x4C
TempByte3		EQU	BASERAM+0x4D
TempByte4		EQU	BASERAM+0x4E

LED_FlashCounter	EQU	BASERAM+0x4F
EE_Address		EQU	BASERAM+0x50
EE_Data			EQU	BASERAM+0x51

BCD_temp		EQU	BASERAM+0x52
CurrentLineState	EQU	BASERAM+0x53
NewLineState		EQU	BASERAM+0x54

NumberOfLines		EQU	BASERAM+0x55

; do not modify this order
LED_FlashMask0		EQU	BASERAM+0x56
LED_FlashMask1		EQU	BASERAM+0x57
LED_FlashMask2		EQU	BASERAM+0x58
LED_FlashMask3		EQU	BASERAM+0x59

KeepFSR			EQU	BASERAM+0x5A
CurrentDigit		EQU	BASERAM+0x5B

; UpdateRegX
OriginalFSR		EQU	BASERAM+0x5C
AddressOfRamReg		EQU	BASERAM+0x5D

MaxTalkTimeC		EQU	BASERAM+0x5E

; Array for all lines (0x00..0x0F)
PrevLineState		EQU	0xA0		; in page 01
TalkTimeCounters	EQU	0xB0		; in page 01
TooLongTalkFlags	EQU	0xC0		; 2 bytes
TimeCharBuffer		EQU	0xC2		; 6 chars
_TimeCharBufferLength	EQU	D'6'

; EEPROM Area locations
_EE_NumberOfLines	EQU	0x02
_EE_MaxTalkTime		EQU	0x03

#endif

