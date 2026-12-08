; PIC16F870
; 20..7Fh
; port mirror variables 

BASERAM				EQU	0x20

RAMportA			EQU	BASERAM+0x00	; Memory register for PortA
RAMportAtemp			EQU	BASERAM+0x01	; temp for WREG
RAMportB			EQU	BASERAM+0x02	; Memory register for PortB
RAMportBtemp			EQU	BASERAM+0x03	; temp for WREG
RAMportC			EQU	BASERAM+0x04	; Memory register for PortB
RAMportCtemp			EQU	BASERAM+0x05	; temp for WREG

Offset				EQU	BASERAM+0x06
LED_Digit			EQU	BASERAM+0x07

Digit0				EQU	BASERAM+0x08
Digit1				EQU	BASERAM+0x09
Digit2				EQU	BASERAM+0x0A
Digit3				EQU	BASERAM+0x0B

RefreshCounter			EQU	BASERAM+0x0C

PCF_Address			EQU	BASERAM+0x0D
PCF_Data			EQU	BASERAM+0x0E
PCF_Command			EQU	BASERAM+0x0F
ByteCounter			EQU	BASERAM+0x10

Flag				EQU	BASERAM+0x11
_Success			EQU	0x0
_TimeUpdated			EQU	0x1
_SelectButtonFlag		EQU	0x2
_CorrectionButtonFlag		EQU	0x3

temp				EQU	BASERAM+0x12

State				EQU	BASERAM+0x13

Months				EQU	BASERAM+0x14
Days				EQU	BASERAM+0x15
Hours				EQU	BASERAM+0x16
Minutes				EQU	BASERAM+0x17
Seconds				EQU	BASERAM+0x18

; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x19	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x1A	;
ButtonCounterL			EQU	BASERAM+0x1B	;

SelectButtonStage		EQU	BASERAM+0x1C	;
SelectButtonFlags		EQU	SelectButtonStage
SelectButtonCounterH		EQU	BASERAM+0x1D
SelectButtonCounterL		EQU	BASERAM+0x1E

CorrectionButtonStage		EQU	BASERAM+0x1F	;
CorrectionButtonFlags		EQU	CorrectionButtonStage
CorrectionButtonCounterH	EQU	BASERAM+0x20
CorrectionButtonCounterL	EQU	BASERAM+0x21

ErrorCode			EQU	BASERAM+0x22
ButtonMask			EQU	BASERAM+0x23
CorrectionState			EQU	BASERAM+0x24

DelayVal01			EQU	BASERAM+0x25
DelayVal02			EQU	BASERAM+0x26

AlarmHours			EQU	BASERAM+0x27
AlarmMinutes			EQU	BASERAM+0x28
AlarmSeconds			EQU	BASERAM+0x29

; temperature variables
;DelayTemp			EQU	BASERAM+0x2A
DSMAG				EQU	BASERAM+0x2B
DSSIGN				EQU	BASERAM+0x2C
DS1820TX_Data			EQU	BASERAM+0x2D
DS1820RX_Data			EQU	DS1820RX_Data
;ByteCounter			EQU	BASERAM+0x00

;TimeDisplayTime		EQU	BASERAM+0x2F
;DateDisplayTime		EQU	BASERAM+0x30
;TemperatureDisplayTime		EQU	BASERAM+0x31

CurrentTemperature		EQU	BASERAM+0x32
T_Counter			EQU	BASERAM+0x33
BCD_Result			EQU	BASERAM+0x34
BCD_temp			EQU	BASERAM+0x35

TimeoutG			EQU	BASERAM+0x36
TimeoutH			EQU	BASERAM+0x37
TimeoutL			EQU	BASERAM+0x38
ElapsedTimeG			EQU	BASERAM+0x39
ElapsedTimeH			EQU	BASERAM+0x3A
ElapsedTimeL			EQU	BASERAM+0x3B

EE_Address			EQU	BASERAM+0x3C
EE_Data				EQU	BASERAM+0x3D
CurrentIndicationTime		EQU	BASERAM+0x3E

DelayTemp			EQU	BASERAM+0x3F

EE_Buffer			EQU	BASERAM+0x40
;Signature			EQU	EE_Buffer+0x00	; 2 bytes
TimeIndicationTime		EQU	EE_Buffer+0x02
DateIndicationTime		EQU	EE_Buffer+0x03
TemperatureIndicationTime	EQU	EE_Buffer+0x04
_EE_BufferLength		EQU	0x05

