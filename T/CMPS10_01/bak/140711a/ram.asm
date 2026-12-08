;#if PIC16F688
; 20..7F - register file
BASERAM			EQU	0x20

;#endif

RAMportA		EQU	BASERAM+0x00
RAMportC		EQU	BASERAM+0x01
temp			EQU	BASERAM+0x02
LED_Digit		EQU	BASERAM+0x03
Offset			EQU	BASERAM+0x04
RefreshCounter		EQU	BASERAM+0x05
Digit0			EQU	BASERAM+0x06
Digit1			EQU	BASERAM+0x07
Digit2			EQU	BASERAM+0x08
RefreshOffset		EQU	BASERAM+0x09

PollCounter		EQU	BASERAM+0x0A

ErrorCode		EQU	BASERAM+0x0B

EE_AddressH		EQU	BASERAM+0x0C
EE_AddressL		EQU	BASERAM+0x0D
EE_DataL		EQU	BASERAM+0x0E
ByteCounter		EQU	BASERAM+0x0F
EE_Command		EQU	BASERAM+0x10

Reg02			EQU	BASERAM+0x11
Reg03			EQU	BASERAM+0x12

BinH			EQU	BASERAM+0x1F
BinL			EQU	BASERAM+0x20
bcd1			EQU	BASERAM+0x21
bcd2			EQU	BASERAM+0x22
bcd3			EQU	BASERAM+0x23

LED_Flags		EQU	BASERAM+0x2D
_FlashDigit0		EQU	0x0
_FlashDigit1		EQU	0x1
_FlashDigit2		EQU	0x2
_ADC_ResultUpdated	EQU	0x3
_FlashFlag		EQU	0x4

LED_FlashCounterH	EQU	BASERAM+0x2E
LED_FlashCounterL	EQU	BASERAM+0x2F

;VoltageH		EQU	BASERAM+0x30
;VoltageL		EQU	BASERAM+0x31

TimeoutG		EQU	BASERAM+0x32
TimeoutH		EQU	BASERAM+0x33
TimeoutL		EQU	BASERAM+0x34
ElapsedTimeG		EQU	BASERAM+0x35
ElapsedTimeH		EQU	BASERAM+0x36
ElapsedTimeL		EQU	BASERAM+0x37

MainProcessState	EQU	BASERAM+0x38

Flag			EQU	BASERAM+0x3B
;_FirstEntry		EQU	0x0
;_FirstEntryC		EQU	0x1
;_Direction		EQU	0x2
_Success		EQU	0x3

BrightnessLevel		EQU	BASERAM+0x44
MaxRefreshValue		EQU	BASERAM+0x45
RefreshValue		EQU	BASERAM+0x46
