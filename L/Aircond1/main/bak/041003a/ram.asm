#if PIC16F819
; PIC 16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01

DelayVal01		EQU	BASERAM+0x02
DelayVal02		EQU	BASERAM+0x03
DelayVal03		EQU	BASERAM+0x04

LoopCounter		EQU	BASERAM+0x05

EE_Address		EQU	BASERAM+0x06
EE_Data			EQU	BASERAM+0x07

;--------------------------------------------------------------------
; used by fant_ird.asm
Flag			EQU	BASERAM+0x08
_LowLevel		EQU	0x0
_VoltageTransition	EQU	0x1
_CurrentDeltaSign	EQU	0x2
_PrevDeltaSign		EQU	0x3

IR_ProcessState		EQU	BASERAM+0x09
IR_LengthCounterH	EQU	BASERAM+0x0A
IR_LengthCounterL	EQU	BASERAM+0x0B
Offset			EQU	BASERAM+0x0C
CodeBuffer		EQU	BASERAM+0x0D
CodeBufferEnd		EQU	BASERAM+0x12	; for 6 bytes
BitCounter		EQU	BASERAM+0x13
BitMask			EQU	BASERAM+0x14

TimeoutG		EQU	BASERAM+0x15
TimeoutH		EQU	BASERAM+0x16
TimeoutL		EQU	BASERAM+0x17
ElapsedTimeG		EQU	BASERAM+0x18
ElapsedTimeH		EQU	BASERAM+0x19
ElapsedTimeL		EQU	BASERAM+0x1A
; if DISPLAY_RAW_CODES used (for testing only)
;SkipCounter		EQU	BASERAM+0x1B


ReturnCode		EQU	BASERAM+0x1C


;--------------------------------------------------------------------
; used by: fant_irg.asm
FreqCounter		EQU	BASERAM+0x1D
;--------------------------------------------------------------------
IR_ByteToSend		EQU	BASERAM+0x1E

;--------------------------------------------------------------------
; used by adc819.asm
ADC_DataG_temp		EQU	BASERAM+0x1F
ADC_DataH_temp		EQU	BASERAM+0x20
ADC_DataL_temp		EQU	BASERAM+0x21
SampleCounter		EQU	BASERAM+0x22
ADC_CounterH		EQU	BASERAM+0x23
ADC_CounterL		EQU	BASERAM+0x24
ADC_ResultH		EQU	BASERAM+0x25
ADC_ResultL		EQU	BASERAM+0x26

;--------------------------------------------------------------------
ADC_PeakVoltageH	EQU	BASERAM+0x27
ADC_PeakVoltageL	EQU	BASERAM+0x28

ADC_DeltaH		EQU	BASERAM+0x29
ADC_DeltaL		EQU	BASERAM+0x2A

ADC_ResultH_Prev	EQU	BASERAM+0x2B
ADC_ResultL_Prev	EQU	BASERAM+0x2C

ADC_PeakVoltageUpperH	EQU	BASERAM+0x2D
ADC_PeakVoltageUpperL	EQU	BASERAM+0x2E

ADC_PeakCurrentH	EQU	BASERAM+0x2F
ADC_PeakCurrentL	EQU	BASERAM+0x30

