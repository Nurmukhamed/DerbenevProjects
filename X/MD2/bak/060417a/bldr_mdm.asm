; SLM24xx modem high-level routines for bootloader
; bldr_mdm.asm

; used files: SLM24_P.asm

;#define TRACE_TO_SERIAL2        1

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

                MOVLW   _ModemInitState
                CALL    BL_SetModemProcessState
                RETURN

;--------------------------------------------------------------------
BL_ModemProcess:
#if 0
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
;                                GOTO    ModemBranchError                ; C=0 if (-)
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
_BL_ModemInitState              EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 00
                                GOTO    BL_ModemInitState
_BL_ModemCheckIfAvail01         EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 01
                                GOTO    BL_ModemCheckIfAvail01
_BL_ModemCheckIfAvail02         EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 02
                                GOTO    BL_ModemCheckIfAvail02
_BL_ModemWaitForIncomingCall01  EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 03
                                GOTO    BL_ModemWaitForIncomingCall01
_BL_ModemWaitForIncomingCall02  EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 04
                                GOTO    BL_ModemWaitForIncomingCall02
_BL_ModemAnswerIncomingCall01   EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 05
                                GOTO    BL_ModemAnswerIncomingCall01
_BL_ModemAnswerIncomingCall02   EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 06
                                GOTO    BL_ModemAnswerIncomingCall02
_BL_ModemInConnected01          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 07
                                GOTO    BL_ModemInConnected01
_BL_ModemInConnected02          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 08
                                GOTO    BL_ModemInConnected02
_BL_ModemDisableEcho01          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemDisableEcho01
_BL_ModemDisableEcho02          EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemDisableEcho02
_BL_ModemResetInConnection01    EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemResetInConnection01
_BL_ModemResetInConnection02    EQU     ($-ModemBranchTable)/_NEXT_CMD  ; 
                                GOTO    BL_ModemResetInConnection02
BL_ModemBranchTable_End            EQU     $
_NumberOfBL_ModemProcessStates     EQU     (BL_ModemBranchTable_End-BL_ModemBranchTable)/_NEXT_CMD
;BL_ModemBranchError:               
; System error
;                        MOVLW   _ModemBranchError       ; error code
;                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
BL_SetModemProcessState:
                        MOVWF   ModemProcessState
                        RETURN

;--------------------------------------------------------------------
BL_ModemInitState:
                        CALL    BL_SetStatusLED_Off
                        CALL    BL_ResetModem
; change state
                        MOVLW   _BL_ModemCheckIfAvail01
                        CALL    BL_SetModemProcessState
                                RETURN
;--------------------------------------------------------------------
BL_ModemCheckIfAvail01:
; Check if Modem is available
; send "AT" command
                MOVLW   D'01'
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
;                        MOVLW   _ModemError02A
;                        CALL    CriticalErrorHalt
                        MOVLW   _BL_ModemCheckIfAvail01
                        GOTO    BL_SetModemProcessState
;--------------------------------------------------------------------
BL_ModemCheckIfAvail02:
;                CALL    RX_TX2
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
                        MOVLW   _ModemDisableEcho01
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state
BL_ModemCheckIfAvail02_Err:
; ME Response is not 'OK'
BL_ModemCheckIfAvail02_Nothing:
                        GOTO    BL_NoModemResponse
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
;                        MOVLW   _ModemError02A
;                        CALL    CriticalErrorHalt
                        MOVLW   _BL_ModemCheckIfAvail01
                        GOTO    BL_SetModemProcessState
;--------------------------------------------------------------------
BL_ModemDisableEcho02:
;                CALL    RX_TX2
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
;                        CALL    SetStatusLED_Ready

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime
; init variables
                        BCF     ModemFlags,_RingDetected
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
                        CALL    BL_ModemWaitRingTimeout
                        CALL    BL_ModemClearElapsedTime   ;
                        MOVLW   _ModemWaitForIncomingCall01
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
BL_ModemWaitForIncomingCall01:
                        BTFSC   ModemProcessFlags,_InitiateOutgoingCall
                        BRA     BL_ModemWaitForIncomingCall01d
;                CALL    BL_RX_TX2
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    BL_MRX_TX

                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemWaitForIncomingCall01t             ; empty queue
; we have data received
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectRing
                        BZ      BL_ModemWaitForIncomingCall01b     ; ring detected
BL_ModemWaitForIncomingCall01t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemWaitForIncomingCall01_Ret  ; continue to wait
; timeout
                        MOVLW   _BL_ModemCheckIfAvail01
                        CALL    BL_SetModemProcessState
                        BRA     BL_ModemWaitForIncomingCall01_Ret  ;_Ret
; EXTERNAL ENTRY from ModemOutWaitBeforeRedial01 process
BL_ModemWaitForIncomingCall01b:
;               BTFSC   ModemFlags,_RingDetected
;               BRA     ModemWaitForIncomingCall01b_Skip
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
                        BRA     BL_ModemWaitForIncomingCall01_C2

                        MOVLW   _ModemAnswerIncomingCall01              ; 
                        RCALL   BL_SetModemProcessState
                        BRA     BL_ModemWaitForIncomingCall01_Ret
BL_ModemWaitForIncomingCall01d:
                        MOVLW   _ModemDialoutToSEB_00              ; 
                        RCALL   BL_SetModemProcessState
                        BRA     BL_ModemWaitForIncomingCall01_Ret
BL_ModemWaitForIncomingCall01_C2:

; change ME status LED
                MOVLW   _StatusLED_Ring
                MOVWF   StatusLED_State

                CALL    BL_ExpectRingInit
                BCF     ModemFlags,_RingDetected

                        CALL    BL_ModemClearElapsedTime
                        CALL    BL_ModemRingLED_Timeout
                        MOVLW   _ModemWaitForIncomingCall02
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state

BL_ModemWaitForIncomingCall01b_Skip:
BL_ModemWaitForIncomingCall01_Ret:
                        RETURN
;--------------------------------------------------------------------
BL_ModemWaitForIncomingCall02:
;                CALL    RX_TX2
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from the modem
                        CALL    BL_MRX_TX

                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemWaitForIncomingCall02a             ; empty queue
; we have data received
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectRing
                        BZ      BL_ModemWaitForIncomingCall02b     ; ring detected
BL_ModemWaitForIncomingCall02a:
                        BRA     BL_ModemWaitForIncomingCall02t
BL_ModemWaitForIncomingCall02b:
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
                BRA     BL_ModemWaitForIncomingCall02b_Skip
BL_ModemWaitForIncomingCall02ans:
; change state
                        MOVLW   _ModemAnswerIncomingCall01              ; 
                        GOTO    BL_SetModemProcessState

BL_ModemWaitForIncomingCall02b_Skip:

BL_ModemWaitForIncomingCall02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemWaitForIncomingCall02t1    ; continue to wait
; timeout
; change ME status LED
                MOVLW   _StatusLED_Off  ; $$$ change later
                MOVWF   StatusLED_State

                        CALL    BL_ModemWaitRingTimeout
                        CALL    BL_ModemClearElapsedTime
; change state
                        MOVLW   _BL_ModemWaitForIncomingCall01
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state
BL_ModemWaitForIncomingCall02t1:

BL_ModemWaitForIncomingCall02_Ret:
                        RETURN

;--------------------------------------------------------------------
BL_ModemAnswerIncomingCall01:
;                MOVLW   _StatusLED_Off
;                MOVWF   StatusLED_State

; send "ATA" command
                MOVLW   D'05'
                        CALL    BL_SendCommandToModem
                        BZ      BL_ModemAnswerIncomingCall01_Err

                        CALL    BL_ModemWaitConnectTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectConnectInit
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; set LED
;               MOVLW   _StatusLED_Connected
;               MOVWF   StatusLED_State
; change state
                        MOVLW   _BL_ModemAnswerIncomingCall02
                        GOTO    BL_SetModemProcessState
BL_ModemAnswerIncomingCall01_Err:
;                        MOVLW   _ModemError02A          ; $$$
;                        CALL    CriticalErrorHalt
                        MOVLW   _BL_ModemAnswerIncomingCall01
                        GOTO    BL_SetModemProcessState

;--------------------------------------------------------------------
BL_ModemAnswerIncomingCall02:
;                CALL    RX_TX2
; Wait for the command to complete
; send/receive
                        CALL    BL_MRX_TX
                        CALL    BL_MRX_QueueStatusEmpty
                        BZ      BL_ModemAnswerIncomingCall02t              ; empty queue
; we have data received
                        BSF     ModemFlags,_ResponseReceived
                        CALL    BL_GetByteFromMRX_Queue
;                CALL    QT2_SendCharModemResp
                        CALL    BL_ExpectConnect
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        BZ      BL_ModemAnswerIncomingCall02_OK
BL_ModemAnswerIncomingCall02t:
                        CALL    BL_ModemIncTimeTimeoutCheck
                        BNZ     BL_ModemAnswerIncomingCall02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ModemFlags,_ResponseReceived
                        BRA     ModemAnswerIncomingCall02_NA
                        BTFSS   Flag,_Passed
                        BRA     ModemAnswerIncomingCall02_Err
BL_ModemAnswerIncomingCall02_OK:
; "CONNECT" received
                MOVLW   _StatusLED_Connected
                MOVWF   StatusLED_State

                        CALL    BL_ModemSetWaitDataTimeout
                        CALL    BL_ModemClearElapsedTime
                        MOVLW   _ModemInSendSiteID_01
                        GOTO    BL_SetModemProcessState
BL_ModemAnswerIncomingCall02_Err:
; init variables
                        BCF     ModemFlags,_AnswerNeeded
                        CLRF    RingsCounter
; change state
                        CALL    BL_ModemWaitRingTimeout
                        CALL    BL_ModemClearElapsedTime   ;
                        MOVLW   _ModemWaitForIncomingCall01     ; $$$
                        GOTO    BL_SetModemProcessState
;                       GOTO    BL_ModemPauseStateInit     ; pause (idle loops), then specified state

BL_ModemAnswerIncomingCall02_NA:
                        GOTO    BL_NoModemResponse
BL_ModemAnswerIncomingCall02_Ret:
                        RETURN


;--------------------------------------------------------------------
BL_ModemResetInConnection01:
; clear LED
                MOVLW   _StatusLED_Off
                MOVWF   StatusLED_State

; send "ATH" command
                MOVLW   D'06'
                        CALL    BL_SendCommandToModem
                        BZ      BL_ModemResetIncomingConn01_Err

                        CALL    BL_ModemSetGuardTimeTimeout
                        CALL    BL_ModemClearElapsedTime

                        CALL    BL_ExpectOK_Init
                        BCF     ModemFlags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ModemResetIncomingConnection02
                        GOTO    BL_SetModemProcessState
BL_ModemResetIncomingConn01_Err:
                        MOVLW   _ModemError02A          ; $$$
                        GOTO    BL_CriticalErrorHalt
;                        MOVLW   _ModemInitState
;                        GOTO    BL_SetModemProcessState
                        RETURN

;--------------------------------------------------------------------
BL_ModemResetInConnection02:
;                CALL    RX_TX1
;                CALL    RX_TX2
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
                MOVLW   _StatusLED_Ready
                MOVWF   StatusLED_State

                        MOVLW   _BL_ModemCheckIfAvail01
                        GOTO    BL_SetModemProcessState
BL_ModemResetInConn02_Err:
; change state
                        MOVLW   _ModemInitState
                        GOTO    BL_SetModemProcessState
BL_ModemResetInConn02_NA:
                        GOTO    NoModemResponse
BL_ModemResetInConn02_Ret:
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
                        MOVLW   _MaxCommandNumber
                        SUBWF   CommandNumber,w
                        BC      BL_SendCommandToModemErr   ; CommandNumber>=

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
                        MOVLW   _SendMdmError01
                        CALL    CriticalErrorHalt
                        BRA     BL_SendCommandToModemRetErr

;--------------------------------------------------------------------
BL_ExpectConnectInit:
                        MOVLW   _EC_ExpectConnectString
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
                        MOVLW   _EC_Finished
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
_Modem10_SecTimeout       EQU     D'20000'         ;
_Modem10_SecTimeoutG      EQU     D'1'
SetModem10_SecTimeout:
                        MOVLW   _Modem10_SecTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _Modem10_SecTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _Modem10_SecTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemIntercommandTimeout       EQU     D'2000'         ;
_ModemIntercommandTimeoutG      EQU     D'0'
SetModemIntercommandTimeout:
                        MOVLW   _ModemIntercommandTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemIntercommandTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemIntercommandTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemRingLED_Timeout           EQU     D'6000'         ;
_ModemRingLEDTimeoutG           EQU     D'0'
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
_ModemWaitRingTimeout           EQU     D'65535'                ;
_ModemWaitRingTimeoutG          EQU     D'100'
ModemWaitRingTimeout:
                        MOVLW   _ModemWaitRingTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitRingTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitRingTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemSetTerminalTimeout           EQU     D'65535'                ;
_ModemSetTerminalTimeoutG          EQU     D'10'
ModemSetTerminalTimeout:
                        MOVLW   _ModemSetTerminalTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemSetTerminalTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemSetTerminalTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemWaitDataTimeout           EQU     D'10000'                ;
_ModemWaitDataTimeoutG          EQU     D'0'
ModemSetWaitDataTimeout:
                        MOVLW   _ModemWaitDataTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitDataTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitDataTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemWaitConnectTimeout        EQU     D'60000'                ;
_ModemWaitConnectTimeoutG       EQU     D'0'
ModemWaitConnectTimeout:
                        MOVLW   _ModemWaitConnectTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitConnectTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitConnectTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemConnectionTimeout         EQU     D'32800'                ; about 60 sec ?
_ModemConnectionTimeoutG        EQU     D'0'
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
_ModemWaitBeforeRedialTimeout   EQU     D'32800'                ; about 60 sec ?
_ModemWaitBeforeRedialTimeoutG  EQU     D'0'
ModemWaitBeforeRedialTimeout:
                        MOVLW   _ModemWaitBeforeRedialTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemWaitBeforeRedialTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemWaitBeforeRedialTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
_ModemGuardTimeTimeout          EQU     D'2500'                ;
_ModemGuardTimeTimeoutG         EQU     D'0'
ModemSetGuardTimeTimeout:
                        MOVLW   _ModemGuardTimeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemGuardTimeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemGuardTimeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
_ModemRemoteResponseTimeout     EQU     D'9000'                ;
_ModemRemoteResponseTimeoutG    EQU     D'0'
ModemSetRemoteResponseTimeout:
                        MOVLW   _ModemRemoteResponseTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemRemoteResponseTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemRemoteResponseTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
ModemTransparentModeTimeout:
_ModemTransparentModeTimeout    EQU     D'16400'                ; about 30 seconds
_ModemTransparentModeTimeoutG   EQU     D'0'
                        MOVLW   _ModemTransparentModeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _ModemTransparentModeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _ModemTransparentModeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN

;--------------------------------------------------------------------
ModemSet500_Timeout:
_Modem500_Timeout       EQU     D'500'                ; about 1 second
_Modem500_TimeoutG      EQU     D'0'
                        MOVLW   _Modem500_TimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _Modem500_Timeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _Modem500_Timeout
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
                        BC      PutByteToMTX_QueueFullErr               ; queue is full
PutByteToMTX_Queue01:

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

y