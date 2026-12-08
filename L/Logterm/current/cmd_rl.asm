;--------------------------------------------------------------------
; Command runner for LOGTERM
; in: CommandStringBuffer - command to run
; 
; used routines:
; CMD_SendChar
; CMD_DisplayMessage
; CMD_ReaderSendChar

CMD_RL:
#if 0
                CALL    CMD_DisplayCRLF

; Display string
                        LFSR    FSR1,CommandStringBuffer
CMD_RL_01:
                        MOVF    POSTINC1,w
                        BZ      CMD_RL_01f
                        CALL    CMD_SendChar
                        BRA     CMD_RL_01
CMD_RL_01f:
#endif

                        LFSR    FSR2,CommandStringBuffer
                        MOVF    INDF2,f
                        BTFSC   STATUS,Z
                        GOTO    CMD_RL_Ret        ; empty buffer, nothing to do

                        CALL    CMD_RL_GetNumber
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BNZ     CMD_RL_001
; unrecognized command
                        MOVLW   HIGH    UnrecognizedCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     UnrecognizedCommandMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        BRA     CMD_RL_Ret
; valid command detected
CMD_RL_001:
                        MOVLW   _HelpNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_002
; show help
                        BRA     CMD_RL_003a
CMD_RL_002:
                        MOVLW   _QuestionNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_003
; show help
CMD_RL_003a:
                        MOVLW   HIGH    HelpCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     HelpCommandMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        BRA     CMD_RL_Ret
CMD_RL_003:
                        MOVLW   _VerNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_004
; show version
                        MOVLW   HIGH    VersionMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     VersionMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        BRA     CMD_RL_Ret
CMD_RL_004:
                        MOVLW   _SetNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_005
; "set" command
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter (' ')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   ' '
                BNZ     CMD_RL_x004a
                        CALL    GetParameterProperties
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BZ      CMD_RL_x004b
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
                BNZ     CMD_RL_x004c
; parse parameter value and write to EEPROM if success
#if 0
; for testing only
        MOVF    temp,w
        CALL    S1_DisplayHexValue
#endif
                CALL    ParseTermParam
                BNZ     CMD_RL_x004d                  ; error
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
                        BRA     CMD_RL_Ret
CMD_RL_x004d: ; error parsing command parameter name
                        CALL    PL_ErrorParsingCmdParamNameMsg
                        GOTO    CMD_RL_Ret
CMD_RL_x004c: ; '=' symbol expected
                        CALL    PL_EqualSignExpectedErrorMessage
                        GOTO    CMD_RL_Ret
CMD_RL_x004a: ; space symbol expected
                        CALL    PL_SpaceExpectedErrorMessage
                        GOTO    CMD_RL_Ret
CMD_RL_x004b: ; unrecognized parameter
                        CALL    PL_ErrorParsingCmdParamNameMsg
                        GOTO    CMD_RL_Ret
CMD_RL_005:
                        MOVLW   _ShowNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_006
; "show" command
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter (' ')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   ' '
                BNZ     CMD_RL_005a
                        CALL    GetParameterProperties
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BZ      CMD_RL_005b
; parameter name successfully recognized
                CALL    CMD_DisplayCRLF
                        MOVF    temp,w
                        CALL    PrintParameterProperties

                        BRA     CMD_RL_Ret
CMD_RL_005a: ; ' ' expected
                        CALL    PL_SpaceExpectedErrorMessage
                        BRA     CMD_RL_Ret
CMD_RL_005b: ; error parsing command parameter name
                        CALL    PL_ErrorParsingCmdParamNameMsg
                        BRA     CMD_RL_Ret
CMD_RL_006:
                        MOVLW   _DateNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_008
                        CALL    DateCommand
                        BRA     CMD_RL_Ret
CMD_RL_008:
                        MOVLW   _TimeNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_009
                        CALL    TimeCommand
                        BRA     CMD_RL_Ret
CMD_RL_009:
                        MOVLW   _TimeTestNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_010
                        CALL    TimeTestCommand
                        BRA     CMD_RL_Ret
CMD_RL_010:
                        MOVLW   _SensorTestNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_011
                        CALL    SensorTestCommand
                        BRA     CMD_RL_Ret
CMD_RL_011:
                        MOVLW   _ExitNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_012
CMD_RL_011A:
; Display message
                        MOVLW   HIGH    RebootingMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     RebootingMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                        CALL    FlushSerialBuffer

                        RESET
;                       BRA     CMD_RL_Ret
CMD_RL_012:
                        MOVLW   _RebootNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_013
                        BRA     CMD_RL_011A
CMD_RL_013:
                        MOVLW   _EE_ClearNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_014
                        CALL    EE_ClearCommand
                        BRA     CMD_RL_Ret
CMD_RL_014:
                        MOVLW   _EE_ReadNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_015
                        CALL    EE_LogRead
                        BRA     CMD_RL_Ret
CMD_RL_015:
                        BRA     CMD_RL_Ret
CMD_RL_Ret:
                        RETURN

;--------------------------------------------------------------------
; in: FSR2: string address (delimeter is ' ' or CR, or 0x00)
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; mod: StringNumber
CMD_RL_GetNumber:
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L

                        CLRF    StringNumber
CMD_RL_GetNumberNext00:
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
                        BZ      CMD_RL_GetNumberRetNone
; test - get table data
CMD_RL_GetNumberNext00a:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        CALL    ToUpper
                        MOVWF   TempChar        ; char from table
                        MOVF    POSTINC2,w
                        CALL    ToUpper
;@@@
                        MOVWF   temp
                        MOVF    temp,w
                        BZ      CMD_RL_GetNumberRetOkP  ; end of typed string
                        MOVLW   ' '
                        SUBWF   temp,w
                        BZ      CMD_RL_GetNumberRetOkP  ; end of typed string
                        MOVLW   CR
                        SUBWF   temp,w
                        BZ      CMD_RL_GetNumberRetOkP  ; end of typed string
                        MOVF    temp,w
                        BRA     CMD_RL_GetNumberNext00b
CMD_RL_GetNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
                        MOVF    TempChar,f
                        BZ      CMD_RL_GetNumberRetOk
                        GOTO    CMD_RL_GetNumberRetNone
CMD_RL_GetNumberNext00b:
;@@@
                        CPFSEQ  TempChar
                        BRA     CMD_RL_GetNumberNext01
; current char verified ok
; continue to verify next char
                        BRA     CMD_RL_GetNumberNext00a
; current string not verified, try next
CMD_RL_GetNumberNext01:
                        INCF    StringNumber,f
                        BZ      CMD_RL_GetNumberRetNone ; overflow
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L
                        BRA     CMD_RL_GetNumberNext00  ; next string
CMD_RL_GetNumberRetNone:
; set current pointer position
                        MOVLW   0xFF
                        MOVWF   StringNumber
                        BRA     CMD_RL_GetNumberRetOk
CMD_RL_GetNumberRetOk:
; set current pointer position
                        MOVFF   FSR2H,StringAddressH
                        MOVFF   FSR2L,StringAddressL
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        MOVF    StringNumber,w
                        RETURN

;--------------------------------------------------------------------
PL_ErrorParsingCmdParamNameMsg:
                        MOVLW   HIGH    ErrorParsingCommandParameterMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ErrorParsingCommandParameterMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PL_EqualSignExpectedErrorMessage:
                        MOVLW   HIGH    EqualSignExpectedErrorMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     EqualSignExpectedErrorMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PL_SpaceExpectedErrorMessage:
                        MOVLW   HIGH    SpaceExpectedErrorMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SpaceExpectedErrorMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
CMD_DisplayCRLF:
                MOVLW   CR
                CALL    CMD_SendChar
                MOVLW   LF
                GOTO    CMD_SendChar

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
                        MOVLW   LOW     DeviceConfigParamTable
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
;                MOVFF   TABLAT,iEE_AddressH     ; EE_AddressH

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
#if 0
; get next string number (if wildcards used)
GetParameterNumberNext:
                        RETURN
#endif

;--------------------------------------------------------------------
; in: EE_AddressL
; in: ParameterType
; prints parameter value (from EEPROM) on terminal
PrintParameterProperties:
                        MOVFF   ParameterType,temp
;x                      SWAPF   temp,f
;x                      MOVLW   0x07
;x                      ANDWF   temp,f

                        MOVLW   TYPE_BOOLEAN
                        SUBWF   temp,w
                        BZ      PrintTermParamBoolean
                        MOVLW   TYPE_BYTE
                        SUBWF   temp,w
                        BZ      PrintTermParamByte
                        MOVLW   TYPE_WORD
                        SUBWF   temp,w
                        BZ      PrintTermParamWord
                        MOVLW   TYPE_STRING
                        SUBWF   temp,w
                        BZ      PrintTermParamString
                        BRA     PrintTermParamRetErr
; not currently implemented
PrintTermParamBoolean:
                        CALL    IntEE_Read                      ;
                        CALL    CMD_DisplayHexValue     ; S1
                        BRA     PrintTermParamRet
PrintTermParamByte:
                        CALL    IntEE_Read                      ;
                        CALL    CMD_DisplayHexValue     ; S1
                        BRA     PrintTermParamRet
; not currently implemented
PrintTermParamWord:
                        BRA     PrintTermParamRet
PrintTermParamString:
; prevent infinite loop when 0x00 (end-of-string) not found
                        MOVLW   0xFF
                        MOVWF   ParameterLength
PrintTermParamString01:
                        CALL    IntEE_Read                      ;
                        BZ      PrintTermParamString02
                        CALL    CMD_SendChar            ; T_
                        CALL    IncIntEE_Address
                        DECF    ParameterLength,f
                        BTFSS   STATUS,Z
                        BRA     PrintTermParamString01
                        MOVLW   _TooLongParameterError
                        CALL    CriticalErrorReboot
                        BRA     PrintTermParamRetErr
PrintTermParamString02:
                        BRA     PrintTermParamRet
PrintTermParamRetErr:
PrintTermParamRet:
                        RETURN

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if OK
; in/out: Digit8
ParseParamDecimal8:
                        CALL    ConvertCharToDigit
                        BNZ      PNR_ParseParamDecimal8_Err
                        MOVWF   temp
; check range
                        MOVLW   D'9'+1
                        SUBWF   temp,w
                        BNC     PNR_ParseParamDecimal8_Nxt      ; temp<10 (0..9)
; range error
                        BRA     PNR_ParseParamDecimal8_Err
PNR_ParseParamDecimal8_Nxt:
; Param*=D'10'
                        MOVF    Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        MOVWF   Digit8
; + detected digit
                        ADDWF   temp,w
                        ADDWF   Digit8,f
; overflow check
                        BC      PNR_ParseParamDecimal8_Overflow
; OK
                        BSF     STATUS,Z
                        RETLW   0x00
PNR_ParseParamDecimal8_Overflow:
                        MOVLW   _PNR_ParseParamDecimal8_Overflow
                        CALL    CriticalErrorReboot
; clear result on error
                        CLRF    Digit8
                        BRA     PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
                        BCF     STATUS,Z
                        RETLW   0xFF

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

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:  w=0x00.. 0x09
; out: zero flag is set if OK
; used RAM: temp
; OK
ConvertCharToDigit:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BTFSS   STATUS,C
                        SUBLW   ('0'-1-('9'+1))
; C=0 if W='0'..'9'
                        BC      ConvertCharToDigitErr
                        MOVLW   '0'
                        SUBWF   temp,w
; result is SUCCESS
                        BSF     STATUS,Z
                        RETURN
ConvertCharToDigitErr:
; result is FAILURE
                        BCF     STATUS,Z
                        RETLW   0x00    ; return 0x00

;--------------------------------------------------------------------
; Print 'OK' message on terminal
PrintOkMessage:
                        MOVLW   HIGH    TerminalOkMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalOkMessage
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage        ; T

;--------------------------------------------------------------------
; Set Date
DateCommand:
                        CALL    CMD_DisplayCRLF

                        MOVLW   HIGH    CurrentDateMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     CurrentDateMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage        ; T
;
                        CALL    ReadCurrentDate
                        MOVF    Years,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   '-'
                        CALL    CMD_SendChar
                        MOVF    Months,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   '-'
                        CALL    CMD_SendChar
                        MOVF    Days,w
                        CALL    CMD_DisplayHexValue
                        CALL    CMD_DisplayCRLF


                        MOVLW   HIGH    EnterNewDateMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     EnterNewDateMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage        ; T

                        CALL    FlushSerialBuffer
; Read data from terminal
                        CALL    EnterTextToBuffer
; parse time and update RTC on success
                        CALL    ParseYYMMDD
                        BNZ     DateCommandErr
                        CALL    WriteNewDate
                        BRA     DateCommandRet
DateCommandErr:
                        MOVLW   HIGH    DateNotChangedMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DateNotChangedMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage        ; T

                        CALL    FlushSerialBuffer
                        BRA     DateCommandRet
DateCommandRet:
                        RETURN

;--------------------------------------------------------------------
; Set Time
TimeCommand:
                        CALL    CMD_DisplayCRLF

                        MOVLW   HIGH    CurrentTimeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     CurrentTimeMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage        ; T
;
                        CALL    ReadCurrentTime
                        MOVF    Hours,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    Minutes,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        MOVF    Seconds,w
                        CALL    CMD_DisplayHexValue
                        CALL    CMD_DisplayCRLF


                        MOVLW   HIGH    EnterNewTimeMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     EnterNewTimeMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage        ; T

                        CALL    FlushSerialBuffer
; Read data from terminal
                        CALL    EnterTextToBuffer
; parse time and update RTC on success
                        CALL    ParseHHMMSS
                        BNZ     TimeCommandErr
                        CALL    WriteNewTime
                        BRA     TimeCommandRet
TimeCommandErr:
                        MOVLW   HIGH    TimeNotChangedMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TimeNotChangedMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage        ; T

                        CALL    FlushSerialBuffer
                        BRA     TimeCommandRet
TimeCommandRet:
                        RETURN

;--------------------------------------------------------------------
EnterTextToBuffer:
                        CALL    CMD_ReaderInit
ETB1_02:
                CALL    RX_TX

                        CALL    RX_QueueStatusEmpty
                        BZ      ETB1_02t               ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                MOVWF   CMD_TempChar
                        SUBLW   CR
                BZ      ETB1_02n        ; <CR> - finished
; check for <BS>
                MOVLW   BS
                SUBWF   CMD_TempChar,w
                BTFSC   STATUS,Z
                BRA     ETB_BS

                MOVF    CMD_TempChar,w
                        SUBLW   ESC
                        BZ      ETB1_02_NC  ; ESC
; check buffer free space
#if (HIGH _CommandStringBufferLength)>0x00
        ERROR "Value is too high"
#endif

; check if char is one of the allowed symbols
                MOVF    CMD_TempChar,w
                CALL    CheckCharValidity
                BNZ     ETB1_02       ; ignore unsupported char

                RCALL   ETB_CalcPos

                MOVF    CMD_TempChar,w
                MOVWF   INDF1
                INCF    CMD_RDR_ByteCounter,f
; display character
                CALL    CMD_ReaderSendChar

                BRA     ETB1_02

ETB1_02t:
                        BRA     ETB1_02     ; continue
; timeout
                        BRA     ETB1_02_NC       ; Term1_02n
; EXIT
ETB1_02_NC:
                        RETLW   ESC
; <CR>
ETB1_02n:
                        RCALL   ETB_CalcPos
                        MOVLW   0x00            ; terminate string
                        MOVWF   INDF1
                        RETLW   CR
ETB_BS:
                MOVF    CMD_RDR_ByteCounter,w
                BZ      ETB_BS1
                DECF    CMD_RDR_ByteCounter,f
; delete char on "terminal"
                MOVLW   BS
                CALL    CMD_ReaderSendChar
                MOVLW   ' '
                CALL    CMD_ReaderSendChar
                MOVLW   BS
                CALL    CMD_ReaderSendChar
ETB_BS1:
                BRA     ETB1_02

;--------------------------------------------------------------------
ETB_CalcPos:
                MOVLW   LOW     _CommandStringBufferLength
                SUBWF   CMD_RDR_ByteCounter,w
                BC      ETB1_02t                ; ProcOverflow
; free space available, place current char to buffer
                LFSR    FSR1,CommandStringBuffer
                MOVF    CMD_RDR_ByteCounter,w
                ADDWF   FSR1L,f
                MOVLW   0x00
                ADDWFC  FSR1H,f
                RETURN

;--------------------------------------------------------------------
; in: CommandStringBuffer - zero-terminated string (expected HH:MM:SS)
; out: NewTimeHH, NewTimeMM, NewTimeSS (BCD)
; out: zero flag is set if success
ParseHHMMSS:
                        LFSR    FSR1,CommandStringBuffer
                        MOVF    INDF1,w
                        BZ      ParseHHMMSS_Err         ; empty string
; HH
                        MOVF    INDF1,w
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; H (high)
                        BNZ     ParseHHMMSS_Err
                SWAPF   Digit8,w
                ANDLW   0xF0
                MOVWF   NewTimeHH
                        MOVF    PREINC1,w
                        BZ      ParseHHMMSS_Err         ; empty string
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; H (low)
                        BNZ     ParseHHMMSS_Err
                MOVF    Digit8,w
                ANDLW   0x0F
                IORWF   NewTimeHH,f
; expect ':'
                        MOVF    PREINC1,w
                        BZ      ParseHHMMSS_Err         ; empty string
                        SUBLW   ':'
                        BNZ     ParseHHMMSS_Err         ; wring delimeter
; MM
                        MOVF    PREINC1,w
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; M (high)
                        BNZ     ParseHHMMSS_Err
                SWAPF   Digit8,w
                ANDLW   0xF0
                MOVWF   NewTimeMM
                        MOVF    PREINC1,w
                        BZ      ParseHHMMSS_Err         ; empty string
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; M (low)
                        BNZ     ParseHHMMSS_Err
                MOVF    Digit8,w
                ANDLW   0x0F
                IORWF   NewTimeMM,f
; expect ':'
                        MOVF    PREINC1,w
                        BZ      ParseHHMMSS_Err         ; empty string
                        SUBLW   ':'
                        BNZ     ParseHHMMSS_Err         ; wrong delimeter

; SS
                        MOVF    PREINC1,w
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; S (high)
                        BNZ     ParseHHMMSS_Err
                SWAPF   Digit8,w
                ANDLW   0xF0
                MOVWF   NewTimeSS
                        MOVF    PREINC1,w
                        BZ      ParseHHMMSS_Err         ; empty string
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; S (low)
                        BNZ     ParseHHMMSS_Err
                MOVF    Digit8,w
                ANDLW   0x0F
                IORWF   NewTimeSS,f
; expect 0x00
                        MOVF    PREINC1,w
                        BZ      ParseHHMMSS_Ok          ; success
                        BRA     ParseHHMMSS_Err
ParseHHMMSS_Ok:
                        BSF     STATUS,Z
                        RETLW   0x00
ParseHHMMSS_Err:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; in: NewTimeHH, NewTimeMM, NewTimeSS (BCD)
WriteNewTime:
                        MOVF    NewTimeHH,w
                        CALL    SetPCF_Hours
                        MOVF    NewTimeMM,w
                        CALL    SetPCF_Minutes
                        MOVF    NewTimeSS,w
                        CALL    SetPCF_Seconds
                        RETURN

;--------------------------------------------------------------------
; in: CommandStringBuffer - zero-terminated string (expected HH:MM:SS)
; out: NewDateYY, NewDateMM, NewDateDD (BCD)
; out: zero flag is set if success
ParseYYMMDD:
                        LFSR    FSR1,CommandStringBuffer
                        MOVF    INDF1,w
                        BZ      ParseYYMMDD_Err         ; empty string
; HH
                        MOVF    INDF1,w
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; H (high)
                        BNZ     ParseYYMMDD_Err
                SWAPF   Digit8,w
                ANDLW   0xF0
                MOVWF   NewDateYY
                        MOVF    PREINC1,w
                        BZ      ParseYYMMDD_Err         ; empty string
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; H (low)
                        BNZ     ParseYYMMDD_Err
                MOVF    Digit8,w
                ANDLW   0x0F
                IORWF   NewDateYY,f
; expect '-'
                        MOVF    PREINC1,w
                        BZ      ParseYYMMDD_Err         ; empty string
                        SUBLW   '-'
                        BNZ     ParseYYMMDD_Err         ; wring delimeter
; MM
                        MOVF    PREINC1,w
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; M (high)
                        BNZ     ParseYYMMDD_Err
                SWAPF   Digit8,w
                ANDLW   0xF0
                MOVWF   NewDateMM
                        MOVF    PREINC1,w
                        BZ      ParseYYMMDD_Err         ; empty string
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; M (low)
                        BNZ     ParseYYMMDD_Err
                MOVF    Digit8,w
                ANDLW   0x0F
                IORWF   NewDateMM,f
; expect '-'
                        MOVF    PREINC1,w
                        BZ      ParseYYMMDD_Err         ; empty string
                        SUBLW   '-'
                        BNZ     ParseYYMMDD_Err         ; wrong delimeter

; SS
                        MOVF    PREINC1,w
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; S (high)
                        BNZ     ParseYYMMDD_Err
                SWAPF   Digit8,w
                ANDLW   0xF0
                MOVWF   NewDateDD
                        MOVF    PREINC1,w
                        BZ      ParseYYMMDD_Err         ; empty string
                        CLRF    Digit8
                        CALL    ParseParamDecimal8      ; S (low)
                        BNZ     ParseYYMMDD_Err
                MOVF    Digit8,w
                ANDLW   0x0F
                IORWF   NewDateDD,f
; expect 0x00
                        MOVF    PREINC1,w
                        BZ      ParseYYMMDD_Ok          ; success
                        BRA     ParseYYMMDD_Err
ParseYYMMDD_Ok:
                        BSF     STATUS,Z
                        RETLW   0x00
ParseYYMMDD_Err:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; in: NewDateYY, NewDateMM, NewDateDD (BCD)
WriteNewDate:
                        MOVF    NewDateYY,w
                        CALL    SetPCF_Years
                        MOVF    NewDateMM,w
                        CALL    SetPCF_Months
                        MOVF    NewDateDD,w
                        CALL    SetPCF_Days
                        RETURN

;--------------------------------------------------------------------
TimeTestCommand:
                        CALL    InitSerial
TimeTestCommandLoop:
                        CALL    ReadCurrentTime

                        CALL    DisplayCurrentTime
                        CALL    CMD_DisplayCRLF

                        CALL    FlushSerialBufferESC
                        BZ      TimeTestCommandExit

                        BRA     TimeTestCommandLoop
TimeTestCommandExit:
                        RETURN

;--------------------------------------------------------------------
SensorTestCommand:
                        CALL    InitSerial
                        CALL    CMD_DisplayCRLF
SensorTestCommandLoop:
                        CALL    DisplayTemperature

                        CALL    FlushSerialBufferESC
                        BZ      SensorTestCommandExit

                        BRA     SensorTestCommandLoop
SensorTestCommandExit:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ESC pressed
FlushSerialBufferESC:
; clear RX queue
FlushSerialBufferESC_01:
                CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      FlushSerialBufferESC_02  ; empty
                CALL    GetByteFromRX_Queue
                MOVWF   temp
                SUBLW   ESC
                BZ      FlushSerialBufferESC_Ok
;                MOVF    temp,w
;                CALL    PutByteToTX_Queue
                BRA     FlushSerialBufferESC_01
FlushSerialBufferESC_02:
; clear TX queue
                CALL    TX_QueueStatusEmpty
                BZ      FlushSerialBufferESC_03  ; empty
                BRA     FlushSerialBufferESC_01
FlushSerialBufferESC_03:
                BCF     STATUS,Z
                RETLW   0xFF
FlushSerialBufferESC_Ok:
                BSF     STATUS,Z
                RETLW   0x00
;--------------------------------------------------------------------
TerminalOkMessage:
                        DB      CR,LF
                        DB      'O','k'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Device terminal commands
#define SIZEOF_WORD     2
DeviceCommandsTable:
_ShowNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show
_SetNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Set
_RebootNum              EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Reboot
_VerNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Ver
_HelpNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Help
_QuestionNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _QuestionData
_DateNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Date
_TimeNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Time
_TimeTestNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _TimeTest
_SensorTestNum          EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SensorTest
_EE_ReadNum             EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _EE_Read
_EE_ClearNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _EE_Clear
_ExitNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Exit
; End of table
                        DW      0x0000

;--------------------------------------------------------------------
_Show:
                        DB      's','h'
                        DB      'o','w'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Set:
                        DB      's','e'
                        DB      't',0x00

;--------------------------------------------------------------------
_Reboot:
                        DB      'R','E'
                        DB      'B','O'
                        DB      'O','T'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Ver:
                        DB      'v','e'
                        DB      'r',0x00

;--------------------------------------------------------------------
_Help:
                        DB      'h','e'
                        DB      'l','p'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_QuestionData:
                        DB      '?',0x00
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Date:
                        DB      'd','a'
                        DB      't','e'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Time:
                        DB      't','i'
                        DB      'm','e'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_TimeTest:
                        DB      't','i'
                        DB      'm','e'
                        DB      't','e'
                        DB      's','t'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_SensorTest:
                        DB      's','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      't','e'
                        DB      's','t'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_EE_Read:
                        DB      'E','E'
                        DB      '_','R'
                        DB      'E','A'
                        DB      'D',0x00
                        DB      0x00,0x00
;--------------------------------------------------------------------
_EE_Clear:
                        DB      'E','E'
                        DB      '_','C'
                        DB      'L','E'
                        DB      'A','R'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Exit:
                        DB      'e','x'
                        DB      'i','t'
                        DB      0x00,0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
                        DB      CR,LF
                        DB      'U','n'
                        DB      'r','e'
                        DB      'c','o'
                        DB      'g','n'
                        DB      'i','z'
                        DB      'e','d'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
VersionMessage:
                        DB      CR,LF
                        DB      'L','o'
                        DB      'g','t'
                        DB      'e','r'
                        DB      'm',' '
                        DB      'v','.'
                        DB      VERSION_STRING01,VERSION_STRING02
                        DB      VERSION_STRING03,VERSION_STRING04
                        DB      VERSION_STRING05,VERSION_STRING06
                        DB      VERSION_STRING07,VERSION_STRING08
                        DB      VERSION_STRING09,VERSION_STRING10
                        DB      CR,LF
                        DB      0x00,0x00
;--------------------------------------------------------------------
ErrorParsingCommandParameterMsg:
                        DB      CR,LF
                        DB      'P','a'
                        DB      'r','a'
                        DB      'm','e'
                        DB      't','e'
                        DB      'r',' '
                        DB      'n','a'
                        DB      'm','e'
                        DB      ' ','i'
                        DB      's',' '
                        DB      'n','o'
                        DB      't',' '
                        DB      'r','e'
                        DB      'c','o'
                        DB      'g','n'
                        DB      'i','s'
                        DB      'e','d'
                        DB      ' ',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
EqualSignExpectedErrorMsg:
                        DB      CR,LF
                        DB      0x27,'='
                        DB      0x27,' '
                        DB      'e','x'
                        DB      'p','e'
                        DB      'c','t'
                        DB      'e','d'
                        DB      ' ',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
SpaceExpectedErrorMsg:
                        DB      CR,LF
                        DB      0x27,' '
                        DB      0x27,' '
                        DB      'e','x'
                        DB      'p','e'
                        DB      'c','t'
                        DB      'e','d'
                        DB      ' ',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DATA    "Command list: "
                        DB      CR,LF
                        DATA    "Set {parameter}={value} "
                        DB      CR,LF
                        DATA    "Show {parameter}"
                        DB      CR,LF
                        DATA    "Date"
                        DB      CR,LF
                        DATA    "Time"
                        DB      CR,LF
                        DATA    "EE_Read "
                        DB      CR,LF
                        DATA    "EE_Clear"
                        DB      CR,LF
                        DATA    "TimeTest"
                        DB      CR,LF
                        DATA    "SensorTest"
                        DB      CR,LF
                        DATA    "Reboot"
                        DB      CR,LF
                        DATA    "Exit"
                        DB      CR,LF
                        DATA    "Ver "
                        DB      CR,LF
                        DATA    "Help"
                        DB      CR,LF
                       DB      0x00,0x00

;--------------------------------------------------------------------
RebootingMessage:
                        DB      CR,LF
                        DB      'R','e'
                        DB      's','t'
                        DB      'a','r'
                        DB      't','i'
                        DB      'n','g'
                        DB      '.','.'
                        DB      '.',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
CurrentTimeMessage:
                        DB      'T','h'
                        DB      'e',' '
                        DB      'c','u'
                        DB      'r','r'
                        DB      'e','n'
                        DB      't',' '
                        DB      't','i'
                        DB      'm','e'
                        DB      ' ','i'
                        DB      's',':'
                        DB      ' ',0x00
;--------------------------------------------------------------------
EnterNewTimeMessage:
                        DB      'E','n'
                        DB      't','e'
                        DB      'r',' '
                        DB      't','h'
                        DB      'e',' '
                        DB      'n','e'
                        DB      'w',' '
                        DB      't','i'
                        DB      'm','e'
                        DB      ':',' '
                        DB      '(','h'
                        DB      'h',':'
                        DB      'm','m'
                        DB      ':','s'
                        DB      's',')'
                        DB      ' ',0x00
;--------------------------------------------------------------------
TimeNotChangedMessage:
                        DB      CR,LF
                        DB      'T','i'
                        DB      'm','e'
                        DB      ' ','n'
                        DB      'o','t'
                        DB      ' ','c'
                        DB      'h','a'
                        DB      'n','g'
                        DB      'e','d'
                        DB      '!',0x00

;--------------------------------------------------------------------
CurrentDateMessage:
                        DB      'T','h'
                        DB      'e',' '
                        DB      'c','u'
                        DB      'r','r'
                        DB      'e','n'
                        DB      't',' '
                        DB      'd','a'
                        DB      't','e'
                        DB      ' ','i'
                        DB      's',':'
                        DB      ' ',0x00
;--------------------------------------------------------------------
EnterNewDateMessage:
                        DB      'E','n'
                        DB      't','e'
                        DB      'r',' '
                        DB      't','h'
                        DB      'e',' '
                        DB      'n','e'
                        DB      'w',' '
                        DB      'd','a'
                        DB      't','e'
                        DB      ':',' '
                        DB      '(','y'
                        DB      'y','-'
                        DB      'm','m'
                        DB      '-','d'
                        DB      'd',')'
                        DB      ' ',0x00
;--------------------------------------------------------------------
DateNotChangedMessage:
                        DB      CR,LF
                        DB      'D','a'
                        DB      't','e'
                        DB      ' ','n'
                        DB      'o','t'
                        DB      ' ','c'
                        DB      'h','a'
                        DB      'n','g'
                        DB      'e','d'
                        DB      '!',0x00

;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam, Length of param
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
                        DW      _DEVICE_ID                        ; S
                        DW      _EEi_DEVICE_ID    ;
                        DW      (TYPE_STRING<<8)|_EEi_DEVICE_ID_Length  ; type & length

;                        DW      _SERIAL_NUMBER                  ; S
;                        DW      _EEi_SERIAL_NUMBER      ;
;                        DW      (TYPE_STRING<<8)|_EEi_SERIAL_NUMBER_Length   ; type & length

;                        DW      _SENSOR_ID13                    ; S
;                        DW      _EEi_SENSOR_ID13        ;
;                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

; SENSOR_RESPONSEnn
;                        DW      _SENSOR_RESPONSE01      ; Byte
;                        DW      _EEi_SENSOR_RESPONSE01  ;
;                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

; end of parameters
                        DW      0x0000
                        DW      0x0000

                        DW      0x0000
;--------------------------------------------------------------------
_DEVICE_ID:
                        DB      'D','E'
                        DB      'V','I'
                        DB      'C','E'
                        DB      '_','I'
                        DB      'D',0x00
