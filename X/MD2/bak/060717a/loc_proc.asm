; Local (SERIAL1) port handler process
; loc_proc.asm

; used files: 

#define LOCPROC_TRACE_TO_SERIAL2        0

; const
;_NumberOfRingsBeforeAnswer      EQU     D'1'

; used RAM:
#if 0
LocalProcessState       EQU     BASERAM+0x00
LocalProcessOffsetL     EQU     BASERAM+0x01
LocalProcessOffsetH     EQU     BASERAM+0x02

MTX_DataBuffer                  EQU     0x600   ; 
MTX_DataBufferEnd               EQU     0x680   ; adjust this if needed
_MTX_DataBufferLength           EQU     MTX_DataBufferEnd-MTX_DataBuffer+1      ; D'304'
MRX_DataBuffer                  EQU     MTX_DataBufferEnd+1
MRX_DataBufferEnd               EQU     0x6FF
_MRX_DataBufferLength           EQU     MRX_DataBufferEnd-MRX_DataBuffer+1      ;
#endif

;----- Routines (Level1) -----
; LocalProcessInit

; InitSerial1           - external
; RX1_QueueStatusEmpty  - external
; GetByteFromRX1_Queue  - external
; PutByteToTX1_Queue    - external
; RX1_QueueStatusFull   - external  - $$$ TO BE DONE !!!
; RX_TX1                - external  - send and receive

;--------------------------------------------------------------------
LocalProcessInit:
                CALL    InitSerial1

                MOVLW   _LocalInitState
                CALL    SetLocalProcessState
                RETURN

;--------------------------------------------------------------------
LocalProcess:
#if LOCPROC_TRACE_TO_SERIAL2
                CALL    RX_TX2
; check process state change
                        MOVF    LocalProcessStatePrev,w
                        SUBWF   LocalProcessState,w
                        BZ      LocalProcessSame
; process state changed
;                BTFSS   TraceToTerminalFlag,_TraceME_ProcessChangeFlag
;                BRA     LocalProcessSame
; trace this event
                MOVLW   CR
                CALL    PutByteToTX2_Queue
                MOVLW   LF
                CALL    PutByteToTX2_Queue
                MOVLW   'L'
                CALL    PutByteToTX2_Queue
                MOVF    LocalProcessStatePrev,w
                CALL    QS2_DisplayHexValue
                MOVLW   '>'
                CALL    PutByteToTX2_Queue
                MOVF    LocalProcessState,w
                CALL    QS2_DisplayHexValue
                MOVLW   CR
                CALL    PutByteToTX2_Queue
                MOVLW   LF
                CALL    PutByteToTX2_Queue
LocalProcessSame:
                        MOVFF   LocalProcessState,LocalProcessStatePrev
#endif
                        MOVF    LocalProcessState,w

                                MOVLW   _NumberOfLocalProcessStates
                                SUBWF   LocalProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    LocalBranchError                ; C=0 if (-)
                                MOVF    LocalProcessState,w
                                MOVWF   ProcessLocOffsetL
                                CLRF    ProcessLocOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    ProcessLocOffsetL,f
                                RLCF    ProcessLocOffsetH,f
                                RLCF    ProcessLocOffsetL,f
                                RLCF    ProcessLocOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW LocalBranchTable            ;
                                ADDWF   ProcessLocOffsetL,f             ;
                                MOVLW   HIGH LocalBranchTable
                                ADDWFC  ProcessLocOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessLocOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
LocalBranchTable:
_LocalInitState                 EQU     ($-LocalBranchTable)/_NEXT_CMD  ; 00
                                GOTO    LocalInitState
_LocalMainState                 EQU     ($-LocalBranchTable)/_NEXT_CMD  ; 01
                                GOTO    LocalMainState
_LocalSendPromptState           EQU     ($-LocalBranchTable)/_NEXT_CMD  ; 02
                                GOTO    LocalSendPromptState
_LocalTransparentCOM2_01        EQU     ($-LocalBranchTable)/_NEXT_CMD  ; 
                                GOTO    LocalTransparentCOM2_01
_LocalTransparentCOM2_02        EQU     ($-LocalBranchTable)/_NEXT_CMD  ; 
                                GOTO    LocalTransparentCOM2_02
LocalBranchTableEnd             EQU     $
_NumberOfLocalProcessStates     EQU     (LocalBranchTableEnd-LocalBranchTable)/_NEXT_CMD
LocalBranchError:               
; System error
                                MOVLW   _LocalBranchError       ; error code
                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetLocalProcessState:
                                MOVWF   LocalProcessState
                                RETURN

;--------------------------------------------------------------------
LocalInitState:
                                CALL    SetStatusLED_ReadyLocal
                CALL    SetCMD_OutputDeviceToSerial1   ;
                CALL    CMD_ReaderInit
; change state
                                MOVLW   _LocalMainState
                                CALL    SetLocalProcessState
                                RETURN

;--------------------------------------------------------------------
LocalMainState:
                CALL    RX_TX1
                CALL    RX_TX2i
#if 0
; flush data from SERIAL2
                        CALL    RX2_QueueStatusEmpty
                        BZ      LocalMainState01t0       ; empty queue
; we have data received
                        CALL    GetByteFromRX2_Queue
LocalMainState01t0:
#endif

                        CALL    RX1_QueueStatusEmpty
                        BZ      LocalMainState01t       ; empty queue
; we have data received
                        CALL    GetByteFromRX1_Queue
                CALL    CMD_ReaderProc
                BZ      LocalMainState01n
                        BRA     LocalMainState01_Ret
; <CR> detected, new prompt
LocalMainState01n:
; special check for TRANSPARENT_COM2 command
                        BTFSC   CMD_Flags,_CMD_Transparent
                        BRA     LocalMainState01n1
                        MOVLW   _LocalSendPromptState
                        CALL    SetLocalProcessState
                        BRA     LocalMainState01_Ret
; TRANSPARENT_COM2 commands modifies LocalProcessState directly
LocalMainState01n1:
                        BRA     LocalMainState01_Ret
LocalMainState01t:
                        BRA     LocalMainState01_Ret
LocalMainState01_Ret:
                                RETURN

;--------------------------------------------------------------------
LocalSendPromptState:
                        CALL    SendLocalPromptToSerial1

                        MOVLW   _LocalMainState
                        CALL    SetLocalProcessState
                        RETURN

;--------------------------------------------------------------------
SendLocalPromptToSerial1:
                        MOVLW   HIGH    LocalPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     LocalPromptMessage
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
LocSendInactivityTimeoutMsg:
                        MOVLW   HIGH    LocalInactivityTimeoutMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     LocalInactivityTimeoutMessage
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
; COM2 Transparent mode
LocalTransparentCOM2_01:
                        CALL    LocalTransparentModeTimeout
                        CALL    ModemClearElapsedTime   ; used modem routines

                        CALL    ExpectET_Init

                        MOVLW   _LocalTransparentCOM2_02
                        CALL    SetLocalProcessState
                        RETURN

;--------------------------------------------------------------------
LocalTransparentCOM2_02:
                CALL    RX_TX2

; check data from SERIAL2
                        CALL    RX2_QueueStatusEmpty
                        BZ      LocalTransparentCOM2_02b            ; empty queue
; we have data received
                        CALL    ModemClearElapsedTime
                        CALL    GetByteFromRX2_Queue
                        CALL    PutByteToTX1_Queue
LocalTransparentCOM2_02b:

; Wait for the command to complete
; send/receive
                        CALL    RX_TX1
                        CALL    RX1_QueueStatusEmpty
                        BZ      LocalTransparentCOM2_02t            ; empty queue
; we have data from SERIAL1 - reset time
                        CALL    ModemClearElapsedTime
; send char from the SERIAL1 to SERIAL2
                        CALL    GetByteFromRX1_Queue
                        CALL    PutByteToTX2_Queue
                        CALL    ExpectET
                        BZ      LocalTransparentCOM2_02e       ; exit
                        BRA     LocalTransparentCOM2_02t
; exit from transparent mode
LocalTransparentCOM2_02e:
                        MOVLW   _LocalSendPromptState
                        CALL    SetLocalProcessState
                        BRA     LocalTransparentCOM2_02_Ret
LocalTransparentCOM2_02t:
                        CALL    ModemIncTimeTimeoutCheck
                        BNZ     LocalTransparentCOM2_02_Ret   ; continue to wait
; timeout
                        CALL    LocSendInactivityTimeoutMsg
                        BRA     LocalTransparentCOM2_02e
LocalTransparentCOM2_02_Ret:
                        RETURN

;--------------------------------------------------------------------
LocalTransparentModeTimeout:
_LocalTransparentModeTimeout    EQU     D'16400'                ; about 30 seconds
_LocalTransparentModeTimeoutG   EQU     D'200'    ; 
                        MOVLW   _LocalTransparentModeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _LocalTransparentModeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _LocalTransparentModeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
;--------------------------------------------------------------------
; "<CR><LF>MD2_LOCAL> "
LocalPromptMessage:
                        DB      CR,LF
                        DB      'M','D'
                        DB      '2','_'
                        DB      'L','O'
                        DB      'C','A'
                        DB      'L','>'
                        DB      ' ',0x00

;--------------------------------------------------------------------
; "<CR><LF>Disconnected on inactivity timeout."
LocalInactivityTimeoutMessage:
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
