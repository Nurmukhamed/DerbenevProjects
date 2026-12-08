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

State			EQU	0x37
Offset			EQU	0x38

LED_CounterH		EQU	0x39
LED_CounterL		EQU	0x3A

OutRAM			EQU	0x3B

EE_Address		EQU	0x3E
EE_Data			EQU	0x3F

L_DelayCounterH		EQU	0x40
L_DelayCounterL		EQU	0x41

SlowdownCounter		EQU	0x42

Checksum		EQU	0x43
Effect03_Counter	EQU	0x44
CounterBeforeEE_Write	EQU	0x45

DelayVal01		EQU	0x46
DelayVal02		EQU	0x47

Flag			EQU	0x48
_FlashLED		EQU	0x0

TempCount		EQU	0x49
CurrentDigit		EQU	0x4A
ErrorCode		EQU	0x4B
HexValue		EQU	0x4C
BeginAddr		EQU	0x4D
MaxAddr			EQU	0x4E

NumberBuffer		EQU	0x50	; 16 chars

EE_Buffer		EQU	0x60	; for
EE_Signature		EQU	0x00
DialoutBuffer		EQU	0x02
_DialoutBufferLength	EQU	0x15	; D'21' - for 20 symbols and zero-term
SubscriberID		EQU	DialoutBuffer+_DialoutBufferLength
_SubscriberID_Length	EQU	0x4	; D'4' - for 3 symbols and zero-term
_EE_BufferLength	EQU	0x2+_DialoutBufferLength+_SubscriberID_Length


