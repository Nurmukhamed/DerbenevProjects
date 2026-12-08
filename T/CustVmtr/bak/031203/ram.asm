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
_ADC_Start	EQU	0x1
_ADC_Init	EQU	0x2
_ADC_Done	EQU	0x3

BinH		EQU	BASERAM+0x07
BinL		EQU	BASERAM+0x08

bcd1		EQU	BASERAM+0x09
bcd2		EQU	BASERAM+0x0A
bcd3		EQU	BASERAM+0x0B

bin1		EQU	BASERAM+0x0C
bin2		EQU	BASERAM+0x0D
temp		EQU	BASERAM+0x0E

ADC_CounterH	EQU	BASERAM+0x0F
ADC_CounterL	EQU	BASERAM+0x10

Digit0		EQU	BASERAM+0x11
Digit1		EQU	BASERAM+0x12
Digit2		EQU	BASERAM+0x13
Digit3		EQU	BASERAM+0x14

LED_Digit	EQU	BASERAM+0x15
Offset		EQU	BASERAM+0x16
RefreshCounter	EQU	BASERAM+0x17

RAMportA	EQU	BASERAM+0x18
RAMportB	EQU	BASERAM+0x19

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

