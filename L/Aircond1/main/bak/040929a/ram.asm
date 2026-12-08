#if PIC16F819
; PIC 16F819
; 20..7F - register file
BASERAM		EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01

DelayVal01		EQU	BASERAM+0x02
DelayVal02		EQU	BASERAM+0x03
DelayVal03		EQU	BASERAM+0x04

LoopCounter		EQU	BASERAM+0x05

EE_Address		EQU	BASERAM+0x06
EE_Data			EQU	BASERAM+0x07

;--------------------------------------------------------------------
; used by fant_ird.asm
Flag			EQU	BASERAM+0x08
_LowLevel		EQU	0x0
IR_ProcessState		EQU	BASERAM+0x09
IR_LengthCounterH	EQU	BASERAM+0x0A
IR_LengthCounterL	EQU	BASERAM+0x0B
Offset			EQU	BASERAM+0x0C
CodeBuffer		EQU	BASERAM+0x0D
CodeBufferEnd		EQU	BASERAM+0x12	; for 6 bytes
BitCounter		EQU	BASERAM+0x13
BitMask			EQU	BASERAM+0x14

TimeoutG		EQU	BASERAM+0x15
TimeoutH		EQU	BASERAM+0x16
TimeoutL		EQU	BASERAM+0x17
ElapsedTimeG		EQU	BASERAM+0x18
ElapsedTimeH		EQU	BASERAM+0x19
ElapsedTimeL		EQU	BASERAM+0x1A
; if DISPLAY_RAW_CODES used (for testing only)
;SkipCounter		EQU	BASERAM+0x1B


ReturnCode		EQU	BASERAM+0x1C


;--------------------------------------------------------------------
; used by: fant_irg.asm
FreqCounter		EQU	BASERAM+0x1D
;--------------------------------------------------------------------
IR_ByteToSend		EQU	BASERAM+0x1E


