; Date: 2003-0405
;------- Project 'COPY_C86' -------
; EEPROM 93(L)C86 copier
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F630	1


		TITLE	"PROJECT"
		LIST P=16F630

#include <p16f630.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
	__CONFIG _WDT_ON & _BODEN & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	EE_PowerOff
			CALL	Init
			CALL	EE_Init
#if 0
; read
	CALL	EE_PowerOn
	CALL	Delay1s
	CALL	EE_Init

	CLRF	EE_AddressH
	CLRF	EE_AddressL
		CALL	BusyLED_On
	CALL	ReadWordFromSrcEE
	MOVF	EE_DataH,w
	SUBLW	0x55
	BTFSS	STATUS,Z
	GOTO	ReadError
	MOVF	EE_DataL,w
	SUBLW	0xAA
	BTFSS	STATUS,Z
	GOTO	ReadError
	GOTO	MainCycle
ReadError:
	CALL	EE_PowerOff
	CALL	BusyLED_Off
	CALL	ErrorDstLED_On
#endif
#if 0
; write
	CALL	EE_PowerOn
	CALL	Delay1s
	CALL	EE_Init

	CALL	EE_EnableWrite
	CLRF	EE_AddressH
	CLRF	EE_AddressL
	MOVLW	0x55
	MOVWF	EE_DataH
	MOVLW	0xAA
	MOVWF	EE_DataL
	CALL	BusyLED_On
		CLRF	EE_AddressH
	MOVLW	0x01
	MOVWF	EE_AddressL
		CALL	ReadWordFromDstEE

		MOVLW	0x02
		MOVWF	EE_AddressL
		CALL	WriteWordToDstEE
		BTFSC	STATUS,Z
	GOTO	WriteError
	CALL	EE_PowerOff
	CALL	BusyLED_Off
	GOTO	MainCycle
WriteError:
	CALL	EE_PowerOff
	CALL	BusyLED_Off
	CALL	ErrorDstLED_On
#endif

;--------------------------------------------------------------------
MainCycle:
		CALL	ReadyLED_On
WaitForButtonPress:
			CLRWDT
			CALL	ButtonCheck
			BTFSS	STATUS,Z
			GOTO	WaitForButtonPress

			CALL	CopySrcToDst
			GOTO	MainCycle

;--------------------------------------------------------------------
CopySrcToDst:
	CALL	ErrorSrcLED_Off
	CALL	ErrorDstLED_Off

	CALL	EE_PowerOn
	CALL	EE_Init
	CALL	Delay1s

		CALL	EE_EnableWrite
		CALL	EE_EraseAll
		CALL	Delay10ms
		CALL	Delay10ms

		CALL	BusyLED_On
		CALL	ReadyLED_Off
			MOVLW	0x00
			MOVWF	EE_AddressH
			MOVWF	EE_AddressL
CopySrcToDst01:
		CLRWDT
		CALL	ReadWordFromSrcEE
		CALL	WriteWordToDstEE
		BTFSC	STATUS,Z
		GOTO	CopySrcToDstError
; verify written data by read/compare
		MOVF	EE_DataH,w
		MOVWF	TempDataH
		MOVF	EE_DataL,w
		MOVWF	TempDataL
		CALL	ReadWordFromDstEE
		MOVF	EE_DataH,w
		SUBWF	TempDataH,w
		BTFSS	STATUS,Z
		GOTO	CopySrcToDstError
		MOVF	EE_DataL,w
		SUBWF	TempDataL,w
		BTFSS	STATUS,Z
		GOTO	CopySrcToDstError
; copy next data
		INCF	EE_AddressL,f
		MOVF	EE_AddressL,f
		BTFSC	STATUS,Z
		INCF	EE_AddressH,f
; verify end address
		MOVLW	HIGH _EE_Length
		SUBWF	EE_AddressH,w
		BTFSS	STATUS,Z
		GOTO	CopySrcToDst01
		MOVLW	LOW _EE_Length
		SUBWF	EE_AddressL,w
		BTFSS	STATUS,Z
		GOTO	CopySrcToDst01
; finished OK
		CALL	ErrorSrcLED_Off
		CALL	ErrorDstLED_Off
		CALL	BusyLED_Off
		CALL	ReadyLED_On
		CALL	EE_Init
		CALL	EE_PowerOff
		GOTO	CopySrcToDstRet
CopySrcToDstError:
		CALL	EE_PowerOff
		CALL	ErrorDstLED_On
CopySrcToDstError01:
			CLRWDT
			CALL	ButtonCheck
			BTFSS	STATUS,Z
			GOTO	CopySrcToDstError01
CopySrcToDstError02:
			CLRWDT
			CALL	ButtonCheck
			BTFSC	STATUS,Z
			GOTO	CopySrcToDstError02

		CALL	EE_Init
		CALL	ErrorSrcLED_Off
		CALL	ErrorDstLED_Off
		CALL	BusyLED_Off
		CALL	ReadyLED_On
		CALL	Delay100ms
		CALL	Delay100ms
		CALL	Delay100ms
CopySrcToDstRet:
			RETURN
;--------------------------------------------------------------------
Init:
			CALL	EE_PowerOff
			CALL	ReadyLED_On
			CALL	BusyLED_On
			CALL	ErrorSrcLED_On
			CALL	ErrorDstLED_On
			CALL	Delay1s
			CALL	ReadyLED_Off
			CALL	BusyLED_Off
			CALL	ErrorSrcLED_Off
			CALL	ErrorDstLED_Off
			CALL	EE_PowerOn
			CALL	Delay100ms
			CALL	EE_PowerOff
			RETURN

;--------------------------------------------------------------------
; Zero flag is set if pressed
ButtonCheck:
			BCF	STATUS,Z
			BTFSS	PORTA,_Button
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; AT93LC86 command set (only bits 7,6,5 are valid):
_EE_READ		EQU	B'11000000'
_EE_EWEN		EQU	B'10011000'	;
_EE_ERALL		EQU	B'10010000'	; Erase all
; and 2 highest bits of the adress should be '1'

_EE_ERASE		EQU	B'11100000'	;
_EE_WRITE		EQU	B'10100000'	; Erase/Write Enabled

_EE_EWDS		EQU	B'10100000'	; Erase/Write Disable
; and 2 highest bits of the adress should be '0'

; 2048bytes = 1024*16
_EE_Length		EQU	0x400*2	; length in words (16 bits)
; $$$$$$$$$$$$$$$$$$$$$$$$$ ?????????????
;--------------------------------------------------------------------
EE_Init:
; initialize variables and ports
; for EEPROM
			BCF	RAMportC,_EE_DAT
			BCF	RAMportC,_EES_CS
			BCF	RAMportC,_EED_CS
			BCF	RAMportC,_EE_SK
			GOTO	UpdatePortC

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataH, EE_DataL
ReadWordFromDstEE:
			CALL	EE_SelectDstChip
			MOVLW	_EE_READ
			CALL	SendEE_Bits03

			CALL	SendEE_Address

			CALL	GetEE_Data16
			GOTO	EE_DeselectDstChip

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataH, EE_DataL
ReadWordFromSrcEE:
			CALL	EE_SelectSrcChip
			MOVLW	_EE_READ
			CALL	SendEE_Bits03

			CALL	SendEE_Address

			CALL	GetEE_Data16
			GOTO	EE_DeselectSrcChip

;--------------------------------------------------------------------
; Write data to AT93LC86
; in: Address: EE_AddressH, EE_AddressL
; in: Data: EE_DataH, EE_DataL
; out: Zero flag is set if timeout (write error)
WriteWordToDstEE:
			CALL	EE_SelectDstChip
			MOVLW	_EE_WRITE
			CALL	SendEE_Bits03
			CALL	SendEE_Address

; send data L
			MOVF	EE_DataL,w
			CALL	SendEE_Bits08
; send data H
			MOVF	EE_DataH,w
			CALL	SendEE_Bits08

			CALL	SetEE_WriteTimeout
			CALL	ClearElapsedTime

; required for AT93LC86 to get status
			CALL	EE_DeselectDstChip
			CALL	EE_SelectDstChip

; Wait for write to complete
WriteWordToEE01a:
			CALL	GetEE_State
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE01b
; write in process
			CLRWDT
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE01a
; In ElapsedTime>Timeout then we're here
; Write error
			GOTO	WriteWordToEE_Err
; write completed
WriteWordToEE01b:
			CALL	EE_DeselectDstChip

; result is OK
			MOVLW	0x01	; reset zero flag
			IORLW	0x00
			RETURN
WriteWordToEE_Err:
			ANDLW	0x00
			RETURN

;--------------------------------------------------------------------
; for Destination Chip
EE_EnableWrite:
; Enable Write for AT93LC86
			CALL	EE_SelectDstChip
			MOVLW	_EE_EWEN
			CALL	SendEE_Command05
; required to complete cycle (no valid data to read)
			MOVLW	0x00	; any data
			CALL	SendEE_Bits08
			CALL	EE_DeselectDstChip
			RETURN

;--------------------------------------------------------------------
; for Destination Chip
EE_EraseAll:
; Enable Write for AT93LC86
			CALL	EE_SelectDstChip
			MOVLW	_EE_ERALL
			CALL	SendEE_Command05
; required to complete cycle (no valid data to read)
			MOVLW	0x00	; any data
			CALL	SendEE_Bits08
			CALL	EE_DeselectDstChip
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
; sends A9..A0
SendEE_Address:
			MOVF	EE_AddressH,w
			MOVWF	EE_Command
			MOVLW	0x02
			MOVWF	ByteCounter
SendEE_Addr01:
			BTFSS	EE_Command,2
			CALL	EE_ResetData
			BTFSC	EE_Command,2
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Addr01
;
			MOVF	EE_AddressL,w
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Addr02:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Addr02

			RETURN

;--------------------------------------------------------------------
; out: EE_DataH, EE_DataL
GetEE_Data16:
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data16a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock
			CALL	EE_ResetClock

		BSF	STATUS,RP0
		BSF	PORTC,_EE_DAT	; for input (TRISC)
		BCF	STATUS,RP0

			BTFSC	PORTC,_EE_DAT	; 
			BSF	EE_DataL,0
		BSF	STATUS,RP0
		BCF	PORTC,_EE_DAT	; for out (TRISC)
		BCF	STATUS,RP0

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data16a

; get bits 8..15
			CLRF	EE_DataH
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data16b:
			BCF	STATUS,C
			RLF	EE_DataH,f

			CALL	EE_SetClock
			CALL	EE_ResetClock

		BSF	STATUS,RP0
		BSF	PORTC,_EE_DAT	; for input (TRISC)
		BCF	STATUS,RP0
			BTFSC	PORTC,_EE_DAT	; 
			BSF	EE_DataH,0
		BSF	STATUS,RP0
		BCF	PORTC,_EE_DAT	; for out (TRISC)
		BCF	STATUS,RP0

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data16b
			RETURN

;--------------------------------------------------------------------
; Get AT93LC86 state
; out:
; W=0x01  - device is READY
; W=0x00  - device is BUSY
GetEE_State:
; reprogram PORTC to input
			BSF	STATUS,RP0
			BSF	PORTC,_EE_DAT	; for input (TRISC)
			BCF	STATUS,RP0	; back to page 0
			ANDLW	0x00
			BTFSC	PORTC,_EE_DAT	; 
			ADDLW	0x01
			BSF	STATUS,RP0
			BCF	PORTC,_EE_DAT	; back to out (TRISC)
			BCF	STATUS,RP0	; back to page 0
			RETURN

;--------------------------------------------------------------------
; in: W=command
; 5 bits are to be sent as:
; 7 6 5 4 3
SendEE_Command05:
			MOVWF	EE_Command
			MOVLW	0x05
			MOVWF	ByteCounter
			GOTO	SendEE_Bits08a

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Bits08:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Bits08a:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Bits08a
			RETURN

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5
SendEE_Bits03:
			MOVWF	EE_Command
			MOVLW	0x03
			MOVWF	ByteCounter
			GOTO	SendEE_Bits08a

;====================================================================
; Pin voltage procedures for ATMEL AT93LC86 EEPROM
;--------------------------------------------------------------------
EE_SelectSrcChip:
			BSF	RAMportC,_EES_CS
			GOTO	UpdatePortC
;--------------------------------------------------------------------
EE_DeselectSrcChip:
			BCF	RAMportC,_EES_CS
			GOTO	UpdatePortC
;--------------------------------------------------------------------
EE_SelectDstChip:
			BSF	RAMportC,_EED_CS
			GOTO	UpdatePortC
;--------------------------------------------------------------------
EE_DeselectDstChip:
			BCF	RAMportC,_EED_CS
			GOTO	UpdatePortC
;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportC,_EE_DAT
			GOTO	UpdatePortC
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportC,_EE_DAT
			GOTO	UpdatePortC
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportC,_EE_SK
			GOTO	UpdatePortC

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportC,_EE_SK
			GOTO	UpdatePortC

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
EE_PowerOn:
			BCF	RAMportC,_NotVccEN
			GOTO	UpdatePortC

;--------------------------------------------------------------------
EE_PowerOff:
			BSF	RAMportC,_NotVccEN
			GOTO	UpdatePortC

;--------------------------------------------------------------------
ErrorSrcLED_On:
			BSF	RAMportA,_ErrorSrcLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ErrorSrcLED_Off:
			BCF	RAMportA,_ErrorSrcLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ErrorDstLED_On:
			BSF	RAMportA,_ErrorDstLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ErrorDstLED_Off:
			BCF	RAMportA,_ErrorDstLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
BusyLED_On:
			BSF	RAMportA,_BusyLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
BusyLED_Off:
			BCF	RAMportA,_BusyLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ReadyLED_On:
			BSF	RAMportA,_ReadyLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ReadyLED_Off:
			BCF	RAMportA,_ReadyLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
SetEE_WriteTimeout:
			MOVLW	HIGH	_EE_WriteTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_EE_WriteTimeout
			MOVWF	TimeoutL
			RETURN

;--------------------------------------------------------------------
ClearElapsedTime:
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN
;--------------------------------------------------------------------
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
Timeout:
			RETLW	0x00
TE_Exit:
			RETLW	0x01			; Timeout hasn't been reached
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F630
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			CLRF	PIR1
; calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

			BSF	STATUS,RP0
	        	MOVWF	OSCCAL

			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTB
			BCF	STATUS,RP0

			RETURN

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
#if CLOCK==D'4000000'
; 10000 ~=83*120
Delay10ms:
			MOVLW	D'93'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
#else
	ERROR "Unsupported clock speed"
#endif
;--------------------------------------------------------------------
			END
