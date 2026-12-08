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

#if 0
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
; Device terminal commands
#define SIZEOF_WORD     2
DeviceCommandsTable:
_ShowNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Show
_SetNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Set
_RebootNum                      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Reboot
_VerNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Ver
_HelpNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Help
_QuestionNum    EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _QuestionData
_SetDefaultsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Set_Defaults
_ClearErrorsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Clear_Errors
_LoopbackTestNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Loopback_Test
_RelayTestNum           EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Relay_Test
_RAM_TestNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _RAM_Test
_InputsTestNum          EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Inputs_Test
_ModemTestNum           EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _Modem_Test
_SetSystemPasswordNum           EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _SET_SYSTEM_PASSWORD
_SetConfigPasswordNum           EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                                DW      _SET_CONFIG_PASSWORD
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
_Set_Defaults:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'D','E'
                        DB      'F','A'
                        DB      'U','L'
                        DB      'T','S'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Relay_Test:
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','_'
                        DB      'T','E'
                        DB      'S','T'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_RAM_Test:
                        DB      'R','A'
                        DB      'M','_'
                        DB      'T','E'
                        DB      'S','T'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Inputs_Test:
                        DB      'I','N'
                        DB      'P','U'
                        DB      'T','S'
                        DB      '_','T'
                        DB      'E','S'
                        DB      'T',0x00

;--------------------------------------------------------------------
_Clear_Errors:
                        DB      'C','L'
                        DB      'E','A'
                        DB      'R','_'
                        DB      'E','R'
                        DB      'R','O'
                        DB      'R','S'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Modem_Test:
                        DB      'M','O'
                        DB      'D','E'
                        DB      'M','_'
                        DB      'T','E'
                        DB      'S','T'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Loopback_Test:
                        DB      'L','O'
                        DB      'O','P'
                        DB      'B','A'
                        DB      'C','K'
                        DB      '_','T'
                        DB      'E','S'
                        DB      'T',0x00

;--------------------------------------------------------------------
_SET_SYSTEM_PASSWORD:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'S','Y'
                        DB      'S','T'
                        DB      'E','M'
                        DB      '_','P'
                        DB      'A','S'
                        DB      'S','W'
                        DB      'O','R'
                        DB      'D',0x00

;--------------------------------------------------------------------
_SET_CONFIG_PASSWORD:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'C','O'
                        DB      'N','F'
                        DB      'I','G'
                        DB      '_','P'
                        DB      'A','S'
                        DB      'S','W'
                        DB      'O','R'
                        DB      'D',0x00

;--------------------------------------------------------------------
_QuestionData           DB      '?',0x00

;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam (bits 6..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
                        DW      _SITE_ID                        ; S
                        DW      _EEi_SITE_ID    ;
                        DW      (TYPE_STRING<<8)|_EEi_SITE_ID_Length  ; type & length

                        DW      _SERIAL_NUMBER                  ; S
                        DW      _EEi_SERIAL_NUMBER      ;
                        DW      (TYPE_STRING<<8)|_EEi_SERIAL_NUMBER_Length   ; type & length

                        DW      _DIALOUT_RETRIES        ; Byte
                        DW      _EEi_DIALOUT_RETRIES    ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

;                       DW      _CONFIG_PASSWORD        ; String
;                       DW      _EEi_CONFIG_PASSWORD    ; 
;                       DW      (TYPE_STRING<<8)|D'8'   ; type & length

;                       DW      _SYSTEM_PASSWORD        ; String
;                       DW      _EEi_SYSTEM_PASSWORD    ; 
;                       DW      (TYPE_STRING<<8)|D'7'   ; type & length

                        DW      _MODEM_INIT_STRING      ; String
                        DW      _EEi_MODEM_INIT_STRING  ; 
                        DW      (TYPE_STRING<<8)|D'8'   ; type & length

                        DW      _DIALOUT_STRING         ; String
                        DW      _EEi_DIALOUT_STRING     ; 
                        DW      (TYPE_STRING<<8)|D'8'   ; type & length

                        DW      _PASSWORD_TO_SEB        ; String
                        DW      _EEi_PASSWORD_TO_SEB    ; 
                        DW      (TYPE_STRING<<8)|D'8'   ; type & length

                        DW      _PASSWORD_FROM_SEB      ; String
                        DW      _EEi_PASSWORD_FROM_SEB  ; 
                        DW      (TYPE_STRING<<8)|D'8'   ; type & length

                        DW      _COM1_NAME                      ; S
                        DW      _EEi_COM1_NAME  ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _COM2_NAME                      ; S
                        DW      _EEi_COM1_NAME  ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _COM1_MODE      ; Byte
                        DW      _EEi_COM1_MODE  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _COM2_MODE      ; Byte
                        DW      _EEi_COM2_MODE  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_ID01                    ; S
                        DW      _EEi_SENSOR_ID01        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID02                    ; S
                        DW      _EEi_SENSOR_ID02        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID03                    ; S
                        DW      _EEi_SENSOR_ID03        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID04                    ; S
                        DW      _EEi_SENSOR_ID04        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID05                    ; S
                        DW      _EEi_SENSOR_ID05        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID06                    ; S
                        DW      _EEi_SENSOR_ID06        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID07                    ; S
                        DW      _EEi_SENSOR_ID07        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID08                    ; S
                        DW      _EEi_SENSOR_ID08        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID09                    ; S
                        DW      _EEi_SENSOR_ID09        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID10                    ; S
                        DW      _EEi_SENSOR_ID10        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID11                    ; S
                        DW      _EEi_SENSOR_ID11        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID12                    ; S
                        DW      _EEi_SENSOR_ID12        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID13                    ; S
                        DW      _EEi_SENSOR_ID13        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID14                    ; S
                        DW      _EEi_SENSOR_ID14        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID15                    ; S
                        DW      _EEi_SENSOR_ID15        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID16                    ; S
                        DW      _EEi_SENSOR_ID16        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID17                    ; S
                        DW      _EEi_SENSOR_ID17        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID18                    ; S
                        DW      _EEi_SENSOR_ID18        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID19                    ; S
                        DW      _EEi_SENSOR_ID19        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID20                    ; S
                        DW      _EEi_SENSOR_ID20        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID21                    ; S
                        DW      _EEi_SENSOR_ID21        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID22                    ; S
                        DW      _EEi_SENSOR_ID22        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID23                    ; S
                        DW      _EEi_SENSOR_ID23        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID24                    ; S
                        DW      _EEi_SENSOR_ID24        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID25                    ; S
                        DW      _EEi_SENSOR_ID25        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID26                    ; S
                        DW      _EEi_SENSOR_ID26        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID27                    ; S
                        DW      _EEi_SENSOR_ID27        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID28                    ; S
                        DW      _EEi_SENSOR_ID28        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID29                    ; S
                        DW      _EEi_SENSOR_ID29        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID30                    ; S
                        DW      _EEi_SENSOR_ID30        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID31                    ; S
                        DW      _EEi_SENSOR_ID31        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID32                    ; S
                        DW      _EEi_SENSOR_ID32        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

; SENSOR_RESPONSEnn
                        DW      _SENSOR_RESPONSE01      ; Byte
                        DW      _EEi_SENSOR_RESPONSE01  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE02      ; Byte
                        DW      _EEi_SENSOR_RESPONSE02  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE03      ; Byte
                        DW      _EEi_SENSOR_RESPONSE03  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE04      ; Byte
                        DW      _EEi_SENSOR_RESPONSE04  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE05      ; Byte
                        DW      _EEi_SENSOR_RESPONSE05  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE06      ; Byte
                        DW      _EEi_SENSOR_RESPONSE06  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE07      ; Byte
                        DW      _EEi_SENSOR_RESPONSE07  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE08      ; Byte
                        DW      _EEi_SENSOR_RESPONSE08  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE09      ; Byte
                        DW      _EEi_SENSOR_RESPONSE09  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE10      ; Byte
                        DW      _EEi_SENSOR_RESPONSE10  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE11      ; Byte
                        DW      _EEi_SENSOR_RESPONSE11  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE12      ; Byte
                        DW      _EEi_SENSOR_RESPONSE12  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE13      ; Byte
                        DW      _EEi_SENSOR_RESPONSE13  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE14      ; Byte
                        DW      _EEi_SENSOR_RESPONSE14  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE15      ; Byte
                        DW      _EEi_SENSOR_RESPONSE15  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE16      ; Byte
                        DW      _EEi_SENSOR_RESPONSE16  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE17      ; Byte
                        DW      _EEi_SENSOR_RESPONSE17  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE18      ; Byte
                        DW      _EEi_SENSOR_RESPONSE18  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE19      ; Byte
                        DW      _EEi_SENSOR_RESPONSE19  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE20      ; Byte
                        DW      _EEi_SENSOR_RESPONSE20  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE21      ; Byte
                        DW      _EEi_SENSOR_RESPONSE21  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE22      ; Byte
                        DW      _EEi_SENSOR_RESPONSE22  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE23      ; Byte
                        DW      _EEi_SENSOR_RESPONSE23  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE24      ; Byte
                        DW      _EEi_SENSOR_RESPONSE24  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE25      ; Byte
                        DW      _EEi_SENSOR_RESPONSE25  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE26      ; Byte
                        DW      _EEi_SENSOR_RESPONSE26  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE27      ; Byte
                        DW      _EEi_SENSOR_RESPONSE27  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE28      ; Byte
                        DW      _EEi_SENSOR_RESPONSE28  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE29      ; Byte
                        DW      _EEi_SENSOR_RESPONSE29  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE30      ; Byte
                        DW      _EEi_SENSOR_RESPONSE30  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE31      ; Byte
                        DW      _EEi_SENSOR_RESPONSE31  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_RESPONSE32      ; Byte
                        DW      _EEi_SENSOR_RESPONSE32  ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

;
                        DW      _COM1_RESPONSE  ; Byte
                        DW      _EEi_COM1_RESPONSE      ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _COM2_RESPONSE  ; Byte
                        DW      _EEi_COM2_RESPONSE      ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length
; end of parameters
                        DW      0x0000
                        DW      0x0000

                        DW      0x0000
;--------------------------------------------------------------------
_SITE_ID:
                        DB      'S','I'
                        DB      'T','E'
                        DB      '_','I'
                        DB      'D',0x00
_SERIAL_NUMBER:
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '_','N'
                        DB      'U','M'
                        DB      'B','E'
                        DB      'R',0x00
_DIALOUT_RETRIES:
                        DB      'D','I'
                        DB      'A','L'
                        DB      'O','U'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'T','R'
                        DB      'I','E'
                        DB      'S',0x00
_CONFIG_PASSWORD:
                        DB      'C','O'
                        DB      'N','F'
                        DB      'I','G'
                        DB      '_','P'
                        DB      'A','S'
                        DB      'S','W'
                        DB      'O','R'
                        DB      'D',0x00
_SYSTEM_PASSWORD:
                        DB      'S','Y'
                        DB      'S','T'
                        DB      'E','M'
                        DB      '_','P'
                        DB      'A','S'
                        DB      'S','W'
                        DB      'O','R'
                        DB      'D',0x00
_COM1_NAME:
                        DB      'C','O'
                        DB      'M','1'
                        DB      '_','N'
                        DB      'A','M'
                        DB      'E',0x00
_COM2_NAME:
                        DB      'C','O'
                        DB      'M','1'
                        DB      '_','N'
                        DB      'A','M'
                        DB      'E',0x00
_COM1_MODE:
                        DB      'C','O'
                        DB      'M','1'
                        DB      '_','M'
                        DB      'O','D'
                        DB      'E',0x00
_COM2_MODE:
                        DB      'C','O'
                        DB      'M','2'
                        DB      '_','M'
                        DB      'O','D'
                        DB      'E',0x00
_SENSOR_ID01:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '1',0x00
_SENSOR_ID02:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '2',0x00
_SENSOR_ID03:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '3',0x00
_SENSOR_ID04:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '4',0x00
_SENSOR_ID05:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '5',0x00
_SENSOR_ID06:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '6',0x00
_SENSOR_ID07:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '7',0x00
_SENSOR_ID08:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '8',0x00
_SENSOR_ID09:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','0'
                        DB      '9',0x00
_SENSOR_ID10:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '0',0x00
_SENSOR_ID11:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '1',0x00
_SENSOR_ID12:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '2',0x00
_SENSOR_ID13:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '3',0x00
_SENSOR_ID14:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '4',0x00
_SENSOR_ID15:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '5',0x00
_SENSOR_ID16:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '6',0x00
_SENSOR_ID17:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '7',0x00
_SENSOR_ID18:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '8',0x00
_SENSOR_ID19:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','1'
                        DB      '9',0x00
_SENSOR_ID20:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '0',0x00
_SENSOR_ID21:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '1',0x00
_SENSOR_ID22:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '2',0x00
_SENSOR_ID23:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '3',0x00
_SENSOR_ID24:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '4',0x00
_SENSOR_ID25:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '5',0x00
_SENSOR_ID26:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '6',0x00
_SENSOR_ID27:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '7',0x00
_SENSOR_ID28:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '8',0x00
_SENSOR_ID29:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','2'
                        DB      '9',0x00
_SENSOR_ID30:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','3'
                        DB      '0',0x00
_SENSOR_ID31:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','3'
                        DB      '1',0x00
_SENSOR_ID32:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','I'
                        DB      'D','3'
                        DB      '2',0x00
_SENSOR_RESPONSE01:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '1',0x00
_SENSOR_RESPONSE02:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '2',0x00
_SENSOR_RESPONSE03:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '3',0x00
_SENSOR_RESPONSE04:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '4',0x00
_SENSOR_RESPONSE05:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '5',0x00
_SENSOR_RESPONSE06:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '6',0x00
_SENSOR_RESPONSE07:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '7',0x00
_SENSOR_RESPONSE08:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '8',0x00
_SENSOR_RESPONSE09:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','0'
                        DB      '9',0x00
_SENSOR_RESPONSE10:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '0',0x00
_SENSOR_RESPONSE11:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '1',0x00
_SENSOR_RESPONSE12:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '2',0x00
_SENSOR_RESPONSE13:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '3',0x00
_SENSOR_RESPONSE14:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '4',0x00
_SENSOR_RESPONSE15:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '5',0x00
_SENSOR_RESPONSE16:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '6',0x00
_SENSOR_RESPONSE17:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '7',0x00
_SENSOR_RESPONSE18:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '8',0x00
_SENSOR_RESPONSE19:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','1'
                        DB      '9',0x00
_SENSOR_RESPONSE20:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '0',0x00
_SENSOR_RESPONSE21:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '1',0x00
_SENSOR_RESPONSE22:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '2',0x00
_SENSOR_RESPONSE23:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '3',0x00
_SENSOR_RESPONSE24:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '4',0x00
_SENSOR_RESPONSE25:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '5',0x00
_SENSOR_RESPONSE26:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '6',0x00
_SENSOR_RESPONSE27:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '7',0x00
_SENSOR_RESPONSE28:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '8',0x00
_SENSOR_RESPONSE29:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','2'
                        DB      '9',0x00
_SENSOR_RESPONSE30:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','3'
                        DB      '0',0x00
_SENSOR_RESPONSE31:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','3'
                        DB      '1',0x00
_SENSOR_RESPONSE32:
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E','3'
                        DB      '2',0x00
_COM1_RESPONSE:
                        DB      'C','O'
                        DB      'M','1'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E',0x00
_COM2_RESPONSE:
                        DB      'C','O'
                        DB      'M','1'
                        DB      '_','R'
                        DB      'E','S'
                        DB      'P','O'
                        DB      'N','S'
                        DB      'E',0x00
_MODEM_INIT_STRING:
                        DB      'M','O'
                        DB      'D','E'
                        DB      'M','_'
                        DB      'I','N'
                        DB      'I','T'
                        DB      '_','S'
                        DB      'T','R'
                        DB      'I','N'
                        DB      'G',0x00
_DIALOUT_STRING:
                        DB      'D','I'
                        DB      'A','L'
                        DB      'O','U'
                        DB      'T','_'
                        DB      'S','T'
                        DB      'R','I'
                        DB      'N','G'
                        DB      0x00,0x00
_PASSWORD_TO_SEB:
                        DB      'P','A'
                        DB      'S','S'
                        DB      'W','O'
                        DB      'R','D'
                        DB      '_','T'
                        DB      'O','_'
                        DB      'S','E'
                        DB      'B',0x00
_PASSWORD_FROM_SEB:
                        DB      'P','A'
                        DB      'S','S'
                        DB      'W','O'
                        DB      'R','D'
                        DB      '_','F'
                        DB      'R','O'
                        DB      'M','_'
                        DB      'S','E'
                        DB      'B',0x00
#endif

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
