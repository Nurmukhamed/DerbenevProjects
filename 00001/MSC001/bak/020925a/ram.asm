#if PIC16F628
; PIC 16F84
; 20..7F - register file
#else
; PIC 12C508A
; 07..1F - register file
#endif

#if PIC16F628
BASERAM		EQU	0x20	;
#else
BASERAM		EQU	0x07	;
#endif

#if PIC16F628
RAMportB		EQU	BASERAM+0x00	;
#else
RAM_GPIO		EQU	BASERAM+0x00	;
#endif

temp			EQU	BASERAM+0x01
Mode			EQU	BASERAM+0x02

TimeoutG		EQU	BASERAM+0x03
TimeoutH		EQU	BASERAM+0x04
TimeoutL		EQU	BASERAM+0x05

ElapsedTimeG		EQU	BASERAM+0x06
ElapsedTimeH		EQU	BASERAM+0x07
ElapsedTimeL		EQU	BASERAM+0x08

FuncValueH		EQU	BASERAM+0x09
FuncValueL		EQU	BASERAM+0x0A

Flag			EQU	BASERAM+0x0B
_FuncResult		EQU	0x0
_Sensor1_Status		EQU	0x1
_Sensor2_Status		EQU	0x2
_OutControl		EQU	0x3
_LED_Control		EQU	0x4

State			EQU	BASERAM+0x0C

DelayVal01		EQU	BASERAM+0x0D
DelayVal02		EQU	BASERAM+0x0E

LED_Counter		EQU	BASERAM+0x0F

