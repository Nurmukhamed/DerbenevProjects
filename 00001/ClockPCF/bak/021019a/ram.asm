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

temp				EQU	BASERAM+0x12

Minutes				EQU	BASERAM+0x13
Seconds				EQU	BASERAM+0x14

; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x15	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x16	;
ButtonCounterL			EQU	BASERAM+0x17	;

SelectButtonStage		EQU	BASERAM+0x18	;
SelectButtonFlags		EQU	SelectButtonStage
SelectButtonCounterH		EQU	BASERAM+0x19
SelectButtonCounterL		EQU	BASERAM+0x1A

CorrectionButtonStage		EQU	BASERAM+0x1B	;
CorrectionButtonFlags		EQU	CorrectionButtonStage
CorrectionButtonCounterH	EQU	BASERAM+0x1C
CorrectionButtonCounterL	EQU	BASERAM+0x1D

ErrorCode			EQU	BASERAM+0x1E
ButtonMask			EQU	BASERAM+0x1F

