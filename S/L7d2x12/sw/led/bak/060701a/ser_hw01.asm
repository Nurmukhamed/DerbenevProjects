;--------------------------------------------------------------------
; Hardware-controlled serial communication routines
; RX/TX buffering (FIFO)
;--------------------------------------------------------------------
; supported on PIC16F628

#if !PIC16F628
        ERROR   "Unsupported PIC"
#endif

#if CLOCK !=D'4000000'
        ERROR   "Unsupported CLOCK value"
#endif

#define BAUD_RATE       D'9600'

; calculate SPBRG value = ((CLOCK/BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
#define SPBRG_VALUE     (CLOCK/BAUD_RATE/D'16'-1)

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
RX_Buffer               EQU     0xA0
_RX_BufferLength        EQU     0xFF-RX_Buffer+1
TX_Buffer               EQU     0x50
_TX_BufferLength        EQU     0x6F-TX_Buffer+1
RX_ByteCounter          EQU     BASERAM+0x20
TX_ByteCounter          EQU     BASERAM+0x21
RX_DataPointer          EQU     BASERAM+0x22
TX_DataPointer          EQU     BASERAM+0x23
#endif
;Sample:
;               CALL    InitSerialTX
;               CALL    InitSerialRX

;               MOVLW   'U'
;               CALL    SendByte
; Loop01:
;               CALL    CheckTX_Status
;               BTFSS   STATUS,Z
;               GOTO    Loop01

;LoopRX:        CALL    CheckRX_Status
;               MOVWF   temp
;               SUBLW   0xFF
;               BTFSC   STATUS,Z
;               GOTO    LoopRX          ; data not ready
;               CALL    ReceiveByte
;
;--------------------------------------------------------------------
InitSerialRX:
; initialize SPBRG
                BSF     STATUS,RP0      ; page 1
                BSF     TXSTA & 0x7F,BRGH
                MOVLW   SPBRG_VALUE
                MOVWF   SPBRG & 0x7F
                BCF     TXSTA & 0x7F,SYNC       ; async. mode
                BSF     TRISB & 0x7F, 1         ; RB1 - set
                BSF     TRISB & 0x7F, 2         ; RB2 - set
                BCF     STATUS,RP0      ; page 0

; enable async. serial port:
; RB1 as RX and RB2 as TX
                BSF     RCSTA,SPEN      
; if interrupts used
; set TXIE
#if 0
                BSF     STATUS,RP0      ; page 1
                BSF     PIE1 & 0x7F,TXIE
                BCF     STATUS,RP0      ; page 0
#endif
                BCF     RCSTA,RX9       ; select 8-bit reception
; enable transmission
; set TXEN
                BSF     STATUS,RP0      ; page 1
                BCF     TXSTA,TX9       ; select 8-bit transmission
                BCF     TXSTA & 0x7F,TXEN       ; disable TX
                BCF     STATUS,RP0      ; page 0
; init variables
;                MOVLW   TX_Buffer
;                MOVWF   TX_DataPointer
;                CLRF    TX_ByteCounter
                RETURN

;--------------------------------------------------------------------
; sends/receives data
; out: zero flag is set if RX/TX buffer overflow
RX_TX:
; check if we have something to send
                CALL    TX_QeueLength
; add received char to RX queue

; update pointer
                INCF    RX_DataPointer,f
                MOVLW   LOW     (RX_Buffer+_RX_BufferLength)    ; *
                SUBWF   RX_DataPointer,w
                BTFSS   STATUS,C
                GOTO    RX_TX_03        ; RX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
                MOVLW   RX_Buffer
                MOVWF   RX_DataPointer
RX_TX_03:

                RETURN

;--------------------------------------------------------------------
; Return: W: number of bytes in TX queue
TX_QeueLength:
                MOVF    TX_ByteCounter,w
                RETURN

;--------------------------------------------------------------------
; Return: W: number of bytes in RX queue
RX_QeueLength:
                MOVF    RX_ByteCounter,w
                RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromTX_Queue:
                CALL    TX_QeueLength
                BTFSS   STATUS,Z
                GOTO    GetByteFromTX_Queue01
; error (empty queue)
                MOVLW   0x00
                BSF     STATUS,Z
                GOTO    GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

GetByteFromTX_QueueRet:
                RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToRX_Queue:
                MOVWF   temp
; check if we have available space in the RX queue
                CALL    RX_QeueLength
                SUBLW   _RX_BufferLength-1
                BTFSS   STATUS,C
                GOTO    AddByteToRX_QueueErr    ; _RX_BufferLength-1<length
; calculate address
                MOVF    RX_DataPointer,w
                ADDWF   RX_ByteCounter,w
                MOVWF   FSR
; check buffer circle
                MOVLW   LOW     (RX_Buffer+_RX_BufferLength)    ; *
                SUBWF   FSR,w
                BTFSS   STATUS,C
                GOTO    AddByteToRX_Queue02     ; FSR<RX_Buffer+_RX_BufferLength
; select desired position
                MOVLW   _RX_BufferLength
                SUBWF   FSR,f
AddByteToRX_Queue02:
; place data there
                MOVF    temp,w
                MOVWF   INDF
; increment counter
                INCF    RX_ByteCounter,f
#if 0
; range check - looks like it is not needed
#endif
                BCF     STATUS,Z        ; ok
                RETURN
AddByteToRX_QueueErr:
                BSF     STATUS,Z
                RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromRX_Queue:
; check if have something in the RX queue
                CALL    RX_QeueLength
                BTFSS   STATUS,Z
                GOTO    GetByteFromRX_Queue01
; error (empty queue)
GetByteFromRX_Error:
                MOVLW   0x00
                BSF     STATUS,Z
                GOTO    GetByteFromRX_QueueRet
GetByteFromRX_Queue01:
                MOVF    RX_DataPointer,w
                MOVWF   FSR
; check buffer circle
                MOVLW   LOW     (RX_Buffer+_RX_BufferLength)    ; *
                SUBWF   FSR,w
                BTFSS   STATUS,C
                GOTO    GetByteFromRX_Queue02   ; FSR<RX_Buffer+_RX_BufferLength
; select desired position
                MOVLW   _RX_BufferLength
                SUBWF   FSR,f
GetByteFromRX_Queue02:
; update Data pointer
; update pointer
                INCF    RX_DataPointer,f
                MOVLW   LOW     (RX_Buffer+_RX_BufferLength)    ; *
                SUBWF   RX_DataPointer,w
                BTFSS   STATUS,C
                GOTO    GetByteFromRX_Queue03   ; RX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
                MOVLW   RX_Buffer
                MOVWF   RX_DataPointer
GetByteFromRX_Queue03:
; decrement counter
                DECF    RX_ByteCounter,f
#if 0
; range check - looks like it is not needed
                MOVLW   0xFF
                SUBWF   RX_ByteCounter,w
                BTFSC   STATUS,Z
                GOTO    GetByteFromRX_Error
#endif
; get current char
                MOVF    INDF,w
                BCF     STATUS,Z
GetByteFromRX_QueueRet:
                RETURN
                
#if 0
; get previous pointer
; update pointer
                DECF    RX_DataPointer,f
                MOVLW   LOW     RX_Buffer       ; *
                SUBWF   RX_DataPointer,w
                BTFSC   STATUS,C
                GOTO    GetByteFromRX_Queue03   ; RX_DataPointer>=
; set RX_DataPointer to the beginning of the RX buffer
                MOVLW   RX_Buffer+_RX_BufferLength-1
                MOVWF   RX_DataPointer
GetByteFromRX_Queue03:
#endif

;--------------------------------------------------------------------
; in: W: byte to send
SendByte:
; load data to the TXREG to start transmission
                MOVWF   TXREG
;               NOP
                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
CheckTX_Status:
; check if TX register is empty (data sent)
                BSF     STATUS,RP0      ; page 1
; check Transmit Shift Register Status Bit (1 is TSR empty)
                ANDLW   0x00
                BTFSS   TXSTA & 0x7F,TRMT
                ADDLW   0x01
                BCF     STATUS,RP0      ; page 0
                RETURN

;--------------------------------------------------------------------
InitSerialRX:
; initialize SPBRG
                BSF     STATUS,RP0      ; page 1
                BSF     TXSTA & 0x7F,BRGH
                MOVLW   SPBRG_VALUE
                MOVWF   SPBRG & 0x7F
                BCF     TXSTA & 0x7F,SYNC       ; async. mode
                BSF     TRISB & 0x7F, 1         ; RB1
                BSF     TRISB & 0x7F, 2         ; RB2
                BCF     STATUS,RP0      ; page 0
; enable RB1 as RX and RB2 as TX
                BSF     RCSTA,SPEN      
; if interrupts used
; set RCIE
#if 0
                BSF     STATUS,RP0      ; page 1
                BSF     PIE1 & 0x7F,RCIE
                BCF     STATUS,RP0      ; page 0
#endif
                BCF     RCSTA,RX9       ; select 8-bit reception
; enable reception
                BSF     RCSTA,CREN      ;
; init variables
                MOVLW   RX_Buffer
                MOVWF   RX_DataPointer
                CLRF    RX_ByteCounter
                RETURN
;--------------------------------------------------------------------
; out:  W=0x00 - data received OK
;       W=0xFF - data not received
;       W=0x01..0xFE - error code
CheckRX_Status:
; check if USART receive buffer is full
; check USART receive interrupt flag bit
                ANDLW   0x00
                BTFSS   PIR1,RCIF       ; 1 if buffer full
                ADDLW   0x01
                BTFSS   STATUS,Z
                GOTO    RX_DataNotReceived
; data received
; check for any errors
                MOVF    RCSTA,w
                ANDLW   (1<<FERR)|(1<<OERR)
                BTFSC   STATUS,Z
                GOTO    CheckRX_StatusOK
; generate error code
                MOVLW   0x00
                BTFSC   RCSTA,FERR
                IORLW   0x01
                BTFSC   RCSTA,OERR
                IORLW   0x02
                movwf   temp
; clear errors
                BCF     RCSTA,CREN      ; to reset OERR condition
                BSF     RCSTA,CREN      ;

                BCF     RCSTA,FERR
                BCF     RCSTA,OERR
                MOVF    temp,w
                RETURN                  ; W: error code
RX_DataNotReceived:
                RETLW   0xFF
CheckRX_StatusOK:
                RETLW   0x00

;--------------------------------------------------------------------
ReceiveByte:
; read USART receive buffer
                MOVF    RCREG,w
                RETURN
;--------------------------------------------------------------------

#if 0
; from AN774
; Interrupt Service routine

; 
        ORG     0x0004          ; place code at interrupt vector
; Saving PIC16 context

        movwf   WREG_TEMP       ; save WREG
        movf    STATUS,W        ; store STATUS in WREG
        clrf    STATUS          ; change to file register bank0
        movwf   STATUS_TEMP     ; save STATUS value
        movf    PCLATH,W        ; store PCLATH in WREG
        movwf   PCLATH_TEMP     ; save PCLATH value
        clrf    PCLATH          ; change to program memory page0
;
        clrf    STATUS          ; select bank 0
        btfsc   PIR1,RCIF       ; test RCIF receive interrupt
        bsf     STATUS,RP0      ; change to bank1 if RCIF set
        btfsc   PIE1,RCIE       ; test RCIE only if RCIF set
        call    GetRXData       ; if RCIF and RCIE set, do receive
        clrf    STATUS          ; select bank 0
        btfsc   PIR1,TXIF       ; test for TXIF transmit interrupt
        bsf     STATUS,RP0      ; change to bank1 if TXIF set
        btfsc   PIE1,TXIE       ; test TXIE only if TXIF set
        call    PutTXData       ; if TXIF and TXIE set, do transmit

; Restore PIC16 context
        clrf    STATUS          ; select bank 0
        movf    PCLATH_TEMP,W   ; store saved PCLATH value in WREG
        movwf   PCLATH          ; restore PCLATH
        movf    STATUS_TEMP,W   ; store saved STATUS value in WREG
        movwf   STATUS          ; restore STATUS
        swapf   WREG_TEMP,F     ; prepare WREG to be restored
        swapf   WREG_TEMP,W     ; restore WREG keeping STATUS bits
        retfie                  ; return from interrupt

#endif

