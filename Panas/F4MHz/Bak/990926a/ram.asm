;PIC 16F84
;0C..4F - register file

; port mirror variables 
RAMportA		EQU	0ch	; Memory register for PortA
RAMportB		EQU	0dh	; Memory register for PortB

BitMask			EQU	0eh
TimeCounter		EQU	0fh	; 
BitCounter		EQU	10h	; 
ByteCounter		EQU	BitCounter
CurrentChar		EQU	BitMask

CycleCounter		EQU	11h
TimeCounter26		EQU	12h
temp			EQU	13h	; for local temp use

Flag			EQU	14h
_CallerIDisOk		EQU	0
_Parity			EQU	1
_PhoneParityError	EQU	2
_PbxParityError		EQU	3
_OkToDisplay		EQU	4
_Confirmation		EQU	5
_EQ			EQU	6
_RedTest		EQU	7

IntMask			EQU	15h	; used by CollectData
PinMask			EQU	15h	; used by SendData

NumberOfCycles		EQU	16h

PrevPBX0		EQU	33h
PrevPBX5		EQU	34h
; Data Buffer
PhoneDataBuf		EQU	35h	; for 19 bits (4 bytes required)
;			EQU	36h
;			EQU	37h
;			EQU	38h
PBXdataBuf		EQU	39h	; for 47 bits (7 bytes required)
;			EQU	3Ah
;			EQU	3Bh
;			EQU	3Ch
;			EQU	3Dh
;			EQU	3Eh
;			EQU	3Fh

; for data to be displayed on a telephone
LCD_DataBuf		EQU	40h
;			EQU	40h..4fh ; 16x1 symbols

