;--------------------------------------------------------------------
; used RAM:
; XmodemCRC_H           EQU     BASERAM+0x00
; XmodemCRC_L           EQU     BASERAM+0x01
; xCRC_Counter          EQU     BASERAM+0x02
; XmodemBlockSize       EQU     BASERAM+0x03
; XmodemByteCounter     EQU     BASERAM+0x04
; XmodemBlockNumber     EQU     BASERAM+0x05    ; starting from 0x01, 0xFF rolls to 0x00
; XmodemBlockNumberPrev EQU     BASERAM+0x06
; XmodemRetryCounter    EQU     BASERAM+0x07

;--------------------------------------------------------------------
; constants
_XmodemSOH      EQU     0x01
_XmodemEOT      EQU     0x04
_XmodemACK      EQU     0x06
_XmodemNAK      EQU     0x15
_XmodemCAN      EQU     0x18
_XmodemC        EQU     0x43

;--------------------------------------------------------------------
; Receive Xmodem data from COM1 and send them to COM2
XmodemTest:
#if 1
XmodemTestLoop01:
			CLRWDT
                        CALL    RX_TX1
                        CALL    RX_TX2i
                        CALL    MRX_TX

                CALL    MRX_QueueStatusEmpty
                BZ      XmodemTestLoop01x0 ; still no data from the modem
                        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX1_Queue
XmodemTestLoop01x0:
                CALL    RX1_QueueStatusEmpty
                BZ      XmodemTestLoop01x1 ; still no data from the modem
                        CALL    GetByteFromRX1_Queue
                        CALL    PutByteToMTX_Queue
XmodemTestLoop01x1:
		GOTO	XmodemTestLoop01
#endif

#if 1
;                       CALL   InitSerial1
;                       CALL   InitSerial2
                       CALL    ResetModem
                       CALL    EnableInterrupts
XmodemTestLoopStart:
                        CALL    XmodemProcessInit
XmodemTestLoopNxt:
                        MOVLW   D'10'
                        MOVWF   XmodemRetryCounter
XmodemTestLoop00:

                        CALL    SetModem10_SecTimeout
                        CALL    ModemClearElapsedTime
;XmodemTestLoop01:
                        CALL    RX_TX1
                        CALL    RX_TX2
;                        CALL    MRX_TX
; get data from the Modem
                CALL    RX1_QueueStatusEmpty
;                CALL    MRX_QueueStatusEmpty
                BZ      XmodemTestLoop02 ; still no data from the modem
                        CALL    GetByteFromRX1_Queue
;                        CALL    PutByteToTX2_Queue
;                        CALL    GetByteFromMRX_Queue
                        CALL    XmodemProcess
                        BZ      XmodemTestLoopF         ; finished
                        CALL    ModemClearElapsedTime
                        BRA     XmodemTestLoop02
; check Xmodem process state
XmodemTestLoopF:
                        MOVLW   _XmodemFinishedOk
                        SUBWF   XmodemProcessState,w
                        BZ      XmodemTestLoopF_OK
                        MOVLW   _XmodemFinishedErr
                        SUBWF   XmodemProcessState,w
                        BZ      XmodemTestLoopF_Err
                        MOVLW   _XmodemFinishedFin
                        SUBWF   XmodemProcessState,w
                        BZ      XmodemTestLoopF_Fin
; error
                BRA     XmodemTestLoopF_Err
                        BRA     XmodemTestLoop02
XmodemTestLoopF_OK:
; send 'ACK'
                        MOVLW   _XmodemACK
                        CALL    PutByteToTX1_Queue
                        CALL    SendXmodemBufferToSerial2
                        MOVLW   _XmodemWaitStart                ; prepare for the next data packet
                        MOVWF   XmodemProcessState
                        BRA     XmodemTestLoopNxt
XmodemTestLoopF_Err:
; send 'NAK'
                        MOVLW   _XmodemNAK
                        CALL    PutByteToTX1_Queue
                        BRA     XmodemTestLoop02
XmodemTestLoopF_Fin:
; normal exit
; send 'ACK'
                        MOVLW   _XmodemACK
                        CALL    PutByteToTX1_Queue
                        BRA     XmodemTestExit
XmodemTestLoop02:
#if 0
; get data from COM1
                CALL    RX1_QueueStatusEmpty
                BZ      XmodemTestLoop03 ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
XmodemTestLoop03:
; get data from COM2
                CALL    RX2_QueueStatusEmpty
                BZ      XmodemTestLoop04 ; still no data from SERIAL1
                        CALL    GetByteFromRX2_Queue
XmodemTestLoop04:
#endif
                        CALL    ModemIncTimeTimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    XmodemTestLoop01
; timeout
; send 'NAK'
                        MOVLW   _XmodemNAK
                        CALL    PutByteToTX1_Queue
                        DECFSZ  XmodemRetryCounter,f
                        BRA     XmodemTestLoop00        ; try over again
;                        BRA     XmodemTestExit
XmodemTestExit:
; Flush SERIAL1 and Serial2 buffers
XmodemFlush:
                        CALL    RX_TX1
                        CALL    RX_TX2
;                        CALL    MRX_TX
                CALL    RX1_QueueStatusEmpty
                BZ      XmodemFlush01 ; still no data from SERIAL1
                CALL    GetByteFromRX1_Queue
XmodemFlush01:
                CALL    RX2_QueueStatusEmpty
                BZ      XmodemFlush02 ; still no data from SERIAL2
                CALL    GetByteFromRX2_Queue
XmodemFlush02:
                CALL    TX1_QueueStatusEmpty
                BNZ     XmodemFlush             ; still data to be sent
                CALL    TX2_QueueStatusEmpty
                BNZ     XmodemFlush             ; still data to be sent
#endif
                RETURN
#if 1
;--------------------------------------------------------------------
SendXmodemBufferToSerial2:
                        LFSR    FSR0,XmodemReadBuffer
                        MOVLW   D'128'
                        MOVWF   XmodemByteCounter
SendXmodemBufferToSerial2A:
                        MOVF    POSTINC0,w
                        CALL    PutByteToTX2_Queue
                        DECFSZ  XmodemByteCounter,f
                        BRA     SendXmodemBufferToSerial2A
                        RETURN

;--------------------------------------------------------------------
XmodemProcessInit:
; initialize variables
                        MOVLW   0x01                    ; initial value
                        MOVWF   XmodemBlockNumberPrev

                        MOVLW   _XmodemWaitStart
                        MOVWF   XmodemProcessState
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if _FinishedOk or _FinishedErr
XmodemProcess:
; keep WREG
                                MOVWF   XmodemTempChar

                        MOVF    XmodemProcessState,w

                                MOVLW   _NumberOfXmodemProcessStates
                                SUBWF   XmodemProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    XmodemBranchError                ; C=0 if (-)
                                MOVF    XmodemProcessState,w
                                MOVWF   ProcessMdmOffsetL
                                CLRF    ProcessMdmOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    ProcessMdmOffsetL,f
                                RLCF    ProcessMdmOffsetH,f
                                RLCF    ProcessMdmOffsetL,f
                                RLCF    ProcessMdmOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW XmodemBranchTable            ;
                                ADDWF   ProcessMdmOffsetL,f             ;
                                MOVLW   HIGH XmodemBranchTable
                                ADDWFC  ProcessMdmOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMdmOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
XmodemBranchTable:
_XmodemWaitStart                EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 00
                                GOTO    XmodemWaitStart
_XmodemWaitBlockNumber          EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemWaitBlockNumber
_XmodemWaitBlockNumberC         EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemWaitBlockNumberC
_XmodemReadData                 EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemReadData
_XmodemReadChecksum             EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemReadChecksum
_XmodemFinishedOk               EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemFinishedOk
_XmodemFinishedErr              EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemFinishedErr
_XmodemFinishedFin              EQU     ($-XmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    XmodemFinishedFin
XmodemBranchTable_End           EQU     $
_NumberOfXmodemProcessStates    EQU     (XmodemBranchTable_End-XmodemBranchTable)/_NEXT_CMD
XmodemBranchError:               
; System error
                        MOVLW   _XmodemBranchError       ; error code
                        GOTO    CriticalErrorHalt
                        RETURN

;--------------------------------------------------------------------
XmodemProcessRetZ:
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
XmodemProcessRetNZ:
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
XmodemWaitStart:
                        MOVLW   _XmodemSOH
                        SUBWF    XmodemTempChar,w
                        BZ      XmodemWaitStart01       ; Start detected
                        MOVLW   _XmodemEOT
                        SUBWF    XmodemTempChar,w
                        BZ      XmodemWaitStart02       ; EOT detected
                        BRA     XmodemWaitStartRet
; change state
XmodemWaitStart01:
                        MOVLW   _XmodemWaitBlockNumber
                        MOVWF   XmodemProcessState
                        BRA     XmodemWaitStartRet
; change state
XmodemWaitStart02:
                        MOVLW   _XmodemFinishedFin
                        MOVWF   XmodemProcessState
                        BRA     XmodemWaitStartRet
XmodemWaitStartRet:
                        BRA     XmodemProcessRetNZ
;                        RETURN
;--------------------------------------------------------------------
XmodemWaitBlockNumber:
                        MOVF    XmodemTempChar,w
                        MOVWF   XmodemBlockNumber
; Compare with Previous block number of the correct block
                        SUBWF   XmodemBlockNumberPrev,w
                        MOVLW   _XmodemWaitBlockNumberC         ; change state (assume success)
                        BTFSS   STATUS,Z
                        MOVLW   _XmodemFinishedErr              ; change state
                        MOVWF   XmodemProcessState
                        BRA     XmodemProcessRetNZ
;                        RETURN
;--------------------------------------------------------------------
XmodemWaitBlockNumberC:
                        MOVF    XmodemBlockNumber,w
                        SUBLW   0xFF
                        SUBWF    XmodemTempChar,w
                        BNZ      XmodemWaitBlockNumberC_Ret
; block # verified OK
; change state
; initialize variables
                        CLRF    XmodemChecksum
                        CLRF    XmodemByteCounter
                        MOVLW   _XmodemReadData
                        MOVWF   XmodemProcessState
XmodemWaitBlockNumberC_Ret:
                        BRA     XmodemProcessRetNZ
;                        RETURN

;--------------------------------------------------------------------
XmodemReadData:
; place current byte to buffer
                        LFSR    FSR0,XmodemReadBuffer
                        MOVF    XmodemByteCounter,w
                        ADDWF   FSR0L,f
                        MOVLW   0x00
                        ADDWFC  FSR0H,f

                        MOVF    XmodemTempChar,w
                        MOVWF   INDF0
; update checksum
                        ADDWF   XmodemChecksum,f
; inc
                        INCF    XmodemByteCounter,f
                        MOVF    XmodemByteCounter,w
                        MOVLW   D'128'
                        SUBWF   XmodemByteCounter,w
                        BNC     XmodemReadData01
; >=d'128'
                        MOVLW   _XmodemReadChecksum
                        MOVWF   XmodemProcessState
                        BRA     XmodemReadDataRet
XmodemReadData01:
;                        BRA     XmodemReadDataRet
XmodemReadDataRet:
                        BRA     XmodemProcessRetNZ
;                        RETURN
;--------------------------------------------------------------------
XmodemReadChecksum:
                        MOVF    XmodemTempChar,w
; verify checksum
                        XORWF   XmodemChecksum,w
                        BZ      XmodemReadChecksumOk
; incorrect checksum
                        MOVLW   _XmodemFinishedErr
                        MOVWF   XmodemProcessState
                        BRA     XmodemProcessRetNZ
XmodemReadChecksumOk:
; expect next block number for future reading
                        INCF    XmodemBlockNumber,w
                        MOVWF   XmodemBlockNumberPrev

                        MOVLW   _XmodemFinishedOk
                        MOVWF   XmodemProcessState
                        BRA     XmodemProcessRetZ
XmodemReadChecksumRet:
                        RETURN
;--------------------------------------------------------------------
XmodemFinishedOk:
                        BRA     XmodemProcessRetZ
;                        RETURN
;--------------------------------------------------------------------
XmodemFinishedErr:
                        BRA     XmodemProcessRetZ
;                        RETURN
;--------------------------------------------------------------------
XmodemFinishedFin:
                        BRA     XmodemProcessRetZ
;                        RETURN

#endif
#if 0
;--------------------------------------------------------------------
; Display welcome message
                        MOVLW   HIGH    ModemTestWelcomeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW             ModemTestWelcomeMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage

                        CALL    ResetModem
;                       RCALL   InitSerial1
;                       CALL    EnableInterrupts
        CALL    ModemProcessInit
ModemTestLoop:
                        CALL    RX_TX1
                        CLRWDT
; check data from the modem
                        CALL    MRX_TX

        CALL    MRX_QueueStatusEmpty
        BZ      ModemTestLoop01         ; no data from the modem
; we have data from the modem - send them to COM1
        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX1_Queue
ModemTestLoop01:
; get data from COM1
                CALL    RX1_QueueStatusEmpty
                BZ      ModemTestLoop02 ; still no data from SERIAL1

                        CALL    GetByteFromRX1_Queue
                        BZ      RX_COM1_Error01
                        MOVWF   temp
; check for _ESC
                        MOVLW   ESC
                        SUBWF   temp,w
                        BZ      ModemTestExit
; send char from SERIAL1 to modem
        MOVF    temp,w
        CALL    PutByteToMTX_Queue
ModemTestLoop02:
                        GOTO    ModemTestLoop
ModemTestExit:
                        CALL    ResetModem
;--------------------------------------------------------------------
#endif

#if 0
;--------------------------------------------------------------------
; in: FSR1 - Data block
; out: XmodemCRC_H, XmodemCRC_L
XmodemCRC_Calc:
                MOVLW   D'128'   ; block size
                MOVWF   XmodemBlockSize
; initialize CRC
                CLRF    XmodemCRC_H
                CLRF    XmodemCRC_L
XmodemCRC_Calc01:
                DECF    XmodemBlockSize,f
                INCF    XmodemBlockSize,w
                BZ      XmodemCRC_CalcFin
; calculations
                MOVF    INDF1,w
                XORWF   XmodemCRC_H,f

                MOVLW   D'8'
                MOVWF   xCRC_Counter
XmodemCRC_Calc02:
                BTFSS   XmodemCRC_H,7
                BRA     XmodemCRC_Calc02A
;
                BCF     STATUS,C
                RLCF    XmodemCRC_L,f
                RLCF    XmodemCRC_H,f
                MOVLW   0x10
                XORWF   XmodemCRC_H,f
                MOVLW   0x21
                XORWF   XmodemCRC_L,f
                BRA     XmodemCRC_Calc02F
XmodemCRC_Calc02A:
                BCF     STATUS,C
                RLCF    XmodemCRC_L,f
                RLCF    XmodemCRC_H,f

;                BRA     XmodemCRC_Calc02F
XmodemCRC_Calc02F:
                DECFSZ  xCRC_Counter,f
                BRA     XmodemCRC_Calc02

                BRA     XmodemCRC_Calc01

XmodemCRC_CalcFin:
                RETURN
#endif
