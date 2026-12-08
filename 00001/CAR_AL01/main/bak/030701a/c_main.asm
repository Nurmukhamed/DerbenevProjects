; Date: 2003-0701
;------- Project 'CAR_AL01 main part' -------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC18F252	1

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H
	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
	__CONFIG	_CONFIG3H, _CCP2MX_ON_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L 
	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 
	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
	__CONFIG	_CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L
	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H

; Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

		CBLOCK	0x080
		WREG_TEMP	;variable used for context saving 
		STATUS_TEMP	;variable used for context saving
		BSR_TEMP	;variable used for context saving
		ENDC

		CBLOCK	0x000
		EXAMPLE		;example of a variable in access RAM
		ENDC
;--------------------------------------------------------------------

			ORG	0000h

			GOTO	Start		; 0000

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		bra	HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

		ORG	0x0018

		movff	STATUS,STATUS_TEMP	;save STATUS register
		movff	WREG,WREG_TEMP		;save working register
		movff	BSR,BSR_TEMP		;save BSR register

;	*** low priority interrupt code goes here ***


		movff	BSR_TEMP,BSR		;restore BSR register
		movff	WREG_TEMP,WREG		;restore working register
		movff	STATUS_TEMP,STATUS	;restore STATUS register
		retfie

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***


		retfie	FAST

;--------------------------------------------------------------------
; Main program
Start:
			RCALL	PowerOnInit
#if 1
; test
			RCALL	InitHW_SerialTX_RX
			RCALL	BlueLEDoff

TestRX_Loop:
			CLRWDT
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		GOTO	TestRX_DataNotReceived
; data received
		MOVF	RCSTA,w
		MOVWF	ErrorCode
		CALL	HW_SerialReceiveByte
		MOVWF	ReceivedByte
; check for errors and clear them
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN

	MOVLW	'+'
	RCALL	T_SendChar
	MOVF	ReceivedByte,w
	RCALL	T_SendChar
	BRA	TestRX_Loop
TestRX_DataNotReceived:
	MOVLW	'-'
	RCALL	T_SendChar
	BRA	TestRX_Loop


			RCALL	HW_SerialCheckRX_Status
		 	MOVWF	RX_ErrorCode
			SUBLW	0xFF
			BTFSC	STATUS,Z
			BRA	TestRX_TX_NothingReceived	; data not ready
			MOVF	RX_ErrorCode,w
			SUBLW	0x00
			BTFSS	STATUS,Z
			BRA	TestRX_TX_ErrorRX
; receive byte and add it to RX queue
	MOVLW	'#'
	CALL	T_SendChar
			RCALL	HW_SerialReceiveByte
			RCALL	AddByteToRX_Queue
	CALL	T_SendChar
			BTFSC	STATUS,Z
			BRA	TestRX_TX_Error
			BRA	TestRX_TX_Ret
TestRX_TX_NothingReceived:

TestRX_TX_Ret:
			BCF	STATUS,Z
		BRA	Fin	;			RETLW	0x01
TestRX_TX_ErrorRX:
			RCALL	HW_SerialReceiveByte
			RCALL	ClearRX_Errors
			RCALL	BlueLEDon
			RCALL	Delay200ms
			RCALL	BlueLEDoff
TestRX_TX_Error:
			BSF	STATUS,Z
		BRA	Fin
			RETLW	0x00
Fin:
	BRA	TestRX_Loop
#endif

			RCALL	PowerupDelay
; check start type (power-on, WDT reset, stack error etc)
; and show result by flashing LED
;			RCALL	CheckStartupType
			RCALL	StartupErrorFlashLED
;			RCALL	StartupOkFlashLED

;			RCALL	UpdateBlueLED_Init
			RCALL	InitSerial
;
#if 1
; check ME battery routine
			RCALL	BlueLEDoff
	RCALL	ME_ChargeOn
	RCALL	InitHW_SerialTX_RX
Loop:
	CLRWDT
; prepare data to be sent to ME
	MOVLW	'A'
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
	MOVLW	'T'
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
	MOVLW	'+'
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
	MOVLW	'C'
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
	MOVLW	'B'
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
	MOVLW	'C'
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
	MOVLW	CR
	CALL	AddByteToTX_Queue
	BTFSC	STATUS,Z
	GOTO	SendError
; 
_HW_RX_TimeoutG		EQU	D'0'
_HW_RX_Timeout		EQU	D'1000'
			MOVLW	_HW_RX_TimeoutG
			MOVWF	RX_TimeoutCounterG
			MOVLW	HIGH	_HW_RX_Timeout
			MOVWF	RX_TimeoutCounterH
			MOVLW	LOW	_HW_RX_Timeout
			MOVWF	RX_TimeoutCounterL
; wait for the number of chars in RX queue to stabilize
LoopRX:
			CLRWDT
; remember previous value of RX queue length
			MOVF	RX_ByteCounterH,w
			MOVWF	PrevRX_ByteCounterH
			MOVF	RX_ByteCounterL,w
			MOVWF	PrevRX_ByteCounterL
; send/receive
			CALL	RX_TX
; check for new data
			MOVF	RX_ByteCounterL,w
			SUBWF	PrevRX_ByteCounterL,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_NewData
			MOVF	RX_ByteCounterH,w
			SUBWF	PrevRX_ByteCounterH,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_NewData
; no new data
			DECF	RX_TimeoutCounterL,f
			MOVLW	0xFF
			SUBWF	RX_TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_WaitC
			DECF	RX_TimeoutCounterH,f
			MOVLW	0xFF
			SUBWF	RX_TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_WaitC
			DECF	RX_TimeoutCounterG,f
			MOVLW	0xFF
			SUBWF	RX_TimeoutCounterG,w
			BTFSS	STATUS,Z
LoopRX_WaitC:		GOTO	LoopRX
; timeout
			GOTO	LoopRX_Fin
LoopRX_NewData:
; init counter
			MOVLW	_HW_RX_TimeoutG
			MOVWF	RX_TimeoutCounterG
			MOVLW	HIGH	_HW_RX_Timeout
			MOVWF	RX_TimeoutCounterH
			MOVLW	LOW	_HW_RX_Timeout
			MOVWF	RX_TimeoutCounterL
			GOTO	LoopRX
LoopRX_Fin:
; print RX buffer

PrintRX_Buffer01:
		CLRWDT
		RCALL	RX_QeueStatus
		BTFSC	STATUS,Z
		BRA	PrintRX_Buffer02		; empty queue
; we have data received
		RCALL	GetByteFromRX_Queue
;		RCALL	T_SendChar
		GOTO	PrintRX_Buffer01
PrintRX_Buffer02:
		CALL	PowerupDelay
		CALL	PowerupDelay
		CALL	PowerupDelay
		CALL	PowerupDelay
		CALL	PowerupDelay
			BRA	Loop
SendError:
	CALL	BlueLEDon
	BRA	Loop
#endif

#if 0

; ring detection routine
			RCALL	InitHW_SerialTX_RX
			RCALL	RingDetectInit
			RCALL	BlueLEDoff
Loop:
			CLRWDT
			RCALL	RX_TX

		RCALL	RX_QeueStatus
		BTFSC	STATUS,Z
		BRA	Loop01		; empty queue
; we have data received
		RCALL	GetByteFromRX_Queue
		RCALL	T_SendChar
		RCALL	RingDetect
		BTFSC	STATUS,Z
		BRA	RingDetected
Loop01:
			BRA	Loop
RingDetected:
		CLRWDT
		RCALL	BlueLEDon
		RCALL	Delay200ms
		RCALL	Delay200ms
		RCALL	Delay200ms
		RCALL	BlueLEDoff
			RCALL	RingDetectInit
		BRA	Loop
		
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if ring detected
RingDetect:
			MOVWF	RingDataTemp
; verify Status
			MOVLW	_RingDataLength
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,C
			BRA	RingDetectOk	; RingDetectStatus>=_RingDataLength

			RCALL	GetRingChar
			SUBWF	RingDataTemp,w
			BTFSS	STATUS,Z
			BRA	RingDetectNoneC
; 
RingDetect01:
			INCF	RingDetectStatus,f
; check if we have verified all buffer
			MOVLW	_RingDataLength
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,C
			BRA	RingDetectOk

			BRA	RingDetectNone
RingDetectOk:
; ring detected
			BSF	STATUS,Z
			RETLW	0x00
RingDetectNoneC:
			CLRF	RingDetectStatus
; try to verify as the first char
			RCALL	GetRingChar
			SUBWF	RingDataTemp,w
			BTFSC	STATUS,Z
			BRA	RingDetect01
			CLRF	RingDetectStatus
RingDetectNone:
			BCF	STATUS,Z
			RETLW	0x01
;--------------------------------------------------------------------
_RingDataLength		EQU	0x08

;--------------------------------------------------------------------
; in: RingDetectStatus
; out: W: expected char
GetRingChar:
			MOVLW	0x00
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'R'
			MOVLW	0x03
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'I'
			MOVLW	0x04
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'N'
			MOVLW	0x05
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'G'
			MOVLW	0x06
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x07
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	LF
			RETLW	0xFF

;--------------------------------------------------------------------
RingDetectInit:
			CLRF	RingDetectStatus
			CLRF	RingsCounter
			RETURN
;--------------------------------------------------------------------
#endif

#if 0
			RCALL	InitHW_SerialTX_RX
; test
		CALL	BlueLEDoff
aaa:
		CALL	BlueLEDoff
		RCALL	T_GetChar
		CALL	BlueLEDon
			RCALL	T_SendChar
	 		CALL	HW_SerialSendByte
Loop01:
			CLRWDT
			CALL	HW_SerialCheckTX_Status
			BTFSS	STATUS,Z
			GOTO	Loop01
;
_HW_RX_TimeoutG		EQU	D'2'
_HW_RX_Timeout		EQU	D'1000'
			MOVLW	_HW_RX_TimeoutG
			MOVWF	RX_TimeoutCounterG
			MOVLW	HIGH	_HW_RX_Timeout
			MOVWF	RX_TimeoutCounterH
			MOVLW	LOW	_HW_RX_Timeout
			MOVWF	RX_TimeoutCounterL
LoopRX:
			CLRWDT
			RCALL	HW_SerialCheckRX_Status
		 	MOVWF	RX_ErrorCode
			SUBLW	0xFF
			BTFSC	STATUS,Z
			GOTO	LoopRX_Wait		; data not ready
			MOVF	RX_ErrorCode,w
			SUBLW	0x00
			BTFSS	STATUS,Z
			BRA	LoopRX_Err
			RCALL	HW_SerialReceiveByte
			RCALL	T_SendChar
			GOTO	LoopRX1
LoopRX_Wait:
;
			DECF	RX_TimeoutCounterL,f
			MOVLW	0xFF
			SUBWF	RX_TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_WaitC
			DECF	RX_TimeoutCounterH,f
			MOVLW	0xFF
			SUBWF	RX_TimeoutCounterH,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_WaitC
			DECF	RX_TimeoutCounterG,f
			MOVLW	0xFF
			SUBWF	RX_TimeoutCounterG,w
			BTFSS	STATUS,Z
			GOTO	LoopRX_WaitC
; timeout error
			GOTO	LoopRX_Err
LoopRX_WaitC:
			GOTO	LoopRX

LoopRX_Err:
; read received data anyway
			RCALL	HW_SerialReceiveByte
; clear errors
			CALL	ClearRX_Errors

			MOVLW	'E'
			RCALL	T_SendChar
			MOVF	RX_ErrorCode,w
			RCALL	T_SendChar
			RCALL	InitHW_SerialTX_RX
LoopRX1:
#if 0
	movwf	temp
	MOVF	temp,w
	SUBLW	'0'
	BZ	AB0

	MOVF	temp,w
	SUBLW	'1'
	BZ	AB1
	MOVF	temp,w
	SUBLW	'2'
	BZ	AB2
	MOVF	temp,w
	SUBLW	'3'
	BZ	AB1
	GOTO	aaa
aab:
		GOTO	aaa
AB0:
	RCALL	ME_ChargeOff
	GOTO	aab
AB1:
	RCALL	ME_ChargeOn
	GOTO	aab
AB2:
	RCALL	ConnectAN0
	GOTO	aab
AB3:
	RCALL	DisconnectAN0
	GOTO	aab
#endif
	goto	aaa
#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			RCALL	UpdateBlueLED
			GOTO	MainCycle

;--------------------------------------------------------------------
#include		"rs232sw.asm"

;--------------------------------------------------------------------
;#include		"ser_hw02.asm"
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'19200'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
#define SPBRG_VALUE	D'23'
;--------------------------------------------------------------------
InitHW_SerialTX_RX:
; initialize SPBRG
		BSF	TXSTA,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG
; enable async. serial port:
; RC7 as RX and RC6 as TX
		BCF	TXSTA,SYNC	; async. mode
		BCF	TRISC,6		; TRISCC6 must be cleared
		BSF	TRISC,7		; TRISC7 must be set
; disable address detection
		BCF	RCSTA,ADDEN
		BCF	RCSTA,RX9	; select 8-bit reception
; select 8-bit reception
		BCF	RCSTA,RX9
; set serial port enable bit (configures port bits as serial RX/TX)
		BSF	RCSTA,SPEN	

; if interrupts used
; set RCIE
#if 0
; hardware interrupts
		BSF	PIE1,RCIE
#else
		BCF	PIE1,RCIE
#endif

; enable reception (Continuous Receive Enable bit)
		BSF	RCSTA,CREN	;

; if interrupts used
; set TXIE
#if 0
; hardware interrupts
		BSF	PIE1,TXIE
#else
		BCF	PIE1,TXIE
#endif
; enable transmission
; set TXEN
		BSF	TXSTA,TXEN
; init variables
		MOVLW	HIGH	TX_DataBuffer
		MOVWF	TX_DataPointerH
		MOVLW	LOW	TX_DataBuffer
		MOVWF	TX_DataPointerL
;
		CLRF	TX_ByteCounterH
		CLRF	TX_ByteCounterL

; init variables
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	RX_DataPointerH
		MOVLW	LOW	RX_DataBuffer
		MOVWF	RX_DataPointerL
;
		CLRF	RX_ByteCounterH
		CLRF	RX_ByteCounterL
		RETURN
;--------------------------------------------------------------------
; sends/receives data
; out: zero flag is set if RX/TX buffer overflow (error condition)
RX_TX:
#if 1
; check if we have something to send
			CALL	TX_QeueStatus
			BTFSC	STATUS,Z
			GOTO	RX_TX_NothingToSend
; send current byte from TX_Queue if we can
;			CALL	HW_SerialCheckTX_Status
;			CALL	HW_SerialCheckTSR_Status
;			BTFSS	STATUS,Z
;			GOTO	RX_TX_01
			CALL	GetByteFromTX_Queue
			BTFSC	STATUS,Z
			GOTO	RX_TX_Err01
			CALL	HW_SerialSendByte
			CALL	HW_SerialCheckTX_Status
SendWait:
			CALL	HW_SerialCheckTSR_Status
			BTFSS	STATUS,Z
			GOTO	SendWait
			GOTO	RX_TX_01
RX_TX_Err01:
; should never happen
	CALL	BlueLEDon
	CALL	Delay200ms
	CALL	BlueLEDoff
			GOTO	RX_TX_Error
;			GOTO	RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif
; check if we have received something
			RCALL	HW_SerialCheckRX_Status
		 	MOVWF	RX_ErrorCode
			SUBLW	0xFF
			BTFSC	STATUS,Z
			GOTO	RX_TX_NothingReceived	; data not ready
			MOVF	RX_ErrorCode,w
			SUBLW	0x00
			BTFSS	STATUS,Z
			BRA	RX_TX_ErrorRX
; receive byte and add it to RX queue
			RCALL	HW_SerialReceiveByte
			CALL	AddByteToRX_Queue
	CALL	T_SendChar
			BTFSC	STATUS,Z
			GOTO	RX_TX_Error
			GOTO	RX_TX_Ret
RX_TX_NothingReceived:

RX_TX_Ret:
			BCF	STATUS,Z
			RETLW	0x01
RX_TX_ErrorRX:
			RCALL	HW_SerialReceiveByte
			CALL	ClearRX_Errors
RX_TX_Error:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
		MOVWF	TXREG
;		NOP
		RETURN
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
		MOVWF	KeepW_Send
		CALL	HW_SerialSendByte
HW_SerialSendByteW_01:
		CALL	HW_SerialCheckTX_Status
		BTFSS	STATUS,Z
		GOTO	HW_SerialSendByteW_01
; data sent
		MOVF	KeepW_Send,w
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
		ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;		BTFSS	TXSTA,TRMT
		BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
		ADDLW	0x01
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data can be sent (TSR is empty)
; out: W: {0,1}
HW_SerialCheckTSR_Status:
; check if TX register is empty (data sent)
		ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
		BTFSS	TXSTA,TRMT
		ADDLW	0x01
		RETURN

;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
HW_SerialReceiveByte:
; read USART receive buffer
		MOVF	RCREG,w
		RETURN

;--------------------------------------------------------------------
; out:	W=0x00 - data received OK
;	W=0xFF - data not received
;	W=0x01..0xFE - error code
HW_SerialCheckRX_Status:
; check if USART receive buffer is full
; check USART receive interrupt flag bit
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		GOTO	RX_DataNotReceived
; data received
; check for any errors
		MOVF	RCSTA,w
		ANDLW	(1<<FERR)|(1<<OERR)
		BTFSC	STATUS,Z
		GOTO	HW_SerialCheckRX_StatusOK
; generate error code
		MOVLW	0x00
		BTFSC	RCSTA,FERR
		IORLW	0x01
		BTFSC	RCSTA,OERR
		IORLW	0x02
		movwf	temp

		MOVF	temp,w
		RETURN			; W: error code
RX_DataNotReceived:
		RETLW	0xFF
HW_SerialCheckRX_StatusOK:
		RETLW	0x00
;--------------------------------------------------------------------
ClearRX_Errors:
; clear errors
		BCF	RCSTA,CREN	; to reset OERR condition
		NOP
		BSF	RCSTA,CREN	;
;		BCF	RCSTA,FERR
;		BCF	RCSTA,OERR
		RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX_QeueStatus:
		MOVF	TX_ByteCounterH,w
		IORWF	TX_ByteCounterL,w
		RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToTX_Queue:
		MOVWF	temp
; check if we have available space in the TX queue
		MOVF	TX_ByteCounterH,w
		SUBLW	HIGH	(_TX_DataBufferLength-1)
		BTFSS	STATUS,Z
		GOTO	Add_QT01
		MOVF	TX_ByteCounterL,w
		SUBLW	LOW	(_TX_DataBufferLength-1)
Add_QT01:
		BTFSS	STATUS,C
		GOTO	AddByteToTX_QueueErr	; _TX_BufferLength-1<length
; calculate address
		MOVF	TX_DataPointerL,w
		ADDWF	TX_ByteCounterL,w
		MOVWF	FSR2L
		MOVF	TX_DataPointerH,w
		ADDWFC	TX_ByteCounterH,w
		MOVWF	FSR2H
; check buffer circle
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		GOTO	Add_QT02
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_QT02:
		BTFSS	STATUS,C
		GOTO	AddByteToTX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	LOW	_TX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_TX_DataBufferLength
		SUBWFB	FSR2H,f
AddByteToTX_Queue02:
; place data there
		MOVF	temp,w
		MOVWF	INDF2
; increment counter
		INCF	TX_ByteCounterL,f
		BTFSC	STATUS,Z
		INCF	TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
		MOVF	temp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToTX_QueueErr:
		MOVF	temp,w
		BSF	STATUS,Z
		RETLW	0x00

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromTX_Queue:
; check if have something in the RX queue
		CALL	TX_QeueStatus
		BTFSS	STATUS,Z
		GOTO	GetByteFromTX_Queue01
; error (empty queue)
GetByteFromTX_Error:
		MOVLW	0x00
		BSF	STATUS,Z
		GOTO	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:
		MOVF	TX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	TX_DataPointerL,w
		MOVWF	FSR2L
; check buffer circle
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		GOTO	ChkTX01
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkTX01:
		BTFSS	STATUS,C
		GOTO	GetByteFromTX_Queue02	; FSR<(TX_Buffer+_RX_BufferLength)
; select desired position
		MOVLW	LOW	_TX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_TX_DataBufferLength
		SUBWFB	FSR2H,f
GetByteFromTX_Queue02:
; update Data pointer
; update pointer
		INCF	TX_DataPointerL,f
		BTFSC	STATUS,Z
		INCF	TX_DataPointerH,f
		
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	TX_DataPointerH,w
		BTFSS	STATUS,Z
		GOTO	ChkTX02
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	TX_DataPointerL,w
ChkTX02:
		BTFSS	STATUS,C
		GOTO	GetByteFromTX_Queue03	; TX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	HIGH	TX_DataBuffer
		MOVWF	TX_DataPointerH
		MOVLW	LOW	TX_DataBuffer
		MOVWF	TX_DataPointerL
GetByteFromTX_Queue03:
; decrement counter
		DECF	TX_ByteCounterL,f
		MOVLW	0xFF
		SUBWF	TX_ByteCounterL,w
		BTFSC	STATUS,Z
		DECF	TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
		MOVLW	0xFF
		SUBWF	TX_ByteCounterH,w
		BTFSS	STATUS,Z
		GOTO	GetByteFromTX_Ok
		MOVLW	0xFF
		SUBWF	TX_ByteCounterL,w
		BTFSC	STATUS,Z
		GOTO	GetByteFromTX_Error
GetByteFromTX_Ok:
#endif
; get current char
		MOVF	INDF2,w
		BCF	STATUS,Z
GetByteFromTX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QeueStatus:
		MOVF	RX_ByteCounterH,w
		IORWF	RX_ByteCounterL,w
		RETURN
;--------------------------------------------------------------------
;#in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToRX_Queue:
		MOVWF	temp
; check if we have available space in the RX queue
		MOVF	RX_ByteCounterH,w
		SUBLW	HIGH	(_RX_DataBufferLength-1)
		BTFSS	STATUS,Z
		GOTO	Add_Q01
		MOVF	RX_ByteCounterL,w
		SUBLW	LOW	(_RX_DataBufferLength-1)
Add_Q01:
		BTFSS	STATUS,C
		GOTO	AddByteToRX_QueueErr	; _RX_BufferLength-1<length
; calculate address
		MOVF	RX_DataPointerL,w
		ADDWF	RX_ByteCounterL,w
		MOVWF	FSR2L
		MOVF	RX_DataPointerH,w
		ADDWFC	RX_ByteCounterH,w
		MOVWF	FSR2H
; check buffer circle
		MOVLW	HIGH	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		GOTO	Add_Q02
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_Q02:
		BTFSS	STATUS,C
		GOTO	AddByteToRX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	LOW	_RX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_RX_DataBufferLength
		SUBWFB	FSR2H,f
AddByteToRX_Queue02:
; place data there
		MOVF	temp,w
		MOVWF	INDF2
; increment counter
		INCF	RX_ByteCounterL,f
		BTFSC	STATUS,Z
		INCF	RX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
		MOVF	temp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToRX_QueueErr:
		MOVF	temp,w
		BSF	STATUS,Z
		RETLW	0x00

;--------------------------------------------------------------------
;#out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromRX_Queue:
; check if have something in the RX queue
		CALL	RX_QeueStatus
		BTFSS	STATUS,Z
		GOTO	GetByteFromRX_Queue01
; error (empty queue)
GetByteFromRX_Error:
		MOVLW	0x00
		BSF	STATUS,Z
		GOTO	GetByteFromRX_QueueRet
GetByteFromRX_Queue01:
		MOVF	RX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	RX_DataPointerL,w
		MOVWF	FSR2L
; check buffer circle
		MOVLW	HIGH	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		GOTO	ChkRX01
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkRX01:
		BTFSS	STATUS,C
		GOTO	GetByteFromRX_Queue02	; FSR<(RX_Buffer+_RX_BufferLength)
; select desired position
		MOVLW	LOW	_RX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_RX_DataBufferLength
		SUBWFB	FSR2H,f
GetByteFromRX_Queue02:
; update Data pointer
; update pointer
		INCF	RX_DataPointerL,f
		BTFSC	STATUS,Z
		INCF	RX_DataPointerH,f
		
		MOVLW	HIGH	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	RX_DataPointerH,w
		BTFSS	STATUS,Z
		GOTO	ChkRX02
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	RX_DataPointerL,w
ChkRX02:
		BTFSS	STATUS,C
		GOTO	GetByteFromRX_Queue03	; RX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	RX_DataPointerH
		MOVLW	LOW	RX_DataBuffer
		MOVWF	RX_DataPointerL
GetByteFromRX_Queue03:
; decrement counter
		DECF	RX_ByteCounterL,f
		MOVLW	0xFF
		SUBWF	RX_ByteCounterL,w
		BTFSC	STATUS,Z
		DECF	RX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
		MOVLW	0xFF
		SUBWF	RX_ByteCounterH,w
		BTFSS	STATUS,Z
		GOTO	GetByteFromRX_Ok
		MOVLW	0xFF
		SUBWF	RX_ByteCounterL,w
		BTFSC	STATUS,Z
		GOTO	GetByteFromRX_Error
GetByteFromRX_Ok:
#endif
; get current char
		MOVF	INDF2,w
		BCF	STATUS,Z
GetByteFromRX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; end of ser_hw02.asm

;--------------------------------------------------------------------
; Connects source voltage to ADC (resistors) (12VDC)
ConnectAN0:
			BSF	RAMportB,_VC
			GOTO	UpdatePortB
;--------------------------------------------------------------------
; Disconnects ADC resistors from source voltage (12VDC)
DisconnectAN0:
			BCF	RAMportB,_VC
			GOTO	UpdatePortB

;--------------------------------------------------------------------
; set ME charge voltage (+5V DC)
ME_ChargeOn:
			BSF	RAMportA,_ME_ChargeEnable
			GOTO	UpdatePortA
;--------------------------------------------------------------------
; turn off ME charge voltage (+5V DC)
ME_ChargeOff:
			BCF	RAMportA,_ME_ChargeEnable
			GOTO	UpdatePortA
;--------------------------------------------------------------------
UpdateBlueLED_Init:
			RCALL	SetLED_OnTimeout
			RCALL	ClearElapsedTime
			RETURN

;--------------------------------------------------------------------
UpdateBlueLED:
			RCALL	IncElapsedTime
			RCALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ToggleBlueLED
			RETURN
;--------------------------------------------------------------------
ToggleBlueLED:
			RCALL	ClearElapsedTime
			BTG	RAMportA,_NotBlueLED

			BTFSC	RAMportA,_NotBlueLED
			RCALL	SetLED_OffTimeout
			BTFSS	RAMportA,_NotBlueLED
			CALL	SetLED_OnTimeout
			GOTO	UpdatePortA
;--------------------------------------------------------------------
BlueLEDon:
			BCF	RAMportA,_NotBlueLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
BlueLEDoff:
			BSF	RAMportA,_NotBlueLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;#include		"timeout.asm"
;--------------------------------------------------------------------
_LED_OffTimeout		EQU	D'1000'		;
_LED_OffTimeoutG		EQU	D'2'
SetLED_OffTimeout:
			MOVLW	_LED_OffTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OffTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OffTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_OnTimeout		EQU	D'1000'		;
_LED_OnTimeoutG		EQU	D'0'
SetLED_OnTimeout:
			MOVLW	_LED_OnTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OnTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OnTimeout
			MOVWF	TimeoutL
			RETURN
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
			BRA	$+_NEXT_CMD_REL
			GOTO	Timeout
TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
TE_ExitG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
TE_Exit01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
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

; end of timeout.asm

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
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
StartupOkFlashLED:
			RCALL	ShortFlash
			RCALL	ShortFlash
			RETURN
;--------------------------------------------------------------------
StartupErrorFlashLED:
			RCALL	LongFlash
			RCALL	ShortFlash
			RCALL	ShortFlash
			RCALL	ShortFlash
			RETURN

;--------------------------------------------------------------------
ShortFlash:
			RCALL	BlueLEDon
			RCALL	Delay200ms
			RCALL	BlueLEDoff
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
LongFlash:
			RCALL	BlueLEDon
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	BlueLEDoff
			RCALL	Delay200ms
			RCALL	Delay200ms
			RETURN

;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			GOTO	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			BRA	PowerupDelayLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
#if CLOCK==D'7372800'
; 9216 commands
			MOVLW	D'230'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay5msLoop		; *40

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	ERROR
#endif
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
; initialize PORTA
				MOVLW	(1<<_NotBlueLED)
				MOVWF	PORTA
; select AN0 as analogue input
; CHS2=0, CHS1=0, CHS0=0
; Fosc/8
; ADCS2=0,ADCS1=0,ADCS0=1
; Enable ADC
; ADON=1
				MOVLW	(1<<ADON)|(1<<ADCS0)
				MOVWF	ADCON0
; right justified result
; ADFM=1
; AN0, AN1 - analogue inputs, AN3=Vref+, AN2=Vref-
; PCFG3=1,PCFG2=1,PCFG1=0,PCFG0=1
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
				MOVWF	ADCON1
				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				MOVLW	_Init_B
				MOVWF	TRISB
; initialize PORTC
				MOVLW	_Init_C
				MOVWF	TRISC

				RETURN

#if 0
;--------------------------------------------------------------------
; Program memory write routine
			MOVLW D'64 ; number of bytes in erase block
			MOVWF COUNTER
			MOVLW BUFFER_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW BUFFER_ADDR_LOW
			MOVWF FSR0L
			MOVLW CODE_ADDR_UPPER ; Load TBLPTR with the base
			MOVWF TBLPTRU ; address of the memory block
			MOVLW CODE_ADDR_HIGH
			MOVWF TBLPTRH
			MOVLW CODE_ADDR_LOW
			MOVWF TBLPTRL
READ_BLOCK:
			TBLRD*+ ; read into TABLAT, and inc
			MOVF TABLAT, W ; get data
			MOVWF POSTINC0 ; store data
			DECFSZ COUNTER ; done?
			BRA READ_BLOCK ; repeat
			MODIFY_WORD
			MOVLW DATA_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW DATA_ADDR_LOW
			MOVWF FSR0L
			MOVLW NEW_DATA_LOW ; update buffer word
			MOVWF POSTINC0
			MOVLW NEW_DATA_HIGH
			MOVWF INDF0
ERASE_BLOCK:
			MOVLW CODE_ADDR_UPPER ; load TBLPTR with the base
			MOVWF TBLPTRU ; address of the memory block
			MOVLW CODE_ADDR_HIGH
			MOVWF TBLPTRH
			MOVLW CODE_ADDR_LOW
			MOVWF TBLPTRL
			BSF EECON1,EEPGD ; point to FLASH program memory
			BCF EECON1,CFGS ; access FLASH program memory
			BSF EECON1,WREN ; enable write to memory
			BSF EECON1,FREE ; enable Row Erase operation
			BCF INTCON,GIE ; disable interrupts
			MOVLW 55h
			MOVWF EECON2 ; write 55h
			MOVLW AAh
			MOVWF EECON2 ; write AAh
			BSF EECON1,WR ; start erase (CPU stall)
			BSF INTCON,GIE ; re-enable interrupts
			TBLRD*- ; dummy read decrement
WRITE_BUFFER_BACK:
			MOVLW 8 ; number of write buffer groups of 8 bytes
			MOVWF COUNTER_HI
			MOVLW BUFFER_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW BUFFER_ADDR_LOW
			MOVWF FSR0L
PROGRAM_LOOP:
			MOVLW 8 ; number of bytes in holding register
			MOVWF COUNTER
WRITE_WORD_TO_HREGS:
			MOVF POSTINC0, W ; get low byte of buffer data
			MOVWF TABLAT ; present data to table latch
			TBLWT+* ; write data, perform a short write
			; to internal TBLWT holding register.
			DECFSZ COUNTER ; loop until buffers are full
			BRA WRITE_WORD_TO_HREGS
PROGRAM_MEMORY
			BSF EECON1,EEPGD ; point to FLASH program memory
			BCF EECON1,CFGS ; access FLASH program memory
			BSF EECON1,WREN ; enable write to memory
			BCF INTCON,GIE ; disable interrupts
			MOVLW 55h
			MOVWF EECON2 ; write 55h
			MOVLW AAh
			MOVWF EECON2 ; write AAh
			BSF EECON1,WR ; start program (CPU stall)
			BSF INTCON,GIE ; re-enable interrupts
			DECFSZ COUNTER_HI ; loop until done
			BRA PROGRAM_LOOP
			BCF EECON1,WREN ; disable write to memory
#endif
;--------------------------------------------------------------------
				END

