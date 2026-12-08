;--------------------------------------------------------------------
; Hardware serial communication routines for PIC18F452
; Date:
;--------------------------------------------------------------------
#define SERIAL_BAUD_RATE       D'9600'
#define HW_RX_INTERRUPT        1
#define HW_TX_INTERRUPT        0

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

#define SERIAL_SPBRG_VALUE     (CLOCK/SERIAL_BAUD_RATE/D'16'-1)

;--------------------------------------------------------------------
; Routines:
; InitSerial

; RX_QueueStatusEmpty
; GetByteFromRX_Queue

; TX_QueueStatusEmpty
; PutByteToTX_Queue

; RX_TX - manually send/receive

;--------------------------------------------------------------------
InitSerial_9600:
; Set SERIAL1 to 9600
                        BSF     TRISC,_PC_RX
                        BCF     TRISC,_PC_TX

; HIGH SPEED select bit
                BSF     TXSTA,BRGH

                MOVLW   SERIAL_SPBRG_VALUE
                MOVWF   SPBRG
#if 0
                        BRA     InitSerial1_Nxt
;--------------------------------------------------------------------
InitSerial:
                        BSF     TRISC,_PC_RX
                        BCF     TRISC,_PC_TX

; HIGH SPEED select bit
                BSF     TXSTA,BRGH

; read value from EEPROM
                        MOVLW   HIGH    _EEi_SERIAL_SPBRG
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL_SPBRG
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read

;                MOVLW   SERIAL_SPBRG_VALUE
                MOVWF   SPBRG

                        MOVWF   SPBRG
                        BRA     InitSerial1_Nxt
InitSerial1_Nxt:
#endif

; enable serial port
                BSF     RCSTA,SPEN

; enable 8-bit reception
                BCF     RCSTA,RX9

; additional bit
                BSF     TXSTA,TX9D
                BSF     TXSTA,TX9

; init variables
                MOVLW   HIGH    TX_DataBuffer
                MOVWF   TX_DataPointerH
                MOVLW   LOW     TX_DataBuffer
                MOVWF   TX_DataPointerL
;
                CLRF    TX_ByteCounterH
                CLRF    TX_ByteCounterL

; init variables
                MOVLW   HIGH    RX_DataBuffer
                MOVWF   RX_DataPointerH
                MOVLW   LOW     RX_DataBuffer
                MOVWF   RX_DataPointerL
;
                CLRF    RX_ByteCounterH
                CLRF    RX_ByteCounterL
;;              BCF     Flag,_ME_RX_Performance

; enable interrupts if needed
; RCIE
; $$$
#if HW_RX_INTERRUPT
                BSF     PIE1,RCIE
; set high priority
                BSF     IPR1,RCIP
#else
                BCF     PIE1,RCIE
#endif
; enable reception
                BSF     RCSTA,CREN

; if interrupts used
; set TXIE
#if HW_TX_INTERRUPT
; hardware interrupts
                BSF     PIE1,TXIE
                BSF     INTCON,PEIE
; set high priority
                BSF     IPR1,TXIP
#else
                BCF     PIE1,TXIE
                BCF     INTCON,PEIE
#endif
; enable transmission
; set TXEN
                BSF     TXSTA,TXEN
                RETURN

;--------------------------------------------------------------------
DisableSerial_RX:
;#if HW_RX_INTERRUPT
;                BSF     PIE1,RCIE
; set high priority
;                BSF     IPR1,RCIP
;#else
                BCF     PIE1,RCIE
;#endif
; enable reception
                BCF     RCSTA,CREN
		RETURN

;--------------------------------------------------------------------
; used memory: ReceivedByte
; mod: Flag
; calls PutByteToRX_Queue if needed
RX_IntHandle:
;		BCF	LATB,_PB_LED_SEL_EN	; turn off LED screen

#if HW_RX_INTERRUPT
; check if we have received something
                BTFSS   PIR1,RCIF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     iRX_DataNotReceived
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
                        MOVLW   '#'     ; on error
                        BTFSS   Flag,_RX_Error
                        MOVF    ReceivedByte,w         ; actual value

                        RCALL   iPutByteToRX_Queue
                        BZ      iRX_Overflow
                BTFSC   Flag,_RX_Error
                BRA     iRX_TX_Error
iRX_DataNotReceived:
; reset flag
                BCF     Flag,_RX_Performance,ACCESS
                        BCF     STATUS,Z
                        MOVLW   0xFF
                        GOTO    IntHandle01C
iRX_Overflow:
                MOVLW   _iRX_QueueOverflow
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     iRX_TX_Error
#endif
iRX_TX_Error:
                        BSF     STATUS,Z
; RET
                        MOVLW   0x00
                        GOTO    IntHandle01C

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
iRX_QueueStatusEmpty:
                        MOVF    RX_ByteCounterH,w
                        IORWF   RX_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QueueStatusEmpty:
                        MOVF    RX_ByteCounterH,w
                        IORWF   RX_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX_Queue:
; keep WREG
                        MOVFF   WREG,RXQ_Temp
; check integrity
                        RCALL   ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
                        MOVLW   HIGH    _RX_DataBufferLength
                        SUBWF   RX_ByteCounterH,w
                        BNZ     iPutByteToRX_Queue01
                        MOVLW   LOW     _RX_DataBufferLength
                        SUBWF   RX_ByteCounterL,w
                        BZ      iPutByteToRX_QueueFullErr              ; queue is full
iPutByteToRX_Queue01:
; we have free space in buffer
; calculate address of "last free" location
                        MOVF    RX_DataPointerL,w
                        ADDWF   RX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    RX_DataPointerH,w
                        ADDWFC  RX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    RX_DataBufferEnd
                        BNZ     iPutByteToRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     RX_DataBufferEnd
iPutByteToRX_Queue01a:
                        BC      iPutByteToRX_Queue02   ; no correction needed
; select desired position from the beginning
                        MOVLW   LOW     _RX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _RX_DataBufferLength
                        SUBWFB  FSR2H,f
iPutByteToRX_Queue02:
; place data there
                        MOVFF   RXQ_Temp,INDF2
; increment counter
                        INCF    RX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    RX_ByteCounterH,f
; Result is OK
                        BCF     STATUS,Z
                        BRA     iPutByteToRX_QueueRestW
iPutByteToRX_QueueFullErr:
#if 1
; remove this later
        MOVLW   _RX_QueueOverflowError
        CALL    CriticalErrorReboot
#endif
; Queue overflow
                        BSF     STATUS,Z
; Restore W
iPutByteToRX_QueueRestW:
                        MOVFF   RXQ_Temp,WREG
                        RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                MOVLW   HIGH    RX_DataBuffer
                SUBWF   RX_DataPointerH,w
                BNZ     ChkRX_DataPointerValidity01
                MOVLW   LOW     RX_DataBuffer
                SUBWF   RX_DataPointerL,w
ChkRX_DataPointerValidity01:
                BNC     ChkRX_DataPointerValidityErr
;
                MOVF    RX_DataPointerH,w
                SUBLW   HIGH    RX_DataBufferEnd
                BNZ     ChkRX_DataPointerValidity02
                MOVF    RX_DataPointerL,w
                SUBLW   LOW     RX_DataBufferEnd
ChkRX_DataPointerValidity02:
                BNC     ChkRX_DataPointerValidityErr
; verify DataCounter
                MOVF    RX_ByteCounterH,w
                SUBLW   HIGH    _RX_DataBufferLength
                BNZ     ChkRX_DataPointerValidity03
                MOVF    RX_ByteCounterL,w
                SUBLW   LOW     _RX_DataBufferLength
ChkRX_DataPointerValidity03:
                BNC     ChkRX_DataCounterValidityErr
; verified OK
                BCF     STATUS,Z
                RETLW   0xFF
ChkRX_DataPointerValidityErr:
        MOVLW   _RX_PTR_IntegrityError
        GOTO    CriticalErrorReboot
ChkRX_DataCounterValidityErr:
        MOVLW   _RX_CNTR_IntegrityError
        GOTO    CriticalErrorReboot
;               BSF     STATUS,Z
;               RETLW   0x00

;--------------------------------------------------------------------
; out: W: data
; in/out: RX_DataPointerH, RX_DataPointerL, RX_ByteCounterH, RX_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX_Queue:
; check integrity
                RCALL   ChkRX_DataPointersIntegrity
; check if have something in the RX queue
                CALL    RX_QueueStatusEmpty
                BNZ     GetByteFromRX_Queue01
; error (empty queue)
;GetByteFromRX_QueueEmptyError:
                MOVLW   0x00
                BSF     STATUS,Z
                BRA     GetByteFromRX_QueueRet
GetByteFromRX_Queue01:

; get byte from current pointer and move pointer to the next location
                MOVF    RX_DataPointerL,w
                MOVWF   FSR2L
                MOVF    RX_DataPointerH,w
                MOVWF   FSR2H
                MOVF    POSTINC2,W
                MOVWF   temp
; check if location exceeds right border then count from the beginning
                MOVF    FSR2H,w
                SUBLW   HIGH    RX_DataBufferEnd
                BNZ     GetByteFromRX_Queue01a
                MOVF    FSR2L,w
                SUBLW   LOW     RX_DataBufferEnd
GetByteFromRX_Queue01a:
                BC      GetByteFromRX_Queue02  ; no correction needed
; select desired position from the beginning
                MOVLW   HIGH    RX_DataBuffer
                MOVWF   FSR2H
                MOVLW   LOW     RX_DataBuffer
                MOVWF   FSR2L
GetByteFromRX_Queue02:
; update pointer
                MOVF    FSR2H,w
                MOVWF   RX_DataPointerH
                MOVF    FSR2L,w
                MOVWF   RX_DataPointerL
; decrement counter
                DECF    RX_ByteCounterL,f
                INFSNZ  RX_ByteCounterL,w
                DECF    RX_ByteCounterH,f
; get current char
                MOVF    temp,w
                BCF     STATUS,Z
GetByteFromRX_QueueRet:
                RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToTX_Queue:
; keep WREG
                        MOVFF   WREG,QTX_KeepWREG
; check integrity
                        RCALL   ChkTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _TX_DataBufferLength
                        SUBWF   TX_ByteCounterH,w
                        BNZ     PutByteToTX_Queue01
                        MOVLW   LOW     _TX_DataBufferLength
                        SUBWF   TX_ByteCounterL,w
                        BC      PutByteToTX_QueueFullErr               ; queue is full
PutByteToTX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    TX_DataPointerL,w
                        ADDWF   TX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    TX_DataPointerH,w
                        ADDWFC  TX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX_DataBufferEnd
                        BNZ     PutByteToTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX_DataBufferEnd
PutByteToTX_Queue01a:
                        BC      PutByteToTX_Queue02    ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   LOW     _TX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _TX_DataBufferLength
                        SUBWFB  FSR2H,f
#else
                        MOVLW   HIGH    TX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX_DataBuffer
                        MOVWF   FSR2L
#endif
PutByteToTX_Queue02:
; place data there
                        MOVFF   QTX_KeepWREG,INDF2
; increment counter
                        INCF    TX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     PutByteToTX_QueueRestW
PutByteToTX_QueueFullErr:
#if 1
; remove this later
                MOVLW   _TX_QueueOverflowError
                CALL    CriticalErrorReboot     ; CriticalErrorNQT
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToTX_QueueRestW:
                        MOVFF   QTX_KeepWREG,WREG
                        RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVLW   HIGH    TX_DataBuffer
                        SUBWF   TX_DataPointerH,w
                        BNZ     ChkTX_DataPointerValidity01
                        MOVLW   LOW     TX_DataBuffer
                        SUBWF   TX_DataPointerL,w
ChkTX_DataPointerValidity01:
                        BNC     ChkTX_DataPointerValidityErr
;
                        MOVF    TX_DataPointerH,w
                        SUBLW   HIGH    TX_DataBufferEnd
                        BNZ     ChkTX_DataPointerValidity02
                        MOVF    TX_DataPointerL,w
                        SUBLW   LOW     TX_DataBufferEnd
ChkTX_DataPointerValidity02:
                        BNC     ChkTX_DataPointerValidityErr
; verify DataCounter
                        MOVF    TX_ByteCounterH,w
                        SUBLW   HIGH    _TX_DataBufferLength
                        BNZ     ChkTX_DataPointerValidity03
                        MOVF    TX_ByteCounterL,w
                        SUBLW   LOW     _TX_DataBufferLength
ChkTX_DataPointerValidity03:
                        BNC     ChkTX_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkTX_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _TX_PTR_IntegrityError
                GOTO    CriticalErrorReboot
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX_Temp
GetByteFromTX_Queue:
; check integrity
                        RCALL   ChkTX_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    TX_QueueStatusEmpty
                        BNZ     GetByteFromTX_Queue01
; error (empty queue)
;GetByteFromTX_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   TX_DataPointerL,FSR2L
                        MOVFF   TX_DataPointerH,FSR2H
                        MOVFF   POSTINC2,TX_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX_DataBufferEnd
                        BNZ     GetByteFromTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX_DataBufferEnd
GetByteFromTX_Queue01a:
                BC      GetByteFromTX_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    TX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX_DataBuffer
                        MOVWF   FSR2L
GetByteFromTX_Queue02:
; update pointer
                        MOVFF   FSR2L,TX_DataPointerL
                        MOVFF   FSR2H,TX_DataPointerH
; decrement counter
                        DECF    TX_ByteCounterL,f
                        INFSNZ  TX_ByteCounterL,w
                        DECF    TX_ByteCounterH,f
; get current char from the queue
                        MOVFF   TX_Temp,WREG
                        BCF     STATUS,Z
GetByteFromTX_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX_QueueStatusEmpty:
                        MOVF    TX_ByteCounterH,w
                        IORWF   TX_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX_INTERRUPT not used
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX:
#if 1
; send using no interrupts
; check if we have something to send
                        CALL    TX_QueueStatusEmpty
                        BZ      RX_TX_NothingToSend    ; empty queue
; send current byte from TX_Queue if we can
                        CALL    HW_SerialCheckTX_Status
                        BNZ     RX_TX_01       ; previous data in TXREG still not sent
; data sent
                        CALL    GetByteFromTX_Queue
                        BNZ     RX_TX_00
; should never happen
                MOVLW   _RX_TX_ShouldNeverHappenError
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     RX_TX_Error
RX_TX_00:
;                       CALL    HW_SerialSendByte1
                        MOVWF   TXREG
;;              BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
;;              CALL    QT_SendChar
                        BRA     RX_TX_01
RX_TX_Err01:
;                       BRA     RX_TX_Error
;                       BRA     RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif

#if !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR1,RCIF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
                BTFSS   Flag,_ME_RX_Performance
                BRA     RX_TX_01ss
                MOVLW   _ME_RX_PossibleDataLoss
                CALL    CriticalErrorReboot     ; CriticalError
RX_TX_01ss:
                BSF     Flag,_ME_RX_Performance

                MOVF    RCSTA,w
                MOVWF   RX_ErrorCode
;               CALL    HW_SerialReceiveByte1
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
;                        BTFSC   Flag,_RX_Error
;                        BRA     RX_TX_Error
                        MOVF    ReceivedByte,w
                        RCALL   PutByteToRX_Queue      ;
                        BZ      RX_TX_Error
RX_DataNotReceived:
; reset flag
                BCF     Flag,_ME_RX_Performance
#else
; nothing is done here - ISR is used
#endif
; result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
RX_TX_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
                        ANDLW   0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
                       BTFSS   TXSTA,TRMT
                        ADDLW   0x01
                        RETURN
;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte1:
; load data to the TXREG to start transmission
                        MOVWF   TXREG
                        RETURN

#if 0
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
                        MOVWF   KeepW_Send
                        RCALL   HW_SerialSendByte1
HW_SerialSendByteW_01:
                        RCALL   HW_SerialCheckTX_Status
                        BNZ     HW_SerialSendByteW_01
; data sent
                        MOVF    KeepW_Send,w
                        RETURN
#endif

;--------------------------------------------------------------------
; Get current byte from terminal
; Z=1 if timeout
_Timeout                EQU     0xFFFF  ; 0xFFFFFF is about 2min 34sec @ 7.3728MHz resonator
_TimeoutG               EQU     0xFF    ; 
GetByteFromTerm1:
; Set timeout value
                        MOVLW   _TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH    _Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW     _Timeout
                        MOVWF   TimeoutL
GetByteFromTerm1_01:
                        CLRWDT
                        CALL    CheckT_RX_Status
                        BNZ     GetByteFromTerm1_03
; still no data
; Check timeout
                        DECF    TimeoutL,f
                        MOVLW   0xFF
                        SUBWF   TimeoutL,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromTerm1_01     ; continue waiting
                        DECF    TimeoutH,f
                        MOVLW   0xFF
                        SUBWF   TimeoutH,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromTerm1_01     ; continue waiting
                        DECF    TimeoutG,f
                        MOVLW   0xFF
                        SUBWF   TimeoutG,w
                        BTFSS   STATUS,Z
                        BRA     GetByteFromTerm1_01     ; continue waiting
; timeout expired
                        BSF     STATUS,Z
                        BRA     GetByteFromTermFin1
GetByteFromTerm1_03:
; get data
                        CALL    GetByteFromRX_Queue
                        BZ      GetByteFromTermFin1     ; $$$ error
GetChar_Ret1:
                        BCF     STATUS,Z
;                       BRA     GetByteFromTermFin1
GetByteFromTermFin1:
                        RETURN

;--------------------------------------------------------------------
; Zero flag is SET when data is NOT ready
CheckT_RX_Status:
                        GOTO    RX_QueueStatusEmpty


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
CheckCMD_RX_Status:
                CALL    RX_TX
                GOTO    RX_QueueStatusEmpty

;--------------------------------------------------------------------
; reads byte from corresponding RX queue
GetByteFromCMD_RX:
                GOTO    GetByteFromRX_Queue
                RETLW   0x00

#if 0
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
#endif
