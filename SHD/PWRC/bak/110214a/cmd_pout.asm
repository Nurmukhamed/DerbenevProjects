;--------------------------------------------------------------------
; Command parser
; in: CommandStringBuffer
; used routines:
; CMD_SendChar
; CMD_DisplayMessage
CMD_POUT:
; initialize
#if 0
                CALL    CMD_DisplayCRLF

; Display string
                        LFSR    FSR1,CommandStringBuffer
CMD_POUT_01:
                        MOVF    POSTINC1,w
                        BZ      CMD_POUT_01f
                        CALL    CMD_SendChar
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
                        CALL    CMD_DisplayMessage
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
			CALL	LED_Off
                        MOVLW   HIGH    HelpCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     HelpCommandMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_003:
                        MOVLW   _VerNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_004
; show version
                        MOVLW   HIGH    VersionMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     VersionMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_004:
#if 0
@@@                        MOVLW   _LoopbackTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_004a
                        CALL    IO_LoopbackTest
                        BRA     CMD_POUT_Ret
CMD_POUT_004a:
#endif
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
                MOVFF   iEE_AddressH,KeepEE_AddressH
                MOVFF   iEE_AddressL,KeepEE_AddressL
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
; for testing only
;        MOVF    temp,w
;        CALL    S1_DisplayHexValue
                CALL    ParseTermParam
                BNZ     CMD_POUT_x004_WrongParam        ; error
                CALL    VerifyParamValue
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
                        CALL    CMD_DisplayOkMessage    ;PrintOkMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_x004b: ; error parsing command parameter name
                        CALL    PO_ErrorParsingCmdParamNameMsg
                        GOTO    CMD_POUT_Ret
CMD_POUT_x004c: ; '=' symbol expected
                        CALL    PO_EqualSignExpectedErrorMessage
                        GOTO    CMD_POUT_Ret
CMD_POUT_x004a: ; space symbol expected
                        CALL    PO_SpaceExpectedErrorMessage
                        GOTO    CMD_POUT_Ret
CMD_POUT_x004_WrongParam: ; unrecognized parameter
                        CALL    PO_ErrorParsingCmdParamValueMsg
                        GOTO    CMD_POUT_Ret
CMD_POUT_005:
                        MOVLW   _ShowNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_006
; "show" command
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
                CALL    CMD_DisplayCRLF
                        MOVF    temp,w
                        CALL    PrintParameterProperties

                        BRA     CMD_POUT_Ret
CMD_POUT_005a: ; ' ' expected
                        CALL    PO_SpaceExpectedErrorMessage
                        BRA     CMD_POUT_Ret
CMD_POUT_005b: ; error parsing command parameter name
                        CALL    PO_ErrorParsingCmdParamNameMsg
                        BRA     CMD_POUT_Ret
CMD_POUT_006:
                        MOVLW   _ShowVoltageNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_007
                        CALL    TerminalShowVoltageCommand
                        BRA     CMD_POUT_Ret
CMD_POUT_007:
;                        MOVLW   _Show_SensorsNum
;                        SUBWF   temp,w
;                        BNZ     CMD_POUT_008
;                        CALL    TerminalShowSensorsCommand
;                        BRA     CMD_POUT_Ret
CMD_POUT_008:
                        MOVLW   _RebootNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_009
			CLRF	INTCON
                        RESET
CMD_POUT_009:
                        MOVLW   _TestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_010
                        CALL    TerminalTestCommand
                        BRA     CMD_POUT_Ret
CMD_POUT_010:
                        MOVLW   _K1_OnNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_011
                        CALL    K1_On
                        BRA     CMD_POUT_Ret
CMD_POUT_011:
                        MOVLW   _K1_OffNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_012
                        CALL    K1_Off
                        BRA     CMD_POUT_Ret
CMD_POUT_012:
                        MOVLW   _K2_OnNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_013
                        CALL    K2_On
                        BRA     CMD_POUT_Ret
CMD_POUT_013:
                        MOVLW   _K2_OffNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_014
                        CALL    K2_Off
                        BRA     CMD_POUT_Ret
CMD_POUT_014:
                        MOVLW   _K3_OnNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_015
                        CALL    K3_On
                        BRA     CMD_POUT_Ret
CMD_POUT_015:
                        MOVLW   _K3_OffNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_016
                        CALL    K3_Off
                        BRA     CMD_POUT_Ret
CMD_POUT_016:
                        MOVLW   _K4_OnNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_017
                        CALL    K4_On
                        BRA     CMD_POUT_Ret
CMD_POUT_017:
                        MOVLW   _K4_OffNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_018
                        CALL    K4_Off
                        BRA     CMD_POUT_Ret
CMD_POUT_018:
                        MOVLW   _K5_OnNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_019
                        CALL    K5_On
                        BRA     CMD_POUT_Ret
CMD_POUT_019:
                        MOVLW   _K5_OffNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_020
                        CALL    K5_Off
                        BRA     CMD_POUT_Ret
CMD_POUT_020:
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

;--------------------------------------------------------------------
PO_ErrorParsingCmdParamNameMsg:
                        MOVLW   HIGH    ErrorParsingCommandParameterMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ErrorParsingCommandParameterMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PO_ErrorParsingCmdParamValueMsg:
                        MOVLW   HIGH    ErrorParsingCmdParamValueMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ErrorParsingCmdParamValueMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PO_EqualSignExpectedErrorMessage:
                        MOVLW   HIGH    EqualSignExpectedErrorMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     EqualSignExpectedErrorMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PO_SpaceExpectedErrorMessage:
                        MOVLW   HIGH    SpaceExpectedErrorMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SpaceExpectedErrorMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PO_NotCompletedMessage:
                        MOVLW   HIGH    NotCompletedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     NotCompletedMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PO_DebugMessage:
                        MOVLW   HIGH    DebugMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DebugMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
PO_DebugMessageErr:
                        MOVLW   HIGH    DebugMsgErr
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DebugMsgErr
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
PO_BaudrateNotSupported:
                        MOVLW   HIGH    BaudrateNotSupportedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BaudrateNotSupportedMsg
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage
;--------------------------------------------------------------------
CMD_DisplayCRLF:
                MOVLW   CR
                CALL    CMD_SendChar
                MOVLW   LF
                GOTO    CMD_SendChar

;--------------------------------------------------------------------
CMD_DisplayOkMessage:
                        MOVLW   HIGH    TerminalOkMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalOkMessage
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
; in: KeepEE_AddressH, KeepEE_AddressL
VerifyParamValue:
; check if parameter address is  _EEi_SERIAL_BAUDRATE
                        MOVFF   KeepEE_AddressH,WREG
                        SUBLW   HIGH    _EEi_SERIAL_BAUDRATE
                        BNZ     VerifyParamValue02      ; try other parameter
                        MOVFF   KeepEE_AddressL,WREG
                        SUBLW   LOW     _EEi_SERIAL_BAUDRATE
                        BNZ     VerifyParamValue02      ; try other parameter
; parameter verified successfully
; $$$ verify value
;                        CALL    PO_DebugMessage         ; $$$ remove later

                        MOVLW   HIGH    _EEi_SERIAL_BAUDRATE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL_BAUDRATE
                        MOVWF   iEE_AddressL
                        CALL    VerifyBaudString
                        BNZ     VerifyParamValue01      ; if error
#if 1
                        MOVLW   HIGH    _EEi_SERIAL_SPBRG_H
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL_SPBRG_H
                        MOVWF   iEE_AddressL
                        MOVFF   SPBRG_ValueH,WREG
                        CALL    IntEE_Write

                        MOVLW   HIGH    _EEi_SERIAL_SPBRG_L
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL_SPBRG_L
                        MOVWF   iEE_AddressL
                        MOVFF   SPBRG_ValueL,WREG
                        CALL    IntEE_Write

                        CALL    CMD_DisplayCRLF
                        MOVFF   SPBRG_ValueH,WREG
                        CALL    CMD_DisplayHexValue
                        MOVFF   SPBRG_ValueL,WREG
                        CALL    CMD_DisplayHexValue
#endif

                        BRA     VerifyParamValueRet
VerifyParamValue01:
                        CALL    PO_BaudrateNotSupported
                        BRA     VerifyParamValueRet
VerifyParamValue02:
                        BRA     VerifyParamValueRet
VerifyParamValue03:
                        BRA     VerifyParamValueRet

VerifyParamValueRet:

                        RETURN

;--------------------------------------------------------------------
; in: iEE_AddressH, iEE_AddressL - EEPROM address of the string to verify
; out: SPBRG_ValueH, SPBRG_ValueL
; out: zero flag is set if OK
; mod: StringAddressH, StringAddressL
VerifyBaudString:
#if 1
; Read string to XmodemReadBuffer
; keep 
;                        MOVFF   StringAddressH,GPN_KeepFSR2H
;                        MOVFF   StringAddressL,GPN_KeepFSR2L

                        LFSR    FSR2,XmodemReadBuffer
;                        MOVFF   StringAddressH,iEE_AddressH
;                        MOVFF   StringAddressL,iEE_AddressL
                        CALL    IntEE_Read
                        MOVWF   INDF2
                        IORLW   0x00
                        BZ      VerifyBaudStringRetDefault      ; empty string
VerifyBaudString01:
                        CALL    IntEE_Read
                        MOVWF   INDF2
                        IORLW   0x00
                        BZ      VerifyBaudString01f             ; end-of-string, continue
                        MOVF    POSTINC2,w      ; dummy read
                        CALL    IncIntEE_Address
                        BRA     VerifyBaudString01
VerifyBaudString01f:
; String address
                        LFSR    FSR2,XmodemReadBuffer
; 
; Keep FSR2
;                        MOVFF   FSR2H,GPN_KeepFSR2H
;                        MOVFF   FSR2L,GPN_KeepFSR2L

                        CLRF    StringNumber
VerifyBaudStringNext00:
                        MOVLW   HIGH    BaudStringsTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BaudStringsTable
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

                        TBLRD   *+              ;
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ;
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH

; Get BAUD rate
                        TBLRD   *+              ;
                        MOVFF   TABLAT,SPBRG_ValueL
                        TBLRD   *+              ;
                        MOVFF   TABLAT,SPBRG_ValueH
; 
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; verify if end of table
                        MOVF    StringAddressL,w
                        IORWF   StringAddressH,w
                        BZ      VerifyBaudStringRetDefault      ; end of table
; test - get table data
VerifyBaudStringNext00a:
                        TBLRD   *+              ;
                        MOVF    TABLAT,w
                        CALL    ToUpper
                        MOVWF   TempChar        ; char from table
                        MOVF    POSTINC2,w
                        CALL    ToUpper
; @@@
                        MOVWF   temp
                        MOVF    temp,w          ; 0x00
                        BZ      VerifyBaudStringRetOkP        ; end of typed string
                        MOVF    temp,w
                        BRA     VerifyBaudStringNext00b
VerifyBaudStringRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
                        MOVF    TempChar,f
                        BZ      VerifyBaudStringRetOk
                        GOTO    VerifyBaudStringRetDefault
VerifyBaudStringNext00b:
; @@@
                        CPFSEQ  TempChar
                        BRA     VerifyBaudStringNext01
; current char verified ok
                        MOVF    TempChar,f
                        BZ      VerifyBaudStringRetOk
; continue to verify next char
                        BRA     VerifyBaudStringNext00a
; current string not verified, try next
VerifyBaudStringNext01:
                        INCF    StringNumber,f
                        BZ      VerifyBaudStringRetNone       ; overflow
; Restore FSR2
                        LFSR    FSR2,XmodemReadBuffer
;                        MOVFF   GPN_KeepFSR2H,FSR2H
;                        MOVFF   GPN_KeepFSR2L,FSR2L

                        BRA     VerifyBaudStringNext00        ; next string
VerifyBaudStringRetNone:
                        BRA     VerifyBaudStringRetDefault
VerifyBaudStringRetOk:
;                        MOVF    ParameterLength,w
                        BSF     STATUS,Z
                        RETURN
VerifyBaudStringRetDefault:
                        MOVLW   HIGH (CLOCK/D'9600'/D'16'-1)
                        MOVFF   WREG,SPBRG_ValueH
                        MOVLW   LOW  (CLOCK/D'9600'/D'16'-1)
                        MOVFF   WREG,SPBRG_ValueL
#endif
                        BCF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
BaudStringsTable:
_BAUD_9600_Num          EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_9600_Val
                        DW      (CLOCK/D'9600'/D'16'-1)
_BAUD_14400_Num         EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_14400_Val
                        DW      (CLOCK/D'14400'/D'16'-1)
_BAUD_19200_Num         EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_19200_Val
                        DW      (CLOCK/D'19200'/D'16'-1)
_BAUD_28800_Num         EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_28800_Val
                        DW      (CLOCK/D'28800'/D'16'-1)
_BAUD_38400_Num         EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_38400_Val
                        DW      (CLOCK/D'38400'/D'16'-1)
_BAUD_57600_Num         EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_57600_Val
                        DW      (CLOCK/D'57600'/D'16'-1)
_BAUD_115200_Num        EQU     ($-BaudStringsTable)/SIZEOF_WORD
                        DW      _BAUD_115200_Val
                        DW      (CLOCK/D'115200'/D'16'-1)
; end of table
                        DW      0x0000
                        DW      0x0000

;--------------------------------------------------------------------
_BAUD_9600_Val:
                        DB      '9','6'
                        DB      '0','0'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_BAUD_14400_Val:
                        DB      '1','4'
                        DB      '4','0'
                        DB      '0',0x00
;--------------------------------------------------------------------
_BAUD_19200_Val:
                        DB      '1','9'
                        DB      '2','0'
                        DB      '0',0x00
;--------------------------------------------------------------------
_BAUD_28800_Val:
                        DB      '2','8'
                        DB      '8','0'
                        DB      '0',0x00
;--------------------------------------------------------------------
_BAUD_38400_Val:
                        DB      '3','8'
                        DB      '4','0'
                        DB      '0',0x00
;--------------------------------------------------------------------
_BAUD_57600_Val:
                        DB      '5','7'
                        DB      '6','0'
                        DB      '0',0x00
;--------------------------------------------------------------------
_BAUD_115200_Val:
                        DB      '1','1'
                        DB      '5','2'
                        DB      '0','0'
                        DB      0x00,0x00

;--------------------------------------------------------------------
DebugMsg:
                        DB      'D','E'
                        DB      'B','U'
                        DB      'G',' '
                        DB      'm','e'
                        DB      's','s'
                        DB      'a','g'
                        DB      'e','.'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
DebugMsgErr:
                        DB      'D','E'
                        DB      'B','U'
                        DB      'G',' '
                        DB      'e','r'
                        DB      'r',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
BaudrateNotSupportedMsg:
                        DB      CR,LF
                        DB      'I','n'
                        DB      'c','o'
                        DB      'r','r'
                        DB      'e','c'
                        DB      't',' '
                        DB      'v','a'
                        DB      'l','u'
                        DB      'e','.'
                        DB      CR,LF
                        DB      'S','u'
                        DB      'p','p'
                        DB      'o','r'
                        DB      't','e'
                        DB      'd',' '
                        DB      'l','i'
                        DB      's','t'
                        DB      ':',' '
                        DB      '9','6'
                        DB      '0','0'
                        DB      ',',' '
                        DB      '1','4'
                        DB      '4','0'
                        DB      '0',','
                        DB      ' ','1'
                        DB      '9','2'
                        DB      '0','0'
                        DB      ',',' '
                        DB      '2','8'
                        DB      '8','0'
                        DB      '0',','
                        DB      ' ','3'
                        DB      '8','4'
                        DB      '0','0'
                        DB      ',',' '
                        DB      '5','7'
                        DB      '6','0'
                        DB      '0',','
                        DB      ' ','1'
                        DB      '1','5'
                        DB      '2','0'
                        DB      '0','.'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
ExpectCharFromSerial:
                        CALL    RX_TX
                        CALL    RX_QueueStatusEmpty
                        BZ      ExpectCharFromSerial ; still no data from SERIAL
                        CALL    GetByteFromRX_Queue
                        RETURN

;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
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
                        CALL    CMD_DisplayHexValue
                        BRA     PrintTermParamRet
PrintTermParamByte:
                        CALL    IntEE_Read                      ;
                        CALL    CMD_DisplayHexValue
			MOVWF	BinL
			CLRF	BinH
			CALL	BIN2BCD
;			MOVF	bcd1,w
;                        CALL    CMD_DisplayHexValue
			MOVF	bcd2,w
                        CALL    CMD_DisplayHexValue
			MOVF	bcd3,w
                        CALL    CMD_DisplayHexValue
                        BRA     PrintTermParamRet
PrintTermParamWord:
                        CALL    IntEE_Read
			MOVWF	BinH
			CALL	IncIntEE_Address
                        CALL    IntEE_Read
			MOVWF	BinL
			CALL	BIN2BCD
			MOVF	bcd1,w
                        CALL    CMD_DisplayHexValue
			MOVF	bcd2,w
                        CALL    CMD_DisplayHexValue
			MOVF	bcd3,w
                        CALL    CMD_DisplayHexValue
                        BRA     PrintTermParamRet
PrintTermParamString:
; prevent infinite loop when 0x00 (end-of-string) not found
                        MOVLW   0xFF
                        MOVWF   ParameterLength
PrintTermParamString01:
                        CALL    IntEE_Read                      ;
                        BZ      PrintTermParamString02
                        CALL    CMD_SendChar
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

