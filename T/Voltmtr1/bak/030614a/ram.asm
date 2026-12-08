#if PIC16F870
; 20..7F - register file
BASERAM		EQU	0x20

#endif
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportC		EQU	BASERAM+0x02

SampleCounter	EQU	BASERAM+0x03
ADC_DataH_temp	EQU	BASERAM+0x04
ADC_DataL_temp	EQU	BASERAM+0x05
ADC_CounterH	EQU	BASERAM+0x06
ADC_CounterL	EQU	BASERAM+0x07

RefreshCounter	EQU	BASERAM+0x08
Offset			EQU	BASERAM+0x09

; LED screen area
Digit0			EQU	BASERAM+0x0A
Digit1			EQU	BASERAM+0x0B
Digit2			EQU	BASERAM+0x0C

RAMportAtemp	EQU	BASERAM+0x0D
RAMportBtemp	EQU	BASERAM+0x0E
RAMportCtemp	EQU	BASERAM+0x0F

LED_Digit		EQU	BASERAM+0x10
DelayValH		EQU	BASERAM+0x11
DelayValL		EQU	BASERAM+0x12

temp			EQU	BASERAM+0x12
BCD_temp		EQU	BASERAM+0x13

ADC_DataS		EQU	BASERAM+0x40	; word (2 bytes)
ResultS			EQU	BASERAM+0x42	; word (2 bytes)
ADC_DataL		EQU	BASERAM+0x44	; long (4 bytes)
TempArg0		EQU	BASERAM+0x48	; word (2 bytes)
TempArg1		EQU	BASERAM+0x4A	; word (2 bytes)
TempResult0		EQU	BASERAM+0x4C	; word (2 bytes)
TempByte0		EQU	BASERAM+0x4E	;
TempByte1		EQU	BASERAM+0x4F	;
TempByte2		EQU	BASERAM+0x50	;
TempByte3		EQU	BASERAM+0x51	;
TempByte4		EQU	BASERAM+0x52	;
ResultL			EQU	BASERAM+0x53	; long (4 bytes)
TempResult1		EQU	BASERAM+0x57	; word
ResultD			EQU	BASERAM+0x59	; word
