; PIC16C622A
; 20..7Fh
; port mirror variables 
temp			EQU	0x20

; Variables for interrupt handle procedures
RAMportA		EQU	0x28	; Memory register for PortA
RAMportAtemp		EQU	0x29	; temp for WREG
RAMportB		EQU	0x2A	; Memory register for PortB
RAMportBtemp		EQU	0x2B	; temp for WREG

; begin - do not modify the following order
ButtonStage		EQU	0x2C	;
ButtonFlags		EQU	ButtonStage	;
_ButtonPressed		EQU	4
_ButtonCurrentlyPressed	EQU	5
_ButtonReleased		EQU	6
_ButtonTimeout		EQU	7
ButtonCounterH		EQU	0x2D	;
ButtonCounterL		EQU	0x2E	;

ModeButtonStage		EQU	0x2F	;
ModeButtonFlags		EQU	ModeButtonStage
ModeButtonCounterH	EQU	0x30
ModeButtonCounterL	EQU	0x31

SpeedButtonStage	EQU	0x32	;
SpeedButtonFlags	EQU	SpeedButtonStage
SpeedButtonCounterH	EQU	0x33
SpeedButtonCounterL	EQU	0x34

; end

ButtonMask		EQU	0x35

Flag1			EQU	0x36
_ModeButtonPressed	EQU	0x0
_SpeedButtonPressed	EQU	0x1
_SpeedUpdateDirection	EQU	0x2
_ShowSpeedDirection	EQU	0x3
_EE_WriteSignal		EQU	0x4

_EnableEEPROM_Write	EQU	0x7

State			EQU	0x37
Offset			EQU	0x38

LED_CounterH		EQU	0x39
LED_CounterL		EQU	0x3A

OutRAM			EQU	0x3B

DelayCounterH		EQU	0x3C
DelayCounterL		EQU	0x3D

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

EE_Buffer		EQU	0x48	; for sig+1+2+1(checksum)
_EE_BufferLength	EQU	0x5
