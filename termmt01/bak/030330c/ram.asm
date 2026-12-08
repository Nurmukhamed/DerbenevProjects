; PIC16F628
; 20..7Fh

BASERAM			EQU	0x20	;
; port mirror variables 
RAMportA		EQU	BASERAM+0x00	; Memory register for PortA
RAMportB		EQU	BASERAM+0x01	; Memory register for PortB
RAMportC		EQU	BASERAM+0x02	; Memory register for PortB
temp			EQU	BASERAM+0x03

ErrorCode		EQU	BASERAM+0x04	; used by CriticalError
TempChar		EQU	BASERAM+0x05

ADC_DataH		EQU	BASERAM+0x06
ADC_DataL		EQU	BASERAM+0x07

ADC_DataH_temp		EQU	BASERAM+0x08
ADC_DataL_temp		EQU	BASERAM+0x09

ADC_CounterH		EQU	BASERAM+0x0A
ADC_CounterL		EQU	BASERAM+0x0B
SampleCounter		EQU	BASERAM+0x0C

LED_Digit		EQU	BASERAM+0x0D
Offset			EQU	BASERAM+0x0E

Digit0			EQU	BASERAM+0x0F
Digit1			EQU	BASERAM+0x10
Digit2			EQU	BASERAM+0x11
Digit3			EQU	BASERAM+0x12

RefreshCounter		EQU	BASERAM+0x13

DelayValH		EQU	BASERAM+0x14
DelayValL		EQU	BASERAM+0x15

TempChar1		EQU	BASERAM+0x16
; BIN2BCD
bcd1			EQU	BASERAM+0x17
bcd2			EQU	BASERAM+0x18
bcd3			EQU	BASERAM+0x19

ButtonState		EQU	BASERAM+0x1A

EE_AddressH		EQU	BASERAM+0x1B
EE_AddressL		EQU	BASERAM+0x1C
EE_DataL		EQU	BASERAM+0x1D
EE_Command		EQU	BASERAM+0x1E
ByteCounter		EQU	BASERAM+0x1F
PollCounter		EQU	BASERAM+0x20

Flag			EQU	BASERAM+0x21
_Success		EQU	0x0

