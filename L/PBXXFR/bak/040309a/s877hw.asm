;--------------------------------------------------------------------
; Hardware-controlled serial communication routines
;--------------------------------------------------------------------
; 2004-0309
; supported on PIC16F877

#if !PIC16F877
	ERROR	"Unsupported PIC"
#endif

#if CLOCK !=D'11059200'
	ERROR	"Unsupported CLOCK value"
#endif

#define BAUD_RATE	D'19200'

; calculate SPBRG value = ((CLOCK/BAUD_RATE)/16)-1
; considering BRGH=1

; Example: 7372800/19200/16-1=23
#define SPBRG_VALUE	CLOCK/BAUD_RATE/D'16'-1

;--------------------------------------------------------------------
; Routines:

; InitSerialTX
; SendByte
; CheckTX_Status

; InitSerialTX
; CheckRX_Status
; ReceiveByte

#if 0
Sample:
		  	CALL	InitSerialTX
			CALL	InitSerialRX

			MOVLW	'U'
	 		CALL	SendByte
Loop01:
			CALL	CheckTX_Status
			BTFSS	STATUS,Z
			GOTO	Loop01

LoopRX:
			CALL	CheckRX_Status
		 	MOVWF	temp
			SUBLW	0xFF
			BTFSC	STATUS,Z
			GOTO	LoopRX		; data not ready
			CALL	ReceiveByte
#endif

;--------------------------------------------------------------------
InitSerialTX:
; initialize SPBRG
			BSF	STATUS,RP0	; page 1
			BSF	TXSTA & 0x7F,BRGH
			MOVLW	SPBRG_VALUE
			MOVWF	SPBRG & 0x7F
			BCF	TXSTA & 0x7F,SYNC	; async. mode
			BCF	STATUS,RP0	; page 0

; enable async. serial port:
; RB1 as RX and RB2 as TX
			BSF	RCSTA,SPEN	
; if interrupts used
; set TXIE
#if 0
			BSF	STATUS,RP0	; page 1
			BSF	PIE1 & 0x7F,TXIE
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
; in: W: byte to send
SendByte:
; load data to the TXREG to start transmission
			MOVWF	TXREG
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
CheckTX_Status:
#if 0
; check if TX register is empty (data sent)
			BSF	STATUS,RP0	; page 1
; check Transmit Shift Register Status Bit (1 is TSR empty)
			ANDLW	0x00
			BTFSS	TXSTA & 0x7F,TRMT
			ADDLW	0x01
			BCF	STATUS,RP0	; page 0
#else
; check if TX register is empty (data sent)
			ANDLW	0x00
			BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
			ADDLW	0x01
#endif
			RETURN

;--------------------------------------------------------------------
InitSerialRX:
; initialize SPBRG
			BSF	STATUS,RP0	; page 1
			BSF	TXSTA & 0x7F,BRGH
			MOVLW	SPBRG_VALUE
			MOVWF	SPBRG & 0x7F
			BCF	TXSTA & 0x7F,SYNC	; async. mode
;			BSF	TRISB & 0x7F, 1		; RB1
;			BSF	TRISB & 0x7F, 2		; RB2
			BCF	STATUS,RP0	; page 0
; enable RB1 as RX and RB2 as TX
			BSF	RCSTA,SPEN	
; if interrupts used
; set RCIE
#if 0
			BSF	STATUS,RP0	; page 1
			BSF	PIE1 & 0x7F,RCIE
			BCF	STATUS,RP0	; page 0
#endif
			BCF	RCSTA,RX9	; select 8-bit reception
; enable reception
			BSF	RCSTA,CREN	;
			RETURN
;--------------------------------------------------------------------
; out:	W=0x00 - data received OK
;	W=0xFF - data not received
;	W=0x01..0xFE - error code
; out: zero flag is set/reset taccording to W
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
			BCF	STATUS,Z
			RETURN			; W: error code
RX_DataNotReceived:
			BCF	STATUS,Z
			RETLW	0xFF
CheckRX_StatusOK:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
ReceiveByte:
; read USART receive buffer
			MOVF	RCREG,w
			RETURN
;--------------------------------------------------------------------

#if 0
; from AN774
; Interrupt Service routine

; 
	ORG	0x0004		; place code at interrupt vector
; Saving PIC16 context

	movwf	WREG_TEMP	; save WREG
	movf	STATUS,W	; store STATUS in WREG
	clrf	STATUS		; change to file register bank0
	movwf	STATUS_TEMP	; save STATUS value
	movf	PCLATH,W	; store PCLATH in WREG
	movwf	PCLATH_TEMP	; save PCLATH value
	clrf	PCLATH		; change to program memory page0
;
	clrf	STATUS 		; select bank 0
	btfsc	PIR1,RCIF	; test RCIF receive interrupt
	bsf	STATUS,RP0	; change to bank1 if RCIF set
	btfsc	PIE1,RCIE 	; test RCIE only if RCIF set
	call	GetRXData	; if RCIF and RCIE set, do receive
	clrf	STATUS		; select bank 0
	btfsc	PIR1,TXIF	; test for TXIF transmit interrupt
	bsf	STATUS,RP0	; change to bank1 if TXIF set
	btfsc	PIE1,TXIE	; test TXIE only if TXIF set
	call	PutTXData	; if TXIF and TXIE set, do transmit

; Restore PIC16 context
	clrf	STATUS		; select bank 0
	movf	PCLATH_TEMP,W	; store saved PCLATH value in WREG
	movwf	PCLATH		; restore PCLATH
	movf	STATUS_TEMP,W	; store saved STATUS value in WREG
	movwf	STATUS		; restore STATUS
	swapf	WREG_TEMP,F	; prepare WREG to be restored
	swapf	WREG_TEMP,W	; restore WREG keeping STATUS bits
	retfie			; return from interrupt

#endif

