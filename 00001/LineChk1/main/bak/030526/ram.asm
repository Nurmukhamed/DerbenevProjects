#if PIC16F870
; 20..7F - register file
BASERAM			EQU	0x20

RAM_ChecksumH		EQU	BASERAM+0x00
RAM_ChecksumL		EQU	BASERAM+0x01

RAMportA		EQU	BASERAM+0x02
RAMportB		EQU	BASERAM+0x03
RAMportC		EQU	BASERAM+0x04

RAMportAtemp		EQU	BASERAM+0x05
RAMportBtemp		EQU	BASERAM+0x06
RAMportCtemp		EQU	BASERAM+0x07

; memory locations for LED Registers
LED_RamReg0		EQU	BASERAM+0x08
LED_RamReg1		EQU	BASERAM+0x09
LED_RamReg2		EQU	BASERAM+0x0A
LED_RamReg3		EQU	BASERAM+0x0B

;
ConnectRelayRamReg0	EQU	BASERAM+0x0C
ConnectRelayRamReg1	EQU	BASERAM+0x0D
DisconnectRelayRamReg0	EQU	BASERAM+0x0E
DisconnectRelayRamReg1	EQU	BASERAM+0x0F

DelayVal0		EQU	BASERAM+0x10

ErrorCode		EQU	BASERAM+0x11
LED_Number		EQU	BASERAM+0x12
BitNumber		EQU	BASERAM+0x13
RegisterNumber		EQU	BASERAM+0x14
Offset			EQU	BASERAM+0x15
BitMask			EQU	BASERAM+0x16
ChannelNumber		EQU	BASERAM+0x17

Flag			EQU	BASERAM+0x18
_Success		EQU	0x0

; for rs232sw.asm
TempChar		EQU	BASERAM+0x19
RX_TempChar		EQU	BASERAM+0x1A
temp			EQU	BASERAM+0x1B
TimeoutG		EQU	BASERAM+0x1C
TimeoutH		EQU	BASERAM+0x1D
TimeoutL		EQU	BASERAM+0x1E

DelayVal01		EQU	BASERAM+0x1F
DelayVal02		EQU	BASERAM+0x20
NumberOfSeconds		EQU	BASERAM+0x21

ConnectRelayRamReg	EQU	BASERAM+0x22

#endif

