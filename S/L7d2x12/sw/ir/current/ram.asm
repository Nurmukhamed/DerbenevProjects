; PIC12F675
; 20..5F - register file
BASERAM			EQU	0x20

TempChar		EQU	BASERAM+0x00

Offset			EQU	BASERAM+0x01
KeepW			EQU	BASERAM+0x02
KeepSTATUS		EQU	BASERAM+0x03

Flag			EQU	BASERAM+0x04
_LowLevel		EQU	0x0
_UK103P			EQU	0x1
#if IR_SINGLE
_ValidIR_Code		EQU	0x2
#endif

temp			EQU	BASERAM+0x05

; Variables for interrupt handle procedures
RAM_GPIO		EQU	BASERAM+0x06	; Memory register for GPIO
RAM_GPIOtemp		EQU	BASERAM+0x07	; temp for WREG

DelayVal01		EQU	BASERAM+0x0A

IR_KeyCode		EQU	BASERAM+0x0B
IR_LengthCounterL	EQU	BASERAM+0x0C
IR_LengthCounterH	EQU	BASERAM+0x0D

ElapsedTimeG		EQU	BASERAM+0x0E
ElapsedTimeH		EQU	BASERAM+0x0F
ElapsedTimeL		EQU	BASERAM+0x10

TimeoutG		EQU	BASERAM+0x11
TimeoutH		EQU	BASERAM+0x12
TimeoutL		EQU	BASERAM+0x13

State			EQU	BASERAM+0x14
RX_CharsCount		EQU	BASERAM+0x15

IR_BitCounter		EQU	BASERAM+0x16

CompareDataH		EQU	BASERAM+0x17
CompareDataL		EQU	BASERAM+0x18
IR_BitMask		EQU	BASERAM+0x19


IR_DataBuffer		EQU	BASERAM+0x1A
;			EQU	BASERAM+0x1B
;			EQU	BASERAM+0x1C
;			EQU	BASERAM+0x1D	; *
_IR_DataBufferLength	EQU	BASERAM+0x1D-IR_DataBuffer+1

