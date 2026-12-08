#if PIC16F84
; PIC 16F84
; 0C..4F - register file
_BASE_RAM	EQU	0x0C
#endif

Flag		EQU	_BASE_RAM+0x00
_Parity		EQU	0x0

RAMportA	EQU	_BASE_RAM+0x01
RAMportB	EQU	_BASE_RAM+0x02

TempChar	EQU	_BASE_RAM+0x03
RX_TempChar	EQU	_BASE_RAM+0x04
temp		EQU	_BASE_RAM+0x05
ByteCounter	EQU	_BASE_RAM+0x06
DataSetAddrH	EQU	_BASE_RAM+0x07
DataSetAddrL	EQU	_BASE_RAM+0x08
DataSetLength	EQU	_BASE_RAM+0x09
Offset		EQU	_BASE_RAM+0x0A
DelayTemp1	EQU	_BASE_RAM+0x0B
DelayTemp2	EQU	_BASE_RAM+0x0C
ER_Command	EQU	_BASE_RAM+0x0D
ER_Data		EQU	_BASE_RAM+0x0E
ER_AddressH	EQU	_BASE_RAM+0x0F
ER_AddressL	EQU	_BASE_RAM+0x10

