; Date: 30-Oct-2001 Rev. A
; <EAR3270 Project>
;--------- Project 'EAR 3270' ---------
; Status: initial

; Schematics: 2001-1015

#define CLOCK	D'455000'
#define DEBUG	1

; 1 command=

; PIC16F84 (test version) of PIC16C622A
#define PIC16F84	1

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"

			ORG	0000h
			GOTO	PowerUp		; 0000
PowerUp:
; initialize ports and variables
#if PIC16F84
 			CLRF	RAMportB
			CLRF	PORTB
			CLRF	PORTA
#else
#endif
; Set Bank 1 (80h -ffh)
#if PIC16F84
			BSF	STATUS,RP0
			MOVLW	_Init_A1
			MOVWF	PORTA		; Set data direction for Port_A
			MOVLW	_Init_B
			MOVWF	PORTB		; Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0
			CLRF	RAMportB
#else
#endif

			MOVLW	0x00		; disable all interrupts
			MOVWF	INTCON
; initialize variables

; startup delay
			MOVLW	0xFF
			MOVWF	temp
StartupDelay:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	temp,f
			GOTO	StartupDelay

;--------------------------------------------------------------------
; connect powar to EEPROM
	MOVLW	(1<<_P_UP)|(1<<_UP)
	IORWF	RAMportB,f
	CALL	UpdatePortB

	CALL	Delay100ms
	CALL	Delay100ms
	CALL	Delay100ms
	CALL	Delay100ms
	CALL	Delay100ms

	MOVLW	0x01
	MOVWF	EE_AddressL
	MOVLW	'K'
	MOVWF	EE_DataL
	CALL	WriteByteToEE

	MOVLW	((1<<_P_UP)|(1<<_UP))^0xFF
	ANDWF	RAMportB,f
	CALL	UpdatePortB
aaa:
	CLRWDT
	goto	aaa

	MOVLW	0x00
	MOVWF	EE_AddressL
	CALL	ReadByteFromEE
	MOVF	EE_DataL,w
	SUBLW	'D'
	BTFSS	STATUS,Z
	GOTO	CriticalError
	goto	CriticalError1

; in: EE_AddressL
;     EE_DataL
	MOVLW	'D'
	MOVWF	EE_DataL
	MOVLW	0x00
	MOVWF	EE_AddressL
	CALL	WriteByteToEE
	MOVLW	'e'
	MOVWF	EE_DataL
	MOVLW	0x01
	MOVWF	EE_AddressL
	CALL	WriteByteToEE
	MOVLW	'n'
	MOVWF	EE_DataL
	MOVLW	0x02
	MOVWF	EE_AddressL
	CALL	WriteByteToEE
	MOVLW	'i'
	MOVWF	EE_DataL
	MOVLW	0x03
	MOVWF	EE_AddressL
	CALL	WriteByteToEE
	MOVLW	's'
	MOVWF	EE_DataL
	MOVLW	0x04
	MOVWF	EE_AddressL
	CALL	WriteByteToEE
aa:
	CLRWDT
	GOTO	aa
MainLoop:
			CLRWDT
;			SLEEP
			CALL	ParallelPhoneCheck
			GOTO	MainLoop

;--------------------------------------------------------------------
Delay100ms:
			MOVLW	D'100'
			MOVWF	DelayVal01
Delay100ms01:
			CALL	Delay1ms
			DECFSZ	DelayVal01,f
			GOTO	Delay100ms01
			RETURN
;--------------------------------------------------------------------
#if CLOCK==D'455000'
; 114 cycles @ 455 KHz
; 21*5+9
#else
	ERROR	"Needs to be updated"
#endif
Delay1ms:
			MOVLW	D'21'
			MOVWF	DelayVal00
Delay1ms01:
			GOTO	$+1
			DECFSZ	DelayVal00,f
			GOTO	Delay1ms01	; *5
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
ParallelPhoneCheck:
			BCF	RAMportB,_UP
			BCF	RAMportB,_SND
			BCF	RAMportB,_MIC
		MOVLW	(1<<_T_UP)
		XORWF	RAMportB,f
			CALL	UpdatePortB
;		RETURN

			CALL	Delay01
		BCF	Flag,0
			BTFSC	PORTB,_LS
		BSF	Flag,0
		BTFSS	Flag,0
		BSF	RAMportB,_P_UP
		BTFSC	Flag,0
		BCF	RAMportB,_P_UP
			CALL	UpdatePortB
			RETURN

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	KeepW
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	KeepW,w
			RETURN

;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	KeepW
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	KeepW,w
			RETURN

;--------------------------------------------------------------------
;
Delay01:
			MOVLW	D'100'
			MOVWF	DelayVal00
Delay01a:
			CLRWDT
			GOTO	$+1
			DECFSZ	DelayVal00,f
			GOTO	Delay01a
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CLRWDT
#if DEBUG
		MOVLW	(1<<_T_UP)
		XORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	PORTB
		NOP
		GOTO	$+1
		MOVLW	(1<<_T_UP)
		XORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	PORTB
#endif
			GOTO	CriticalError

;--------------------------------------------------------------------
CriticalError1:
			CLRWDT
#if DEBUG
		MOVLW	(1<<_T_UP)
		XORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	PORTB
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		MOVLW	(1<<_T_UP)
		XORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	PORTB
#endif
			GOTO	CriticalError1

;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
; 24LC02 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

_EE_Signature		EQU	0x55AA
; 2048bits/8=256bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x0F	; actually used only 8 bytes

;--------------------------------------------------------------------
; Read EEPROM Data to RAM and verify data integrity
; Read 16 bytes of data
ReadEE_AllData:
			MOVLW	EE_Buffer
			MOVWF	FSR

			CLRF	EE_AddressL
EE_ReadAllData01:
			CALL	ReadByteFromEE
; here are the data
			MOVF	EE_DataL,w
			MOVWF	INDF
; verify data (read again and compare)
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	ReadEE_AllDataErr
; data verified ok
			INCF	FSR,f
; check for address
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			GOTO	EE_ReadAllData01	; continue to process next address
ReadEE_AllDataErr:
			MOVLW	_EEPROM_ReadError
			GOTO	CriticalError
EE_SignatureError:
			MOVLW	_EE_SignatureError
			GOTO	CriticalError
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError
EE_ReadAllDataRet:
; verify EEPROM signature
			MOVLW	EE_Buffer
			MOVWF	FSR
			MOVLW	HIGH	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
			INCF	FSR,f
			MOVLW	LOW	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
; signature is OK
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	SetDataDirPICtoEE
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	SetDataDirPICtoEE
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN
;--------------------------------------------------------------------
EE_Delay:
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

			MOVLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL
;     EE_DataL
WriteByteToEE:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			MOVF	EE_DataL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
Delay10ms:
#if CLOCK==D'455000'
			MOVLW	D'114'
			MOVWF	DelayVal00
Delay10ms1:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal00,f
			GOTO	Delay10ms1	; *10
#else
	ERROR	"Need corrections"
#endif
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTA,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data8a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock

			BTFSC	PORTA,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------

			END

