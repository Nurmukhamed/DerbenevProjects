; SAMPLE (buffered TX communications)
; supported values: D'4000000', D'7372800', D'9216000'
;#define CLOCK D'4000000'
;#define PIC18F252	1

;#if PIC18F252
;#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
;#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
;#endif

#if USE_PLL
#define	_BAUD_RATE	D'14400'
#else
#define	_BAUD_RATE	D'57600'
#endif
; supported values: 9600, 14400, 57600 (only for 7372800)

; Software communication Routines:
; 2003-0712

; InitSerial
; T_GetByteFromTerm
; T_GetChar
; T_SendChar
; CheckT_RX_Status

; used RAM locations
#if 0
TempChar		EQU	BASERAM+0x01
RX_TempChar		EQU	BASERAM+0x02
temp			EQU	BASERAM+0x03
TimeoutG		EQU	BASERAM+0x04
TimeoutH		EQU	BASERAM+0x05
TimeoutL		EQU	BASERAM+0x06
TTX_DataPointerH	EQU	BASERAM+0x06
TTX_DataPointerL	EQU	BASERAM+0x07
TTX_DataCounterH	EQU	BASERAM+0x08
TTX_DataCounterL	EQU	BASERAM+0x09
#endif

;--------------------------------------------------------------------
; For communication routines

;#define 		PARITY	0

;#define			RX_PORT		PORTC
;#define			_RX_BIT		_TRX
;#define			TX_PORT		PORTC
;#define			TX_PORT_MEM	LATC
;#define			_TX_BIT		_TTX

; 0 is for MAX232
;#define 		T_TX_INVERTED	0
;#define 		T_RX_INVERTED	0

;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
_Timeout		EQU	0xFFFF	; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_TimeoutG		EQU	0xFF	; 
GetByteFromTerm:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromTerm01:
			CLRWDT
#if T_RX_INVERTED
			BTFSC	RX_PORT,_RX_BIT
#else
			BTFSS	RX_PORT,_RX_BIT
#endif
			BRA	GetByteFromTerm03
; still no data
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			BRA	GetByteFromTerm01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			BRA	GetByteFromTerm01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			BRA	GetByteFromTerm01	; continue waiting
; timeout expired
			BSF	STATUS,Z
			BRA	GetByteFromTermFin
GetByteFromTerm03:
; get data
			RCALL	T_GetChar_
GetChar_Ret:
			BCF	STATUS,Z
;			BRA	GetByteFromTermFin
GetByteFromTermFin:
			RETURN

;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			BSF	STATUS,Z
#if T_RX_INVERTED
			BTFSC	RX_PORT,_RX_BIT
#else
			BTFSS	RX_PORT,_RX_BIT
#endif
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; 
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			CLRWDT				; if needed
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BRA	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			RCALL	RS232_Delay
; check RX line
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BRA	T_RX_Error_
			RCALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,0
			RCALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,1
			RCALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,2
			RCALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,3
			RCALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,4
			RCALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,5
			RCALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,6
			RCALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BSF	RX_TempChar,7
			RCALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	RX_PORT,_RX_BIT
#else
			BTFSC	RX_PORT,_RX_BIT
#endif
			BCF	Flag,_Parity
			RCALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	RX_PORT,_RX_BIT
#else
			BTFSS	RX_PORT,_RX_BIT
#endif
			BRA	T_RX_Error_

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
			BRA	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
RS232_Delay:	; h-6 commands here (incl. CALL)
#if CLOCK==D'9216000'
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS232_Delay01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay01	;
			NOP		;

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
#if CLOCK==D'7372800'
#if _BAUD_RATE==D'9600'

; half period = 96 commands
			MOVLW	.8
			MOVWF	temp
RS232_Delay01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay01	;
			NOP		;
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'14400'
			MOVLW	.5
			MOVWF	temp
RS232_Delay01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay01	;
			NOP		;
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'57600'
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
	ERROR	"unsupported BAUD_RATE"
#endif
#endif
#endif
#else
#if CLOCK==D'4000000'
; half period ~= 52 commands
			MOVLW	.4
			MOVWF	temp
RS232_Delay01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay01	;
			NOP		;
#else
	Error "Different Clock Speed"
#endif
#endif
#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	RS232_Delay2
;--------------------------------------------------------------------
RS232_Delay2T:
RS232_Delay2:		; p-10 commands here
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; period == 240 commands
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay2_01	;
			NOP		;

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
#if CLOCK==D'7372800'
#if _BAUD_RATE==D'9600'
; period == 192 commands
			MOVLW	.17
			MOVWF	temp
RS232_Delay2_01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay2_01	;
			NOP		;

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'14400'
; period=128
			MOVLW	.11
			MOVWF	temp
RS232_Delay2_01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay2_01	; *10
			NOP		;
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
#if _BAUD_RATE==D'57600'
; period=32
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
	ERROR	"unsupported BAUD_RATE"
#endif
#endif
#endif
#else
#if CLOCK==D'4000000'
; period == 102 commands
			MOVLW	.8
			MOVWF	temp
RS232_Delay2_01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP		; 1
			DECFSZ	temp,f	; 3
			BRA	RS232_Delay2_01	;
			NOP		;

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
#else
	Error "Different Clock Speed"
#endif
#endif
#endif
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
			RCALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			RCALL	T_TX_Out_
#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			RCALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			RCALL	T_TX_Out_
; to avoid false alarms when send several chars in sequence
			MOVLW	0x01
			BCF	STATUS,Z
			RCALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
			BCF	TX_PORT_MEM,_TX_BIT
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			BSF	TX_PORT_MEM,_TX_BIT
			MOVF	TX_PORT_MEM,w
			MOVWF	TX_PORT
			NOP
			BRA	RS232_Delay2T

;--------------------------------------------------------------------
InitSerial:
#if T_TX_INVERTED
			MOVLW	(1<<_TTX)^0xFF
			ANDWF	TX_PORT_MEM,f
#else
			MOVLW	1<<_TTX
			IORWF	TX_PORT_MEM,f
#endif
			MOVWF	TX_PORT

; init variables
		MOVLW	HIGH	TTX_DataBuffer
		MOVWF	TTX_DataPointerH
		MOVLW	LOW	TTX_DataBuffer
		MOVWF	TTX_DataPointerL
;
		CLRF	TTX_ByteCounterH
		CLRF	TTX_ByteCounterL

			RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToTTX_Queue:
		MOVWF	temp
; check if we have available space in the TTX queue
		MOVF	TTX_ByteCounterH,w
		SUBLW	HIGH	(_TTX_DataBufferLength-1)
		BTFSS	STATUS,Z
		BRA	Add_QTT01
		MOVF	TTX_ByteCounterL,w
		SUBLW	LOW	(_TTX_DataBufferLength-1)
Add_QTT01:
		BTFSS	STATUS,C
		BRA	AddByteToTTX_QueueErr	; _TTX_BufferLength-1<length
; calculate address
		MOVF	TTX_DataPointerL,w
		ADDWF	TTX_ByteCounterL,w
		MOVWF	FSR2L
		MOVF	TTX_DataPointerH,w
		ADDWFC	TTX_ByteCounterH,w
		MOVWF	FSR2H
; check buffer circle
		MOVLW	HIGH	(TTX_DataBuffer+_TTX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		BRA	Add_QTT02
		MOVLW	LOW	(TTX_DataBuffer+_TTX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_QTT02:
		BTFSS	STATUS,C
		BRA	AddByteToTTX_Queue02	; FSR<TTX_Buffer+_TTX_BufferLength
; select desired position
		MOVLW	LOW	_TTX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_TTX_DataBufferLength
		SUBWFB	FSR2H,f
AddByteToTTX_Queue02:
; place data there
		MOVF	temp,w
		MOVWF	INDF2
; increment counter
		INCF	TTX_ByteCounterL,f
		BTFSC	STATUS,Z
		INCF	TTX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
		MOVF	temp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToTTX_QueueErr:
		MOVF	temp,w
		BSF	STATUS,Z
		RETLW	0x00

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromTTX_Queue:
; check if have something in the TX queue
		RCALL	TTX_QueueStatus
		BTFSS	STATUS,Z
		BRA	GetByteFromTTX_Queue01
; error (empty queue)
GetByteFromTTX_Error:
		MOVLW	0x00
		BSF	STATUS,Z
		BRA	GetByteFromTTX_QueueRet
GetByteFromTTX_Queue01:
		MOVF	TTX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	TTX_DataPointerL,w
		MOVWF	FSR2L
; check buffer circle
		MOVLW	HIGH	(TTX_DataBuffer+_TTX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		BRA	ChkTTX01
		MOVLW	LOW	(TTX_DataBuffer+_TTX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkTTX01:
		BTFSS	STATUS,C
		BRA	GetByteFromTTX_Queue02	; FSR<(TTX_Buffer+_TTX_BufferLength)
; select desired position
		MOVLW	LOW	_TTX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_TTX_DataBufferLength
		SUBWFB	FSR2H,f
GetByteFromTTX_Queue02:
; update Data pointer
; update pointer
		INCF	TTX_DataPointerL,f
		BTFSC	STATUS,Z
		INCF	TTX_DataPointerH,f
		
		MOVLW	HIGH	(TTX_DataBuffer+_TTX_DataBufferLength)	; *
		SUBWF	TTX_DataPointerH,w
		BTFSS	STATUS,Z
		BRA	ChkTTX02
		MOVLW	LOW	(TTX_DataBuffer+_TTX_DataBufferLength)	; *
		SUBWF	TTX_DataPointerL,w
ChkTTX02:
		BTFSS	STATUS,C
		BRA	GetByteFromTTX_Queue03	; TTX_DataPointer<
; set TTX_DataPointer to the beginning of the RX buffer
		MOVLW	HIGH	TTX_DataBuffer
		MOVWF	TTX_DataPointerH
		MOVLW	LOW	TTX_DataBuffer
		MOVWF	TTX_DataPointerL
GetByteFromTTX_Queue03:
; decrement counter
		DECF	TTX_ByteCounterL,f
		MOVLW	0xFF
		SUBWF	TTX_ByteCounterL,w
		BTFSC	STATUS,Z
		DECF	TTX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
		MOVLW	0xFF
		SUBWF	TTX_ByteCounterH,w
		BTFSS	STATUS,Z
		BRA	GetByteFromTTX_Ok
		MOVLW	0xFF
		SUBWF	TTX_ByteCounterL,w
		BTFSC	STATUS,Z
		BRA	GetByteFromTTX_Error
GetByteFromTTX_Ok:
#endif
; get current char
		MOVF	INDF2,w
		BCF	STATUS,Z
GetByteFromTTX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TTX_QueueStatus:
		MOVF	TTX_ByteCounterH,w
		IORWF	TTX_ByteCounterL,w
		RETURN

;--------------------------------------------------------------------
TTX_SendProcess:
; check if we have something to send
			RCALL	TTX_QueueStatus
			BZ	TTX_NothingToSend
; send current byte from TTX_Queue if we can
			RCALL	GetByteFromTTX_Queue
			BZ	TTX_SendProcessErr01	; empty queue
		BTFSC	AlarmFlags,_DoNotDisableInterrupts
		BRA	TTX_SendProcessRet
		CALL	DisableInterrupts
			CALL	T_SendChar
		CALL	EnableInterrupts
TTX_SendProcessErr01:
			BRA	TTX_SendProcessRet
TTX_NothingToSend:
TTX_SendProcessRet:
			RETURN
