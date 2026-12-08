#if PIC16F628
; 20..7F - register file
BASERAM			EQU	0x20
#endif

FillInterval		EQU	BASERAM+0x00

PrevPortState		EQU	BASERAM+0x01

Offset			EQU	BASERAM+0x02
KeepW			EQU	BASERAM+0x03
KeepSTATUS		EQU	BASERAM+0x04

Flag			EQU	BASERAM+0x05
_Success		EQU	0x0
_IntComplete		EQU	0x1
_LowLevel		EQU	0x2
_SelectDigit		EQU	0x3
_PowerIsOn		EQU	0x4
_UK103P			EQU	0x5

temp			EQU	BASERAM+0x06

; Variables for interrupt handle procedures
RAMportA		EQU	BASERAM+0x07	; Memory register for PortA
RAMportAtemp		EQU	BASERAM+0x08	; temp for WREG
RAMportB		EQU	BASERAM+0x09	; Memory register for PortB
RAMportBtemp		EQU	BASERAM+0x0A	; temp for WREG

FlashCounterH		EQU	BASERAM+0x0B
FlashCounterL		EQU	BASERAM+0x0C
PowerLevelCounter	EQU	BASERAM+0x0D

EE_AddressL		EQU	BASERAM+0x0E

EE_DataL		EQU	BASERAM+0x0F
EE_Command		EQU	BASERAM+0x10
ByteCounter		EQU	BASERAM+0x11
DelayVal01		EQU	BASERAM+0x12

ChannelNumber		EQU	BASERAM+0x13
PowerLevel		EQU	BASERAM+0x14
;IR_KeyCode		EQU	BASERAM+0x15
IR_LengthCounterL	EQU	BASERAM+0x16
IR_LengthCounterH	EQU	BASERAM+0x17

ElapsedTimeG		EQU	BASERAM+0x18
ElapsedTimeH		EQU	BASERAM+0x19
ElapsedTimeL		EQU	BASERAM+0x1A

TimeoutG		EQU	BASERAM+0x1B
TimeoutH		EQU	BASERAM+0x1C
TimeoutL		EQU	BASERAM+0x1D

State			EQU	BASERAM+0x1E
RX_CharsCount		EQU	BASERAM+0x1F

IR_BitCounter		EQU	BASERAM+0x20

CompareDataH		EQU	BASERAM+0x21
CompareDataL		EQU	BASERAM+0x22
IR_BitMask		EQU	BASERAM+0x23

LED_Digit		EQU	BASERAM+0x24

PowerLevel0		EQU	BASERAM+0x25	;
PowerLevel1		EQU	BASERAM+0x26	;
PowerLevel2		EQU	BASERAM+0x27	;
PowerLevel3		EQU	BASERAM+0x28	;
PowerLevel4		EQU	BASERAM+0x29	;
PowerLevel5		EQU	BASERAM+0x2A	;
PowerLevel6		EQU	BASERAM+0x2B	;

DebugVar		EQU	BASERAM+0x2C

LED_DataH		EQU	BASERAM+0x2D
LED_DataL		EQU	BASERAM+0x2E
BCD_temp		EQU	BASERAM+0x2F
BCD_Result		EQU	BASERAM+0x30
TempChar		EQU	BASERAM+0x31
CurrentMode		EQU	BASERAM+0x32
EE_StartAddr		EQU	BASERAM+0x33
Source			EQU	BASERAM+0x34
Power			EQU	BASERAM+0x35
PollCounter		EQU	BASERAM+0x36
RX_TempChar		EQU	BASERAM+0x37
IR_Data			EQU	BASERAM+0x38

IR_DataBuffer		EQU	BASERAM+0x40
;			EQU	BASERAM+0x41
;			EQU	BASERAM+0x42
;			EQU	BASERAM+0x43
_IR_DataBufferLength	EQU	BASERAM+0x43-IR_DataBuffer+1

;--------------------------------------------------------------------
; EEPROM locations
_EE_CurrentMode		EQU	0x02
_EE_OnOffStatus		EQU	0x03
