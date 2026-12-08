#if PIC16F84
; PIC 16F84
; 0C..4F - register file
BASERAM		EQU	0x0C

ResultL		EQU	BASERAM+0x00	; 4 bytes from least to most significant
ADC_DataL	EQU	BASERAM+0x04	; 4 bytes - long
ADC_DataS	EQU	BASERAM+0x08	; 2 bytes
ResultS		EQU	BASERAM+0x0A	; 2 bytes
ResultD		EQU	BASERAM+0x0C	; 2 bytes
TempArg1	EQU	BASERAM+0x0E	; 2 bytes
TempArg0	EQU	BASERAM+0x10	; 2 bytes
TempResult0	EQU	BASERAM+0x12	; 2 bytes
TempResult1	EQU	BASERAM+0x14	; 2 bytes
TempByte0	EQU	BASERAM+0x16
TempByte1	EQU	BASERAM+0x17
TempByte2	EQU	BASERAM+0x18
TempByte3	EQU	BASERAM+0x19
TempByte4	EQU	BASERAM+0x1A

#endif
