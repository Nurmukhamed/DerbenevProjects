;--------------------------------------------------------------------
; Hardware-controlled serial communication routines
; RX/TX buffering (FIFO)
;--------------------------------------------------------------------
; supported on PIC16F628A

#if !PIC16F628A
        ERROR   "Unsupported PIC"
#endif

#if CLOCK !=D'7372800'
        ERROR   "Unsupported CLOCK value"
#endif

#define HW_RX_INTERRUPT 1
#define BAUD_RATE       D'9600'

; calculate SPBRG value = ((CLOCK/BAUD_RATE)/16)-1
; considering BRGH=1

#define SPBRG_VALUE     (CLOCK/BAUD_RATE/D'16'-1)

;--------------------------------------------------------------------
; Routines:

; InitSerial
; RX_TX
;  CheckRX_QeueStatusEmpty
;  GetByteFromRX_Queue
;  PutByteToRX_Queue
;  CheckTX_QueueStatusEmpty
;  ReceiveByte

; Memory used:
#if 0
RX_DataBuffer           EQU     0xA0
RX_DataBufferEnd        EQU     0xEF
_RX_DataBufferLength    EQU     (RX_DataBufferEnd-RX_DataBuffer+1)
TX_DataBuffer           EQU     0x50
TX_DataBufferEnd        EQU     0x6F
_TX_DataBufferLength    EQU     (TX_DataBufferEnd-TX_DataBuffer+1)

RX_ByteCounter          EQU     BASERAM+0x20
TX_ByteCounter          EQU     BASERAM+0x21
RX_DataPointer          EQU     BASERAM+0x22
TX_DataPointer          EQU     BASERAM+0x23
iTemp                   EQU     BASERAM+0x24
RX_ErrorCode            EQU     BASERAM+0x25
Flag                    EQU     BASERAM+0x26
_RX_Error               EQU     0x0
temp                    EQU     BASERAM+0x27
WREG_TEMP               EQU     BASERAM+0x28
STATUS_TEMP             EQU     BASERAM+0x29
PCLATH_TEMP             EQU     BASERAM+0x2A
IntKeepFSR              EQU     BASERAM+0x2B
ReceivedByte            EQU     BASERAM+0x2C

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
InitSerial:
; init variables TX
                MOVLW   TX_DataBuffer
                MOVWF   TX_DataPointer
                CLRF    TX_ByteCounter
; init variables RX
                MOVLW   RX_DataBuffer
                MOVWF   RX_DataPointer
                CLRF    RX_ByteCounter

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
                BCF     TXSTA & 0x7F,TX9       ; select 8-bit transmission
                BSF     TXSTA & 0x7F,TXEN
                BCF     STATUS,RP0      ; page 0

; enable reception
                BSF     RCSTA,CREN

; if interrupts used
; set RCIE
#if HW_RX_INTERRUPT
                BSF     STATUS,RP0      ; page 1
                BSF     PIE1 & 0x7F,RCIE
                BCF     STATUS,RP0      ; page 0
                BSF     INTCON,PEIE     ; enable peripheral interrupts
#endif
                BCF     RCSTA,RX9       ; select 8-bit reception
                RETURN

;--------------------------------------------------------------------
; sends/receives data
; out: zero flag is set if RX/TX buffer overflow
RX_TX:
; check if we have something to send
                CALL    CheckTX_QueueStatusEmpty
                BTFSC   STATUS,Z
                GOTO    RX_TX_NothingToSend
; send current byte from TX_Queue if we can
                CALL    CheckTX_Status
                BTFSS   STATUS,Z
                GOTO    RX_TX_01        ; previous data sending in progress
; transmitter is free, sending
                        CALL    GetByteFromTX_Queue
                        MOVWF   TXREG
RX_TX_01:
RX_TX_NothingToSend:
#if !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR1,RCIF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                GOTO    RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
;                BTFSS   Flag,_RX_Performance
;                GOTO    RX_TX_01ss
;                MOVLW   _RX_PossibleDataLoss
;                CALL    CriticalErrorReboot     ; CriticalError
;RX_TX_01ss:
;                BSF     Flag,_RX_Performance

                MOVF    RCSTA,w
                MOVWF   RX_ErrorCode

                MOVF    RCREG,w
                MOVWF   ReceivedByte
; check for errors and clear them
        BCF     Flag,_RX_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX_Error
; get received byte anyway
                        MOVF    ReceivedByte,w
                        BTFSC   Flag,_RX_Error
                        MOVLW   'U'                    ; char on error
                        CALL    PutByteToRX_Queue      ;
                        BTFSC   STATUS,Z
                        GOTO    RX_TX_Err01
RX_DataNotReceived:
; reset flag
                BCF     Flag,_RX_Performance
RX_TX_Err01:
#else
; nothing is done here - ISR is used
#endif
                RETURN

;--------------------------------------------------------------------
; Return: W: number of bytes in TX queue
CheckTX_QueueStatusEmpty:
                MOVF    TX_ByteCounter,w
                RETURN

;--------------------------------------------------------------------
; Return: W: number of bytes in RX queue
CheckRX_QeueStatusEmpty:
                MOVF    RX_ByteCounter,w
                RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
PutByteToRX_Queue:
iPutByteToRX_Queue:
                MOVWF   iTemp
; check if we have available space in the RX queue
                MOVF    RX_ByteCounter,w
                SUBLW   _RX_DataBufferLength-1
                BTFSS   STATUS,C
                GOTO    PutByteToRX_QueueErr    ; _RX_DataBufferLength-1<length
; calculate address
                MOVF    RX_DataPointer,w
                ADDWF   RX_ByteCounter,w
                MOVWF   FSR
; check buffer circle
                MOVLW   LOW     (RX_DataBuffer+_RX_DataBufferLength)    ; *
                SUBWF   FSR,w
                BTFSS   STATUS,C
                GOTO    PutByteToRX_Queue02     ; FSR<RX_DataBuffer+_RX_DataBufferLength
; select desired position
                MOVLW   _RX_DataBufferLength
                SUBWF   FSR,f
PutByteToRX_Queue02:
; place data there
                MOVF    iTemp,w
                MOVWF   INDF
; increment counter
                INCF    RX_ByteCounter,f
#if 0
; range check - looks like it is not needed
#endif
                BCF     STATUS,Z        ; ok
                RETURN
PutByteToRX_QueueErr:
                BSF     STATUS,Z
                RETLW   0x00

;--------------------------------------------------------------------
RX_IntHandle:
#if HW_RX_INTERRUPT
                clrf    STATUS          ; select bank 0
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR1,RCIF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                GOTO    iRX_DataNotReceived
; data received
                MOVF    RCSTA,w
                MOVWF   RX_ErrorCode

                MOVF    RCREG,w
                MOVWF   ReceivedByte
; check for errors and clear them
        BCF     Flag,_RX_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX_Error
; get received byte anyway
                        MOVF    ReceivedByte,w
                        BTFSC   Flag,_RX_Error
                        MOVLW   'U'                    ; char on error
                        CALL    iPutByteToRX_Queue      ;
                        BTFSC   STATUS,Z
                        GOTO    iRX_TX_Err01
iRX_DataNotReceived:
; reset flag
;                BCF     Flag,_RX_Performance
iRX_TX_Err01:
#endif
                GOTO    IntHandle01C


;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromRX_Queue:
; check if have something in the RX queue
                MOVF    RX_ByteCounter,w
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
                MOVF    INDF,w
                MOVWF   temp    ; desired data

                INCF    FSR,f
; check buffer circle
                MOVLW   LOW     (RX_DataBuffer+_RX_DataBufferLength)    ; *
                SUBWF   FSR,w
                BTFSS   STATUS,C
                GOTO    GetByteFromRX_Queue02   ; FSR<RX_DataBuffer+_RX_DataBufferLength
; select desired position
                MOVLW   _RX_DataBufferLength
                SUBWF   FSR,f
GetByteFromRX_Queue02:
; update Data pointer
                MOVF    FSR,w
                MOVWF   RX_DataPointer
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
                MOVF    temp,w
                BCF     STATUS,Z
GetByteFromRX_QueueRet:
                RETURN
                
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
PutByteToTX_Queue:
                MOVWF   temp
; check if we have available space in the TX queue
                MOVF    TX_ByteCounter,w
                SUBLW   _TX_DataBufferLength-1
                BTFSS   STATUS,C
                GOTO    PutByteToTX_QueueErr    ; _TX_DataBufferLength-1<length
; calculate address
                MOVF    TX_DataPointer,w
                ADDWF   TX_ByteCounter,w
                MOVWF   FSR
; check buffer circle
                MOVLW   LOW     (TX_DataBuffer+_TX_DataBufferLength)    ; *
                SUBWF   FSR,w
                BTFSS   STATUS,C
                GOTO    PutByteToTX_Queue02     ; FSR<TX_DataBuffer+_TX_DataBufferLength
; select desired position
                MOVLW   _TX_DataBufferLength
                SUBWF   FSR,f
PutByteToTX_Queue02:
; place data there
                MOVF    temp,w
                MOVWF   INDF
; increment counter
                INCF    TX_ByteCounter,f
#if 0
; range check - looks like it is not needed
#endif
                BCF     STATUS,Z        ; ok
                RETURN
PutByteToTX_QueueErr:
                BSF     STATUS,Z
                RETLW   0x00

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromTX_Queue:
; check if have something in the TX queue
                MOVF    TX_ByteCounter,w
                BTFSS   STATUS,Z
                GOTO    GetByteFromTX_Queue01
; error (empty queue)
GetByteFromTX_Error:
                MOVLW   0x00
                BSF     STATUS,Z
                GOTO    GetByteFromTX_QueueRet
GetByteFromTX_Queue01:
                MOVF    TX_DataPointer,w
                MOVWF   FSR
                MOVF    INDF,w
                MOVWF   temp    ; desired data

                INCF    FSR,f
; check buffer circle
                MOVLW   LOW     (TX_DataBuffer+_TX_DataBufferLength)    ; *
                SUBWF   FSR,w
                BTFSS   STATUS,C
                GOTO    GetByteFromTX_Queue02   ; FSR<TX_DataBuffer+_TX_DataBufferLength
; select desired position
                MOVLW   _TX_DataBufferLength
                SUBWF   FSR,f
GetByteFromTX_Queue02:
; update Data pointer
                MOVF    FSR,w
                MOVWF   TX_DataPointer
; decrement counter
                DECF    TX_ByteCounter,f
#if 0
; range check - looks like it is not needed
                MOVLW   0xFF
                SUBWF   TX_ByteCounter,w
                BTFSC   STATUS,Z
                GOTO    GetByteFromTX_Error
#endif
; get current char
                MOVF    temp,w
                BCF     STATUS,Z
GetByteFromTX_QueueRet:
                RETURN
                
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

;--------------------------------------------------------------------
IntHandle:
#if HW_RX_INTERRUPT
; Saving PIC16 context

        movwf   WREG_TEMP       ; save WREG
        movf    STATUS,W        ; store STATUS in WREG
        clrf    STATUS          ; change to file register bank0
        movwf   STATUS_TEMP     ; save STATUS value
        movf    PCLATH,W        ; store PCLATH in WREG
        movwf   PCLATH_TEMP     ; save PCLATH value
        MOVF    FSR,W
        MOVWF   IntKeepFSR
        clrf    PCLATH          ; change to program memory page0
;
        clrf    STATUS          ; select bank 0
;        GOTO    CriticalError

        BCF     STATUS,Z
        bsf     STATUS,RP0      ; change to bank1 if RCIF set
        btfsc   PIE1 & 0x7F ,RCIE       ; test RCIE only if RCIF set
        GOTO    RX_IntHandle
IntHandle01C:
        clrf    STATUS          ; select bank 0
;        btfsc   PIR1,TXIF       ; test for TXIF transmit interrupt
;        bsf     STATUS,RP0      ; change to bank1 if TXIF set
;        btfsc   PIE1,TXIE       ; test TXIE only if TXIF set
;        call    PutTXData       ; if TXIF and TXIE set, do transmit

; Restore PIC16 context
        clrf    STATUS          ; select bank 0
        MOVF    IntKeepFSR,w
        MOVWF   FSR
        movf    PCLATH_TEMP,W   ; store saved PCLATH value in WREG
        movwf   PCLATH          ; restore PCLATH
        movf    STATUS_TEMP,W   ; store saved STATUS value in WREG
        movwf   STATUS          ; restore STATUS
        swapf   WREG_TEMP,F     ; prepare WREG to be restored
        swapf   WREG_TEMP,W     ; restore WREG keeping STATUS bits
        retfie                  ; return from interrupt
#else

                CLRF    INTCON
                RETFIE
#endif
