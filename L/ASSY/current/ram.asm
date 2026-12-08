#if PIC18F452
; 00..FF	
BASERAM				EQU	0x00
#endif

;--------------------------------------------------------------------
RAM_ChecksumH			EQU	BASERAM+0x00
RAM_ChecksumL			EQU	BASERAM+0x01

;--------------------------------------------------------------------
EE_AddressH			EQU	BASERAM+0x02
EE_AddressL			EQU	BASERAM+0x03
EE_Command			EQU	BASERAM+0x04

;--------------------------------------------------------------------
ME_ProcessState			EQU	BASERAM+0x05
ME_ProcessStatePrev		EQU	BASERAM+0x06

ME_ElapsedTimeG			EQU	BASERAM+0x07
ME_ElapsedTimeH			EQU	BASERAM+0x08
ME_ElapsedTimeL			EQU	BASERAM+0x09

ME_TimeoutG			EQU	BASERAM+0x0A
ME_TimeoutH			EQU	BASERAM+0x0B
ME_TimeoutL			EQU	BASERAM+0x0C
;--------------------------------------------------------------------
; used by rs232sw (GetByteFromTerm)
ElapsedTimeG			EQU	ME_ElapsedTimeG
ElapsedTimeH			EQU	ME_ElapsedTimeH
ElapsedTimeL			EQU	ME_ElapsedTimeL

; used by bootldr code
TimeoutG			EQU	ME_TimeoutG
TimeoutH			EQU	ME_TimeoutH
TimeoutL			EQU	ME_TimeoutL

;--------------------------------------------------------------------
; used by rs232sw.asm
TempChar			EQU	BASERAM+0x0D
; used by bootldr, rs232sw
RX_TempChar			EQU	BASERAM+0x0E
temp				EQU	BASERAM+0x0F

DelayValueL			EQU	BASERAM+0x10
DelayValueH			EQU	BASERAM+0x11

RX_ErrorCode			EQU	BASERAM+0x12

ReceivedByte			EQU	BASERAM+0x13
ErrorCode			EQU	BASERAM+0x14

Flag				EQU	BASERAM+0x15	; should be in page 0
_RX_Error			EQU	0x0
_Passed				EQU	0x1
_Success			EQU	0x2
;ME_RX_Performance		EQU	0x4
_DoNotNotifyOnStartup		EQU	0x5
;_DS1820_TemperatureValid	EQU	0x6
_FirstEntry			EQU	0x04

HexValue			EQU	BASERAM+0x18

InputDataG			EQU	BASERAM+0x19
InputDataH			EQU	BASERAM+0x1A
InputDataL			EQU	BASERAM+0x1B

; used by BootLoader
RAM_PortC			EQU	BASERAM+0x1C

USER_LED_ElapsedTimeG		EQU	BASERAM+0x1F
USER_LED_ElapsedTimeH		EQU	BASERAM+0x20
USER_LED_ElapsedTimeL		EQU	BASERAM+0x21

USER_LED_TimeoutG		EQU	BASERAM+0x22
USER_LED_TimeoutH		EQU	BASERAM+0x23
USER_LED_TimeoutL		EQU	BASERAM+0x24

;--------------------------------------------------------------------
DSSIGN				EQU	BASERAM+0x25
DSMAG				EQU	BASERAM+0x26
DS1820_DelayValue		EQU	BASERAM+0x27
DS1820_ProcessState		EQU	BASERAM+0x28
InterruptDS1820_Temp		EQU	BASERAM+0x29

EnvTemperatureD			EQU	BASERAM+0x2A
EnvTemperatureI			EQU	BASERAM+0x2B
;
TTX_DataPointerH		EQU	BASERAM+0x2E
TTX_DataPointerL		EQU	BASERAM+0x2F
TTX_ByteCounterH		EQU	BASERAM+0x30
TTX_ByteCounterL		EQU	BASERAM+0x31

;--------------------------------------------------------------------
EnvKeepFSR1H			EQU	BASERAM+0x32
EnvKeepFSR1L			EQU	BASERAM+0x33

;--------------------------------------------------------------------
USER_LED_State			EQU	BASERAM+0x38
_USER_LED_Off			EQU	0x00
_USER_LED_Ready			EQU	0x01
_USER_LED_Activated		EQU	0x02
_USER_LED_Armed			EQU	0x03
_USER_LED_PreAlarm		EQU	0x04
_USER_LED_Alarm			EQU	0x05
_USER_LED_Panic			EQU	0x06
_MaxUSER_LED_State		EQU	0x07

USER_LED_StatePrev		EQU	BASERAM+0x39

;--------------------------------------------------------------------
USER_ProcessState		EQU	BASERAM+0x3A

ByteCounter			EQU	BASERAM+0x3B
KeepW_Send			EQU	BASERAM+0x3C

;--------------------------------------------------------------------
; Output Register latches
OutputReg00			EQU	BASERAM+0x3D
OutputReg01			EQU	BASERAM+0x3E
OutputReg02			EQU	BASERAM+0x3F
OutputReg03			EQU	BASERAM+0x40
OutputReg04			EQU	BASERAM+0x41

;--------------------------------------------------------------------
; used by ser_hw02.asm
KeepFSR2H			EQU	BASERAM+0x42
KeepFSR2L			EQU	BASERAM+0x43

TX_DataPointerH			EQU	BASERAM+0x44
TX_DataPointerL			EQU	BASERAM+0x45
TX_ByteCounterH			EQU	BASERAM+0x46
TX_ByteCounterL			EQU	BASERAM+0x47

RX_DataPointerH			EQU	BASERAM+0x48
RX_DataPointerL			EQU	BASERAM+0x49
RX_ByteCounterH			EQU	BASERAM+0x4A
RX_ByteCounterL			EQU	BASERAM+0x4B

ExpectOK_Pointer		EQU	BASERAM+0x4C

;--------------------------------------------------------------------
PortNumber			EQU	BASERAM+0x4D
BitValue			EQU	BASERAM+0x4E
POPN_TempChar			EQU	BASERAM+0x4F
POPN_State			EQU	BASERAM+0x50
POPN_Offset			EQU	BASERAM+0x51

Digit8				EQU	BASERAM+0x52

BitMask				EQU	BASERAM+0x53
RegisterNumber			EQU	BASERAM+0x54
CurrentLatchValue		EQU	BASERAM+0x55
Offset				EQU	BASERAM+0x56

;--------------------------------------------------------------------
; used by Bin2BCD
bcd1				EQU	BASERAM+0x8C
bcd2				EQU	BASERAM+0x8D
bcd3				EQU	BASERAM+0x8E
BinH				EQU	BASERAM+0x8F	;
BinL				EQU	BASERAM+0x90	;
;--------------------------------------------------------------------

temp1				EQU	BASERAM+0xEF
BCD_H				EQU	BASERAM+0xF0
BCD_L				EQU	BASERAM+0xF1
;--------------------------------------------------------------------
TX_QueueTemp			EQU	BASERAM+0xF2	; temp
TTX_QueueTemp			EQU	BASERAM+0xF3	; temp


;--------------------------------------------------------------------
; BASERAM+0x50..BASERAM+0x5F - used by Bootloader code

;--------------------------------------------------------------------
; used by Interrupt Handle
Int_KeepFSR2H			EQU	0x103
Int_KeepFSR2L			EQU	0x104
Int_KeepSTATUS			EQU	0x105
Int_KeepWREG			EQU	0x106
Int_KeepBSR			EQU	0x107
Int_KeepPCLATH			EQU	0x108
Int_KeepPCLATU			EQU	0x109


;--------------------------------------------------------------------
; used by PutByteToRX_Queue
;RXQ_Temp			EQU	0x10F	; any page

;--------------------------------------------------------------------
DS1820_BitCounter		EQU	0x1C4
DS1820_Command			EQU	0x1C5
DS1820_ReadData			EQU	0x1C6
DS1820_Counter			EQU	0x1C7


;--------------------------------------------------------------------
; used by CriticalError
ErrorCodePrev			EQU	0x1F0
ErrorCodePrev0			EQU	0x1F1

;--------------------------------------------------------------------
TTX_DataBuffer			EQU	0x204	; any page, also used by bootloader
;TTX_DataBufferEnd		EQU	0x27F
TTX_DataBufferEnd		EQU	0x237	; for NotifyTimeTableTemp
_TTX_DataBufferLength		EQU	TTX_DataBufferEnd-TTX_DataBuffer+1	;

EnvTemperatureText		EQU	0x300
;--------------------------------------------------------------------
TerminalTextBuffer		EQU	0x500
_TerminalTextBufferLength	EQU	D'64'

