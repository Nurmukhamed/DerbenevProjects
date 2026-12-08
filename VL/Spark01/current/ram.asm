#if PIC16F819
; PIC 16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

;--------------------------------------------------------------------
RAMportA	EQU	BASERAM+0x00
RAMportB	EQU	BASERAM+0x01
;--------------------------------------------------------------------
DelayVal01	EQU	BASERAM+0x02
DelayVal02	EQU	BASERAM+0x03
;temp		EQU	BASERAM+0x04
