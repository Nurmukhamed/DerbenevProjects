; PIC16F628
; 20..7Fh

BASERAM			EQU	0x20	;
; port mirror variables 
RAMportA		EQU	BASERAM+0x00	; Memory register for PortA
RAMportB		EQU	BASERAM+0x01	; Memory register for PortB
RAMportC		EQU	BASERAM+0x02	; Memory register for PortB
temp			EQU	BASERAM+0x03

HexValue		EQU	BASERAM+0x04	; used by CriticalError
TempChar		EQU	BASERAM+0x05

DelayTemp1		EQU	BASERAM+0x06
DelayTemp2		EQU	BASERAM+0x07
DelayTemp3		EQU	BASERAM+0x08

RX_TempChar		EQU	BASERAM+0x09
Number			EQU	BASERAM+0x0A

RX_Buffer		EQU	BASERAM+0x10
_RX_BufferLength	EQU	0x0F

ADC_DataH		EQU	BASERAM+0x20
ADC_DataL		EQU	BASERAM+0x21

ADC_CounterH		EQU	BASERAM+0x22
ADC_CounterL		EQU	BASERAM+0x23

