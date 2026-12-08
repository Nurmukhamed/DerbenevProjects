; SLM24xx modem high-level routines for bootloader
; bldr_mdm.asm

; used files: SLM24_P.asm

#define BLDR_TRACE_TO_SERIAL2        0  ; should be used ONLY for testing

; const
_BL_NumberOfRingsBeforeAnswer      EQU     D'1'

; used RAM:

#if 0
ModemProcessState       EQU     BASERAM+0x00
ProcessMdmOffsetL       EQU     BASERAM+0x01
ProcessMdmOffsetH       EQU     BASERAM+0x02

MTX_DataBuffer                  EQU     0x600   ; 
MTX_DataBufferEnd               EQU     0x680   ; adjust this if needed
_MTX_DataBufferLength           EQU     MTX_DataBufferEnd-MTX_DataBuffer+1      ; D'304'
MRX_DataBuffer                  EQU     MTX_DataBufferEnd+1
MRX_DataBufferEnd               EQU     0x6FF
_MRX_DataBufferLength           EQU     MRX_DataBufferEnd-MRX_DataBuffer+1      ;
#endif

;----- Routines (Level1) -----
; BL_ModemProcessInit
; BL_MRX_QueueStatusEmpty
; BL_GetByteFromMRX_Queue
; BL_PutByteToMTX_Queue
; BL_MTX_QueueStatusFull   - $$$ TO BE DONE !!!
; BL_MRX_TX                - send and receive

;--------------------------------------------------------------------
BL_ModemProcessInit:
; init variables (RX)
                MOVLW   HIGH    MRX_DataBuffer
                MOVWF   MRX_DataPointerH
                MOVLW   LOW     MRX_DataBuffer
                MOVWF   MRX_DataPointerL
;
                CLRF    MRX_ByteCounterH
                CLRF    MRX_ByteCounterL

; init variables (TX)
                MOVLW   HIGH    MTX_DataBuffer
                MOVWF   MTX_DataPointerH
                MOVLW   LOW     MTX_DataBuffer
                MOVWF   MTX_DataPointerL
;
                CLRF    MTX_ByteCounterH
                CLRF    MTX_ByteCounterL

                MOVLW   _BL_ModemInitState
                CALL    BL_SetModemProcessState

; DELETEME!!!
;                CALL    InitSerial2
                RETURN

;--------------------------------------------------------------------
BL_ModemResetDelay:
                MOVLW   0xFF
                MOVWF   ProcessMdmOffsetH
BL_ModemResetDelay01:
                MOVLW   0xFF
                MOVWF   ProcessMdmOffsetL
BL_ModemResetDelay02:
#if CLOCK==D'1105920'*d'4'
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
#endif
                NOP
                NOP
                NOP
                NOP
                NOP
                NOP
                NOP
                DECFSZ   ProcessMdmOffsetL,f
                BRA     BL_ModemResetDelay02    ; *10
                DECFSZ   ProcessMdmOffsetH,f
                BRA     BL_ModemResetDelay01
                RETURN
                
;--------------------------------------------------------------------
BL_ModemProcess:
#if BLDR_TRACE_TO_SERIAL2
; TRACE_TO_SERIAL2
                CALL    RX_TX2
; check process state change
                        MOVF    ModemProcessStatePrev,w
                        SUBWF   ModemProcessState,w
                        BZ      ModemProcessSame
; process state changed
;                BTFSS   TraceToTerminalFlag,_TraceME_ProcessChangeFlag
;                BRA     ProcessME_same
; trace this event
                MOVLW   CR
                CALL    PutByteToTX2_Queue
                MOVLW   LF
                CALL    PutByteToTX2_Queue
                MOVLW   'M'
                CALL    PutByteToTX2_Queue
                MOVF    ModemProcessStatePrev,w
                CALL    QS2_DisplayHexValue
                MOVLW   '>'
                CALL    PutByteToTX2_Queue
                MOVF    ModemProcessState,w
                CALL    QS2_DisplayHexValue
                MOVLW   CR
                CALL    PutByteToTX2_Queue
                MOVLW   LF
                CALL    PutByteToTX2_Queue
ModemProcessSame:
                        MOVFF   ModemProcessState,ModemProcessStatePrev
#endif
;                        MOVF    ModemProcessState,w

;                                MOVLW   _NumberOfBL_ModemProcessStates
;                                SUBWF   ModemProcessState,w                     ; W:=State-nn
;                                BTFSC   STATUS,C
;                                GOTO    BL_ModemBranchError                ; C=0 if (-)
                                MOVF    ModemProcessState,w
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
                                MOVLW   LOW BL_ModemBranchTable            ;
                                ADDWF   ProcessMdmOffsetL,f             ;
                                MOVLW   HIGH BL_ModemBranchTable
                                ADDWFC  ProcessMdmOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMdmOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
BL_ModemBranchTable:
_BL_ModemInitState              EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 00
                                GOTO    BL_ModemInitState
_BL_ModemCheckIfAvail01         EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 01
                                GOTO    BL_ModemCheckIfAvail01
_BL_ModemCheckIfAvail02         EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 02
                                GOTO    BL_ModemCheckIfAvail02
_BL_ModemWaitForInCall01        EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 03
                                GOTO    BL_ModemWaitForInCall01
_BL_ModemWaitForInCall02        EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 04
                                GOTO    BL_ModemWaitForInCall02
_BL_ModemAnswerInCall01         EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 05
                                GOTO    BL_ModemAnswerInCall01
_BL_ModemAnswerInCall02         EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 06
                                GOTO    BL_ModemAnswerInCall02
_BL_SendBldrPrompt01            EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 07
                                GOTO    BL_SendBldrPrompt01
_BL_Xmodem01                    EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ;
                                GOTO    BL_Xmodem01
_BL_ModemDisableEcho01          EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemDisableEcho01
_BL_ModemDisableEcho02          EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemDisableEcho02
_BL_ModemInSendESC_01           EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemInSendESC_01
_BL_ModemInSendESC_02           EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemInSendESC_02
_BL_ModemInSendESC_03           EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemInSendESC_03
_BL_ModemResetInConnection01    EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemResetInConnection01
_BL_ModemResetInConnection02    EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemResetInConnection02
_BL_ModemFinishedOk             EQU     ($-BL_ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemFinishedOk
BL_ModemBranchTable_End         EQU     $
_NumberOfBL_ModemProcessStates  EQU     (BL_ModemBranchTable_End-BL_ModemBranchTable)/_NEXT_CMD
;BL_ModemBranchError:               
; System error
;                        MOVLW   _BL_ModemBranchError       ; error code
;                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
BL_SetModemProcessState:
                        MOVWF   ModemProcessState
                        RETURN

;--------------------------------------------------------------------
BL_ModemInitState:
                        CALL    BL_SetStatusLED_Off
; check if mode is REMORE then modem is connected, go to Xmodem directly
                        MOVFF   CurrentOperationMode,WREG
                        SUBLW   _REMOTE_MODE
                        BTFSS   STATUS,Z
                        BRA     BL_ModemInitStateNxt

                        MOVLW   _REMOTE_MODE+1  ; just another mode
                        MOVFF   WREG,CurrentOperationMode
; special case:
; no need to answer the modem and wait connection
                        MOVLW   _BL_SendBldrPrompt01
                        GOTO    BL_SetModemProcessState
BL_ModemInitStateNxt:
                        CALL    BL_ResetModem
                        CALL    BL_ModemResetDelay
; change state
                        MOVLW   _BL_ModemCheckIfAvail01
                        CALL    BL_SetModemProcessState
                                RETURN

;--------------------------------------------------------------------
BL_ModemCheckIfAvail01:
; Check if Modem is available
; send "AT" command
                MOVLW   _BL_ModemCmd001
                        CALL    BL_SendCommandToModem
                        BZ      BL_ModemCheckIfAvail01_Err

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _BL_ModemCheckIfAvail02
                        GOTO    BL_SetModemProcessState
BL_ModemCheckIfAvail01_Err:
;                        MOVLW   _BL_ModemError02A
;                        CALL    CriticalErrorHalt
                        MOVLW   _BL_ModemInitState
                        GOTO    BL_SetModemProcessState
;--------------------------------------------------------------------
BL_ModemCheckIfAvail02:
;                CALL    BL_RX_TX2
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemCheckIfAvail02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectOK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BZ      BL_ModemCheckIfAvail02_OK
BL_ModemCheckIfAvail02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemCheckIfAvail02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     BL_ModemCheckIfAvail02_Nothing
;                       BTFSS   Flag,_Passed
;                       BRA     BL_ModemCheckIfAvail02_Err
BL_ModemCheckIfAvail02_OK:
; OK received
                        CALL    BL_SetStatusLED_Ready

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime
; change state
                        MOVLW   _BL_ModemDisableEcho01
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state
BL_ModemCheckIfAvail02_Err:
; Modem Response is not 'OK'
                        GOTO    BL_NoModemResponse
;                        MOVLW   _BL_ModemCheckIfAvail01
;                        GOTO    BL_SetModemProcessState
BL_ModemCheckIfAvail02_Nothing:
                        GOTO    BL_ModemInitStateNxt       ; reset modem and try again
BL_ModemCheckIfAvail02_Ret:
                        RETURN

;--------------------------------------------------------------------
BL_ModemDisableEcho01:
; Check if Modem is available
; send "ATE0" command
                MOVLW   _BL_ModemCmd008
                        CALL    BL_SendCommandToModem
                        BZ      BL_ModemDisableEcho01_Err

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _BL_ModemDisableEcho02
                        GOTO    BL_SetModemProcessState
BL_ModemDisableEcho01_Err:
;                        MOVLW   _BL_ModemError02A
;                        CALL    CriticalErrorHalt
                        GOTO    BL_NoModemResponse
;--------------------------------------------------------------------
BL_ModemDisableEcho02:
;                CALL    BL_RX_TX2
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemDisableEcho02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectOK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BZ      BL_ModemDisableEcho02_OK
BL_ModemDisableEcho02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemDisableEcho02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     BL_ModemDisableEcho02_Nothing
;                       BTFSS   Flag,_Passed
;                       BRA     BL_ModemDisableEcho02_Err
BL_ModemDisableEcho02_OK:
; OK received
;                        CALL    BL_SetStatusLED_Ready

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime
; init variables
                        BCF     ModemFlags,_RingDetected
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
                        CALL    BL_ModemWaitRingTimeout
                        CALL    BL_ModemClearElapsedTime   ;
                        MOVLW   _BL_ModemWaitForInCall01
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state
BL_ModemDisableEcho02_Err:
; ME Response is not 'OK'
BL_ModemDisableEcho02_Nothing:
                        GOTO    BL_NoModemResponse
BL_ModemDisableEcho02_Ret:
                        RETURN

;--------------------------------------------------------------------
; no response at all
BL_NoModemResponse:
                        GOTO    BL_ModemInitState

;--------------------------------------------------------------------
BL_ModemWaitForInCall01:
;                CALL    BL_RX_TX2
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    BL_MRX_TX

                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemWaitForInCall01t             ; empty queue
; we have data received
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectRing
                        BZ      BL_ModemWaitForInCall01b     ; ring detected
BL_ModemWaitForInCall01t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemWaitForInCall01_Ret  ; continue to wait
#if 0
; timeout
                        MOVLW   _BL_ModemCheckIfAvail01
                        CALL    BL_SetModemProcessState
                        BRA     BL_ModemWaitForInCall01_Ret  ;_Ret
#else
                        GOTO    BL_NoModemResponse
#endif
BL_ModemWaitForInCall01b:
;               BTFSC   ModemFlags,_RingDetected
;               BRA     ModemWaitForInCall01b_Skip
; for testing only
;        MOVLW   '*'
;        CALL    QT2_SendCharModemResp
;               BSF     ModemFlags,_RingDetected
                INCF    RingsCounter,f
                MOVLW   _BL_NumberOfRingsBeforeAnswer
                SUBWF   RingsCounter,w
                BTFSC   STATUS,C
                BSF     ModemFlags,_AnswerNeeded        ; RingsCounter>=


                        BTFSS   ModemFlags,_AnswerNeeded
                        BRA     BL_ModemWaitForInCall01_C2

                        MOVLW   _BL_ModemAnswerInCall01              ; 
                        RCALL   BL_SetModemProcessState
                        BRA     BL_ModemWaitForInCall01_Ret
BL_ModemWaitForInCall01_C2:

; change ME status LED
                MOVLW   _BL_StatusLED_Ring
                MOVWF   StatusLED_State

                CALL    BL_ExpectRingInit
                BCF     ModemFlags,_RingDetected

                        CALL    BL_ModemClearElapsedTime
                        CALL    BL_ModemRingLED_Timeout
                        MOVLW   _BL_ModemWaitForInCall02
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state

BL_ModemWaitForInCall01b_Skip:
BL_ModemWaitForInCall01_Ret:
                        RETURN
;--------------------------------------------------------------------
BL_ModemWaitForInCall02:
;                CALL    BL_RX_TX2
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    BL_MRX_TX

                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemWaitForInCall02a             ; empty queue
; we have data received
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectRing
                        BZ      BL_ModemWaitForInCall02b     ; ring detected
BL_ModemWaitForInCall02a:
                        BRA     BL_ModemWaitForInCall02t
BL_ModemWaitForInCall02b:
; for testing only
;        MOVLW   '&'
;        CALL    QT2_SendCharModemResp
                INCF    RingsCounter,f
                MOVLW   _BL_NumberOfRingsBeforeAnswer
                SUBWF   RingsCounter,w
                BTFSC   STATUS,C
                BSF     ModemFlags,_AnswerNeeded        ; RingsCounter>=

                CALL    BL_ExpectRingInit

                BTFSS   ModemFlags,_AnswerNeeded        ; RingsCounter>=
                BRA     BL_ModemWaitForInCall02b_Skip
BL_ModemWaitForInCall02ans:
; change state
                        MOVLW   _BL_ModemAnswerInCall01              ; 
                        GOTO    BL_SetModemProcessState

BL_ModemWaitForInCall02b_Skip:

BL_ModemWaitForInCall02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemWaitForInCall02t1    ; continue to wait
; timeout
; change ME status LED
                MOVLW   _BL_StatusLED_Off  ; $$$ change later
                MOVWF   StatusLED_State

                        CALL    BL_ModemWaitRingTimeout
                        CALL    BL_ModemClearElapsedTime
; change state
                        MOVLW   _BL_ModemWaitForInCall01
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit  ; pause (idle loops), then specified state
BL_ModemWaitForInCall02t1:

BL_ModemWaitForInCall02_Ret:
                        RETURN

;--------------------------------------------------------------------
BL_ModemAnswerInCall01:
;                MOVLW   _SBL_tatusLED_Off
;                MOVWF   StatusLED_State

; send "ATA" command
                MOVLW   _BL_ModemCmd005
                        CALL    BL_SendCommandToModem
                        BZ      BL_ModemAnswerInCall01_Err

                        CALL    BL_ModemWaitConnectTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectConnectInit
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; set LED
;               MOVLW   _BL_StatusLED_Connected
;               MOVWF   StatusLED_State
; change state
                        MOVLW   _BL_ModemAnswerInCall02
                        GOTO    BL_SetModemProcessState
BL_ModemAnswerInCall01_Err:
;                        MOVLW   _BL_ModemError02A          ; $$$
;                        CALL    CriticalErrorHalt
                        GOTO    BL_NoModemResponse

;--------------------------------------------------------------------
BL_ModemAnswerInCall02:
;                CALL    BL_RX_TX2
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemAnswerInCall02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectConnect
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      BL_ModemAnswerInCall02_OK
BL_ModemAnswerInCall02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemAnswerInCall02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     BL_ModemAnswerInCall02_NA
                        BTFSS   Flag,_Passed
                        BRA     BL_ModemAnswerInCall02_Err
BL_ModemAnswerInCall02_OK:
; "CONNECT" received
                MOVLW   _BL_StatusLED_Connected
                MOVWF   StatusLED_State

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime
                        MOVLW   _BL_SendBldrPrompt01    ; ModemInSendSiteID_01
                        GOTO    BL_SetModemProcessState
BL_ModemAnswerInCall02_Err:
                        BRA     BL_ModemAnswerInCall02_NA
#if 0
; init variables
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
                        CALL    BL_ModemWaitRingTimeout
                        CALL    BL_ModemClearElapsedTime        ;
                        MOVLW   _BL_ModemWaitForInCall01     ; $$$
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit          ; pause (idle loops), then specified state
#endif
BL_ModemAnswerInCall02_NA:
                        GOTO    BL_NoModemResponse
BL_ModemAnswerInCall02_Ret:
                        RETURN

;--------------------------------------------------------------------
BL_SendBldrPrompt01:
;                        CALL    BL_ModemSetRemoteResponseTimeout
;                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_SendBldrPromptToModem
                        MOVLW   _BL_Xmodem01
                        CALL    BL_SetModemProcessState
                        RETURN
;--------------------------------------------------------------------
BL_Xmodem01:
RBldrNxt01:
; init variables
                        CALL    BXmodemProcessInit

                        CALL    ResetBlockNumber
RBXmodemTestLoopNxt:
                        MOVLW   D'10'
                        MOVWF   XmodemRetryCounter
RBXmodemTestLoop00:

                        CALL    BL_SetBldr10_SecTimeout
                        CALL    BldrClearElapsedTime
RBXmodemTestLoop01:
                        CALL    BL_MRX_TX
;                        CALL    BL_RX_TX2
; get data from the Modem
                CALL    BL_MRX_QueueStatusEmpty
                BZ      RBXmodemTestLoop02 ; still no data from the SERIAL1
                        CALL    BL_GetByteFromMRX_Queue
;                        CALL    PutByteToTX2_Queue

                        CALL    BXmodemProcess
                        BZ      RBXmodemTestLoopF         ; finished
                        CALL    BldrClearElapsedTime
                        BRA     RBXmodemTestLoop02
; check Xmodem process state
RBXmodemTestLoopF:
                        MOVLW   _BXmodemFinishedOk
                        SUBWF   XmodemProcessState,w
                        BZ      RBXmodemTestLoopF_OK
                        MOVLW   _BXmodemFinishedErr
                        SUBWF   XmodemProcessState,w
                        BZ      RBXmodemTestLoopF_Err
                        MOVLW   _BXmodemFinishedFin
                        SUBWF   XmodemProcessState,w
                        BZ      RBXmodemTestLoopF_Fin
; error
                BRA     RBXmodemTestLoopF_Err
                        BRA     RBXmodemTestLoop02
RBXmodemTestLoopF_OK:
; send 'ACK'
                        MOVLW   _XmodemACK
                        CALL    BL_PutByteToMTX_Queue
; update PROGRAM MEMORY
                        CALL    WriteBufferToFlash      ; block of 128 bytes
                        BNZ     RBXmodemTestLoopF_Stop   ; $$$
                        CALL    IncBlockNumber
                        MOVLW   0x02*2                    ; 0x020000 =D'131072' bytes
                        SUBWF   BlockNumberH,w
                        BC      RBXmodemTestLoopF_Stop ; >=Max
RBXmodemTestLoopF_OK2:
;                        CALL    SendXmodemBufferToSerial2
                        MOVLW   _BXmodemWaitStart                ; prepare for the next data packet
                        MOVWF   XmodemProcessState
                        BRA     RBXmodemTestLoop00      ;Nxt
RBXmodemTestLoopF_Err:
; send 'NAK'
                        MOVLW   _XmodemNAK
                        CALL    BL_PutByteToMTX_Queue
                        BRA     RBXmodemTestLoop02
RBXmodemTestLoopF_Fin:
; normal exit
; send 'ACK'
                        MOVLW   _XmodemACK
                        CALL    BL_PutByteToMTX_Queue
                        BRA     RBootloaderFinOK
RBXmodemTestLoopF_Stop:
; normal exit on overflow ( > max address )
; send 'CAN'
;                        MOVLW   _XmodemCAN
;                        CALL    BL_PutByteToMTX_Queue
                        BRA     RBootloaderFinOK         ; BXmodemTestExit
RBXmodemTestLoop02:
                        CALL    BldrIncTimeTimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    RBXmodemTestLoop01
; timeout
; send 'NAK'
                        MOVLW   _XmodemNAK
                        CALL    BL_PutByteToMTX_Queue
                        DECFSZ  XmodemRetryCounter,f
                        BRA     RBXmodemTestLoop00       ; try over again
;                        BRA     RBXmodemTestExit         ; 
;RBXmodemTestExit:
; Flush modem and buffer
                        CALL    RBXmodemFlush
                        MOVLW   _BL_ModemInSendESC_01
;                        MOVLW   _BL_ModemInitState
                        CALL    BL_SetModemProcessState
                        BRA     RBootloaderRet
; finished
RBootloaderFinOK:
                        CALL    RBXmodemFlush

; Allow normal operations
                        CALL    ClearUpdatexFlag
                        MOVLW   _BL_ModemInSendESC_01
                        CALL    BL_SetModemProcessState
RBootloaderRet:
                        RETURN

;--------------------------------------------------------------------
RBXmodemFlush:
                        CALL    BL_MRX_TX
;                        CALL    BL_RX_TX2
                CALL    BL_MRX_QueueStatusEmpty
                BZ      RBXmodemFlush01 ; still no data from the modem
                CALL    BL_GetByteFromMRX_Queue
RBXmodemFlush01:
;                CALL    RX2_QueueStatusEmpty
;                BZ      BXmodemFlush02 ; still no data from SERIAL2
;                CALL    GetByteFromRX2_Queue
;RBXmodemFlush02:
                CALL    BL_MTX_QueueStatusEmpty
                BNZ     RBXmodemFlush             ; still data to be sent
;                CALL    TX2_QueueStatus
;                BNZ     RBXmodemFlush             ; still data to be sent

                        RETURN

;--------------------------------------------------------------------
BL_ModemResetInConnection01:
; clear LED
                MOVLW   _BL_StatusLED_Off
                MOVWF   StatusLED_State

; send "ATH" command
                MOVLW   _BL_ModemCmd006
                        CALL    BL_SendCommandToModem
                        BZ      BL_ModemResetInConn01_Err

                        CALL    BL_ModemSetGuardTimeTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _BL_ModemResetInConnection02
                        GOTO    BL_SetModemProcessState
BL_ModemResetInConn01_Err:
;                        MOVLW   _ModemError02A          ; $$$
;                        GOTO    BL_CriticalErrorHalt
;                        MOVLW   _ModemInitState
                        MOVLW   _BL_ModemResetInConnection02
                        GOTO    BL_SetModemProcessState

;--------------------------------------------------------------------
BL_ModemResetInConnection02:
;                CALL    BL_RX_TX1
;                CALL    BL_RX_TX2
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemResetInConn02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      BL_ModemResetInConn02_OK
BL_ModemResetInConn02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemResetInConn02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     BL_ModemResetInConn02_NA
                        BTFSS   Flag,_Passed
                        BRA     BL_ModemResetInConn02_Err
BL_ModemResetInConn02_OK:
; "OK" received
                MOVLW   _BL_StatusLED_Ready
                MOVWF   StatusLED_State

                        MOVLW   _BL_ModemFinishedOk
                        GOTO    BL_SetModemProcessState
BL_ModemResetInConn02_Err:
; change state
                        CALL    BL_ResetModem
                        BRA     BL_ModemResetInConn02_OK
BL_ModemResetInConn02_NA:
;                        GOTO    BL_NoModemResponse
                        BRA     BL_ModemResetInConn02_OK
BL_ModemResetInConn02_Ret:
                        RETURN

;--------------------------------------------------------------------
; maintain leading guard time (before "+++") - init
BL_ModemInSendESC_01:
                        CALL    BL_ModemSetGuardTimeTimeout
                        CALL    BL_ModemClearElapsedTime
                        MOVLW   _BL_ModemInSendESC_02
                        CALL    BL_SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
; maintain leading guard time (before "+++") - main
BL_ModemInSendESC_02:
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemInSendESC_02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
BL_ModemInSendESC_02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemInSendESC_02_Ret   ; continue to wait
; timeout
; send command to modem
                        CALL    BL_SendThreePlusesToModem

                        CALL    BL_ModemSetGuardTimeTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _BL_ModemInSendESC_03
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state
BL_ModemInSendESC_02_Ret:
                        RETURN

;--------------------------------------------------------------------
BL_ModemInSendESC_03:
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemInSendESC_03t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      BL_ModemInSendESC_03_OK
BL_ModemInSendESC_03t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemInSendESC_03_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     BL_ModemInSendESC_03_NA
                        BTFSS   Flag,_Passed
                        BRA     BL_ModemInSendESC_03_Err
BL_ModemInSendESC_03_OK:
; "OK" received
;                        CALL    ModemSetGuardTimeTimeout
;                        CALL    ModemClearElapsedTime
                        MOVLW   _BL_ModemResetInConnection01
                        GOTO    BL_SetModemProcessState
BL_ModemInSendESC_03_Err:
; change state
;                        MOVLW   _BL_ModemInitState     ; $$$
;                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state
                        BRA     BL_ModemInSendESC_03_OK
BL_ModemInSendESC_03_NA:
                        BRA     BL_ModemInSendESC_03_OK
;                        GOTO    BL_NoModemResponse
BL_ModemInSendESC_03_Ret:
                        RETURN

;--------------------------------------------------------------------
BL_ModemFinishedOk:
; do nothing
                        RETURN

;--------------------------------------------------------------------
BL_ExpectRingInit:
                        CLRF    ExpectRingStatus
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if '<CR><LF>RING<CR><LF>' detected
BL_ExpectRing:
                        MOVWF   ExpectRingTemp
; verify Status
                        MOVLW   _RingDataLength
                        SUBWF   ExpectRingStatus,w
                        BC      BL_ExpectRingOk    ; ExpectRingStatus>=_RingDataLength

                        RCALL   BL_GetRingChar
                        SUBWF   ExpectRingTemp,w
                        BNZ     BL_ExpectRingNoneC
; 
BL_ExpectRing01:
                        INCF    ExpectRingStatus,f
; check if we have verified all buffer
                        MOVLW   _RingDataLength
                        SUBWF   ExpectRingStatus,w
                        BC      BL_ExpectRingOk

                        BRA     BL_ExpectRingNone
BL_ExpectRingOk:
; ring detected
                        MOVF    ExpectRingTemp,w
                        BSF     STATUS,Z
                        RETURN
BL_ExpectRingNoneC:
                        CLRF    ExpectRingStatus
; try to verify as the first char
                        RCALL   BL_GetRingChar
                        SUBWF   ExpectRingTemp,w
                        BC      BL_ExpectRing01
                        CLRF    ExpectRingStatus
BL_ExpectRingNone:
                        MOVF    ExpectRingTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectRingStatus - current offset
; out: W: expected char
BL_GetRingChar:
                        MOVF    ExpectRingStatus,w
                        SUBLW   _BL_RingDataLength-1
                        BNC     BL_GetRingCharError
                        MOVLW   HIGH    BL_GetRingCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BL_GetRingCharTable
                        ADDWF   ExpectRingStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
BL_GetRingCharError:
                        RETLW   0xFF
BL_GetRingCharTable:
                        DB      CR,LF
                        DB      'R','I'
                        DB      'N','G'
                        DB      CR,LF
;--------------------------------------------------------------------
_BL_RingDataLength         EQU     D'8'

;--------------------------------------------------------------------
; puts (adds) command to MTX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
BL_SendCommandToModem:
                        MOVWF   CommandNumber
; check command number range
                        MOVLW   _BL_MaxCommandNumber
                        SUBWF   CommandNumber,w
                        BC      BL_SendCommandToModemErr   ; CommandNumber>=

                        MOVLW   HIGH    BL_ModemCMD_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BL_ModemCMD_Table
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    CommandNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    CommandNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; test - get table data
BL_SendCommandToModemNxt:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        BZ      BL_SendCommandToModemEnd
; process current char
                        RCALL   BL_PutByteToMTX_Queue
                        BZ      BL_SendCommandToModemErr

                        BRA     BL_SendCommandToModemNxt
BL_SendCommandToModemEnd:
; Result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
BL_SendCommandToModemRetErr:
                        BSF     STATUS,Z
                        RETLW   0x00
BL_SendCommandToModemErr:
;                        MOVLW   _SendMdmError01
;                        CALL    CriticalErrorHalt
                        BRA     BL_SendCommandToModemRetErr

;--------------------------------------------------------------------
BL_SendThreePlusesToModem:
; send "+++"
                        MOVLW   '+'
                        CALL   BL_PutByteToMTX_Queue
                        MOVLW   '+'
                        CALL   BL_PutByteToMTX_Queue
                        MOVLW   '+'
                        CALL   BL_PutByteToMTX_Queue
                        RETURN

;--------------------------------------------------------------------
BL_ExpectConnectInit:
                        MOVLW   _BL_EC_ExpectConnectString
                        MOVWF   EC_State
                        CLRF    EC_CharOffset
                        RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; mod: StringBuffer
; out: zero flag is set ik OK
BL_ExpectConnect:
; keep char
                        MOVWF   EC_TempChar
                        RCALL   BL_ExpectConnectBr
; verify result
                        MOVLW   _BL_EC_Finished
                        SUBWF   EC_State,w
                        BZ      BL_ExpectConnect01
BL_ExpectConnectNA:
; restore char
                        MOVF    EC_TempChar,w
                        BCF     STATUS,Z
                        RETURN
BL_ExpectConnect01:
; verify Connection speed (if needed)
                        BRA     BL_ExpectConnectOk
;;                      BRA     BL_ExpectConnectNA
BL_ExpectConnectOk:
                        MOVF    EC_TempChar,w
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
BL_ExpectConnectBr:
;                        MOVLW   _NumberOfBL_EC_ProcessStates
;                        SUBWF   EC_State,w                      ; W:=State-nn
;                       BTFSC   STATUS,C
;                        BC      BL_EC_BranchError          ; C=0 if (-)
                        MOVF    EC_State,w
#if _NEXT_CMD_REL==2
                        ADDWF   EC_State,w
#else
        ERROR
#endif
                        MOVWF   EC_Offset

                        MOVLW   LOW BL_EC_Branch_Table     ;
                        ADDWF   EC_Offset,f             ;
                        MOVLW   HIGH BL_EC_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    EC_Offset,w             
                        MOVWF   PCL                     ; load computed offset in PCL
BL_EC_Branch_Table:
_BL_EC_ExpectConnectString      EQU     ($-BL_EC_Branch_Table)/_NEXT_CMD_REL
                                BRA     BL_EC_ExpectConnectString
_BL_EC_ExpectConnectSpeed       EQU     ($-BL_EC_Branch_Table)/_NEXT_CMD_REL
                                BRA     BL_EC_ExpectConnectSpeed
_BL_EC_ExpectProtocolString     EQU     ($-BL_EC_Branch_Table)/_NEXT_CMD_REL
                                BRA     BL_EC_ExpectProtocolString
_BL_EC_ExpectProtocolValue      EQU     ($-BL_EC_Branch_Table)/_NEXT_CMD_REL
                                BRA     BL_EC_ExpectProtocolValue
_BL_EC_FinishedErr              EQU     ($-BL_EC_Branch_Table)/_NEXT_CMD_REL
                                BRA     BL_EC_FinishedErr
_BL_EC_Finished                 EQU     ($-BL_EC_Branch_Table)/_NEXT_CMD_REL
                                BRA     BL_EC_Finished
BL_EC_BranchTableEnd            EQU     $
_NumberOfBL_EC_ProcessStates    EQU     (BL_EC_BranchTableEnd-BL_EC_Branch_Table)/_NEXT_CMD_REL
;BL_EC_BranchError:         
; System error
;                                MOVLW   _EC_BranchError ; error code
;                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
BL_EC_ExpectConnectString:
; verify current char
                        RCALL   BL_GetCONNECT_Char
                        IORLW   0x00
                        BZ      BL_EC_ExpectConnectStringFinOk     ; finished OK
; compare current
                        SUBWF   EC_TempChar,w
                        BNZ     BL_EC_ExpectConnectStringFinErr
; current char verified OK, prepare to verify next one
BL_EC_ExpectConnectStringFinOk0:
                        INCF    EC_CharOffset,f
                        BRA     BL_EC_ExpectConnectStringRet
BL_EC_ExpectConnectStringFinErr:
; try to verify as the first
                        CLRF    EC_CharOffset
                        RCALL   BL_GetCONNECT_Char
                        SUBWF   EC_TempChar,w
                        BZ      BL_EC_ExpectConnectStringFinOk0
                        BRA     BL_EC_ExpectConnectStringRet
BL_EC_ExpectConnectStringFinOk:
; clear StringBuffer
                        LFSR    FSR2,StringBuffer
                        CLRF    INDF2
                        CLRF    EC_CharOffset
; change state
                        MOVLW   _EC_ExpectConnectSpeed
                        MOVWF   EC_State
                        BRA     BL_EC_ExpectConnectSpeed
BL_EC_ExpectConnectStringRet:
                        RETURN
;--------------------------------------------------------------------
; in: EC_CharOffset
; out: W: expected char (depending on EC_CharOffset)
; <CR><LF>CONNECT' '
BL_GetCONNECT_Char:
                        MOVF    EC_CharOffset,w
                        SUBLW   _GetEC1_DataLength      ; 
                        BNC     BL_GetEC1_CharError
                        MOVLW   HIGH    BL_ModemGetEC1_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BL_ModemGetEC1_CharTable
                        ADDWF   EC_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
BL_GetEC1_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
BL_ModemGetEC1_CharTable:
;                        DB      CR,LF
                        DB      'C','O'
                        DB      'N','N'
                        DB      'E','C'
                        DB      'T',' '
                        DB      0x00,0x00
_GetEC1_DataLength      EQU     D'8'

;--------------------------------------------------------------------
BL_EC_ExpectConnectSpeed:
                        MOVF    EC_TempChar,w
                        SUBLW   CR
                        BZ      BL_EC_ExpectConnectSpeedFin
; write current char to StringBuffer
                        INCF    EC_CharOffset,w
                        SUBLW   _StringBufferLength
                        BZ      BL_EC_ExpectConnectSpeedErr
                        INCF    EC_CharOffset,f
                        MOVF    EC_TempChar,w
                        MOVWF   POSTINC2
                        CLRF    INDF2
; continue to parse next char
                        BRA     BL_EC_ExpectConnectSpeedRet
; parsing of current parameter finished
BL_EC_ExpectConnectSpeedFin:
                        CLRF    EC_CharOffset
                        MOVLW   _EC_ExpectProtocolString
                        MOVWF   EC_State
                        BRA     BL_EC_ExpectConnectSpeedRet
BL_EC_ExpectConnectSpeedErr:
                        MOVLW   _EC_FinishedErr
                        MOVWF   EC_State
                        BRA     BL_EC_ExpectConnectSpeedRet
BL_EC_ExpectConnectSpeedRet:
                        RETURN

;--------------------------------------------------------------------
BL_EC_ExpectProtocolString:
; verify current char
                        RCALL   BL_GetPROTOCOL_Char
                        IORLW   0x00
                        BZ      BL_EC_ExpectProtocolStringFinOk    ; finished OK
; compare current
                        SUBWF   EC_TempChar,w
                        BNZ     BL_EC_ExpectProtocolStringFinErr
; current char verified OK, prepare to verify next one
BL_EC_ExpectProtocolStringFinOk0:
                        INCF    EC_CharOffset,f
                        BRA     BL_EC_ExpectProtocolStringRet
BL_EC_ExpectProtocolStringFinErr:
; try to verify as the first
                        CLRF    EC_CharOffset
                        RCALL   BL_GetPROTOCOL_Char
                        SUBWF   EC_TempChar,w
                        BZ      BL_EC_ExpectProtocolStringFinOk0
                        BRA     BL_EC_ExpectProtocolStringRet
BL_EC_ExpectProtocolStringFinOk:
; clear StringBuffer
                        LFSR    FSR2,StringBuffer
                        CLRF    INDF2
                        CLRF    EC_CharOffset
; change state
                        MOVLW   _BL_EC_ExpectProtocolValue
                        MOVWF   EC_State
                        BRA     BL_EC_ExpectProtocolValue
BL_EC_ExpectProtocolStringRet:
                        RETURN

;--------------------------------------------------------------------
BL_EC_ExpectProtocolValue:
                        MOVF    EC_TempChar,w
                        SUBLW   CR
                        BZ      BL_EC_ExpectProtocolValueFin
; write current char to StringBuffer
                        INCF    EC_CharOffset,w
                        SUBLW   _StringBufferLength
                        BZ      BL_EC_ExpectProtocolValueErr
                        INCF    EC_CharOffset,f
                        MOVF    EC_TempChar,w
                        MOVWF   POSTINC2
                        CLRF    INDF2
; continue to parse next char
                        BRA     BL_EC_ExpectProtocolValueRet
; parsing of current parameter finished
BL_EC_ExpectProtocolValueFin:
                        CLRF    EC_CharOffset
                        MOVLW   _EC_Finished
                        MOVWF   EC_State
                        BRA     BL_EC_ExpectProtocolValueRet
BL_EC_ExpectProtocolValueErr:
                        MOVLW   _EC_FinishedErr
                        MOVWF   EC_State
                        BRA     BL_EC_ExpectProtocolValueRet
BL_EC_ExpectProtocolValueRet:
                        RETURN

;--------------------------------------------------------------------
; in: EC_CharOffset
; out: W: expected char (depending on EC_CharOffset)
; <CR><LF>PROTOCOL:
BL_GetPROTOCOL_Char:
                        MOVF    EC_CharOffset,w
                        SUBLW   _BL_GetEC2_DataLength      ; 
                        BNC     BL_GetEC2_CharError
                        MOVLW   HIGH    BL_ModemGetEC2_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BL_ModemGetEC2_CharTable
                        ADDWF   EC_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
BL_GetEC2_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
BL_ModemGetEC2_CharTable:
                        DB      CR,LF
                        DB      'P','R'
                        DB      'O','T'
                        DB      'O','C'
                        DB      'O','L'
                        DB      ':',0x00
_BL_GetEC2_DataLength   EQU     D'11'

;--------------------------------------------------------------------
BL_EC_Finished:
                        RETURN
;--------------------------------------------------------------------
BL_EC_FinishedErr:
                        RETURN

;--------------------------------------------------------------------
BL_ModemCMD_Table:
_BL_ModemCmd000         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd000
_BL_ModemCmd001         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd001
_BL_ModemCmd002         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd002
_BL_ModemCmd003         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd003
_BL_ModemCmd004         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd004
_BL_ModemCmd005         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd005
_BL_ModemCmd006         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd006
_BL_ModemCmd007         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd007
_BL_ModemCmd008         EQU     ($-BL_ModemCMD_Table)/_NEXT_CMD_REL
                        DW      BL_ModemCmd008
BL_ModemCMD_TableEnd:
_BL_MaxCommandNumber       EQU     ($-BL_ModemCMD_Table)/2    ; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
; AT command (the same as cmd #001)
BL_ModemCmd000:
                        DB      'A','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
; AT command
BL_ModemCmd001:
                        DB      'A','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Activate command echo
BL_ModemCmd002:
                        DB      'A','T'
                        DB      'E','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Display acknowledgements
; ATQ0
BL_ModemCmd003:
                        DB      'A','T'
                        DB      'Q','0'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Output acknowledgements as text
; ATV1
BL_ModemCmd004:
                        DB      'A','T'
                        DB      'V','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Answer incoming call
; ATA
BL_ModemCmd005:
                        DB      'A','T'
                        DB      'A',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Hang-up
; ATH
BL_ModemCmd006:
                        DB      'A','T'
                        DB      'H',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Dial command
; ATD
BL_ModemCmd007:
                        DB      'A','T'
                        DB      'D',0x00
;--------------------------------------------------------------------
; Disable local echo command
; ATE0
BL_ModemCmd008:
                        DB      'A','T'
                        DB      'E','0'
                        DB      CR,0x00

;--------------------------------------------------------------------
; sends/receives data
; should be called often enough
; out: zero flag is set if RX/TX buffer overflow (or error condition)
BL_MRX_TX:
#if 1
; send using no interrupts
; check if we have something to send
                        CALL    BL_MTX_QueueStatusEmpty
                        BZ      BL_MRX_TX_NothingToSend    ; empty queue
; send current byte from TX_Queue if we can
                        CALL    BL_CheckModemTX
                        BNZ     BL_MRX_TX_01       ; previous data in modem is not sent
; data sent
                        CALL    BL_GetByteFromMTX_Queue
                        BNZ     BL_MRX_TX_00
; should never happen
;                MOVLW   _MRX_TX_ShouldNeverHappenError
;                GOTO    CriticalErrorHalt               ; 
                        BRA     BL_MRX_TX_Error
BL_MRX_TX_00:
                        CALL    BL_WriteModemData
;;              BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
;;              CALL    QT_SendChar
                        BRA     BL_MRX_TX_01
;MRX_TX_Err01:
;                       BRA     MRX_TX_Error
;                       BRA     MRX_TX_01
BL_MRX_TX_01:
BL_MRX_TX_NothingToSend:
#endif

#if 1   ; !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                        CALL    BL_CheckModemRX
                        BZ      BL_MRX_DataNotReceived             ; no data from the modem
; we have data from the modem
; check for possible data loss (insufficient software design)
;               BTFSS   Flag,_ModemRX_Performance
;               BRA     RX_TX_01ss
;               MOVLW   _ModemRX_PossibleDataLoss
;               CALL    CriticalError
;MRX_TX_01ss:
;               BSF     Flag,_ModemRX_Performance

                        CALL    BL_ReadModemData
                RCALL   BL_PutByteToMRX_Queue      ;
                        BZ      BL_MRX_TX_Error
BL_MRX_DataNotReceived:
; reset flag
;               BCF     Flag,_ME_RX_Performance
#endif
; result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
BL_MRX_TX_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
#if CLOCK==D'11059200'*d'4'
_BL_ModemTimingUnit100ms        EQU     D'3400'*d'4'
#else
_BL_ModemTimingUnit100ms        EQU     D'3400'
#endif

;--------------------------------------------------------------------
_BL_ModemWaitDataTimeout           EQU     (D'5'*_BL_ModemTimingUnit100ms)&0xFFFF
_BL_ModemWaitDataTimeoutG          EQU     ((D'5'*_BL_ModemTimingUnit100ms)>>D'16')
BL_ModemSetWaitDataTimeout:
                        MOVLW   _BL_ModemWaitDataTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _BL_ModemWaitDataTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _BL_ModemWaitDataTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_BL_ModemWaitConnectTimeout        EQU  (D'150'*_BL_ModemTimingUnit100ms)&0xFFFF
_BL_ModemWaitConnectTimeoutG       EQU  ((D'150'*_BL_ModemTimingUnit100ms)>>D'16')
BL_ModemWaitConnectTimeout:
                        MOVLW   _BL_ModemWaitConnectTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _BL_ModemWaitConnectTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _BL_ModemWaitConnectTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_BL_ModemWaitRingTimeout        EQU     (D'200'*_BL_ModemTimingUnit100ms)&0xFFFF
_BL_ModemWaitRingTimeoutG       EQU     ((D'200'*_BL_ModemTimingUnit100ms)>>D'16')
BL_ModemWaitRingTimeout:
                        MOVLW   _BL_ModemWaitRingTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _BL_ModemWaitRingTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _BL_ModemWaitRingTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_BL_ModemRingLED_Timeout        EQU     (D'1'*_BL_ModemTimingUnit100ms)&0xFFFF
_BL_ModemRingLED_TimeoutG       EQU     ((D'1'*_BL_ModemTimingUnit100ms)>>D'16')
BL_ModemRingLED_Timeout:
                        MOVLW   _BL_ModemRingLED_TimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _BL_ModemRingLED_Timeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _BL_ModemRingLED_Timeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_BL_ModemGuardTimeTimeout       EQU     (D'10'*_BL_ModemTimingUnit100ms)&0xFFFF
_BL_ModemGuardTimeTimeoutG      EQU     ((D'10'*_BL_ModemTimingUnit100ms)>>D'16')
BL_ModemSetGuardTimeTimeout:
                        MOVLW   _BL_ModemGuardTimeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _BL_ModemGuardTimeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _BL_ModemGuardTimeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_RBldr10_SecTimeout       EQU     (D'100'*_BL_ModemTimingUnit100ms)&0xFFFF
_RBldr10_SecTimeoutG      EQU     ((D'100'*_BL_ModemTimingUnit100ms)>>D'16')
BL_SetBldr10_SecTimeout:
                        MOVLW   _RBldr10_SecTimeoutG
                        MOVWF   BldrTimeoutG
                        MOVLW   HIGH    _RBldr10_SecTimeout
                        MOVWF   BldrTimeoutH
                        MOVLW   LOW     _RBldr10_SecTimeout
                        MOVWF   BldrTimeoutL
                        RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
BL_ModemClearElapsedTime:
                        CLRF    ModemElapsedTimeG
                        CLRF    ModemElapsedTimeH
                        CLRF    ModemElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
BL_ModemIncElapsedTime:
                        INCFSZ  ModemElapsedTimeL,f
                        BRA     BL_ModemIE0
                        INCFSZ  ModemElapsedTimeH,f
                        BRA     BL_ModemIncElapsedTimeRet
                        INCF    ModemElapsedTimeG,f
                        RETURN
BL_ModemIE0:
                        BRA     BL_ModemIncElapsedTimeRet
BL_ModemIncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
BL_ModemIncTimeTimeoutCheck:
                        RCALL   BL_ModemIncElapsedTime
;                       BRA     BL_ModemTimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
BL_ModemTimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ModemTimeoutG,w         ;
                        SUBWF   ModemElapsedTimeG,w             ; W:=ElapsedTimeG-nn
                        BNZ     BL_ModemTE_TimeoutG                ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ModemTimeoutH,w         ;
                        SUBWF   ModemElapsedTimeH,w             ; W:=ElapsedTimeH-nn
                        BNZ     BL_ModemTE_TimeoutL
; Compare lower bytes
                        MOVF    ModemTimeoutL,W         ;
                        SUBWF   ModemElapsedTimeL,w             ;W:=ElapsedTimeL-nn
                        BNC     BL_ModemTE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
BL_ModemTimeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BL_ModemTE_TimeoutG:
                        BRA     BL_ModemTE_TimeoutG1
BL_ModemTE_TimeoutG1:
                        NOP
BL_ModemTE_TimeoutL:
                        NOP
                        BNC     BL_ModemTE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BL_ModemTE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
BL_ExpectOK_Init:
                        CLRF    ExpectOK_Pointer
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if '<CR><LF>OK<CR><LF>' detected
BL_ExpectOK:
; keep WREG
                        MOVFF   WREG,KeepW_01
                RCALL   BL_ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      BL_ExpectOK_RetZ   ; success, already finished
; compare chars
                        SUBWF   KeepW_01,w
                        BZ      BL_ExpectOK_CheckLastZ
; miscompare, try to verify as the first char
                        CLRF    ExpectOK_Pointer
                RCALL   BL_ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      BL_ExpectOK_RetZ   ; success, this was the last one == the first (empty table)
; compare first chars
                        SUBWF   KeepW_01,w
                        BZ      BL_ExpectOK_CheckLastZ
                        BRA     BL_ExpectOK_RetNone
BL_ExpectOK_CheckLastZ:
; check if this is the last character
                        INCF    ExpectOK_Pointer,f
                RCALL   BL_ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      BL_ExpectOK_RetZ   ; success, this was the last one
; continue with next
;                       BRA     BL_ExpectOK_RetNone
BL_ExpectOK_RetNone:
                        BCF     STATUS,Z
                        BRA     BL_ExpectOK_Ret
BL_ExpectOK_RetZ:
                        BSF     STATUS,Z
BL_ExpectOK_Ret:
                        MOVFF   KeepW_01,WREG
                        RETURN
;--------------------------------------------------------------------
BL_ExpectOK_Sub:
                        MOVF    ExpectOK_Pointer,w
                        MOVWF   OffsetL
                        ADDWF   OffsetL,f
; check pointer range
;                        SUBLW   (BL_ExpectOK_Branch_TableEnd-BL_ExpectOK_Branch_Table)/_NEXT_CMD_REL
;                        BNC     BL_ExpectOK_Error
                        MOVLW   LOW     BL_ExpectOK_Branch_Table   ;
                        ADDWF   OffsetL,f               ;
                        MOVLW   HIGH    BL_ExpectOK_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    OffsetL,w
                        MOVWF   PCL                     ; load computed offset in PCL
BL_ExpectOK_Branch_Table:
                        RETLW   CR
                        RETLW   LF
                        RETLW   'O'
                        RETLW   'K'
                        RETLW   CR
                        RETLW   LF
                        RETLW   0x00
BL_ExpectOK_Branch_TableEnd:
;BL_ExpectOK_Error:
;                        MOVLW   _ExpectOK_Error
;                        GOTO    BL_CriticalErrorHalt
                        BCF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
;BL_ExpectOK_FromSEB_Init:
;                        CLRF    ExpectOK_FromSEB_Pointer
;                        RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
BL_PutByteToMTX_Queue:
; keep WREG
                        MOVFF   WREG,MTX_KeepWREG
; Keep FSR2
        MOVFF   FSR2H,MTX_KeepFSR2H
        MOVFF   FSR2L,MTX_KeepFSR2L
; $$$
; check if MTX queue overflow condition
; CALL  MTX_QueueStatusFull

; check integrity
;                        RCALL   BL_ChkMTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _MTX_DataBufferLength
                        SUBWF   MTX_ByteCounterH,w
                        BNZ     BL_PutByteToMTX_Queue01
                        MOVLW   LOW     _MTX_DataBufferLength
                        SUBWF   MTX_ByteCounterL,w
                        BC      BL_PutByteToMTX_QueueFullErr               ; queue is full
BL_PutByteToMTX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    MTX_DataPointerL,w
                        ADDWF   MTX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    MTX_DataPointerH,w
                        ADDWFC  MTX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    MTX_DataBufferEnd
                        BNZ     BL_PutByteToMTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MTX_DataBufferEnd
BL_PutByteToMTX_Queue01a:
                        BC      BL_PutByteToMTX_Queue02    ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   LOW     _MTX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _MTX_DataBufferLength
                        SUBWFB  FSR2H,f
#else
                        MOVLW   HIGH    MTX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     MTX_DataBuffer
                        MOVWF   FSR2L
#endif
BL_PutByteToMTX_Queue02:
; place data there
                        MOVFF   MTX_KeepWREG,INDF2
; increment counter
                        INCF    MTX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    MTX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     BL_PutByteToMTX_QueueRestW
BL_PutByteToMTX_QueueFullErr:
#if 0
; remove this later
;                MOVLW   _MTX_QueueOverflowError
;                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
BL_PutByteToMTX_QueueRestW:
; restore FSR2
        MOVFF   FSR2H,MTX_KeepFSR2H
        MOVFF   FSR2L,MTX_KeepFSR2L
; restore WREG
                        MOVFF   MTX_KeepWREG,WREG
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, MTX_Temp
BL_GetByteFromMTX_Queue:
; check integrity
;                        RCALL   ChkMTX_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    BL_MTX_QueueStatusEmpty
                        BNZ     BL_GetByteFromMTX_Queue01
; error (empty queue)
;GetByteFromMTX_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     BL_GetByteFromMTX_QueueRet
BL_GetByteFromMTX_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   MTX_DataPointerL,FSR2L
                        MOVFF   MTX_DataPointerH,FSR2H
                        MOVFF   POSTINC2,MTX_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    MTX_DataBufferEnd
                        BNZ     BL_GetByteFromMTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MTX_DataBufferEnd
BL_GetByteFromMTX_Queue01a:
                BC      BL_GetByteFromMTX_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    MTX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     MTX_DataBuffer
                        MOVWF   FSR2L
BL_GetByteFromMTX_Queue02:
; update pointer
                        MOVFF   FSR2L,MTX_DataPointerL
                        MOVFF   FSR2H,MTX_DataPointerH
; decrement counter
                        DECF    MTX_ByteCounterL,f
                        INFSNZ  MTX_ByteCounterL,w
                        DECF    MTX_ByteCounterH,f
; get current char from the queue
                        MOVFF   MTX_Temp,WREG
                        BCF     STATUS,Z
BL_GetByteFromMTX_QueueRet:
                        RETURN


;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
BL_MTX_QueueStatusEmpty:
                        MOVF    MTX_ByteCounterH,w
                        IORWF   MTX_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
BL_PutByteToMRX_Queue:
; keep WREG
                        MOVFF   WREG,MRX_KeepWREG
; check integrity
;                        RCALL   BL_ChkMRX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _MRX_DataBufferLength
                        SUBWF   MRX_ByteCounterH,w
                        BNZ     BL_PutByteToMRX_Queue01
                        MOVLW   LOW     _MRX_DataBufferLength
                        SUBWF   MRX_ByteCounterL,w
                        BC      BL_PutByteToMRX_QueueFullErr               ; queue is full
BL_PutByteToMRX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    MRX_DataPointerL,w
                        ADDWF   MRX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    MRX_DataPointerH,w
                        ADDWFC  MRX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    MRX_DataBufferEnd
                        BNZ     BL_PutByteToMRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MRX_DataBufferEnd
BL_PutByteToMRX_Queue01a:
                        BC      BL_PutByteToMRX_Queue02    ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   LOW     _MRX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _MRX_DataBufferLength
                        SUBWFB  FSR2H,f
#else
                        MOVLW   HIGH    MRX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     MRX_DataBuffer
                        MOVWF   FSR2L
#endif
BL_PutByteToMRX_Queue02:
; place data there
                        MOVFF   MRX_KeepWREG,INDF2
; increment counter
                        INCF    MRX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    MRX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     BL_PutByteToMRX_QueueRestW
BL_PutByteToMRX_QueueFullErr:
#if 0
; remove this later
;                MOVLW   _MRX_QueueOverflowError
;                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
BL_PutByteToMRX_QueueRestW:
                        MOVFF   MRX_KeepWREG,WREG
                        RETURN

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, MRX_Temp
BL_GetByteFromMRX_Queue:
; check integrity
;                        RCALL   BL_ChkMRX_DataPointersIntegrity
; check if have something in the RX queue
                        CALL    BL_MRX_QueueStatusEmpty
                        BNZ     BL_GetByteFromMRX_Queue01
; error (empty queue)
;GetByteFromMRX_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     BL_GetByteFromMRX_QueueRet
BL_GetByteFromMRX_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   MRX_DataPointerL,FSR2L
                        MOVFF   MRX_DataPointerH,FSR2H
                        MOVFF   POSTINC2,MRX_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    MRX_DataBufferEnd
                        BNZ     BL_GetByteFromMRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MRX_DataBufferEnd
BL_GetByteFromMRX_Queue01a:
                BC      BL_GetByteFromMRX_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    MRX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     MRX_DataBuffer
                        MOVWF   FSR2L
BL_GetByteFromMRX_Queue02:
; update pointer
                        MOVFF   FSR2L,MRX_DataPointerL
                        MOVFF   FSR2H,MRX_DataPointerH
; decrement counter
                        DECF    MRX_ByteCounterL,f
                        INFSNZ  MRX_ByteCounterL,w
                        DECF    MRX_ByteCounterH,f
; get current char from the queue
                        MOVFF   MRX_Temp,WREG
                        BCF     STATUS,Z
BL_GetByteFromMRX_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
BL_MRX_QueueStatusEmpty:
                        MOVF    MRX_ByteCounterH,w
                        IORWF   MRX_ByteCounterL,w
                        RETURN

;--------------------------------------------------------------------
BL_SendBldrPromptToModem:
                        MOVLW   CR
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   LF
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'R'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'B'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'o'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'o'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   't'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'l'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'o'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'a'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'd'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'e'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   'r'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   '>'
                        RCALL   BL_PutByteToMTX_Queue
                        MOVLW   ' '
                        RCALL   BL_PutByteToMTX_Queue

                        RETURN

;--------------------------------------------------------------------
BL_ProcessStatusLED_Init:
                        MOVLW   _BL_StatusLED_Ready
BL_ProcessStatusLED01:
                        MOVWF   StatusLED_State
                        INCF    WREG,w                  ; just to force reload
                        MOVWF   StatusLED_StatePrev
; 
                        CALL    BL_UpdateStatusLED
                        RETURN
;--------------------------------------------------------------------
BL_SetStatusLED_Off:
                        MOVLW   _BL_StatusLED_Off
                        GOTO    BL_ProcessStatusLED01
;--------------------------------------------------------------------
BL_SetStatusLED_Ready:
                        MOVLW   _BL_StatusLED_Ready
                        GOTO    BL_ProcessStatusLED01

;--------------------------------------------------------------------
; const
_BL_TildaNumber         EQU     D'50'
BL_ExpectTildaInit:
                        MOVLW   0x00
                        MOVFF   WREG,ExpectTildaPointer
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if "~...~" detected
BL_ExpectTilda:
; keep WREG
                        MOVFF   WREG,KeepW_01
                        SUBLW   '~'
                        BTFSS   STATUS,Z
                        BRA     BL_ExpectTilda01
; tilda detected
                        MOVFF   ExpectTildaPointer,WREG
                        INCF    WREG,f
                        MOVFF   WREG,ExpectTildaPointer
                        SUBLW   _BL_TildaNumber
                        BTFSC   STATUS,C
                        BRA     BL_ExpectTildaRetNZ
; success
                        MOVFF   ExpectTildaPointer,WREG
                        DECF    WREG,f
                        MOVFF   WREG,ExpectTildaPointer
                        BRA     BL_ExpectTildaRetZ
BL_ExpectTilda01:
; another char
                        RCALL   BL_ExpectTildaInit
BL_ExpectTildaRetNZ:
                        BCF     STATUS,Z
                        BRA     BL_ExpectTildaRet
BL_ExpectTildaRetZ:
                        BSF     STATUS,Z
BL_ExpectTildaRet:
                        MOVFF   KeepW_01,WREG
                        RETURN
