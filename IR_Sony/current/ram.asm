#if PIC12F629
; PIC 12F629
; 20..5F - register file
BASERAM			EQU	0x20

RAM_GPIO		EQU	BASERAM+0x00
TempChar		EQU	BASERAM+0x01
RX_TempChar		EQU	BASERAM+0x02
temp			EQU	BASERAM+0x03
TimeoutG		EQU	BASERAM+0x04
TimeoutH		EQU	BASERAM+0x05
TimeoutL		EQU	BASERAM+0x06

Flag			EQU	BASERAM+0x07
_LowLevel		EQU	0x0
IR_LengthCounterH	EQU	BASERAM+0x08
IR_LengthCounterL	EQU	BASERAM+0x09

ElapsedTimeG		EQU	BASERAM+0x0A
ElapsedTimeH		EQU	BASERAM+0x0B
ElapsedTimeL		EQU	BASERAM+0x0C

IR_KeyCode		EQU	BASERAM+0x0D
RX_CharsCount		EQU	BASERAM+0x0E

IR_DataBuffer		EQU	BASERAM+0x10
_IR_DataBufferLength	EQU	0x30
#endif

