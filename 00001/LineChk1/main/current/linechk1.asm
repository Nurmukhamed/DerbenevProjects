; Date: 2003-0607a
;------- Project 'LineChk1' -------
; Status: somewhat functional

#define CLOCK	D'4000000'
#define	PIC16F876	1
#define DEBUG	0

#define	VERSION_STRING0	'1'
#define	VERSION_STRING1	'0'
#define	VERSION_STRING2	'0'

			TITLE	"PROJECT"

			LIST P=16F876
#include <p16f876.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#INCLUDE	"ram.asm"
#INCLUDE	"pins.asm"
#INCLUDE	"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
	MOVLW	'1'
	CLRF	NumberOfLines
aa:
			CALL	ConvertCharToDigit
; HexValue*=D'10'
			MOVWF	temp
			MOVF	NumberOfLines,w
			MOVWF	TempChar
			ADDWF	NumberOfLines,f
			ADDWF	NumberOfLines,f
			ADDWF	NumberOfLines,f
			ADDWF	NumberOfLines,f
			MOVF	NumberOfLines,w	; *5
			ADDWF	NumberOfLines,f	; *2

			MOVF	temp,w
			ADDWF	NumberOfLines,f
; check range
			MOVLW	_MaxChannelNumber+1+1
			SUBWF	NumberOfLines,w
			BTFSC	STATUS,C
			GOTO	SetNumberOfLinesToMonitorN		; >=_MaxChannelNumber+1
	MOVLW	'0'
	goto	aa
	GOTO	$
#endif
			CALL	CheckResetType

			CALL	PowerUpDelay

			CALL	InitRelays


			CALL	TestAllLEDs
			CALL	ResetAllLEDs

			CALL	ReadConfigFromEEPROM

			CALL	InitSerial
			CALL	ADC_Init

			CALL	CheckTerminalActivity
			BTFSC	STATUS,Z
			CALL	TerminalMenuConfig	; data on PC serial port detected
			GOTO	MainCycleInit
;--------------------------------------------------------------------
TerminalMenuConfig:
			CALL	TerminalMenu
			CALL	ResetAllLEDs
MainCycleInit:
; initialize buffer with "_NotConnected" state
			MOVLW	PrevLineState
			MOVWF	FSR
			CLRF	ChannelNumber
Init01:
			CALL	ResetTooLongTalkFlag

			MOVLW	_NotConnected
			MOVWF	INDF
			INCF	FSR,f
			INCF	ChannelNumber,f
			MOVLW	_MaxChannelNumber+1
			SUBWF	ChannelNumber,w
			BTFSS	STATUS,Z
			GOTO	Init01
; clear talk time counters
			MOVLW	TalkTimeCounters
			MOVWF	FSR
			CLRF	ChannelNumber
Init02:
			MOVLW	0x00
			MOVWF	INDF
			INCF	FSR,f
			INCF	ChannelNumber,f
			MOVLW	_MaxChannelNumber+1
			SUBWF	ChannelNumber,w
			BTFSS	STATUS,Z
			GOTO	Init02

		CLRF	LED_FlashMask0
		CLRF	LED_FlashMask1
		CLRF	LED_FlashMask2
		CLRF	LED_FlashMask3

			CLRF	ChannelNumber
;--------------------------------------------------------------------
MainCycle:
			CLRWDT

			MOVF	ChannelNumber,w
			CALL	DeactivateDisconnectRelay

; turn off LEDs while testing corresponding channel
			CALL	SetBlackLightC
; disconnect all lines from ADC
			CALL	DeactivateConnectRelays
			CALL	Delay100ms
; connect selected line to test

			CALL	ActivateConnectRelayC
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms

; enable busy tone detection
			BSF	RAMportA,_EnableBusyDet
			CALL	UpdatePortA
; delay before next
			MOVLW	_ChannelProcessingTime
			MOVWF	NumberOfSeconds
; Get previous line state from buffer
			MOVLW	PrevLineState
			ADDWF	ChannelNumber,w
			MOVWF	FSR
			MOVF	INDF,w
			MOVWF	CurrentLineState
	BSF	Flag,_FirstEntry
MainCycle01:
; measure line each second
			CALL    MeasureVoltage
			CALL    CalculateVoltage

			CALL	VerifyLineState
			MOVWF	NewLineState
			SUBWF	CurrentLineState,w
			BTFSS	STATUS,Z
			CALL	LogLineStatusChange
			MOVF	NewLineState,w
			MOVWF	CurrentLineState
; update previous line state
			MOVLW	PrevLineState
			ADDWF	ChannelNumber,w
			MOVWF	FSR
			MOVF	NewLineState,w
			MOVWF	INDF
; display result LED
; 			MOVF	CurrentLineState,w
			CALL	UpdateStatusLED
; check if we have talk state
		MOVLW	TalkTimeCounters
		ADDWF	ChannelNumber,w
		MOVWF	FSR

		MOVLW	_Talk
		SUBWF	CurrentLineState,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01c
; talk state
; inc counter only one time in cycle
	BTFSS	Flag,_FirstEntry
	GOTO	MainCycle01d
	BCF	Flag,_FirstEntry
	INCF	INDF,f
MainCycle01d:
; check for timeout
	MOVF	MaxTalkTimeC,w
	SUBWF	INDF,w
	BTFSS	STATUS,C
	GOTO	MainCycle01ae
; timeout has been reached
; check if this if first event
	
	CALL	DisplayTooLongTalkState	; on first event only

	MOVF	MaxTalkTimeC,w
	MOVWF	INDF		; stop further counting
; modify flash LED XOR mask
	CALL	SetLED_FlashMask
		GOTO	MainCycle01a
MainCycle01c:
; reset talk time counter
		CLRF	INDF
		CALL	ResetTooLongTalkFlag
		GOTO	MainCycle01ae
MainCycle01ae:
	CALL	ClearLED_FlashMask
MainCycle01a:
; check busy signal detection if line state is '_Talk'
		MOVLW	_Talk
		SUBWF	CurrentLineState,w
		BTFSS	STATUS,Z
		GOTO	MainCycle01a1
		BTFSC	PORTA,_Busy
		CALL	ResetLine
MainCycle01a1:
			CALL	GetPCF_Seconds
			BTFSC	Flag,_SecondsChanged
			GOTO	MainCycle01b		; second passed
; can do something here
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	TerminalMenuConfig
;			CALL	ToggleSpeaker
; flash LED
	CALL	UpdateLED_FlashCounter
	BTFSS	STATUS,Z
	GOTO	SkipUpdMask
		MOVF	LED_FlashMask0,w
		XORWF	LED_RamReg0,f
		MOVF	LED_FlashMask1,w
		XORWF	LED_RamReg1,f
		MOVF	LED_FlashMask2,w
		XORWF	LED_RamReg2,f
		MOVF	LED_FlashMask3,w
		XORWF	LED_RamReg3,f
SkipUpdMask:
		CALL	UpdateReg0
		CALL	UpdateReg1
		CALL	UpdateReg2
		CALL	UpdateReg3
		GOTO	MainCycle01a
MainCycle01b:
			DECFSZ	NumberOfSeconds,f
			GOTO	MainCycle01
; disable busy tone detection
			BCF	RAMportA,_EnableBusyDet
			CALL	UpdatePortA
; disconnect line from ADC
			CALL	DeactivateConnectRelays
			CALL	Delay10ms
			CALL	Delay10ms
; process next channel
			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBWF	NumberOfLines,w
			BTFSS	STATUS,C
			CLRF	ChannelNumber

			GOTO	MainCycle

;--------------------------------------------------------------------
; modify flash LED XOR mask
; in: ChannelNumber
; out: LED_FlashMask0,1,2,3
SetLED_FlashMask:
	CALL	CalculateLED_FlashMask
; update mask
	IORWF	INDF,f
	RETURN
;--------------------------------------------------------------------
ClearLED_FlashMask:
	CALL	CalculateLED_FlashMask
; update mask
	XORLW	0xFF
	ANDWF	INDF,f
	RETURN
;--------------------------------------------------------------------
; out: FSR,w
CalculateLED_FlashMask:
	RRF	ChannelNumber,w
	MOVWF	temp
	RRF	temp,w
	ANDLW	0x03
	ADDLW	LED_FlashMask0
	MOVWF	FSR
	MOVLW	0x03
	MOVWF	BitMask
	MOVF	ChannelNumber,w	; 
	ANDLW	0x03			;
	MOVWF	temp
SetLED_FlashMask1:
	MOVF	temp,f
	BTFSC	STATUS,Z
	GOTO	SetLED_FlashMask2
	BCF	STATUS,C
	RLF	BitMask,f
	RLF	BitMask,f
	DECF	temp,f
	GOTO	SetLED_FlashMask1
SetLED_FlashMask2:
	MOVF	BitMask,w
	RETURN

;--------------------------------------------------------------------
ReadConfigFromEEPROM:
; verify checksum in EEPROM
			MOVLW	0x00
			MOVWF	EE_Address
			CALL	EE_Read
			MOVLW	HIGH	_EEPROM_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			GOTO	EE_ChecksumMismatch
			INCF	EE_Address,f
			CALL	EE_Read
			MOVLW	LOW	_EEPROM_Checksum
			SUBWF	EE_Data,w
			BTFSS	STATUS,Z
			GOTO	EE_ChecksumMismatch
; EEPROM checksum verified OK
; Read NumberOfLines
			INCF	EE_Address,f	; 0x02
			CALL	EE_Read
			MOVWF	NumberOfLines
; Read LongTalkTime
			INCF	EE_Address,f	; 0x03
			CALL	EE_Read
			MOVWF	MaxTalkTimeC

			RETURN
;--------------------------------------------------------------------
EE_ChecksumMismatch:
; Display error message
			MOVLW	HIGH	EEPROM_ChecksumErrorMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	EEPROM_ChecksumErrorMessage
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ

; set default values
			MOVLW	0x00
			MOVWF	EE_Address
			MOVLW	HIGH	_EEPROM_Checksum
			MOVWF	EE_Data
			CALL	EE_WriteVfy
			INCF	EE_Address,f
			MOVLW	LOW	_EEPROM_Checksum
			MOVWF	EE_Data
			CALL	EE_WriteVfy
; set default number of lines
			INCF	EE_Address,f
			MOVLW	_MaxChannelNumber	; *
			MOVWF	EE_Data
			CALL	EE_WriteVfy
; set default LongTalkTime
			INCF	EE_Address,f	; 0x03
			MOVLW	_MaxTalkTime_C	; *
			MOVWF	EE_Data
			CALL	EE_WriteVfy
			RETURN
;--------------------------------------------------------------------
ResetLine:
			MOVF	ChannelNumber,w
			CALL	ActivateDisconnectRelay
			CALL	Delay1s
			CALL	Delay1s
			MOVF	ChannelNumber,w
			CALL	DeactivateDisconnectRelay
	CALL	UpdateLog_Reset
			RETURN

;--------------------------------------------------------------------
; in: CurrentLineState, NewLineState
LogLineStatusChange:
			CALL	DisplayCurrentTime
			MOVLW	' '
			CALL	T_SendChar
			CALL	DisplayLineNumber
			MOVF	CurrentLineState,w
;			CALL	DisplayHexValue
			CALL	DisplayLineState
			MOVLW	'>'
			CALL	T_SendChar
			MOVF	NewLineState,w
;			CALL	DisplayHexValue
			CALL	DisplayLineState
			CALL	DisplayCR_LF

			CALL    DisplayVoltage
			RETURN

;--------------------------------------------------------------------
DisplayTooLongTalkState:
; Display message only when state changed
	CALL	GetTooLongTalkFlag
	BTFSS	STATUS,Z
	GOTO	DisplayTooLongTalkState01
	CALL	SetTooLongTalkFlag
			CALL	DisplayCurrentTime
			MOVLW	' '
			CALL	T_SendChar

			CALL	DisplayLineNumber
			MOVLW	HIGH	TooLongTalkMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	TooLongTalkMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ
DisplayTooLongTalkState01:
			RETURN

;--------------------------------------------------------------------
ResetTooLongTalkFlag:
			CALL	GetTooLongTalkFlagPre
			MOVLW	0xFF
			XORWF	BitMask,w
				ANDWF	INDF,f		; set bit
			GOTO	GetTooLongTalkFlagFin
;--------------------------------------------------------------------
SetTooLongTalkFlag:
			CALL	GetTooLongTalkFlagPre
			MOVF	BitMask,w
				IORWF	INDF,f		; set bit
			GOTO	GetTooLongTalkFlagFin
;--------------------------------------------------------------------
; out: zero flag
GetTooLongTalkFlag:
			CALL	GetTooLongTalkFlagPre
			MOVF	BitMask,w
				ANDWF	INDF,w		;
				MOVWF	BitMask		; result
			MOVF	KeepFSR,w
			MOVWF	FSR
			MOVF	BitMask,w
			RETURN
;--------------------------------------------------------------------
; preprocess
GetTooLongTalkFlagPre:
			MOVLW	0x07
			ANDWF	ChannelNumber,w
			CALL	GetBitmask
			MOVWF	BitMask
			MOVF	FSR,w
			MOVWF	KeepFSR
			MOVLW	TooLongTalkFlags
			MOVWF	FSR
			BTFSC	ChannelNumber,3	; xxxx Rbbb
			INCF	FSR,f
			RETURN
;--------------------------------------------------------------------
GetTooLongTalkFlagFin:
			MOVF	KeepFSR,w
			MOVWF	FSR
			RETURN

;--------------------------------------------------------------------
; in: w: LineState
;_NotConnected		EQU	0x00
;_Talk			EQU	0x01
;_Free			EQU	0x02
;_Ring			EQU	0x03
;_Error			EQU	0x04
DisplayLineState:
			MOVWF	temp
			MOVLW	_NotConnected
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DisplayLineState01
; Not connected
			MOVLW	HIGH	NotConnectedMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	NotConnectedMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ
			GOTO	DisplayLineStateRet
DisplayLineState01:
			MOVLW	_Talk
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DisplayLineState02
; Talk
			MOVLW	HIGH	TalkMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	TalkMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ
			GOTO	DisplayLineStateRet
DisplayLineState02:
			MOVLW	_Free
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DisplayLineState03
; Free
			MOVLW	HIGH	FreeMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	FreeMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ
			GOTO	DisplayLineStateRet
DisplayLineState03:
			MOVLW	_Ring
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DisplayLineState04
; Ring
			MOVLW	HIGH	RingMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	RingMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ
			GOTO	DisplayLineStateRet
DisplayLineState04:
			MOVLW	_Error
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DisplayLineState05
; Error
			MOVLW	HIGH	ErrorMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ErrorMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ
			GOTO	DisplayLineStateRet
DisplayLineState05:

DisplayLineStateRet:
			RETURN

;--------------------------------------------------------------------
UpdateLog_Reset:
			CALL	DisplayCurrentTime
			MOVLW	' '
			CALL	T_SendChar
			CALL	DisplayLineNumber
			MOVLW	HIGH	ForcedResetMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ForcedResetMessageString
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ
			RETURN

;--------------------------------------------------------------------
; in: ChannelNumber
DisplayLineNumber:
			MOVLW	'L'
			CALL	T_SendChar
			MOVLW	'i'
			CALL	T_SendChar
			MOVLW	'n'
			CALL	T_SendChar
			MOVLW	'e'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	ChannelNumber,w
			CALL	DisplayHexValueBCD
			MOVLW	' '
			CALL	T_SendChar
			RETURN

;--------------------------------------------------------------------
; Displays hh:mm:ss
DisplayCurrentTime:
DisplayCurrentTime01:
			CALL	GetPCF_Hours
			CALL	GetPCF_Minutes
			CALL	GetPCF_Seconds	; 1
			CALL	GetPCF_Seconds	; 2nd time to compare
		BTFSC	Flag,_SecondsChanged
		GOTO	DisplayCurrentTime01
			MOVF	Hours,w
			CALL	DisplayHexValue
			MOVLW	':'
			CALL	T_SendChar
			MOVF	Minutes,w
			CALL	DisplayHexValue
			MOVLW	':'
			CALL	T_SendChar
			MOVF	Seconds,w
			CALL	DisplayHexValue

			RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; EEPROM routines
#INCLUDE		"eeprom.asm"
EE_WriteVfy:
			MOVF	EE_Data,w
			MOVWF	temp
			CALL	EE_Write
			CALL	EE_Read
			MOVF	EE_Data,w
			SUBWF	temp,w
			BTFSS	STATUS,Z
			GOTO	EE_WriteVfyError
			RETURN
;--------------------------------------------------------------------
#INCLUDE		"bin2bcd0.asm"

;--------------------------------------------------------------------
_MaxLED_FlashCounter	EQU	D'50'
UpdateLED_FlashCounter:
; increment byte. if byte>max then clear
			INCF	LED_FlashCounter,f
			MOVF	LED_FlashCounter,w
			SUBLW	_MaxLED_FlashCounter
			BTFSS	STATUS,C
			CLRF	LED_FlashCounter
			MOVF	LED_FlashCounter,w
			RETURN
;--------------------------------------------------------------------
ToggleSpeaker:
			MOVLW	(1<<_Speaker)
			XORWF	RAMportC,f
			GOTO	UpdatePortC

;--------------------------------------------------------------------
; light corresponding status LED according to line state
; in: w: CurrentLineState
UpdateStatusLED:
			MOVWF	temp
			SUBLW	_NotConnected
			BTFSS	STATUS,Z
			GOTO	UpdateStatusLED_01
; 
			CALL	SetRedLightC
			GOTO	UpdateStatusLED_Ret
UpdateStatusLED_01:
			MOVF	temp,w
			SUBLW	_Talk
			BTFSS	STATUS,Z
			GOTO	UpdateStatusLED_02
; 
			CALL	SetYellowLightC
			GOTO	UpdateStatusLED_Ret
UpdateStatusLED_02:
			MOVF	temp,w
			SUBLW	_Free
			BTFSS	STATUS,Z
			GOTO	UpdateStatusLED_03
; 
			CALL	SetGreenLightC
			GOTO	UpdateStatusLED_Ret
UpdateStatusLED_03:
			CALL	SetBlackLightC
			GOTO	UpdateStatusLED_Ret
UpdateStatusLED_Ret:
			RETURN
;--------------------------------------------------------------------
; in: ResultS+0(LSB),ResultS+1(MSB) - voltage (integer)
; out: LineState:
_NotConnected		EQU	0x00
_Talk			EQU	0x01
_Free			EQU	0x02
_Ring			EQU	0x03
_Error			EQU	0x04
VerifyLineState:
			MOVF	ResultS+1,f
			BTFSS	STATUS,Z
			GOTO	VerifyLineStateErr
; Compare lower bytes
			MOVLW	_MinLineVoltageTalk
			SUBWF	ResultS+0,w
			BTFSS	STATUS,C
			RETLW	_NotConnected

			MOVLW	_MaxLineVoltageTalk
			SUBWF	ResultS+0,w
			BTFSS	STATUS,C
			RETLW	_Talk

			MOVLW	_MinLineVoltageRing
			SUBWF	ResultS+0,w
			BTFSS	STATUS,C
			RETLW	_Free

			MOVLW	_MaxLineVoltageRing
			SUBWF	ResultS+0,w
			BTFSS	STATUS,C
			RETLW	_Ring
			RETLW	_Error
VerifyLineStateErr:
			MOVLW	_ArgumentIsOutOfRange
			GOTO	CriticalError

;--------------------------------------------------------------------
DisplayVoltage:
			CALL	DisplayLineNumber
			
			MOVF	ResultS+1,w	; high
			BTFSS	STATUS,Z
			GOTO	VoltageOutOfRangeError

			MOVLW	D'100'
			SUBWF	ResultS+0,w	; low
			BTFSS	STATUS,C
			GOTO	DisplayVoltage01	; <100

			MOVLW	D'100'
			SUBWF	ResultS+0,f	; ResultS-D'100'
			SUBWF	ResultS+0,w	; low
			BTFSS	STATUS,C
			GOTO	DisplayVoltage02	; <200

			MOVLW	D'100'
			SUBWF	ResultS+0,f	; ResultS-D'100'

;			SUBWF	ResultS+0,w	; low
;			BTFSS	STATUS,C
;			GOTO	DisplayVoltage03	; <300
DisplayVoltage03:
			MOVLW	'2'
			CALL	T_SendChar
			GOTO	DisplayVoltage01
DisplayVoltage02:
			MOVLW	'1'
			CALL	T_SendChar
DisplayVoltage01:
			MOVF	ResultS+0,w	; low
			CALL	DisplayHexValueBCD

			MOVLW	'V'
			CALL	T_SendChar

			CALL	DisplayCR_LF
			RETURN
;--------------------------------------------------------------------
VoltageOutOfRangeError:
			MOVLW	_VoltageOutOfRangeError
			GOTO	CriticalError
;--------------------------------------------------------------------
CheckResetType:
; verify checksum in RAM
			MOVLW	HIGH	_RamChecksum
			SUBWF	RAM_ChecksumH,w
			BTFSS	STATUS,Z
			GOTO	CheckResetTypeInit
			MOVLW	LOW	_RamChecksum
			SUBWF	RAM_ChecksumL,w
			BTFSS	STATUS,Z
			GOTO	CheckResetTypeInit
; checksum is OK, it means likely WDT reset
;
			MOVLW	HIGH	SW_ResetMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	SW_ResetMessageString
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ
			GOTO	CheckResetTypeRet
; initialize checksum
CheckResetTypeInit:
			MOVLW	HIGH	_RamChecksum
			MOVWF	RAM_ChecksumH
			MOVLW	LOW	_RamChecksum
			MOVWF	RAM_ChecksumL
; POWER-ON RESET
			MOVLW	HIGH	POR_ResetMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	POR_ResetMessageString
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ
			GOTO	CheckResetTypeRet
CheckResetTypeRet:
			RETURN

;--------------------------------------------------------------------
#INCLUDE	"pcf8583.asm"
;--------------------------------------------------------------------
#INCLUDE	"delay4.asm"

;--------------------------------------------------------------------
ADC_Init:
#if PIC16F876
; Set PORTA to proper operations
			BSF	STATUS,RP0
;			MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0
#else
	ERROR	"Unsupported PIC"
#endif
			RETURN

;--------------------------------------------------------------------
; Out: ADC_DataS+0 (low), ADC_DataS+1 (H)
MeasureVoltage:
#if 0
_TestADC    EQU D'100'
            MOVLW   HIGH    _TestADC
            MOVWF   ADC_DataS+1
            MOVLW   LOW    _TestADC
            MOVWF   ADC_DataS+0
            RETURN
#endif
			GOTO	GetADC_Data
;--------------------------------------------------------------------
_NumberOfSamples	EQU	D'16'
; Out: ADC_DataS+0 (low), ADC_DataS+1 (H)
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			MOVLW	_NumberOfSamples
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_DataS+0,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_DataS+1,w
			ADDWF	ADC_DataH_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataS+0
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataS+0,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataH_temp
#else
	ERROR	"Unsupported value"
#endif
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
GetADC_A0:
			BCF	PIR1,ADIF
			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
;			MOVLW	(1<<ADON)|(1<<ADCS0)	; OSC/8 - ok
			MOVWF	ADCON0
			GOTO	$+1
			BSF	ADCON0,GO
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02
; can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterL,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	GetADC_A0_01
GetADC_A0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataS+1
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7f,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataS+0
			RETURN

ADC_TimeoutError:
; clear result
;			MOVLW   0x00
;			MOVWF   ADC_DataS+0
;			MOVWF   ADC_DataS+0

			MOVLW   _ADC_TimeoutError
			GOTO	CriticalError
			RETURN

;--------------------------------------------------------------------
PowerUpDelay:
			GOTO	Delay1s
;--------------------------------------------------------------------
Delay1s:
; 1s
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			RETURN

;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			RETURN
;--------------------------------------------------------------------
TestAllLEDs:
			CALL	ResetAllLEDs
			CALL	Delay1s
; all Red to ON
			CLRF	ChannelNumber
TestAllLEDs01:
			CALL	SetRedLightC
			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSC	STATUS,C
			GOTO	TestAllLEDs01
		CALL	Delay1s
		CALL	Delay1s
; all Green to ON
			CLRF	ChannelNumber
TestAllLEDs02:
			CALL	SetYellowLightC

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSC	STATUS,C
			GOTO	TestAllLEDs02
		CALL	Delay1s
		CALL	Delay1s
; all Red to OFF
			CLRF	ChannelNumber
TestAllLEDs03:
			CALL	SetGreenLightC

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSC	STATUS,C
			GOTO	TestAllLEDs03
		CALL	Delay1s
		CALL	Delay1s
			RETURN

;--------------------------------------------------------------------
ResetAllLEDs:
			CLRF	ChannelNumber
ResetAllLEDs01:
			CALL	SetBlackLightC

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSC	STATUS,C
			GOTO	ResetAllLEDs01
			RETURN

;--------------------------------------------------------------------
InitRelays:
			CALL	DeactivateConnectRelays
			CLRF	ChannelNumber
InitRelays01:
		CALL	SetRedLightC
			MOVF	ChannelNumber,w
			CALL	DeactivateDisconnectRelay
			CALL	Delay10ms
		CALL	SetBlackLightC
		CALL	Delay10ms

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSC	STATUS,C
			GOTO	InitRelays01
			RETURN

;--------------------------------------------------------------------
_NotEnableRelayDecoder	EQU	0x4	; bit 4 of Register U11
DeactivateConnectRelays:
; disable decoder output
			MOVLW	1<<_NotEnableRelayDecoder
			IORWF	ConnectRelayRamReg,f
			GOTO	UpdateConnectRelayReg

;--------------------------------------------------------------------
; in, out: W=0x00.._MaxChannelNumber
; 
CheckChannelRange:
; check range
			MOVWF	temp
			MOVLW	_MaxChannelNumber+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	RelayNumberOutOfRangeError
			MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
ActivateConnectRelayC:
			MOVF	ChannelNumber,w
;--------------------------------------------------------------------
; in: W=0x00.._MaxChannelNumber
ActivateConnectRelay:
			CALL	CheckChannelRange
			MOVWF	ConnectRelayRamReg
; relay number within range
;--------------------------------------------------------------------
UpdateConnectRelayReg:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	ConnectRelayRamReg,w
			MOVWF	temp
UpdateConnectRelayReg01:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg6
			BSF	RAMportB,_CP6
			CALL	UpdatePortB
			BCF	RAMportB,_CP6
			CALL	UpdatePortB

; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateConnectRelayReg01
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe

			RETURN
;--------------------------------------------------------------------
; in: W=0x00.._MaxChannelNumber
ActivateDisconnectRelay:
; check range
			CALL	CheckChannelRange
			MOVWF	LED_Number
			MOVWF	temp
; relay number within range
; calculate register number
			RRF	temp,f
			RRF	temp,f
			RRF	temp,f
			MOVLW	0x01		; 
			ANDWF	temp,w
			MOVWF	RegisterNumber
; calculate bit number
			MOVLW	0x07		; 
			ANDWF	LED_Number,w
			MOVWF	BitNumber
; calculate bit mask
			MOVF	BitNumber,w
			CALL	GetBitmask
			MOVWF	BitMask
; update corresponding register
			MOVF	RegisterNumber,w
			SUBLW	0x00
			BTFSC	STATUS,Z
			GOTO	SetDisconnectRelayReg0
			SUBLW	0x00

			MOVF	RegisterNumber,w
			SUBLW	0x01
			BTFSC	STATUS,Z
			GOTO	SetDisconnectRelayReg1
;			SUBLW	0x01

			MOVLW	_ErrorCode01
			GOTO	ShouldNeverHappenError
;			RETURN

;--------------------------------------------------------------------
; in: W=0x00.._MaxChannelNumber
DeactivateDisconnectRelay:
; check range
			CALL	CheckChannelRange
			MOVWF	LED_Number
			MOVWF	temp
; relay number within range
; calculate register number
			RRF	temp,f
			RRF	temp,f
			RRF	temp,f
			MOVLW	0x01		; 
			ANDWF	temp,w
			MOVWF	RegisterNumber
; calculate bit number
			MOVLW	0x07		; 
			ANDWF	LED_Number,w
			MOVWF	BitNumber
; calculate bit mask
			MOVF	BitNumber,w
			CALL	GetBitmask
			MOVWF	BitMask
; update corresponding register
			MOVF	RegisterNumber,w
			SUBLW	0x00
			BTFSC	STATUS,Z
			GOTO	ResetDisconnectRelayReg0
			SUBLW	0x00

			MOVF	RegisterNumber,w
			SUBLW	0x01
			BTFSC	STATUS,Z
			GOTO	ResetDisconnectRelayReg1
;			SUBLW	0x01

			MOVLW	_ErrorCode02
			GOTO	ShouldNeverHappenError
;			RETURN

;--------------------------------------------------------------------
; in: w=0x00..0x07
GetBitmask:
			MOVWF	Offset
			MOVLW	LOW	BitMaskTable	;
			ADDWF	Offset,f
			MOVLW	HIGH	BitMaskTable
			BTFSC	STATUS,C
			ADDLW	0x01
			MOVWF	PCLATH

			MOVF	Offset,w
#if (BitMaskTable>>8)!=(BitMaskTableEnd>>8)
	Error "Segment Error"
#endif
			MOVWF	PCL			; load computed offset in PCL
BitMaskTable:
			RETLW	0x01
			RETLW	0x02
			RETLW	0x04
			RETLW	0x08
			RETLW	0x10
			RETLW	0x20
			RETLW	0x40
			RETLW	0x80
BitMaskTableEnd:

;--------------------------------------------------------------------
; sets RAM location and DisconnectRelayRegister0 according to BitMask
SetDisconnectRelayReg0:
			MOVF	BitMask,w
			IORWF	DisconnectRelayRamReg0,f
			MOVF	DisconnectRelayRamReg0,w
			GOTO	UpdateDisconnectRelayReg0

;--------------------------------------------------------------------
; sets RAM location and DisconnectRelayRegister1 according to BitMask
SetDisconnectRelayReg1:
			MOVF	BitMask,w
			IORWF	DisconnectRelayRamReg1,f
			MOVF	DisconnectRelayRamReg1,w
			GOTO	UpdateDisconnectRelayReg1

;--------------------------------------------------------------------
; resets RAM location and DisconnectRelayRegister0 according to BitMask
ResetDisconnectRelayReg0:
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	DisconnectRelayRamReg0,f
			MOVF	DisconnectRelayRamReg0,w
			GOTO	UpdateDisconnectRelayReg0

;--------------------------------------------------------------------
; resets RAM location and DisconnectRelayRegister1 according to BitMask
ResetDisconnectRelayReg1:
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	DisconnectRelayRamReg1,f
			MOVF	DisconnectRelayRamReg1,w
			GOTO	UpdateDisconnectRelayReg1

;--------------------------------------------------------------------
; in: DisconnectRelayRamReg0
UpdateDisconnectRelayReg0:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	DisconnectRelayRamReg0,w
			MOVWF	temp
UpdateDisconnectRelayReg0a:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg4
			BSF	RAMportB,_CP4
			CALL	UpdatePortB
			BCF	RAMportB,_CP4
			CALL	UpdatePortB

; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateDisconnectRelayReg0a
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

;--------------------------------------------------------------------
; in: DisconnectRelayRamReg1
UpdateDisconnectRelayReg1:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	DisconnectRelayRamReg1,w
			MOVWF	temp
UpdateDisconnectRelayReg1a:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg5
			BSF	RAMportB,_CP5
			CALL	UpdatePortB
			BCF	RAMportB,_CP5
			CALL	UpdatePortB

; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateDisconnectRelayReg1a
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

;--------------------------------------------------------------------
; in: ChannelNumner = 0x00.._MaxChannelNumber - LED number
ActivateGreenLEDc:
			BCF	Flag,_RedLed
			GOTO	ActivateLED
;--------------------------------------------------------------------
; in: ChannelNumner = 0x00.._MaxChannelNumber - LED number
ActivateRedLEDc:
			BSF	Flag,_RedLed
			GOTO	ActivateLED
;--------------------------------------------------------------------
ActivateLED:
			MOVF	ChannelNumber,w
; in: W=0x00.._MaxChannelNumber - LED number
ActivateRedLED:
; check range
			MOVWF	LED_Number
			MOVLW	_MaxChannelNumber+1
			SUBWF	LED_Number,w
			BTFSC	STATUS,C
			GOTO	LED_NumberOutOfRangeError
; LED number within range
; calculate register number
			RRF	LED_Number,w
			MOVWF	temp
			RRF	temp,w
			ANDLW	0x03		; 
			MOVWF	RegisterNumber
; calculate bit number
			MOVLW	0x03		; 
			ANDWF	LED_Number,w
			MOVWF	BitNumber

; calculate bit mask
			MOVF	BitNumber,w
			CALL	GetRegBitmask
			MOVWF	BitMask
; shift one bit left to select Green LED
		BTFSS	Flag,_RedLed
		ADDWF	BitMask,f	; only for Green
; update corresponding register
			MOVF	RegisterNumber,w
			SUBLW	0x00
			BTFSC	STATUS,Z
			GOTO	SetReg0
			SUBLW	0x00

			MOVF	RegisterNumber,w
			SUBLW	0x01
			BTFSC	STATUS,Z
			GOTO	SetReg1
			SUBLW	0x01

			MOVF	RegisterNumber,w
			SUBLW	0x02
			BTFSC	STATUS,Z
			GOTO	SetReg2
			SUBLW	0x02

			MOVF	RegisterNumber,w
			SUBLW	0x03
			BTFSC	STATUS,Z
			GOTO	SetReg3
;			SUBLW	0x03

			MOVLW	_ErrorCode03
			GOTO	ShouldNeverHappenError
;			RETURN

;--------------------------------------------------------------------
; sets RAM location and Register0 according to BitMask
SetReg0:
			MOVF	BitMask,w
			IORWF	LED_RamReg0,f
			MOVF	LED_RamReg0,w
			GOTO	UpdateReg0
;--------------------------------------------------------------------
; sets RAM location and Register1 according to BitMask
SetReg1:
			MOVF	BitMask,w
			IORWF	LED_RamReg1,f
			MOVF	LED_RamReg1,w
			GOTO	UpdateReg1
;--------------------------------------------------------------------
; sets RAM location and Register2 according to BitMask
SetReg2:
			MOVF	BitMask,w
			IORWF	LED_RamReg2,f
			MOVF	LED_RamReg2,w
			GOTO	UpdateReg2
;--------------------------------------------------------------------
; sets RAM location and Register3 according to BitMask
SetReg3:
			MOVF	BitMask,w
			IORWF	LED_RamReg3,f
			MOVF	LED_RamReg3,w
			GOTO	UpdateReg3

;--------------------------------------------------------------------
SetBlackLightC:
			CALL	DeactivateGreenLEDc
			GOTO	DeactivateRedLEDc
;--------------------------------------------------------------------
SetGreenLightC:
			CALL	ActivateGreenLEDc
			GOTO	DeactivateRedLEDc
;--------------------------------------------------------------------
SetRedLightC:
			CALL	ActivateRedLEDc
			GOTO	DeactivateGreenLEDc
;--------------------------------------------------------------------
SetYellowLightC:
			CALL	ActivateRedLEDc
			GOTO	ActivateGreenLEDc

;--------------------------------------------------------------------
DeactivateGreenLEDc:
			BCF	Flag,_RedLed
			GOTO	DeactivateLED
;--------------------------------------------------------------------
DeactivateRedLEDc:
			BSF	Flag,_RedLed
			GOTO	DeactivateLED
;--------------------------------------------------------------------
DeactivateLED:
			MOVF	ChannelNumber,w
; in: W=0..15 - LED number
DeactivateRedLED:
; check range
			MOVWF	LED_Number
			MOVLW	_MaxChannelNumber+1
			SUBWF	LED_Number,w
			BTFSC	STATUS,C
			GOTO	LED_NumberOutOfRangeError
; LED number within range
; calculate register number
			RRF	LED_Number,w
			MOVWF	temp
			RRF	temp,w
			ANDLW	0x03		; 
			MOVWF	RegisterNumber
; calculate bit number
			MOVLW	0x03		; 
			ANDWF	LED_Number,w
			MOVWF	BitNumber

; update LED_Register0
			MOVF	BitNumber,w
			CALL	GetRegBitmask
			MOVWF	BitMask
; shift one bit left to select Green LED
		BTFSS	Flag,_RedLed
		ADDWF	BitMask,f	; only for Green
; update corresponding register
			MOVF	RegisterNumber,w
			SUBLW	0x00
			BTFSC	STATUS,Z
			GOTO	ResetReg0
			SUBLW	0x00

			MOVF	RegisterNumber,w
			SUBLW	0x01
			BTFSC	STATUS,Z
			GOTO	ResetReg1
			SUBLW	0x01

			MOVF	RegisterNumber,w
			SUBLW	0x02
			BTFSC	STATUS,Z
			GOTO	ResetReg2
			SUBLW	0x02

			MOVF	RegisterNumber,w
			SUBLW	0x03
			BTFSC	STATUS,Z
			GOTO	ResetReg3
;			SUBLW	0x03

			GOTO	ShouldNeverHappenError
			RETURN

;--------------------------------------------------------------------
; resets RAM location and Register0 according to BitMask
ResetReg0:
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	LED_RamReg0,f
			MOVF	LED_RamReg0,w
			GOTO	UpdateReg0
;--------------------------------------------------------------------
; resets RAM location and Register1 according to BitMask
ResetReg1:
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	LED_RamReg1,f
			MOVF	LED_RamReg1,w
			GOTO	UpdateReg1
;--------------------------------------------------------------------
; resets RAM location and Register2 according to BitMask
ResetReg2:
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	LED_RamReg2,f
			MOVF	LED_RamReg2,w
			GOTO	UpdateReg2
;--------------------------------------------------------------------
; resets RAM location and Register3 according to BitMask
ResetReg3:
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	LED_RamReg3,f
			MOVF	LED_RamReg3,w
			GOTO	UpdateReg3

;--------------------------------------------------------------------
; in: LED_RamReg0
UpdateReg0:
		MOVLW	LED_RamReg0
		MOVWF	AddressOfRamReg
		MOVLW	(1<<_CP0)
		MOVWF	BitMask

		GOTO	UpdateRegX
UpdateRegX:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	ByteCounter
		MOVF	FSR,w
		MOVWF	OriginalFSR
		MOVF	AddressOfRamReg,w
		MOVWF	FSR
		MOVF	INDF,w
			MOVWF	temp
; restore FSR
		MOVF	OriginalFSR,w
		MOVWF	FSR
UpdateRegXa:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg0
			MOVF	BitMask,w
			IORWF	RAMportB,f
			CALL	UpdatePortB
			MOVLW	0xFF
			XORWF	BitMask,w
			ANDWF	RAMportB,f
			CALL	UpdatePortB
; prepare for next bit
			RLF	temp,f

			DECFSZ	ByteCounter,f
			GOTO	UpdateRegXa
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

;--------------------------------------------------------------------
; in: LED_RamReg1
UpdateReg1:
		MOVLW	LED_RamReg1
		MOVWF	AddressOfRamReg
		MOVLW	(1<<_CP1)
		MOVWF	BitMask

		GOTO	UpdateRegX

;--------------------------------------------------------------------
; in: LED_RamReg2
UpdateReg2:
		MOVLW	LED_RamReg2
		MOVWF	AddressOfRamReg
		MOVLW	(1<<_CP2)
		MOVWF	BitMask

		GOTO	UpdateRegX
;--------------------------------------------------------------------
; in: LED_RamReg3
UpdateReg3:
		MOVLW	LED_RamReg3
		MOVWF	AddressOfRamReg
		MOVLW	(1<<_CP3)
		MOVWF	BitMask

		GOTO	UpdateRegX
;--------------------------------------------------------------------
ResetStrobe:
			BCF	RAMportC,_STR
			GOTO	UpdatePortC
;--------------------------------------------------------------------
SetStrobe:
			BSF	RAMportC,_STR
			GOTO	UpdatePortC
;--------------------------------------------------------------------
ResetDat:
			BCF	RAMportC,_DAT
			GOTO	UpdatePortC
;--------------------------------------------------------------------
SetDat:
			BSF	RAMportC,_DAT
			GOTO	UpdatePortC

;--------------------------------------------------------------------
GetRegBitmask:
			MOVWF	Offset
			MOVLW	LOW	RegBitMaskTable	;
			ADDWF	Offset,f
			MOVLW	HIGH	RegBitMaskTable
			BTFSC	STATUS,C
			ADDLW	0x01
			MOVWF	PCLATH

			MOVF	Offset,w
#if (RegBitMaskTable>>8)!=(RegBitMaskTableEnd>>8)
	Error "Segment Error"
#endif
			MOVWF	PCL			; load computed offset in PCL
RegBitMaskTable:
			RETLW	0x01
			RETLW	0x04
			RETLW	0x10
			RETLW	0x40
RegBitMaskTableEnd:

;--------------------------------------------------------------------
EE_WriteVfyError:
			MOVLW	_EE_WriteVfyError
			GOTO	CriticalError
;--------------------------------------------------------------------
ShouldNeverHappenError:
;			MOVLW	_ShouldNeverHappenError
			GOTO	CriticalError
;--------------------------------------------------------------------
RelayNumberOutOfRangeError:
			MOVLW	_RelayNumberOutOfRangeError
			GOTO	CriticalError
LED_NumberOutOfRangeError:
			MOVLW	_LED_NumberOutOfRangeError
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
; Display "Error:" message
			MOVLW	HIGH	ErrorMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ErrorMessageString
			MOVWF	DataSetAddrL
			CALL	DisplayMessageZ

			MOVF	ErrorCode,w
			CALL	DisplayHexValue
			CALL	DisplayCR_LF

			MOVF	ErrorCode,w
			CALL	DisplayHexValue
; tasks to do
		CALL	InitRelays
		CALL	ResetAllLEDs
CriticalError01:
			CALL	ToggleSpeaker
			CALL	Delay1ms
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			CALL	CriticalErrorT	; data on PC serial port detected
			CALL	ToggleSpeaker
			CALL	Delay1ms
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			CALL	CriticalErrorT	; data on PC serial port detected
			GOTO	CriticalError01
;--------------------------------------------------------------------
CriticalErrorT:
			GOTO	Start

;--------------------------------------------------------------------
Delay1ms:
#if CLOCK!=D'4000000'
	ERROR	"Unsupported clock speed"
#endif
			MOVLW	D'99'
			MOVWF	DelayVal0
Delay1ms01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal0,f
			GOTO	Delay1ms01
			NOP
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
#include "rs232sw.asm"

DisplayHexValueBCD:
			CALL	Bin2BCD
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	T_SendChar

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+1
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+1
TE_ExitG:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
TE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1	& 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

; initialize variables
			CLRF	RAMportB

			CLRF	LED_RamReg0
			CLRF	LED_RamReg1
			CLRF	LED_RamReg2
			CLRF	LED_RamReg3

			RETURN

;--------------------------------------------------------------------
TerminalMenu:
TerminalMenu00:
; show welcome message
			MOVLW	HIGH	WelcomeMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	WelcomeMessageString
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ

TerminalMenu01:
			CALL	T_GetChar
			MOVWF	CharCode
; exit if ESC
			MOVLW	_ESC
			SUBWF	CharCode,w
			BTFSC	STATUS,Z
			GOTO	TerminalMenuRet
; check for '1'
			MOVLW	'1'
			SUBWF	CharCode,w
			BTFSC	STATUS,Z
			GOTO	SetTime
; check for '2'
			MOVLW	'2'
			SUBWF	CharCode,w
			BTFSC	STATUS,Z
			GOTO	SetNumberOfLinesToMonitor
; check for '3'
			MOVLW	'3'
			SUBWF	CharCode,w
			BTFSC	STATUS,Z
			GOTO	SetLongTalkTimeUnits

; check for 't'
			MOVLW	't'
			SUBWF	CharCode,w
			BTFSC	STATUS,Z
			GOTO	Test01

			GOTO	TerminalMenu00
TerminalMenuRet:
			RETURN
;--------------------------------------------------------------------
SetTime:
; DisplayCurrentTime
			CALL	DisplayCurrentTime
;
			MOVLW	HIGH	SetTimeMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	SetTimeMessageString
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ
			CALL	EnterTime
			CALL	DisplayCR_LF
			CALL	DisplayCurrentTime
			CALL	DisplayCR_LF
			RETURN
;--------------------------------------------------------------------
EnterTime:
			MOVLW	TimeCharBuffer
			MOVWF	FSR
; fill buffer with '0'
			MOVLW	D'6'
			MOVWF	ByteCounter
			MOVLW	'0'
EnterTime00:
			MOVWF	INDF
			INCF	FSR,f
			DECFSZ	ByteCounter,f
			GOTO	EnterTime00
			MOVLW	TimeCharBuffer
			MOVWF	FSR
		BCF	Flag,_Success	; 
EnterTime01:
			CALL	T_GetChar
			MOVWF	CurrentDigit
			MOVLW	CR
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	UpdateTime

			MOVLW	_ESC
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	EnterTimeRetN	; no changes

; check for backspace
			MOVLW	BS			; backspace
			SUBWF	CurrentDigit,w
			BTFSS	STATUS,Z
			GOTO	EnterTime02
; check range
	MOVLW	TimeCharBuffer
	ADDLW	0x01
	SUBWF	FSR,w
	BTFSS	STATUS,C
	GOTO	EnterTimeCont
	DECF	FSR,f
; delete previous symbol on the terminal
	MOVLW	BS
	CALL	T_SendChar
	MOVLW	' '
	CALL	T_SendChar
	MOVLW	BS
	CALL	T_SendChar
	GOTO	EnterTimeCont
EnterTime02:
			MOVF	CurrentDigit,w
			CALL	ChkCharN
			BTFSC	STATUS,Z
			GOTO	EnterTimeErr
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TimeCharBuffer+_TimeCharBufferLength+1
			SUBWF	FSR,w
			BTFSC	STATUS,C
			GOTO	EnterTimeErr	; too many digits
		BSF	Flag,_Success	;
; show correct digit (char)
			MOVF	CurrentDigit,w
			CALL	T_SendChar
EnterTimeCont:
			GOTO	EnterTime01		; continue
UpdateTime:
		BTFSS	Flag,_Success	; check if no data entered then no changes
		GOTO	EnterTimeRet
; update time
			MOVLW	TimeCharBuffer
			MOVWF	FSR

; convert chars to digits
Convert01:
			MOVLW	'0'
			SUBWF	INDF,f
			INCF	FSR,f
			MOVLW	TimeCharBuffer+_TimeCharBufferLength+1
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	Convert01

			MOVLW	TimeCharBuffer
			MOVWF	FSR
; clear Seconds
			MOVLW	0x00
			CALL	SetPCF_Seconds
; hours
			SWAPF	INDF,w
			ANDLW	0xF0
			MOVWF	Hours
			INCF	FSR,f
			MOVF	INDF,w
			ANDLW	0x0F
			IORWF	Hours,w
			INCF	FSR,f
			CALL	SetPCF_Hours
; minutes
			SWAPF	INDF,w
			ANDLW	0xF0
			MOVWF	Minutes
			INCF	FSR,f
			MOVF	INDF,w
			ANDLW	0x0F
			IORWF	Minutes,w
			INCF	FSR,f
			CALL	SetPCF_Minutes
; seconds
			SWAPF	INDF,w
			ANDLW	0xF0
			MOVWF	Seconds
			INCF	FSR,f
			MOVF	INDF,w
			ANDLW	0x0F
			IORWF	Seconds,w
			INCF	FSR,f
			CALL	SetPCF_Seconds

;			GOTO	EnterTimeRet
EnterTimeRetN:
;			GOTO	EnterTimeRet
EnterTimeErr:
EnterTimeRet:
			CALL	DisplayCR_LF
			RETURN

;--------------------------------------------------------------------
SetNumberOfLinesToMonitor:
; display current value
			MOVLW	HIGH	CurrentNumberOfLinesMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	CurrentNumberOfLinesMessage
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ

			MOVLW	_EE_NumberOfLines
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	NumberOfLines
		ADDLW	0x01	; to display correctly
			CALL	DisplayHexValueBCD
			CALL	DisplayCR_LF
;
		MOVLW	'>'
		CALL	T_SendChar
; 
			CLRF	NumberOfLines	;
SetNumberOfLinesToMonitor01:
			CALL	T_GetChar
			MOVWF	CurrentDigit
			MOVLW	CR
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	UpdateNumberOfLines

			MOVLW	_ESC
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	SetNumberOfLinesToMonitorN	; no changes

			MOVF	CurrentDigit,w
			CALL	ChkCharN
			BTFSC	STATUS,Z
			GOTO	SetNumberOfLinesToMonitorErr
; convert char to digit
			CALL	ConvertCharToDigit
; HexValue*=D'10'
			MOVWF	temp
			MOVF	NumberOfLines,w
			MOVWF	TempChar
			ADDWF	NumberOfLines,f
			ADDWF	NumberOfLines,f
			ADDWF	NumberOfLines,f
			ADDWF	NumberOfLines,f
			MOVF	NumberOfLines,w	; *5
			ADDWF	NumberOfLines,f	; *2

			MOVF	temp,w
			ADDWF	NumberOfLines,f
; check range
			MOVLW	_MaxChannelNumber+1+1
			SUBWF	NumberOfLines,w
			BTFSC	STATUS,C
			GOTO	SetNumberOfLinesToMonitorN		; >=_MaxChannelNumber+1
;
; show correct digit (char)
			MOVF	CurrentDigit,w
			CALL	T_SendChar
			GOTO	SetNumberOfLinesToMonitor01
UpdateNumberOfLines:
; check range
			MOVF	NumberOfLines,w
			BTFSC	STATUS,Z
			GOTO	SetNumberOfLinesToMonitorN		; if zero

			MOVLW	_EE_NumberOfLines
			MOVWF	EE_Address
			MOVF	NumberOfLines,w
		ADDLW	0xFF	; -1
			MOVWF	EE_Data
			CALL	EE_Write

; display new number of lines
			CALL	DisplayCR_LF
		MOVF	NumberOfLines,w
		CALL	DisplayHexValueBCD
			CALL	DisplayCR_LF

			GOTO	UpdateNumberOfLinesRet
SetNumberOfLinesToMonitorN:
;			GOTO	UpdateNumberOfLinesRet
SetNumberOfLinesToMonitorErr:
UpdateNumberOfLinesRet:
			CALL	ReadConfigFromEEPROM
			CALL	DisplayCR_LF
			RETURN

;--------------------------------------------------------------------
; 
ConvertCharToDigit:
			MOVWF	temp
			MOVLW	'0'
			SUBWF	temp,w
			RETURN

;--------------------------------------------------------------------
; allow only digits '0'..'9'
; zero flag is set if error
; return digit
ChkCharN:
			MOVWF	temp
			MOVLW	'0'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	T_GetCharN_Err
			MOVLW	'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	T_GetCharN_Err
; valid range '0'..'9'
			MOVF	temp,w
			MOVLW	'0'
			SUBWF	temp,w
			GOTO	T_GetCharN_Ret
T_GetCharN_Err:
			GOTO	ReturnZero
T_GetCharN_Ret:
			MOVF	temp,w		; return original char
			RETURN

;--------------------------------------------------------------------
SetLongTalkTimeUnits:
; display current value
			MOVLW	HIGH	CurrentLongTalkTimeMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	CurrentLongTalkTimeMessage
			MOVWF	DataSetAddrL

			CALL	DisplayMessageZ

			MOVLW	_EE_MaxTalkTime
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxTalkTimeC
			CALL	DisplayHexValue
; in HEX
			MOVLW	'H'
			CALL	T_SendChar
			CALL	DisplayCR_LF
;
		MOVLW	'>'
		CALL	T_SendChar
; 
			CLRF	MaxTalkTimeC	;
SetLongTalkTimeUnits01:
			CALL	T_GetChar
			MOVWF	CurrentDigit
			MOVLW	CR
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	SetLongTalkTimeUnitsUpd

			MOVLW	_ESC
			SUBWF	CurrentDigit,w
			BTFSC	STATUS,Z
			GOTO	SetLongTalkTimeUnitsN	; no changes

			MOVF	CurrentDigit,w
			CALL	ChkCharN
			BTFSC	STATUS,Z
			GOTO	SetLongTalkTimeUnitsErr
; convert char to digit
			CALL	ConvertCharToDigit
; HexValue*=D'10'
			MOVWF	temp
			MOVF	MaxTalkTimeC,w
			MOVWF	TempChar
			ADDWF	MaxTalkTimeC,f
			ADDWF	MaxTalkTimeC,f
			ADDWF	MaxTalkTimeC,f
			ADDWF	MaxTalkTimeC,f
			MOVF	MaxTalkTimeC,w	; *5
			ADDWF	MaxTalkTimeC,f	; *2

			MOVF	temp,w
			ADDWF	MaxTalkTimeC,f
#if 0
; check range
			MOVLW	D'250'
			SUBWF	MaxTalkTimeC,w
			BTFSC	STATUS,C
			GOTO	SetLongTalkTimeUnitsN		; >=
#endif
;
; show correct digit (char)
			MOVF	CurrentDigit,w
			CALL	T_SendChar
			GOTO	SetLongTalkTimeUnits01
SetLongTalkTimeUnitsUpd:
; check range
			MOVF	MaxTalkTimeC,w
			BTFSC	STATUS,Z
			GOTO	SetLongTalkTimeUnitsN

			MOVLW	_EE_MaxTalkTime
			MOVWF	EE_Address
			MOVF	MaxTalkTimeC,w
			MOVWF	EE_Data
			CALL	EE_Write

; display new LongTalkTime units
			CALL	DisplayCR_LF
		MOVF	MaxTalkTimeC,w
		CALL	DisplayHexValue
; in HEX
		MOVLW	'H'
		CALL	T_SendChar
			CALL	DisplayCR_LF

			GOTO	SetLongTalkTimeUnitsRet
SetLongTalkTimeUnitsN:
;			GOTO	SetLongTalkTimeUnitsRet
SetLongTalkTimeUnitsErr:
SetLongTalkTimeUnitsRet:
			CALL	ReadConfigFromEEPROM
			CALL	DisplayCR_LF
			RETURN
;--------------------------------------------------------------------
Test01:
#if 0
			MOVLW	0x00
			CALL	SetPCF_Hours
			MOVLW	0x00
			CALL	SetPCF_Minutes
			MOVLW	0x00
			CALL	SetPCF_Seconds
			RETURN
Test01_Loop:
			MOVLW	0x55
			CALL	DisplayHexValue
			MOVLW	0xAA
			CALL	DisplayHexValue

			MOVLW	' '
			CALL	T_SendChar

			CALL	GetPCF_Minutes
			MOVF	Minutes,w
			CALL	DisplayHexValue

			CALL	GetPCF_Seconds
			MOVF	Seconds,w
			CALL	DisplayHexValue

			CALL	DisplayCR_LF

			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	Test01_Ret
; no terminal activity
			GOTO	Test01_Loop
Test01_Ret:
#endif
			RETURN

;--------------------------------------------------------------------
DisplayCR_LF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
; out: Z=1 when data detected
CheckTerminalActivity:
			CALL	SetWaitTerminalTimeout
			CALL	ClearElapsedTime
CheckTerminalActivity01:
			CALL	CheckT_RX_Status
			BTFSS	STATUS,Z
			GOTO	CheckTerminalActivityOn
; no terminal activity
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z		; 1
			GOTO	CheckTerminalActivity01
; if timeout - no data detected
			GOTO	ReturnOne
CheckTerminalActivityOn:
			GOTO	ReturnZero

;--------------------------------------------------------------------
_WaitTerminalTimeout	EQU	0x8000		;
SetWaitTerminalTimeout:
			MOVLW	0x00
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitTerminalTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitTerminalTimeout
			MOVWF	TimeoutL
			RETURN

#if $>(0x7FFF-12)
	ERROR	"Bank error"
#endif
;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL
; display zero-terminated message
DisplayMessageZ:
			BSF	PCLATH,3
			CALL	DisplayMessageZ_P1
			BCF	PCLATH,3
			RETURN

;--------------------------------------------------------------------
CalculateVoltage:
			BSF	PCLATH,3
			CALL    CalculateVoltageP1
			BCF	PCLATH,3
			RETURN

;--------------------------------------------------------------------
#if $>(0x7FFF-4)
	ERROR	"Bank error"
#endif
DisplayMessage:
			BSF	PCLATH,3
			CALL	DisplayMessageP1
			BCF	PCLATH,3
			RETURN

;--------------------------------------------------------------------
; Program memory page 01
			ORG	0x0800
;--------------------------------------------------------------------
; display zero-terminated message
DisplayMessageZ_P1:
			CLRF	ByteCounter	; pointer
DisplayMessageZ_P1a:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			IORLW	0x00
			BTFSC	STATUS,Z
			GOTO	DisplayMessageZ_Ret
			BCF	PCLATH,3	; set page 0
			CALL	T_SendChar
			BSF	PCLATH,3	; set page 1

			INCF	ByteCounter,f	; point to next char
			GOTO	DisplayMessageZ_P1a
DisplayMessageZ_Ret:
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if data is the same (compare successful)
DisplayMessageP1:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			BCF	PCLATH,3	; set page 0
			CALL	T_SendChar
			BSF	PCLATH,3	; set page 1

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL
;--------------------------------------------------------------------
WelcomeMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'P'
			RETLW	'h'
			RETLW	'o'
			RETLW	'n'
			RETLW	'e'
			RETLW	' '
			RETLW	'l'
			RETLW	'i'
			RETLW	'n'
			RETLW	'e'
			RETLW	' '
			RETLW	'm'
			RETLW	'o'
			RETLW	'n'
			RETLW	'i'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	' '
			RETLW	'v'
			RETLW	VERSION_STRING0
			RETLW	'.'
			RETLW	VERSION_STRING1
			RETLW	VERSION_STRING2
			RETLW	CR
			RETLW	LF
			RETLW	'1'
			RETLW	'-'
			RETLW	'S'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	't'
			RETLW	'i'
			RETLW	'm'
			RETLW	'e'
			RETLW	CR
			RETLW	LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'S'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	'n'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'o'
			RETLW	'f'
			RETLW	' '
			RETLW	'l'
			RETLW	'i'
			RETLW	'n'
			RETLW	'e'
			RETLW	's'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'm'
			RETLW	'o'
			RETLW	'n'
			RETLW	'i'
			RETLW	't'
			RETLW	'o'
			RETLW	'r'
			RETLW	CR
			RETLW	LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'S'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	'L'
			RETLW	'o'
			RETLW	'n'
			RETLW	'g'
			RETLW	'T'
			RETLW	'a'
			RETLW	'l'
			RETLW	'k'
			RETLW	'T'
			RETLW	'i'
			RETLW	'm'
			RETLW	'e'
			RETLW	' '
			RETLW	'('
			RETLW	'u'
			RETLW	'n'
			RETLW	'i'
			RETLW	't'
			RETLW	's'
			RETLW	')'
			RETLW	CR
			RETLW	LF
			RETLW	0x00

;--------------------------------------------------------------------
POR_ResetMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'P'
			RETLW	'o'
			RETLW	'w'
			RETLW	'e'
			RETLW	'r'
			RETLW	'-'
			RETLW	'o'
			RETLW	'n'
			RETLW	' '
			RETLW	'R'
			RETLW	'e'
			RETLW	's'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	CR
			RETLW	LF
			RETLW	0x00

;--------------------------------------------------------------------
SW_ResetMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	'S'
			RETLW	'o'
			RETLW	'f'
			RETLW	't'
			RETLW	'w'
			RETLW	'a'
			RETLW	'r'
			RETLW	'e'
			RETLW	' '
			RETLW	'r'
			RETLW	'e'
			RETLW	's'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	CR
			RETLW	LF
			RETLW	0x00

;--------------------------------------------------------------------
ForcedResetMessageString:
			RETLW	'F'
			RETLW	'o'
			RETLW	'r'
			RETLW	'c'
			RETLW	'e'
			RETLW	'd'
			RETLW	' '
			RETLW	'r'
			RETLW	'e'
			RETLW	's'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	'('
			RETLW	'b'
			RETLW	'u'
			RETLW	's'
			RETLW	'y'
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	'n'
			RETLW	'e'
			RETLW	')'
			RETLW	CR
			RETLW	LF
			RETLW	0x00
;--------------------------------------------------------------------

#if $>0x1000
	ERROR	"Program memory page error"
#endif
;--------------------------------------------------------------------
_MaxVoltage		EQU	D'200'
; in: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
; out: ResultS+0(LSB),ResultS+1(MSB) - voltage (integer)
CalculateVoltageP1:
; _MaxVoltage
		movlw  LOW  _MaxVoltage
		movwf  TempResult0+0
		movlw  HIGH  _MaxVoltage
		movwf  TempResult0+1
		movlw  0x00
		movwf  TempResult1+0
		movlw  0x00
		movwf  TempResult1+1

		movf   ADC_DataS+0,W
		movwf  TempArg1+0
		movf   ADC_DataS+1,W
		movwf  TempArg1+1
		MOVLW	0x00
		movwf  TempArg0+0
		movwf  TempArg0+1
		call   L0x03C3		; multiply (long) ?

; 1023=0x03FF
		movlw  0xFF
		movwf  TempResult0+0
		movlw  0x03
		movwf  TempResult0+1
		movlw  0x00
		movwf  TempResult1+0
		movlw  0x00
		movwf  TempResult1+1
		call   L0x034E		; divide ?

		movf   TempArg1+0,W
;		movwf  ResultL+0
	MOVWF	ResultS+0
		movf   TempArg1+1,W
;		movwf  ResultL+1
	MOVWF	ResultS+1
;		movf   TempArg0+0,W
;		movwf  ResultL+2
;		movf   TempArg0+1,W
;		movwf  ResultL+3
		RETURN

L0x034E:
		clrf   FSR
		clrf   TempByte4
		clrf   TempByte0
		clrf   TempByte1
		clrf   TempByte2
		clrf   TempByte3
		movf   TempResult0+0,W
		iorwf  TempResult0+1,W
		iorwf  TempResult1+0,W
		iorwf  TempResult1+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0xC0
		andwf  TempByte4,f
		goto   L0x0363
L0x035D:
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		incf   TempByte4,f
L0x0363:
		btfss  TempResult1+1,0x7
		goto   L0x035D
		incf   TempByte4,f
L0x0366:
		bcf    STATUS,C
		rlf    TempByte0,f
		rlf    TempByte1,f
		rlf    TempByte2,f
		rlf    TempByte3,f
		movf   TempResult1+1,W
		subwf  TempArg0+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult1+0,W
		subwf  TempArg0+0,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+0,W
		subwf  TempArg1+0,W
L0x0379:
		btfss  STATUS,C
		goto   L0x038A
		bsf    TempByte0,0x0
		movf   TempResult0+0,W
		subwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfss  STATUS,C
		incfsz TempResult0+1,W
		subwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfss  STATUS,C
		incfsz TempResult1+0,W
		subwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfss  STATUS,C
		incfsz TempResult1+1,W
		subwf  TempArg0+1,f
L0x038A:
		bcf    STATUS,C
		rrf    TempResult1+1,f
		rrf    TempResult1+0,f
		rrf    TempResult0+1,f
		rrf    TempResult0+0,f
		decf   TempByte4,f
		movf   TempByte4,W
		andlw  0x3F
		btfss  STATUS,Z
		goto   L0x0366
		btfss  TempByte4,0x6
		goto   L0x03A3
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
L0x03A3:
		movf   TempArg1+0,W
		movwf  TempResult0+0
		movf   TempArg1+1,W
		movwf  TempResult0+1
		movf   TempArg0+0,W
		movwf  TempResult1+0
		movf   TempArg0+1,W
		movwf  TempResult1+1
		movf   TempByte0,W
		movwf  TempArg1+0
		movf   TempByte1,W
		movwf  TempArg1+1
		movf   TempByte2,W
		movwf  TempArg0+0
		movf   TempByte3,W
		movwf  TempArg0+1
		btfss  TempByte4,0x7
		goto   L0x03F1
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
		goto   L0x03F1
L0x03C3:
		clrf   FSR
		movf   TempArg1+0,W
		movwf  TempByte0
		movf   TempArg1+1,W
		movwf  TempByte1
		movf   TempArg0+0,W
		movwf  TempByte2
		movf   TempArg0+1,W
		movwf  TempByte3
		clrf   TempArg0+0
		clrf   TempArg0+1
		clrf   TempArg1+0
		clrf   TempArg1+1
L0x03D0:
		bcf    STATUS,C
		rrf    TempByte3,f
		rrf    TempByte2,f
		rrf    TempByte1,f
		rrf    TempByte0,f
		btfss  STATUS,C
		goto   L0x03E5
		movf   TempResult0+0,W
		addwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfsc  STATUS,C
		incfsz TempResult0+1,W
		addwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfsc  STATUS,C
		incfsz TempResult1+0,W
		addwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfsc  STATUS,C
		incfsz TempResult1+1,W
		addwf  TempArg0+1,f
L0x03E5:
		movf   TempByte0,W
		iorwf  TempByte1,W
		iorwf  TempByte2,W
		iorwf  TempByte3,W
		btfsc  STATUS,Z
		goto   L0x03F1
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		goto   L0x03D0
L0x03F1:
		movf   FSR,f
		btfsc  STATUS,Z
		retlw  0x00
		movf   TempArg0+1,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg0+0,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg1+1,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg1+0,W
		movwf  INDF
		retlw  0x00
;--------------------------------------------------------------------
NotConnectedMessageString:
			RETLW	'N'
			RETLW	'o'
			RETLW	't'
			RETLW	'C'
			RETLW	'o'
			RETLW	'n'
			RETLW	'n'
			RETLW	'e'
			RETLW	'c'
			RETLW	't'
			RETLW	'e'
			RETLW	'd'
			RETLW	0x00
;--------------------------------------------------------------------
TalkMessageString:
			RETLW	'T'
			RETLW	'a'
			RETLW	'l'
			RETLW	'k'
			RETLW	0x00

;--------------------------------------------------------------------
FreeMessageString:
			RETLW	'F'
			RETLW	'r'
			RETLW	'e'
			RETLW	'e'
			RETLW	0x00

;--------------------------------------------------------------------
RingMessageString:
			RETLW	'R'
			RETLW	'i'
			RETLW	'n'
			RETLW	'g'
			RETLW	0x00

;--------------------------------------------------------------------
ErrorMessageString:
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	0x00

;--------------------------------------------------------------------
SetTimeMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	'S'
			RETLW	'e'
			RETLW	't'
			RETLW	' '
			RETLW	't'
			RETLW	'i'
			RETLW	'm'
			RETLW	'e'
			RETLW	CR
			RETLW	LF
			RETLW	'h'
			RETLW	'h'
			RETLW	'm'
			RETLW	'm'
			RETLW	's'
			RETLW	's'
			RETLW	':'
			RETLW	' '
			RETLW	0x00

;--------------------------------------------------------------------
TooLongTalkMessageString:
			RETLW	' '
			RETLW	'T'
			RETLW	'o'
			RETLW	'o'
			RETLW	' '
			RETLW	'l'
			RETLW	'o'
			RETLW	'n'
			RETLW	'g'
			RETLW	' '
			RETLW	't'
			RETLW	'a'
			RETLW	'l'
			RETLW	'k'
			RETLW	' '
			RETLW	CR
			RETLW	LF
			RETLW	0x00

;--------------------------------------------------------------------
CurrentNumberOfLinesMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'C'
			RETLW	'u'
			RETLW	'r'
			RETLW	'r'
			RETLW	'e'
			RETLW	'n'
			RETLW	't'
			RETLW	' '
			RETLW	'n'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'o'
			RETLW	'f'
			RETLW	' '
			RETLW	'l'
			RETLW	'i'
			RETLW	'n'
			RETLW	'e'
			RETLW	's'
			RETLW	':'
			RETLW	' '
			RETLW	0x00
;--------------------------------------------------------------------
CurrentLongTalkTimeMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'C'
			RETLW	'u'
			RETLW	'r'
			RETLW	'r'
			RETLW	'e'
			RETLW	'n'
			RETLW	't'
			RETLW	' '
			RETLW	'L'
			RETLW	'o'
			RETLW	'n'
			RETLW	'g'
			RETLW	'T'
			RETLW	'a'
			RETLW	'l'
			RETLW	'k'
			RETLW	'T'
			RETLW	'i'
			RETLW	'm'
			RETLW	'e'
			RETLW	':'
			RETLW	' '
			RETLW	0x00
;--------------------------------------------------------------------
EEPROM_ChecksumErrorMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'E'
			RETLW	'E'
			RETLW	'P'
			RETLW	'R'
			RETLW	'O'
			RETLW	'M'
			RETLW	' '
			RETLW	'c'
			RETLW	'h'
			RETLW	'e'
			RETLW	'c'
			RETLW	'k'
			RETLW	's'
			RETLW	'u'
			RETLW	'm'
			RETLW	' '
			RETLW	'e'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	'.'
			RETLW	CR
			RETLW	LF
			RETLW	0x00

;--------------------------------------------------------------------
CriticalErrorMessageString:
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	':'
			RETLW	0x00

;--------------------------------------------------------------------
			END

