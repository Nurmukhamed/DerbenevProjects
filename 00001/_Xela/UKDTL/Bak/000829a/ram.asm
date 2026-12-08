#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 12C508A
; 07..1F - register file
#endif

#if PIC16F84
RT_ValueL		SET	0x0C
#else
RT_ValueL		SET	0x07
#endif

#if PIC16F84
RAMportB		SET	0x0D	;
#else
RAM_GPIO		SET	0x08	;
#endif

#if PIC16F84
temp			SET	0x0E	; for local temp use
#else
temp			SET	0x09	; for local temp use
#endif

#if PIC16F84
State			SET	0x0F	;
#else
State			SET	0x0A	;
#endif

#if PIC16F84
CodeArea		SET	24h	; memory for 1 number
;			EQU	24h	; number 00
;			EQU	25h
;			EQU	26h
;			EQU	27h
CodeAreaEnd		SET	27h
#else
CodeArea		SET	1Bh	;
;			EQU	1Ch	;
;			EQU	1Dh
;			EQU	1Eh
;			EQU	1Fh
CodeAreaEnd		SET	1Fh
#endif

