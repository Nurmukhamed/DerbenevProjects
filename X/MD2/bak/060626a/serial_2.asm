;--------------------------------------------------------------------
; Hardware serial communication routines for PIC18Fxx20
; Date: 2005-0527
;--------------------------------------------------------------------
#define SERIAL2_BAUD_RATE       D'9600'
#define HW_RX2_INTERRUPT        1
#define HW_TX2_INTERRUPT        0

#define USE_SRAM_FOR_SERIAL2    0

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

#if HSPLL_MODE
#define SERIAL2_SPBRG_VALUE     (CLOCK/SERIAL2_BAUD_RATE/D'16'-1)
#else
#define SERIAL2_SPBRG_VALUE     (CLOCK/SERIAL2_BAUD_RATE/D'16'/D'4'-1)
#endif

;--------------------------------------------------------------------
; Routines:
; InitSerial2

; RX2_QueueStatusEmpty
; GetByteFromRX2_Queue

; TX2_QueueStatus
; PutByteToTX2_Queue

; RX_TX2 - manually send/receive

;--------------------------------------------------------------------
InitSerial2_9600:
                BSF     TRISG,_RX2
                BCF     TRISG,_TX2
#if HSPLL_MODE
; HIGH SPEED select bit
                BCF     TXSTA2,BRGH
; select 16-bit
                BSF     BAUDCON2,BRG16
#else
; HIGH SPEED select bit
                BSF     TXSTA2,BRGH
#endif

                MOVLW   SERIAL2_SPBRG_VALUE
                MOVWF   SPBRG2
                BRA     InitSerial2_Nxt
;--------------------------------------------------------------------
; PBX/DEVICE PORT
InitSerial2:
                BSF     TRISG,_RX2
                BCF     TRISG,_TX2

; HIGH SPEED select bit
                BSF     TXSTA2,BRGH
; select 9-bit transfers, 9th bit=0 == STOP bit
                BSF     TXSTA2,TX9D
                BSF     TXSTA2,TX9

#if 0
; write fixed data
                MOVLW   SERIAL2_SPBRG_VALUE
                MOVWF   SPBRG2
#else
; read value from EEPROM
                        MOVLW   HIGH    _EEi_SERIAL2_SPBRG
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_SPBRG
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        CALL    VerifySPBRG
                        MOVWF   SPBRG2
#endif
InitSerial2_Nxt:
; disable interrupt priority bit
		BCF	RCON,IPEN
; enable serial port
                BSF     RCSTA2,SPEN

; enable 8-bit reception
                BCF     RCSTA2,RX9

#if USE_SRAM_FOR_SERIAL2
                CALL    ER_Serial2_Init
#endif
; init variables
                MOVLW   HIGH    TX2_DataBuffer
                MOVWF   TX2_DataPointerH
                MOVLW   LOW     TX2_DataBuffer
                MOVWF   TX2_DataPointerL
;
                CLRF    TX2_ByteCounterH
                CLRF    TX2_ByteCounterL

; init variables
                MOVLW   HIGH    RX2_DataBuffer
                MOVWF   RX2_DataPointerH
                MOVLW   LOW     RX2_DataBuffer
                MOVWF   RX2_DataPointerL
;
                CLRF    RX2_ByteCounterH
                CLRF    RX2_ByteCounterL
                BCF     Flag,_RX2_Performance

; enable interrupts if needed
; RC2IE
; $$$
#if HW_RX2_INTERRUPT
                BSF     PIE3,RC2IE
                BSF     INTCON,PEIE
; set high priority
;                BSF     IPR3,RC2IP
#else
                BCF     PIE3,RC2IE
#endif
; enable reception
                BSF     RCSTA2,CREN

; if interrupts used
; set TX2IE
#if HW_TX2_INTERRUPT
; hardware interrupts
                BSF     PIE3,TX2IE
                BSF     INTCON,PEIE
; set high priority
                BSF     IPR3,TX2IP
#else
                BCF     PIE3,TX2IE
#endif
; enable transmission
; set TXEN
                BSF     TXSTA2,TXEN
                RETURN

;--------------------------------------------------------------------
; used memory: ReceivedByte2
; mod: Flag
; calls PutByteToRX2_Queue if needed
RX2_IntHandle:
#if HW_RX2_INTERRUPT
; check if we have received something
                BTFSS   PIR3,RC2IF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     iRX2_DataNotReceived
; data received
                MOVF    RCSTA2,w
                MOVWF   RX2_ErrorCode
        MOVF    RCREG2,w
                MOVWF   ReceivedByte2
; check for errors and clear them
        BCF     Flag,_RX2_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX2_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA2,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA2,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX2_Error
; get received byte anyway
                        MOVF    ReceivedByte2,w
#if USE_SRAM_FOR_SERIAL2
                        CALL   iER_PutByteToRX2_Queue
#else
                        RCALL   iPutByteToRX2_Queue
#endif
                        BZ      iRX2_Overflow
                BTFSC   Flag,_RX2_Error
                BRA     iRX_TX2_Error
iRX2_DataNotReceived:
; reset flag
                BCF     Flag,_RX2_Performance,ACCESS
                        BCF     STATUS,Z
                        MOVLW   0xFF

                        GOTO    IntHandle02C    ; "RETURN to ISR"
iRX2_Overflow:
                MOVLW   _iRX2_QueueOverflow
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     iRX_TX2_Error
#else
        ERROR   "Unsupported"
#endif
iRX_TX2_Error:
                        BSF     STATUS,Z
; RET
                        MOVLW   0x00

                        GOTO    IntHandle02C

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
iRX2_QueueStatusEmpty:
                        MOVF    RX2_ByteCounterH,w
                        IORWF   RX2_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX2_QueueStatusEmpty:
;RX2_QueueStatus:
        BTFSC   Flag,_InterruptsEnabled
        BCF     INTCON,GIE
                        MOVF    RX2_ByteCounterH,w
                        IORWF   RX2_ByteCounterL,w
        BTFSC   Flag,_InterruptsEnabled
        BSF     INTCON,GIE
                        RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX2_Queue:
; keep WREG
                        MOVFF   WREG,RXQ_Temp2
; check integrity
                        RCALL   ChkRX2_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
                        MOVLW   HIGH    _RX2_DataBufferLength
                        SUBWF   RX2_ByteCounterH,w
                        BNZ     iPutByteToRX2_Queue01
                        MOVLW   LOW     _RX2_DataBufferLength
                        SUBWF   RX2_ByteCounterL,w
                        BZ      iPutByteToRX2_QueueFullErr              ; queue is full
iPutByteToRX2_Queue01:
; we have free space in buffer
; calculate address of "last free" location
                        MOVF    RX2_DataPointerL,w
                        ADDWF   RX2_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    RX2_DataPointerH,w
                        ADDWFC  RX2_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    RX2_DataBufferEnd
                        BNZ     iPutByteToRX2_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     RX2_DataBufferEnd
iPutByteToRX2_Queue01a:
                        BC      iPutByteToRX2_Queue02   ; no correction needed
; select desired position from the beginning
                        MOVLW   LOW     _RX2_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _RX2_DataBufferLength
                        SUBWFB  FSR2H,f
iPutByteToRX2_Queue02:
; place data there
                        MOVFF   RXQ_Temp2,INDF2
; increment counter
                        INCF    RX2_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    RX2_ByteCounterH,f
; Result is OK
                        BCF     STATUS,Z
                        BRA     iPutByteToRX2_QueueRestW
iPutByteToRX2_QueueFullErr:
#if 1
; remove this later
        MOVLW   _RX2_QueueOverflowError
        CALL    CriticalErrorHalt
#endif
; Queue overflow
                        BSF     STATUS,Z
; Restore W
iPutByteToRX2_QueueRestW:
                        MOVFF   RXQ_Temp2,WREG
                        RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX2_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                MOVLW   HIGH    RX2_DataBuffer
                SUBWF   RX2_DataPointerH,w
                BNZ     ChkRX2_DataPointerValidity01
                MOVLW   LOW     RX2_DataBuffer
                SUBWF   RX2_DataPointerL,w
ChkRX2_DataPointerValidity01:
                BNC     ChkRX2_DataPointerValidityErr
;
                MOVF    RX2_DataPointerH,w
                SUBLW   HIGH    RX2_DataBufferEnd
                BNZ     ChkRX2_DataPointerValidity02
                MOVF    RX2_DataPointerL,w
                SUBLW   LOW     RX2_DataBufferEnd
ChkRX2_DataPointerValidity02:
                BNC     ChkRX2_DataPointerValidityErr
; verify DataCounter
                MOVF    RX2_ByteCounterH,w
                SUBLW   HIGH    _RX2_DataBufferLength
                BNZ     ChkRX2_DataPointerValidity03
                MOVF    RX2_ByteCounterL,w
                SUBLW   LOW     _RX2_DataBufferLength
ChkRX2_DataPointerValidity03:
                BNC     ChkRX2_DataPointerValidityErr
; verified OK
                BCF     STATUS,Z
                RETLW   0xFF
ChkRX2_DataPointerValidityErr:
        MOVLW   _RX2_PTR_IntegrityError
        GOTO    CriticalErrorHalt
;               BSF     STATUS,Z
;               RETLW   0x00

;--------------------------------------------------------------------
; out: W: data
; in/out: RX2_DataPointerH, RX2_DataPointerL, 
;         RX2_ByteCounterH, RX2_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX2_Queue:
; check integrity
                RCALL   ChkRX2_DataPointersIntegrity
; check if have something in the RX queue
                CALL    RX2_QueueStatusEmpty
                BNZ     GetByteFromRX2_Queue01
; error (empty queue)
;GetByteFromRX2_QueueEmptyError:
                MOVLW   0x00
                BSF     STATUS,Z
                BRA     GetByteFromRX2_QueueRet
GetByteFromRX2_Queue01:

; get byte from current pointer and move pointer to the next location
                MOVF    RX2_DataPointerL,w
                MOVWF   FSR2L
                MOVF    RX2_DataPointerH,w
                MOVWF   FSR2H
                MOVF    POSTINC2,W
                MOVWF   RX2_Temp
; check if location exceeds right border then count from the beginning
                MOVF    FSR2H,w
                SUBLW   HIGH    RX2_DataBufferEnd
                BNZ     GetByteFromRX2_Queue01a
                MOVF    FSR2L,w
                SUBLW   LOW     RX2_DataBufferEnd
GetByteFromRX2_Queue01a:
                BC      GetByteFromRX2_Queue02  ; no correction needed
; select desired position from the beginning
                MOVLW   HIGH    RX2_DataBuffer
                MOVWF   FSR2H
                MOVLW   LOW     RX2_DataBuffer
                MOVWF   FSR2L
GetByteFromRX2_Queue02:
; update pointer
                MOVF    FSR2H,w
                MOVWF   RX2_DataPointerH
                MOVF    FSR2L,w
                MOVWF   RX2_DataPointerL
; decrement counter
                DECF    RX2_ByteCounterL,f
                INFSNZ  RX2_ByteCounterL,w
                DECF    RX2_ByteCounterH,f
; get current char
                MOVF    RX2_Temp,w
                BCF     STATUS,Z
GetByteFromRX2_QueueRet:
                RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToTX2_Queue:
#if USE_SRAM_FOR_SERIAL2
#else
; keep WREG
                        MOVFF   WREG,QTX2_KeepWREG
; check integrity
                        RCALL   ChkTX2_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _TX2_DataBufferLength
                        SUBWF   TX2_ByteCounterH,w
                        BNZ     PutByteToTX2_Queue01
                        MOVLW   LOW     _TX2_DataBufferLength
                        SUBWF   TX2_ByteCounterL,w
                        BC      PutByteToTX2_QueueFullErr               ; queue is full
PutByteToTX2_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    TX2_DataPointerL,w
                        ADDWF   TX2_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    TX2_DataPointerH,w
                        ADDWFC  TX2_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX2_DataBufferEnd
                        BNZ     PutByteToTX2_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX2_DataBufferEnd
PutByteToTX2_Queue01a:
                        BC      PutByteToTX2_Queue02    ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   LOW     _TX2_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _TX2_DataBufferLength
                        SUBWFB  FSR2H,f
#else
                        MOVLW   HIGH    TX2_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX2_DataBuffer
                        MOVWF   FSR2L
#endif
PutByteToTX2_Queue02:
; place data there
                        MOVFF   QTX2_KeepWREG,INDF2
; increment counter
                        INCF    TX2_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    TX2_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     PutByteToTX2_QueueRestW
PutByteToTX2_QueueFullErr:
#if 1
; remove this later
                MOVLW   _TX2_QueueOverflowError
                CALL    CriticalErrorHalt       ; CriticalErrorNQT
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToTX2_QueueRestW:
                        MOVFF   QTX2_KeepWREG,WREG
                        RETURN
#endif  ;USE_SRAM_FOR_SERIAL2

;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX2_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVLW   HIGH    TX2_DataBuffer
                        SUBWF   TX2_DataPointerH,w
                        BNZ     ChkTX2_DataPointerValidity01
                        MOVLW   LOW     TX2_DataBuffer
                        SUBWF   TX2_DataPointerL,w
ChkTX2_DataPointerValidity01:
                        BNC     ChkTX2_DataPointerValidityErr
;
                        MOVF    TX2_DataPointerH,w
                        SUBLW   HIGH    TX2_DataBufferEnd
                        BNZ     ChkTX2_DataPointerValidity02
                        MOVF    TX2_DataPointerL,w
                        SUBLW   LOW     TX2_DataBufferEnd
ChkTX2_DataPointerValidity02:
                        BNC     ChkTX2_DataPointerValidityErr
; verify DataCounter
                        MOVF    TX2_ByteCounterH,w
                        SUBLW   HIGH    _TX2_DataBufferLength
                        BNZ     ChkTX2_DataPointerValidity03
                        MOVF    TX2_ByteCounterL,w
                        SUBLW   LOW     _TX2_DataBufferLength
ChkTX2_DataPointerValidity03:
                        BNC     ChkTX2_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkTX2_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _TX2_PTR_IntegrityError
                GOTO    CriticalErrorHalt
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX2_Temp
GetByteFromTX2_Queue:
; check integrity
                        RCALL   ChkTX2_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    TX2_QueueStatusEmpty
                        BNZ     GetByteFromTX2_Queue01
; error (empty queue)
;GetByteFromTX2_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromTX2_QueueRet
GetByteFromTX2_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   TX2_DataPointerL,FSR2L
                        MOVFF   TX2_DataPointerH,FSR2H
                        MOVFF   POSTINC2,TX2_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX2_DataBufferEnd
                        BNZ     GetByteFromTX2_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX2_DataBufferEnd
GetByteFromTX2_Queue01a:
                BC      GetByteFromTX2_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    TX2_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX2_DataBuffer
                        MOVWF   FSR2L
GetByteFromTX2_Queue02:
; update pointer
                        MOVFF   FSR2L,TX2_DataPointerL
                        MOVFF   FSR2H,TX2_DataPointerH
; decrement counter
                        DECF    TX2_ByteCounterL,f
                        INFSNZ  TX2_ByteCounterL,w
                        DECF    TX2_ByteCounterH,f
; get current char from the queue
                        MOVFF   TX2_Temp,WREG
                        BCF     STATUS,Z
GetByteFromTX2_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX2_QueueStatusEmpty:
;TX2_QueueStatus:
                        MOVF    TX2_ByteCounterH,w
                        IORWF   TX2_ByteCounterL,w
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is NOT full
TX2_QueueStatusFull:
; Compare higher bytes
                        MOVF    TX2_ByteCounterH,w              ;
                        SUBLW   HIGH    _TX2_DataBufferLength
                        BNZ     TX2_QueueStatusFull01
; Compare lower bytes
                        MOVF    TX2_ByteCounterL,W              ;
                        SUBLW   LOW     _TX2_DataBufferLength
;                       SUBWF   USER_ElapsedTimeL,w             ;W:=ElapsedTimeL-nn
TX2_QueueStatusFull01:
                        BNC     TX2_QueueStatusFullExit
                        NOP
; If _TX2_DataBufferLength>TX2_ByteCounter Value then we're here
TX2_QueueStatusOk:
                        BSF     STATUS,Z
                        RETLW   0x00
TX2_QueueStatusFullExit:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX_INTERRUPT not used
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX2:
#if 1
; send using no interrupts
; check if we have something to send
                        CALL    TX2_QueueStatusEmpty
                        BZ      RX_TX2_NothingToSend    ; empty queue
; send current byte from TX_Queue if we can
                        CALL    HW_SerialCheckTX2_Status
                        BNZ     RX_TX2_01       ; previous data in TXREG still not sent
; data sent
                        CALL    GetByteFromTX2_Queue
                        BNZ     RX_TX2_00
; should never happen
                MOVLW   _RX_TX2_ShouldNeverHappenError
                GOTO    CriticalErrorHalt               ;       CriticalErrorNQT
                        BRA     RX_TX2_Error
RX_TX2_00:
;                       CALL    HW_SerialSendByte2
; 9th bit = STOP bit
                BSF     TXSTA2,TX9D
                BSF     TXSTA2,TX9
                        MOVWF   TXREG2
;;              BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
;;              CALL    QT_SendChar
                        BRA     RX_TX2_01
RX_TX2_Err01:
;                       BRA     RX_TX2_Error
;                       BRA     RX_TX2_01
RX_TX2_01:
RX_TX2_NothingToSend:
#endif

#if !HW_RX2_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR3,RC2IF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     RX1_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
                BTFSS   Flag,_RX2_Performance
                BRA     RX_TX2_01ss
                MOVLW   _RX2_PossibleDataLoss
                CALL    CriticalErrorHalt       ; CriticalError
RX_TX1_01ss:
                BSF     Flag,_RX2_Performance

                MOVF    RCSTA2,w
                MOVWF   RX2_ErrorCode
;               CALL    HW_SerialReceiveByte2
        MOVF    RCREG2,w
                MOVWF   ReceivedByte2
; check for errors and clear them
        BCF     Flag,_RX2_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX2_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA2,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA2,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX2_Error
; get received byte anyway
                        MOVF    ReceivedByte2,w
                        RCALL   PutByteToRX2_Queue      ;
                        BZ      RX_TX2_Err01
                BTFSC   Flag,_RX2_Error
                BRA     RX_TX2_Error
RX2_DataNotReceived:
; reset flag
                BCF     Flag,_RX2_Performance
#else
; nothing is done here - ISR is used
#endif
; result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
RX_TX2_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX2_Status:
; check if TX register is empty (data sent)
                        ANDLW   0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
                       BTFSS   TXSTA2,TRMT
;                        BTFSS   PIR3,TX2IF      ; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
                        ADDLW   0x01
                        RETURN
;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte2:
; load data to the TXREG to start transmission
                        MOVWF   TXREG2
                        RETURN

#if 1
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW2:
                        MOVWF   KeepW2_Send
                        RCALL   HW_SerialSendByte2
HW_SerialSendByteW2_01:
                        RCALL   HW_SerialCheckTX2_Status
                        BNZ     HW_SerialSendByteW2_01
; data sent
                        MOVF    KeepW2_Send,w
                        RETURN
#endif

#if 0
;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
_Timeout                EQU     0xFFFF  ; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_TimeoutG               EQU     0xFF    ; 
GetByteFromTerm2:
; Set timeout value
                        MOVLW   _TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW     _Timeout
                        MOVWF   TimeoutL
GetByteFromTerm2_01:
                        CLRWDT
                        CALL    CheckT_RX2_Status
                        BNZ     GetByteFromTerm2_03
; still no data
; Check timeout
                        DECF    TimeoutL,f
                        MOVLW   0xFF
                        SUBWF   TimeoutL,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromTerm2_01     ; continue waiting
                        DECF    TimeoutH,f
                        MOVLW   0xFF
                        SUBWF   TimeoutH,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromTerm2_01     ; continue waiting
                        DECF    TimeoutG,f
                        MOVLW   0xFF
                        SUBWF   TimeoutG,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromTerm2_01     ; continue waiting
; timeout expired
                        BSF     STATUS,Z
                        BRA     GetByteFromTermFin2
GetByteFromTerm2_03:
; get data
                        CALL    GetByteFromRX2_Queue
                        BZ      GetByteFromTermFin2     ; $$$ error
GetChar_Ret2:
                        BCF     STATUS,Z
;                       BRA     GetByteFromTermFin2
GetByteFromTermFin2:
                        RETURN

;--------------------------------------------------------------------
; Zero flag is SET when data is NOT ready
CheckT_RX2_Status:
                        GOTO    RX2_QueueStatusEmpty
#endif