;--------------------------------------------------------------------
#if PIC16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

ADC_DataH	EQU	BASERAM+0x00
ADC_DataL	EQU	BASERAM+0x01

MaxVoltageH	EQU	BASERAM+0x02
MaxVoltageL	EQU	BASERAM+0x03

ResultH		EQU	BASERAM+0x04
ResultL		EQU	BASERAM+0x05

Flag		EQU	BASERAM+0x06
_DirectCurrent	EQU	0x0

Multiplicand	EQU	BASERAM+0x20	; 2
Multiplier	EQU	BASERAM+0x22	; 2
Product		EQU	BASERAM+0x24	; 4
Mul_Temp	EQU	BASERAM+0x28	; 4
BitCount	EQU	BASERAM+0x2C

DividendG	EQU	BASERAM+0x30
DividendH	EQU	BASERAM+0x31
DividendL	EQU	BASERAM+0x32
LoopCounter	EQU	BASERAM+0x33
DivisorH	EQU	BASERAM+0x34
DivisorL	EQU	BASERAM+0x35
RemainderH	EQU	BASERAM+0x36
RemainderL	EQU	BASERAM+0x37

