; SAMPLE
; Serial Terminal software routines
; 2003-0527
; modified 2005-0225 (removed TABs)

#if 0
; used RAM
DataSetAddrH            EQU     BASERAM+0x00
DataSetAddrL            EQU     BASERAM+0x01
DataSetLength           EQU     BASERAM+0x02
Offset                  EQU     BASERAM+0x03
ByteCounter             EQU     BASERAM+0x04
#endif

;--------------------------------------------------------------------
; ...
                        CALL    CheckTerminalActivity
                        BTFSC   STATUS,Z
                        CALL    TerminalMenu  ; data on PC serial port detected
; ...

#if 0
;--------------------------------------------------------------------
TerminalMenu:
; show welcome message
                        MOVLW   HIGH WelcomeMessageString
                        MOVWF   DataSetAddrH
                        MOVLW   LOW WelcomeMessageString
                        MOVWF   DataSetAddrL
                        MOVLW   _WelcomeMessageStringLength
                        MOVWF   DataSetLength

                        CALL    DisplayMessage
			RETURN
#endif
;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
DisplayMessage:
                        CLRF    ByteCounter ; pointer
DisplayMessage01:
; get data byte from program memory
                        MOVF    ByteCounter,w
                        CALL    GetDataByte
                        CALL    T_SendChar

                        INCF    ByteCounter,f
                        INCF    ByteCounter,w
                        SUBWF   DataSetLength,w
                        BTFSC   STATUS,C
                        GOTO    DisplayMessage01
                        RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
                        MOVWF   Offset
                        MOVF    DataSetAddrL,w
                        ADDWF   Offset,f	
                        MOVF    DataSetAddrH,w
                        BTFSC   STATUS,C
                        ADDLW   0x01
                        MOVWF   PCLATH
                        MOVF    Offset,w
                        MOVWF   PCL

;--------------------------------------------------------------------
; out: Z=1 when data detected
CheckTerminalActivity:
                        CALL    SetWaitTerminalTimeout
                        CALL    ClearElapsedTime
CheckTerminalActivity01:
                        CALL    CheckT_RX_Status
                        BTFSS   STATUS,Z
                        GOTO    CheckTerminalActivityOn
; no terminal activity
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z  ; 1
                        GOTO    CheckTerminalActivity01
; if timeout - no data detected
                        GOTO    ReturnOne
CheckTerminalActivityOn:
                        GOTO    ReturnZero

;--------------------------------------------------------------------
_WaitTerminalTimeout    EQU     0x8000		;
SetWaitTerminalTimeout:
                        MOVLW   0x00
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitTerminalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitTerminalTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
WelcomeMessageString:
                        RETLW   CR
                        RETLW   LF
                        RETLW   LF
                        RETLW   'P'
                        RETLW   'h'
                        RETLW   'o'
                        RETLW   'n'
                        RETLW   'e'
                        RETLW   ' '
                        RETLW   'l'
                        RETLW   'i'
                        RETLW   'n'
                        RETLW   'e'
                        RETLW   ' '
                        RETLW   'm'
                        RETLW   'o'
                        RETLW   'n'
                        RETLW   'i'
                        RETLW   't'
                        RETLW   'o'
                        RETLW   'r'
                        RETLW   ' '
                        RETLW   CR
                        RETLW   LF

_WelcomeMessageStringLength   EQU     $-WelcomeMessageString

