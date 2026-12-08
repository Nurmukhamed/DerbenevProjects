;--------------------------------------------------------------------
#if PIC16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

ADC_ValueH	EQU	BASERAM+0x00
ADC_ValueL	EQU	BASERAM+0x01

MaxVoltageH	EQU	BASERAM+0x02
MaxVoltageL	EQU	BASERAM+0x03

ResultH		EQU	BASERAM+0x04
ResultL		EQU	BASERAM+0x05

Multiplicand	EQU	BASERAM+0x20	; 2
Multiplier	EQU	BASERAM+0x22	; 2
Product		EQU	BASERAM+0x24	; 4
Mul_Temp	EQU	BASERAM+0x28	; 4
BitCount	EQU	BASERAM+0x2C
