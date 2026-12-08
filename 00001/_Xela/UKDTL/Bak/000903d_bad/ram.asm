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
State			SET	0x0E	;
#else
State			SET	0x09	;
#endif

#if PIC16F84
Digit			SET	0x0F	;
#else
Digit			SET	0x0A	;
#endif

#if PIC16F84
ElapsedTimeH		SET	0x10	;
ElapsedTimeL		SET	0x11	;
#else
ElapsedTimeH		SET	0x0B	;
ElapsedTimeL		SET	0x0C	;
#endif

#if PIC16F84
TimeoutH		SET	0x12	;
TimeoutL		SET	0x13	;
#else
TimeoutH		SET	0x0D	;
TimeoutL		SET	0x0E	;
#endif

#if PIC16F84
Flag			SET	0x14	;
#else
Flag			SET	0x0F	;
#endif
_CheckDigitTimeout	EQU	0x0
_PermanentBlockDialing	EQU	0x1
_BlockDialing		EQU	0x2
_CheckCode		EQU	0x3
_CodeBufferOverflow	EQU	0x4
_NumberIsEmpty		EQU	0x5
_EnterCodeMode		EQU	0x6	; after 'RESET' button

#if PIC16F84
NumberOfDigitsEntered	SET	0x15	;
#else
NumberOfDigitsEntered	SET	0x10	;
#endif

#if PIC16F84
DelayValue		SET	0x16	;
#else
DelayValue		SET	0x11	;
#endif

#if PIC16F84
temp1			SET	0x17	;
#else
temp1			SET	0x12	;
#endif

;************************************************************
;           Register Definitions
;************************************************************
#if PIC16F84
eeprom	equ	0x18	; bit buffer
bycnt	equ	0x19	; byte counter for read mode
addr	equ	0x1A	; address counter
datai	equ	0x1B	; data input register
datao	equ	0x1C	; data output register
txbuf	equ	0x1D	; transmit buffer
count	set	ElapsedTimeH	; bit counter
bcount	SET	ElapsedTimeL	; byte counter
;loops	SET	TimeoutH	; delay loop counter
;loops2	SET	TimeoutL	; delay loop counter
#else
eeprom	equ	0x13	; bit buffer
bycnt	equ	0x14	; byte counter for read mode
addr	equ	0x15	; address counter
datai	equ	0x16	; data input register
txbuf	equ	0x19	; transmit buffer
count	set	ElapsedTimeH	; bit counter
bcount	SET	ElapsedTimeL	; byte counter
#endif

; RAM locations for dialed digits
#if PIC16F84
BufCodeArea		SET	1Fh	; memory for 1 number
;			EQU	20h	; number 00
;			EQU	21h
;			EQU	22h
;			EQU	23h
BufCodeAreaEnd		SET	23h
#else
BufCodeArea		SET	16h	;
;			EQU	17h	;
;			EQU	18h
;			EQU	19h
;			EQU	1Ah
BufCodeAreaEnd		SET	1Ah
#endif
_MaxNumberOfDigits	SET	BufCodeAreaEnd-BufCodeArea+1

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

