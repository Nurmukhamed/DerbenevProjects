#if PIC16F84
; PIC 16F84
; 0C..4F - register file
BASERAM		EQU	0x0C

ResultL		EQU	BASERAM+0x00	; 4 bytes from least to most significant
ADC_DataS	EQU	BASERAM+0x08	; 2 bytes
ResultS		EQU	BASERAM+0x0A	; 2 bytes
ResultD		EQU	BASERAM+0x0C	; 2 bytes

#endif
