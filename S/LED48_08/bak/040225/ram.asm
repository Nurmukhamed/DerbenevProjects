;--------------------------------------------------------------------
#if PIC16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif
; Working memory locations
RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01

DelayValue		EQU	BASERAM+0x02
DelayVal		EQU	BASERAM+0x03
DelayInt		EQU	BASERAM+0x04
Delay1			EQU	BASERAM+0x05

temp			EQU	BASERAM+0x06	; for local temp use

Cycle			EQU	BASERAM+0x07

;EffectNumber		EQU	BASERAM+0x08

WrkR0			EQU	BASERAM+0x09
WrkR1			EQU	BASERAM+0x0A
WrkR2			EQU	BASERAM+0x0B
WrkR3			EQU	BASERAM+0x0C
WrkR4			EQU	BASERAM+0x0D
WrkR5			EQU	BASERAM+0x0E
WrkR6			EQU	BASERAM+0x0F
WrkR7			EQU	BASERAM+0x10

