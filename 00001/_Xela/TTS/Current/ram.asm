; PIC 16F877
; 0C..4F - register file 20..7Fh (on page #0)

; port mirror variables 
RAMportA		EQU	0x20	; Memory register for PortA
RAMportB		EQU	0x21	; Memory register for PortB
RAMportC		EQU	0x22	; Memory register for PortC
RAMportD		EQU	0x23	; Memory register for PortD
RAMportE		EQU	0x24	; Memory register for PortE

RAMportAtemp		EQU	0x25	; Memory register for PortA
RAMportBtemp		EQU	0x26	; Memory register for PortB
RAMportCtemp		EQU	0x27	; Memory register for PortC
RAMportDtemp		EQU	0x28	; Memory register for PortD
RAMportEtemp		EQU	0x29	; Memory register for PortE

temp			EQU	0x2A
Offset			EQU	0x2B
LED_Digit		EQU	0x2C

ButtonState		EQU	0x2D
LED_temp		EQU	0x2E
LED_DataH		EQU	0x2F
LED_DataL		EQU	0x30
CurrentDigit		EQU	0x31
TempCount		EQU	0x32

TimeoutG		EQU	0x33
TimeoutH		EQU	0x34
TimeoutL		EQU	0x35
ElapsedTimeG		EQU	0x36
ElapsedTimeH		EQU	0x37
ElapsedTimeL		EQU	0x38

DelayTemp1		EQU	0x39
DelayTemp2		EQU	0x3A
DelayTemp3		EQU	0x3b

RingState		EQU	0x3C

ErrorCode		EQU	0x3D
ButtonMask		EQU	0x3E
State			EQU	0x3F

; begin - do not modify the following order
ButtonStage		EQU	0x40	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	0x41	;
ButtonCounterL		EQU	0x42	;

SelectButtonStage	EQU	0x43	;
SelectButtonFlags	EQU	SelectButtonStage
SelectButtonCounterH	EQU	0x44
SelectButtonCounterL	EQU	0x45

PlusButtonStage		EQU	0x46	;
PlusButtonFlags		EQU	PlusButtonStage
PlusButtonCounterH	EQU	0x47
PlusButtonCounterL	EQU	0x48

MinusButtonStage	EQU	0x49	;
MinusButtonFlags	EQU	MinusButtonStage
MinusButtonCounterH	EQU	0x4A
MinusButtonCounterL	EQU	0x4B
; end

KeepW			EQU	0x4C
DigitsCounter		EQU	0x4D

FlashCountH		EQU	0x4E
FlashCountL		EQU	0x4F

Flag			EQU	0x50
_ToneGen		EQU	0x0
_FlashLED		EQU	0x1
_CheckDigitTimeout	EQU	0x2
_DTMF_Dial		EQU	0x3

RingCounter		EQU	0x51

