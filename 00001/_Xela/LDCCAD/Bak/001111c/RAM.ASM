#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 12C508A
; 07..1F - register file
#endif

#if PIC16F84
RAMportB		SET	0x0C	;
#else
RAM_GPIO		SET	0x07	;
#endif

#if PIC16F84
temp			SET	0x0D	; for local temp use
#else
temp			SET	0x08	; for local temp use
#endif

#if PIC16F84
Digit			SET	0x0E	;
#else
Digit			SET	0x09	;
#endif

#if PIC16F84
ElapsedTimeH		SET	0x0F	;
ElapsedTimeL		SET	0x10	;
#else
ElapsedTimeH		SET	0x0A	;
ElapsedTimeL		SET	0x0B	;
#endif

#if PIC16F84
TimeoutH		SET	0x11	;
TimeoutL		SET	0x12	;
#else
TimeoutH		SET	0x0C	;
TimeoutL		SET	0x0D	;
#endif

#if PIC16F84
Flag			SET	0x13	;
#else
Flag			SET	0x0E	;
#endif
_CheckDigitTimeout	EQU	0x0
_PermanentBlockDialing	EQU	0x1
_BlockDialing		EQU	0x2
_CheckCode		EQU	0x3
_CodeBufferOverflow	EQU	0x4
_NumberIsEmpty		EQU	0x5
_EnterCodeMode		EQU	0x6	; after 'RESET' button
_BeepTone		EQU	0x7

#if PIC16F84
NumberOfDigitsEntered	SET	0x14	;
#else
NumberOfDigitsEntered	SET	0x0F	;
#endif

#if PIC16F84
DelayValue		SET	0x15	;
#else
DelayValue		SET	0x10	;
#endif

#if PIC16F84
temp1			SET	0x16	;
#else
temp1			SET	0x11	;
#endif

#if PIC16F84
RetAddr			SET	temp1	;
#else
RetAddr			SET	temp1	;
#endif

;************************************************************
;           Bit Definitions
;************************************************************
di      set	0x1	; eeprom input bit
do      set	0x2	; eeprom output bit
;
;************************************************************
;           Register Definitions
;************************************************************
#if PIC16F84
eeprom	equ	0x17	; bit buffer
addr	equ	0x18	; address counter
datai	equ	0x19	; data input register
txbuf	equ	0x1A	; transmit buffer
count	set	ElapsedTimeH	; bit counter
bcount	SET	ElapsedTimeL	; byte counter
#else
eeprom	equ	0x12	; bit buffer
addr	equ	0x13	; address counter
datai	equ	0x14	; data input register
txbuf	equ	0x15	; transmit buffer
count	set	ElapsedTimeH	; bit counter
bcount	SET	ElapsedTimeL	; byte counter
#endif
; new variable 
WaitCount	SET	txbuf

; RAM locations for dialed digits
#if PIC16F84
BufCodeArea		SET	1Fh	; memory for 1 number
;			EQU	20h	; number 00
;			EQU	21h
;			EQU	22h
;			EQU	23h
;BufCodeAreaEnd		SET	23h
#else
BufCodeArea		SET	16h	;
;			EQU	17h	;
;			EQU	18h
;			EQU	19h
;			EQU	1Ah
BufCodeAreaEnd		SET	1Ah
#endif
;_MaxNumberOfDigits	SET	BufCodeAreaEnd-BufCodeArea+1 = _CodeLength

; RAM location for code read from EEPROM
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

