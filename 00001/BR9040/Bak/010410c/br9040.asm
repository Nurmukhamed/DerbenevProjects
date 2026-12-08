; Date: 10-Apr-2001 Rev.A
;------- Project 'ROHM BR9040 Reader/Writer' -------
; Status: 

#define	PIC16F84	1
#define CLOCK	9216000

#define DEBUG	0

; for serial communications
#define PARITY	0


			TITLE	"PROJECT"
			LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
			 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0x0000

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CALL	Init
			CLRWDT
			CALL	ShowMenu
MainCycle1:
			CALL	GreenLEDon
			CALL	Selection
			CALL	GreenLEDoff
			GOTO	MainCycle1

;--------------------------------------------------------------------
Test01:
			CALL	T_GetChar
			CALL	T_SendChar
			RETURN

;--------------------------------------------------------------------
DisplayMenu:
			RETURN

;--------------------------------------------------------------------
Selection:
			CALL	GreenLEDoff
			CALL	T_GetChar
			MOVWF	temp
			CALL	GreenLEDon

			MOVF	temp,w
			SUBLW	's'
			BTFSC	STATUS,Z
			GOTO	Sel01

			MOVF	temp,w
			SUBLW	'r'
			BTFSC	STATUS,Z
			GOTO	Sel02
			RETURN
Sel01:
			CALL	ER_ReadStatusReg
			CALL	T_SendChar
			RETURN
Sel02:
			CALL	ER_ReadAllData
			RETURN

;--------------------------------------------------------------------
Init:
; initialize variables and ports
			BCF	RAMportB,_EE_DI
			BSF	RAMportB,_EE_NOT_WC
			BSF	RAMportB,_EE_NOT_CS
			BSF	RAMportB,_EE_NOT_SK

			BCF	RAMportB,_ER_SCK
			BCF	RAMportB,_ER_SI
			CALL	UpdatePortB

			BSF	RAMportA,_ER_NOT_CS
			BCF	RAMportA,_GreenLED

			BCF	RAMportA,_TTX
			CALL	UpdatePortA
			RETURN

;--------------------------------------------------------------------
GreenLEDon:
			BSF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDoff:
			BCF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; _TTX pin on PORTA
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
			BTFSC	STATUS,Z	;*
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2

;--------------------------------------------------------------------
InitSerial:
			RETURN
		
;--------------------------------------------------------------------
#if CLOCK==9216000
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2:
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTA
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			BTFSS	PORTA,_TRX
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
			BTFSS	PORTA,_TRX
			GOTO	T_RX_Error_
			CALL	RS232_Delay2
; Get 8 bits
; 0
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,0
			CALL	RS232_Delay2
; 1
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,1
			CALL	RS232_Delay2
; 2
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,2
			CALL	RS232_Delay2
; 3
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,3
			CALL	RS232_Delay2
; 4
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,4
			CALL	RS232_Delay2
; 5
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,5
			CALL	RS232_Delay2
; 6
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,6
			CALL	RS232_Delay2
; 7
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,7
			CALL	RS232_Delay2

#if PARITY
			BTFSS	PORTA,_TRX
			BCF	Flag,_Parity
			CALL	RS232_Delay2
#endif
; Check Stop bit - should be always 1
			BTFSC	PORTA,_TRX
			GOTO	T_RX_Error_

#if PARITY
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
MenuMessage:
			RETLW	CR
			RETLW	LF
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
			RETLW	' '
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	'e'
			RETLW	'r'
			RETLW	CR
			RETLW	LF
			RETLW	' '
			RETLW	'r'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	' '
			RETLW	'I'
			RETLW	'C'
			RETLW	CR
			RETLW	LF
_MenuMessageLength	EQU	$-MenuMessage

;--------------------------------------------------------------------
ShowMenu:
			MOVLW	HIGH	MenuMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	MenuMessage
			MOVWF	DataSetAddrL
			MOVLW	_MenuMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
SendDataSerial:
			CLRF	ByteCounter	; pointer
SendDataSerial01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendChar

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	SendDataSerial01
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
			MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
DelayLED:
; 250ms
			MOVLW	D'250'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
;Delay100ms:
;			MOVLW	D'1'
;			MOVWF	DelayTemp2
;			GOTO	Delay100ms01
;--------------------------------------------------------------------
;DelayRest1:
;			MOVLW	D'200'
;			MOVWF	DelayTemp2
;			GOTO	Delay100ms01
;DelayRest:
; 255ms
;			MOVLW	D'255'
;			MOVWF	DelayTemp2
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
; Delay1ms
#if CLOCK==9216000
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			MOVLW	D'100'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02
Delay100mks01:
			GOTO	$+1
			GOTO	$+1
Delay100mks02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01	; 23 commands this cycle
#else
		ERROR
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01
			RETURN
;--------------------------------------------------------------------
; AT25256 command set:
_WREN		EQU	B'00000110'
_RDSR		EQU	B'00000101'	; Read Status Register
_WRDI		EQU	B'00000100'	; Reset Write Enable Latch
_READ		EQU	B'00000011'
_WRITE		EQU	B'00000010'

;--------------------------------------------------------------------
; AT25256 EEPROM Read
; in: ER_AddressH, ER_AddressL
ER_Read:

			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Read Status Register
; out: w=Status Register contents
ER_ReadStatusReg:
			CALL	ER_ResetClock
			CALL	ER_SelectChip

			MOVLW	_RDSR
			CALL	SendER_Command
			CALL	GetER_Data8
			CALL	ER_DeselectChip
			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Read Status Register
; out: Data Sent to terminal
_ER_MaxAddress	EQU	0x7FFF
ER_ReadAllData:
			CLRF	ER_AddressH
			CLRF	ER_AddressL

			CALL	ER_ResetClock
ER_ReadAllData01:
			CALL	ER_SelectChip
			MOVLW	_READ
			CALL	SendER_Command
; send 16-bit (15 are valid) of address
			MOVF	ER_AddressH,w
			CALL	SendER_Command
			MOVF	ER_AddressL,w
			CALL	SendER_Command

			CALL	GetER_Data8
			CALL	ER_DeselectChip
		CALL	T_SendChar
; check for address
; compare higher bytes
			MOVLW	HIGH	_ER_MaxAddress
			SUBWF	ER_AddressH,w
			BTFSS	STATUS,Z
			GOTO	ER_ReadAllData02
; compare lower bytes
			MOVLW	LOW	_ER_MaxAddress
			SUBWF	ER_AddressL,w
			BTFSS	STATUS,Z
			GOTO	ER_ReadAllData02
; maximum address has been reached
			GOTO	ER_ReadAllDataRet
; increment address
ER_ReadAllData02:
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
			GOTO	ER_ReadAllData01	; continue to process next address
ER_ReadAllDataRet:
;	CALL	ER_DeselectChip
			RETURN

;--------------------------------------------------------------------
SendER_Command:
			MOVWF	ER_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendER_Cmd01:
			BTFSS	ER_Command,7
			CALL	ER_ResetData
			BTFSC	ER_Command,7
			CALL	ER_SetData
			RLF	ER_Command,f
			CALL	ER_SetClock
			CALL	ER_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendER_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: W=Data
GetER_Data8:
			CLRF	ER_Data
			MOVLW	0x08
			MOVWF	ByteCounter
GetER_Data8a:
			BCF	STATUS,C
			RLF	ER_Data,f

			BTFSC	PORTA,_ER_SO	; 
			BSF	ER_Data,0

			CALL	ER_SetClock
			CALL	ER_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	GetER_Data8a
			MOVF	ER_Data,w
			RETURN

;====================================================================
; Pin voltage procedures for AT25256 EEPROM
;--------------------------------------------------------------------
ER_SelectChip:
			BCF	RAMportA,_ER_NOT_CS
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ER_DeselectChip:
			BSF	RAMportA,_ER_NOT_CS
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ER_SetData:
			BSF	RAMportB,_ER_SI
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ER_ResetData:
			BCF	RAMportB,_ER_SI
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ER_SetClock:
			BSF	RAMportB,_ER_SCK
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ER_ResetClock:
			BCF	RAMportB,_ER_SCK
			GOTO	UpdatePortB
;--------------------------------------------------------------------

			END
