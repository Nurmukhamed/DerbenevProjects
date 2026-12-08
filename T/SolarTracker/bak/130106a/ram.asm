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
ADC_DataH			EQU	BASERAM+0x16
ADC_DataL			EQU	BASERAM+0x17
Offset				EQU	BASERAM+0x18
Flags				EQU	BASERAM+0x19
_ADC_ResultUpdated		EQU	0x0
