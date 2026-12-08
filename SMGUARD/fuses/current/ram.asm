; 00..FF	
BASERAM				EQU	0x00
;--------------------------------------------------------------------

BootldrDataBuffer	EQU	BASERAM+0xE2
Counter			EQU	BASERAM+0xE3
ChecksumH		EQU	BASERAM+0xE4
ChecksumL		EQU	BASERAM+0xE5
DataLengthInWordsH	EQU	BASERAM+0xE6
DataLengthInWordsL	EQU	BASERAM+0xE7
DataH			EQU	BASERAM+0xE8
DataL			EQU	BASERAM+0xE9
CounterH		EQU	BASERAM+0xEA

AddressU		EQU	BASERAM+0xEB
AddressH		EQU	BASERAM+0xEC
AddressL		EQU	BASERAM+0xED

DataToWrite		EQU	BASERAM+0xEE

DelayValueH		EQU	BASERAM+0xEF
DelayValueL		EQU	BASERAM+0xF0

