;--------------------------------------------------------------------
; Hardware serial communication routines for PIC18Fxx20
; Date: 2005-0527
;--------------------------------------------------------------------
#define SERIAL1_BAUD_RATE       D'9600'
#define HW_RX1_INTERRUPT        1
#define HW_TX1_INTERRUPT        0
#define USE_DTR1                0

; use external SRAM for buffering
#define USE_SRAM_FOR_SERIAL1    0

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

#if HSPLL_MODE
#define SERIAL1_SPBRG_VALUE     (CLOCK/SERIAL1_BAUD_RATE/D'16'*d'4'-1)
#else
#define SERIAL1_SPBRG_VALUE     (CLOCK/SERIAL1_BAUD_RATE/D'16'-1)
#endif

#define DTR1_PORT       LATC

;--------------------------------------------------------------------
; Routines:
; InitSerial1

; RX1_QueueStatusEmpty
; GetByteFromRX1_Queue

; TX1_QueueStatusEmpty
; PutByteToTX1_Queue

; RX_TX1 - manually send/receive

;--------------------------------------------------------------------
InitSerial1_9600:
                BSF     TRISC,_RX1
                BCF     TRISC,_TX1

#if HSPLL_MODE
; HIGH SPEED select bit
                BCF     TXSTA1,BRGH
; select 16-bit
                BSF     BAUDCON1,BRG16
#else
; HIGH SPEED select bit
                BSF     TXSTA1,BRGH
#endif
                MOVLW   HIGH     SERIAL1_SPBRG_VALUE
                MOVWF   SPBRGH1
                MOVLW   LOW     SERIAL1_SPBRG_VALUE
                MOVWF   SPBRG1
                BRA     InitSerial1_Nxt
;--------------------------------------------------------------------
; PBX/DEVICE PORT
InitSerial1:
                BSF     TRISC,_RX1
                BCF     TRISC,_TX1

; HIGH SPEED select bit
                BSF     TXSTA1,BRGH
#if 0
; write fixed data
                MOVLW   SERIAL1_SPBRG_VALUE
                MOVWF   SPBRG1
#else
; read value from EEPROM
                        MOVLW   HIGH    _EEi_SERIAL1_SPBRG
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_SPBRG
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        CALL    VerifySPBRG
                        MOVWF   SPBRG1
#endif
InitSerial1_Nxt:
; disable interrupt priority bit
		BCF	RCON,IPEN
; enable serial port
                BSF     RCSTA1,SPEN

                BCF     TXSTA1,SYNC     ; clear SYNC bit
; if interrupts used
; set TXIE
#if HW_TX1_INTERRUPT
; hardware interrupts
                BSF     PIE1,TX1IE
                BSF     INTCON,PEIE
; set high priority
                BSF     IPR1,TX1IP
#else
                BCF     PIE1,TX1IE
#endif

; select 9-bit transfers, 9th bit=1 == STOP bit
                BSF     TXSTA1,TX9D
                BSF     TXSTA1,TX9


; enable 8-bit reception
                BCF     RCSTA1,RX9

; init variables
#if 1; USE_SRAM_FOR_SERIAL1
                CALL    SRAM_Init
                CALL    ER_Serial1_Init
#endif
                MOVLW   HIGH    TX1_DataBuffer
                MOVWF   TX1_DataPointerH
                MOVLW   LOW     TX1_DataBuffer
                MOVWF   TX1_DataPointerL
;
                CLRF    TX1_ByteCounterH
                CLRF    TX1_ByteCounterL

; init variables
                MOVLW   HIGH    RX1_DataBuffer
                MOVWF   RX1_DataPointerH
                MOVLW   LOW     RX1_DataBuffer
                MOVWF   RX1_DataPointerL
;
                CLRF    RX1_ByteCounterH
                CLRF    RX1_ByteCounterL

;;              BCF     Flag,_RX1_Performance
                CLRF    Flag1

; enable interrupts if needed
; RC1IE
; $$$
#if HW_RX1_INTERRUPT
                BSF     PIE1,RC1IE
                BSF     INTCON,PEIE
; set high priority
;                BSF     IPR1,RC1IP
#else
                BCF     PIE1,RC1IE
#endif
; enable reception
                BSF     RCSTA1,CREN

; enable transmission
; set TXEN
                BSF     TXSTA1,TXEN
#if USE_DTR1
; allow DTR
                BCF     DTR1_PORT,_DTR1
#endif
                RETURN

;--------------------------------------------------------------------
; used memory: ReceivedByte1
; mod: Flag
; calls PutByteToRX1_Queue if needed
RX1_IntHandle:
#if HW_RX1_INTERRUPT
; check if we have received something
                BTFSS   PIR1,RC1IF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     iRX1_DataNotReceived
; data received
                MOVF    RCSTA1,w
                MOVWF   RX1_ErrorCode
        MOVF    RCREG1,w
                MOVWF   ReceivedByte1
; check for errors and clear them
        BCF     Flag,_RX1_Error

        BTFSS   RX1_ErrorCode,OERR
        BRA     RX1_IntHandleNxt0               ; no error
; Overrun Error
                BCF     RCSTA1,CREN
                NOP
                BSF     RCSTA1,CREN
                MOVLW   'V'
                BRA     iRX1_ErrC
RX1_IntHandleNxt0:
                BTFSS   RX1_ErrorCode,FERR
                BRA     RX1_IntHandleNxt        ; no error
                MOVLW   'F'
                BRA     iRX1_ErrC
                BRA     iRX1_ErrC
;        BSF     Flag,_RX1_Error
; get received byte anyway, '-' if error
                        MOVF    ReceivedByte1,w
                        BRA     iRX1_ErrC
iRX1_Err:
                        MOVLW   '0'
                        BTFSS   RX1_ErrorCode,FERR
                        ADDLW   0x01
                        BTFSS   RX1_ErrorCode,OERR
                        ADDLW   0x02
;                        BRA     iRX1_ErrC
RX1_IntHandleNxt:
                        MOVF    ReceivedByte1,w
iRX1_ErrC:
#if USE_SRAM_FOR_SERIAL1
                CALL   iER_PutByteToRX1_Queue
#else
                        RCALL   iPutByteToRX1_Queue
#endif
                        BZ      iRX1_Overflow
                BTFSC   Flag,_RX1_Error
                BRA     iRX_TX1_Error
iRX1_DataNotReceived:
; reset flag
                BCF     Flag,_RX1_Performance
                        BCF     STATUS,Z
                        MOVLW   0xFF
                        GOTO    IntHandle01C
iRX1_Overflow:
#if 0
                MOVLW   _iRX1_QueueOverflow
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
#endif
                        BRA     iRX_TX1_Error
#endif
iRX_TX1_Error:
                        BSF     STATUS,Z
; RET
                        MOVLW   0x00
                        GOTO    IntHandle01C

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
iRX1_QueueStatusEmpty:
#if USE_SRAM_FOR_SERIAL1
                        GOTO    ER_iRX1_QueueStatusEmpty
#else
                        MOVF    RX1_ByteCounterH,w
                        IORWF   RX1_ByteCounterL,w
                        RETURN
#endif

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX1_QueueStatusEmpty:
#if USE_SRAM_FOR_SERIAL1
                GOTO    ER_RX1_QueueStatusEmpty
#else
;RX1_QueueStatus:
                BTFSC   Flag,_InterruptsEnabled
                BCF     INTCON,GIE
                        MOVF    RX1_ByteCounterH,w
                        IORWF   RX1_ByteCounterL,w
#if USE_DTR1
; clear DTR to contunue reception if empty queue
                BTFSC   STATUS,Z
                BCF     DTR1_PORT,_DTR1
#endif
                BTFSC   Flag,_InterruptsEnabled
                BSF     INTCON,GIE
                        RETURN
#endif

;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX1_Queue:
#if USE_SRAM_FOR_SERIAL1
                GOTO    iER_PutByteToRX1_Queue
#else
; keep WREG
                        MOVFF   WREG,RXQ_Temp1
; check integrity
                        RCALL   ChkRX1_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
                        MOVLW   HIGH    _RX1_DataBufferLength
                        SUBWF   RX1_ByteCounterH,w
                        BNZ     iPutByteToRX1_Queue01
                        MOVLW   LOW     _RX1_DataBufferLength
                        SUBWF   RX1_ByteCounterL,w
                        BZ      iPutByteToRX1_QueueFullErr              ; queue is full
iPutByteToRX1_Queue01:
; we have free space in buffer
#if USE_DTR1
; clear DTR to contunue reception
                BCF     DTR1_PORT,_DTR1
#endif
; calculate address of "last free" location
                        MOVF    RX1_DataPointerL,w
                        ADDWF   RX1_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    RX1_DataPointerH,w
                        ADDWFC  RX1_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    RX1_DataBufferEnd
                        BNZ     iPutByteToRX1_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     RX1_DataBufferEnd
iPutByteToRX1_Queue01a:
                        BC      iPutByteToRX1_Queue02   ; no correction needed
; select desired position from the beginning
                        MOVLW   LOW     _RX1_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _RX1_DataBufferLength
                        SUBWFB  FSR2H,f
iPutByteToRX1_Queue02:
; place data there
                        MOVFF   RXQ_Temp1,INDF2
; increment counter
                        INCF    RX1_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    RX1_ByteCounterH,f
; Result is OK
                        BCF     STATUS,Z
                        BRA     iPutByteToRX1_QueueRestW
iPutByteToRX1_QueueFullErr:
#if USE_DTR1
; set DTR to try to stop reception
                BSF     DTR1_PORT,_DTR1
#endif
#if 0
; remove this later
        MOVLW   _RX1_QueueOverflowError
        CALL    CriticalErrorReboot
#endif
; Queue overflow
                        BSF     STATUS,Z
; Restore W
iPutByteToRX1_QueueRestW:
                        MOVFF   RXQ_Temp1,WREG
                        RETURN
#endif
;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX1_DataPointersIntegrity:
#if USE_SRAM_FOR_SERIAL1
                GOTO    ER_ChkRX1_DataPointersIntegrity
#else
; DataPointer should be within specified range from beginning to end address
                MOVLW   HIGH    RX1_DataBuffer
                SUBWF   RX1_DataPointerH,w
                BNZ     ChkRX1_DataPointerValidity01
                MOVLW   LOW     RX1_DataBuffer
                SUBWF   RX1_DataPointerL,w
ChkRX1_DataPointerValidity01:
                BNC     ChkRX1_DataPointerValidityErr
;
                MOVF    RX1_DataPointerH,w
                SUBLW   HIGH    RX1_DataBufferEnd
                BNZ     ChkRX1_DataPointerValidity02
                MOVF    RX1_DataPointerL,w
                SUBLW   LOW     RX1_DataBufferEnd
ChkRX1_DataPointerValidity02:
                BNC     ChkRX1_DataPointerValidityErr
; verify DataCounter
                MOVF    RX1_ByteCounterH,w
                SUBLW   HIGH    _RX1_DataBufferLength
                BNZ     ChkRX1_DataPointerValidity03
                MOVF    RX1_ByteCounterL,w
                SUBLW   LOW     _RX1_DataBufferLength
ChkRX1_DataPointerValidity03:
                BNC     ChkRX1_DataPointerValidityErr
; verified OK
                BCF     STATUS,Z
                RETLW   0xFF
ChkRX1_DataPointerValidityErr:
        MOVLW   _RX1_PTR_IntegrityError
        GOTO    CriticalErrorReboot
;               BSF     STATUS,Z
;               RETLW   0x00
#endif
;--------------------------------------------------------------------
; out: W: data
; in/out: RX1_DataPointerH, RX1_DataPointerL, 
;         RX1_ByteCounterH, RX1_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX1_Queue:
#if USE_SRAM_FOR_SERIAL1
                GOTO    ER_GetByteFromRX1_Queue
#else
; check integrity
                RCALL   ChkRX1_DataPointersIntegrity
; check if have something in the RX queue
                CALL    RX1_QueueStatusEmpty
                BNZ     GetByteFromRX1_Queue01
; error (empty queue)
;GetByteFromRX1_QueueEmptyError:
                MOVLW   0x00
                BSF     STATUS,Z
                BRA     GetByteFromRX1_QueueRet
GetByteFromRX1_Queue01:

; get byte from current pointer and move pointer to the next location
                MOVF    RX1_DataPointerL,w
                MOVWF   FSR2L
                MOVF    RX1_DataPointerH,w
                MOVWF   FSR2H
                MOVF    POSTINC2,W
                MOVWF   RX1_Temp
; check if location exceeds right border then count from the beginning
                MOVF    FSR2H,w
                SUBLW   HIGH    RX1_DataBufferEnd
                BNZ     GetByteFromRX1_Queue01a
                MOVF    FSR2L,w
                SUBLW   LOW     RX1_DataBufferEnd
GetByteFromRX1_Queue01a:
                BC      GetByteFromRX1_Queue02  ; no correction needed
; select desired position from the beginning
                MOVLW   HIGH    RX1_DataBuffer
                MOVWF   FSR2H
                MOVLW   LOW     RX1_DataBuffer
                MOVWF   FSR2L
GetByteFromRX1_Queue02:
; update pointer
                MOVF    FSR2H,w
                MOVWF   RX1_DataPointerH
                MOVF    FSR2L,w
                MOVWF   RX1_DataPointerL
; decrement counter
                DECF    RX1_ByteCounterL,f
                INFSNZ  RX1_ByteCounterL,w
                DECF    RX1_ByteCounterH,f
; get current char
                MOVF    RX1_Temp,w
                BCF     STATUS,Z
GetByteFromRX1_QueueRet:
                RETURN
#endif

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, ser_temp
PutByteToTX1_Queue:
#if 1; USE_SRAM_FOR_SERIAL1
                GOTO    ER_PutByteToTX1_Queue
#else
; keep WREG
                        MOVFF   WREG,QTX1_KeepWREG
; check integrity
                        RCALL   ChkTX1_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _TX1_DataBufferLength
                        SUBWF   TX1_ByteCounterH,w
                        BNZ     PutByteToTX1_Queue01
                        MOVLW   LOW     _TX1_DataBufferLength
                        SUBWF   TX1_ByteCounterL,w
                        BC      PutByteToTX1_QueueFullErr               ; queue is full
PutByteToTX1_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    TX1_DataPointerL,w
                        ADDWF   TX1_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    TX1_DataPointerH,w
                        ADDWFC  TX1_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX1_DataBufferEnd
                        BNZ     PutByteToTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX1_DataBufferEnd
PutByteToTX_Queue01a:
                        BC      PutByteToTX1_Queue02    ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   LOW     _TX1_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _TX1_DataBufferLength
                        SUBWFB  FSR2H,f
#else
                        MOVLW   HIGH    TX1_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX1_DataBuffer
                        MOVWF   FSR2L
#endif
PutByteToTX1_Queue02:
; place data there
                        MOVFF   QTX1_KeepWREG,INDF2
; increment counter
                        INCF    TX1_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    TX1_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     PutByteToTX1_QueueRestW
PutByteToTX1_QueueFullErr:
#if 1
; remove this later
                MOVLW   _TX1_QueueOverflowError
                CALL    CriticalErrorReboot     ; CriticalErrorNQT
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToTX1_QueueRestW:
                        MOVFF   QTX1_KeepWREG,WREG
                        RETURN
#endif

;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX1_DataPointersIntegrity:
#if 1 ;USE_SRAM_FOR_SERIAL1
                GOTO    ER_ChkTX1_DataPointersIntegrity
#else
; DataPointer should be within specified range from beginning to end address
                        MOVLW   HIGH    TX1_DataBuffer
                        SUBWF   TX1_DataPointerH,w
                        BNZ     ChkTX1_DataPointerValidity01
                        MOVLW   LOW     TX1_DataBuffer
                        SUBWF   TX1_DataPointerL,w
ChkTX1_DataPointerValidity01:
                        BNC     ChkTX1_DataPointerValidityErr
;
                        MOVF    TX1_DataPointerH,w
                        SUBLW   HIGH    TX1_DataBufferEnd
                        BNZ     ChkTX1_DataPointerValidity02
                        MOVF    TX1_DataPointerL,w
                        SUBLW   LOW     TX1_DataBufferEnd
ChkTX1_DataPointerValidity02:
                        BNC     ChkTX1_DataPointerValidityErr
; verify DataCounter
                        MOVF    TX1_ByteCounterH,w
                        SUBLW   HIGH    _TX1_DataBufferLength
                        BNZ     ChkTX1_DataPointerValidity03
                        MOVF    TX1_ByteCounterL,w
                        SUBLW   LOW     _TX1_DataBufferLength
ChkTX1_DataPointerValidity03:
                        BNC     ChkTX1_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkTX1_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _TX1_PTR_IntegrityError
                GOTO    CriticalErrorReboot
                        BSF     STATUS,Z
                        RETLW   0x00
#endif

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX_Temp
GetByteFromTX1_Queue:
#if 1; USE_SRAM_FOR_SERIAL1
                GOTO    ER_GetByteFromTX1_Queue
#else
; check integrity
                        RCALL   ChkTX1_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    TX1_QueueStatusEmpty
                        BNZ     GetByteFromTX1_Queue01
; error (empty queue)
;GetByteFromTX1_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromTX1_QueueRet
GetByteFromTX1_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   TX1_DataPointerL,FSR2L
                        MOVFF   TX1_DataPointerH,FSR2H
                        MOVFF   POSTINC2,TX1_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX1_DataBufferEnd
                        BNZ     GetByteFromTX1_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX1_DataBufferEnd
GetByteFromTX1_Queue01a:
                BC      GetByteFromTX1_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    TX1_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX1_DataBuffer
                        MOVWF   FSR2L
GetByteFromTX1_Queue02:
; update pointer
                        MOVFF   FSR2L,TX1_DataPointerL
                        MOVFF   FSR2H,TX1_DataPointerH
; decrement counter
                        DECF    TX1_ByteCounterL,f
                        INFSNZ  TX1_ByteCounterL,w
                        DECF    TX1_ByteCounterH,f
; get current char from the queue
                        MOVFF   TX1_Temp,WREG
                        BCF     STATUS,Z
GetByteFromTX1_QueueRet:
                        RETURN
#endif

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX1_QueueStatusEmpty:
#if 1; USE_SRAM_FOR_SERIAL1
                GOTO    ER_TX1_QueueStatusEmpty
#else
                        MOVF    TX1_ByteCounterH,w
                        IORWF   TX1_ByteCounterL,w
                        RETURN
#endif

;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX1_INTERRUPT not used
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX1:
#if 1
; send using no interrupts
; check if we have something to send
#if 1 ;USE_SRAM_FOR_SERIAL1
                        CALL    ER_TX1_QueueStatusEmpty
#else
                        CALL    TX1_QueueStatusEmpty
#endif
                        BZ      RX_TX1_NothingToSend    ; empty queue
; send current byte from TX_Queue if we can
                        CALL    HW_SerialCheckTX1_Status
                        BNZ     RX_TX1_01       ; previous data in TXREG still not sent
; data sent
; skip nnn loops after sending
;                       MOVF    Flag1,f
;                       BZ      RX_TX1_Do

;                       DECF    Flag1,f
;                       BNZ     RX_TX1_SkipTX1
;RX_TX1_Do:
#if 1; USE_SRAM_FOR_SERIAL1
                        CALL    ER_GetByteFromTX1_Queue
#else
                        CALL    GetByteFromTX1_Queue
#endif
                        BNZ     RX_TX1_00
; should never happen
                MOVLW   _RX_TX1_ShouldNeverHappenError
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     RX_TX1_Error
RX_TX1_00:
;                       CALL    HW_SerialSendByte1
; 9th bit == STOP bit
                BSF     TXSTA1,TX9D
                BSF     TXSTA1,TX9

                        MOVWF   TXREG1
; set flag
                        MOVLW   D'10'   ; number of skip loops
                        MOVWF   Flag1

;;              BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
;;              CALL    QT_SendChar
                        BRA     RX_TX1_01
RX_TX1_Err01:
;                       BRA     RX_TX1_Error
;                       BRA     RX_TX1_01
RX_TX1_01:
RX_TX1_NothingToSend:
RX_TX1_SkipTX1:
#endif

#if !HW_RX1_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR1,RC1IF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     RX1_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
                BTFSS   Flag,_RX1_Performance
                BRA     RX_TX1_01ss
                MOVLW   _RX1_PossibleDataLoss
                CALL    CriticalErrorReboot     ; CriticalError
RX_TX1_01ss:
                BSF     Flag,_RX1_Performance

                MOVF    RCSTA1,w
                MOVWF   RX1_ErrorCode
;               CALL    HW_SerialReceiveByte1
        MOVF    RCREG1,w
                MOVWF   ReceivedByte1
; check for errors and clear them
        BCF     Flag,_RX1_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX1_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA1,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA1,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX1_Error
; get received byte anyway
                        MOVF    ReceivedByte1,w
#if USE_SRAM_FOR_SERIAL1
                        RCALL   ER_PutByteToRX1_Queue      ;
#else
                        RCALL   PutByteToRX1_Queue      ;
#endif
                        BZ      RX_TX1_Err01
                BTFSC   Flag,_RX1_Error
                BRA     RX_TX1_Error
RX1_DataNotReceived:
; reset flag
                BCF     Flag,_RX1_Performance
#else   ;!HW_RX1_INTERRUPT
; nothing is done here - ISR is used
#endif  ;!HW_RX1_INTERRUPT
; result is OK
RX_TX1_Ret:
                        BCF     STATUS,Z
                        RETLW   0x01
RX_TX1_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX1_Status:
; check if TX register is empty (data sent)
                        ANDLW   0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
                        BTFSS   TXSTA1,TRMT
;                        BTFSS   PIR1,TX1IF      ; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
                        ADDLW   0x01
                        RETURN
;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte1:
; load data to the TXREG to start transmission
                        MOVWF   TXREG1
                        RETURN

#if 1
;--------------------------------------------------------------------
; in: CMD_OutputDevice
; Get current byte from input device which corresponds to CMD_OutputDevice
; Z=1 if timeout
_Timeout                EQU     0xFFFF  ; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_TimeoutG               EQU     0xFF    ; 
GetByteFromCMD:
; Set timeout value
                        MOVLW   _TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW     _Timeout
                        MOVWF   TimeoutL
GetByteFromCMD_01:
                        CLRWDT
                        CALL    CheckCMD_RX_Status
                        BNZ     GetByteFromCMD_03
; still no data
; Check timeout
                        DECF    TimeoutL,f
                        MOVLW   0xFF
                        SUBWF   TimeoutL,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromCMD_01     ; continue waiting
                        DECF    TimeoutH,f
                        MOVLW   0xFF
                        SUBWF   TimeoutH,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromCMD_01     ; continue waiting
                        DECF    TimeoutG,f
                        MOVLW   0xFF
                        SUBWF   TimeoutG,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromCMD_01     ; continue waiting
; timeout expired
                        BSF     STATUS,Z
                        BRA     GetByteFromCMD_Fin1
GetByteFromCMD_03:
; get data
                        CALL    GetByteFromCMD_RX
                        BZ      GetByteFromCMD_Fin1     ; $$$ error

                        BCF     STATUS,Z
;                       BRA     GetByteFromCMD_Fin1
GetByteFromCMD_Fin1:
                        RETURN

;--------------------------------------------------------------------
; in: CMD_OutputDevice
CheckCMD_RX_Status:
                MOVLW   _NULL
                SUBWF   CMD_OutputDevice,w
                BZ      CheckCmd_RX_StatusNull
                MOVLW   _SERIAL1_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CheckCmd_RX1_Status
                MOVLW   _SERIAL2_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CheckCmd_RX2_Status
                MOVLW   _MODEM_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      CheckCmd_MRX_Status
; unsupported output device
                MOVLW   _IncorrectOutputDeviceError
                GOTO    CriticalErrorHalt
CheckCmd_RX1_Status:
                CALL    RX_TX1
#if USE_SRAM_FOR_SERIAL1
                GOTO    ER_RX1_QueueStatusEmpty
#else
                GOTO    RX1_QueueStatusEmpty
#endif
CheckCmd_RX2_Status:
                CALL    RX_TX2
                GOTO    RX2_QueueStatusEmpty
CheckCmd_MRX_Status:
                CALL    MRX_TX
                GOTO    MRX_QueueStatusEmpty
CheckCmd_RX_StatusNull:
                BSF     STATUS,Z
                RETLW   0x00

;--------------------------------------------------------------------
; in: CMD_OutputDevice
; reads byte from corresponding RX queue
GetByteFromCMD_RX:
                MOVLW   _NULL
                SUBWF   CMD_OutputDevice,w
                BZ      GetByteFromCMD_RXNull
                MOVLW   _SERIAL1_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      GetByteFromCMD_RX1
                MOVLW   _SERIAL2_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      GetByteFromCMD_RX2
                MOVLW   _MODEM_OUTPUT
                SUBWF   CMD_OutputDevice,w
                BZ      GetByteFromCMD_MRX
; unsupported output device
                MOVLW   _IncorrectOutputDeviceError
                GOTO    CriticalErrorHalt
GetByteFromCMD_RX1:
#if USE_SRAM_FOR_SERIAL1
                GOTO    ER_GetByteFromRX1_Queue
#else
                GOTO    GetByteFromRX1_Queue
#endif

GetByteFromCMD_RX2:
                GOTO    GetByteFromRX2_Queue
GetByteFromCMD_MRX:
                GOTO    GetByteFromMRX_Queue
GetByteFromCMD_RXNull:
                BSF     STATUS,Z
                RETLW   0x00

;--------------------------------------------------------------------
; Zero flag is SET when data is NOT ready
;CheckT_RX1_Status:
;                        GOTO    RX1_QueueStatusEmpty
#endif

;--------------------------------------------------------------------
; in: WREG=SPBRG data to verify
VerifySPBRG:
                        MOVWF   ser_temp
;                        MOVF    ser_temp,w
                        SUBLW   (CLOCK/D'9600'/D'16'-1)         ; check for 9600
                        BZ      VerifySPBRG_RetOk
                        MOVF    ser_temp,w
                        SUBLW   (CLOCK/D'14400'/D'16'-1)        ; check for 14400
                        BZ      VerifySPBRG_RetOk
                        MOVF    ser_temp,w
                        SUBLW   (CLOCK/D'19200'/D'16'-1)        ; check for 19200
                        BZ      VerifySPBRG_RetOk
                        MOVF    ser_temp,w
                        SUBLW   (CLOCK/D'28800'/D'16'-1)        ; check for 28800
                        BZ      VerifySPBRG_RetOk
                        MOVF    ser_temp,w
                        SUBLW   (CLOCK/D'38400'/D'16'-1)        ; check for 38400
                        BZ      VerifySPBRG_RetOk
                        MOVF    ser_temp,w
                        SUBLW   (CLOCK/D'57600'/D'16'-1)        ; check for 57600
                        BZ      VerifySPBRG_RetOk
; return default SPBRG (for 9600)
                        RETLW   (CLOCK/D'9600'/D'16'-1)
VerifySPBRG_RetOk:
                        MOVF    ser_temp,w
                        RETURN

#if 1
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW1:
                        MOVWF   KeepW1_Send
                        RCALL   HW_SerialSendByte1
HW_SerialSendByteW1_01:
                        RCALL   HW_SerialCheckTX1_Status
                        BNZ     HW_SerialSendByteW1_01
; data sent
                        MOVF    KeepW1_Send,w
                        RETURN
#endif

