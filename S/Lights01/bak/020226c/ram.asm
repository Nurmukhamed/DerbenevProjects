; PIC16C622A
; 20..7Fh
; port mirror variables 
temp			EQU	0x20

; Variables for interrupt handle procedures
RAMportA		EQU	0x21	; Memory register for PortA
RAMportAtemp		EQU	0x22	; temp for WREG
RAMportB		EQU	0x23	; Memory register for PortB
RAMportBtemp		EQU	0x24	; temp for WREG

; begin - do not modify the following order
ButtonStage		EQU	0x25	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	0x26	;
ButtonCounterL		EQU	0x27	;

ModeButtonStage		EQU	0x28	;
ModeButtonFlags		EQU	ModeButtonStage
ModeButtonCounterH	EQU	0x29
ModeButtonCounterL	EQU	0x2A

SpeedButtonStage	EQU	0x2B	;
SpeedButtonFlags	EQU	SpeedButtonStage
SpeedButtonCounterH	EQU	0x2C
SpeedButtonCounterL	EQU	0x2D

NumberButtonStage	EQU	0x2E	;
NumberButtonFlags	EQU	NumberButtonStage
NumberButtonCounterH	EQU	0x2F
NumberButtonCounterL	EQU	0x30

; end

ButtonMask		EQU	0x31

Flag1			EQU	0x32
_ModeButtonPressed	EQU	0x0
_SpeedButtonPressed	EQU	0x1
_SpeedUpdateDirection	EQU	0x2
_ShowSpeedDirection	EQU	0x3
_NumberButtonPressed	EQU	0x4
_EE_WriteSignal		EQU	0x5
_LightDirection		EQU	0x6
_EnableEEPROM_Write	EQU	0x7

State			EQU	0x33
Offset			EQU	0x34

LED_CounterH		EQU	0x35
LED_CounterL		EQU	0x36

OutRAM			EQU	0x37

DelayCounterH		EQU	0x38
DelayCounterL		EQU	0x39

EE_Address		EQU	0x3A
EE_Data			EQU	0x3B

L_DelayCounterH		EQU	0x3C
L_DelayCounterL		EQU	0x3D

SlowdownCounter		EQU	0x3E

Checksum		EQU	0x3F
Effect01_Counter	EQU	0x40
Effect02_Counter	EQU	0x41
Effect03_Counter	EQU	0x42
CounterBeforeEE_Write	EQU	0x43

DelayVal01		EQU	0x44
DelayVal02		EQU	0x45

NumberOfChannels	EQU	0x46
ErrorCode		EQU	0x47

EE_Buffer		EQU	0x48	; for sig+1+2+1(checksum)
_EE_BufferLength	EQU	0x6

