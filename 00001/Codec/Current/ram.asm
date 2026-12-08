; 
; 20..7F - register file

_BASE_RAM	EQU	0x20

RAMportA	EQU	_BASE_RAM+0x00
RAMportB	EQU	_BASE_RAM+0x01

temp		EQU	_BASE_RAM+0x03
LED_CounterH	EQU	_BASE_RAM+0x04
LED_CounterL	EQU	_BASE_RAM+0x05
Counter		EQU	_BASE_RAM+0x06
