; Date: 2002-1129
;------- Project 'AT17C128 interface' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F628	1
#define DEBUG	0

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

		TITLE	"PROJECT"
		LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_ON & _LVP_OFF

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
_TestAddr	EQU	0x0002

Start:
		CALL	PowerOnInit
		CALL	Init

		CALL	RedLEDoff
		CALL	Delay1s
		CALL	RedLEDon
		CALL	Delay1s
		CALL	RedLEDoff
		CALL	T_SW_GetCharW_
		CALL	RedLEDon
; reset A2 bit
		BCF	RAMportB,_EE_NotCE0	; A2
		BCF	RAMportB,_EE_SER_EN
		BCF	RAMportB,_EE_NotCE
		BCF	RAMportB,_EE_RES

		CALL	UpdatePortB

#if 1
		MOVLW	0x00
		MOVWF	EE_AddressH
		MOVWF	EE_AddressL
; set the address to the first byte of the page
		MOVLW	(HIGH (_EE_PageSize-1))^0xFF
		ANDWF	EE_AddressH,f
		MOVLW	(LOW (_EE_PageSize-1))^0xFF
		ANDWF	EE_AddressL,f

		CALL	ReadPageFromEE
;			MOVLW	EE_TempBuffer
;			MOVWF	FSR
;			MOVLW	0x12
;			MOVWF	INDF
;			INCF	FSR,f
;			MOVLW	0x34
;			MOVWF	INDF
;			MOVLW	0xDF
;			MOVWF	FSR
;			MOVLW	0xED
;			MOVWF	INDF
		CALL	SendBufferToPC
aaa:
		CLRWDT
		GOTO	aaa
#endif

		MOVLW	0x00
		MOVWF	EE_AddressH
		MOVWF	EE_AddressL
ReadAll_01:
		CALL	ReadByteFromEE
		MOVF	EE_DataL,w
		CALL	T_SendChar

		INCF	EE_AddressL,f
		MOVLW	0x00
		SUBWF	EE_AddressL,w
		BTFSS	STATUS,Z
		GOTO	ReadAll_02
		INCF	EE_AddressH,f
ReadAll_02:
; check address for maximum
		MOVLW	HIGH	_EE_Size128
		SUBWF	EE_AddressH,w
		BTFSS	STATUS,Z
		GOTO	ReadAll_03	; not end
		MOVLW	LOW	_EE_Size128
		SUBWF	EE_AddressL,w
		BTFSS	STATUS,Z
		GOTO	ReadAll_03	; not end
; end+1 reached - finish
		CALL	RedLEDoff
bbb:
		CLRWDT
		GOTO	bbb
ReadAll_03:
		GOTO	ReadAll_01

;		CALL	RedLEDon
;--------------------------------------------------------------------
MainCycle:
		CLRWDT
		GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
SendBufferToPC:
			MOVLW	EE_TempBuffer
			MOVWF	FSR
			MOVLW	_EE_PageSize
			MOVWF	PageByteCounter
SendBufferToPC_01:
			MOVF	INDF,w
			CALL	T_SendChar
			INCF	FSR,f
			DECF	PageByteCounter,f
			BTFSS	STATUS,Z
			GOTO	SendBufferToPC_01

			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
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
EE_SetData:
			BSF	RAMportA,_EE_DATA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportA,_EE_DATA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportB,_EE_CLK
			CALL	UpdatePortB
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportB,_EE_CLK
			CALL	UpdatePortB
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_Delay:
			GOTO	DelayN20
;--------------------------------------------------------------------
DelayN20:		GOTO	$+1
DelayN18:		GOTO	$+1
			GOTO	$+1
			GOTO	$+1
DelayN12:		GOTO	$+1
DelayN10:		GOTO	$+1
DelayN08:		GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportA,_RedLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportA,_RedLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------

;--------------------------------------------------------------------
; AT17 command set:
_EE_WRITE		EQU	B'10100110'
_EE_READ		EQU	B'10100111'
;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_DataL
ReadByteFromEE:
			CALL	SetDataDirPICtoEE
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; write
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send address (H)
			MOVF	EE_AddressH,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError
; send address (L)
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

; send device address byte
			MOVLW	_EE_READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
; send ACK
;			CALL	EE_ResetClock
;			CALL	EE_ResetData
;			CALL	EE_SetClock
;			CALL	EE_ResetClock

			CALL	EE_Stop		; stop bit
			MOVF	EE_DataL,w
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_TempBuffer (EE_TempBufferLength)
ReadPageFromEE:
			CALL	SetDataDirPICtoEE
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; write
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send address (H)
			MOVF	EE_AddressH,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError
; send address (L)
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError
; init variables
		MOVLW	EE_TempBuffer
		MOVWF	FSR
		MOVLW	_EE_PageSize
		MOVWF	PageByteCounter
ReadPageFromEE_01:
			CALL	EE_Start	; start bit

; send device address byte
			MOVLW	_EE_READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time

; place data to read buffer
			MOVF	EE_DataL,w
			MOVWF	INDF

			DECF	PageByteCounter,f
			BTFSC	STATUS,Z
			GOTO	ReadPageFromEE_02
; send ACK
			CALL	EE_ResetClock
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_ResetClock

; prepare for next byte
			INCF	FSR,f
			GOTO	ReadPageFromEE_01

ReadPageFromEE_02:
			CALL	EE_Stop		; stop bit
			MOVF	EE_DataL,w
			RETURN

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
; in: W=data
; 8 bits are to be sent as:
; 0 1 2 3 4 5 6 7
SendEE_Data:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Dat01:
			BTFSS	EE_Command,0
			CALL	EE_ResetData
			BTFSC	EE_Command,0
			CALL	EE_SetData
			RRF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Dat01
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
			RRF	EE_DataL,f

			CALL	EE_SetClock

			BTFSC	PORTA,_EE_DATA	; 
			BSF	EE_DataL,7

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTA,_EE_DATA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag

;--------------------------------------------------------------------
EE_PollingError:
			MOVLW	_EE_PollingError
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError

;--------------------------------------------------------------------
CriticalError:
			CLRWDT
			CALL	RedLEDon
			CALL	Delay20ms
			CALL	RedLEDoff
			CALL	Delay20ms
			GOTO	CriticalError

;--------------------------------------------------------------------
Delay20ms:
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms

			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			RETURN

;--------------------------------------------------------------------
Delay1s:
		MOVLW	D'50'
		MOVWF	DelayVal02
Delay1s01:
		CALL	Delay20ms
		DECFSZ	DelayVal02,f
		GOTO	Delay1s01
		RETURN

;--------------------------------------------------------------------
Delay1ms:
#if CLOCK == D'4000000'
; 1000 commands
			MOVLW	D'99'
			MOVWF	DelayVal01
Delay1ms01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	DelayVal01,f
			GOTO	Delay1ms01	; 10 commands this cycle
			NOP

			GOTO	$+1
			GOTO	$+1
#else
	ERROR	"Unsupported Clock"
#endif
			RETURN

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
; in: EE_AddressL, EE_AddressH
;     EE_DataL
WriteByteToEE:
			CALL	SetDataDirPICtoEE
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; write
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send address (H)
			MOVF	EE_AddressH,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError
; send address (L)
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send data
			MOVF	EE_DataL,w
			CALL	SendEE_Data

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit
			MOVLW	D'40'
			MOVWF	PollCounter
Polling:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	;
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSC	STATUS,Z
			GOTO	PollingOk

			DECFSZ	PollCounter,f
			GOTO	Polling
			GOTO	EE_PollingError
PollingOk:
; Testing shows that PollCounter value is ?? here

#endif
			MOVF	EE_DataL,w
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
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTA,_TRX
#else
			BTFSS	PORTA,_TRX
#endif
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
			MOVF	RX_TempChar,w
			RETURN
T_RX_Error_:
			MOVLW	0x00
			RETURN

#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10-.4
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
;			GOTO	$+1

;			GOTO	$+1
;			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 4.000MHz resonator and 9600 bits/sec
; 1 command=1 mks
; Period T=4000000/9600=104.1667 commands
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240-136 commands ; 230-136 here (including CALL)
			MOVLW	.22-.14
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

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN


; Controller to PC terminal communications
; _TTX pin on PORTB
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
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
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

			RETURN

;--------------------------------------------------------------------
Init:
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportA
			CALL	UpdatePortA

			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A2
		MOVWF	PORTA	; TRISA		; Set data direction for PORTA
		MOVLW	_Init_B2
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	PORTA		;
		CLRF	PORTB		;
		CLRF	RAMportA
		CLRF	RAMportB
		RETURN

		END
