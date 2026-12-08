#if PIC16F1613
; PIC 16F1613
; 20..7F - register file
BASERAM		EQU	0x20
#endif

;--------------------------------------------------------------------
RAMportA			EQU	BASERAM+0x00
RAMportC			EQU	BASERAM+0x01

;--------------------------------------------------------------------
ActLED_ElapsedTimeG		EQU	BASERAM+0x02
ActLED_ElapsedTimeH		EQU	BASERAM+0x03
ActLED_ElapsedTimeL		EQU	BASERAM+0x04
ActLED_TimeoutG			EQU	BASERAM+0x05
ActLED_TimeoutH			EQU	BASERAM+0x06
ActLED_TimeoutL			EQU	BASERAM+0x07

;--------------------------------------------------------------------
TimeoutG			EQU     BASERAM+0x08
TimeoutH			EQU     BASERAM+0x09
TimeoutL			EQU     BASERAM+0x0A
ElapsedTimeG			EQU     BASERAM+0x0B
ElapsedTimeH			EQU     BASERAM+0x0C
ElapsedTimeL			EQU     BASERAM+0x0D

ActLED_State			EQU     BASERAM+0x0E
ActLED_StatePrev		EQU     BASERAM+0x0F

;--------------------------------------------------------------------
OffsetH				EQU     BASERAM+0x10
OffsetL				EQU     BASERAM+0x11
;--------------------------------------------------------------------
DAC_Value			EQU     BASERAM+0x12

ADC_ResultH			EQU     BASERAM+0x13
ADC_ResultL			EQU     BASERAM+0x14
