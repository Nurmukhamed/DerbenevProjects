; Date: 2004-0814
;------- Project 'Nokia ACI protocol data grabber' -------
; Status: somewhat functional

#define CLOCK	D'7372800'
#define	PIC16F88	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F88
#include <p16f88.inc>        ; processor specific variable definitions
		__CONFIG	_CONFIG1,_CP_OFF & _HS_OSC & _WDT_OFF & _MCLR_OFF & _CPD_OFF  & _BODEN_OFF & _PWRTE_ON & _DEBUG_OFF & _LVP_OFF
		__CONFIG	_CONFIG2, _IESO_OFF & _FCMEN_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	StartupLED_Flash
	CALL	MainProcInit
#if 1
Loop00:
		MOVLW	'U'
 		CALL	SendByte
Loop01:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop01

LoopRX1:	
		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX1		; data not ready
		CALL	ReceiveByte
		CALL	SendByte

		GOTO	Loop00
#endif


	GOTO	MainProc
#if 0
	CALL	StartPulse1_Gen
		CALL	DelayByte
; set initial state (low level 'A')
		CALL	SetIO_Low
		CALL	DelayA

		MOVLW	0x2B
		CALL	ACI_SendByte
		MOVLW	0x00
		CALL	ACI_SendByte

		CALL	DelayByte
		CALL	DelayB

		MOVLW	0x27
		CALL	ACI_SendByte
		MOVLW	0xFC
		CALL	ACI_SendByte

		CALL	DelayByte
		CALL	DelayB

		MOVLW	0x23
		CALL	ACI_SendByte
		MOVLW	0x83
		CALL	ACI_SendByte

		CALL	DelayByte
		CALL	DelayByte
		CALL	DelayByte
		CALL	DelayByte
		CALL	DelayB

		CALL	StartPulse2_Gen

	CALL	GreenLED_On
	GOTO $

	GOTO	TestComparators
;	GOTO	TestSerial

;			CALL	ADC_Init
;	CALL	GetBinaryData

	CALL	Delay6000
	CALL	StartPulse1_Gen
#endif
#if 0
_DelayWait	EQU	D'540'		; n*60
		MOVLW	HIGH	_DelayWait
		MOVWF	DelayCounterH
		MOVLW	LOW	_DelayWait
		MOVWF	DelayCounterL
		CALL	DelayProc
#endif
	CALL	GetBinaryData
	CALL	SendBinaryData

	CALL	GreenLED_On
; halt
Loop:
;	CALL	GetBinaryData
;	CALL	SendBinaryData
	GOTO	Loop

;	GOTO	SendData
;	GOTO	TestSerial
;--------------------------------------------------------------------
DelayByte:
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		CALL	DelayA
		CALL	DelayB
		RETURN
;--------------------------------------------------------------------
MainProcInit:
			CALL	EnableComparators
		  	CALL	InitSerialTX
			CALL	InitSerialRX
			RETURN
;--------------------------------------------------------------------
MainProc01_E01:
		MOVLW	0x01
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E02:
		MOVLW	0x02
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E03:
		MOVLW	0x03
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E03a:
		MOVLW	0xF3
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E04:
		MOVLW	0x04
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E05:
		MOVLW	0x05
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E06:
		MOVLW	0x06
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E07:
		MOVLW	0x07
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E08:
		MOVLW	0x08
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E09:
		MOVLW	0x09
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E10:
		MOVLW	0x10
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E11:
		MOVLW	0x11
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E12:
		MOVLW	0x12
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E13:
		MOVLW	0x13
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E14:
		MOVLW	0x14
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E15:
		MOVLW	0x15
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E16:
		MOVLW	0x16
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E17:
		MOVLW	0x17
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E18:
		MOVLW	0x18
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E19:
		MOVLW	0x19
		CALL	RS232_SendByteW
		GOTO	MainProc01
MainProc01_E20:
		MOVLW	0x20
		CALL	RS232_SendByteW
		GOTO	MainProc01
;--------------------------------------------------------------------
MainProc:
; test as simple headset
;		CALL	SetIO_Low
; halt
;		GOTO	$
; initialize ACI bus (???)
		CALL	SetIO_Low
		CALL	DelayB
		CALL	DelayB
		CALL	DelayB
		CALL	DelayB
		CALL	DelayB
		CALL	SetIO_HighZ

MainProc01:
			CALL	RedLED1_Off
			CALL	RedLED2_Off
			CALL	RedLED3_Off

			CALL	GreenLED_On
			CALL	Delay100ms
			CALL	GreenLED_Off

			CLRWDT
			CALL	SetIO_HighZ
			CALL	WaitStart1_Pulse
			BTFSS	STATUS,Z
			GOTO	MainProc01_E01
;	MOVLW	0x56
;	CALL	RS232_SendByteW
; starting pulse detected
; initial delay
			CALL	SetIO_High
			CALL	DelayB
; first bit '1'
			CALL	SendBit1
; second bit '1'
			CALL	SendBit1

			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E02	; pulse not detected

;	MOVF	PulseCounterH,w
;	CALL	RS232_SendByteW
;	MOVF	PulseCounterL,w
;	CALL	RS232_SendByteW

;			CALL	RedLED2_On
			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E03	; detection errors
; check command (0x00)
			MOVLW	0x00
			SUBWF	TempData,w
			BTFSC	STATUS,Z
			GOTO	MainProc01a	; OK

;			MOVLW	0x2A
;			SUBWF	TempData,w
;			BTFSS	STATUS,Z
			GOTO	MainProc01_E03a	; 
#if 0
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB

			CALL	DelayA
			CALL	DelayA
; set initial state (low level 'A')
			CALL	SetIO_Low
			CALL	DelayA

			MOVLW	0x80
			CALL	ACI_SendByte
			MOVLW	0x00
			CALL	ACI_Send1
#endif
			GOTO	MainProc01	; continue
MainProc01a:
; wait after command
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB

			CALL	SendAnswer01

;	MOVLW	0x56
;	CALL	RS232_SendByteW
			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E04	; pulse not detected

;	MOVLW	0x57
;	CALL	RS232_SendByteW
			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E05	; detection errors
; check command from ME (0x10)
			MOVLW	0x10
			SUBWF	TempData,w
			BTFSS	STATUS,Z
			GOTO	MainProc01_E05	;
;	MOVLW	0x58
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW
; wait after command
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB

			CALL	SendAnswer02

			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E06	; pulse not detected

;	MOVLW	0x57
;	CALL	RS232_SendByteW
			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E07	; detection errors
; check ME data (0x2B)
			MOVLW	0x2B
			SUBWF	TempData,w
			BTFSS	STATUS,Z
			GOTO	MainProc01_E07	;
;	MOVLW	0x59
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW
			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E08	; pulse not detected

;	MOVLW	0x57
;	CALL	RS232_SendByteW
			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E09	; detection errors
; check ME data (0x00)
			MOVLW	0x00
			SUBWF	TempData,w
			BTFSS	STATUS,Z
			GOTO	MainProc01_E09	;
;	MOVLW	0x5B
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW

			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E10	; pulse not detected

			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E11	; detection errors
; check ME data (0x27)
;	MOVLW	0x5C
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW
			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E12	; pulse not detected

			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E13	; detection errors
; check ME data (0xFC)
;	MOVLW	0x5D
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW
			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E14	; pulse not detected

			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E15	; detection errors
; check ME data (0x23)
;	MOVLW	0x5E
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW

			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E16	; pulse not detected

			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E17	; detection errors
; check ME data (0x83)
;	MOVLW	0x5F
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW

			CALL	ExpectFirstA_Low
			BTFSS	STATUS,Z
			GOTO	MainProc01_E18	; pulse not detected

			CALL	ReadACI_ByteFromME
			BTFSS	STATUS,Z
			GOTO	MainProc01_E19	; detection errors
; check ME data (0x2A)
;	MOVLW	0x63
;	CALL	RS232_SendByteW

;	MOVF	TempData,w
;	CALL	RS232_SendByteW
; wait
#if 1
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB
			CALL	DelayA
			CALL	DelayB

			CALL	DelayA
			CALL	DelayA
; set initial state (low level 'A')
			CALL	SetIO_Low
			CALL	DelayA

			MOVLW	0x80
			CALL	ACI_SendByte
			MOVLW	0x00
			CALL	ACI_Send1
#endif
; skip last HIGH level (from ME)
			CALL	DelayA
			CALL	DelayB
		CALL	DelayB
		CALL	DelayB
		CALL	DelayB
		CALL	DelayB

#if 0
			CALL	WaitStart2_Pulse
			BTFSS	STATUS,Z
			GOTO	MainProc01_E20
#endif
;	MOVLW	0x60
;	CALL	RS232_SendByteW
;	MOVF	PulseCounterH,w
;	CALL	RS232_SendByteW
;	MOVF	PulseCounterL,w
;	CALL	RS232_SendByteW

#if 0
			CALL	RedLED3_On
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	Delay1s
			CALL	RedLED3_Off
#endif
			GOTO	MainProc01

;--------------------------------------------------------------------
; sends 0xC0,0xC0,0xA1,0x90,0x1- to ACI bus
SendAnswer01:
; set initial state (low level 'A')
			CALL	SetIO_Low
			CALL	DelayA

			MOVLW	0xC0
			CALL	ACI_SendByte
			MOVLW	0xC0
			CALL	ACI_SendByte
			MOVLW	0xA1
			CALL	ACI_SendByte
			MOVLW	0x90
			CALL	ACI_SendByte
			MOVLW	0x10
			CALL	ACI_Send4
			RETURN

;--------------------------------------------------------------------
; sends data to ACI bus
SendAnswer02:
; set initial state (low level 'A')
			CALL	SetIO_Low
			CALL	DelayA

			MOVLW	0xB8
			CALL	ACI_SendByte
			MOVLW	0xC0
			CALL	ACI_SendByte
			MOVLW	0x20
			CALL	ACI_SendByte
			MOVLW	0x10
			CALL	ACI_SendByte
			MOVLW	0x00
			CALL	ACI_Send4
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK, otherwise error
; out: TempData
ReadACI_ByteFromME:
			MOVLW	0x80
			MOVWF	BinaryDataMask
			CLRF	TempData
ReadACI_ByteFromME_Nxt:
; read current pulse level (first part)
			CALL	ExpectAorB_NotLow
			BTFSS	STATUS,Z
			GOTO	ReadACI_ByteFromME_Err1
; remember current level
			BCF	Flag,_KeepB
			BTFSC	Flag,_B
			BSF	Flag,_KeepB
; read current pulse level (second part)
			CALL	ExpectAorB_Low
			BTFSS	STATUS,Z
			GOTO	ReadACI_ByteFromME_Err2
; verify if current bit is '1' (BA), or '0' (AB)
			MOVF	Flag,w
			ANDLW	(1<<_B)|(1<<_KeepB)
	MOVWF	ADC_Result
			MOVWF	temp
			MOVLW	(1<<_B)
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ReadACI_ByteFromME_Zero
			MOVLW	(1<<_KeepB)
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ReadACI_ByteFromME_One
; current bit is neither zero nor one
	MOVF	ADC_Result,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterH,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterL,w
	CALL	RS232_SendByteW
	MOVLW	0x03
	GOTO	CriticalError
			GOTO	ReadACI_ByteFromME_Err
ReadACI_ByteFromME_One:
			MOVF	BinaryDataMask,w
			IORWF	TempData,f
ReadACI_ByteFromME_Zero:
			BCF	STATUS,C
			RRF	BinaryDataMask,f
			BTFSS	STATUS,C
			GOTO	ReadACI_ByteFromME_Nxt
; finished
ReadACI_ByteFromME_Ok:
			BSF	STATUS,Z
			RETLW	0x00
ReadACI_ByteFromME_Err1:
		MOVLW	0x01
		GOTO	CriticalError
ReadACI_ByteFromME_Err2:
		MOVLW	0x02
		GOTO	CriticalError
ReadACI_ByteFromME_Err:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x5A
			CALL	RS232_SendByteW
; send error code
			MOVF	ErrorCode,w
			CALL	RS232_SendByteW
CriticalError01:
			CLRWDT
			GOTO	CriticalError01
;--------------------------------------------------------------------
SendBit1:
			CALL	SetIO_High
			CALL	DelayB
			CALL	SetIO_Low
			CALL	DelayA
			CALL	SetIO_HighZ
			RETURN
;--------------------------------------------------------------------
SendBit0:
			CALL	SetIO_High
			CALL	DelayA
			CALL	SetIO_Low
			CALL	DelayB
			CALL	SetIO_HighZ
			RETURN
;--------------------------------------------------------------------
; Sends 1 bit on ACI bus (bit 7)
; in: W
ACI_Send1:
			MOVWF	ACI_SendData
			MOVLW	D'1'
			MOVWF	ACI_BitCounter
			GOTO	ACI_SendByte01
;--------------------------------------------------------------------
; Sends 4 bits on ACI bus (from 7 to 4)
; in: W
ACI_Send4:
			MOVWF	ACI_SendData
			MOVLW	D'4'
			MOVWF	ACI_BitCounter
			GOTO	ACI_SendByte01
;--------------------------------------------------------------------
; Sends byte on ACI bus (from 7 to 1)
; in: W
ACI_SendByte:
			MOVWF	ACI_SendData
			MOVLW	D'8'
			MOVWF	ACI_BitCounter
ACI_SendByte01:
			BTFSS	ACI_SendData,7
			CALL	SendBit0
			BTFSC	ACI_SendData,7
			CALL	SendBit1
			BCF	STATUS,C
; prepare next bit
			RLF	ACI_SendData,f

			DECFSZ	ACI_BitCounter,f
			GOTO	ACI_SendByte01
			RETURN

;--------------------------------------------------------------------
; about 221cmd
DelayA:
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		MOVLW	D'50'
		MOVWF	DelayProcCounter
DelayA_01:
		NOP
		DECFSZ	DelayProcCounter,f
		GOTO	DelayA_01		; *4
		NOP
		RETURN

;--------------------------------------------------------------------
DelayB:
Delay600mks:
#if CLOCK==D'7372800'
; OK
; about 1106cmd - (10*22+5)*5=1125 here
#else
	ERROR	"Unsupported clock"
#endif
			MOVLW	D'5'
			MOVWF	DelayValueH
Delay600mks01:
			MOVLW	D'22'
			MOVWF	DelayValueL
Delay600mks02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay600mks02
			NOP
			
			DECFSZ	DelayValueH,f
			GOTO	Delay600mks01

			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK
; out: Flag,_B=1 if length is B, Flag,_B=0 if length is A
ExpectAorB_Low:
		CALL	GreenLED_Off
; wait for LOW level
ExpectAorB_Low01:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSS	STATUS,Z
			GOTO	ExpectAorB_Low01
; count pulse duration (LOW part)
ExpectAorB_Low02i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
ExpectAorB_Low02:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSC	STATUS,Z
			GOTO	ExpectAorB_Low02c
; not LOW level
; verify duration validity
			BCF	Flag,_B
			CALL	VerifyPulseDurationA
			BTFSC	STATUS,Z
			GOTO	ExpectAorB_Low02e	; verified OK
			BSF	Flag,_B
			CALL	VerifyPulseDurationB
			BTFSC	STATUS,Z
			GOTO	ExpectAorB_Low02e	; verified OK
#if 0
	MOVLW	0x56
	CALL	RS232_SendByteW
	MOVF	PulseCounterH,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterL,w
	CALL	RS232_SendByteW
	goto	$
#endif
			GOTO	ExpectAorB_LowErr		; not verified $$$
ExpectAorB_Low02c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	GreenLED_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
;;			NOP
;			CALL	DelayN14
			GOTO	ExpectAorB_Low02	; loop
ExpectAorB_Low02e:
		CALL	GreenLED_Off
; verified OK
			BSF	STATUS,Z
			RETLW	0x00
ExpectAorB_LowErr:
			BCF	Flag,_B
			BCF	STATUS,Z
			RETLW	0xFF
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK
; out: Flag,_B=1 if length is B, Flag,_B=0 if length is A
ExpectAorB_NotLow:
		CALL	GreenLED_Off
; wait for not_LOW level
ExpectAorB_NotLow01:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSC	STATUS,Z
			GOTO	ExpectAorB_NotLow01
; count pulse duration (HIGH or MEDIUM part)
ExpectAorB_NotLow02i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
ExpectAorB_NotLow02:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSS	STATUS,Z
			GOTO	ExpectAorB_NotLow02c
; LOW level
; verify duration validity
			BCF	Flag,_B
			CALL	VerifyPulseDurationA
			BTFSC	STATUS,Z
			GOTO	ExpectAorB_NotLow02e	; verified OK
			BSF	Flag,_B
			CALL	VerifyPulseDurationB
			BTFSC	STATUS,Z
			GOTO	ExpectAorB_NotLow02e	; verified OK
#if 1
	MOVLW	0x56
	CALL	RS232_SendByteW
	MOVF	PulseCounterH,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterL,w
	CALL	RS232_SendByteW
;	goto	$
#endif
		MOVLW	0x01
		GOTO	CriticalError
			GOTO	ExpectAorB_NotLowErr		; not verified $$$
ExpectAorB_NotLow02c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	GreenLED_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
;;			NOP
;			CALL	DelayN14
			GOTO	ExpectAorB_NotLow02	; loop
ExpectAorB_NotLow02e:
		CALL	GreenLED_Off
; verified OK
			BSF	STATUS,Z
			RETLW	0x00
ExpectAorB_NotLowErr:
			BCF	Flag,_B
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if verified OK
ExpectFirstA_Low:
			CALL	RedLED3_Off
;		CALL	GreenLED_Off
; wait for LOW level
ExpectFirstA_Low01:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSS	STATUS,Z
			GOTO	ExpectFirstA_Low01
; count pulse duration (LOW part)
ExpectFirstA_Low02i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
ExpectFirstA_Low02:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSC	STATUS,Z
			GOTO	ExpectFirstA_Low02c
; not LOW level
; verify duration validity
			CALL	VerifyPulseDurationFirstA
			BTFSS	STATUS,Z
			GOTO	ExpectFirstA_LowErr		; not verified $$$
			GOTO	ExpectFirstA_Low02e
ExpectFirstA_Low02c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	RedLED3_On
;		CALL	GreenLED_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
;;			NOP
;			CALL	DelayN14
			GOTO	ExpectFirstA_Low02	; loop
ExpectFirstA_Low02e:
		CALL	RedLED3_Off
;		CALL	GreenLED_Off
; verified OK
			BSF	STATUS,Z
			RETLW	0x00
ExpectFirstA_LowErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if verified OK
ExpectA_Low:
			CALL	RedLED3_Off
;		CALL	GreenLED_Off
; wait for LOW level
ExpectA_Low01:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSS	STATUS,Z
			GOTO	ExpectA_Low01
; count pulse duration (LOW part)
ExpectA_Low02i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
ExpectA_Low02:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSC	STATUS,Z
			GOTO	ExpectA_Low02c
; not LOW level
; verify duration validity
			CALL	VerifyPulseDurationA
			BTFSS	STATUS,Z
			GOTO	ExpectA_LowErr		; not verified $$$
			GOTO	ExpectA_Low02e
ExpectA_Low02c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	RedLED3_On
;		CALL	GreenLED_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
;;			NOP
;			CALL	DelayN14
			GOTO	ExpectA_Low02	; loop
ExpectA_Low02e:
		CALL	RedLED3_Off
;		CALL	GreenLED_Off
; verified OK
			BSF	STATUS,Z
			RETLW	0x00
ExpectA_LowErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if OK
WaitStart1_Pulse:
		CALL	GreenLED_Off
; wait for HIGH level
			CALL	SetTimeoutCounter
WaitStart1_Pulse01w:
			CALL	DecTimeoutCounter
			BTFSC	STATUS,Z
			GOTO	WaitStart2_PulseExitErr
WaitStart1_Pulse01:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x03	; HIGH
			BTFSS	STATUS,Z
			GOTO	WaitStart1_Pulse01
; count start pulse duration (HIGH part)
WaitStart1_Pulse02i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
WaitStart1_Pulse02:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x03	; HIGH
			BTFSC	STATUS,Z
			GOTO	WaitStart1_Pulse02c
; not HIGH level
; verify duration validity
			CALL	VerifyStartPulseDuration1
			BTFSS	STATUS,Z
			GOTO	WaitStart1_PulseExitErr		; not verified
			GOTO	WaitStart1_Pulse02e
WaitStart1_Pulse02c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	GreenLED_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
			NOP
;			CALL	DelayN14
			GOTO	WaitStart1_Pulse02	; loop
WaitStart1_Pulse02e:
		CALL	GreenLED_Off
		CALL	RedLED1_Off
; verified OK
; count start pulse duration (LOW part)
WaitStart1_Pulse03i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
WaitStart1_Pulse03:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSC	STATUS,Z
			GOTO	WaitStart1_Pulse03c
; not LOW level
; verify duration validity
			CALL	VerifyStartPulseDuration2
			BTFSS	STATUS,Z
			GOTO	WaitStart1_PulseExitErr		; not verified
; verified OK

			GOTO	WaitStart1_PulseExitOk
WaitStart1_Pulse03c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	RedLED1_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
			NOP
;			CALL	DelayN14
			GOTO	WaitStart1_Pulse03
WaitStart1_PulseExitOk:
		CALL	RedLED1_Off
			BSF	STATUS,Z
			RETLW	0x00
WaitStart1_PulseExitErr:
		CALL	RedLED1_Off
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
SetTimeoutCounter:
			MOVLW	0x01
			MOVWF	TimeoutCounterG
			CLRF	TimeoutCounterH
			CLRF	TimeoutCounterL
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if zero
DecTimeoutCounter:
			MOVF	TimeoutCounterG,w
			IORWF	TimeoutCounterH,w
			IORWF	TimeoutCounterL,w
			BTFSC	STATUS,Z
			RETLW	0x00		; finished
; dec
			DECF	TimeoutCounterL,f
			DECF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	DecTimeoutCounterRet
			DECF	TimeoutCounterH,f
			DECF	TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	DecTimeoutCounterRet
			DECF	TimeoutCounterG,f
			DECF	TimeoutCounterG,w
;			BTFSS	STATUS,Z
;			GOTO	DecTimeoutCounterRet
DecTimeoutCounterRet:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if OK
WaitStart2_Pulse:
		CALL	GreenLED_Off
			CALL	SetTimeoutCounter
; wait for HIGH level
WaitStart2_Pulse01w:
			CALL	DecTimeoutCounter
			BTFSC	STATUS,Z
			GOTO	WaitStart2_PulseExitErr
WaitStart2_Pulse01:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x03	; HIGH
			BTFSS	STATUS,Z
			GOTO	WaitStart2_Pulse01w
; count start pulse duration (HIGH part)
WaitStart2_Pulse02i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
WaitStart2_Pulse02:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x03	; HIGH
			BTFSC	STATUS,Z
			GOTO	WaitStart2_Pulse02c
; not HIGH level
#if 1
	MOVLW	0x61
	CALL	RS232_SendByteW
	MOVF	PulseCounterH,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterL,w
	CALL	RS232_SendByteW
#endif
; verify duration validity
			CALL	VerifyStartPulseDuration3
			BTFSS	STATUS,Z
			GOTO	WaitStart2_PulseExitErr		; not verified
			GOTO	WaitStart2_Pulse02e
WaitStart2_Pulse02c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	GreenLED_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
			NOP
;			CALL	DelayN14
			GOTO	WaitStart2_Pulse02	; loop
WaitStart2_Pulse02e:
		CALL	GreenLED_Off
		CALL	RedLED1_Off
; verified OK
; count start pulse duration (LOW part)
WaitStart2_Pulse03i:
; init
			CLRF	PulseCounterH
			CLRF	PulseCounterL
WaitStart2_Pulse03:
			CLRWDT
			CALL	ReadComparatorData	; 13
			MOVWF	temp			; 1
			SUBLW	0x00	; LOW
			BTFSC	STATUS,Z
			GOTO	WaitStart2_Pulse03c
; not LOW level
; verify duration validity
			CALL	VerifyStartPulseDuration4
			BTFSS	STATUS,Z
			GOTO	WaitStart2_PulseExitErr		; not verified
; verified OK
#if 1
	MOVLW	0x62
	CALL	RS232_SendByteW
	MOVF	PulseCounterH,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterL,w
	CALL	RS232_SendByteW
#endif

			GOTO	WaitStart2_PulseExitOk
WaitStart2_Pulse03c:
			INCF	PulseCounterL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterH,f
		CALL	RedLED1_On
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
			NOP
;			CALL	DelayN14
			GOTO	WaitStart2_Pulse03
WaitStart2_PulseExitOk:
		CALL	RedLED1_Off
			BSF	STATUS,Z
			RETLW	0x00
WaitStart2_PulseExitErr:
#if 1
	MOVLW	0x63
	CALL	RS232_SendByteW
	MOVF	PulseCounterH,w
	CALL	RS232_SendByteW
	MOVF	PulseCounterL,w
	CALL	RS232_SendByteW
#endif
		CALL	RedLED1_Off
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyPulseDurationFirstA:
_PulseMinFirstA		EQU	D'1'
_PulseMaxFirstA		EQU	D'9'+1
			MOVLW	HIGH	_PulseMinFirstA
			MOVWF	DataH
			MOVLW	LOW	_PulseMinFirstA
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<min

			MOVLW	HIGH	_PulseMaxFirstA
			MOVWF	DataH
			MOVLW	LOW	_PulseMaxFirstA
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_max
			GOTO	VerifyStartPulseDurationOK
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyPulseDurationA:
_PulseMinA		EQU	D'1'
_PulseMaxA		EQU	D'9'+1
			MOVLW	HIGH	_PulseMinA
			MOVWF	DataH
			MOVLW	LOW	_PulseMinA
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<min

			MOVLW	HIGH	_PulseMaxA
			MOVWF	DataH
			MOVLW	LOW	_PulseMaxA
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_max
			GOTO	VerifyStartPulseDurationOK
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyPulseDurationB:
_PulseMinB		EQU	D'20'
_PulseMaxB		EQU	D'35'+1
			MOVLW	HIGH	_PulseMinB
			MOVWF	DataH
			MOVLW	LOW	_PulseMinB
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<min

			MOVLW	HIGH	_PulseMaxB
			MOVWF	DataH
			MOVLW	LOW	_PulseMaxB
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_max
			GOTO	VerifyStartPulseDurationOK
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyStartPulseDuration1:
; for about 24ms - 1164 loops
_StartPulseMin1		EQU	D'1164'*D'50'/D'100'
_StartPulseMax1		EQU	D'1164'*D'150'/D'100'
			MOVLW	HIGH	_StartPulseMin1
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMin1
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<_StartPulseMin

			MOVLW	HIGH	_StartPulseMax1
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMax1
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_StartPulseMax
			GOTO	VerifyStartPulseDurationOK
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyStartPulseDuration2:
; for about 4ms - 194 loops
_StartPulseMin2		EQU	D'194'*D'50'/D'100'
_StartPulseMax2		EQU	D'194'*D'150'/D'100'
			MOVLW	HIGH	_StartPulseMin2
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMin2
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<_StartPulseMin

			MOVLW	HIGH	_StartPulseMax2
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMax2
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_StartPulseMax
			GOTO	VerifyStartPulseDurationOK
; Start pulse verified
VerifyStartPulseDurationOK:
			BSF	STATUS,Z
			RETLW	0x00
; not verified
VerifyStartPulseDurationN:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyStartPulseDuration3:
; about 170 loops
_StartPulseMin3		EQU	D'170'*D'50'/D'100'
_StartPulseMax3		EQU	D'170'*D'150'/D'100'
			MOVLW	HIGH	_StartPulseMin3
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMin3
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<_StartPulseMin

			MOVLW	HIGH	_StartPulseMax3
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMax3
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_StartPulseMax
			GOTO	VerifyStartPulseDurationOK
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
VerifyStartPulseDuration4:
; about 182 loops
_StartPulseMin4		EQU	D'182'*D'50'/D'100'
_StartPulseMax4		EQU	D'182'*D'150'/D'100'
			MOVLW	HIGH	_StartPulseMin4
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMin4
			MOVWF	DataL
			CALL	Compare16
			BTFSS	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter<_StartPulseMin

			MOVLW	HIGH	_StartPulseMax4
			MOVWF	DataH
			MOVLW	LOW	_StartPulseMax4
			MOVWF	DataL
			CALL	Compare16
			BTFSC	STATUS,Z
			GOTO	VerifyStartPulseDurationN	; PulseCounter>=_StartPulseMax
			GOTO	VerifyStartPulseDurationOK
;--------------------------------------------------------------------
; in: PulseCounterH, PulseCounterL
; in: DataH, DataL
Compare16:
; Compare higher bytes
			MOVF	DataH,W		;
			SUBWF	PulseCounterH,w
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	DataL,W		;
			SUBWF	PulseCounterL,w
Cmpr_notz:
			BTFSS	STATUS,C
			GOTO	TE_Exit
; PulseCounter>Data
			BSF	STATUS,Z
			RETLW	0x00
TE_Exit:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
TestComparators:
			CALL	EnableComparators
TestComparators01:
			CLRWDT
			CALL	ReadCmpData
			GOTO	TestComparators01
;--------------------------------------------------------------------
EnableComparators:
; initialize PORTA for input to enable comparator bits
			CLRF	PORTA
			BSF	STATUS,RP0
			MOVLW	(1<<_PA0)|(1<<_PA1)|(1<<_PA2)|(1<<_PA3)
			IORWF	PORTA,f	; TRISA
			BCF	STATUS,RP0
; enable input on data line
			CALL	SetIO_HighZ
; initialize ports to enable two comparators
			BSF	STATUS,RP0	; page 1
			BSF	CMCON,CM2
			BCF	CMCON,CM1
			BCF	CMCON,CM0
			BSF	CMCON,C1INV
			BSF	CMCON,C2INV
			BCF	STATUS,RP0	; page 0
			RETURN
;--------------------------------------------------------------------
; out: W
; 00=LOW, 01=MED, 10=ERR, 11=HIGH
; Timing: 13
ReadComparatorData:
; read comparator outputs
			BSF	STATUS,RP0	; page 1
			MOVF	CMCON,W
			BCF	STATUS,RP0	; page 0
			MOVWF	temp
			SWAPF	temp,f
			RRF	temp,f
			RRF	temp,f
			MOVLW	0x03
			ANDWF	temp,w
			RETURN
;--------------------------------------------------------------------
ReadCmpData:
			CALL	ReadComparatorData
			MOVWF	Offset
; 00=LOW, 01=MED, 10=ERR, 11=HIGH
			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
			GOTO	LevelLow		; 0
			GOTO	LevelMedium		; 1
			GOTO	LevelError		; 2
			GOTO	LevelHigh		; 3
		
;--------------------------------------------------------------------
LevelLow:
			CALL	RedLED3_On
			CALL	RedLED2_Off
			CALL	RedLED1_Off
			RETURN
;--------------------------------------------------------------------
LevelError:
LevelMedium:
			CALL	RedLED3_Off
			CALL	RedLED2_On
			CALL	RedLED1_Off
			RETURN
;--------------------------------------------------------------------
LevelHigh:
			CALL	RedLED3_Off
			CALL	RedLED2_Off
			CALL	RedLED1_On
			RETURN

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	GreenLED_Off
			CALL	RedLED1_Off
			CALL	RedLED2_Off
			CALL	RedLED3_Off
			CALL	Delay100ms
			CALL	GreenLED_On
			CALL	RedLED1_On
			CALL	RedLED2_On
			CALL	RedLED3_On
			CALL	Delay100ms
			CALL	GreenLED_Off
			CALL	Delay100ms
			CALL	RedLED1_Off
			CALL	Delay100ms
			CALL	RedLED2_Off
			CALL	Delay100ms
			CALL	RedLED3_Off
			CALL	Delay100ms
			RETURN
;--------------------------------------------------------------------
SetIO_HighZ:
			BSF	STATUS,RP0
			BSF	TRISB &0x7F,_IO	; TRISB
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
; Timing: 10
SetIO_Low:
			BCF	RAMportB,_IO
			MOVF	RAMportB,w
			MOVWF	PORTB
; reprogram to out
			BSF	STATUS,RP0
			BCF	TRISB &0x7F,_IO	; TRISB
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
SetIO_High:
			BSF	RAMportB,_IO
			MOVF	RAMportB,w
			MOVWF	PORTB
; reprogram to out
			BSF	STATUS,RP0
			BCF	TRISB &0x7F,_IO	; TRISB
			BCF	STATUS,RP0
			RETURN

;--------------------------------------------------------------------
StartPulseTest:

StartPulseTestLoop:
		CALL	GreenLED_On
		CALL	StartPulse1_Gen
		CALL	GreenLED_Off
		CALL	Delay6000
			GOTO	StartPulseTestLoop
;--------------------------------------------------------------------
StartPulse1_Gen:
		CALL	SetIO_HighZ
		CALL	Delay808
		CALL	SetIO_High
		CALL	Delay194
		CALL	SetIO_Low
		CALL	Delay32
		CALL	SetIO_High
		CALL	SetIO_HighZ
			RETURN

;--------------------------------------------------------------------
StartPulse2_Gen:
		CALL	SetIO_High
		CALL	Delay26
		CALL	SetIO_Low
		CALL	Delay32
		CALL	SetIO_High
		CALL	SetIO_HighZ
			RETURN

;--------------------------------------------------------------------
_Delay6000	EQU	D'6000'
Delay6000:
		MOVLW	HIGH	_Delay6000
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay6000
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay808	EQU	D'808'
Delay808:
		MOVLW	HIGH	_Delay808
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay808
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay194	EQU	D'194'
Delay194:
		MOVLW	HIGH	_Delay194
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay194
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay34	EQU	D'34'
Delay34:
		MOVLW	HIGH	_Delay34
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay34
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay32	EQU	D'32'
Delay32:
		MOVLW	HIGH	_Delay32
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay32
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay26	EQU	D'26'
Delay26:
		MOVLW	HIGH	_Delay26
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay26
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
DelayProc:
		CALL	Delay120us
		DECF	DelayCounterL,f
		INCF	DelayCounterL,w
		BTFSS	STATUS,Z
		GOTO	DelayProc01
		DECF	DelayCounterH,f
		INCF	DelayCounterH,w
		BTFSS	STATUS,Z
DelayProc01:	GOTO	DelayProc
;		GOTO	DelayProcRet
DelayProcRet:
		RETURN		

;--------------------------------------------------------------------
; appx 221 cmd
Delay120us:
;		NOP
;		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		MOVLW	D'50'
		MOVWF	DelayProcCounter
Delay120us01:
		NOP
		DECFSZ	DelayProcCounter,f
		GOTO	Delay120us01		; *4
		NOP
		RETURN
;--------------------------------------------------------------------
GetBinaryData:
		CALL	SetIO_HighZ

		MOVLW	_RX_BufferLength
		MOVWF	BinaryDataCounter
		MOVLW	RX_Buffer
		MOVWF	FSR
GetBinaryData01:
		MOVLW	0x80
		MOVWF	BinaryDataMask
		CLRF	INDF
GetBinaryData02:
		CLRWDT
		CALL	DelayN15	;N15
		MOVF	BinaryDataMask,w
		CALL	ReadDataPort	; 7
		BTFSS	STATUS,Z
		IORWF	INDF,f
		BCF	STATUS,C
		RRF	BinaryDataMask,f
		BTFSS	STATUS,C
		GOTO	GetBinaryData02c
; continue with tne next address
		NOP
		INCF	FSR,f
		DECFSZ	BinaryDataCounter,f
		GOTO	GetBinaryData01
; done
		RETURN
GetBinaryData02c:
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	GetBinaryData02

;--------------------------------------------------------------------
SendBinaryData:
		  	CALL	InitSerialTX
			CALL	InitSerialRX

		MOVLW	_RX_BufferLength
		MOVWF	BinaryDataCounter
		MOVLW	RX_Buffer
		MOVWF	FSR

SendBinaryData01:
	CALL	GreenLED_On
		MOVF	INDF,w
 		CALL	SendByte
;  check if sending still in progress
SendBinaryData02:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	SendBinaryData02
	CALL	GreenLED_Off

		INCF	FSR,f
		DECFSZ	BinaryDataCounter,f
		GOTO	SendBinaryData01
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if 0x0
; Timing: 7
ReadDataPort:
		BCF	STATUS,Z
		BTFSC	PORTB,_NotDataIn
		BSF	STATUS,Z
		RETURN
;--------------------------------------------------------------------
DelayN33:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			NOP
DelayN15:
			NOP
DelayN14:
			NOP

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			RETURN
;--------------------------------------------------------------------
SendData:
		  	CALL	InitSerialTX
			CALL	InitSerialRX

			CALL	SelectAN0
SendData00:
			BCF	Flag,_GotResult

			MOVLW	D'6'
			MOVWF	LoopCounter
SendData01:
			CALL	StartADC
SendData02:
			CALL	CheckADC	; 7
			BTFSS	STATUS,Z
			GOTO	SendData03	; wait
			BSF	Flag,_GotResult
			CALL	ReadADC_Data	;14
			GOTO	SendData03a
SendData03:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
SendData03a:
			DECF	LoopCounter,f
			BTFSS	STATUS,Z
			GOTO	SendData02	; *30cmd
; check if we have valid result
			MOVLW	0x55
			BTFSS	Flag,_GotResult
			MOVWF	ADC_Result
; send result to PC
;  check if sending still in progress from previous loop
	CALL	GreenLED_On
S_Loop01:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	S_Loop01
	CALL	GreenLED_Off

		MOVF	ADC_Result,w
 		CALL	SendByte
			GOTO	SendData00

			RETURN

;--------------------------------------------------------------------
TestSerial:
;Sample:
	  	CALL	InitSerialTX
		CALL	InitSerialRX
TestSerial01:
#if 0
		MOVLW	0x55
 		CALL	SendByte
	CALL	GreenLED_On
Loop01:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop01
	CALL	GreenLED_Off
		CALL	Delay
		GOTO	TestSerial01
#endif

#if 1
LoopRX:
		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX		; data not ready
		CALL	ReceiveByte
#endif
 		CALL	SendByte
		CALL	RedLED3_On
Loop02:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop02
		CALL	RedLED3_Off

		GOTO	TestSerial01

;--------------------------------------------------------------------
RS232_SendByteW:
	 		CALL	SendByte
RS232_SendByteW_01:
			CALL	CheckTX_Status
			BTFSS	STATUS,Z
			GOTO	RS232_SendByteW_01
			RETURN
;--------------------------------------------------------------------
Delay:
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay00:
			MOVLW	D'23'
			MOVWF	DelayValueL
Delay01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay01

			DECFSZ	DelayValueH,f
			GOTO	Delay00
			RETURN
;--------------------------------------------------------------------
ADC_Init:
			BSF	STATUS,RP0	; bank 1
; set Vref to AVdd and AVss, result is right-justified
			MOVLW	(1<<ADFM)|(ADCS2)
			MOVWF	ADCON1 &0x7F

; set all AN bits to analog inputs except AN6(RB7)and AN5(RB6)
			MOVLW	0x1F
			MOVWF	ANSEL; &0x7F

			BCF	STATUS,RP0	; bank 0
#if CLOCK>D'10000000'
	ERROR	"Clock frequency is too high"
#endif
; select ADC clock (OSC/16)
			BCF	ADCON0,ADCS1
			BSF	ADCON0,ADCS0
; enable ADC converter (turn it on)
			BSF	ADCON0,ADON
			RETURN
;--------------------------------------------------------------------
SelectAN0:
			BCF	ADCON0,CHS2
			BCF	ADCON0,CHS1
			BCF	ADCON0,CHS0
			RETURN
;--------------------------------------------------------------------
; timing: 5
StartADC:
			BSF	ADCON0,GO
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ADC conversion finished
; timing: 7
CheckADC:
			BCF	STATUS,Z
			BTFSS	ADCON0,NOT_DONE
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; get only highest 8-bits
; out: ADC_Result
; timing: 14
ReadADC_Data:
			RRF	ADRESH,w
			BSF	STATUS,RP0
			RRF	ADRESL &0x7F,W
			BCF	STATUS,RP0
			MOVWF	ADC_Result

			BCF	STATUS,C
			BTFSC	ADRESH,1	; bit 1
			BSF	STATUS,C
			RRF	ADC_Result,f
			MOVF	ADC_Result,w
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
; timing: 7
GreenLED_On:
			BSF	RAMportB,_GreenLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
GreenLED_Off:
			BCF	RAMportB,_GreenLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED1_On:
			BSF	RAMportB,_RedLED1
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED1_Off:
			BCF	RAMportB,_RedLED1
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED2_On:
			BSF	RAMportB,_RedLED2
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED2_Off:
			BCF	RAMportB,_RedLED2
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED3_On:
			BSF	RAMportB,_RedLED3
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED3_Off:
			BCF	RAMportB,_RedLED3
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
#if CLOCK==D'7372800'
; 18432 commands
#else
	ERROR	"Unsupported clock"
#endif
; 92*(20*10+5)=18446 here
Delay10ms:
			MOVLW	D'92'
			MOVWF	DelayValueH
Delay10ms01:
			MOVLW	D'20'
			MOVWF	DelayValueL
Delay10ms02:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay10ms02	; *10
			NOP
			
			DECFSZ	DelayValueH,f
			GOTO	Delay10ms01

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
			GOTO	Delay10ms

;--------------------------------------------------------------------
Delay1s:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms

			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			GOTO	Delay100ms
;--------------------------------------------------------------------
#include	"ser_hw88.asm"

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; disable TMR1
			BCF	T1CON,TMR1ON
			BCF	T1CON,T1RUN
; internal Timer1 clock selection
			BCF	T1CON,TMR1CS

			CLRF	PORTA
			CLRF	PORTB

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; 
			BCF	OSCCON & 0x7F,SCS1
			BCF	OSCCON & 0x7F,SCS0
#if 0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<ADFM)|(1<<ADCS2)
			MOVWF	ADCON1 &0x7F
#endif

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
