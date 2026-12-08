;--------------------------------------------------------------------
; Command parser for MD2 originated call
; out: CMD_Flags,_CMD_Transparent set if TRANSPARENT_COM1 or TRANSPARENT_COM2 commands; otherwise cleared
CMD_POUT:
; initialize
                        BCF     CMD_Flags,_CMD_Transparent
#if 0
                CALL    PO_DisplayCRLF

; Display string
                        LFSR    FSR1,CommandStringBuffer
CMD_POUT_01:
                        MOVF    POSTINC1,w
                        BZ      CMD_POUT_01f
                        CALL    PO_SendChar
                        BRA     CMD_POUT_01
CMD_POUT_01f:
#endif

                        LFSR    FSR2,CommandStringBuffer
                        MOVF    INDF2,f
                        BTFSC   STATUS,Z
                        GOTO    CMD_POUT_Ret        ; empty buffer, nothing to do

                        CALL    CMD_POUT_GetNumber
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BNZ     CMD_POUT_001
; unrecognized command
                        MOVLW   HIGH    UnrecognizedCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     UnrecognizedCommandMessage
                        MOVWF   TBLPTRL
                        CALL    PO_DisplayMessage
                        BRA     CMD_POUT_Ret
; valid command detected
CMD_POUT_001:
                        MOVLW   _HelpNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_002
; show help
                        BRA     CMD_POUT_003a
CMD_POUT_002:
                        MOVLW   _QuestionNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_003
; show help
CMD_POUT_003a:
                        MOVLW   HIGH    HelpCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     HelpCommandMessage
                        MOVWF   TBLPTRL
                        CALL    PO_DisplayMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_003:
                        MOVLW   _VerNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_004
; show version
                        CALL    T_ShowVersion
                        BRA     CMD_POUT_Ret
CMD_POUT_004:
                        MOVLW   _LoopbackTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_004a
                        CALL    IO_LoopbackTest
                        BRA     CMD_POUT_Ret
CMD_POUT_004a:
                        MOVLW   _SetNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_005
; "set" command
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter (' ')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   ' '
                BNZ             CMD_POUT_x004a
                        CALL    GetParameterProperties
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BZ      CMD_POUT_x004b
; parameter name successfully recognized
; "set" command
#if 1
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter ('=')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   '='
                BNZ     CMD_POUT_x004c
; parse parameter value and write to EEPROM if success
#if 0
; for testing only
        MOVF    temp,w
        CALL    S1_DisplayHexValue
#endif
                CALL    ParseTermParam
                BNZ     CMD_POUT_x004d                  ; error
#endif
#if 0
; for testing only
        MOVFF   iEE_AddressH,WREG
        CALL    S1_DisplayHexValue
        MOVFF   iEE_AddressL,WREG
        CALL    S1_DisplayHexValue
        MOVFF   ParameterType,WREG
        CALL    S1_DisplayHexValue
#endif
                        CALL    PrintOkMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_x004d: ; error parsing command parameter name
                        CALL    PO_ErrorParsingCmdParamNameMsg
                        GOTO    CMD_POUT_Ret
CMD_POUT_x004c: ; '=' symbol expected
                        CALL    PO_EqualSignExpectedErrorMessage
                        GOTO    CMD_POUT_Ret
CMD_POUT_x004a: ; space symbol expected
                        CALL    PO_SpaceExpectedErrorMessage
                        GOTO    CMD_POUT_Ret
CMD_POUT_x004b: ; unrecognized parameter
                        CALL    PO_ErrorParsingCmdParamNameMsg
                        GOTO    CMD_POUT_Ret
CMD_POUT_005:
                        MOVLW   _ShowNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_006
; 'show' command
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter (' ')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   ' '
                BNZ     CMD_POUT_005a
                        CALL    GetParameterProperties
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BZ      CMD_POUT_005b
; parameter name successfully recognized
                CALL    PO_DisplayCRLF
                        MOVF    temp,w
                        CALL    PrintParameterProperties

                        BRA     CMD_POUT_Ret
CMD_POUT_005a: ; ' ' expected
                        CALL    SpaceExpectedErrorMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_005b: ; error parsing command parameter name
                        CALL    ErrorParsingCmdParamNameMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_006:
                        MOVLW   _ModemTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_007
                        CALL    ModemTest
                        BRA     CMD_POUT_Ret
CMD_POUT_007:
                        MOVLW   _SetDefaultsNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_008
                        CALL    SetDefaultsCommand
                        BRA     CMD_POUT_Ret
CMD_POUT_008:
                        MOVLW   _InputsTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_009
                        CALL    InputsTest
                        BRA     CMD_POUT_Ret
CMD_POUT_009:
                        MOVLW   _ClearErrorsNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_010
                        CALL    ClearErrors
                        BRA     CMD_POUT_Ret
CMD_POUT_010:
                        MOVLW   _RAM_TestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_011
                        CALL    RAM_Test
                        BRA     CMD_POUT_Ret
CMD_POUT_011:
                        MOVLW   _RebootNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_012
; Display message
                        MOVLW   HIGH    RebootingMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     RebootingMessage
                        MOVWF   TBLPTRL
                        CALL    PO_DisplayMessage

                        RESET
;                       BRA     CMD_POUT_Ret
CMD_POUT_012:
                        MOVLW   _RelayTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_013
                        CALL    RelayTest
                        BRA     CMD_POUT_Ret
CMD_POUT_013:
                        MOVLW   _SetSystemPasswordNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_014
                        CALL    SetSystemPassword
                        BRA     CMD_POUT_Ret
CMD_POUT_014:
                        MOVLW   _SetConfigPasswordNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_015
                        CALL    SetConfigPassword
                        BRA     CMD_POUT_Ret
CMD_POUT_015:
                        MOVLW   _TransparentCom1_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_016
                        CALL    SetTransparentCom1
                        BZ      CMD_POUT_015c
                        CALL    PO_NotCompletedMessage  ; message on failure
                        BRA     CMD_POUT_Ret
; success
CMD_POUT_015c:
                        BSF     CMD_Flags,_CMD_Transparent
                        BRA     CMD_POUT_Ret
CMD_POUT_016:
                        MOVLW   _TransparentCom2_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_017
                        CALL    SetTransparentCom2
                        BZ      CMD_POUT_016c
                        CALL    PO_NotCompletedMessage  ; message on failure
                        BRA     CMD_POUT_Ret
; success
CMD_POUT_016c:
                        BSF     CMD_Flags,_CMD_Transparent
                        BRA     CMD_POUT_Ret
CMD_POUT_017:
                        MOVLW   _Data_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_018
                        CALL    SendSensorCounters
                        BRA     CMD_POUT_Ret
CMD_POUT_018:
                        MOVLW   _DataOkNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_019
                        CALL    ResetSensorCounters
                        BRA     CMD_POUT_Ret
CMD_POUT_019:
;                       MOVLW   _ClearEEPROM
;                       SUBWF   temp,w
;                       BNZ     CMD_POUT_007
;
;                       RCALL   EraseExtEEPROM
;                       BRA     TerminalActivityDetectedFin
;CMD_POUT_07:
;                       MOVLW   _NotifyNum
;                       SUBWF   temp,w
;                       BNZ     CMD_POUT_008
; 'Notify' command
;                       CALL    ProcessNotifyConfig
;                       GOTO    CMD_POUT_Ret
;CP_008:
;       MOVLW   'U'
CMD_POUT_Ret:
                        RETURN

;--------------------------------------------------------------------
; in: FSR2: string address (delimeter is ' ' or CR, or 0x00)
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; mod: StringNumber
CMD_POUT_GetNumber:
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L

                        CLRF    StringNumber
CMD_POUT_GetNumberNext00:
                        MOVLW   HIGH    DeviceCommandsTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DeviceCommandsTable
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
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
; verify if end of table
                        MOVF    StringAddressL,w
                        IORWF   StringAddressH,w
                        BZ      CMD_POUT_GetNumberRetNone
; test - get table data
CMD_POUT_GetNumberNext00a:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        CALL    ToUpper
                        MOVWF   TempChar        ; char from table
                        MOVF    POSTINC2,w
                        CALL    ToUpper
;@@@
                        MOVWF   temp
                        MOVF    temp,w
                        BZ      CMD_POUT_GetNumberRetOkP  ; end of typed string
                        MOVLW   ' '
                        SUBWF   temp,w
                        BZ      CMD_POUT_GetNumberRetOkP  ; end of typed string
                        MOVLW   CR
                        SUBWF   temp,w
                        BZ      CMD_POUT_GetNumberRetOkP  ; end of typed string
                        MOVF    temp,w
                        BRA     CMD_POUT_GetNumberNext00b
CMD_POUT_GetNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
                        MOVF    TempChar,f
                        BZ      CMD_POUT_GetNumberRetOk
                        GOTO    CMD_POUT_GetNumberRetNone
CMD_POUT_GetNumberNext00b:
;@@@
                        CPFSEQ  TempChar
                        BRA     CMD_POUT_GetNumberNext01
; current char verified ok
; continue to verify next char
                        BRA     CMD_POUT_GetNumberNext00a
; current string not verified, try next
CMD_POUT_GetNumberNext01:
                        INCF    StringNumber,f
                        BZ      CMD_POUT_GetNumberRetNone ; overflow
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L
                        BRA     CMD_POUT_GetNumberNext00  ; next string
CMD_POUT_GetNumberRetNone:
; set current pointer position
                        MOVLW   0xFF
                        MOVWF   StringNumber
                        BRA     CMD_POUT_GetNumberRetOk
CMD_POUT_GetNumberRetOk:
; set current pointer position
                        MOVFF   FSR2H,StringAddressH
                        MOVFF   FSR2L,StringAddressL
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        MOVF    StringNumber,w
                        RETURN
#if 0
;--------------------------------------------------------------------
; in: FSR2: string address
; out: W: string number (position number from program memory table)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; out: EE_AddressH, EE_AddressL,
; out: ParameterType (if string found), ParameterLength
; mod: StringNumber
GetParameterProperties:
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L

                        CLRF    StringNumber
GetParameterNumberNext00:
                        MOVLW   HIGH    DeviceConfigParamTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW             DeviceConfigParamTable
                        MOVWF   TBLPTRL
; +2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
; +2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
; +2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH

; get EEPROM address
                TBLRD   *+              ; get low byte of address from program memory
                MOVFF   TABLAT,iEE_AddressL     ; EE_AddressL
                TBLRD   *+              ; get low byte of address from program memory
                MOVFF   TABLAT,iEE_AddressH     ; EE_AddressH

;ParameterLength
                TBLRD   *+              ; get low byte of address from program memory
                MOVFF   TABLAT,ParameterLength
                TBLRD   *+              ; get low byte of address from program memory
; get parameter type
                MOVFF   TABLAT,ParameterType
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; verify if end of table
                        MOVF    StringAddressL,w
                        IORWF   StringAddressH,w
                        BZ      GetParameterNumberRetNone
; test - get table data
GetParameterNumberNext00a:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        CALL    ToUpper
                        MOVWF   TempChar        ; char from table
                        MOVF    POSTINC2,w
                        CALL    ToUpper
; @@@
                        MOVWF   temp
                        MOVF    temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVLW   '='
                        SUBWF   temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVLW   ' '
                        SUBWF   temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVLW   CR
                        SUBWF   temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVF    temp,w
                        BRA     GetParameterNumberNext00b
GetParameterNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
                        MOVF    TempChar,f
                        BZ      GetParameterNumberRetOk
                        GOTO    GetParameterNumberRetNone
GetParameterNumberNext00b:
; @@@
                        CPFSEQ  TempChar
                        BRA     GetParameterNumberNext01
; current char verified ok
                        MOVF    TempChar,f
                        BZ      GetParameterNumberRetOk
; continue to verify next char
                        BRA     GetParameterNumberNext00a
; current string not verified, try next
GetParameterNumberNext01:
                        INCF    StringNumber,f
                        BZ      GetParameterNumberRetNone       ; overflow
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        BRA     GetParameterNumberNext00        ; next string
GetParameterNumberRetNone:
                        MOVLW   0xFF
                        MOVWF   StringNumber
                        BRA     GetParameterNumberRetOk
GetParameterNumberRetOk:
; set current pointer position
                        MOVFF   FSR2H,StringAddressH
                        MOVFF   FSR2L,StringAddressL
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        MOVF    StringNumber,w
                        RETURN
#endif

;--------------------------------------------------------------------
#if 0
; get next string number (if wildcards used)
GetParameterNumberNext:
                        RETURN
#endif


#if 0
;--------------------------------------------------------------------
; in: FSR2 - string address
; in: EE_AddressH, EE_AddressL
; in: ParameterType, ParameterLength
; result: writes parsed value to EEPROM (if success)
; out: zero flag is set if OK
ParseTermParam:
; check parameter type
;x (bits 6..4)
                        MOVFF   ParameterType,temp
;x                      SWAPF   temp,f
;x                      MOVLW   0x07
;x                      ANDWF   temp,f

                        MOVLW   TYPE_BOOLEAN
                        SUBWF   temp,w
                        BZ      ParseTermParamBoolean
                        MOVLW   TYPE_BYTE
                        SUBWF   temp,w
                        BZ      ParseTermParamByte
                        MOVLW   TYPE_WORD
                        SUBWF   temp,w
                        BZ      ParseTermParamWord
                        MOVLW   TYPE_STRING
                        SUBWF   temp,w
                        BZ      ParseTermParamString
                        BRA     ParseTermParamRetErr
; not currently implemented
ParseTermParamBoolean:
; init
                        CLRF    Digit8
ParseTermParamBooleanLoop:
                        MOVF    POSTINC2,w
                        BZ      ParseTermParamBooleanOk
                        CALL    ParseParamDecimal8
                        BZ      ParseTermParamRetErr
                        BRA     ParseTermParamBooleanLoop
ParseTermParamBooleanOk:
                        MOVLW   0xFF
                        MOVF    Digit8,f
                        BTFSS   STATUS,Z
                        MOVWF   Digit8          ; set to 0xFF if (0x01..0xFE)
                        MOVF    Digit8,w
                        CALL    IntEE_Write     ;

                        BRA     ParseTermParamRetOk
ParseTermParamByte:
; init
                        CLRF    Digit8
ParseTermParamByteLoop:
                        MOVF    POSTINC2,w
                        BZ      ParseTermParamByteOk
                        CALL    ParseParamDecimal8
                        BZ      ParseTermParamRetErr
                        BRA     ParseTermParamByteLoop
ParseTermParamByteOk:
                        MOVFF   Digit8,WREG
                        CALL    IntEE_Write     ;
                        BRA     ParseTermParamRetOk
; not currently implemented
ParseTermParamWord:
                        BRA     ParseTermParamRetOk
ParseTermParamString:
; verify string length
                        MOVFF   ParameterLength,WREG
                        MOVWF   StringLength
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L
ParseTermParamString01:
                        MOVF    POSTINC2,W
                        BZ      ParseTermParamString02
                        DECF    StringLength,f
                        BZ      ParseTermParamRetErr    ; too long string
                        BRA     ParseTermParamString01
; string length verified
ParseTermParamString02:
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L
; write string to EEPROM
ParseTermParamString03: 
                        MOVF    POSTINC2,W
                        CALL    IntEE_Write     ; 
                        IORLW   0x00
                        BZ      ParseTermParamString04
; inc EE_Address
                        CALL    IncIntEE_Address
                        BRA     ParseTermParamString03
ParseTermParamString04:
                        BRA     ParseTermParamRetOk
ParseTermParamRetOk:
                        BSF     STATUS,Z
                        RETLW   0x00
ParseTermParamRetErr:
                        BCF     STATUS,Z
                        RETLW   0xFF
#endif

;--------------------------------------------------------------------
PO_ErrorParsingCmdParamNameMsg:
                        MOVLW   HIGH    ErrorParsingCommandParameterMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW             ErrorParsingCommandParameterMsg
                        MOVWF   TBLPTRL
                        GOTO    PO_DisplayMessage
;--------------------------------------------------------------------
PO_EqualSignExpectedErrorMessage:
                        MOVLW   HIGH    EqualSignExpectedErrorMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW             EqualSignExpectedErrorMsg
                        MOVWF   TBLPTRL
                        GOTO    PO_DisplayMessage
;--------------------------------------------------------------------
PO_SpaceExpectedErrorMessage:
                        MOVLW   HIGH    SpaceExpectedErrorMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW             SpaceExpectedErrorMsg
                        MOVWF   TBLPTRL
                        GOTO    PO_DisplayMessage
;--------------------------------------------------------------------
PO_NotCompletedMessage:
                        MOVLW   HIGH    NotCompletedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     NotCompletedMsg
                        MOVWF   TBLPTRL
                        GOTO    PO_DisplayMessage

;--------------------------------------------------------------------
PO_DisplayCRLF:
; $$$
                MOVLW   CR
                CALL    PutByteToMTX_Queue
                MOVLW   LF
                GOTO    PutByteToMTX_Queue
                        RETURN
;--------------------------------------------------------------------
PO_SendChar:
; $$$
                GOTO    PutByteToMTX_Queue
                        RETURN

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
PO_DisplayMessage:
                        MOVLW   0xFF
                        MOVWF   ByteCounter
PO_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      PO_DisplayMessageRet
                        CLRWDT
                        CALL    PO_SendChar
                        DECF    ByteCounter,f
                        BZ      PO_DisplayMessageRetErr  ; no end-of-message detected
                        BRA     PO_DisplayMessage01
PO_DisplayMessageRet:
                        RETURN
PO_DisplayMessageRetErr:
                        GOTO    T_DisplayMessageRetErr
;--------------------------------------------------------------------
