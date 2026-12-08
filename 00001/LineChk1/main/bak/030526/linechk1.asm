; Date: 2003-0515
;------- Project 'LineChk1' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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
			CALL	PowerUpDelay
			CALL	InitSerial
			CALL	InitRelays
			CALL	ResetAllLEDs
#if 1
;  MOVLW	0x05
;	CALL	DeactivateGreenLED
;a0:
;	CALL	T_GetChar
;	MOVLW	0x00
;	MOVWF	LED_RamReg0
;	CALL	UpdateReg0
;	CALL	T_GetChar
;	MOVLW	0x01
;	MOVWF	LED_RamReg0
;	CALL	UpdateReg0
;	goto	a0

; in: W=0..15 - LED number
	CLRF	ChannelNumber
aaa:
	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	ActivateDisconnectRelay

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	DeactivateDisconnectRelay

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	ActivateRedLED

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	ActivateGreenLED

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	DeactivateRedLED

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	DeactivateGreenLED
; 1
			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSS	STATUS,C
			CLRF	ChannelNumber
	goto	aaa

	INCF	ChannelNumber,f
	MOVF	ChannelNumber,w
	SUBLW	_MaxChannelNumber
	BTFSS	STATUS,C
	CLRF	ChannelNumber

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	DeactivateRedLED

	CALL	T_GetChar
	MOVF	ChannelNumber,w
	CALL	ActivateRedLED

;	MOVF	ChannelNumber,w
;	CALL	DeactivateGreenLED

	MOVF	ChannelNumber,w
	ADDLW	'0'
	CALL	T_SendChar
	GOTO	aaa
#endif

#if 0
; TEST
	MOVLW	0x02
	MOVWF	LED_RamReg0
	CALL	UpdateReg0
	goto	$
;	MOVLW	0x4
;	CALL	GetRegBitmask
;	CALL	ActivateRedLED
aaa:
	goto	aaa
_CompareValue	EQU	D'0'
		MOVLW	0x01
		MOVWF	DelayVal0

;aaa:
		MOVF	DelayVal0,w
		SUBLW	_CompareValue
		BTFSC	STATUS,Z
		GOTO	TrueCondition
		SUBLW	_CompareValue

		INCF	DelayVal0,f
		GOTO	aaa
TrueCondition:

#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT

			MOVF	ChannelNumber,w
			CALL	DeactivateDisconnectRelay

; turn off LEDs while testing corresponding channel
			MOVF	ChannelNumber,w
			CALL	DeactivateRedLED
			MOVF	ChannelNumber,w
			CALL	DeactivateGreenLED
; disconnect all lines from ADC
			CALL	DeactivateConnectRelay
			CALL	Delay10ms
; connect selected line to test
			MOVF	ChannelNumber,w
			CALL	ActivateConnectRelay
			CALL	Delay10ms
			CALL	Delay10ms
; measure line
; $$$

; display result LED
			CALL	ActivateGreenLED

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSS	STATUS,C
			CLRF	ChannelNumber
; delay before next
			MOVLW	D'7'
			MOVWF	NumberOfSeconds
MainCycle01:
			CALL	Delay1s
			DECFSZ	NumberOfSeconds,f
			GOTO	MainCycle01

			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

#INCLUDE	"delay4.asm"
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
ResetAllLEDs:
			CLRF	ChannelNumber
ResetAllLEDs01:
			MOVF	ChannelNumber,w
			CALL	DeactivateRedLED
			MOVF	ChannelNumber,w
			CALL	DeactivateGreenLED

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSS	STATUS,C
			GOTO	ResetAllLEDs01
			RETURN

;--------------------------------------------------------------------
InitRelays:
			CLRF	ChannelNumber
InitRelays01:
			MOVF	ChannelNumber,w
			CALL	DeactivateDisconnectRelay

			INCF	ChannelNumber,f
			MOVF	ChannelNumber,w
			SUBLW	_MaxChannelNumber
			BTFSS	STATUS,C
			GOTO	InitRelays01
			RETURN

;--------------------------------------------------------------------
_NotEnableRelayDecoder	EQU	0x4	; bit 4 of Register U11
DeactivateConnectRelay:
			MOVLW	1<<_NotEnableRelayDecoder
			IORWF	ConnectRelayRamReg,f
			GOTO	UpdateConnectRelayReg
;--------------------------------------------------------------------
; in: W=0x00..0x0F
ActivateConnectRelay:
; check range
			MOVWF	LED_Number
			MOVWF	temp
			MOVLW	_MaxChannelNumber+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	RelayNumberOutOfRangeError
			SUBWF	temp,w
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
; in: W=0x00..0x0F
ActivateDisconnectRelay:
; check range
			MOVWF	LED_Number
			MOVWF	temp
			MOVLW	_MaxChannelNumber+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	RelayNumberOutOfRangeError
			SUBWF	temp,w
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
; in: W=0x00..0x0F
DeactivateDisconnectRelay:
; check range
			MOVWF	LED_Number
			MOVWF	temp
			MOVLW	_MaxChannelNumber+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	RelayNumberOutOfRangeError
			SUBWF	temp,w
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
; in: W=0x00.._MaxChannelNumber - LED number
ActivateGreenLED:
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
		ADDWF	BitMask,f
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
; in: W=0..15 - LED number
DeactivateGreenLED:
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
		ADDWF	BitMask,f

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
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	LED_RamReg0,w
			MOVWF	temp
UpdateReg0a:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg0
			BSF	RAMportB,_CP0
			CALL	UpdatePortB
			BCF	RAMportB,_CP0
			CALL	UpdatePortB
; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateReg0a
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

;--------------------------------------------------------------------
; in: LED_RamReg1
UpdateReg1:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	LED_RamReg1,w
			MOVWF	temp
UpdateReg1a:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg1
			BSF	RAMportB,_CP1
			CALL	UpdatePortB
			BCF	RAMportB,_CP1
			CALL	UpdatePortB

; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateReg1a
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

;--------------------------------------------------------------------
; in: LED_RamReg2
UpdateReg2:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	LED_RamReg2,w
			MOVWF	temp
UpdateReg2a:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg2
			BSF	RAMportB,_CP2
			CALL	UpdatePortB
			BCF	RAMportB,_CP2
			CALL	UpdatePortB

; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateReg2a
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

;--------------------------------------------------------------------
; in: LED_RamReg3
UpdateReg3:
			CALL	ResetStrobe
;
			MOVLW	0x08
			MOVWF	BitMask
			MOVF	LED_RamReg3,w
			MOVWF	temp
UpdateReg3a:
			BCF	Flag,_Success
			BTFSC	temp,7
			BSF	Flag,_Success
; set/reset data
			BTFSS	Flag,_Success
			CALL	ResetDat
			BTFSC	Flag,_Success
			CALL	SetDat
; latch bit for Reg3
			BSF	RAMportB,_CP3
			CALL	UpdatePortB
			BCF	RAMportB,_CP3
			CALL	UpdatePortB

; prepare for next bit
			RLF	temp,f

			DECFSZ	BitMask,f
			GOTO	UpdateReg3a
; latch output data
			CALL	SetStrobe
			CALL	ResetStrobe
			RETURN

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
CriticalError01:
			CALL	ToggleSpeaker
			CALL	Delay1ms
			CALL	ToggleSpeaker
			CALL	Delay1ms
			GOTO	CriticalError01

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
ToggleSpeaker:
			MOVLW	(1<<_Speaker)
			XORLW	RAMportC
			GOTO	UpdatePortC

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
			END
