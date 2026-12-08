;--------------------------------------------------------------------
; bldr.asm - bootloader routines
; modified: 2006-0103

; Note: interrupts must NOT be used

;#define BLDR_SERIAL1_SPBRG_VALUE     (CLOCK/D'9600'/D'16'-1)

; RAM used:
;       WriteEnableFlag EQU     BASERAM+0x00    ; any page
;       CounterL        EQU     BASERAM+0x01    ; any page
;       CounterH        EQU     BASERAM+0x02    ; any page
;       AddressH        EQU     BASERAM+0x03
;       AddressL        EQU     BASERAM+0x04
; BldrKeepFSR2H         EQU     BASERAM+0x05    ; any page
; BldrKeepFSR2L         EQU     BASERAM+0x06    ; any page

; 1 block = 128 bytes
;BlockNumberH
;BlockNumberL

;--------------------------------------------------------------------
Bootloader:
                        CALL    BldrHW_Init
; check remote flash update flag
                        CALL    CheckUpdatexFlag
                        BTFSS   STATUS,Z
                        BRA     BootloaderFinish
; update needed
                        GOTO    UpdateX_Entry
; Bootloader code for SERIAL1
BootloaderLocal:
;                        CALL    BldrHW_Init
; turn on modem LEDs
                                BCF     LATA,_MODEM_STATUS_LED

                                CALL    BldrLEDon

                CALL    BldrInitSerial1

;     CALL    InitSerial2                        ; $$$
#if 0
; wait for BS to enter bootloader code
                        CALL    SetBldr3_SecTimeout
                        CALL    BldrClearElapsedTime
BldrWaitLoop01:
                        CALL    BldrRX_TX1
; get data from the SERIAL1
                        CALL    BldrRX1_QueueStatusEmpty
                        BZ      BldrWaitLoop02 ; still no data from the SERIAL1
                        CALL    BldrGetByteFromRX1_Queue
                        SUBLW   BS
                        BZ      BldrNxt01
BldrWaitLoop02:
                        CALL    BldrIncTimeTimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    BldrWaitLoop01
; timeout
                        BRA     BootloaderFinish
BldrNxt01:
#endif
                        CALL    BldrDisplayPrompt
; init variables
                        CALL    BXmodemProcessInit

                        CALL    ResetBlockNumber
#if 0
BldrWaitLoop03:
                        CALL    BldrRX_TX1
; get data from the SERIAL1
                        CALL    BldrRX1_QueueStatusEmpty
                        BZ      BldrWaitLoop02 ; still no data from the modem
                        CALL    BldrGetByteFromRX1_Queue
#endif                        BRA     BldrWaitLoop03

; flag to reduce possibility of accidential writing to FLASH memory
        MOVLW   0x12
        MOVWF   WriteEnableFlag

BXmodemTestLoopNxt:
                        MOVLW   D'10'
                        MOVWF   XmodemRetryCounter
BXmodemTestLoop00:

                        CALL    SetBldr10_SecTimeout
                        CALL    BldrClearElapsedTime
BXmodemTestLoop01:
                        CALL    BldrRX_TX1
;                        CALL    RX_TX2
; get data from the Modem
                CALL    BldrRX1_QueueStatusEmpty
                BZ      BXmodemTestLoop02 ; still no data from the SERIAL1
                        CALL    BldrGetByteFromRX1_Queue
;                        CALL    PutByteToTX2_Queue

                        CALL    BXmodemProcess
                        BZ      BXmodemTestLoopF         ; finished
                        CALL    BldrClearElapsedTime
                        BRA     BXmodemTestLoop02
; check Xmodem process state
BXmodemTestLoopF:
                        MOVLW   _BXmodemFinishedOk
                        SUBWF   XmodemProcessState,w
                        BZ      BXmodemTestLoopF_OK
                        MOVLW   _BXmodemFinishedErr
                        SUBWF   XmodemProcessState,w
                        BZ      BXmodemTestLoopF_Err
                        MOVLW   _BXmodemFinishedFin
                        SUBWF   XmodemProcessState,w
                        BZ      BXmodemTestLoopF_Fin
; error
                BRA     BXmodemTestLoopF_Err
                        BRA     BXmodemTestLoop02
BXmodemTestLoopF_OK:
; send 'ACK'
                        MOVLW   _XmodemACK
                        CALL    BldrPutByteToTX1_Queue
; update PROGRAM MEMORY
                        CALL    WriteBufferToFlash      ; block of 128 bytes
                        BNZ     BXmodemTestLoopF_Stop   ; $$$
                        CALL    IncBlockNumber
                        MOVLW   0x02*2                    ; 0x020000 =D'131072' bytes
                        SUBWF   BlockNumberH,w
                        BC      BXmodemTestLoopF_Stop ; >=Max
BXmodemTestLoopF_OK2:
;                        CALL    SendXmodemBufferToSerial2
                        MOVLW   _BXmodemWaitStart                ; prepare for the next data packet
                        MOVWF   XmodemProcessState
                        BRA     BXmodemTestLoop00       ;Nxt
BXmodemTestLoopF_Err:
; send 'NAK'
                        MOVLW   _XmodemNAK
                        CALL    BldrPutByteToTX1_Queue
                        BRA     BXmodemTestLoop02
BXmodemTestLoopF_Fin:
; normal exit
; send 'ACK'
                        MOVLW   _XmodemACK
                        CALL    BldrPutByteToTX1_Queue
                        BRA     BootloaderFinOK
BXmodemTestLoopF_Stop:
; normal exit on overflow ( > max address )
; send 'CAN'
;                        MOVLW   _XmodemCAN
;                        CALL    BldrPutByteToTX1_Queue
                        BRA     BootloaderFinOK         ; BXmodemTestExit
BXmodemTestLoop02:
                        CALL    BldrIncTimeTimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    BXmodemTestLoop01
; timeout
; send 'NAK'
                        MOVLW   _XmodemNAK
                        CALL    BldrPutByteToTX1_Queue
                        DECFSZ  XmodemRetryCounter,f
                        BRA     BXmodemTestLoop00       ; try over again
                        BRA     BXmodemTestExit         ; 

BXmodemTestExit:
; Flush SERIAL1 and Serial2 buffers
                        CALL    BXmodemFlush
                        GOTO    BootloaderFinish
; finished
BootloaderFinOK:
;                        Call    BldrDisplaySuccess
                        CALL    BXmodemFlush
; slow FLASH
; turn on modem LEDs
                        MOVLW   D'10'
                        MOVWF   HexValue
BootloaderFinOK01:
;                        CALL    BldrLEDon
                                BSF     LATD,_MODEM_RX_LED
                        CALL    BldrDelayLong
                                BSF     LATD,_MODEM_TX_LED
                        CALL    BldrDelayLong
                                BSF     LATA,_MODEM_CD_LED
                        CALL    BldrDelayLong
                        CALL    BldrLEDoff
                        CALL    BldrDelayLong
                        DECFSZ  HexValue,f
                        BRA     BootloaderFinOK01
; successful update
                        CALL    ClearUpdatexFlag
                        GOTO    BootloaderFinish

#if 0
;--------------------------------------------------------------------
BXmodemFlushS2:
                        CALL    RX_TX2
                CALL    RX2_QueueStatusEmpty
                BZ      BXmodemFlush02 ; still no data from SERIAL2
                CALL    GetByteFromRX2_Queue
BXmodemFlush02:
                CALL    BldrTX1_QueueStatusEmpty
                BNZ     BXmodemFlushS2             ; still data to be sent
                CALL    TX2_QueueStatusEmpty
                BNZ     BXmodemFlushS2             ; still data to be sent
                RETURN
#endif

;--------------------------------------------------------------------
; out: zero flag is set if there is a need to update FLASH program memory
CheckUpdatexFlag:
                        MOVLW   HIGH    _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    BldrIntEE_Read
                        IORLW   0x00
                        RETURN
;--------------------------------------------------------------------
SetUpdatexFlag:
                        MOVLW   HIGH    _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressL
                        MOVLW   0x00
                        CALL    BldrIntEE_Write
                        RETURN
;--------------------------------------------------------------------
ClearUpdatexFlag:
                        MOVLW   HIGH    _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_UpdateX_Flag
                        MOVWF   iEE_AddressL
                        MOVLW   0xFF
                        CALL    BldrIntEE_Write
                        RETURN

;--------------------------------------------------------------------
BootloaderFinError:
                        MOVLW   0xFF
                        MOVWF   HexValue
BootloaderFinErrorLoop:
                        CALL    BldrLEDon
                        CALL    BldrDelayShort
                        CALL    BldrLEDoff
                        CALL    BldrDelayShort

                        DECFSZ  HexValue,f
                        BRA     BootloaderFinErrorLoop
; Delay
                        GOTO    BootloaderFinish

;--------------------------------------------------------------------
BXmodemFlush:
                        CALL    BldrRX_TX1
;                        CALL    RX_TX2
                CALL    BldrRX1_QueueStatusEmpty
                BZ      BXmodemFlush01 ; still no data from SERIAL1
                CALL    BldrGetByteFromRX1_Queue
BXmodemFlush01:
;                CALL    RX2_QueueStatusEmpty
;                BZ      BXmodemFlush02 ; still no data from SERIAL2
;                CALL    GetByteFromRX2_Queue
;BXmodemFlush02:
                CALL    BldrTX1_QueueStatusEmpty
                BNZ     BXmodemFlush             ; still data to be sent
;                CALL    TX2_QueueStatus
;                BNZ     BXmodemFlush             ; still data to be sent
                        RETURN

;--------------------------------------------------------------------
BldrLEDon:
                                BSF     LATA,_MODEM_CD_LED
                                BSF     LATD,_MODEM_RX_LED
                                BSF     LATD,_MODEM_TX_LED
                        RETURN
;--------------------------------------------------------------------
BldrLEDoff:
                                BCF     LATA,_MODEM_CD_LED
                                BCF     LATD,_MODEM_RX_LED
                                BCF     LATD,_MODEM_TX_LED
                        RETURN
                        
;--------------------------------------------------------------------
BldrDelayShort:
                        MOVLW   0x20
                        MOVFF   WREG,CounterH
                        BRA     BldrDelayLong01
BldrDelayLong:
                        MOVLW   0xFF
                        MOVFF   WREG,CounterH
BldrDelayLong01:
                        MOVLW   0xFF
                        MOVFF   WREG,CounterL
BldrDelayLong02:
                        CLRWDT
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        MOVFF   CounterL,WREG
                        DECF    WREG,f
                        MOVFF   WREG,CounterL
                        BTFSS   STATUS,Z
                        BRA     BldrDelayLong02

                        MOVFF   CounterH,WREG
                        DECF    WREG,f
                        MOVFF   WREG,CounterH
                        BTFSS   STATUS,Z
                        BRA     BldrDelayLong02
                        RETURN
                        
;--------------------------------------------------------------------
ResetBlockNumber:
                        CLRF    BlockNumberH
                        CLRF    BlockNumberL
                        RETURN

;--------------------------------------------------------------------
IncBlockNumber:
                        INCF    BlockNumberL,f
                        BTFSC   STATUS,Z
                        INCF    BlockNumberH,f
                        RETURN

;--------------------------------------------------------------------
; in: BlockNumberH, BlockNumberL, XmodemReadBuffer (128 bytes)
; out: zero flag is set if OK (address is valid == < PROGRAM_MEM_SIZE)
WriteBufferToFlash:

; check address range
; BOOTLOADER_SIZE == 0x1000
; PROGRAM_MEM_SIZE == 0x20000 (128Kbytes)
; this equals BlockNumberH=0x00..0x01
#if BOOTLOADER_SIZE == 0x1000
                        MOVLW   0x02*2          ; considering block size=128 bytes (not 256)
                        SUBWF   BlockNumberH,w
                        BC      WriteBufferToFlashRetNZ ; >Max
; address range valid (inside PROGRAM MEMORY AREA)
#else
#if BOOTLOADER_SIZE == 0x2000
                        MOVLW   0x04*2          ; considering block size=128 bytes (not 256)
                        SUBWF   BlockNumberH,w
                        BC      WriteBufferToFlashRetNZ ; >Max
; address range valid (inside PROGRAM MEMORY AREA)
#else
        ERROR   "Unsupported Bootloader size.
#endif
#endif

                        CALL    CheckBldrRange
                        BNZ     WriteBufferToFlashRetZ  ; skip Bootloader area
; prepare initial address
;                       CLRF    AddressG
;                       CLRF    AddressH
                        CLRF    AddressL

                        BCF     STATUS,C
                        RRCF    BlockNumberH,w
                        MOVWF   AddressG

                        RRCF    BlockNumberL,w
                        MOVWF   AddressH
                        RRCF    AddressL,f
; set LED
                                BSF     LATA,_MODEM_STATUS_LED
; $$$

; set pointer to data
                        LFSR    FSR2,XmodemReadBuffer   ; first 64 bytes
        MOVLW   0x12
        MOVFF   WREG,WriteEnableFlag
                        CALL    WriteToProgramMemory
; 
                        MOVLW   D'64'
                        ADDWF   AddressL,f
;                        MOVLW   0x00
;                        ADDWFC  AddressH,f
                        LFSR    FSR2,XmodemReadBuffer+D'64'     ; second 64 bytes
        MOVLW   0x12
        MOVFF   WREG,WriteEnableFlag
                        CALL    WriteToProgramMemory
; clear LED
                                BCF     LATA,_MODEM_STATUS_LED
; $$$
; success
WriteBufferToFlashRetZ:
                        BSF     STATUS,Z
                        RETLW   0x00
; failure
WriteBufferToFlashRetNZ:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; in: BlockNumberH, BlockNumberL
; out: zero flag is clear if Bootloader area
CheckBldrRange:
; Compare higher bytes
                        MOVLW   HIGH (BOOTLOADER_SIZE>>7)              ;
                        SUBWF   BlockNumberH,w          ;W:=ElapsedTimeH-nn
                        BNZ     CheckBldrRangeNZ
                        MOVLW   LOW (BOOTLOADER_SIZE>>7)              ;
                        SUBWF   BlockNumberL,w          ;W:=ElapsedTimeH-nn
CheckBldrRangeNZ:
                        
                        BNC     CheckBldrRangeErr
;CheckBldrRangeOk:
                        BSF     STATUS,Z
                        RETLW   0x00
CheckBldrRangeErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
BXmodemProcessInit:
; initialize variables
                        MOVLW   0x01                    ; initial value
                        MOVWF   XmodemBlockNumberPrev

                        MOVLW   _BXmodemWaitStart
                        MOVWF   XmodemProcessState
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if _FinishedOk or _FinishedErr
BXmodemProcess:
; keep WREG
                                MOVWF   XmodemTempChar

                        MOVF    XmodemProcessState,w

                                MOVLW   _NumberOfBXmodemProcessStates
                                SUBWF   XmodemProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    BXmodemBranchError                ; C=0 if (-)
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
                                MOVLW   LOW BXmodemBranchTable            ;
                                ADDWF   ProcessMdmOffsetL,f             ;
                                MOVLW   HIGH BXmodemBranchTable
                                ADDWFC  ProcessMdmOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMdmOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
BXmodemBranchTable:
_BXmodemWaitStart               EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 00
                                GOTO    BXmodemWaitStart
_BXmodemWaitBlockNumber         EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemWaitBlockNumber
_BXmodemWaitBlockNumberC        EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemWaitBlockNumberC
_BXmodemReadData                EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemReadData
_BXmodemReadChecksum            EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemReadChecksum
_BXmodemFinishedOk              EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemFinishedOk
_BXmodemFinishedErr             EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemFinishedErr
_BXmodemFinishedFin             EQU     ($-BXmodemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BXmodemFinishedFin
BXmodemBranchTable_End          EQU     $
_NumberOfBXmodemProcessStates    EQU     (BXmodemBranchTable_End-BXmodemBranchTable)/_NEXT_CMD
BXmodemBranchError:               
; System error
;                        MOVLW   _BXmodemBranchError       ; error code
;                        GOTO    CriticalErrorHalt
                        GOTO    BootloaderFinError
;                        RETURN

;--------------------------------------------------------------------
BXmodemProcessRetZ:
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
BXmodemProcessRetNZ:
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
BXmodemWaitStart:
                        MOVLW   _XmodemSOH
                        SUBWF    XmodemTempChar,w
                        BZ      BXmodemWaitStart01       ; Start detected
                        MOVLW   _XmodemEOT
                        SUBWF    XmodemTempChar,w
                        BZ      BXmodemWaitStart02       ; EOT detected
                        BRA     BXmodemWaitStartRet
; change state
BXmodemWaitStart01:
                        MOVLW   _BXmodemWaitBlockNumber
                        MOVWF   XmodemProcessState
                        BRA     BXmodemWaitStartRet
; change state
BXmodemWaitStart02:
                        MOVLW   _BXmodemFinishedFin
                        MOVWF   XmodemProcessState
                        BRA     BXmodemWaitStartRet
BXmodemWaitStartRet:
                        BRA     BXmodemProcessRetNZ
;                        RETURN
;--------------------------------------------------------------------
BXmodemWaitBlockNumber:
                        MOVF    XmodemTempChar,w
                        MOVWF   XmodemBlockNumber
; Compare with Previous block number of the correct block
                        SUBWF   XmodemBlockNumberPrev,w
                        MOVLW   _BXmodemWaitBlockNumberC         ; change state (assume success)
                        BTFSS   STATUS,Z
                        MOVLW   _BXmodemFinishedErr              ; change state
                        MOVWF   XmodemProcessState
                        BRA     BXmodemProcessRetNZ
;                        RETURN
;--------------------------------------------------------------------
BXmodemWaitBlockNumberC:
                        MOVF    XmodemBlockNumber,w
                        SUBLW   0xFF
                        SUBWF   XmodemTempChar,w
                        BNZ     BXmodemWaitBlockNumberC_Ret
; block # verified OK
; change state
; initialize variables
                        CLRF    XmodemChecksum
                        CLRF    XmodemByteCounter
                        MOVLW   _BXmodemReadData
                        MOVWF   XmodemProcessState
BXmodemWaitBlockNumberC_Ret:
                        BRA     BXmodemProcessRetNZ
;                        RETURN

;--------------------------------------------------------------------
BXmodemReadData:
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
                        BNC     BXmodemReadData01
; >=d'128'
                        MOVLW   _BXmodemReadChecksum
                        MOVWF   XmodemProcessState
                        BRA     BXmodemReadDataRet
BXmodemReadData01:
;                        BRA     BXmodemReadDataRet
BXmodemReadDataRet:
                        BRA     BXmodemProcessRetNZ
;                        RETURN
;--------------------------------------------------------------------
BXmodemReadChecksum:
                        MOVF    XmodemTempChar,w
; verify checksum
                        XORWF   XmodemChecksum,w
                        BZ      BXmodemReadChecksumOk
; incorrect checksum
                        MOVLW   _BXmodemFinishedErr
                        MOVWF   XmodemProcessState
                        BRA     BXmodemProcessRetNZ
BXmodemReadChecksumOk:
; expect next block number for future reading
                        INCF    XmodemBlockNumber,w
                        MOVWF   XmodemBlockNumberPrev

                        MOVLW   _BXmodemFinishedOk
                        MOVWF   XmodemProcessState
                        BRA     BXmodemProcessRetZ
;BXmodemReadChecksumRet:
;                        RETURN
;--------------------------------------------------------------------
BXmodemFinishedOk:
                        BRA     BXmodemProcessRetZ
;                        RETURN
;--------------------------------------------------------------------
BXmodemFinishedErr:
                        BRA     BXmodemProcessRetZ
;                        RETURN
;--------------------------------------------------------------------
BXmodemFinishedFin:
                        BRA     BXmodemProcessRetZ
;                        RETURN

;--------------------------------------------------------------------
; Display prompt
BldrDisplayPrompt:
                        MOVLW   HIGH    BootloaderMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BootloaderMessage
                        MOVWF   TBLPTRL
                        BRA     BldrDisplayMessage

;--------------------------------------------------------------------
; Display success message
BldrDisplaySuccess:
                        MOVLW   HIGH    BldrSuccessMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BldrSuccessMessage
                        MOVWF   TBLPTRL
                        BRA     BldrDisplayMessage

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
BldrDisplayMessage:
                        MOVLW   0xFF
                        MOVWF   ByteCounter
BldrDisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      BldrDisplayMessageRet
                        CLRWDT
                        CALL    BldrPutByteToTX1_Queue              ; M_SendChar
                        DECF    ByteCounter,f
                        BZ      BldrDisplayMessageRetErr
                        BRA     BldrDisplayMessage01
BldrDisplayMessageRet:
                        RETURN
BldrDisplayMessageRetErr:
;                        MOVLW   _NoEndOfDataDetected
;                        CALL    CriticalErrorReboot
                        GOTO    BootloaderFinError
;                        BRA     BldrDisplayMessageRet

;--------------------------------------------------------------------
; "<CR><LF>MD2_Bootloader>"
BootloaderMessage:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2','_'
                        DB      'B','o'
                        DB      'o','t'
                        DB      'l','o'
                        DB      'a','d'
                        DB      'e','r'
                        DB      '>',0x00

;--------------------------------------------------------------------
; "<CR><LF>Update successful.<CR><LF>"
BldrSuccessMessage:
                        DB      CR,LF
                        DB      'U','p'
                        DB      'd','a'
                        DB      't','e'
                        DB      ' ','s'
                        DB      'u','c'
                        DB      'c','e'
                        DB      's','s'
                        DB      'f','u'
                        DB      'l',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
; PBX/DEVICE PORT
BldrInitSerial1:
                BSF     TRISC,_RX1
                BCF     TRISC,_TX1

; HIGH SPEED select bit
                BSF     TXSTA1,BRGH

#if 0
                MOVLW   BLDR_SERIAL1_SPBRG_VALUE
                MOVWF   SPBRG1
#else
; read value from EEPROM
                        MOVLW   HIGH    _EEi_SERIAL1_SPBRG
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_SPBRG
                        MOVWF   iEE_AddressL
                        CALL    BldrIntEE_Read
                        CALL    BldrVerifySPBRG
                        MOVWF   SPBRG1
#endif

; enable serial port
                BSF     RCSTA1,SPEN

; additional bit
                BSF     TXSTA1,TX9D
                BSF     TXSTA1,TX9

; enable 8-bit reception
                BCF     RCSTA1,RX9

; init variables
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

; enable interrupts if needed
; RC1IE
; $$$
#if 0   ;HW_RX1_INTERRUPT
                BSF     PIE1,RC1IE
; set high priority
                BSF     IPR1,RC1IP
#else
                BCF     PIE1,RC1IE
#endif
; enable reception
                BSF     RCSTA1,CREN

; if interrupts used
; set TXIE
#if 0   ;HW_TX1_INTERRUPT
; hardware interrupts
                BSF     PIE1,TX1IE
                BSF     INTCON,PEIE
; set high priority
                BSF     IPR1,TX1IP
#else
                BCF     PIE1,TX1IE
#endif
; enable transmission
; set TXEN
                BSF     TXSTA1,TXEN
                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
BldrRX1_QueueStatusEmpty:
;RX1_QueueStatus:
;        BTFSC   Flag,_InterruptsEnabled
;        BCF     INTCON,GIE
                        MOVF    RX1_ByteCounterH,w
                        IORWF   RX1_ByteCounterL,w
;        BTFSC   Flag,_InterruptsEnabled
;        BSF     INTCON,GIE
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; in/out: RX1_DataPointerH, RX1_DataPointerL, 
;         RX1_ByteCounterH, RX1_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
BldrGetByteFromRX1_Queue:
; check integrity
;                RCALL   ChkRX1_DataPointersIntegrity
; check if have something in the RX queue
                CALL    BldrRX1_QueueStatusEmpty
                BNZ     BldrGetByteFromRX1_Queue01
; error (empty queue)
;BldrGetByteFromRX1_QueueEmptyError:
                MOVLW   0x00
                BSF     STATUS,Z
                BRA     BldrGetByteFromRX1_QueueRet
BldrGetByteFromRX1_Queue01:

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
                BNZ     BldrGetByteFromRX1_Queue01a
                MOVF    FSR2L,w
                SUBLW   LOW     RX1_DataBufferEnd
BldrGetByteFromRX1_Queue01a:
                BC      BldrGetByteFromRX1_Queue02  ; no correction needed
; select desired position from the beginning
                MOVLW   HIGH    RX1_DataBuffer
                MOVWF   FSR2H
                MOVLW   LOW     RX1_DataBuffer
                MOVWF   FSR2L
BldrGetByteFromRX1_Queue02:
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
BldrGetByteFromRX1_QueueRet:
                RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
BldrPutByteToTX1_Queue:
; keep WREG
                        MOVFF   WREG,QTX1_KeepWREG
; check integrity
;                        RCALL   ChkTX1_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _TX1_DataBufferLength
                        SUBWF   TX1_ByteCounterH,w
                        BNZ     BldrPutByteToTX1_Queue01
                        MOVLW   LOW     _TX1_DataBufferLength
                        SUBWF   TX1_ByteCounterL,w
                        BC      BldrPutByteToTX1_QueueFullErr               ; queue is full
BldrPutByteToTX1_Queue01:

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
                        BNZ     BldrPutByteToTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX1_DataBufferEnd
BldrPutByteToTX_Queue01a:
                        BC      BldrPutByteToTX1_Queue02    ; no correction needed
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
BldrPutByteToTX1_Queue02:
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
                        BRA     BldrPutByteToTX1_QueueRestW
BldrPutByteToTX1_QueueFullErr:
#if 0
; remove this later
                MOVLW   _TX1_QueueOverflowError
                CALL    CriticalErrorReboot     ; CriticalErrorNQT
#endif
; queue overflow error
                        BSF     STATUS,Z
BldrPutByteToTX1_QueueRestW:
                        MOVFF   QTX1_KeepWREG,WREG
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX_Temp
BldrGetByteFromTX1_Queue:
; check integrity
;                        RCALL   ChkTX1_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    BldrTX1_QueueStatusEmpty
                        BNZ     BldrGetByteFromTX1_Queue01
; error (empty queue)
;BldrGetByteFromTX1_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     BldrGetByteFromTX1_QueueRet
BldrGetByteFromTX1_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   TX1_DataPointerL,FSR2L
                        MOVFF   TX1_DataPointerH,FSR2H
                        MOVFF   POSTINC2,TX1_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX1_DataBufferEnd
                        BNZ     BldrGetByteFromTX1_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX1_DataBufferEnd
BldrGetByteFromTX1_Queue01a:
                BC      BldrGetByteFromTX1_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    TX1_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX1_DataBuffer
                        MOVWF   FSR2L
BldrGetByteFromTX1_Queue02:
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
BldrGetByteFromTX1_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
BldrTX1_QueueStatusEmpty:
                        MOVF    TX1_ByteCounterH,w
                        IORWF   TX1_ByteCounterL,w
                        RETURN

;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX1_INTERRUPT not used
; out: zero flag is set if RX/TX buffer overflow (or error condition)
BldrRX_TX1:
#if 1
; send using no interrupts
; check if we have something to send
                        CALL    BldrTX1_QueueStatusEmpty
                        BZ      BldrRX_TX1_NothingToSend    ; empty queue
; send current byte from TX_Queue if we can
                        CALL    BldrHW_SerialCheckTX1_Status
                        BNZ     BldrRX_TX1_01       ; previous data in TXREG still not sent
; data sent
                        CALL    BldrGetByteFromTX1_Queue
                        BNZ     BldrRX_TX1_00
; should never happen
;;                MOVLW   _RX_TX1_ShouldNeverHappenError
;;                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     BldrRX_TX1_Error
BldrRX_TX1_00:
;                       CALL    BldrHW_SerialSendByte1
                BSF     TXSTA1,TX9D
                        MOVWF   TXREG1
;;              BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
;;              CALL    QT_SendChar
                        BRA     BldrRX_TX1_01
BldrRX_TX1_Err01:
;                       BRA     RX_TX1_Error
;                       BRA     RX_TX1_01
BldrRX_TX1_01:
BldrRX_TX1_NothingToSend:
#endif

#if 1   ;!HW_RX1_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR1,RC1IF      ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     BldrRX1_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
                BTFSS   Flag,_RX1_Performance
                BRA     BldrRX_TX1_01ss
;;                MOVLW   _RX1_PossibleDataLoss
;;                CALL    CriticalErrorReboot     ; CriticalError
BldrRX_TX1_01ss:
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
                        RCALL   BldrPutByteToRX1_Queue      ;
                        BZ      BldrRX_TX1_Err01
                BTFSC   Flag,_RX1_Error
                BRA     BldrRX_TX1_Error
BldrRX1_DataNotReceived:
; reset flag
                BCF     Flag,_RX1_Performance
#else
; nothing is done here - ISR is used
#endif
; result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
BldrRX_TX1_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
BldrPutByteToRX1_Queue:
; keep WREG
                        MOVFF   WREG,RXQ_Temp1
; check integrity
;                        RCALL   ChkRX1_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
                        MOVLW   HIGH    _RX1_DataBufferLength
                        SUBWF   RX1_ByteCounterH,w
                        BNZ     BldrPutByteToRX1_Queue01
                        MOVLW   LOW     _RX1_DataBufferLength
                        SUBWF   RX1_ByteCounterL,w
                        BZ      BldrPutByteToRX1_QueueFullErr              ; queue is full
BldrPutByteToRX1_Queue01:
; we have free space in buffer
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
                        BNZ     BldrPutByteToRX1_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     RX1_DataBufferEnd
BldrPutByteToRX1_Queue01a:
                        BC      BldrPutByteToRX1_Queue02   ; no correction needed
; select desired position from the beginning
                        MOVLW   LOW     _RX1_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _RX1_DataBufferLength
                        SUBWFB  FSR2H,f
BldrPutByteToRX1_Queue02:
; place data there
                        MOVFF   RXQ_Temp1,INDF2
; increment counter
                        INCF    RX1_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    RX1_ByteCounterH,f
; Result is OK
                        BCF     STATUS,Z
                        BRA     BldrPutByteToRX1_QueueRestW
BldrPutByteToRX1_QueueFullErr:
#if 0
; remove this later
        MOVLW   _RX1_QueueOverflowError
        CALL    CriticalErrorReboot
#endif
; Queue overflow
                        BSF     STATUS,Z
; Restore W
BldrPutByteToRX1_QueueRestW:
                        MOVFF   RXQ_Temp1,WREG
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
BldrHW_SerialCheckTX1_Status:
; check if TX register is empty (data sent)
                        ANDLW   0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;                       BTFSS   TXSTA1,TRMT

                        BTFSS   PIR1,TX1IF      ; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
                        ADDLW   0x01
                        RETURN
;--------------------------------------------------------------------
; in: W: byte to send
BldrHW_SerialSendByte1:
; load data to the TXREG to start transmission
                        MOVWF   TXREG1
                        RETURN

;--------------------------------------------------------------------
_Bldr3_SecTimeout       EQU     D'1000'         ;
_Bldr3_SecTimeoutG      EQU     D'2'
SetBldr3_SecTimeout:
                        MOVLW   _Bldr3_SecTimeoutG
                        MOVWF   BldrTimeoutG
                        MOVLW   HIGH    _Bldr3_SecTimeout
                        MOVWF   BldrTimeoutH
                        MOVLW   LOW     _Bldr3_SecTimeout
                        MOVWF   BldrTimeoutL
                        RETURN

;--------------------------------------------------------------------
_Bldr10_SecTimeout       EQU     D'3000'         ;
_Bldr10_SecTimeoutG      EQU     D'4'
SetBldr10_SecTimeout:
                        MOVLW   _Bldr10_SecTimeoutG
                        MOVWF   BldrTimeoutG
                        MOVLW   HIGH    _Bldr10_SecTimeout
                        MOVWF   BldrTimeoutH
                        MOVLW   LOW     _Bldr10_SecTimeout
                        MOVWF   BldrTimeoutL
                        RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
BldrClearElapsedTime:
                        CLRF    BldrElapsedTimeG
                        CLRF    BldrElapsedTimeH
                        CLRF    BldrElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
BldrIncElapsedTime:
                        INCFSZ  BldrElapsedTimeL,f
                        BRA     BldrIE0
                        INCFSZ  BldrElapsedTimeH,f
                        BRA     BldrIncElapsedTimeRet
                        INCF    BldrElapsedTimeG,f
                        RETURN
BldrIE0:
                        BRA     BldrIncElapsedTimeRet
BldrIncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
BldrIncTimeTimeoutCheck:
                        RCALL   BldrIncElapsedTime
;                       BRA     BldrTimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
BldrTimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    BldrTimeoutG,w         ;
                        SUBWF   BldrElapsedTimeG,w             ; W:=ElapsedTimeG-nn
                        BNZ     BldrTE_TimeoutG                ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    BldrTimeoutH,w         ;
                        SUBWF   BldrElapsedTimeH,w             ; W:=ElapsedTimeH-nn
                        BNZ     BldrTE_TimeoutL
; Compare lower bytes
                        MOVF    BldrTimeoutL,W         ;
                        SUBWF   BldrElapsedTimeL,w             ;W:=ElapsedTimeL-nn
                        BNC     BldrTE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
BldrTimeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BldrTE_TimeoutG:
                        BRA     BldrTE_TimeoutG1
BldrTE_TimeoutG1:
                        NOP
BldrTE_TimeoutL:
                        NOP
                        BNC     BldrTE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BldrTE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

#if 1
;--------------------------------------------------------------------
; in: AddressG, AddressH, AddressL - where to write to
; in: FSR2 - data to write (block of 32 words)
; in: WriteEnableFlag=0x12==enable write
; out: zero flag is set if error
WriteToProgramMemory:
; Program memory write routine
                        MOVF    AddressG,w      ; CODE_ADDR_UPPER ; Load TBLPTR with the base
                        MOVWF   TBLPTRU         ;  address of the memory block
                        MOVF    AddressH,w      ; MOVLW CODE_ADDR_HIGH
                        MOVWF   TBLPTRH
                        MOVF    AddressL,w      ; MOVLW CODE_ADDR_LOW
                        MOVWF   TBLPTRL
; keep FSR2
                MOVFF   FSR2H,BldrKeepFSR2H
                MOVFF   FSR2L,BldrKeepFSR2L
; ERASE_BLOCK:
                        BSF     EECON1,EEPGD ; point to FLASH program memory
                        BCF     EECON1,CFGS ; access FLASH program memory
; check enable write flag
        MOVFF   WriteEnableFlag,WREG
        SUBLW   0x12

        BTFSS   STATUS,Z
        BRA     WriteToProgramMemoryExit        ; BootloaderFinish
                        BSF     EECON1,WREN ; enable write to memory
                        BSF     EECON1,FREE ; enable Row Erase operation
;                        BCF     INTCON,GIE ; disable interrupts
                        MOVLW   0x55
                        MOVWF   EECON2 ; write 55h
                        MOVLW   0xAA
                        MOVWF   EECON2 ; write AAh
                        BSF     EECON1,WR ; start erase (CPU stall)

;                        BSF     INTCON,GIE ; re-enable interrupts
                        TBLRD*- ; dummy read decrement
;WRITE_BUFFER_BACK:
                        MOVLW   8 ; number of write buffer groups of 8 bytes
                        MOVFF   WREG,CounterH
PROGRAM_LOOP:
                        MOVLW   8 ; number of bytes in holding register
                        MOVFF   WREG,CounterL
WRITE_WORD_TO_HREGS:
                        MOVF    POSTINC2,w              ; get low byte of buffer data
                        MOVWF   TABLAT          ; present data to table latch
                        TBLWT+*                 ; write data, perform a short write
                                                ; to internal TBLWT holding register.
                        MOVFF   CounterL,WREG
                        DECF    WREG,f
                        MOVFF   WREG,CounterL
                        BTFSS   STATUS,Z
                        BRA     WRITE_WORD_TO_HREGS
;PROGRAM_MEMORY
                        BSF     EECON1,EEPGD ; point to FLASH program memory
                        BCF     EECON1,CFGS ; access FLASH program memory
; check enable write flag
        MOVFF   WriteEnableFlag,WREG
        SUBLW   0x12
        BTFSS   STATUS,Z
        BRA     WriteToProgramMemoryE01 ;BootloaderFinish
                        BSF     EECON1,WREN ; enable write to memory
;                        BCF     INTCON,GIE ; disable interrupts
                        MOVLW   0x55
                        MOVWF   EECON2 ; write 55h
                        MOVLW   0xAA
                        MOVWF   EECON2 ; write AAh
                        BSF     EECON1,WR ; start program (CPU stall)
;                        BSF     INTCON,GIE ; re-enable interrupts

                        MOVFF   CounterH,WREG
                        DECF    WREG,f
                        MOVFF   WREG,CounterH
                        BTFSS   STATUS,Z
                        BRA     PROGRAM_LOOP
                        BCF     EECON1,WREN ; disable write to memory
; verify written data
                        MOVF   AddressG,w            ; CODE_ADDR_UPPER ; Load TBLPTR with the base
                        MOVWF   TBLPTRU                 ; address of the memory block
                        MOVF    AddressH,w      ; MOVLW CODE_ADDR_HIGH
                        MOVWF   TBLPTRH
                        MOVF    AddressL,w      ; MOVLW CODE_ADDR_LOW
                        MOVWF   TBLPTRL

                MOVFF   BldrKeepFSR2H,FSR2H
                MOVFF   BldrKeepFSR2L,FSR2L

                        MOVLW   8 ; number of write buffer groups of 8 bytes
                        MOVFF   WREG,CounterH
PROGRAM_LOOP_VFY:
                        MOVLW   8 ; number of bytes in holding register
                        MOVFF   WREG,CounterL
VERIFY_WORD:
                        TBLRD*+                 ; 
                        MOVF    POSTINC2,w      ; 
                        SUBWF   TABLAT,w        ;
                        BNZ     WriteToProgramMemoryErr
                                                ;
                        MOVFF   CounterL,WREG
                        DECF    WREG,f
                        MOVFF   WREG,CounterL
                        BTFSS   STATUS,Z
                        BRA     VERIFY_WORD

                        MOVFF   CounterH,WREG
                        DECF    WREG,f
                        MOVFF   WREG,CounterH
                        BTFSS   STATUS,Z
                        BRA     PROGRAM_LOOP_VFY
; result is OK
                        BCF     STATUS,Z
                        RETLW   0xFF
WriteToProgramMemoryErr:
                        GOTO    BootloaderFinError
WriteToProgramMemoryE01:
        MOVLW   0x00
        MOVFF    WREG,WriteEnableFlag
WriteToProgramMemoryExit:
                        BSF     STATUS,Z
                        RETLW   0x00
#endif

;--------------------------------------------------------------------
; in: iEE_AddressH,iEE_AddressL,EE_Data
; in: WREG=EE_Data
BldrIntEE_Write:
                MOVFF   WREG,EE_Data
                        MOVFF   iEE_AddressH,WREG
                        MOVWF   EEADRH
                        MOVFF   iEE_AddressL,WREG
                        MOVWF   EEADR

                        MOVFF   EE_Data,WREG
                        MOVWF   EEDATA
; write procedure
                        BCF     EECON1,EEPGD    ; select DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,WREN     ; enable write

;                       CALL    DisableInterrupts       ; disable int
;		BCF	INTCON,GIE
                        MOVLW   0x55
                        MOVWF   EECON2
                        MOVLW   0xAA
                        MOVWF   EECON2
                        BSF     EECON1,WR
;                       CALL    EnableInterrupts        ; enable int
;		CALL	BldrTDisableInterrupts

; wait for WRITE to complete
BldrEE_WriteW:
                        CLRWDT
                        BTFSC   EECON1,WR       ; check if write complete
                        BRA     BldrEE_WriteW
;                       BTFSS   PIR2,EEIF
;                       BRA     EE_WriteW
; clear interrupt flag
                        BCF     PIR2,EEIF
                        BCF     EECON1,WREN     ; disable write
                        MOVFF   EE_Data,WREG
                        RETURN

;--------------------------------------------------------------------
; in: iEE_AddressH,iEE_AddressL,EE_Data
; out: EE_Data, w
BldrIntEE_Read:
                        MOVFF   iEE_AddressL,WREG
                        MOVWF   EEADR
                        MOVFF   iEE_AddressH,WREG
                        MOVWF   EEADRH

                        BCF     EECON1,EEPGD    ; point to DATA memory
                        BCF     EECON1,CFGS     ; Access program FLASH or Data EEPROM memory
                        BSF     EECON1,RD
                        MOVF    EEDATA,w
                        MOVFF   WREG,EE_Data
                        RETURN

;--------------------------------------------------------------------
; in: WREG=SPBRG data to verify
BldrVerifySPBRG:
                        MOVWF   temp
;                        MOVF    temp,w
                        SUBLW   (CLOCK/D'9600'/D'16'-1)         ; check for 9600
                        BZ      BldrVerifySPBRG_RetOk
                        MOVF    temp,w
                        SUBLW   (CLOCK/D'14400'/D'16'-1)        ; check for 14400
                        BZ      BldrVerifySPBRG_RetOk
                        MOVF    temp,w
                        SUBLW   (CLOCK/D'19200'/D'16'-1)        ; check for 19200
                        BZ      BldrVerifySPBRG_RetOk
                        MOVF    temp,w
                        SUBLW   (CLOCK/D'28800'/D'16'-1)        ; check for 28800
                        BZ      BldrVerifySPBRG_RetOk
                        MOVF    temp,w
                        SUBLW   (CLOCK/D'38400'/D'16'-1)        ; check for 38400
                        BZ      BldrVerifySPBRG_RetOk
                        MOVF    temp,w
                        SUBLW   (CLOCK/D'57600'/D'16'-1)        ; check for 57600
                        BZ      BldrVerifySPBRG_RetOk
; return default SPBRG (for 9600)
                        RETLW   (CLOCK/D'9600'/D'16'-1)
BldrVerifySPBRG_RetOk:
                        MOVF    temp,w
                        RETURN
;--------------------------------------------------------------------
BldrHW_Init:
; init hardware
                                MOVLB   0x00
; Disable all interrupts
                CLRF    INTCON

; initialize ports
; set PORTA to Digital output mode
                                CLRF    LATA
                                MOVLW   (1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                                MOVWF   ADCON1
; clear DATA port
                                CLRF    LATE
                                CLRF    TRISE           ; OUT

; set all bits to output
                                CLRF    TRISA

                                BSF     LATD,_MODEM_TX_LED

                                CLRF    LATC
                                MOVLW   0x00
                                MOVWF   TRISC

                                CLRF    LATD
                                MOVLW   0x00
                                MOVWF   TRISD
                                RETURN

;--------------------------------------------------------------------
#include        "bl_slm24.asm"

;--------------------------------------------------------------------
; on "UpdateX" command
UpdateX_Entry:
                        CALL    SetUpdatexFlag
UpdateX_01:
                        BRA     UpdateX_ModemMode
;--------------------------------------------------------------------
UpdateX_ModemMode:
                        CALL    BldrInitSerial1
                        CALL    BL_ExpectTildaInit
                        CALL    BL_ModemProcessInit
                        CALL    BL_ProcessStatusLED_Init
UpdateX_ModemModeLoop:
                        CALL    BldrRX_TX1
                        CALL    BldrRX1_QueueStatusEmpty
                        BZ      UpdateX_ModemModeLoop02 ; still no data from the SERIAL1
                        CALL    BldrGetByteFromRX1_Queue
                        CALL    BL_ExpectTilda
                        BTFSC   STATUS,Z
                        GOTO    BootloaderLocal
UpdateX_ModemModeLoop02:
                        CALL    BL_ModemProcess
                        CALL    BL_ProcessStatusLED
                        MOVF    ModemProcessState,w
                        SUBLW   _BL_ModemFinishedOk
                        BZ      UpdateX_ModemModeOk
                        BRA     UpdateX_ModemModeLoop
UpdateX_ModemModeOk:
                        RESET
;--------------------------------------------------------------------
BootloaderFinish:
                CLRF    WriteEnableFlag
; turn off modem LEDs
                                BCF     LATA,_MODEM_STATUS_LED
                                BCF     LATD,_MODEM_RX_LED
                                BCF     LATD,_MODEM_TX_LED

                        CALL    CheckUpdatexFlag
                        BTFSC   STATUS,Z
                        BRA     UpdateX_01   ; update needed
; FLASH program memory updated successfully

; continue normal flow of operation
; jump to user code
                GOTO    Start_0x2000    ; Start entry


