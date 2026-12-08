;--------------------------------------------------------------------
; Command runner for PBXXFR1 (local mode - on Serial port)
; in: CommandStringBuffer - command to run
; 
; used routines:
; CMD_SendChar
; CMD_DisplayMessage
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
                        MOVLW   _TestNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_004a
                        CALL    Test
                        BRA     CMD_RL_Ret
CMD_RL_004a:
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
                BNZ             CMD_RL_x004a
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
        CALL    CMD_DisplayHexValue
#endif
                CALL    ParseTermParam
                BNZ     CMD_RL_x004d                  ; error
#endif
#if 0
; for testing only
        MOVFF   iEE_AddressH,WREG
        CALL    CMD_DisplayHexValue
        MOVFF   iEE_AddressL,WREG
        CALL    CMD_DisplayHexValue
        MOVFF   ParameterType,WREG
        CALL    CMD_DisplayHexValue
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
                        MOVLW   _RecordNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_008
                        CALL    RecordCommand
                        BRA     CMD_RL_Ret
CMD_RL_008:
                        MOVLW   _PlayNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_009
                        CALL    PlayCommand
                        BRA     CMD_RL_Ret
CMD_RL_009:
                        MOVLW   _ExitNum
                        SUBWF   temp,w
                        BNZ     CMD_RL_012
; Display message
                        MOVLW   HIGH    RebootingMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     RebootingMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                        RESET
;                       BRA     CMD_RL_Ret
CMD_RL_012:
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
; Print 'OK' message on terminal
PrintOkMessage:
                        MOVLW   HIGH    TerminalOkMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalOkMessage
                        MOVWF   TBLPTRL
                        BRA     CMD_DisplayMessage        ; T
