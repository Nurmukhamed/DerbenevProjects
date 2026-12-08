#if PIC16F819
; 0x20..0x7F - register file
BASERAM		EQU	0x20

ResultL		    EQU	BASERAM+0x00	; 4 bytes from least to most significant
ADC_DataL	    EQU	BASERAM+0x04	; 4 bytes - long
ADC_DataS	    EQU	BASERAM+0x08	; 2 bytes
ResultS		    EQU	BASERAM+0x0A	; 2 bytes
ResultD		    EQU	BASERAM+0x0C	; 2 bytes
TempArg1	    EQU	BASERAM+0x0E	; 2 bytes
TempArg0	    EQU	BASERAM+0x10	; 2 bytes
TempResult0	    EQU	BASERAM+0x12	; 2 bytes
TempResult1	    EQU	BASERAM+0x14	; 2 bytes
TempByte0	    EQU	BASERAM+0x16
TempByte1	    EQU	BASERAM+0x17
TempByte2	    EQU	BASERAM+0x18
TempByte3	    EQU	BASERAM+0x19
TempByte4	    EQU	BASERAM+0x1A

; used RAM locations
#if 1
TempChar		EQU	BASERAM+0x1B
RX_TempChar		EQU	BASERAM+0x1C
temp			EQU	BASERAM+0x1D
TimeoutG		EQU	BASERAM+0x1E
TimeoutH		EQU	BASERAM+0x1F
TimeoutL		EQU	BASERAM+0x20
#endif

RAMportA        EQU	BASERAM+0x21
RAMportB        EQU	BASERAM+0x22
HexValue        EQU	BASERAM+0x23

SampleCounter       EQU	BASERAM+0x24
ADC_DataH_temp      EQU	BASERAM+0x25
ADC_DataL_temp      EQU	BASERAM+0x26
ADC_CounterH        EQU	BASERAM+0x27
ADC_CounterL        EQU	BASERAM+0x28

; used by bin2bcd
BCD_temp            EQU	BASERAM+0x29
Offset              EQU	BASERAM+0x2A

; phone routines
DataSetAddrH        EQU	BASERAM+0x2B
DataSetAddrL        EQU	BASERAM+0x2C
DataSetLength       EQU	BASERAM+0x2D
ByteCounter         EQU	BASERAM+0x2E
PhoneDataCounter    EQU	BASERAM+0x2F
DataTemp            EQU	BASERAM+0x30

; in page 01
ME_ReadBuffer		EQU	0xA0
ME_ReadBufferEnd	EQU	0xEF
_ME_ReadBufferLength	EQU	ME_ReadBufferEnd-ME_ReadBuffer

#endif
