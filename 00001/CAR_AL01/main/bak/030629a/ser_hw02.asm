; Updated: 2003-0628
;--------------------------------------------------------------------
; Hardware-controlled serial communication routines
; RX/TX buffering (FIFO)
;--------------------------------------------------------------------
; supported on PIC18F252
; Status: initial

#if !PIC18F252
	ERROR	"Unsupported PIC"
#endif

#if CLOCK !=D'7372800'
	ERROR	"Unsupported CLOCK value"
#endif

#define BAUD_RATE	D'19200'

; calculate SPBRG value = ((CLOCK/BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
#define SPBRG_VALUE	D'23'

;--------------------------------------------------------------------
; Routines:

; for sending
; InitSerialTX
; RX_TX
; TX_QeueLength

;  CheckTX_Status
;  SendByte

; for sending
; InitSerialTX
; RX_TX
; GetByteFromRX_Queue
;  AddByteToRX_Queue
;  CheckRX_Status
;  ReceiveByte

; Memory used:
#if 0
RX_Buffer		EQU	0xA0
_RX_BufferLength	EQU	0xFF-RX_Buffer+1
TX_Buffer		EQU	0x50
_TX_BufferLength	EQU	0x6F-TX_Buffer+1
RX_ByteCounter		EQU	BASERAM+0x20
TX_ByteCounter		EQU	BASERAM+0x21
RX_DataPointer		EQU	BASERAM+0x22
TX_DataPointer		EQU	BASERAM+0x23
#endif
;Sample:
;	  	CALL	InitSerialTX
;		CALL	InitSerialRX

;		MOVLW	'U'
; 		CALL	SendByte
; Loop01:
;		CALL	CheckTX_Status
;		BTFSS	STATUS,Z
;		GOTO	Loop01

;LoopRX:	CALL	CheckRX_Status
;	 	MOVWF	temp
;		SUBLW	0xFF
;		BTFSC	STATUS,Z
;		GOTO	LoopRX		; data not ready
;		CALL	ReceiveByte
;
;--------------------------------------------------------------------
InitSerialTX:
; initialize SPBRG
		BSF	TXSTAF,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG
		BCF	TXSTA,SYNC	; async. mode
		BSF	TRISC, 6		; RC6
		BSF	TRISC, 7		; RC7

; enable async. serial port:
; RB1 as RX and RB2 as TX
		BSF	RCSTA,SPEN	
; if interrupts used
; set TXIE
#if 0
		BSF	PIE1,TXIE
#endif
		BCF	RCSTA,RX9	; select 8-bit reception
; enable transmission
; set TXEN
		BSF	TXSTA,TXEN
; init variables
		MOVLW	TX_Buffer
		MOVWF	TX_DataPointer
		CLRF	TX_ByteCounter
		RETURN

;--------------------------------------------------------------------
; sends/receives data
; out: zero flag is zet if RX/TX buffer overflow
RX_TX:
; check if we have something to send
		CALL	TX_QeueLength
; add received char to RX queue

; update pointer
		INCF	RX_DataPointer,f
		MOVLW	LOW	(RX_Buffer+_RX_BufferLength)	; *
		SUBWF	RX_DataPointer,w
		BTFSS	STATUS,C
		GOTO	RX_TX_03	; RX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	RX_Buffer
		MOVWF	RX_DataPointer
RX_TX_03:

		RETURN

;--------------------------------------------------------------------
; Return: W: number of bytes in TX queue
TX_QeueLength:
		MOVF	TX_ByteCounter,w
		RETURN

;--------------------------------------------------------------------
; Return: W: number of bytes in RX queue
RX_QeueLength:
		MOVF	RX_ByteCounter,w
		RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is zet if error (empty queue)
GetByteFromTX_Queue:
		CALL	TX_QeueLength
		BTFSS	STATUS,Z
		GOTO	GetByteFromTX_Queue01
; error (empty queue)
		MOVLW	0x00
		BSF	STATUS,Z
		GOTO	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

GetByteFromTX_QueueRet:
		RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToRX_Queue:
		MOVWF	temp
; check if we have available space in the RX queue
		CALL	RX_QeueLength
		SUBLW	_RX_BufferLength-1
		BTFSS	STATUS,C
		GOTO	AddByteToRX_QueueErr	; _RX_BufferLength-1<length
; calculate address
		MOVF	RX_DataPointer,w
		ADDWF	RX_ByteCounter,w
		MOVWF	FSR
; check buffer circle
		MOVLW	LOW	(RX_Buffer+_RX_BufferLength)	; *
		SUBWF	FSR,w
		BTFSS	STATUS,C
		GOTO	AddByteToRX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	_RX_BufferLength
		SUBWF	FSR,f
AddByteToRX_Queue02:
; place data there
		MOVF	temp,w
		MOVWF	INDF
; increment counter
		INCF	RX_ByteCounter,f
#if 0
; renge check - looks like it is not needed
#endif
		BCF	STATUS,Z	; ok
		RETURN
AddByteToRX_QueueErr:
		BSF	STATUS,Z
		RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is zet if error (empty queue)
GetByteFromRX_Queue:
; check if have something in the RX queue
		CALL	RX_QeueLength
		BTFSS	STATUS,Z
		GOTO	GetByteFromRX_Queue01
; error (empty queue)
GetByteFromRX_Error:
		MOVLW	0x00
		BSF	STATUS,Z
		GOTO	GetByteFromRX_QueueRet
GetByteFromRX_Queue01:
		MOVF	RX_DataPointer,w
		MOVWF	FSR
; check buffer circle
		MOVLW	LOW	(RX_Buffer+_RX_BufferLength)	; *
		SUBWF	FSR,w
		BTFSS	STATUS,C
		GOTO	GetByteFromRX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	_RX_BufferLength
		SUBWF	FSR,f
GetByteFromRX_Queue02:
; update Data pointer
; update pointer
		INCF	RX_DataPointer,f
		MOVLW	LOW	(RX_Buffer+_RX_BufferLength)	; *
		SUBWF	RX_DataPointer,w
		BTFSS	STATUS,C
		GOTO	GetByteFromRX_Queue03	; RX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	RX_Buffer
		MOVWF	RX_DataPointer
GetByteFromRX_Queue03:
; decrement counter
		DECF	RX_ByteCounter,f
#if 0
; range check - looks like it is not needed
		MOVLW	0xFF
		SUBWF	RX_ByteCounter,w
		BTFSC	STATUS,Z
		GOTO	GetByteFromRX_Error
#endif
; get current char
		MOVF	INDF,w
		BCF	STATUS,Z
GetByteFromRX_QueueRet:
		RETURN
		
#if 0
; get previous pointer
; update pointer
		DECF	RX_DataPointer,f
		MOVLW	LOW	RX_Buffer	; *
		SUBWF	RX_DataPointer,w
		BTFSC	STATUS,C
		GOTO	GetByteFromRX_Queue03	; RX_DataPointer>=
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	RX_Buffer+_RX_BufferLength-1
		MOVWF	RX_DataPointer
GetByteFromRX_Queue03:
#endif

;--------------------------------------------------------------------
; in: W: byte to send
SendByte:
; load data to the TXREG to start transmission
		MOVWF	TXREG
;		NOP
		RETURN

;--------------------------------------------------------------------
; out: zero flag is zet if data sent
; out: W: {0,1}
CheckTX_Status:
; check if TX register is empty (data sent)
; check Transmit Shift Register Status Bit (1 is TSR empty)
		ANDLW	0x00
		BTFSS	TXSTA,TRMT
		ADDLW	0x01
		RETURN

;--------------------------------------------------------------------
InitSerialRX:
; initialize SPBRG
		BSF	TXSTA,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG
		BCF	TXSTA,SYNC	; async. mode
		BSF	TRISC,6		; RC6
		BSF	TRISC,6		; RC7
; enable RB1 as RX and RB2 as TX
		BSF	RCSTA,SPEN	
; if interrupts used
; set RCIE
#if 0
		BSF	PIE1 & 0x7F,RCIE
#endif
		BCF	RCSTA,RX9	; select 8-bit reception
; enable reception
		BSF	RCSTA,CREN	;
; init variables
		MOVLW	RX_Buffer
		MOVWF	RX_DataPointer
		CLRF	RX_ByteCounter
		RETURN
;--------------------------------------------------------------------
; out:	W=0x00 - data received OK
;	W=0xFF - data not received
;	W=0x01..0xFE - error code
CheckRX_Status:
; check if USART receive buffer is full
; check USART receive interrupt flag bit
		ANDLW	0x00
		BTFSS	PIR1,RCIF	; 1 if buffer full
		ADDLW	0x01
		BTFSS	STATUS,Z
		GOTO	RX_DataNotReceived
; data received
; check for any errors
		MOVF	RCSTA,w
		ANDLW	(1<<FERR)|(1<<OERR)
		BTFSC	STATUS,Z
		GOTO	CheckRX_StatusOK
; generate error code
		MOVLW	0x00
		BTFSC	RCSTA,FERR
		IORLW	0x01
		BTFSC	RCSTA,OERR
		IORLW	0x02
		movwf	temp
; clear errors
		BCF	RCSTA,CREN	; to reset OERR condition
		BSF	RCSTA,CREN	;

		BCF	RCSTA,FERR
		BCF	RCSTA,OERR
		MOVF	temp,w
		RETURN			; W: error code
RX_DataNotReceived:
		RETLW	0xFF
CheckRX_StatusOK:
		RETLW	0x00

;--------------------------------------------------------------------
ReceiveByte:
; read USART receive buffer
		MOVF	RCREG,w
		RETURN
;--------------------------------------------------------------------
