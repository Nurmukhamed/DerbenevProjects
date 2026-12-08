#if PIC16F819
; PIC 16F819
; 20..7F - register file
BASERAM				EQU	0x20
#endif

RAMportA			EQU	BASERAM+0x00
RAMportB			EQU	BASERAM+0x01

DelayVal01			EQU	BASERAM+0x02
DelayVal02			EQU	BASERAM+0x03
DelayVal03			EQU	BASERAM+0x04

LoopCounter			EQU	BASERAM+0x05

EE_Address			EQU	BASERAM+0x06
EE_Data				EQU	BASERAM+0x07

;--------------------------------------------------------------------
; used by fant_ird.asm
Flag				EQU	BASERAM+0x08
_LowLevel			EQU	0x0
_VoltageTransition		EQU	0x1
_CurrentDeltaSign		EQU	0x2
_PrevDeltaSign			EQU	0x3
_IntComplete			EQU	0x4
_IntResult			EQU	0x5
_ButtonFlag			EQU	0x6
_LED_Flash			EQU	0x7

IR_ProcessState			EQU	BASERAM+0x09
IR_LengthCounterH		EQU	BASERAM+0x0A
IR_LengthCounterL		EQU	BASERAM+0x0B
Offset				EQU	BASERAM+0x0C
CodeBuffer			EQU	BASERAM+0x0D
CodeBufferEnd			EQU	BASERAM+0x12	; for 6 bytes
BitCounter			EQU	BASERAM+0x13
BitMask				EQU	BASERAM+0x14

TimeoutG			EQU	BASERAM+0x15
TimeoutH			EQU	BASERAM+0x16
TimeoutL			EQU	BASERAM+0x17
ElapsedTimeG			EQU	BASERAM+0x18
ElapsedTimeH			EQU	BASERAM+0x19
ElapsedTimeL			EQU	BASERAM+0x1A
; if DISPLAY_RAW_CODES used (for testing only)
;SkipCounter			EQU	BASERAM+0x1B

ReturnCode			EQU	BASERAM+0x1C


;--------------------------------------------------------------------
; used by: fant_irg.asm
FreqCounter			EQU	BASERAM+0x1D
;--------------------------------------------------------------------
IR_ByteToSend			EQU	BASERAM+0x1E

;--------------------------------------------------------------------
; used by adc819.asm
ADC_DataG_temp			EQU	BASERAM+0x1F
ADC_DataH_temp			EQU	BASERAM+0x20
ADC_DataL_temp			EQU	BASERAM+0x21
SampleCounter			EQU	BASERAM+0x22
ADC_CounterH			EQU	BASERAM+0x23
ADC_CounterL			EQU	BASERAM+0x24
ADC_ResultH			EQU	BASERAM+0x25
ADC_ResultL			EQU	BASERAM+0x26

;--------------------------------------------------------------------
ADC_PeakVoltageH		EQU	BASERAM+0x27
ADC_PeakVoltageL		EQU	BASERAM+0x28

ADC_DeltaH			EQU	BASERAM+0x29
ADC_DeltaL			EQU	BASERAM+0x2A

ADC_ResultH_Prev		EQU	BASERAM+0x2B
ADC_ResultL_Prev		EQU	BASERAM+0x2C

ADC_PeakVoltageUpperH		EQU	BASERAM+0x2D
ADC_PeakVoltageUpperL		EQU	BASERAM+0x2E

ADC_PeakCurrentH		EQU	BASERAM+0x2F
ADC_PeakCurrentL		EQU	BASERAM+0x30

;--------------------------------------------------------------------
; MEMORY USED
; begin - do not modify the following order
ButtonStage			EQU	BASERAM+0x31	;
ButtonFlags			EQU	ButtonStage	;
_ButtonPressed			EQU	4
_ButtonCurrentlyPressed		EQU	5
_ButtonReleased			EQU	6
_ButtonTimeout			EQU	7
ButtonCounterH			EQU	BASERAM+0x32	;
ButtonCounterL			EQU	BASERAM+0x33	;

ButtonMask			EQU	BASERAM+0x34

; define your button(s)
Button0_Stage			EQU	BASERAM+0x35
Button0_Flags			EQU	Button0_Stage
Button0_CounterH		EQU	BASERAM+0x36
Button0_CounterL		EQU	BASERAM+0x37

temp				EQU	BASERAM+0x38

;--------------------------------------------------------------------
Checksum			EQU	BASERAM+0x39

;--------------------------------------------------------------------
State				EQU	BASERAM+0x3A

DelayVal04			EQU	BASERAM+0x3B

;--------------------------------------------------------------------
; used by IntHandle
KeepW				EQU	BASERAM+0x3C
KeepSTATUS			EQU	BASERAM+0x3D
KeepLED_Status			EQU	BASERAM+0x3E
IntTemp				EQU	BASERAM+0x3F
KeepPCLATH			EQU	BASERAM+0x40
IntRAMportB			EQU	BASERAM+0x41
IntKeepFSR			EQU	BASERAM+0x42
IntDelayVal01			EQU	BASERAM+0x43
IntDelayVal02			EQU	BASERAM+0x44

;--------------------------------------------------------------------
PowerupCounter			EQU	BASERAM+0x45

Counter				EQU	BASERAM+0x46

;--------------------------------------------------------------------
; in EEPROM
EE_ChecksumH			EQU	0x00
EE_ChecksumL			EQU	0x01

EE_IR_CmdToOn			EQU	0x02	; 0x02..0x07 (6 bytes)
EE_IR_CmdToOff			EQU	0x08	; 0x08..0x0D (6 bytes)

EE_Ptr				EQU	0x0E	; 0x00..0x0F
EE_PowerDataArea		EQU	0x10
EE_WriteCounter			EQU	0x00	; relative to EE_PowerDataArea
EE_PowerData			EQU	0x01	; relative to EE_PowerDataArea
;_EE_PowerDataAreaEnd		EQU	0x3F
_EE_PowerDataLength		EQU	0x10	; in words (2-byte)

;--------------------------------------------------------------------
; EEPROM AREA
; bits area to keep device status (on/off)
EE_PowerArea			EQU	0x30		; in EEPROM
_EE_PowerAreaLength		EQU	0x0F+1

EE_OnCommand			EQU	0x40	; 6 bytes
EE_OffCommand			EQU	0x50	; 6 bytes

