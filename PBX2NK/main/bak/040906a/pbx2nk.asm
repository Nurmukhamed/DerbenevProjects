; Date: 2004-0905
;------- Project 'PBX2NK main part' -------
; Status: initial
; Schema: N/A yet

#define CLOCK	D'7372800'
#define	PIC18F252	1

#define HW_RX_INTERRUPT	1
#define HW_TX_INTERRUPT	0

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H

;__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_27_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
;	__CONFIG	_CONFIG2H, _WDT_OFF_2H & _WDTPS_128_2H
; enable PWM on RB3
	__CONFIG	_CONFIG3H, _CCP2MX_OFF_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
;	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_ON_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;	__CONFIG	_CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

	__CONFIG	_CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H
	__CONFIG	_CONFIG7H, _EBTRB_ON_7H
; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

;--------------------------------------------------------------------

			ORG	0000h
			GOTO	StartBoot

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

			ORG	0x0008

			GOTO	Start_0x0500+_NEXT_CMD
;			bra	HighInt		; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

			ORG	0x0018
			GOTO	Start_0x0500+_NEXT_CMD*2
;--------------------------------------------------------------------
#if 0
IntHandleLow:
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
#endif

;--------------------------------------------------------------------
StartBoot:
#include		"bootldr.asm"
			GOTO	Start_0x0500
			FILL	(RESET), (Start_0x0500-$)
;--------------------------------------------------------------------
; Bootloader:
			ORG	0x0500
Start_0x0500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	IntHandleLow	; not used - should never occur
;--------------------------------------------------------------------
IntHandle:
; the following three lines needed when used priority interrupts
			MOVFF	STATUS,Int_KeepSTATUS	; save STATUS register
			MOVFF	WREG,Int_KeepWREG	; save working register
			MOVFF	BSR,Int_KeepBSR		; save BSR register

			MOVFF	PCLATU,Int_KeepPCLATU
			MOVFF	PCLATH,Int_KeepPCLATH

			MOVFF	FSR2H,Int_KeepFSR2H	; save FSR2
			MOVFF	FSR2L,Int_KeepFSR2L	;

			CLRF	PCLATU

; select RAM bank 0 for handling routines
			MOVLB	0x00

IntHandle01:
; check if we have RX interrupts enabled
			BTFSC	PIE1,RCIE
			GOTO	RX_IntHandle
IntHandle01C:
;IntHandle02:
;			GOTO	TX_IntHandle
;IntHandle02C:
; Restore registers
			MOVFF	Int_KeepFSR2L,FSR2L	; restore FSR
			MOVFF	Int_KeepFSR2H,FSR2H

			MOVFF	Int_KeepPCLATH,PCLATH
			MOVFF	Int_KeepPCLATU,PCLATU

			MOVFF	Int_KeepBSR,BSR		; restore BSR register
			MOVFF	Int_KeepWREG,WREG	; restore working register
			MOVFF	Int_KeepSTATUS,STATUS	; restore STATUS register
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
				MOVLB	0x00
				CLRF	INTCON
; reset control register
				BCF	RCON,IPEN	; Disable priority levels on interrupts (16CXXX Compatibility mode)

; right justified result
; ADFM=1
; AN0 - analogue input, AN3=Vref+, AN2=Vref-, others are digital i/o
; PCFG3=1,PCFG2=1,PCFG1=1,PCFG0=1
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
				MOVWF	ADCON1

; initialize PORTA
				CLRF	LATA
				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				CLRF	LATB
				MOVLW	_Init_B
				MOVWF	TRISB
; disable PWM1
				CLRF	CCP1CON
; initialize PORTC
				CLRF	LATC
				MOVLW	_Init_C
				MOVWF	TRISC

				RETURN
;--------------------------------------------------------------------
;#include		"ser_hw02.asm"
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'115200'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
; 7372800/115200/16-1=3
#define SPBRG_VALUE	D'3'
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
#if HW_RX_INTERRUPT
; hardware interrupts
		BSF	PIE1,RCIE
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
		BCF	Flag,_ME_RX_Performance

; if interrupts used
; set TXIE
#if HW_TX_INTERRUPT
; hardware interrupts
		BSF	PIE1,TXIE
		BSF	INTCON,PEIE
; set high priority
		BSF	IPR1,TXIP
#else
		BCF	PIE1,TXIE
#endif
; enable transmission
; set TXEN
		BSF	TXSTA,TXEN
		RETURN
;--------------------------------------------------------------------
DisableHW_RX_TX:
; clear serial port enable bit (configures port bits as serial RX/TX)
;		BCF	RCSTA,SPEN	

		BCF	INTCON,PEIE
#if HW_RX_INTERRUPT
; hardware interrupts
		BCF	PIE1,RCIE
; clear	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		MOVF	RCREG,w
#endif
#if HW_TX_INTERRUPT
; hardware interrupts
		BCF	PIE1,TXIE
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
		BRA	iRX_DataNotReceived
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
			RCALL	iPutByteToRX_Queue
			BZ	iRX_Overflow
		BTFSC	Flag,_RX_Error
		BRA	iRX_TX_Error
iRX_DataNotReceived:
; reset flag
		BCF	Flag,_ME_RX_Performance,ACCESS
			BCF	STATUS,Z
			MOVLW	0xFF
			GOTO	IntHandle01C
iRX_Overflow:
		CLRF	INTCON
		MOVLW	_iRX_QueueOverflow
		GOTO	CriticalErrorReboot		;
			BRA	iRX_TX_Error
#endif
iRX_TX_Error:
			BSF	STATUS,Z
; RET
			MOVLW	0x00
			GOTO	IntHandle01C
;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX_INTERRUPT not used
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX:
#if 1
; send using no interrupts
; check if we have something to send
			CALL	TX_QueueStatus
			BZ	RX_TX_NothingToSend	; empty queue
; send current byte from TX_Queue if we can
			CALL	HW_SerialCheckTX_Status
			BNZ	RX_TX_01	; previous data in TXREG still not sent
; data sent
			CALL	GetByteFromTX_Queue
			BNZ	RX_TX_00
; should never happen
		MOVLW	_RX_TX_ShouldNeverHappenError
		GOTO	CriticalErrorReboot		;	CriticalErrorNQT
			BRA	RX_TX_Error
RX_TX_00:
;			CALL	HW_SerialSendByte
			MOVWF	TXREG
;		BTFSC	TraceToTerminalFlag,_TraceME_CommandsFlag
;		CALL	QT_SendChar
			BRA	RX_TX_01
;RX_TX_Err01:
;			BRA	RX_TX_Error
;			BRA	RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif

#if !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
		BTFSS	Flag,_ME_RX_Performance
		BRA	RX_TX_01ss
		MOVLW	_ME_RX_PossibleDataLoss
		CALL	CriticalError
RX_TX_01ss:
		BSF	Flag,_ME_RX_Performance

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
			RCALL	PutByteToRX_Queue	;
			BZ	RX_TX_Err01
		BTFSC	Flag,_RX_Error
		BRA	RX_TX_Error
RX_DataNotReceived:
; reset flag
		BCF	Flag,_ME_RX_Performance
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
#if 0
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
			MOVWF	KeepW_Send
			RCALL	HW_SerialSendByte
HW_SerialSendByteW_01:
			RCALL	HW_SerialCheckTX_Status
			BNZ	HW_SerialSendByteW_01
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
			MOVF	TX_ByteCounterH,w
			IORWF	TX_ByteCounterL,w
			RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToTX_Queue:
; keep WREG
			MOVFF	WREG,QTX_KeepWREG
; check integrity
			RCALL	ChkTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
			MOVLW	HIGH	_TX_DataBufferLength
			SUBWF	TX_ByteCounterH,w
			BNZ	PutByteToTX_Queue01
			MOVLW	LOW	_TX_DataBufferLength
			SUBWF	TX_ByteCounterL,w
			BC	PutByteToTX_QueueFullErr		; queue is full
PutByteToTX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
			MOVF	TX_DataPointerL,w
			ADDWF	TX_ByteCounterL,w
			MOVWF	FSR2L
			MOVF	TX_DataPointerH,w
			ADDWFC	TX_ByteCounterH,w
			MOVWF	FSR2H
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	TX_DataBufferEnd
			BNZ	PutByteToTX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	TX_DataBufferEnd
PutByteToTX_Queue01a:
			BC	PutByteToTX_Queue02	; no correction needed
; select desired position from the beginning
#if 1
			MOVLW	LOW	_TX_DataBufferLength
			SUBWF	FSR2L,f
			MOVLW	HIGH	_TX_DataBufferLength
			SUBWFB	FSR2H,f
#else
			MOVLW	HIGH	TX_DataBuffer
			MOVWF	FSR2H
			MOVLW	LOW	TX_DataBuffer
			MOVWF	FSR2L
#endif
PutByteToTX_Queue02:
; place data there
			MOVFF	QTX_KeepWREG,INDF2
; increment counter
			INCF	TX_ByteCounterL,f
			BTFSC	STATUS,Z
			INCF	TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
			BCF	STATUS,Z	; ok
			BRA	PutByteToTX_QueueRestW
PutByteToTX_QueueFullErr:
#if 1
; remove this later
		MOVLW	_TX_QueueOverflowError
		CALL	CriticalErrorReboot
#endif
; queue overflow error
			BSF	STATUS,Z
PutByteToTX_QueueRestW:
			MOVFF	QTX_KeepWREG,WREG
			RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
			MOVLW	HIGH	TX_DataBuffer
			SUBWF	TX_DataPointerH,w
			BNZ	ChkTX_DataPointerValidity01
			MOVLW	LOW	TX_DataBuffer
			SUBWF	TX_DataPointerL,w
ChkTX_DataPointerValidity01:
			BNC	ChkTX_DataPointerValidityErr
;
			MOVF	TX_DataPointerH,w
			SUBLW	HIGH	TX_DataBufferEnd
			BNZ	ChkTX_DataPointerValidity02
			MOVF	TX_DataPointerL,w
			SUBLW	LOW	TX_DataBufferEnd
ChkTX_DataPointerValidity02:
			BNC	ChkTX_DataPointerValidityErr
; verify DataCounter
			MOVF	TX_ByteCounterH,w
			SUBLW	HIGH	_TX_DataBufferLength
			BNZ	ChkTX_DataPointerValidity03
			MOVF	TX_ByteCounterL,w
			SUBLW	LOW	_TX_DataBufferLength
ChkTX_DataPointerValidity03:
			BNC	ChkTX_DataPointerValidityErr
; verified OK
			BCF	STATUS,Z
			RETLW	0xFF
ChkTX_DataPointerValidityErr:
; Unexpected condition
		MOVLW	_TX_PTR_IntegrityError
		GOTO	CriticalErrorReboot
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX_Temp
GetByteFromTX_Queue:
; check integrity
			RCALL	ChkTX_DataPointersIntegrity
; check if have something in the TX queue
			CALL	TX_QueueStatus
			BNZ	GetByteFromTX_Queue01
; error (empty queue)
;GetByteFromTX_QueueEmptyError:
			MOVLW	0x00
			BSF	STATUS,Z
			BRA	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

; get byte from current pointer and move pointer to the next location
			MOVFF	TX_DataPointerL,FSR2L
			MOVFF	TX_DataPointerH,FSR2H
			MOVFF	POSTINC2,TX_Temp
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	TX_DataBufferEnd
			BNZ	GetByteFromTX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	TX_DataBufferEnd
GetByteFromTX_Queue01a:
		BC	GetByteFromTX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	HIGH	TX_DataBuffer
			MOVWF	FSR2H
			MOVLW	LOW	TX_DataBuffer
			MOVWF	FSR2L
GetByteFromTX_Queue02:
; update pointer
			MOVFF	FSR2L,TX_DataPointerL
			MOVFF	FSR2H,TX_DataPointerH
; decrement counter
			DECF	TX_ByteCounterL,f
			INFSNZ	TX_ByteCounterL,w
			DECF	TX_ByteCounterH,f
; get current char from the queue
			MOVFF	TX_Temp,WREG
			BCF	STATUS,Z
GetByteFromTX_QueueRet:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QueueStatus:
			MOVF	RX_ByteCounterH,w
			IORWF	RX_ByteCounterL,w
			RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX_Queue:
; keep WREG
			MOVFF	WREG,RXQ_Temp
; check integrity
			RCALL	ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWF	RX_ByteCounterH,w
			BNZ	iPutByteToRX_Queue01
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	RX_ByteCounterL,w
			BZ	iPutByteToRX_QueueFullErr		; queue is full
iPutByteToRX_Queue01:
; we have free space in buffer
; calculate address of "last free" location
			MOVF	RX_DataPointerL,w
			ADDWF	RX_ByteCounterL,w
			MOVWF	FSR2L
			MOVF	RX_DataPointerH,w
			ADDWFC	RX_ByteCounterH,w
			MOVWF	FSR2H
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	RX_DataBufferEnd
			BNZ	iPutByteToRX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	RX_DataBufferEnd
iPutByteToRX_Queue01a:
			BC	iPutByteToRX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	FSR2L,f
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWFB	FSR2H,f
iPutByteToRX_Queue02:
; place data there
			MOVFF	RXQ_Temp,INDF2
; increment counter
			INCF	RX_ByteCounterL,f
			BTFSC	STATUS,Z
			INCF	RX_ByteCounterH,f
; Result is OK
			BCF	STATUS,Z
			BRA	iPutByteToRX_QueueRestW
iPutByteToRX_QueueFullErr:
#if 1
; remove this later
	MOVLW	_RX_QueueOverflowError
	CALL	CriticalErrorReboot
#endif
; Queue overflow
			BSF	STATUS,Z
; Restore W
iPutByteToRX_QueueRestW:
			MOVFF	RXQ_Temp,WREG
			RETURN
#if 0
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
PutByteToRX_Queue:
; keep WREG
			MOVFF	WREG,RXQ_Temp
; check integrity
			RCALL	ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWF	RX_ByteCounterH,w
			BNZ	PutByteToRX_Queue01
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	RX_ByteCounterL,w
			BZ	PutByteToRX_QueueFullErr		; queue is full
PutByteToRX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
			MOVF	RX_DataPointerL,w
			ADDWF	RX_ByteCounterL,w
			MOVWF	FSR2L
			MOVF	RX_DataPointerH,w
			ADDWFC	RX_ByteCounterH,w
			MOVWF	FSR2H
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	RX_DataBufferEnd
			BNZ	PutByteToRX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	RX_DataBufferEnd
PutByteToRX_Queue01a:
			BC	PutByteToRX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	FSR2L,f
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWFB	FSR2H,f
PutByteToRX_Queue02:
; place data there
			MOVFF	RXQ_Temp,INDF2
; increment counter
			INCF	RX_ByteCounterL,f
			BTFSC	STATUS,Z
			INCF	RX_ByteCounterH,f
; Result is OK
			BCF	STATUS,Z
			BRA	PutByteToRX_QueueRestW
PutByteToRX_QueueFullErr:
#if 1
; remove this later
	MOVLW	_RX_QueueOverflowError
	CALL	CriticalErrorReboot
#endif
; Queue overflow
			BSF	STATUS,Z
; Restore W
PutByteToRX_QueueRestW:
			MOVFF	RXQ_Temp,WREG
			RETURN
#endif
;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
		MOVLW	HIGH	RX_DataBuffer
		SUBWF	RX_DataPointerH,w
		BNZ	ChkRX_DataPointerValidity01
		MOVLW	LOW	RX_DataBuffer
		SUBWF	RX_DataPointerL,w
ChkRX_DataPointerValidity01:
		BNC	ChkRX_DataPointerValidityErr
;
		MOVF	RX_DataPointerH,w
		SUBLW	HIGH	RX_DataBufferEnd
		BNZ	ChkRX_DataPointerValidity02
		MOVF	RX_DataPointerL,w
		SUBLW	LOW	RX_DataBufferEnd
ChkRX_DataPointerValidity02:
		BNC	ChkRX_DataPointerValidityErr
; verify DataCounter
		MOVF	RX_ByteCounterH,w
		SUBLW	HIGH	_RX_DataBufferLength
		BNZ	ChkRX_DataPointerValidity03
		MOVF	RX_ByteCounterL,w
		SUBLW	LOW	_RX_DataBufferLength
ChkRX_DataPointerValidity03:
		BNC	ChkRX_DataPointerValidityErr
; verified OK
		BCF	STATUS,Z
		RETLW	0xFF
ChkRX_DataPointerValidityErr:
	MOVLW	_RX_PTR_IntegrityError
	GOTO	CriticalErrorReboot
;		BSF	STATUS,Z
;		RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; in/out: RX_DataPointerH, RX_DataPointerL, RX_ByteCounterH, RX_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX_Queue:
; check integrity
		RCALL	ChkRX_DataPointersIntegrity
; check if have something in the RX queue
		CALL	RX_QueueStatus
		BNZ	GetByteFromRX_Queue01
; error (empty queue)
;GetByteFromRX_QueueEmptyError:
		MOVLW	0x00
		BSF	STATUS,Z
		BRA	GetByteFromRX_QueueRet
GetByteFromRX_Queue01:

; get byte from current pointer and move pointer to the next location
		MOVF	RX_DataPointerL,w
		MOVWF	FSR2L
		MOVF	RX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	POSTINC2,W
		MOVWF	temp
; check if location exceeds right border then count from the beginning
		MOVF	FSR2H,w
		SUBLW	HIGH	RX_DataBufferEnd
		BNZ	GetByteFromRX_Queue01a
		MOVF	FSR2L,w
		SUBLW	LOW	RX_DataBufferEnd
GetByteFromRX_Queue01a:
		BC	GetByteFromRX_Queue02	; no correction needed
; select desired position from the beginning
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	FSR2H
		MOVLW	LOW	RX_DataBuffer
		MOVWF	FSR2L
GetByteFromRX_Queue02:
; update pointer
		MOVF	FSR2H,w
		MOVWF	RX_DataPointerH
		MOVF	FSR2L,w
		MOVWF	RX_DataPointerL
; decrement counter
		DECF	RX_ByteCounterL,f
		INFSNZ	RX_ByteCounterL,w
		DECF	RX_ByteCounterH,f
; get current char
		MOVF	temp,w
		BCF	STATUS,Z
GetByteFromRX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; end of ser_hw02.asm

;--------------------------------------------------------------------
IntHandleLow:
			MOVLW	_UnexpectedInt0x18
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***

		RESET	;		GOTO	Start
;		RETFIE	FAST

;--------------------------------------------------------------------
; Main program
Start:
			MOVLB	0x00
;			CLRWDT
			CALL	PowerOnInit

#if 0
			CALL	InitHW_SerialTX_RX
			CALL	InitSerial
		MOVLW	D'01'
			CALL	SendCommandToME
#endif

#if !DEBUG
			CALL	PowerupDelay
;			CALL	T_ShowVersion
; check start type (power-on, stack error etc)
; and show result by flashing LED
;			CALL	CheckStartupType
#endif
WarmStart:
			CALL	BridgeDisconnect
			CALL	DetectTerminalActivityInit

			CALL	InitHW_SerialTX_RX
			CALL	InitSerial
			CALL	FBUS_VarInit
;--------------------------------------------------------------------
			CALL	EnableInterrupts

;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
			CLRWDT
;			CALL	ProcessME
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	TerminalMenu

			BRA	MainLoop

;--------------------------------------------------------------------
ProcessME_Init:
			BRA	SetME_InitState
;			RETURN
;--------------------------------------------------------------------
; ME process
ProcessME:
				MOVLW	_NumberOfME_ProcessStates
				SUBWF	ME_ProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	ME_BranchError		; C=0 if (-)
				MOVF	ME_ProcessState,w
				MOVWF	ProcessME_OffsetL
				CLRF	ProcessME_OffsetH
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	ProcessME_OffsetL,f
				RLCF	ProcessME_OffsetH,f
				RLCF	ProcessME_OffsetL,f
				RLCF	ProcessME_OffsetH,f
#else
		ERROR
#endif
				MOVLW	LOW ME_BranchTable		;
				ADDWF	ProcessME_OffsetL,f		;
				MOVLW	HIGH ME_BranchTable
				ADDWFC	ProcessME_OffsetH,w
				MOVWF	PCLATH
				MOVF	ProcessME_OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
ME_BranchTable:
_ME_InitState			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_InitState				; 0
_ME_CheckHW_01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_01				; 1
_ME_CheckHW_02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_02				; 
_ME_CheckHW_02a			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_02a				; 
ME_BranchTable_End		EQU	$
_NumberOfME_ProcessStates	EQU	(ME_BranchTable_End-ME_BranchTable)/_NEXT_CMD
ME_BranchError:		
; System error
			MOVLW	_ME_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
SetME_ProcessState:
			MOVWF	ME_ProcessState
			RETURN

;--------------------------------------------------------------------
SetME_InitState:
			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_InitState:
; 
;			MOVLW	_NoME_Response
;			MOVWF	ME_LED_State
			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
; out: zero flag is set if OK
SendInitCommand:
			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
;			CALL	SendFBUS_Cmd01
; send sequence number
			MOVF	FBUS_PacketNumber,w
			RETURN
;--------------------------------------------------------------------
; sends FrameID (0x1E), Source (0x00==PC), Destination (0x10=ME)
; out: zero flag is set if OK
SendFBUS_Prefix:
			MOVLW	_FBUS_FrameID
			RCALL	FBUS_SendByteCS
			BZ	FBUS_SendPrefixErr
			MOVLW	_FBUS_ME_ID	; Destination
			RCALL	FBUS_SendByteCS
			BZ	FBUS_SendPrefixErr
			MOVLW	_FBUS_PC_ID	; Source
			RCALL	FBUS_SendByteCS
			BZ	FBUS_SendPrefixErr
FBUS_SendPrefixOk:
			BSF	STATUS,Z
			RETLW	0x00
FBUS_SendPrefixErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; sends PacketNumber, ChecksumH, ChecksumL; increments FBUS_PacketNumber if success
; out: zero flag is set if OK
SendFBUS_Tail:
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BZ	FBUS_SendPrefixErr
; send checksum
			MOVF	FBUS_ChecksumH,w
			RCALL	FBUS_SendByteCS
			BZ	FBUS_SendPrefixErr
			MOVF	FBUS_ChecksumH,w
			RCALL	FBUS_SendByteCS
			BZ	FBUS_SendPrefixErr
SendFBUS_TailOk:
			INCF	FBUS_PacketNumber,f
			BSF	STATUS,Z
			RETLW	0x00
SendFBUS_TailErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if OK
; send byte and updates checksum
FBUS_SendByteCS:
; update checksum
			BTFSS	Flag,_LowOrHigh
			ADDWF	FBUS_ChecksumH,f
			BTFSC	Flag,_LowOrHigh
			ADDWF	FBUS_ChecksumL,f
;--------------------------------------------------------------------
; does not update checksum
FBUS_SendByte:
			RCALL	PutByteToTX_Queue
			BZ	FBUS_SendByteErr
FBUS_SendByteOk:
			BSF	STATUS,Z
			RETLW	0x00
FBUS_SendByteErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
FBUS_VarInit:
			CLRF	FBUS_PacketNumber
FBUS_ChecksumInit:
			CLRF	FBUS_ChecksumH
			CLRF	FBUS_ChecksumL
			BCF	Flag,_LowOrHigh
			RETURN
;--------------------------------------------------------------------
ME_CheckHW_01:
;	MOVLW	0x01
;	CALL	T_SendChar
			CALL	UserLEDoff
			CALL	ME_LEDon
; Check if ME is available
; send init? command
		CALL	SendInitCommand
;		MOVLW	D'01'
;			CALL	SendCommandToME
			BZ	ME_CheckHW_01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

;			CALL	ExpectOK_Init
			BCF	ME_Flags,_ResponseReceived
			BCF	Flag,_Passed
; change state
			MOVLW	_ME_CheckHW_02
			GOTO	SetME_ProcessState
ME_CheckHW_01_Err:
;			MOVLW	_Me_Error02A
;			CALL	CriticalError
			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_CheckHW_02:
;	MOVLW	0x02
;	CALL	T_SendChar
			CALL	UserLEDon
			CALL	ME_LEDoff
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_CheckHW_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		CALL	PutByteToTTX_Queue
;		CALL	QT_SendCharME_Resp
;			CALL	ExpectOK
;			BTFSC	STATUS,Z
;			BSF	Flag,_Passed
;			BZ	ME_CheckHW_02_OK
ME_CheckHW_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_CheckHW_02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckHW_02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	ME_CheckIfAvail02_Err
ME_CheckHW_02_OK:
; OK received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckHW_02a
			GOTO	SetME_ProcessState
ME_CheckHW_02_Err:
; 
ME_CheckHW_02_Nothing:
			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
;			GOTO	NoME_Response
ME_CheckHW_02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckHW_02a:
;	MOVLW	0x03
;	CALL	T_SendChar
; send data from RX buffer to terminal (for testing only)
; sends current char to terminal from TTX_Buffer
			CALL	TTX_SendProcess
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_CheckHW_02_Ret	; continue to wait
; timeout
			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
ME_CheckHW_02a_Ret:
			RETURN

;--------------------------------------------------------------------
; critical error that makes no sense to continue operations
CriticalErrorReboot:
; set RAM bank0
			MOVLB	0x00
			MOVWF	ErrorCode
			CALL	DisableInterrupts
; log error number to terminal
			RCALL	CriticalErrorReboot

; dump RAM to terminal
			CALL	DisableInterrupts
;			RCALL	RAM_Dump
; flash all LEDs
			MOVLW	D'50'
			MOVWF	ByteCounter
CriticalErrorReboot01:
			RCALL	UserLEDoff
			RCALL	ME_LEDoff
			RCALL	Delay200ms
			RCALL	UserLEDon
			RCALL	ME_LEDon
			RCALL	Delay200ms
			DECFSZ	ByteCounter,f
			BRA	CriticalErrorReboot01

			CALL	PowerOnInit
			GOTO	WarmStart
;			RESET
;			GOTO	0x0000	; StartBoot

;--------------------------------------------------------------------
; puts (adds) command to TX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
SendCommandToME:
			MOVWF	CommandNumber
; check command number range
			MOVLW	_MaxCommandNumber
			SUBWF	CommandNumber,w
			BC	SendCommandToME_Err	; CommandNumber>=

			MOVLW	HIGH	ME_CMD_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_CMD_Table
			MOVWF	TBLPTRL
; *2 (ME_CMD_TableSize)
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
; *2 (ME_CMD_TableSize)
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	CommandDataLengthL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	CommandDataLengthH

; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; test - get table data
			RCALL	CheckCommandDataLength
			BZ	SendCommandToME_Err	; data length iz 0x0000
SendCommandToME_Nxt:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
; process current char
			RCALL	PutByteToTX_Queue
			BZ	SendCommandToME_Err
			RCALL	DecCommandDataLength
			BZ	SendCommandToME_End
			BRA	SendCommandToME_Nxt
SendCommandToME_End:
; Result is OK
			BCF	STATUS,Z
			RETLW	0x01
SendCommandToME_RetErr:
			BSF	STATUS,Z
			RETLW	0x00
SendCommandToME_Err:
			MOVLW	_SendError01
			RCALL	CriticalError
			BRA	SendCommandToME_RetErr
;--------------------------------------------------------------------
; out: zero flag
CheckCommandDataLength:
			MOVF	CommandDataLengthH,w
			IORWF	CommandDataLengthL,w
			RETURN
;--------------------------------------------------------------------
; out: zero flag
DecCommandDataLength:
			DECF	CommandDataLengthL,f
			INCF	CommandDataLengthL,w
			BTFSC	STATUS,Z
			DECF	CommandDataLengthH,f
			BRA	CheckCommandDataLength
;			RETURN

;--------------------------------------------------------------------
ME_CMD_Table:
; DW	StartAddress
; DW	DataLengthInBytes
			DW	ME_Cmd000
			DW	0x00	 	; in bytes
			DW	ME_Cmd001
			DW	(ME_Cmd002-ME_Cmd001) 	; in bytes
_MaxCommandNumber	EQU	($-ME_CMD_Table)/2	; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
; init (?) command
ME_Cmd000:
; init (?) command
ME_Cmd001:
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55
			DB	0x55,0x55

			DB	0x1E,0x00
			DB	0x10,0xD1
			DB	0x00,0x07
			DB	0x00,0x01
			DB	0x00,0x03
			DB	0x00,0x01
			DB	0x60,0x00
			DB	0x6E,0xD5
ME_Cmd002:
			DB	0x00,0x00

;--------------------------------------------------------------------
UserLEDon:
			BSF	LATC,_ActLED
			RETURN
;--------------------------------------------------------------------
UserLEDoff:
			BCF	LATC,_ActLED
			RETURN

;--------------------------------------------------------------------
ME_LEDon:
			BSF	LATC,_ME_LED
			RETURN
;--------------------------------------------------------------------
ME_LEDoff:
			BCF	LATC,_ME_LED
			RETURN

;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			BRA	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			RCALL	Delay5ms
			DECFSZ	DelayValueH,f
			BRA	PowerupDelayLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
			BRA	Delay5ms_01
Delay5ms_01:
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
			CLRWDT
#else
	ERROR
#endif
			RETURN
;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,PEIE	; disable peripheral interrupts
			BCF	INTCON,GIEH
			BTFSC	INTCON,GIEH
			BRA	DisableInterrupts
			RETURN
;--------------------------------------------------------------------
EnableInterrupts:
			BSF	INTCON,PEIE	; enable peripheral interrupts
			BSF	INTCON,GIEH
			RETURN

;--------------------------------------------------------------------
_ME_WaitDataTimeout		EQU	D'15000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
ME_SetWaitDataTimeout:
			MOVLW	_ME_WaitDataTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
			CLRF	ME_ElapsedTimeG
			CLRF	ME_ElapsedTimeH
			CLRF	ME_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
			INCFSZ	ME_ElapsedTimeL,f
			BRA	ME_IE0
			INCFSZ	ME_ElapsedTimeH,f
			BRA	ME_IncElapsedTimeRet
			INCF	ME_ElapsedTimeG,f
			RETURN
ME_IE0:
			BRA	ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
ME_IncTime_TimeoutCheck:
			RCALL	ME_IncElapsedTime
;			BRA	ME_TimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_TimeoutG,w		;
			SUBWF	ME_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	ME_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ME_TimeoutH,w		;
			SUBWF	ME_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	ME_TE_TimeoutL
; Compare lower bytes
			MOVF	ME_TimeoutL,W		;
			SUBWF	ME_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	ME_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_TimeoutG:
			BRA	ME_TE_TimeoutG1
ME_TE_TimeoutG1:
			NOP
ME_TE_TimeoutL:
			NOP
			BNC	ME_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
#include "rs232sw.asm"
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			RCALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			RCALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			BRA	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			BRA	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendChar
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
T_DisplayMessage:
			MOVLW	0xFF
			MOVWF	ByteCounter
T_DisplayMessage01:
			TBLRD	*+
			MOVF	TABLAT,w
			BZ	T_DisplayMessageRet
			CLRWDT
			RCALL	T_SendChar
			DECF	ByteCounter,f
			BZ	T_DisplayMessageRetErr
			BRA	T_DisplayMessage01
T_DisplayMessageRet:
			RETURN
T_DisplayMessageRetErr:
			MOVLW	_NoEndOfDataDetected
			CALL	CriticalError
			BRA	T_DisplayMessageRet
;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			RCALL	T_SendChar
			MOVLW	LF
			BRA	T_SendChar

;--------------------------------------------------------------------
BridgeDisconnect:
			MOVF	LATB,W
			BSF	WREG,_BRIDGE_A
			BSF	WREG,_BRIDGE_B
			BCF	WREG,_BRIDGE_C
			BCF	WREG,_BRIDGE_D
			MOVWF	LATB
			RETURN
;--------------------------------------------------------------------
BridgeConnectPlus:
			MOVF	LATB,W
			BCF	WREG,_BRIDGE_A
			BSF	WREG,_BRIDGE_B
			BCF	WREG,_BRIDGE_C
			BSF	WREG,_BRIDGE_D
			MOVWF	LATB
			RETURN
;--------------------------------------------------------------------
BridgeConnectMinus:
			MOVF	LATB,W
			BSF	WREG,_BRIDGE_A
			BCF	WREG,_BRIDGE_B
			BSF	WREG,_BRIDGE_C
			BCF	WREG,_BRIDGE_D
			MOVWF	LATB
			RETURN
;--------------------------------------------------------------------
; in: W: Error code
CriticalError:
			MOVWF	ErrorCode
;			RCALL	CheckDuplicateErrors
			BZ	CriticalErrorRet
; log error to terminal
			CALL	T_DisplayCRLF
			MOVLW	HIGH	ErrorMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	ErrorMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			MOVF	ErrorCode,w
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
CriticalErrorRet:
			RETURN
;--------------------------------------------------------------------
; update flag according to current port state
DetectTerminalActivityInit:
			BCF	TraceToTerminalFlag,_TRX_PortStatePrev
			BTFSC	PORTC,_TRX
			BSF	TraceToTerminalFlag,_TRX_PortStatePrev
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data on serial port detected
DetectTerminalActivity:
; get current port state
			BCF	TraceToTerminalFlag,_TRX_PortState
			BTFSC	PORTC,_TRX
			BSF	TraceToTerminalFlag,_TRX_PortState
; compare with previous state
			MOVLW	0x00
			BTFSC	TraceToTerminalFlag,_TRX_PortState
			XORLW	0xFF
			BTFSC	TraceToTerminalFlag,_TRX_PortStatePrev
			XORLW	0xFF
			BTFSS	STATUS,Z
			BRA	TerminalActivityDetected
			BCF	STATUS,Z
			RETLW	0xFF
TerminalActivityDetected:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
			RCALL	DisableInterrupts
			CALL	UserLEDon
			CALL	ME_LEDoff
; Display welcome message
			MOVLW	HIGH	TerminalStartMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalStartMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
TerminalMenuLoop:
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinT
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinESC
; 
			MOVF	TempChar,w
			SUBLW	'1'
			BTFSC	STATUS,Z
			CALL	RingTest

			MOVF	TempChar,w
			SUBLW	'U'
			BTFSC	STATUS,Z
			CALL	ToggleUserLED

			MOVF	TempChar,w
			SUBLW	'M'
			BTFSC	STATUS,Z
			CALL	ToggleME_LED

			MOVF	TempChar,w
			SUBLW	'Z'
			BTFSC	STATUS,Z
			CALL	BridgeDisconnect

			MOVF	TempChar,w
			SUBLW	'X'
			BTFSC	STATUS,Z
			CALL	BridgeConnectPlus

			MOVF	TempChar,w
			SUBLW	'C'
			BTFSC	STATUS,Z
			CALL	BridgeConnectMinus

			GOTO	TerminalMenuLoop
TerminalActivityDetectedFinESC:
TerminalActivityDetectedFinT:
TerminalMenuRet:
			CALL	DetectTerminalActivityInit
			RETURN

;--------------------------------------------------------------------
RingTest:
		CALL	ME_LEDoff
			CALL	DetectTerminalActivityInit
RingTestLoop:
			MOVLW	D'25'
			MOVWF	RingsCounter
; Ring during 1sec (25 periods)
RingTestGen:
			CALL	BridgeConnectPlus
		CALL	UserLEDon
			CALL	Delay20ms
			CALL	BridgeDisconnect
			CALL	BridgeConnectMinus
		CALL	UserLEDoff
			CALL	Delay20ms
			CALL	BridgeDisconnect
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	RingTestExit
			DECFSZ	RingsCounter,f
			BRA	RingTestGen
; Pause during 4sec (100 periods)
			MOVLW	D'100'
			MOVWF	RingsCounter
RingTestWait:
			CALL	Delay20ms
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	RingTestExit
			CALL	Delay20ms
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	RingTestExit
			DECFSZ	RingsCounter,f
			BRA	RingTestWait

			BRA	RingTestLoop
RingTestExit:
			RETURN
;--------------------------------------------------------------------
Delay20ms:
			CALL	Delay5ms
			CALL	Delay5ms
			CALL	Delay5ms
			GOTO	Delay5ms
;--------------------------------------------------------------------
ToggleUserLED:
			BTG	LATC,_ActLED
			RETURN
;--------------------------------------------------------------------
ToggleME_LED:
			BTG	LATC,_ME_LED
			RETURN
			
;--------------------------------------------------------------------
ErrorMessage:
			DB	'E','r'
			DB	'r','o'
			DB	'r',':'
			DB	0x00,0x00

;--------------------------------------------------------------------
TerminalStartMessage:
			DB	CR,LF
			DB	'>',' '
			DB	'P','B'
			DB	'X','2'
			DB	'N','K'
			DB	' ','G'
			DB	'a','t'
			DB	'e','w'
			DB	'a','y'
			DB	' ','<'
			DB	CR,LF
#if 1
			DB	'1','-'
			DB	'r','i'
			DB	'n','g'
			DB	' ','t'
			DB	'e','s'
			DB	't',' '
			DB	CR,LF
;			DB	'2','-'
;			DB	'D','T'
;			DB	'M','F'
;			DB	' ','t'
;			DB	'e','s'
;			DB	't',' '
;			DB	CR,LF
			DB	'E','S'
			DB	'C','-'
			DB	'E','x'
			DB	'i','t'
			DB	CR,LF
#endif
			DB	0x00,0x00

;--------------------------------------------------------------------
			END

