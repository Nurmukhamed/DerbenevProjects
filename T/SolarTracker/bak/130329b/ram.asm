#if PIC16F1827
; PIC 16F1827
; 20..6F[7F] - register file
BASERAM		EQU	0x20
#endif

;--------------------------------------------------------------------
RAMportB			EQU     BASERAM+0x01

ActLED_State                	EQU     BASERAM+0x02
ActLED_StatePrev            	EQU     BASERAM+0x03

ActLED_TimeoutG			EQU     BASERAM+0x04
ActLED_TimeoutH			EQU     BASERAM+0x05
ActLED_TimeoutL			EQU     BASERAM+0x06
ActLED_ElapsedTimeG		EQU     BASERAM+0x07
ActLED_ElapsedTimeH		EQU     BASERAM+0x08
ActLED_ElapsedTimeL		EQU     BASERAM+0x09

OffsetH				EQU     BASERAM+0x0A
OffsetL				EQU     BASERAM+0x0B

;--------------------------------------------------------------------
TempChar			EQU	BASERAM+0x0C
RX_TempChar			EQU	BASERAM+0x0D
temp				EQU	BASERAM+0x0E
TimeoutG			EQU	BASERAM+0x0F
TimeoutH			EQU	BASERAM+0x10
TimeoutL			EQU	BASERAM+0x11

;--------------------------------------------------------------------
HexValue			EQU	BASERAM+0x12

;--------------------------------------------------------------------
ADC_State			EQU	BASERAM+0x13
ADC_IntervalCounterH		EQU	BASERAM+0x14
ADC_IntervalCounterL		EQU	BASERAM+0x15
Offset				EQU	BASERAM+0x16
Flags				EQU	BASERAM+0x17
_ADC_ResultUpdated		EQU	0x0

ADC_SumCounter			EQU	BASERAM+0x20
ADC_SumG0			EQU	BASERAM+0x21
ADC_SumH0			EQU	BASERAM+0x22
ADC_SumL0			EQU	BASERAM+0x23
ADC_SumG1			EQU	BASERAM+0x24
ADC_SumH1			EQU	BASERAM+0x25
ADC_SumL1			EQU	BASERAM+0x26

ADC_DataH			EQU	BASERAM+0x27
ADC_DataL			EQU	BASERAM+0x28
; filtered results
ADC_ResultH0			EQU	BASERAM+0x29
ADC_ResultL0			EQU	BASERAM+0x2A
ADC_ResultH1			EQU	BASERAM+0x2B
ADC_ResultL1			EQU	BASERAM+0x2C

ADC_DeltaH			EQU	BASERAM+0x2D
ADC_DeltaL			EQU	BASERAM+0x2E

;--------------------------------------------------------------------
Direction			EQU	BASERAM+0x2F
_DirectionStop			EQU	0x00
_DirectionRight			EQU	0x01
_DirectionLeft			EQU	0x02

;--------------------------------------------------------------------
MainProcessState		EQU	BASERAM+0x30

;--------------------------------------------------------------------
ElapsedTimeG			EQU	BASERAM+0x31
ElapsedTimeH			EQU	BASERAM+0x32
ElapsedTimeL			EQU	BASERAM+0x33
