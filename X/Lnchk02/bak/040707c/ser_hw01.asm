;--------------------------------------------------------------------
; Hardware-controlled serial communication routines
; RX/TX buffering (FIFO)
;--------------------------------------------------------------------
; supported on PIC16F628

;#if !PIC16F628
;	ERROR	"Unsupported PIC"
;#endif

#if CLOCK !=D'11059200'
	ERROR	"Unsupported CLOCK value"
#endif

#define BAUD_RATE	D'9600'

; calculate SPBRG value = ((CLOCK/BAUD_RATE)/16)-1
; considering BRGH=1

; Example: 7372800/19200/16-1=23
#define SPBRG_VALUE	CLOCK/BAUD_RATE/D'16'-1

;--------------------------------------------------------------------
; Routines:

; InitHW_SerialTX_RX

; for sending
; RX_TX
; TX_QeueLength

;  CheckTX_Status
;  SendByte

; for sending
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
InitHW_SerialTX_RX:
; initialize SPBRG
		BSF	STATUS,RP0	; page 1
		BSF	TXSTA & 0x7F,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG & 0x7F
; enable async. serial port:
; RC7 as RX and RC6 as TX
		BCF	TXSTA & 0x7F,SYNC	; async. mode
		BSF	TRISC & 0x7F,_TTX	; RB6
		BSF	TRISC & 0x7F,_TRX	; RB7
		BCF	STATUS,RP0	; page 0

; set serial port enable bit (configures port bits as serial RX/TX)
		BSF	RCSTA,SPEN	
; if interrupts used
; set RCIE
#if HW_RX_INTERRUPT
; hardware interrupts
	BSF	STATUS,RP0
		BSF	PIE1,RCIE
	BCF	STATUS,RP0
		BSF	INTCON,PEIE
; set high priority
;		BSF	IPR1,RCIP
#else
		BCF	PIE1,RCIE
		BCF	INTCON,PEIE
#endif
; enable reception (Continuous Receive Enable bit)
		BSF	RCSTA,CREN	;

; init variables
		MOVLW	TX_DataBuffer
		MOVWF	TX_DataPointer
		CLRF	TX_ByteCounter

		MOVLW	RX_DataBuffer
		MOVWF	RX_DataPointer
		CLRF	RX_ByteCounter

; if interrupts used
; set TXIE
#if HW_TX_INTERRUPT
		BSF	INTCON,PEIE
		BSF	STATUS,RP0	; page 1
		BSF	PIE1 & 0x7F,TXIE
		BCF	STATUS,RP0	; page 0
#else
		BSF	STATUS,RP0	; page 1
		BCF	PIE1 & 0x7F,TXIE
		BCF	STATUS,RP0	; page 0
#endif
		BCF	RCSTA,RX9	; select 8-bit reception
; enable transmission
; set TXEN
		BSF	STATUS,RP0	; page 1
		BSF	TXSTA & 0x7F,TXEN
		BCF	STATUS,RP0	; page 0

		RETURN

;--------------------------------------------------------------------
DisableHW_RX_TX:
; clear serial port enable bit (configures port bits as serial RX/TX)
;		BCF	RCSTA,SPEN	

		BCF	INTCON,PEIE
#if HW_RX_INTERRUPT
; hardware interrupts
		BSF	STATUS,RP0
		BCF	PIE1,RCIE
		BCF	STATUS,RP0
; clear	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		MOVF	RCREG,w
#endif
#if HW_TX_INTERRUPT
; hardware interrupts
		BSF	STATUS,RP0
		BCF	PIE1,TXIE
		BCF	STATUS,RP0
#endif
			RETURN

;--------------------------------------------------------------------
; used memory: ReceivedByte
; mod: Flag
; calls PutByteToRX_Queue if needed
RX_IntHandle:
#if HW_RX_INTERRUPT
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		GOTO	iRX_DataNotReceived
; data received
		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
	MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			CALL	iPutByteToRX_Queue
			BTFSC	STATUS,Z
			GOTO	iRX_Overflow
		BTFSC	Flag,_RX_Error
		GOTO	iRX_TX_Error
iRX_DataNotReceived:
; reset flag
		BCF	Flag,_RX_Performance
			BCF	STATUS,Z
			MOVLW	0xFF
			GOTO	IntHandle01C
iRX_Overflow:
		MOVLW	_iRX_QueueOverflow
		GOTO	CriticalError		;	CriticalErrorNQT
;			GOTO	iRX_TX_Error
#endif
iRX_TX_Error:
			BSF	STATUS,Z
; RET
			MOVLW	0x00
			GOTO	IntHandle01C
;--------------------------------------------------------------------
; sends/receives data
; out: zero flag is zet if RX/TX buffer overflow
RX_TX:
#if 1
; check if we have something to send
		CALL	TX_QueueStatus
		BTFSC	STATUS,Z
		GOTO	RX_TX_NothingToSend	; empty queue
; send current byte from TX_Queue if we can
			CALL	HW_SerialCheckTX_Status
			BTFSS	STATUS,Z
			GOTO	RX_TX_01	; previous data in TXREG still not sent
; data sent
			CALL	GetByteFromTX_Queue
			BTFSS	STATUS,Z
			GOTO	RX_TX_00
; should never happen
		MOVLW	_RX_TX_ShouldNeverHappenError
		GOTO	CriticalError		;	CriticalErrorNQT
RX_TX_00:	
;			CALL	HW_SerialSendByte
		MOVWF	TXREG
			GOTO	RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif

#if !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		GOTO	RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
		BTFSS	Flag,_RX_Performance
		GOTO	RX_TX_01ss
		MOVLW	_RX_PossibleDataLoss
		CALL	CriticalError
RX_TX_01ss:
		BSF	Flag,_RX_Performance

		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
;		CALL	HW_SerialReceiveByte
	MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			CALL	PutByteToRX_Queue	;
			BTFSC	STATUS,Z
			GOTO	RX_TX_Error
		BTFSC	Flag,_RX_Error
		GOTO	RX_TX_Error
RX_DataNotReceived:
; reset flag
		BCF	Flag,_RX_Performance
#else
; nothing is done here - ISR is used
#endif
; result is OK
			BCF	STATUS,Z
			RETLW	0x01
RX_TX_Error:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
			MOVWF	TXREG
			RETURN
#if 1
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
#endif

;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
			ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;			BTFSS	TXSTA,TRMT

			BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
			ADDLW	0x01
			RETURN

#if 0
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
#endif

;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
HW_SerialReceiveByte:
; read USART receive buffer
			MOVF	RCREG,w
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX_QueueStatus:
			MOVF	TX_ByteCounter,w
			RETURN

;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToTX_Queue:
; keep WREG
			MOVWF	QTX_KeepWREG
; check integrity
			CALL	ChkTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
			MOVLW	_TX_DataBufferLength
			SUBWF	TX_ByteCounter,w
			BTFSC	STATUS,C
			GOTO	PutByteToTX_QueueFullErr		; queue is full
PutByteToTX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
			MOVF	TX_DataPointer,w
			ADDWF	TX_ByteCounter,w
			MOVWF	FSR
; check if location exceeds right border then count from the beginning
			MOVF	FSR,w
			SUBLW	TX_DataBufferEnd
PutByteToTX_Queue01a:
			BTFSC	STATUS,C
			GOTO	PutByteToTX_Queue02	; no correction needed
; select desired position from the beginning
#if 1
			MOVLW	_TX_DataBufferLength
			SUBWF	FSR,f
#else
			MOVLW	TX_DataBuffer
			MOVWF	FSR
#endif
PutByteToTX_Queue02:
; place data there
			MOVF	QTX_KeepWREG,w
			MOVWF	INDF
; increment counter
			INCF	TX_ByteCounter,f
#if 0
; range check - looks like it is not needed
#endif
			BCF	STATUS,Z	; ok
			GOTO	PutByteToTX_QueueRestW
PutByteToTX_QueueFullErr:
#if 1
; remove this later
;		MOVLW	_TX_QueueOverflowError
;		CALL	CriticalError
#endif
; queue overflow error
			BSF	STATUS,Z
PutByteToTX_QueueRestW:
			MOVF	QTX_KeepWREG,w
			RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
			MOVLW	TX_DataBuffer
			SUBWF	TX_DataPointer,w
ChkTX_DataPointerValidity01:
			BTFSS	STATUS,C
			GOTO	ChkTX_DataPointerValidityErr
;
			MOVF	TX_DataPointer,w
			SUBLW	TX_DataBufferEnd
ChkTX_DataPointerValidity02:
			BTFSS	STATUS,C
			GOTO	ChkTX_DataPointerValidityErr
; verify DataCounter
			MOVF	TX_ByteCounter,w
			SUBLW	_TX_DataBufferLength
ChkTX_DataPointerValidity03:
			BTFSS	STATUS,C
			GOTO	ChkTX_DataPointerValidityErr
; verified OK
			BCF	STATUS,Z
			RETLW	0xFF
ChkTX_DataPointerValidityErr:
; Unexpected condition
		MOVLW	_TX_PTR_IntegrityError
		GOTO	CriticalError
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX_Temp
GetByteFromTX_Queue:
; check integrity
			CALL	ChkTX_DataPointersIntegrity
; check if have something in the TX queue
			CALL	TX_QueueStatus
			BTFSS	STATUS,Z
			GOTO	GetByteFromTX_Queue01
; error (empty queue)
;GetByteFromTX_QueueEmptyError:
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

; get byte from current pointer and move pointer to the next location
			MOVF	TX_DataPointer,w
			MOVWF	FSR
			MOVF	INDF,w
			MOVWF	TX_Temp
			INCF	FSR,f
; check if location exceeds right border then count from the beginning
			MOVF	FSR,w
			SUBLW	TX_DataBufferEnd
GetByteFromTX_Queue01a:
			BTFSC	STATUS,C
		GOTO	GetByteFromTX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	TX_DataBuffer
			MOVWF	FSR
GetByteFromTX_Queue02:
; update pointer
			MOVF	FSR,w
			MOVWF	TX_DataPointer
; decrement counter
			DECF	TX_ByteCounter,f
; get current char from the queue
			MOVF	TX_Temp,w
			BCF	STATUS,Z
GetByteFromTX_QueueRet:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QueueStatus:
			MOVF	RX_ByteCounter,w
			RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX_Queue:
; keep WREG
			MOVWF	RXQ_Temp
; check integrity
			CALL	ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
			MOVLW	_RX_DataBufferLength
			SUBWF	RX_ByteCounter,w
			BTFSC	STATUS,Z
			GOTO	iPutByteToRX_QueueFullErr		; queue is full
iPutByteToRX_Queue01:
; we have free space in buffer
; calculate address of "last free" location
			MOVF	RX_DataPointer,w
			ADDWF	RX_ByteCounter,w
			MOVWF	FSR
; check if location exceeds right border then count from the beginning
			MOVF	FSR,w
			SUBLW	RX_DataBufferEnd
iPutByteToRX_Queue01a:
			BTFSC	STATUS,C
			GOTO	iPutByteToRX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	_RX_DataBufferLength
			SUBWF	FSR,f
iPutByteToRX_Queue02:
; place data there
			MOVF	RXQ_Temp,w
			MOVWF	INDF
; increment counter
			INCF	RX_ByteCounter,f
; Result is OK
			BCF	STATUS,Z
			GOTO	iPutByteToRX_QueueRestW
iPutByteToRX_QueueFullErr:
#if 1
; remove this later
;	MOVLW	_RX_QueueOverflowError
;	CALL	CriticalError
#endif
; Queue overflow
			BSF	STATUS,Z
; Restore W
iPutByteToRX_QueueRestW:
			MOVF	RXQ_Temp,w
			RETURN
#if 1
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
PutByteToRX_Queue:
; keep WREG
			MOVWF	RXQ_Temp
; check integrity
			CALL	ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
			MOVLW	_RX_DataBufferLength
			SUBWF	RX_ByteCounter,w
			BTFSC	STATUS,Z
			GOTO	PutByteToRX_QueueFullErr		; queue is full
PutByteToRX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
			MOVF	RX_DataPointer,w
			ADDWF	RX_ByteCounter,w
			MOVWF	FSR
; check if location exceeds right border then count from the beginning
			MOVF	FSR,w
			SUBLW	RX_DataBufferEnd
PutByteToRX_Queue01a:
			BTFSC	STATUS,C
			GOTO	PutByteToRX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	_RX_DataBufferLength
			SUBWF	FSR,f
PutByteToRX_Queue02:
; place data there
			MOVF	RXQ_Temp,w
			MOVWF	INDF
; increment counter
			INCF	RX_ByteCounter,f
; Result is OK
			GOTO	PutByteToRX_QueueOk
PutByteToRX_QueueFullErr:
#if 1
; remove this later
;	MOVLW	_RX_QueueOverflowError
;	CALL	CriticalError
#endif
; Queue overflow
			MOVF	RXQ_Temp,w
			BSF	STATUS,Z
			RETURN
; Restore W
PutByteToRX_QueueOk:
			MOVF	RXQ_Temp,w
			BCF	STATUS,Z
			RETURN
#endif
;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
		MOVLW	RX_DataBuffer
		SUBWF	RX_DataPointer,w
		BTFSS	STATUS,C
		GOTO	ChkRX_DataPointerValidityErr
;
		MOVF	RX_DataPointer,w
		SUBLW	RX_DataBufferEnd
		BTFSS	STATUS,C
		GOTO	ChkRX_DataPointerValidityErr
; verify DataCounter
		MOVF	RX_ByteCounter,w
		SUBLW	_RX_DataBufferLength
		BTFSS	STATUS,C
		GOTO	ChkRX_DataPointerValidityErr
; verified OK
		BCF	STATUS,Z
		RETLW	0xFF
ChkRX_DataPointerValidityErr:
	MOVLW	_RX_PTR_IntegrityError
	GOTO	CriticalError
;		BSF	STATUS,Z
;		RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; in/out: RX_DataPointerH, RX_DataPointerL, RX_ByteCounterH, RX_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX_Queue:
; check integrity
		CALL	ChkRX_DataPointersIntegrity
; check if have something in the RX queue
		CALL	RX_QueueStatus
		BTFSS	STATUS,Z
		GOTO	GetByteFromRX_Queue01
; error (empty queue)
;GetByteFromRX_QueueEmptyError:
		MOVLW	0x00
		BSF	STATUS,Z
		GOTO	GetByteFromRX_QueueRet
GetByteFromRX_Queue01:

; get byte from current pointer and move pointer to the next location
		MOVF	RX_DataPointer,w
		MOVWF	FSR
		MOVF	INDF,W
		INCF	FSR,f
		MOVWF	temp
; check if location exceeds right border then count from the beginning
		MOVF	FSR,w
		SUBLW	RX_DataBufferEnd
		BTFSC	STATUS,C
		GOTO	GetByteFromRX_Queue02	; no correction needed
; select desired position from the beginning
		MOVLW	RX_DataBuffer
		MOVWF	FSR
GetByteFromRX_Queue02:
; update pointer
		MOVF	FSR,w
		MOVWF	RX_DataPointer
; decrement counter
		DECF	RX_ByteCounter,f
; get current char
		MOVF	temp,w
		BCF	STATUS,Z
GetByteFromRX_QueueRet:
		RETURN
