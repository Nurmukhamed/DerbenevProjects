#if PIC16F84
; PIC 16F84
; 0C..4F - register file
LED_DataH		EQU	0x0C
LED_DataL		EQU	0x0D
BCD_temp		EQU	0x0E
BCD_Result		EQU	0x0F
#else
; PIC 16C622A
; 20..6F - register file
LED_DataH		EQU	0x50
LED_DataL		EQU	0x51
BCD_temp		EQU	0x52
BCD_Result		EQU	0x53
TempChar		EQU	0x54
CurrentMode		EQU	0x55
EE_StartAddr		EQU	0x56

#endif

FillInterval		EQU	0x20

PrevPortState		EQU	0x21

Offset			EQU	0x21
KeepW			EQU	0x22
KeepSTATUS		EQU	0x23

Flag			EQU	0x24
_Success		EQU	0x0
_IntComplete		EQU	0x1
_LowLevel		EQU	0x2
_DataError		EQU	0x3
_SelectDigit		EQU	0x4
_PowerIsOn		EQU	0x5

temp			EQU	0x25

; Variables for interrupt handle procedures
RAMportA		EQU	0x26	; Memory register for PortA
RAMportAtemp		EQU	0x27	; temp for WREG
RAMportB		EQU	0x28	; Memory register for PortB
RAMportBtemp		EQU	0x29	; temp for WREG

FlashCounterH		EQU	0x2A
FlashCounterL		EQU	0x2B
PowerLevelCounter	EQU	0x2C

EE_AddressL		EQU	0x2D

EE_DataL		EQU	0x2E
EE_Command		EQU	0x2F
ByteCounter		EQU	0x30
DelayVal01		EQU	0x31

ChannelNumber		EQU	0x32
PowerLevel		EQU	0x33
IR_KeyCode		EQU	0x34
IR_LengthCounterL	EQU	0x35
IR_LengthCounterH	EQU	0x36

ElapsedTimeG		EQU	0x37
ElapsedTimeH		EQU	0x38
ElapsedTimeL		EQU	0x39

TimeoutG		EQU	0x3A
TimeoutH		EQU	0x3B
TimeoutL		EQU	0x3C

State			EQU	0x3D
RX_CharsCount		EQU	0x3E

IR_BitCounter		EQU	0x3F

CompareDataH		EQU	0x40
CompareDataL		EQU	0x41
IR_BitMask		EQU	0x42

LED_Digit		EQU	0x43

IR_DataBuffer		EQU	0x44
;			EQU	0x45
;			EQU	0x46
;			EQU	0x47
_IR_DataBufferLength	EQU	0x47-IR_DataBuffer+1


PowerLevel0		EQU	0x48	;
PowerLevel1		EQU	0x49	;
PowerLevel2		EQU	0x4A	;
PowerLevel3		EQU	0x4B	;
PowerLevel4		EQU	0x4C	;
PowerLevel5		EQU	0x4D	;
PowerLevel6		EQU	0x4E	;

