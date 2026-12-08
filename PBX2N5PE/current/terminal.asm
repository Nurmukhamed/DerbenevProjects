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

#define  SERIAL_PORT PORTB
#define  SERIAL_BIT  _TRX

;--------------------------------------------------------------------
#if 0
; ...
                        CALL    CheckTerminalActivity
                        BTFSC   STATUS,Z
                        CALL    TerminalMenu  ; data on PC serial port detected
; ...
#endif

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
			CLRWDT
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z  ; 1
                        GOTO    CheckTerminalActivity01
; if timeout - no data detected
                        GOTO    ReturnOne
CheckTerminalActivityOn:
                        GOTO    ReturnZero

;--------------------------------------------------------------------
_WaitTerminalTimeout    EQU     0x8000          ;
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
                        RETLW   '>'
                        RETLW   ' '
                        RETLW   'P'
                        RETLW   'B'
                        RETLW   'X'
                        RETLW   ' '
                        RETLW   't'
                        RETLW   'o'
                        RETLW   ' '
                        RETLW   'N'
                        RETLW   'o'
                        RETLW   'k'
                        RETLW   'i'
                        RETLW   'a'
                        RETLW   ' '
                        RETLW   '5'
                        RETLW   '1'
                        RETLW   '1'
                        RETLW   '0'
                        RETLW   ' '
                        RETLW   'o'
                        RETLW   'u'
                        RETLW   't'
                        RETLW   'g'
                        RETLW   'o'
                        RETLW   'i'
                        RETLW   'n'
                        RETLW   'g'
                        RETLW   ' '
                        RETLW   'G'
                        RETLW   'a'
                        RETLW   't'
                        RETLW   'e'
                        RETLW   'w'
                        RETLW   'a'
                        RETLW   'y'
                        RETLW   ' '
                        RETLW   VERSION_STRING01
                        RETLW   VERSION_STRING02
                        RETLW   VERSION_STRING03
                        RETLW   VERSION_STRING04
                        RETLW   VERSION_STRING05
                        RETLW   VERSION_STRING06
                        RETLW   VERSION_STRING07
                        RETLW   VERSION_STRING08
                        RETLW   VERSION_STRING09
                        RETLW   VERSION_STRING10
                        RETLW   VERSION_STRING11
                        RETLW   ' '
                        RETLW   '<'
                        RETLW   CR
                        RETLW   LF

_WelcomeMessageStringLength   EQU     $-WelcomeMessageString

