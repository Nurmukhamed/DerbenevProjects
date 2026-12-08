; SLM24xx modem high-level routines
; mdm_proc.asm

; used files: SLM24_P.asm

;#define MDM_TRACE_TO_SERIAL2        0      ; defined in main routine

; const
_NumberOfRingsBeforeAnswer      EQU     D'1'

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
; ModemProcessInit
; MRX_QueueStatusEmpty
; GetByteFromMRX_Queue
; PutByteToMTX_Queue
; MTX_QueueStatusFull   - $$$ TO BE DONE !!!
; MRX_TX                - send and receive

;--------------------------------------------------------------------
ModemProcessInit:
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

                MOVLW   _ModemInitState
                CALL    SetModemProcessState
                RETURN

;--------------------------------------------------------------------
ModemProcess:
#if MDM_TRACE_TO_SERIAL2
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
                        MOVF    ModemProcessState,w

                                MOVLW   _NumberOfModemProcessStates
                                SUBWF   ModemProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    ModemBranchError                ; C=0 if (-)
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
                                MOVLW   LOW ModemBranchTable            ;
                                ADDWF   ProcessMdmOffsetL,f             ;
                                MOVLW   HIGH ModemBranchTable
                                ADDWFC  ProcessMdmOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMdmOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
ModemBranchTable:
_ModemInitState                 EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 00
                                GOTO    ModemInitState
_ModemWaitForReadyState         EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 00
                                GOTO    ModemWaitForReadyState
_ModemCheckIfAvail01            EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 01
                                GOTO    ModemCheckIfAvail01
_ModemCheckIfAvail02            EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 02
                                GOTO    ModemCheckIfAvail02
_ModemSendInitString01          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemSendInitString01
_ModemSendInitString02          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemSendInitString02
_ModemWaitForIncomingCall01     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemWaitForIncomingCall01
_ModemWaitForIncomingCall02     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemWaitForIncomingCall02
_ModemAnswerIncomingCall01      EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemAnswerIncomingCall01
_ModemAnswerIncomingCall02      EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemAnswerIncomingCall02
_ModemInConnected01             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInConnected01
_ModemInConnected02             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInConnected02
_ModemDialoutToSEB_00           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemDialoutToSEB_00
_ModemDialoutToSEB_01           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemDialoutToSEB_01
_ModemDialoutToSEB_02           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemDialoutToSEB_02
_ModemDialoutToSEB_Fin          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemDialoutToSEB_Fin
_ModemWaitOutConnection01       EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemWaitOutConnection01
_ModemWaitOutConnection02       EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemWaitOutConnection02
_ModemExpectOK_FromSEB_01       EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemExpectOK_FromSEB_01
_ModemExpectOK_FromSEB_02       EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemExpectOK_FromSEB_02
_ModemInSendSiteID_01           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendSiteID_01
_ModemInSendSiteID_02           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendSiteID_02
_ModemInSendPrompt01            EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendPrompt01
_ModemInExpectPassword01        EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInExpectPassword01
_ModemInExpectPassword01A       EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInExpectPassword01A
_ModemInExpectPassword02        EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInExpectPassword02
_ModemInSendBye01               EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendBye01
_ModemInSendBye02               EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendBye02
_ModemInSendESC_01              EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendESC_01
_ModemInSendESC_02              EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendESC_02
_ModemInSendESC_03              EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInSendESC_03
_ModemResetIncomingConnection01 EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemResetIncomingConnection01
_ModemResetIncomingConnection02 EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemResetIncomingConnection02
_ModemInTransparentCOM1_01      EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInTransparentCOM1_01
_ModemInTransparentCOM1_02      EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInTransparentCOM1_02
_ModemInTransparentCOM2_01      EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInTransparentCOM2_01
_ModemInTransparentCOM2_02      EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemInTransparentCOM2_02
_ModemOutWaitBeforeRedial01     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutWaitBeforeRedial01
_ModemOutWaitBeforeRedial02     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutWaitBeforeRedial02
_ModemResetOutgoingConnection01 EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemResetOutgoingConnection01
_ModemResetOutgoingConnection02 EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemResetOutgoingConnection02
_ModemOutSendSiteID_01          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendSiteID_01
_ModemOutSendSiteID_02          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendSiteID_02
_ModemOutConnected01            EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutConnected01
_ModemOutConnected02            EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutConnected02
_ModemOutSendESC_01             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendESC_01
_ModemOutSendESC_02             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendESC_02
_ModemOutSendESC_03             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendESC_03
_ModemOutSendBye01              EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendBye01
_ModemOutSendBye02              EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendBye02
_ModemOutExpectPassRequest01    EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutExpectPassRequest01
_ModemOutExpectPassRequest02    EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutExpectPassRequest02
_ModemOutSendPassword01         EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendPassword01
_ModemOutSendPassword02         EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendPassword02
_ModemDisableEcho01             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemDisableEcho01
_ModemDisableEcho02             EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemDisableEcho02
_ModemOutSendPrompt01           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendPrompt01
_ModemOutSendPrompt02           EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutSendPrompt02
_ModemOutTransparentCOM1_01     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutTransparentCOM1_01
_ModemOutTransparentCOM1_02     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutTransparentCOM1_02
_ModemOutTransparentCOM2_01     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutTransparentCOM2_01
_ModemOutTransparentCOM2_02     EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    ModemOutTransparentCOM2_02
_ModemPauseState01              EQU     ($-ModemBranchTable)/_NEXT_CMD
                                GOTO    ModemPauseState01                       ; 
_ModemPauseState02              EQU     ($-ModemBranchTable)/_NEXT_CMD
                                GOTO    ModemPauseState02                       ; 
#if 0
_ModemHUP_State01               EQU     ($-ModemBranchTable)/_NEXT_CMD
                                GOTO    ModemHUP_State01                        ; 
_ModemHUP_State02               EQU     ($-ModemBranchTable)/_NEXT_CMD
                                GOTO    ModemHUP_State02                        ; 
#endif
ModemBranchTable_End            EQU     $
_NumberOfModemProcessStates     EQU     (ModemBranchTable_End-ModemBranchTable)/_NEXT_CMD
ModemBranchError:               
; System error
                        MOVLW   _ModemBranchError       ; error code
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetModemProcessState:
                        MOVWF   ModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInitState:
                        CALL    SetStatusLED_Off
                        CALL    ResetModem

                        CALL    ExpectTildaInit
                        BCF     ModemFlags,_EnterConfigMode
; change state
                        CALL    ModemWaitResetTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemWaitForReadyState

                        CALL    SetModemProcessState
                        RETURN
;--------------------------------------------------------------------
ModemWaitForReadyState:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemWaitForReadyStateRet      ; continue to wait
; timeout
                        MOVLW   _ModemCheckIfAvail01
                        CALL    SetModemProcessState
ModemWaitForReadyStateRet:
                        RETURN
                        
;--------------------------------------------------------------------
ModemCheckIfAvail01:
; Check if Modem is available
; send "AT" command
                MOVLW   D'01'
                        CALL    SendCommandToModem
                        BZ      ModemCheckIfAvail01_Err

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemCheckIfAvail02
                        GOTO    SetModemProcessState
ModemCheckIfAvail01_Err:
                        MOVLW   _ModemError02A
                        CALL    CriticalErrorHalt
                        MOVLW   _ModemCheckIfAvail01
                        GOTO    SetModemProcessState
;--------------------------------------------------------------------
ModemCheckIfAvail02:
#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemCheckIfAvail02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemCheckIfAvail02s:
#endif
                        CALL    RX_TX2i

; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemCheckIfAvail02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BZ      ModemCheckIfAvail02_OK
ModemCheckIfAvail02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemCheckIfAvail02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemCheckIfAvail02_Nothing
;                       BTFSS   Flag,_Passed
;                       BRA     ModemCheckIfAvail02_Err
ModemCheckIfAvail02_OK:
; OK received
                        CALL    SetStatusLED_Ready

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime
; change state
                        MOVLW   _ModemSendInitString01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemCheckIfAvail02_Err:
; ME Response is not 'OK'
ModemCheckIfAvail02_Nothing:
                        GOTO    NoModemResponse
ModemCheckIfAvail02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemSendInitString01:
                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime
; send init string
                        MOVLW   HIGH    _EEi_MODEM_INIT_STRING
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_MODEM_INIT_STRING
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        BZ      ModemSendInitString01s  ; empty string - skip
ModemSendInitString01r:
                        CALL    IntEE_Read
                        BZ      ModemSendInitString01f
                        CALL    PutByteToMTX_Queue
                        BZ      ModemSendInitString01f  ; on error
                        CALL    IncIntEE_Address
                        BRA     ModemSendInitString01r
ModemSendInitString01f:
			MOVLW	CR
                        CALL    PutByteToMTX_Queue
                        MOVLW   _ModemSendInitString02
                        GOTO    SetModemProcessState
ModemSendInitString01s:
                        MOVLW   _ModemDisableEcho01
                        GOTO    SetModemProcessState
                        RETURN
;--------------------------------------------------------------------
ModemSendInitString02:
#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemSendInitString02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemSendInitString02s:
#endif
                 CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemSendInitString02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BZ      ModemSendInitString02_OK
ModemSendInitString02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemSendInitString02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemDisableEcho02_Nothing
;                       BTFSS   Flag,_Passed
;                       BRA     ModemSendInitString02_Err
ModemSendInitString02_OK:
; OK received
;                        CALL    SetStatusLED_Ready
                        MOVLW   _ModemDisableEcho01
                        GOTO    SetModemProcessState
ModemSendInitString02_Err:
; Modem Response is not 'OK'
ModemSendInitString02_Nothing:
                        GOTO    NoModemResponse
ModemSendInitString02_Ret:
                        RETURN
#if 0
;--------------------------------------------------------------------
ModemHUP_State01:
; send "ATH" command
                MOVLW   _ModemCmd006
                        CALL    SendCommandToModem
                        BZ      ModemHUP_State01_Err

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemHUP_State02
                        GOTO    SetModemProcessState
ModemHUP_State01_Err:
                        MOVLW   _ModemError02A	; $$$ modify
                        CALL    CriticalErrorHalt
                        MOVLW   _ModemCheckIfAvail01
                        GOTO    SetModemProcessState

;--------------------------------------------------------------------
ModemHUP_State02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemHUP_State02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemHUP_State02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemHUP_State02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemHUP_State02_OK
ModemHUP_State02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemHUP_State02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemHUP_State02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemHUP_State02_Err
ModemHUP_State02_OK:
; "OK" received
;                MOVLW   _StatusLED_Ready
;                MOVWF   StatusLED_State

                        MOVLW   _ModemDisableEcho01
                        GOTO    SetModemProcessState
ModemHUP_State02_Err:
; change state
                        MOVLW   _ModemInitState
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemHUP_State02_NA:
                        GOTO    NoModemResponse
ModemHUP_State02_Ret:
                        RETURN

#endif

;--------------------------------------------------------------------
ModemDisableEcho01:
; Check if Modem is available
; send "ATE0" command
                MOVLW   _ModemCmd008
                        CALL    SendCommandToModem
                        BZ      ModemDisableEcho01_Err

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemDisableEcho02
                        GOTO    SetModemProcessState
ModemDisableEcho01_Err:
                        MOVLW   _ModemError02A
                        CALL    CriticalErrorHalt
                        MOVLW   _ModemCheckIfAvail01
                        GOTO    SetModemProcessState
;--------------------------------------------------------------------
ModemDisableEcho02:
#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemDisableEcho02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemDisableEcho02s:
#endif
                 CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemDisableEcho02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BZ      ModemDisableEcho02_OK
ModemDisableEcho02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemDisableEcho02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemDisableEcho02_Nothing
;                       BTFSS   Flag,_Passed
;                       BRA     ModemDisableEcho02_Err
ModemDisableEcho02_OK:
; OK received
;                        CALL    SetStatusLED_Ready

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime
; init variables
                        BCF     ModemFlags,_RingDetected
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
                        CALL    ModemWaitRingTimeout
                        CALL    ModemClearElapsedTime   ;

	                CALL    ExpectRingInit

                        MOVLW   _ModemWaitForIncomingCall01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemDisableEcho02_Err:
; Modem Response is not 'OK'
ModemDisableEcho02_Nothing:
                        GOTO    NoModemResponse
ModemDisableEcho02_Ret:
                        RETURN

;--------------------------------------------------------------------
; no response at all
NoModemResponse:
                        GOTO    ModemInitState

;--------------------------------------------------------------------
ModemWaitForIncomingCall01:
                        BTFSC   ModemProcessFlags,_InitiateOutgoingCall
                        BRA     ModemWaitForIncomingCall01d

#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemWaitForIncomingCall01s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemWaitForIncomingCall01s:
#endif
                        CALL    RX_TX2i
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemWaitForIncomingCall01t             ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    ExpectRing
                        BZ      ModemWaitForIncomingCall01b     ; ring detected
ModemWaitForIncomingCall01t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemWaitForIncomingCall01_Ret  ; continue to wait
; timeout
                        MOVLW   _ModemInitState		;_ModemCheckIfAvail01
                        CALL    SetModemProcessState
                        BRA     ModemWaitForIncomingCall01_Ret  ;_Ret
; EXTERNAL ENTRY from ModemOutWaitBeforeRedial01 process
ModemWaitForIncomingCall01b:
;               BTFSC   ModemFlags,_RingDetected
;               BRA     ModemWaitForIncomingCall01b_Skip
; for testing only
;        MOVLW   '*'
;        CALL    QT2_SendCharModemResp
;               BSF     ModemFlags,_RingDetected
                INCF    RingsCounter,f
                MOVLW   _NumberOfRingsBeforeAnswer
                SUBWF   RingsCounter,w
                BTFSC   STATUS,C
                BSF     ModemFlags,_AnswerNeeded        ; RingsCounter>=


                        BTFSS   ModemFlags,_AnswerNeeded
                        BRA     ModemWaitForIncomingCall01_C2

                        MOVLW   _ModemAnswerIncomingCall01              ; 
                        RCALL   SetModemProcessState
                        BRA     ModemWaitForIncomingCall01_Ret
ModemWaitForIncomingCall01d:
                        MOVLW   _ModemDialoutToSEB_00              ; 
                        RCALL   SetModemProcessState
                        BRA     ModemWaitForIncomingCall01_Ret
ModemWaitForIncomingCall01_C2:

; change ME status LED
                MOVLW   _StatusLED_Ring
                MOVWF   StatusLED_State

                CALL    ExpectRingInit
                BCF     ModemFlags,_RingDetected

                        CALL    ModemClearElapsedTime
                        CALL    ModemRingLED_Timeout
                        MOVLW   _ModemWaitForIncomingCall02
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemWaitForIncomingCall01b_Skip:
ModemWaitForIncomingCall01_Ret:
                        RETURN
;--------------------------------------------------------------------
ModemWaitForIncomingCall02:
#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemWaitForIncomingCall02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemWaitForIncomingCall02s:
#endif

                        CALL    RX_TX2i
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemWaitForIncomingCall02a             ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectRing
                        BZ      ModemWaitForIncomingCall02b     ; ring detected
ModemWaitForIncomingCall02a:
                        BRA     ModemWaitForIncomingCall02t
ModemWaitForIncomingCall02b:
; for testing only
;        MOVLW   '&'
;        CALL    QT2_SendCharModemResp
                INCF    RingsCounter,f
                MOVLW   _NumberOfRingsBeforeAnswer
                SUBWF   RingsCounter,w
                BTFSC   STATUS,C
                BSF     ModemFlags,_AnswerNeeded        ; RingsCounter>=

                CALL    ExpectRingInit

                BTFSS   ModemFlags,_AnswerNeeded        ; RingsCounter>=
                BRA     ModemWaitForIncomingCall02b_Skip
ModemWaitForIncomingCall02ans:
; change state
                        MOVLW   _ModemAnswerIncomingCall01              ; 
                        GOTO    SetModemProcessState

ModemWaitForIncomingCall02b_Skip:

ModemWaitForIncomingCall02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemWaitForIncomingCall02t1    ; continue to wait
; timeout
; change ME status LED
                MOVLW   _StatusLED_Off  ; $$$ change later
                MOVWF   StatusLED_State

                        CALL    ModemWaitRingTimeout
                        CALL    ModemClearElapsedTime
; change state
                        MOVLW   _ModemWaitForIncomingCall01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemWaitForIncomingCall02t1:

ModemWaitForIncomingCall02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemAnswerIncomingCall01:
;                MOVLW   _StatusLED_Off
;                MOVWF   StatusLED_State

; send "ATA" command
                MOVLW   _ModemCmd005
                        CALL    SendCommandToModem
                        BZ      ModemAnswerIncomingCall01_Err

                        CALL    ModemWaitInConnectTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectConnectInit
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; set LED
;               MOVLW   _StatusLED_Connected
;               MOVWF   StatusLED_State
; change state
                        MOVLW   _ModemAnswerIncomingCall02
                        GOTO    SetModemProcessState
ModemAnswerIncomingCall01_Err:
                        MOVLW   _ModemError02A          ; $$$
                        CALL    CriticalErrorHalt
                        MOVLW   _ModemInitState         ; _ModemAnswerIncomingCall01
                        GOTO    SetModemProcessState

;--------------------------------------------------------------------
ModemAnswerIncomingCall02:
#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemAnswerIncomingCall02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemAnswerIncomingCall02s:
#endif
                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemAnswerIncomingCall02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectConnect
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemAnswerIncomingCall02_OK
ModemAnswerIncomingCall02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemAnswerIncomingCall02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemAnswerIncomingCall02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemAnswerIncomingCall02_Err
ModemAnswerIncomingCall02_OK:
; "CONNECT" received
                MOVLW   _StatusLED_Connected
                MOVWF   StatusLED_State

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemInSendSiteID_01
                        GOTO    SetModemProcessState
ModemAnswerIncomingCall02_Err:
; init variables
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
;                        CALL    ModemWaitRingTimeout
;                        CALL    ModemClearElapsedTime   ;
                        MOVLW   _ModemInitState         ; _ModemWaitForIncomingCall01     ; $$$
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemAnswerIncomingCall02_NA:
                        GOTO    NoModemResponse
ModemAnswerIncomingCall02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemInSendPrompt01:
                        CALL    SendInPromptToSEB_ToModem
                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime

                        MOVLW   _ModemInConnected01
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInConnected01:
; initialize
                CALL    SetCMD_OutputDeviceToModem      ; needs ATE0 before use!!!
                CALL    CMD_ReaderInit

                        CALL    ExpectNoCarrierInit

                        CALL    ModemSetConnectionTimeout
                        CALL    ModemClearElapsedTime

                        MOVLW   _ModemInConnected02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInConnected02:
#if 1
                        CALL    RX_TX1

                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInConnected02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInConnected02s:
#endif

                        CALL    RX_TX2i
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInConnected02t               ; empty queue
; we have data received
; reset time
                        CALL    ModemClearElapsedTime

;                       BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
;                CALL    PutByteToMTX_Queue
                        CALL    ExpectNoCarrier
                        BZ      ModemInConnected02_NC  ; NO CARRIER
                CALL    CMD_ReaderProc
                BZ      ModemInConnected02n
ModemInConnected02t:
                       CALL    ModemIncTimeTimeoutCheck
                       BNZ     ModemInConnected02_Ret    ; continue to wait
; timeout
ModemInConnected02x:
                        MOVLW   _ModemInSendBye01
                        CALL    SetModemProcessState
                        BRA     ModemInConnected02_Ret

                        BRA     ModemInConnected02_Ret
; <CR> detected, new prompt
ModemInConnected02n:
; special check for BYE command
			BTFSC	CMD_Flags,_BYE_Flag
			BRA	ModemInConnected02x
; special check if TRANSPARENT_COM1 or TRANSPARENT_COM2 commands
                        BTFSC   CMD_Flags,_CMD_Transparent
                        BRA     ModemInConnected02n1
                        MOVLW   _ModemInSendPrompt01
                        CALL    SetModemProcessState
                        BRA     ModemInConnected02_Ret
; TRANSPARENT_COM1 and TRANSPARENT_COM2 commands modify ModemProcessState directly
ModemInConnected02n1:
                        BRA     ModemInConnected02_Ret
; check if we have received something
;                       BTFSS   ModemFlags,_ResponseReceived
;                       BRA     ModemInConnected02_NA
ModemInConnected02_NC:
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        BRA     ModemInConnected02_Ret
ModemInConnected02_NA:
; $$$
ModemInConnected02_Ret:
                        RETURN

;--------------------------------------------------------------------
; COM1 Transparent mode
ModemInTransparentCOM1_01:
                        CALL    ModemTransparentModeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectET_Init
                        CALL    ExpectNoCarrierInit
                        MOVLW   _ModemInTransparentCOM1_02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInTransparentCOM1_02:
                        CALL    RX_TX1
                        CALL    RX_TX2i

; check data from SERIAL1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInTransparentCOM1_02b            ; empty queue
; we have data received
                        CALL    ModemClearElapsedTime
                        CALL    GetByteFromRX1_Queue
                        CALL    PutByteToMTX_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
#if 0
; for testing only
                                CALL    PutByteToTX2_Queue
#endif
ModemInTransparentCOM1_02b:

; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInTransparentCOM1_02t            ; empty queue
; we have data from the modem - reset time
                        CALL    ModemClearElapsedTime
; send char from the modem to COM1
                        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX1_Queue
                        CALL    ExpectNoCarrier
                        BZ      ModemInTransparentCOM1_02NC
                        CALL    ExpectET
                        BZ      ModemInTransparentCOM1_02e       ; exit
                        BRA     ModemInTransparentCOM1_02t
; exit from transparent mode
ModemInTransparentCOM1_02e:
                        MOVLW   _ModemInSendPrompt01
                        CALL    SetModemProcessState
                        BRA     ModemInTransparentCOM1_02_Ret
ModemInTransparentCOM1_02NC:
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        BRA     ModemInTransparentCOM1_02_Ret
ModemInTransparentCOM1_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInTransparentCOM1_02_Ret   ; continue to wait
; timeout
                        CALL    SendOutInactivityTimeoutMsg
                        BRA     ModemInTransparentCOM1_02e
ModemInTransparentCOM1_02_Ret:
                        RETURN

;--------------------------------------------------------------------
; COM2 Transparent mode
ModemInTransparentCOM2_01:
                        CALL    ModemTransparentModeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectET_Init
                        CALL    ExpectNoCarrierInit
                        MOVLW   _ModemInTransparentCOM2_02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInTransparentCOM2_02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInTransparentCOM2_02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInTransparentCOM2_02s:
#endif

                        CALL    RX_TX2
; check data from SERIAL2
                        CALL    RX2_QueueStatusEmpty
                        BZ      ModemInTransparentCOM2_02b            ; empty queue
; we have data received
                        CALL    ModemClearElapsedTime
                        CALL    GetByteFromRX2_Queue
                        CALL    PutByteToMTX_Queue
#if 0
; for testing only
                                CALL    PutByteToTX1_Queue
#endif
ModemInTransparentCOM2_02b:

; Wait for the command to complete
; send/receive
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInTransparentCOM2_02t            ; empty queue
; we have data from the modem - reset time
                        CALL    ModemClearElapsedTime
; send char from the modem to COM2
                        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX2_Queue
                        CALL    ExpectNoCarrier
                        BZ      ModemInTransparentCOM2_02NC
                        CALL    ExpectET
                        BZ      ModemInTransparentCOM2_02e       ; exit
                        BRA     ModemInTransparentCOM2_02t
; exit from transparent mode
ModemInTransparentCOM2_02e:
                        MOVLW   _ModemInSendPrompt01
                        CALL    SetModemProcessState
                        BRA     ModemInTransparentCOM2_02_Ret
ModemInTransparentCOM2_02NC:
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        BRA     ModemInTransparentCOM2_02_Ret
ModemInTransparentCOM2_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInTransparentCOM2_02_Ret   ; continue to wait
; timeout
                        CALL    SendOutInactivityTimeoutMsg
                        BRA     ModemInTransparentCOM2_02e
ModemInTransparentCOM2_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemInSendBye01:
                        CALL    SendByeToModem

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemInSendBye02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInSendBye02:
                CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInSendBye02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInSendBye02s:
#endif

                CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInSendBye02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemInSendBye02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInSendBye02_Ret   ; continue to wait
; timeout
; change state
                        MOVLW   _ModemInSendESC_01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemInSendBye02_Ret:
                        RETURN

;--------------------------------------------------------------------
; maintain leading guard time (before "+++") - init
ModemInSendESC_01:
                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemInSendESC_02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
; maintain leading guard time (before "+++") - main
ModemInSendESC_02:
                CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInSendESC_02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInSendESC_02s:
#endif

                CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInSendESC_02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemInSendESC_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInSendESC_02_Ret   ; continue to wait
; timeout
; send command to modem
                        CALL    SendThreePlusesToModem

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemInSendESC_03
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemInSendESC_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemInSendESC_03:
                CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInSendESC_03s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInSendESC_03s:
#endif
                CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInSendESC_03t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemInSendESC_03_OK
ModemInSendESC_03t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInSendESC_03_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemInSendESC_03_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemInSendESC_03_Err
ModemInSendESC_03_OK:
; "OK" received
;                        CALL    ModemSetGuardTimeTimeout
;                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemResetIncomingConnection01
                        GOTO    SetModemProcessState
ModemInSendESC_03_Err:
; change state
                        MOVLW   _ModemInitState     ; $$$
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemInSendESC_03_NA:
                        GOTO    NoModemResponse
ModemInSendESC_03_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemResetIncomingConnection01:
; clear LED
                MOVLW   _StatusLED_Off
                MOVWF   StatusLED_State

; send "ATH" command
                MOVLW   _ModemCmd006
                        CALL    SendCommandToModem
                        BZ      ModemResetIncomingConn01_Err

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemResetIncomingConnection02
                        GOTO    SetModemProcessState
ModemResetIncomingConn01_Err:
                        MOVLW   _ModemError02A          ; $$$
                        GOTO    CriticalErrorHalt
;                        MOVLW   _ModemInitState
;                        GOTO    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemResetIncomingConnection02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemResetIncomingConnection02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemResetIncomingConnection02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemResetIncomingConn02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemResetIncomingConn02_OK
ModemResetIncomingConn02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemResetIncomingConn02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemResetIncomingConn02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemResetIncomingConn02_Err
ModemResetIncomingConn02_OK:
; "OK" received
                MOVLW   _StatusLED_Ready
                MOVWF   StatusLED_State

                        MOVLW   _ModemCheckIfAvail01
                        GOTO    SetModemProcessState
ModemResetIncomingConn02_Err:
; change state
                        MOVLW   _ModemInitState
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemResetIncomingConn02_NA:
                        GOTO    NoModemResponse
ModemResetIncomingConn02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemDialoutToSEB_00:
; Read DIALOUT_RETRIES from EEPROM
                        MOVLW   HIGH    _EEi_DIALOUT_RETRIES
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_DIALOUT_RETRIES
                        MOVWF   iEE_AddressL
                        CALL    IntEE_Read
                        MOVWF   DialoutRetries
; change state
                        MOVLW   _ModemDialoutToSEB_01
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemDialoutToSEB_01:
; check DialoutRetries
                        MOVF    DialoutRetries,w
                        BZ      ModemDialoutToSEB_01_F
; Decrement dialout attempts
                        DECF    DialoutRetries,f
; clear LED
;                MOVLW   _StatusLED_Off
;                MOVWF   StatusLED_State

                        CALL    SendDialoutStringToModem
                        BZ      ModemDialoutToSEB_01_Err
; send 

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed

; update LED
                MOVLW   _StatusLED_Dialout
                MOVWF   StatusLED_State
; change state
                        MOVLW   _ModemWaitOutConnection01
;                        MOVLW   _ModemDialoutToSEB_02
                        GOTO    SetModemProcessState
ModemDialoutToSEB_01_Err:
                        MOVLW   _ModemError02A          ; $$$
                        GOTO    CriticalErrorHalt
;                        MOVLW   _ModemInitState
;                        CALL    SetModemProcessState
;                       BRA     ModemDialoutToSEB_01_Ret
ModemDialoutToSEB_01_F:
                        MOVLW   _ModemDialoutToSEB_Fin
                        CALL    SetModemProcessState
                        BRA     ModemDialoutToSEB_01_Ret
ModemDialoutToSEB_01_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemDialoutToSEB_02:
#if 0
                CALL    RX_TX1i
                CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemDialoutToSEB_02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif

ModemDialoutToSEB_02t:
#endif
                        RETURN

;--------------------------------------------------------------------
ModemDialoutToSEB_Fin:
; reset flag
                        BCF     ModemProcessFlags,_InitiateOutgoingCall
; change state
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutWaitBeforeRedial01:
                        CALL    ModemWaitBeforeRedialTimeout
                        CALL    ModemClearElapsedTime   ;

                CALL    ExpectRingInit
                BCF     ModemFlags,_RingDetected
                BCF     ModemFlags,_AnswerNeeded

                        MOVLW   _ModemOutWaitBeforeRedial02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutWaitBeforeRedial02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutWaitBeforeRedial02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutWaitBeforeRedial02s:
#endif

                        CALL    RX_TX2i

; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutWaitBeforeRedial02t             ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectRing
                        BZ      ModemOutWaitBeforeRedial02r     ; ring detected
ModemOutWaitBeforeRedial02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutWaitBeforeRedial02_Ret  ; continue to wait
; timeout
                        MOVLW   _ModemDialoutToSEB_01
                        CALL    SetModemProcessState
                        BRA     ModemOutWaitBeforeRedial02_Ret  ;_Ret
; RING detected
ModemOutWaitBeforeRedial02r:
                        GOTO    ModemWaitForIncomingCall01b     ; JUMP DIRECLTY
ModemOutWaitBeforeRedial02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemWaitOutConnection01:
                        CALL    ModemWaitOutConnectTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectNoCarrierInit
                        CALL    ExpectConnectInit
                        CALL    ExpectBusyInit
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; set LED
;               MOVLW   _StatusLED_Connected
;               MOVWF   StatusLED_State
; change state
                        MOVLW   _ModemWaitOutConnection02
                        CALL    SetModemProcessState
                        RETURN
;--------------------------------------------------------------------
ModemWaitOutConnection02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemWaitOutConnection02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemWaitOutConnection02s:
#endif
                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemWaitOutConnection02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectBusy
                        BZ      ModemWaitOutConnection02_BSY
                        CALL    ExpectConnect
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemWaitOutConnection02_OK
                        CALL    ExpectNoCarrier
                        BZ      ModemWaitOutConnection02_NC
ModemWaitOutConnection02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemWaitOutConnection02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemWaitOutConnection02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemWaitOutConnection02_Err
ModemWaitOutConnection02_OK:
; "CONNECT" received
                MOVLW   _StatusLED_Connected
                MOVWF   StatusLED_State

                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemExpectOK_FromSEB_01
                        GOTO    SetModemProcessState
ModemWaitOutConnection02_NC:
; "NO CARRIER" received
ModemWaitOutConnection02_BSY:
; "BUSY" received
                        MOVLW   _ModemOutWaitBeforeRedial01     ; _ModemDialoutToSEB_01
                        CALL    SetModemProcessState
                        BRA     ModemWaitOutConnection02_Ret
ModemWaitOutConnection02_Err:
; init variables
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
                        BRA     ModemWaitOutConnection02_BSY

ModemWaitOutConnection02_NA:
                        BRA     ModemWaitOutConnection02_BSY
;                        GOTO    NoModemResponse
ModemWaitOutConnection02_Ret:
                        RETURN

;--------------------------------------------------------------------
; invoked from CMD_ReaderProc (cmd_rdr.asm)
; Out: changes ModemProcessState from _ModemOutConnected02 to _ModemOutTransparentCOM1_01)
; Out: zero flag is set if success
SetTransparentCom1:
; check current ModemProcessState
                        MOVLW   _ModemOutConnected02
                        SUBWF   ModemProcessState,w
                        BTFSS   STATUS,Z
                        BRA     SetTransparentCom1_RetC  ; do nothing

                        MOVLW   _ModemOutTransparentCOM1_01
                        CALL    SetModemProcessState
                        BRA     SetTransparentCom1_RetOk
SetTransparentCom1_RetC:
                        MOVLW   _ModemInConnected02
                        SUBWF   ModemProcessState,w
                        BTFSS   STATUS,Z
                        BRA     SetTransparentCom1_RetN  ; do nothing

                        MOVLW   _ModemInTransparentCOM1_01
                        CALL    SetModemProcessState
                        BRA     SetTransparentCom1_RetOk
SetTransparentCom1_RetN:
                        BCF     STATUS,Z
                        RETLW   0xFF
SetTransparentCom1_RetOk:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; invoked from CMD_ReaderProc (cmd_rdr.asm)
; if HostMode==LOCAL then
; Out: changes LocalProcessState from _LocalMainState to _LocalTransparentCOM2_01)
; Out: zero flag is set if success


; if HostMode==REMOTE then

; Out: changes ModemProcessState from _ModemOutConnected02 to _ModemOutTransparentCOM2_01)
; Out: zero flag is set if success
SetTransparentCom2:
                        CALL    CheckHostMode
                        BZ      SetTransparentCom2_Local
; Remote (modem) mode

; check current ModemProcessState
                        MOVLW   _ModemOutConnected02
                        SUBWF   ModemProcessState,w
                        BTFSS   STATUS,Z
                        BRA     SetTransparentCom2_RetC  ; do nothing

                        MOVLW   _ModemOutTransparentCOM2_01
                        CALL    SetModemProcessState
                        BRA     SetTransparentCom2_RetOk
SetTransparentCom2_RetC:
                        MOVLW   _ModemInConnected02
                        SUBWF   ModemProcessState,w
                        BTFSS   STATUS,Z
                        BRA     SetTransparentCom2_RetN  ; do nothing

                        MOVLW   _ModemInTransparentCOM2_01
                        CALL    SetModemProcessState
                        BRA     SetTransparentCom2_RetOk
; LOCAL (SERIAL1) mode
SetTransparentCom2_Local:
; check current LocalProcessState
                        MOVLW   _LocalMainState
                        SUBWF   LocalProcessState,w
                        BTFSS   STATUS,Z
                        BRA     SetTransparentCom2_RetOk  ; do nothing
; change local process
                        MOVLW   _LocalTransparentCOM2_01
                        CALL    SetLocalProcessState

                        BRA     SetTransparentCom2_RetOk
SetTransparentCom2_RetN:
                        BCF     STATUS,Z
                        RETLW   0xFF
SetTransparentCom2_RetOk:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; COM1 Transparent mode
ModemOutTransparentCOM1_01:
                        CALL    ModemTransparentModeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectET_Init
                        CALL    ExpectNoCarrierInit
                        MOVLW   _ModemOutTransparentCOM1_02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutTransparentCOM1_02:
                CALL    RX_TX1

                CALL    RX_TX2i

; check data from SERIAL1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutTransparentCOM1_02b            ; empty queue
; we have data received
                        CALL    ModemClearElapsedTime
                        CALL    GetByteFromRX1_Queue
                        CALL    PutByteToMTX_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
#if 0
; for testing only
                                CALL    PutByteToTX2_Queue
#endif
ModemOutTransparentCOM1_02b:

; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutTransparentCOM1_02t            ; empty queue
; we have data from the modem - reset time
                        CALL    ModemClearElapsedTime
; send char from the modem to COM1
                        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX1_Queue
                        CALL    ExpectNoCarrier
                        BZ      ModemOutTransparentCOM1_02NC
                        CALL    ExpectET
                        BZ      ModemOutTransparentCOM1_02e       ; exit
                        BRA     ModemOutTransparentCOM1_02t
; exit from transparent mode
ModemOutTransparentCOM1_02e:
                        MOVLW   _ModemOutSendPrompt01
                        CALL    SetModemProcessState
                        BRA     ModemOutTransparentCOM1_02_Ret
ModemOutTransparentCOM1_02NC:
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        BRA     ModemOutTransparentCOM1_02_Ret
ModemOutTransparentCOM1_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutTransparentCOM1_02_Ret   ; continue to wait
; timeout
                        CALL    SendOutInactivityTimeoutMsg
                        BRA     ModemOutTransparentCOM1_02e
ModemOutTransparentCOM1_02_Ret:
                        RETURN

;--------------------------------------------------------------------
; COM2 Transparent mode
ModemOutTransparentCOM2_01:
                        CALL    ModemTransparentModeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectET_Init
                        CALL    ExpectNoCarrierInit
                        MOVLW   _ModemOutTransparentCOM2_02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutTransparentCOM2_02:
                CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutTransparentCOM2_02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutTransparentCOM2_02s:
#endif

                CALL    RX_TX2
; check data from SERIAL2
                        CALL    RX2_QueueStatusEmpty
                        BZ      ModemOutTransparentCOM2_02b            ; empty queue
; we have data received
                        CALL    ModemClearElapsedTime
                        CALL    GetByteFromRX2_Queue
                        CALL    PutByteToMTX_Queue
#if 0
; for testing only
                                CALL    PutByteToTX1_Queue
#endif
ModemOutTransparentCOM2_02b:

; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutTransparentCOM2_02t            ; empty queue
; we have data from the modem - reset time
                        CALL    ModemClearElapsedTime
; send char from the modem to COM2
                        CALL    GetByteFromMRX_Queue
                        CALL    PutByteToTX2_Queue
                        CALL    ExpectNoCarrier
                        BZ      ModemOutTransparentCOM2_02NC
                        CALL    ExpectET
                        BZ      ModemOutTransparentCOM2_02e       ; exit
                        BRA     ModemOutTransparentCOM2_02t
; exit from transparent mode
ModemOutTransparentCOM2_02e:
                        MOVLW   _ModemOutSendPrompt01
                        CALL    SetModemProcessState
                        BRA     ModemOutTransparentCOM2_02_Ret
ModemOutTransparentCOM2_02NC:
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        BRA     ModemOutTransparentCOM2_02_Ret
ModemOutTransparentCOM2_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutTransparentCOM2_02_Ret   ; continue to wait
; timeout
                        CALL    SendOutInactivityTimeoutMsg
                        BRA     ModemOutTransparentCOM2_02e
ModemOutTransparentCOM2_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemExpectOK_FromSEB_01:

                        CALL    ModemSetExpectOkFromSEB_Timeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_FromSEB_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemExpectOK_FromSEB_02
                        GOTO    SetModemProcessState

;--------------------------------------------------------------------
ModemExpectOK_FromSEB_02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemExpectOK_FromSEB_02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemExpectOK_FromSEB_02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemExpectOK_FromSEB_02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK_FromSEB
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemExpectOK_FromSEB_02_OK
ModemExpectOK_FromSEB_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemExpectOK_FromSEB_02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemExpectOK_FromSEB_02_Nothing
                        BTFSS   Flag,_Passed
                        BRA     ModemExpectOK_FromSEB_02_Err
ModemExpectOK_FromSEB_02_OK:
; "SEB_OK" received
; change state
                        MOVLW   _ModemOutSendSiteID_01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemExpectOK_FromSEB_02_Err:
; ME Response is not 'OK'
ModemExpectOK_FromSEB_02_Nothing:
; BYE and disconnect
                        MOVLW   _ModemOutSendBye01
                        GOTO    SetModemProcessState
;                        GOTO    NoModemResponse
ModemExpectOK_FromSEB_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemOutSendSiteID_01:
;                        CALL    ModemSetSendSiteID_Timeout
;                        CALL    ModemClearElapsedTime

                CALL    SetCMD_OutputDeviceToModem
                        CALL    SendOK_SiteID_ToModem
;                        MOVLW   _ModemOutSendSiteID_02
                        MOVLW   _ModemOutExpectPassRequest01
                        CALL    SetModemProcessState
                        RETURN
;--------------------------------------------------------------------
ModemOutSendSiteID_02:
#if 0
; NOT USED
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutSendSiteID_02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutSendSiteID_02s:
#endif
                        CALL    RX_TX2i

                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutSendSiteID_02t              ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemOutSendSiteID_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutSendSiteID_02_Ret   ; continue to wait
; timeout
; change to the next state
                        MOVLW   _ModemOutExpectPassRequest01
;                        MOVLW   _ModemOutConnected01
                        CALL    SetModemProcessState
;                        BRA     ModemOutSendSiteID_02_Ret
ModemOutSendSiteID_02_Ret:
#endif
                        RETURN

;--------------------------------------------------------------------
ModemOutExpectPassRequest01:
                        CALL    ModemExpectPassRequestTimeout
                        CALL    ModemClearElapsedTime
; change to the next state
                        CALL    ExpectPassStringInit
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed

                        MOVLW   _ModemOutExpectPassRequest02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutExpectPassRequest02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutExpectPassRequest02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutExpectPassRequest02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutExpectPassRequest02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectPassString
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemOutExpectPassRequest02_OK
ModemOutExpectPassRequest02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutExpectPassRequest02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemOutExpectPassRequest02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemOutExpectPassRequest02_Err
ModemOutExpectPassRequest02_OK:
; "PASS?<CR>" received
; change state
                        MOVLW   _ModemOutSendPassword01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemOutExpectPassRequest02_Err:
; ME Response is not 'OK'
ModemOutExpectPassRequest02_NA:
; BYE and disconnect
                        MOVLW   _ModemOutSendBye01
                        GOTO    SetModemProcessState
;                        GOTO    NoModemResponse
ModemOutExpectPassRequest02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemOutSendPassword01:
                        CALL    SendPasswordToSEB_ToModem
                        CALL    ModemSetRemoteResponseTimeout
                        CALL    ModemClearElapsedTime

        GOTO    ModemOutSendPassword02_Nxt
;                        MOVLW   _ModemOutSendPassword02
;                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutSendPassword02:
                CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutSendPassword02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutSendPassword02s:
#endif

                CALL    RX_TX2i
                CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutSendPassword02t               ; empty queue
; we have data received
;                       BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
                CALL    CMD_ReaderProc
#if MDM_TRACE_TO_SERIAL2
;                CALL    QT2_SendCharModemResp
#endif
ModemOutSendPassword02t:
                       CALL    ModemIncTimeTimeoutCheck
                       BNZ     ModemOutSendPassword02_Ret    ; continue to wait
; timeout
; check if we have received something
;                       BTFSS   ModemFlags,_ResponseReceived
;                       BRA     ModemOutSendPassword02_NA
; extrernal entry
ModemOutSendPassword02_Nxt:
                        MOVLW   _ModemOutSendPrompt01
                        GOTO    SetModemProcessState
;ModemOutSendPassword02_NA:
                        MOVLW   _ModemOutSendPrompt01
                        GOTO    SetModemProcessState
ModemOutSendPassword02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemOutSendPrompt01:
                        CALL    SendOutPromptToSEB_ToModem
                        CALL    ModemSetWaitDataTimeout
                        CALL    ModemClearElapsedTime
                GOTO    ModemOutSendPrompt02_Nxt

;                        MOVLW   _ModemOutSendPrompt02
;                        CALL    SetModemProcessState
;                        RETURN
;--------------------------------------------------------------------
ModemOutSendPrompt02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutSendPrompt02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutSendPrompt02s:
#endif

                        CALL    RX_TX2i

                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutSendPrompt02t               ; empty queue
; we have data received
;                       BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemOutSendPrompt02t:
                        CALL    MTX_QueueStatusEmpty
                        BZ      ModemOutSendPrompt02_Nxt               ; empty TX queue - all data sent

                       CALL    ModemIncTimeTimeoutCheck
                       BNZ     ModemOutSendPrompt02_Ret    ; continue to wait
; timeout
; check if we have received something
;                       BTFSS   ModemFlags,_ResponseReceived
;                       BRA     ModemOutSendPrompt02_NA
;ModemOutSendPrompt02_NA:
                        MOVLW   _ModemOutConnected01
                        GOTO    SetModemProcessState
; external entry
ModemOutSendPrompt02_Nxt:
                        MOVLW   _ModemOutConnected01
                        GOTO    SetModemProcessState
ModemOutSendPrompt02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemOutConnected01:
#if 0
; clear flag
                BCF     ModemProcessFlags,_InitiateOutgoingCall
#endif
; initialize
;                CALL    SetCMD_OutputDeviceToSerial2   ; works
                CALL    SetCMD_OutputDeviceToModem      ; needs ATE0 before use!!!
                CALL    CMD_ReaderInit

                        CALL    ExpectNoCarrierInit

                        CALL    ModemSetConnectionTimeout
                        CALL    ModemClearElapsedTime

                        MOVLW   _ModemOutConnected02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutConnected02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutConnected02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutConnected02s:
#endif

                        CALL    RX_TX2i

                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutConnected02t               ; empty queue
; we have data received
; reset time
                        CALL    ModemClearElapsedTime

;                       BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
;                CALL    QT2_SendCharModemResp
#endif
;                CALL    PutByteToMTX_Queue
                        CALL    ExpectNoCarrier
                        BZ      ModemOutConnected02_NC  ; NO CARRIER

                CALL    CMD_ReaderProc
                BZ      ModemOutConnected02n
ModemOutConnected02t:
                       CALL    ModemIncTimeTimeoutCheck
                       BNZ     ModemOutConnected02_Ret    ; continue to wait
; timeout
ModemOutConnected02x:
                        MOVLW   _ModemOutSendBye01
                        CALL    SetModemProcessState
                        BRA     ModemOutConnected02_Ret

                        BRA     ModemOutConnected02_Ret
; <CR> detected, new prompt
ModemOutConnected02n:
			BTFSC	CMD_Flags,_BYE_Flag
			BRA	ModemOutConnected02x

; special check if TRANSPARENT_COM1 or TRANSPARENT_COM2 commands
                        BTFSC   CMD_Flags,_CMD_Transparent
                        BRA     ModemOutConnected02n1
                        MOVLW   _ModemOutSendPrompt01
                        CALL    SetModemProcessState
                        BRA     ModemOutConnected02_Ret
; TRANSPARENT_COM1 and TRANSPARENT_COM2 commands modify ModemProcessState directly
ModemOutConnected02n1:
                        BRA     ModemOutConnected02_Ret
; check if we have received something
;                       BTFSS   ModemFlags,_ResponseReceived
;                       BRA     ModemOutConnected02_NA
ModemOutConnected02_NC:
                        MOVLW   _ModemInitState
                        CALL    SetModemProcessState
                        BRA     ModemOutConnected02_Ret
ModemOutConnected02_NA:
; $$$
ModemOutConnected02_Ret:
                        RETURN

;--------------------------------------------------------------------
; maintain leading guard time (before "+++") - init
ModemOutSendESC_01:
                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemOutSendESC_02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
; maintain leading guard time (before "+++") - main
ModemOutSendESC_02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutSendESC_02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutSendESC_02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutSendESC_02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemOutSendESC_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutSendESC_02_Ret   ; continue to wait
; timeout
; send command to modem
                        CALL    SendThreePlusesToModem

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemOutSendESC_03
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemOutSendESC_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemOutSendESC_03:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutSendESC_03s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutSendESC_03s:
#endif
                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutSendESC_03t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemOutSendESC_03_OK
ModemOutSendESC_03t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutSendESC_03_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemOutSendESC_03_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemOutSendESC_03_Err
ModemOutSendESC_03_OK:
; "OK" received
;                        CALL    ModemSetGuardTimeTimeout
;                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemResetOutgoingConnection01
                        GOTO    SetModemProcessState
ModemOutSendESC_03_Err:
; change state
                        MOVLW   _ModemInitState     ; $$$
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemOutSendESC_03_NA:
                        GOTO    NoModemResponse
ModemOutSendESC_03_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemOutSendBye01:
                        CALL    SendByeToModem

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime
                        MOVLW   _ModemOutSendBye02
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemOutSendBye02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemOutSendBye02s             ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemOutSendBye02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemOutSendBye02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemOutSendBye02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemOutSendBye02_Ret   ; continue to wait
; timeout
; change state
                        MOVLW   _ModemOutSendESC_01
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemOutSendBye02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemResetOutgoingConnection01:
; clear LED
                MOVLW   _StatusLED_Off
                MOVWF   StatusLED_State

; send "ATH" command
                MOVLW   D'06'
                        CALL    SendCommandToModem
                        BZ      ModemResetOutgoingConn01_Err

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemResetOutgoingConnection02
                        GOTO    SetModemProcessState
ModemResetOutgoingConn01_Err:
                        MOVLW   _ModemError02A          ; $$$
                        GOTO    CriticalErrorHalt
;                        MOVLW   _ModemInitState
;                        GOTO    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemResetOutgoingConnection02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemResetOutgoingConnection02s        ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemResetOutgoingConnection02s:
#endif
                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemResetOutgoingConn02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectOK
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      ModemResetOutgoingConn02_OK
ModemResetOutgoingConn02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemResetOutgoingConn02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemResetOutgoingConn02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemResetOutgoingConn02_Err
ModemResetOutgoingConn02_OK:
; "OK" received
                MOVLW   _StatusLED_Ready
                MOVWF   StatusLED_State

                        MOVLW   _ModemCheckIfAvail01
                        GOTO    SetModemProcessState
ModemResetOutgoingConn02_Err:
; change state
                        MOVLW   _ModemInitState
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state

ModemResetOutgoingConn02_NA:
                        GOTO    NoModemResponse
ModemResetOutgoingConn02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemInSendSiteID_01:
                        CALL    SendSiteID_ToModem
                        MOVLW   _ModemInExpectPassword01     ; _ModemInSendPrompt01
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInExpectPassword01:
                        CALL    SendPasswordPromptToModem

                        CALL    ModemSetGuardTimeTimeout
                        CALL    ModemClearElapsedTime
; change to the next state

                        MOVLW   _ModemInExpectPassword01A
                        CALL    SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
ModemInExpectPassword01A:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInExpectPassword01As        ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInExpectPassword01As:
#endif
; send/receive
                        CALL    RX_TX2i

                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInExpectPassword01At            ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemInExpectPassword01At:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInExpectPassword01A_Ret ; continue to wait
; timeout
                        CALL    ModemInSetRemoteResponseTimeout
                        CALL    ModemClearElapsedTime

                        CALL    ExpectPasswordInit
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
                        MOVLW   _ModemInExpectPassword02
                        CALL    SetModemProcessState
ModemInExpectPassword01A_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemInExpectPassword02:
                CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInExpectPassword02s        ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInExpectPassword02s:
#endif

                        CALL    RX_TX2i
; Wait for the command to complete
; send/receive
                        CALL    MRX_TX
                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInExpectPassword02t            ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
                        CALL    ExpectPassword
                        BZ      ModemInExpectPassword02_OK

ModemInExpectPassword02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInExpectPassword02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemInExpectPassword02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemInExpectPassword02_Err
ModemInExpectPassword02_OK:
; "password<CR>" received
; verify password
#if 0
        CALL    T_DisplayCRLF
                        MOVLW   HIGH    PasswordBuffer
                        MOVWF   FSR0H
                        MOVLW   LOW     PasswordBuffer
                        MOVWF   FSR0L
DisplayPasswordLoop1:
                        MOVF    POSTINC0,w
                        BZ      DisplayPasswordRet1
                        CALL    T_SendChar
                        BRA     DisplayPasswordLoop1
DisplayPasswordRet1:
        CALL    T_DisplayCRLF
#endif
;                CALL    DisableInterrupts
;                CALL    RAM_Dump
;        HALT
                        CALL    VerifyPasswordFromSEB
                        MOVLW   _ModemInSendBye01       ; failure
                        BTFSC   STATUS,Z
                        MOVLW   _ModemInSendPrompt01    ; success
;               CALL    S1_DisplayHexValue
                        GOTO    SetModemProcessState
;                       GOTO    ModemPauseStateInit     ; pause (idle loops), then specified state
ModemInExpectPassword02_Err:
; ME Response is not 'OK'
ModemInExpectPassword02_NA:
; BYE and disconnect
                        MOVLW   _ModemInSendBye01
                        GOTO    SetModemProcessState
;                        GOTO    NoModemResponse
ModemInExpectPassword02_Ret:
                        RETURN

;--------------------------------------------------------------------
ModemInSendSiteID_02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemInSendSiteID_02s        ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemInSendSiteID_02s:
#endif

                        CALL    RX_TX2i
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemInSendSiteID_02t              ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemInSendSiteID_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemInSendSiteID_02_Ret   ; continue to wait
; timeout
; change to the next state
                        MOVLW   _ModemInSendPrompt01   ; _ModemInConnected01
                        CALL    SetModemProcessState
; do not log process change
ModemInSendSiteID_02_Ret:
                        RETURN

;--------------------------------------------------------------------
; in: W: ModemState to go after "pause" (idle loops)
ModemPauseStateInit:
                        MOVFF   WREG,ModemPauseStateToKeep
                        MOVLW   _ModemPauseState01
                        CALL    SetModemProcessState
; do not log process change
;                       MOVFF   ModemProcessState,ModemProcessStatePrev
                        RETURN
;--------------------------------------------------------------------
ModemPauseState01:
                        CALL    SetModemIntercommandTimeout
                        CALL    ModemClearElapsedTime

                        MOVLW   _ModemPauseState02
                        CALL    SetModemProcessState
; do not log process change
;                       MOVFF   ModemProcessState,ModemProcessStatePrev
                        RETURN
;--------------------------------------------------------------------
ModemPauseState02:
                        CALL    RX_TX1
#if 1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ModemPauseState02s        ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        CALL    ExpectTilda
                        BTFSC   STATUS,Z
                        BSF     ModemFlags,_EnterConfigMode
ModemPauseState02s:
#endif
                        CALL    RX_TX2
                        CALL    MRX_TX

                        CALL    MRX_QueueStatusEmpty
                        BZ      ModemPauseState02t              ; empty queue
; we have data received
                        CALL    GetByteFromMRX_Queue
#if MDM_TRACE_TO_SERIAL2
                CALL    QT2_SendCharModemResp
#endif
ModemPauseState02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     ModemPauseState02_Ret   ; continue to wait
; timeout
; change to the next state
                        MOVFF   ModemPauseStateToKeep,WREG
                        CALL    SetModemProcessState
; do not log process change
;                       MOVFF   ModemProcessState,ModemProcessStatePrev
ModemPauseState02_Ret:
                        RETURN

;--------------------------------------------------------------------
ExpectPassStringInit:
                        CLRF    ExpectPassStringStatus
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if "PASS?<CR>" detected
ExpectPassString:
                        MOVWF   ExpectPassStringTemp
; verify Status
                        MOVLW   _PassStringDataLength
                        SUBWF   ExpectPassStringStatus,w
                        BC      ExpectPassStringOk    ; ExpectPassStringStatus>=_PassStringDataLength

                        RCALL   GetPassStringChar
                        SUBWF   ExpectPassStringTemp,w
                        BNZ     ExpectPassStringNoneC
; 
ExpectPassString01:
                        INCF    ExpectPassStringStatus,f
; check if we have verified all buffer
                        MOVLW   _PassStringDataLength
                        SUBWF   ExpectPassStringStatus,w
                        BC      ExpectPassStringOk

                        BRA     ExpectPassStringNone
ExpectPassStringOk:
; ring detected
                        MOVF    ExpectPassStringTemp,w
                        BSF     STATUS,Z
                        RETURN
ExpectPassStringNoneC:
                        CLRF    ExpectPassStringStatus
; try to verify as the first char
                        RCALL   GetPassStringChar
                        SUBWF   ExpectPassStringTemp,w
                        BC      ExpectPassString01
                        CLRF    ExpectPassStringStatus
ExpectPassStringNone:
                        MOVF    ExpectPassStringTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectPassStringStatus - current offset
; out: W: expected char
GetPassStringChar:
                        MOVF    ExpectPassStringStatus,w
                        SUBLW   _PassStringDataLength-1
                        BNC     GetPassStringCharError
                        MOVLW   HIGH    GetPassStringCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetPassStringCharTable
                        ADDWF   ExpectPassStringStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetPassStringCharError:
                        RETLW   0xFF
GetPassStringCharTable:
                        DB      'P','A'
                        DB      'S','S'
                        DB      '?',CR
;--------------------------------------------------------------------
_PassStringDataLength         EQU     D'6'

;--------------------------------------------------------------------
ExpectRingInit:
                        CLRF    ExpectRingStatus
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if '<CR><LF>RING<CR><LF>' detected
ExpectRing:
                        MOVWF   ExpectRingTemp
; verify Status
                        MOVLW   _RingDataLength
                        SUBWF   ExpectRingStatus,w
                        BC      ExpectRingOk    ; ExpectRingStatus>=_RingDataLength

                        RCALL   GetRingChar
                        SUBWF   ExpectRingTemp,w
                        BNZ     ExpectRingNoneC
; 
ExpectRing01:
                        INCF    ExpectRingStatus,f
; check if we have verified all buffer
                        MOVLW   _RingDataLength
                        SUBWF   ExpectRingStatus,w
                        BC      ExpectRingOk

                        BRA     ExpectRingNone
ExpectRingOk:
; ring detected
                        MOVF    ExpectRingTemp,w
                        BSF     STATUS,Z
                        RETURN
ExpectRingNoneC:
                        CLRF    ExpectRingStatus
; try to verify as the first char
                        RCALL   GetRingChar
                        SUBWF   ExpectRingTemp,w
                        BC      ExpectRing01
                        CLRF    ExpectRingStatus
ExpectRingNone:
                        MOVF    ExpectRingTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectRingStatus - current offset
; out: W: expected char
GetRingChar:
                        MOVF    ExpectRingStatus,w
                        SUBLW   _RingDataLength-1
                        BNC     GetRingCharError
                        MOVLW   HIGH    GetRingCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetRingCharTable
                        ADDWF   ExpectRingStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetRingCharError:
                        RETLW   0xFF
GetRingCharTable:
                        DB      CR,LF
                        DB      'R','I'
                        DB      'N','G'
                        DB      CR,LF
;--------------------------------------------------------------------
_RingDataLength         EQU     D'8'

;--------------------------------------------------------------------
ExpectBusyInit:
                        CLRF    ExpectBusyStatus
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if '<CR><LF>BUSY<CR><LF>' detected
ExpectBusy:
                        MOVWF   ExpectBusyTemp
; verify Status
                        MOVLW   _BusyDataLength
                        SUBWF   ExpectBusyStatus,w
                        BC      ExpectBusyOk    ; ExpectBusyStatus>=_BusyDataLength

                        RCALL   GetBusyChar
                        SUBWF   ExpectBusyTemp,w
                        BNZ     ExpectBusyNoneC
; 
ExpectBusy01:
                        INCF    ExpectBusyStatus,f
; check if we have verified all buffer
                        MOVLW   _BusyDataLength
                        SUBWF   ExpectBusyStatus,w
                        BC      ExpectBusyOk

                        BRA     ExpectBusyNone
ExpectBusyOk:
; ring detected
                        MOVF    ExpectBusyTemp,w
                        BSF     STATUS,Z
                        RETURN
ExpectBusyNoneC:
                        CLRF    ExpectBusyStatus
; try to verify as the first char
                        RCALL   GetBusyChar
                        SUBWF   ExpectBusyTemp,w
                        BC      ExpectBusy01
                        CLRF    ExpectBusyStatus
ExpectBusyNone:
                        MOVF    ExpectBusyTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectBusyStatus - current offset
; out: W: expected char
GetBusyChar:
                        MOVF    ExpectBusyStatus,w
                        SUBLW   _BusyDataLength-1
                        BNC     GetBusyCharError
                        MOVLW   HIGH    GetBusyCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetBusyCharTable
                        ADDWF   ExpectBusyStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetBusyCharError:
                        RETLW   0xFF
GetBusyCharTable:
                        DB      CR,LF
                        DB      'B','U'
                        DB      'S','Y'
                        DB      CR,LF
;--------------------------------------------------------------------
_BusyDataLength         EQU     D'8'

;--------------------------------------------------------------------
ExpectNoDialtoneInit:
                        CLRF    ExpectNoDialtoneStatus
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if '<CR><LF>NO DIALTONE<CR><LF>' detected
ExpectNoDialtone:
                        MOVWF   ExpectNoDialtoneTemp
; verify Status
                        MOVLW   _NoDialtoneDataLength
                        SUBWF   ExpectNoDialtoneStatus,w
                        BC      ExpectNoDialtoneOk    ; ExpectNoDialtoneStatus>=_NoDialtoneDataLength

                        RCALL   GetNoDialtoneChar
                        SUBWF   ExpectNoDialtoneTemp,w
                        BNZ     ExpectNoDialtoneNoneC
; 
ExpectNoDialtone01:
                        INCF    ExpectNoDialtoneStatus,f
; check if we have verified all buffer
                        MOVLW   _NoDialtoneDataLength
                        SUBWF   ExpectNoDialtoneStatus,w
                        BC      ExpectNoDialtoneOk

                        BRA     ExpectNoDialtoneNone
ExpectNoDialtoneOk:
; ring detected
                        MOVF    ExpectNoDialtoneTemp,w
                        BSF     STATUS,Z
                        RETURN
ExpectNoDialtoneNoneC:
                        CLRF    ExpectNoDialtoneStatus
; try to verify as the first char
                        RCALL   GetNoDialtoneChar
                        SUBWF   ExpectNoDialtoneTemp,w
                        BC      ExpectNoDialtone01
                        CLRF    ExpectNoDialtoneStatus
ExpectNoDialtoneNone:
                        MOVF    ExpectNoDialtoneTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectNoDialtoneStatus - current offset
; out: W: expected char
GetNoDialtoneChar:
                        MOVF    ExpectNoDialtoneStatus,w
                        SUBLW   _NoDialtoneDataLength-1
                        BNC     GetNoDialtoneCharError
                        MOVLW   HIGH    GetNoDialtoneCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetNoDialtoneCharTable
                        ADDWF   ExpectNoDialtoneStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetNoDialtoneCharError:
                        RETLW   0xFF
GetNoDialtoneCharTable:
                        DB      CR,LF
                        DB      'N','O'
                        DB      ' ','D'
                        DB      'I','A'
                        DB      'L','T'
                        DB      'O','N'
                        DB      'E',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
_NoDialtoneDataLength   EQU     D'15'

;--------------------------------------------------------------------
ExpectNoCarrierInit:
                        CLRF    ExpectNoCarrierStatus
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if "<CR><LF>NO CARRIER<CR>" detected
ExpectNoCarrier:
                        MOVWF   ExpectNoCarrierTemp
; verify Status
                        MOVLW   _NoCarrierDataLength
                        SUBWF   ExpectNoCarrierStatus,w
                        BC      ExpectNoCarrierOk    ; ExpectNoCarrierStatus>=_NoCarrierDataLength

                        RCALL   GetNoCarrierChar
                        SUBWF   ExpectNoCarrierTemp,w
                        BNZ     ExpectNoCarrierNoneC
; 
ExpectNoCarrier01:
                        INCF    ExpectNoCarrierStatus,f
; check if we have verified all buffer
                        MOVLW   _NoCarrierDataLength
                        SUBWF   ExpectNoCarrierStatus,w
                        BC      ExpectNoCarrierOk

                        BRA     ExpectNoCarrierNone
ExpectNoCarrierOk:
; string detected
                        MOVF    ExpectNoCarrierTemp,w
                        BSF     STATUS,Z
                        RETURN
ExpectNoCarrierNoneC:
                        CLRF    ExpectNoCarrierStatus
; try to verify as the first char
                        RCALL   GetNoCarrierChar
                        SUBWF   ExpectNoCarrierTemp,w
                        BC      ExpectNoCarrier01
                        CLRF    ExpectNoCarrierStatus
ExpectNoCarrierNone:
                        MOVF    ExpectNoCarrierTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectNoCarrierStatus - current offset
; out: W: expected char
GetNoCarrierChar:
                        MOVF    ExpectNoCarrierStatus,w
                        SUBLW   _NoCarrierDataLength-1
                        BNC     GetNoCarrierCharError
                        MOVLW   HIGH    GetNoCarrierCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetNoCarrierCharTable
                        ADDWF   ExpectNoCarrierStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetNoCarrierCharError:
                        RETLW   0xFF
GetNoCarrierCharTable:
                        DB      LF,'N'
                        DB      'O',' '
                        DB      'C','A'
                        DB      'R','R'
                        DB      'I','E'
                        DB      'R',CR
                        DB      0x00,0x00
_NoCarrierDataLength    EQU     D'12'

;--------------------------------------------------------------------
SendDialoutStringToModem:
                        MOVLW   HIGH    _EEi_DIALOUT_STRING
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_DIALOUT_STRING
                        MOVWF   iEE_AddressL
SendDialoutStringToModem01:
                        CALL    IntEE_ReadInc
                        MOVF    WREG,w
                        BZ      SendDialoutStringToModemFin
                        CALL    PutByteToMTX_Queue
#if MDM_TRACE_TO_SERIAL2
;                CALL    QT2_SendCharModemResp
#endif
                        BZ      SendDialoutStringToModemErr
                        BRA     SendDialoutStringToModem01      ; loop
SendDialoutStringToModemFin:
; send finishing <CR>
                        MOVLW   CR
                        CALL    PutByteToMTX_Queue
                        BZ      SendDialoutStringToModemErr
                        BRA     SendDialoutStringToModemRet
SendDialoutStringToModemErr:
                        BRA     SendDialoutStringToModemRet
SendDialoutStringToModemRet:
                        RETURN

;--------------------------------------------------------------------
ExpectET_Init:
                        CLRF    ExpectET_Status
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if 'EXIT_TRANSPARENT<CR>' detected
ExpectET:
                        MOVWF   ExpectET_Temp
; verify Status
                        MOVLW   _ET_DataLength
                        SUBWF   ExpectET_Status,w
                        BC      ExpectET_Ok    ; ExpectET_Status>=_ET_DataLength

                        RCALL   GetET_Char
                        SUBWF   ExpectET_Temp,w
                        BNZ     ExpectET_NoneC
; 
ExpectET_01:
                        INCF    ExpectET_Status,f
; check if we have verified all buffer
                        MOVLW   _ET_DataLength
                        SUBWF   ExpectET_Status,w
                        BC      ExpectET_Ok

                        BRA     ExpectET_None
ExpectET_Ok:
; ring detected
                        MOVF    ExpectET_Temp,w
                        BSF     STATUS,Z
                        RETURN
ExpectET_NoneC:
                        CLRF    ExpectET_Status
; try to verify as the first char
                        RCALL   GetET_Char
                        SUBWF   ExpectET_Temp,w
                        BC      ExpectET_01
                        CLRF    ExpectET_Status
ExpectET_None:
                        MOVF    ExpectET_Temp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectET_Status - current offset
; out: W: expected char
GetET_Char:
                        MOVF    ExpectET_Status,w
                        SUBLW   _ET_DataLength-1
                        BNC     GetET_CharError
                        MOVLW   HIGH    GetET_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetET_CharTable
                        ADDWF   ExpectET_Status,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetET_CharError:
                        RETLW   0xFF
GetET_CharTable:
                        DB      'E','X'
                        DB      'I','T'
                        DB      '_','T'
                        DB      'R','A'
                        DB      'N','S'
                        DB      'P','A'
                        DB      'R','E'
                        DB      'N','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
_ET_DataLength          EQU     D'17'

;--------------------------------------------------------------------
SendPasswordToSEB_ToModem:
                        MOVLW   HIGH    _EEi_PASSWORD_TO_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_TO_SEB
                        MOVWF   iEE_AddressL
SendPasswordToSEB_ToModem01:
                        CALL    IntEE_ReadInc
                        MOVF    WREG,w
                        BZ      SendPasswordToSEB_ToModemFin
                        CALL    PutByteToMTX_Queue
#if MDM_TRACE_TO_SERIAL2
;                CALL    QT2_SendCharModemResp
#endif
                        BZ      SendPasswordToSEB_ToModemErr
                        BRA     SendPasswordToSEB_ToModem01      ; loop
SendPasswordToSEB_ToModemFin:
; send finishing <CR>
                        MOVLW   CR
                        CALL    PutByteToMTX_Queue
                        BZ      SendPasswordToSEB_ToModemErr
                        BRA     SendPasswordToSEB_ToModemRet
SendPasswordToSEB_ToModemErr:
                        BRA     SendPasswordToSEB_ToModemRet
SendPasswordToSEB_ToModemRet:
                        RETURN

;--------------------------------------------------------------------
SendOutPromptToSEB_ToModem:
                        MOVLW   HIGH    OutPromptToSEB_Message
                        MOVWF   TBLPTRH
                        MOVLW   LOW     OutPromptToSEB_Message
                        MOVWF   TBLPTRL

                        CALL    M_DisplayMessage
                        RETURN

;--------------------------------------------------------------------
SendInPromptToSEB_ToModem:
                        MOVLW   HIGH    InPromptToSEB_Message
                        MOVWF   TBLPTRH
                        MOVLW   LOW     InPromptToSEB_Message
                        MOVWF   TBLPTRL

                        CALL    M_DisplayMessage
                        RETURN
;--------------------------------------------------------------------
SendOutInactivityTimeoutMsg:
                        MOVLW   HIGH    OutInactivityTimeoutMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     OutInactivityTimeoutMessage
                        MOVWF   TBLPTRL
                        GOTO    M_DisplayMessage

;--------------------------------------------------------------------
SendByeToModem:
                        MOVLW   HIGH    ByeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ByeMessage
                        MOVWF   TBLPTRL
                        GOTO    M_DisplayMessage

;--------------------------------------------------------------------
SendThreePlusesToModem:
; send "+++"
                        MOVLW   '+'
                        RCALL   PutByteToMTX_Queue
                        MOVLW   '+'
                        RCALL   PutByteToMTX_Queue
                        MOVLW   '+'
                        RCALL   PutByteToMTX_Queue
                        RETURN
;--------------------------------------------------------------------
SendPasswordPromptToModem:
                        MOVLW   HIGH    PasswordPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordPromptMessage
                        MOVWF   TBLPTRL
                        GOTO    M_DisplayMessage

;--------------------------------------------------------------------
SendOK_SiteID_ToModem:
; send "OK ", then SITE_ID<CR><LF>
                        MOVLW   'O'
                        RCALL   PutByteToMTX_Queue
                        MOVLW   'K'
                        RCALL   PutByteToMTX_Queue
                        MOVLW   ' '
                        RCALL   PutByteToMTX_Queue
                        BRA     SendSiteID_ToModem1
SendSiteID_ToModem:
; send starting <CR><LF>
                        MOVLW   CR
                        CALL    PutByteToMTX_Queue
                        MOVLW   LF
                        CALL    PutByteToMTX_Queue
SendSiteID_ToModem1:
                        MOVLW   HIGH    _EEi_SITE_ID
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SITE_ID
                        MOVWF   iEE_AddressL
SendSiteID_ToModem01:
                        CALL    IntEE_ReadInc
                        MOVF    WREG,w
                        BZ      SendSiteID_ToModemFin
                        CALL    PutByteToMTX_Queue
#if MDM_TRACE_TO_SERIAL2
;                CALL    QT2_SendCharModemResp
#endif
                        BZ      SendSiteID_ToModemErr
                        BRA     SendSiteID_ToModem01      ; loop
SendSiteID_ToModemFin:
; send finishing <CR><LF>
                        MOVLW   CR
                        CALL    PutByteToMTX_Queue
                        BZ      SendSiteID_ToModemErr
                        MOVLW   LF
                        CALL    PutByteToMTX_Queue
                        BZ      SendSiteID_ToModemErr
                        BRA     SendSiteID_ToModemRet
SendSiteID_ToModemErr:
                        BRA     SendSiteID_ToModemRet
SendSiteID_ToModemRet:
                        RETURN

;--------------------------------------------------------------------
; puts (adds) command to MTX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
SendCommandToModem:
                        MOVWF   CommandNumber
; check command number range
                        MOVLW   _MaxCommandNumber
                        SUBWF   CommandNumber,w
                        BC      SendCommandToModemErr   ; CommandNumber>=

                        MOVLW   HIGH    ModemCMD_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ModemCMD_Table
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
SendCommandToModemNxt:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        BZ      SendCommandToModemEnd
; process current char
                        RCALL   PutByteToMTX_Queue
                        BZ      SendCommandToModemErr

                        BRA     SendCommandToModemNxt
SendCommandToModemEnd:
; Result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
SendCommandToModemRetErr:
                        BSF     STATUS,Z
                        RETLW   0x00
SendCommandToModemErr:
                        MOVLW   _SendMdmError01
                        CALL    CriticalErrorHalt
                        BRA     SendCommandToModemRetErr

;--------------------------------------------------------------------
ExpectConnectInit:
                        MOVLW   _EC_ExpectConnectString
                        MOVWF   EC_State
                        CLRF    EC_CharOffset
                        RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; mod: StringBuffer
; out: zero flag is set ik OK
ExpectConnect:
; keep char
                        MOVWF   EC_TempChar
                        RCALL   ExpectConnectBr
; verify result
                        MOVLW   _EC_Finished
                        SUBWF   EC_State,w
                        BZ      ExpectConnect01
ExpectConnectNA:
; restore char
                        MOVF    EC_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ExpectConnect01:
; verify Connection speed (if needed)
                        BRA     ExpectConnectOk
;;                      BRA     ExpectConnectNA
ExpectConnectOk:
                        MOVF    EC_TempChar,w
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
ExpectConnectBr:
                        MOVLW   _NumberOfEC_ProcessStates
                        SUBWF   EC_State,w                      ; W:=State-nn
;                       BTFSC   STATUS,C
                        BC      EC_BranchError          ; C=0 if (-)
                        MOVF    EC_State,w
#if _NEXT_CMD_REL==2
                        ADDWF   EC_State,w
#else
        ERROR
#endif
                        MOVWF   EC_Offset

                        MOVLW   LOW EC_Branch_Table     ;
                        ADDWF   EC_Offset,f             ;
                        MOVLW   HIGH EC_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    EC_Offset,w             
                        MOVWF   PCL                     ; load computed offset in PCL
EC_Branch_Table:
_EC_ExpectConnectString EQU     ($-EC_Branch_Table)/_NEXT_CMD_REL
                        BRA     EC_ExpectConnectString
_EC_ExpectConnectSpeed  EQU     ($-EC_Branch_Table)/_NEXT_CMD_REL
                        BRA     EC_ExpectConnectSpeed
_EC_ExpectProtocolString        EQU     ($-EC_Branch_Table)/_NEXT_CMD_REL
                        BRA     EC_ExpectProtocolString
_EC_ExpectProtocolValue EQU     ($-EC_Branch_Table)/_NEXT_CMD_REL
                        BRA     EC_ExpectProtocolValue
_EC_FinishedErr         EQU     ($-EC_Branch_Table)/_NEXT_CMD_REL
                        BRA     EC_FinishedErr
_EC_Finished            EQU     ($-EC_Branch_Table)/_NEXT_CMD_REL
                        BRA     EC_Finished
EC_BranchTableEnd       EQU     $
_NumberOfEC_ProcessStates       EQU     (EC_BranchTableEnd-EC_Branch_Table)/_NEXT_CMD_REL
EC_BranchError:         
; System error
                        MOVLW   _EC_BranchError ; error code
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
EC_ExpectConnectString:
; verify current char
                        RCALL   GetCONNECT_Char
                        IORLW   0x00
                        BZ      EC_ExpectConnectStringFinOk     ; finished OK
; compare current
                        SUBWF   EC_TempChar,w
                        BNZ     EC_ExpectConnectStringFinErr
; current char verified OK, prepare to verify next one
EC_ExpectConnectStringFinOk0:
                        INCF    EC_CharOffset,f
                        BRA     EC_ExpectConnectStringRet
EC_ExpectConnectStringFinErr:
; try to verify as the first
                        CLRF    EC_CharOffset
                        RCALL   GetCONNECT_Char
                        SUBWF   EC_TempChar,w
                        BZ      EC_ExpectConnectStringFinOk0
                        BRA     EC_ExpectConnectStringRet
EC_ExpectConnectStringFinOk:
; clear StringBuffer
                        LFSR    FSR2,StringBuffer
                        CLRF    INDF2
                        CLRF    EC_CharOffset
; change state
                        MOVLW   _EC_ExpectConnectSpeed
                        MOVWF   EC_State
                        BRA     EC_ExpectConnectSpeed
EC_ExpectConnectStringRet:
                        RETURN
;--------------------------------------------------------------------
; in: EC_CharOffset
; out: W: expected char (depending on EC_CharOffset)
; <CR><LF>CONNECT' '
GetCONNECT_Char:
                        MOVF    EC_CharOffset,w
                        SUBLW   _GetEC1_DataLength      ; 
                        BNC     GetEC1_CharError
                        MOVLW   HIGH    ModemGetEC1_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ModemGetEC1_CharTable
                        ADDWF   EC_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetEC1_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ModemGetEC1_CharTable:
;                        DB      CR,LF
                        DB      'C','O'
                        DB      'N','N'
                        DB      'E','C'
                        DB      'T',' '
                        DB      0x00,0x00
_GetEC1_DataLength      EQU     D'8'

;--------------------------------------------------------------------
EC_ExpectConnectSpeed:
                        MOVF    EC_TempChar,w
                        SUBLW   CR
                        BZ      EC_ExpectConnectSpeedFin
; write current char to StringBuffer
                        INCF    EC_CharOffset,w
                        SUBLW   _StringBufferLength
                        BZ      EC_ExpectConnectSpeedErr
                        INCF    EC_CharOffset,f
                        MOVF    EC_TempChar,w
                        MOVWF   POSTINC2
                        CLRF    INDF2
; continue to parse next char
                        BRA     EC_ExpectConnectSpeedRet
; parsing of current parameter finished
EC_ExpectConnectSpeedFin:
                        CLRF    EC_CharOffset
                        MOVLW   _EC_ExpectProtocolString
                        MOVWF   EC_State
                        BRA     EC_ExpectConnectSpeedRet
EC_ExpectConnectSpeedErr:
                        MOVLW   _EC_FinishedErr
                        MOVWF   EC_State
                        BRA     EC_ExpectConnectSpeedRet
EC_ExpectConnectSpeedRet:
                        RETURN

;--------------------------------------------------------------------
EC_ExpectProtocolString:
; verify current char
                        RCALL   GetPROTOCOL_Char
                        IORLW   0x00
                        BZ      EC_ExpectProtocolStringFinOk    ; finished OK
; compare current
                        SUBWF   EC_TempChar,w
                        BNZ     EC_ExpectProtocolStringFinErr
; current char verified OK, prepare to verify next one
EC_ExpectProtocolStringFinOk0:
                        INCF    EC_CharOffset,f
                        BRA     EC_ExpectProtocolStringRet
EC_ExpectProtocolStringFinErr:
; try to verify as the first
                        CLRF    EC_CharOffset
                        RCALL   GetPROTOCOL_Char
                        SUBWF   EC_TempChar,w
                        BZ      EC_ExpectProtocolStringFinOk0
                        BRA     EC_ExpectProtocolStringRet
EC_ExpectProtocolStringFinOk:
; clear StringBuffer
                        LFSR    FSR2,StringBuffer
                        CLRF    INDF2
                        CLRF    EC_CharOffset
; change state
                        MOVLW   _EC_ExpectProtocolValue
                        MOVWF   EC_State
                        BRA     EC_ExpectProtocolValue
EC_ExpectProtocolStringRet:
                        RETURN

;--------------------------------------------------------------------
EC_ExpectProtocolValue:
                        MOVF    EC_TempChar,w
                        SUBLW   CR
                        BZ      EC_ExpectProtocolValueFin
; write current char to StringBuffer
                        INCF    EC_CharOffset,w
                        SUBLW   _StringBufferLength
                        BZ      EC_ExpectProtocolValueErr
                        INCF    EC_CharOffset,f
                        MOVF    EC_TempChar,w
                        MOVWF   POSTINC2
                        CLRF    INDF2
; continue to parse next char
                        BRA     EC_ExpectProtocolValueRet
; parsing of current parameter finished
EC_ExpectProtocolValueFin:
                        CLRF    EC_CharOffset
                        MOVLW   _EC_Finished
                        MOVWF   EC_State
                        BRA     EC_ExpectProtocolValueRet
EC_ExpectProtocolValueErr:
                        MOVLW   _EC_FinishedErr
                        MOVWF   EC_State
                        BRA     EC_ExpectProtocolValueRet
EC_ExpectProtocolValueRet:
                        RETURN

;--------------------------------------------------------------------
; in: EC_CharOffset
; out: W: expected char (depending on EC_CharOffset)
; <CR><LF>PROTOCOL:
GetPROTOCOL_Char:
                        MOVF    EC_CharOffset,w
                        SUBLW   _GetEC2_DataLength      ; 
                        BNC     GetEC2_CharError
                        MOVLW   HIGH    ModemGetEC2_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ModemGetEC2_CharTable
                        ADDWF   EC_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetEC2_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ModemGetEC2_CharTable:
                        DB      CR,LF
                        DB      'P','R'
                        DB      'O','T'
                        DB      'O','C'
                        DB      'O','L'
                        DB      ':',0x00
_GetEC2_DataLength      EQU     D'11'

;--------------------------------------------------------------------
EC_Finished:
                        RETURN
;--------------------------------------------------------------------
EC_FinishedErr:
                        RETURN

;--------------------------------------------------------------------
ModemCMD_Table:
_ModemCmd000            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd000
_ModemCmd001            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd001
_ModemCmd002            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd002
_ModemCmd003            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd003
_ModemCmd004            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd004
_ModemCmd005            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd005
_ModemCmd006            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd006
_ModemCmd007            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd007
_ModemCmd008            EQU     ($-ModemCMD_Table)/_NEXT_CMD_REL
                        DW      ModemCmd008
ModemCMD_TableEnd:
_MaxCommandNumber       EQU     ($-ModemCMD_Table)/2    ; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
; AT command (the same as cmd #001)
ModemCmd000:
                        DB      'A','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
; AT command
ModemCmd001:
                        DB      'A','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Activate command echo
ModemCmd002:
                        DB      'A','T'
                        DB      'E','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Display acknowledgements
; ATQ0
ModemCmd003:
                        DB      'A','T'
                        DB      'Q','0'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Output acknowledgements as text
; ATV1
ModemCmd004:
                        DB      'A','T'
                        DB      'V','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Answer incoming call
; ATA
ModemCmd005:
                        DB      'A','T'
                        DB      'A',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Hang-up
; ATH
ModemCmd006:
                        DB      'A','T'
                        DB      'H',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Dial command
; ATD
ModemCmd007:
                        DB      'A','T'
                        DB      'D',0x00
;--------------------------------------------------------------------
; Disable local echo command
; ATE0
ModemCmd008:
                        DB      'A','T'
                        DB      'E','0'
                        DB      CR,0x00

;--------------------------------------------------------------------
; sends/receives data
; should be called often enough
; out: zero flag is set if RX/TX buffer overflow (or error condition)
MRX_TX:
#if 1
; send using no interrupts
; check if we have something to send
                        CALL    MTX_QueueStatusEmpty
                        BZ      MRX_TX_NothingToSend    ; empty queue
; send current byte from TX_Queue if we can
                        CALL    CheckModemTX
                        BNZ     MRX_TX_01       ; previous data in modem is not sent
; data sent
                        CALL    GetByteFromMTX_Queue
                        BNZ     MRX_TX_00
; should never happen
                MOVLW   _MRX_TX_ShouldNeverHappenError
                GOTO    CriticalErrorHalt               ; 
                        BRA     MRX_TX_Error
MRX_TX_00:
                        CALL    WriteModemData
;;              BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
;;              CALL    QT_SendChar
                        BRA     MRX_TX_01
;MRX_TX_Err01:
;                       BRA     MRX_TX_Error
;                       BRA     MRX_TX_01
MRX_TX_01:
MRX_TX_NothingToSend:
#endif

#if 1   ; !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                        CALL    CheckModemRX
                        BZ      MRX_DataNotReceived             ; no data from the modem
; we have data from the modem
; check for possible data loss (insufficient software design)
;               BTFSS   Flag,_ModemRX_Performance
;               BRA     RX_TX_01ss
;               MOVLW   _ModemRX_PossibleDataLoss
;               CALL    CriticalError
;MRX_TX_01ss:
;               BSF     Flag,_ModemRX_Performance

                        CALL    ReadModemData
                RCALL   PutByteToMRX_Queue      ;
                        BZ      MRX_TX_Error
MRX_DataNotReceived:
; reset flag
;               BCF     Flag,_ME_RX_Performance
#endif
; result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
MRX_TX_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
#if CLOCK==D'11059200'*d'4'
_ModemTimingUnit100ms    EQU     D'100'*d'4'
#else
#if CLOCK==D'11059200'
_ModemTimingUnit100ms    EQU     D'100'
#else
        Error   "Not supported clock"
#endif
#endif

;--------------------------------------------------------------------
_ModemResetTimeout              EQU     (D'2'*_ModemTimingUnit100ms)&0xFFFF
_ModemResetTimeoutG             EQU     ((D'2'*_ModemTimingUnit100ms)>>D'16')
ModemWaitResetTimeout:
                        MOVLW   _ModemResetTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemResetTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemResetTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_Modem10_SecTimeout       EQU     (D'100'*_ModemTimingUnit100ms)&0xFFFF
_Modem10_SecTimeoutG      EQU     ((D'100'*_ModemTimingUnit100ms)>>D'16')
SetModem10_SecTimeout:
                        MOVLW   _Modem10_SecTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _Modem10_SecTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _Modem10_SecTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemIntercommandTimeout       EQU     (D'5'*_ModemTimingUnit100ms)&0xFFFF
_ModemIntercommandTimeoutG      EQU     ((D'5'*_ModemTimingUnit100ms)>>D'16')
SetModemIntercommandTimeout:
                        MOVLW   _ModemIntercommandTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemIntercommandTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemIntercommandTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemRingLED_Timeout           EQU     (D'7'*_ModemTimingUnit100ms)&0xFFFF
_ModemRingLEDTimeoutG           EQU     ((D'7'*_ModemTimingUnit100ms)>>D'16')
ModemRingLED_Timeout:
                        MOVLW   _ModemRingLEDTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemRingLED_Timeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemRingLED_Timeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
;ModemWaitRingTimeout:
_ModemWaitRingTimeout           EQU     (D'200'*_ModemTimingUnit100ms)&0xFFFF
_ModemWaitRingTimeoutG          EQU     ((D'200'*_ModemTimingUnit100ms)>>D'16')
ModemWaitRingTimeout:
                        MOVLW   _ModemWaitRingTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitRingTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitRingTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemSetTerminalTimeout           EQU     (D'483'*_ModemTimingUnit100ms)&0xFFFF                ; about 20min (if *256 additionally)
_ModemSetTerminalTimeoutG          EQU     ((D'483'*_ModemTimingUnit100ms)>>D'16')
ModemSetTerminalTimeout:
                        MOVLW   _ModemSetTerminalTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemSetTerminalTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemSetTerminalTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemWaitDataTimeout           EQU     (D'12'*_ModemTimingUnit100ms)&0xFFFF
_ModemWaitDataTimeoutG          EQU     ((D'12'*_ModemTimingUnit100ms)>>D'16')
ModemSetWaitDataTimeout:
                        MOVLW   _ModemWaitDataTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitDataTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitDataTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemWaitInConnectTimeout      EQU     (D'600'*_ModemTimingUnit100ms)&0xFFFF
_ModemWaitInConnectTimeoutG     EQU     ((D'600'*_ModemTimingUnit100ms)>>D'16')
ModemWaitInConnectTimeout:
                        MOVLW   _ModemWaitInConnectTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitInConnectTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitInConnectTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemWaitOutConnectTimeout      EQU     (D'600'*_ModemTimingUnit100ms)&0xFFFF
_ModemWaitOutConnectTimeoutG     EQU     ((D'600'*_ModemTimingUnit100ms)>>D'16')
ModemWaitOutConnectTimeout:
                        MOVLW   _ModemWaitOutConnectTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitOutConnectTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitOutConnectTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemConnectionTimeout         EQU     (D'600'*_ModemTimingUnit100ms)&0xFFFF
_ModemConnectionTimeoutG        EQU     ((D'600'*_ModemTimingUnit100ms)>>D'16')
ModemSetConnectionTimeout:
                        MOVLW   _ModemConnectionTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemConnectionTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemConnectionTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
ModemWaitBeforeRedialTimeout:
_ModemWaitBeforeRedialTimeout   EQU     (D'600'*_ModemTimingUnit100ms)&0xFFFF
_ModemWaitBeforeRedialTimeoutG  EQU     ((D'600'*_ModemTimingUnit100ms)>>D'16')
ModemWaitBeforeRedialTimeout:
                        MOVLW   _ModemWaitBeforeRedialTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitBeforeRedialTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitBeforeRedialTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemGuardTimeTimeout          EQU     (D'7'*_ModemTimingUnit100ms)&0xFFFF     ; 500ms minimum needed?
_ModemGuardTimeTimeoutG         EQU     ((D'7'*_ModemTimingUnit100ms)>>D'16')
ModemSetGuardTimeTimeout:
                        MOVLW   _ModemGuardTimeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemGuardTimeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemGuardTimeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemRemoteResponseTimeout     EQU     (D'10'*_ModemTimingUnit100ms)&0xFFFF
_ModemRemoteResponseTimeoutG    EQU     ((D'10'*_ModemTimingUnit100ms)>>D'16')
ModemSetRemoteResponseTimeout:
                        MOVLW   _ModemRemoteResponseTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemRemoteResponseTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemRemoteResponseTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemInRemoteResponseTimeout     EQU     (D'20'*_ModemTimingUnit100ms)&0xFFFF
_ModemInRemoteResponseTimeoutG    EQU     ((D'20'*_ModemTimingUnit100ms)>>D'16')
ModemInSetRemoteResponseTimeout:
                        MOVLW   _ModemInRemoteResponseTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemInRemoteResponseTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemInRemoteResponseTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemExpectPassRequestTimeout  EQU     (D'100'*_ModemTimingUnit100ms)&0xFFFF
_ModemExpectPassRequestTimeoutG EQU     ((D'100'*_ModemTimingUnit100ms)>>D'16')
ModemExpectPassRequestTimeout:
                        MOVLW   _ModemExpectPassRequestTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemExpectPassRequestTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemExpectPassRequestTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemExpectOkFromSEB_Timeout   EQU     (D'100'*_ModemTimingUnit100ms)&0xFFFF
_ModemExpectOkFromSEB_TimeoutG  EQU     ((D'100'*_ModemTimingUnit100ms)>>D'16')
ModemSetExpectOkFromSEB_Timeout:
                        MOVLW   _ModemExpectOkFromSEB_TimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemExpectOkFromSEB_Timeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemExpectOkFromSEB_Timeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
ModemTransparentModeTimeout:
_ModemTransparentModeTimeout    EQU     (D'95'*_ModemTimingUnit100ms)&0xFFFF      ; about 30 seconds ?
_ModemTransparentModeTimeoutG   EQU     ((D'95'*_ModemTimingUnit100ms)>>D'16')
                        MOVLW   _ModemTransparentModeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemTransparentModeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemTransparentModeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ModemClearElapsedTime:
                        CLRF    ModemElapsedTimeG
                        CLRF    ModemElapsedTimeH
                        CLRF    ModemElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ModemIncElapsedTime:
                        INCFSZ  ModemElapsedTimeL,f
                        BRA     ModemIE0
                        INCFSZ  ModemElapsedTimeH,f
                        BRA     ModemIncElapsedTimeRet
                        INCF    ModemElapsedTimeG,f
                        RETURN
ModemIE0:
                        BRA     ModemIncElapsedTimeRet
ModemIncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
ModemIncTimeTimeoutCheck:
                        RCALL   ModemIncElapsedTime
;                       BRA     ModemTimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ModemTimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ModemTimeoutG,w         ;
                        SUBWF   ModemElapsedTimeG,w             ; W:=ElapsedTimeG-nn
                        BNZ     ModemTE_TimeoutG                ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ModemTimeoutH,w         ;
                        SUBWF   ModemElapsedTimeH,w             ; W:=ElapsedTimeH-nn
                        BNZ     ModemTE_TimeoutL
; Compare lower bytes
                        MOVF    ModemTimeoutL,W         ;
                        SUBWF   ModemElapsedTimeL,w             ;W:=ElapsedTimeL-nn
                        BNC     ModemTE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ModemTimeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ModemTE_TimeoutG:
                        BRA     ModemTE_TimeoutG1
ModemTE_TimeoutG1:
                        NOP
ModemTE_TimeoutL:
                        NOP
                        BNC     ModemTE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ModemTE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
ExpectOK_Init:
                        CLRF    ExpectOK_Pointer
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if '<CR><LF>OK<CR><LF>' detected
ExpectOK:
; keep WREG
                        MOVFF   WREG,KeepW_01
                RCALL   ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_RetZ   ; success, already finished
; compare chars
                        SUBWF   KeepW_01,w
                        BZ      ExpectOK_CheckLastZ
; miscompare, try to verify as the first char
                        CLRF    ExpectOK_Pointer
                RCALL   ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_RetZ   ; success, this was the last one == the first (empty table)
; compare first chars
                        SUBWF   KeepW_01,w
                        BZ      ExpectOK_CheckLastZ
                        BRA     ExpectOK_RetNone
ExpectOK_CheckLastZ:
; check if this is the last character
                        INCF    ExpectOK_Pointer,f
                RCALL   ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_RetZ   ; success, this was the last one
; continue with next
;                       BRA     ExpectOK_RetNone
ExpectOK_RetNone:
                        BCF     STATUS,Z
                        BRA     ExpectOK_Ret
ExpectOK_RetZ:
                        BSF     STATUS,Z
ExpectOK_Ret:
                        MOVFF   KeepW_01,WREG
                        RETURN
;--------------------------------------------------------------------
ExpectOK_Sub:
                        MOVF    ExpectOK_Pointer,w
                        MOVWF   OffsetL
                        ADDWF   OffsetL,f
; check pointer range
                        SUBLW   (ExpectOK_Branch_TableEnd-ExpectOK_Branch_Table)/_NEXT_CMD_REL
                        BNC     ExpectOK_Error
                        MOVLW   LOW     ExpectOK_Branch_Table   ;
                        ADDWF   OffsetL,f               ;
                        MOVLW   HIGH    ExpectOK_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    OffsetL,w
                        MOVWF   PCL                     ; load computed offset in PCL
ExpectOK_Branch_Table:
                        RETLW   CR
                        RETLW   LF
                        RETLW   'O'
                        RETLW   'K'
                        RETLW   CR
                        RETLW   LF
                        RETLW   0x00
ExpectOK_Branch_TableEnd:
ExpectOK_Error:
                        MOVLW   _ExpectOK_Error
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
ExpectOK_FromSEB_Init:
                        CLRF    ExpectOK_FromSEB_Pointer
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if "SEB_OK<CR>" detected
ExpectOK_FromSEB:
; keep WREG
                        MOVFF   WREG,KeepW_01
                RCALL   ExpectOK_FromSEB_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_FromSEB_RetZ   ; success, already finished
; compare chars
                        SUBWF   KeepW_01,w
                        BZ      ExpectOK_FromSEB_CheckLastZ
; miscompare, try to verify as the first char
                        CLRF    ExpectOK_FromSEB_Pointer
                RCALL   ExpectOK_FromSEB_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_FromSEB_RetZ   ; success, this was the last one == the first (empty table)
; compare first chars
                        SUBWF   KeepW_01,w
                        BZ      ExpectOK_FromSEB_CheckLastZ
                        BRA     ExpectOK_FromSEB_RetNone
ExpectOK_FromSEB_CheckLastZ:
; check if this is the last character
                        INCF    ExpectOK_FromSEB_Pointer,f
                RCALL   ExpectOK_FromSEB_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_FromSEB_RetZ   ; success, this was the last one
; continue with next
;                       BRA     ExpectOK_FromSEB_RetNone
ExpectOK_FromSEB_RetNone:
                        BCF     STATUS,Z
                        BRA     ExpectOK_FromSEB_Ret
ExpectOK_FromSEB_RetZ:
                        BSF     STATUS,Z
ExpectOK_FromSEB_Ret:
                        MOVFF   KeepW_01,WREG
                        RETURN
;--------------------------------------------------------------------
ExpectOK_FromSEB_Sub:
                        MOVF    ExpectOK_FromSEB_Pointer,w
                        MOVWF   OffsetL
                        ADDWF   OffsetL,f
; check pointer range
                        SUBLW   (ExpectOK_FS_Branch_TableEnd-ExpectOK_FS_Branch_Table)/_NEXT_CMD_REL
                        BNC     ExpectOK_Error
                        MOVLW   LOW     ExpectOK_FS_Branch_Table   ;
                        ADDWF   OffsetL,f               ;
                        MOVLW   HIGH    ExpectOK_FS_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    OffsetL,w
                        MOVWF   PCL                     ; load computed offset in PCL
ExpectOK_FS_Branch_Table:
                        RETLW   'S'
                        RETLW   'E'
                        RETLW   'B'
                        RETLW   '_'
                        RETLW   'O'
                        RETLW   'K'
                        RETLW   CR
                        RETLW   0x00
ExpectOK_FS_Branch_TableEnd:
ExpectOK_FromSEB_Error:
                        MOVLW   _ExpectOK_FromSEB_Error
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
ExpectPasswordInit:
                        CLRF    ExpectPasswordStatus    ; password string size
; clear string
                        LFSR    FSR1,PasswordBuffer
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if a password entered
ExpectPassword:
                        MOVWF   ExpectPasswordStatusTemp
; verify Status
                        MOVLW   D'14'   ; maximum allowed password length
                        SUBWF   ExpectPasswordStatus,w
                        BC      ExpectPasswordOverflow    ; ExpectPasswordStatus>=_Length

; place current char to password buffer
                        LFSR    FSR1,PasswordBuffer
                        MOVF    ExpectPasswordStatus,w
                        ADDWF   FSR1L,f
                        MOVLW   0x00
                        ADDWFC  FSR1H,f
; current char
                        MOVF    ExpectPasswordStatusTemp,w
                        SUBLW   CR
                        BZ      ExpectPasswordFinCR
; current char 
                        MOVF    ExpectPasswordStatusTemp,w
                        MOVWF   POSTINC1
                        CLRF    INDF1           ; zero-terminate string
                        INCF    ExpectPasswordStatus,f  ; 
                        BRA     ExpectPasswordNone
ExpectPasswordFinCR:
                        CLRF    INDF1
                        BRA     ExpectPasswordOk
ExpectPasswordOk:
                        MOVF    ExpectPasswordStatusTemp,w
                        BSF     STATUS,Z
                        RETURN
ExpectPasswordOverflow:
ExpectPasswordNone:
                        MOVF    ExpectPasswordStatusTemp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToMTX_Queue:
; keep WREG
                        MOVFF   WREG,MTX_KeepWREG
; Keep FSR2
        MOVFF   FSR2H,MTX_KeepFSR2H
        MOVFF   FSR2L,MTX_KeepFSR2L
; $$$
; check if MTX queue overflow condition
; CALL  MTX_QueueStatusFull

; check integrity
                        RCALL   ChkMTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _MTX_DataBufferLength
                        SUBWF   MTX_ByteCounterH,w
                        BNZ     PutByteToMTX_Queue01
                        MOVLW   LOW     _MTX_DataBufferLength
                        SUBWF   MTX_ByteCounterL,w
                        BNZ     PutByteToMTX_Queue01
                        BRA     PutByteToMTX_QueueFullErr               ; queue is full
PutByteToMTX_Queue01:
                        BC      PutByteToMTX_QueueFullErr               ; queue is full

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
                        BNZ     PutByteToMTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MTX_DataBufferEnd
PutByteToMTX_Queue01a:
                        BC      PutByteToMTX_Queue02    ; no correction needed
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
PutByteToMTX_Queue02:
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
                        BRA     PutByteToMTX_QueueRestW
PutByteToMTX_QueueFullErr:
#if 1
; remove this later
                MOVLW   _MTX_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToMTX_QueueRestW:
; restore FSR2
        MOVFF   FSR2H,MTX_KeepFSR2H
        MOVFF   FSR2L,MTX_KeepFSR2L
; restore WREG
                        MOVFF   MTX_KeepWREG,WREG
                        RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkMTX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVLW   HIGH    MTX_DataBuffer
                        SUBWF   MTX_DataPointerH,w
                        BNZ     ChkMTX_DataPointerValidity01
                        MOVLW   LOW     MTX_DataBuffer
                        SUBWF   MTX_DataPointerL,w
;                        BNZ     ChkMTX_DataPointerValidity01
ChkMTX_DataPointerValidity01:
                        BNC     ChkMTX_DataPointerValidityErr
;
                        MOVF    MTX_DataPointerH,w
                        SUBLW   HIGH    MTX_DataBufferEnd
                        BNZ     ChkMTX_DataPointerValidity02
                        MOVF    MTX_DataPointerL,w
                        SUBLW   LOW     MTX_DataBufferEnd
ChkMTX_DataPointerValidity02:
                        BNC     ChkMTX_DataPointerValidityErr
; verify DataCounter
                        MOVF    MTX_ByteCounterH,w
                        SUBLW   HIGH    _MTX_DataBufferLength
                        BNZ     ChkMTX_DataPointerValidity03
                        MOVF    MTX_ByteCounterL,w
                        SUBLW   LOW     _MTX_DataBufferLength
ChkMTX_DataPointerValidity03:
                        BNC     ChkMTX_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkMTX_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _MTX_PTR_IntegrityError
                GOTO    CriticalErrorHalt
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, MTX_Temp
GetByteFromMTX_Queue:
; check integrity
                        RCALL   ChkMTX_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    MTX_QueueStatusEmpty
                        BNZ     GetByteFromMTX_Queue01
; error (empty queue)
;GetByteFromMTX_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromMTX_QueueRet
GetByteFromMTX_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   MTX_DataPointerL,FSR2L
                        MOVFF   MTX_DataPointerH,FSR2H
                        MOVFF   POSTINC2,MTX_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    MTX_DataBufferEnd
                        BNZ     GetByteFromMTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MTX_DataBufferEnd
GetByteFromMTX_Queue01a:
                BC      GetByteFromMTX_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    MTX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     MTX_DataBuffer
                        MOVWF   FSR2L
GetByteFromMTX_Queue02:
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
GetByteFromMTX_QueueRet:
                        RETURN


;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
MTX_QueueStatusEmpty:
                        MOVF    MTX_ByteCounterH,w
                        IORWF   MTX_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToMRX_Queue:
; keep WREG
                        MOVFF   WREG,MRX_KeepWREG
; check integrity
                        RCALL   ChkMRX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _MRX_DataBufferLength
                        SUBWF   MRX_ByteCounterH,w
                        BNZ     PutByteToMRX_Queue01
                        MOVLW   LOW     _MRX_DataBufferLength
                        SUBWF   MRX_ByteCounterL,w
                        BC      PutByteToMRX_QueueFullErr               ; queue is full
PutByteToMRX_Queue01:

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
                        BNZ     PutByteToMRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MRX_DataBufferEnd
PutByteToMRX_Queue01a:
                        BC      PutByteToMRX_Queue02    ; no correction needed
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
PutByteToMRX_Queue02:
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
                        BRA     PutByteToMRX_QueueRestW
PutByteToMRX_QueueFullErr:
#if 1
; remove this later
                MOVLW   _MRX_QueueOverflowError
                CALL    CriticalErrorHalt
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToMRX_QueueRestW:
                        MOVFF   MRX_KeepWREG,WREG
                        RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkMRX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVLW   HIGH    MRX_DataBuffer
                        SUBWF   MRX_DataPointerH,w
                        BNZ     ChkMRX_DataPointerValidity01
                        MOVLW   LOW     MRX_DataBuffer
                        SUBWF   MRX_DataPointerL,w
ChkMRX_DataPointerValidity01:
                        BNC     ChkMRX_DataPointerValidityErr
;
                        MOVF    MRX_DataPointerH,w
                        SUBLW   HIGH    MRX_DataBufferEnd
                        BNZ     ChkMRX_DataPointerValidity02
                        MOVF    MRX_DataPointerL,w
                        SUBLW   LOW     MRX_DataBufferEnd
ChkMRX_DataPointerValidity02:
                        BNC     ChkMRX_DataPointerValidityErr
; verify DataCounter
                        MOVF    MRX_ByteCounterH,w
                        SUBLW   HIGH    _MRX_DataBufferLength
                        BNZ     ChkMRX_DataPointerValidity03
                        MOVF    MRX_ByteCounterL,w
                        SUBLW   LOW     _MRX_DataBufferLength
ChkMRX_DataPointerValidity03:
                        BNC     ChkMRX_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkMRX_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _MRX_PTR_IntegrityError
                GOTO    CriticalErrorHalt
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, MRX_Temp
GetByteFromMRX_Queue:
; check integrity
                        RCALL   ChkMRX_DataPointersIntegrity
; check if have something in the RX queue
                        CALL    MRX_QueueStatusEmpty
                        BNZ     GetByteFromMRX_Queue01
; error (empty queue)
;GetByteFromMRX_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromMRX_QueueRet
GetByteFromMRX_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   MRX_DataPointerL,FSR2L
                        MOVFF   MRX_DataPointerH,FSR2H
                        MOVFF   POSTINC2,MRX_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    MRX_DataBufferEnd
                        BNZ     GetByteFromMRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     MRX_DataBufferEnd
GetByteFromMRX_Queue01a:
                BC      GetByteFromMRX_Queue02  ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    MRX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     MRX_DataBuffer
                        MOVWF   FSR2L
GetByteFromMRX_Queue02:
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
GetByteFromMRX_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
MRX_QueueStatusEmpty:
                        MOVF    MRX_ByteCounterH,w
                        IORWF   MRX_ByteCounterL,w
                        RETURN

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
M_DisplayMessage:
                        MOVLW   0xFF
                        MOVWF   ByteCounter
M_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      M_DisplayMessageRet
                        CLRWDT
                        CALL    PutByteToMTX_Queue              ; M_SendChar
                        DECF    ByteCounter,f
                        BZ      M_DisplayMessageRetErr
                        BRA     M_DisplayMessage01
M_DisplayMessageRet:
                        RETURN
M_DisplayMessageRetErr:
                        MOVLW   _NoEndOfDataDetected
                        CALL    CriticalErrorReboot
                        BRA     M_DisplayMessageRet

;--------------------------------------------------------------------
QT2_SendCharModemResp:
                        MOVWF   QTX2_Temp
                        CALL    TX2_QueueStatusFull
                        BNZ     QT2_SendCharModemRespRet        ; overflow - ignore
                        MOVF    QTX2_Temp,w
                        CALL    PutByteToTX2_Queue
QT2_SendCharModemRespRet:
                        RETURN

;--------------------------------------------------------------------
; Compare PasswordBuffer and PASSWORD_FROM_SEB
; out: zero flag is set is EQUAL (password verified OK)
VerifyPasswordFromSEB:
                        MOVLW   HIGH    _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_PASSWORD_FROM_SEB
                        MOVWF   iEE_AddressL
                        GOTO    VerifyPasswordRoutine

;--------------------------------------------------------------------
; "<CR><LF>MD2_OUT_READY> "
OutPromptToSEB_Message:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2','_'
                        DB      'O','U'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'A','D'
                        DB      'Y','>'
                        DB      ' ',0x00

;--------------------------------------------------------------------
; "<CR><LF>MD2_IN_READY> "
InPromptToSEB_Message:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2','_'
                        DB      'I','N'
                        DB      '_','R'
                        DB      'E','A'
                        DB      'D','Y'
                        DB      '>',' '
                        DB      0x00,0x00

;--------------------------------------------------------------------
; "<CR><LF>MD2_LOCAL> "
PromptLocalMessage:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2','_'
                        DB      'L','O'
                        DB      'C','A'
                        DB      'L','>'
                        DB      ' ',0x00

;--------------------------------------------------------------------
; "<CR><LF>MD2_CONFIG> "
PromptConfigMessage:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2','_'
                        DB      'C','O'
                        DB      'N','F'
                        DB      'I','G'
                        DB      '>',' '
                        DB      0x00,0x00

;--------------------------------------------------------------------
; "<CR><LF>Disconnected on inactivity timeout."
OutInactivityTimeoutMessage:
                        DB      CR,LF
                        DB      'D','i'
                        DB      's','c'
                        DB      'o','n'
                        DB      'n','e'
                        DB      'c','t'
                        DB      'e','d'
                        DB      ' ','o'
                        DB      'n',' '
                        DB      'i','n'
                        DB      'a','c'
                        DB      't','i'
                        DB      'v','i'
                        DB      't','y'
                        DB      ' ','t'
                        DB      'i','m'
                        DB      'e','o'
                        DB      'u','t'
                        DB      '.',0x00
;--------------------------------------------------------------------
; send "<CR><LF>BYE<CR><LF>"
ByeMessage:
                        DB      CR,LF
                        DB      'B','Y'
                        DB      'E',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
PasswordPromptMessage:
                        DB      'p','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ':',0x00

;--------------------------------------------------------------------
;RX_TX1i:
#if 1
                        CALL    RX_TX1
; ignore data from SERIAL1
                        CALL    RX1_QueueStatusEmpty
                        BZ      RX_TX1i_Ret            ; empty queue
; we have data received
                        CALL    GetByteFromRX1_Queue
RX_TX1i_Ret:
#endif
                        RETURN
;--------------------------------------------------------------------
RX_TX2i:
                        CALL    RX_TX2
; ignore data from SERIAL2
                        CALL    RX2_QueueStatusEmpty
                        BZ      RX_TX2i_Ret            ; empty queue
; we have data received
                        CALL    GetByteFromRX2_Queue
RX_TX2i_Ret:
                        RETURN
