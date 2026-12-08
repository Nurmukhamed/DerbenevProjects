;--------------------------------------------------------------------
; Command parser
; in: CommandStringBuffer
; out: CMD_Flags,_CMD_Transparent set if TRANSPARENT_COM1 or TRANSPARENT_COM2 commands; otherwise cleared
;	CMD_Flags,_BYE_Flag set if BYE command run
; 
; used routines:
; CMD_SendChar
; CMD_DisplayMessage
CMD_POUT:
; initialize
                        BCF     CMD_Flags,_CMD_Transparent
                        BCF     CMD_Flags,_BYE_Flag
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
                        MOVLW   _ModemTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_007
                        CALL    CMD_SendCRLF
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
                        BNZ     CMD_POUT_010a
                        CALL    RAM_Test
                        CALL    ER_Test
                        BRA     CMD_POUT_Ret
CMD_POUT_010a:
                        MOVLW   _ET_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_011
                        CALL    ER_Test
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
                        CALL    CMD_DisplayMessage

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
                        BNZ     CMD_POUT_018a
                        CALL    ResetSensorCounters
                        BRA     CMD_POUT_Ret
CMD_POUT_018a:
                        MOVLW   _ShowCountersNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_019
                        CALL    ShowCounters
                        BRA     CMD_POUT_Ret
CMD_POUT_019:
                        MOVLW   _SerialTestNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_020
                        CALL    SerialTestCommand
                        BRA     CMD_POUT_Ret
CMD_POUT_020:
                        MOVLW   _UpdateX_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_021
                        GOTO    L0x0100          ; UpdateX_Entry
                        BRA     CMD_POUT_Ret
CMD_POUT_021:
                        MOVLW   _QuitNum
                        SUBWF   temp,w
                        BNZ     CMD_POUT_022
                        CALL    QuitCommand
                        BRA     CMD_POUT_Ret
CMD_POUT_022:
                        MOVLW   _SHOW_RELAYS_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023
                        CALL    ShowRelaysCommand
                        BRA     CMD_POUT_Ret
CMD_POUT_023:
                        MOVLW   _RESET_RELAYS_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023a
                        CALL    ResetRelays
                        BRA     CMD_POUT_Ret
CMD_POUT_023a:
                        MOVLW   _RESET_RELAY01_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_01r
                        MOVLW   0x01
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_01r:
                        MOVLW   _SET_RELAY01_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_01s
                        MOVLW   0x01
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_01s:
                        MOVLW   _RESET_RELAY02_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_02r
                        MOVLW   0x02
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_02r:
                        MOVLW   _SET_RELAY02_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_02s
                        MOVLW   0x02
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_02s:
                        MOVLW   _RESET_RELAY03_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_03r
                        MOVLW   0x03
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_03r:
                        MOVLW   _SET_RELAY03_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_03s
                        MOVLW   0x03
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_03s:
                        MOVLW   _RESET_RELAY04_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_04r
                        MOVLW   0x04
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_04r:
                        MOVLW   _SET_RELAY04_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_04s
                        MOVLW   0x04
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_04s:
                        MOVLW   _RESET_RELAY05_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_05r
                        MOVLW   0x05
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_05r:
                        MOVLW   _SET_RELAY05_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_05s
                        MOVLW   0x05
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_05s:
                        MOVLW   _RESET_RELAY06_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_06r
                        MOVLW   0x06
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_06r:
                        MOVLW   _SET_RELAY06_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_06s
                        MOVLW   0x06
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_06s:
                        MOVLW   _RESET_RELAY07_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_07r
                        MOVLW   0x07
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_07r:
                        MOVLW   _SET_RELAY07_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_07s
                        MOVLW   0x07
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_07s:
                        MOVLW   _RESET_RELAY08_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_08r
                        MOVLW   0x08
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_08r:
                        MOVLW   _SET_RELAY08_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_08s
                        MOVLW   0x08
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_08s:
                        MOVLW   _RESET_RELAY09_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_09r
                        MOVLW   0x09
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_09r:
                        MOVLW   _SET_RELAY09_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_09s
                        MOVLW   0x09
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_09s:
                        MOVLW   _RESET_RELAY10_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_10r
                        MOVLW   D'10'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_10r:
                        MOVLW   _SET_RELAY10_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_10s
                        MOVLW   D'10'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_10s:
                        MOVLW   _RESET_RELAY11_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_11r
                        MOVLW   D'11'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_11r:
                        MOVLW   _SET_RELAY11_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_11s
                        MOVLW   D'11'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_11s:
                        MOVLW   _RESET_RELAY12_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_12r
                        MOVLW   D'12'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_12r:
                        MOVLW   _SET_RELAY12_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_12s
                        MOVLW   D'12'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_12s:
                        MOVLW   _RESET_RELAY13_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_13r
                        MOVLW   D'13'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_13r:
                        MOVLW   _SET_RELAY13_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_13s
                        MOVLW   D'13'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_13s:
                        MOVLW   _RESET_RELAY14_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_14r
                        MOVLW   D'14'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_14r:
                        MOVLW   _SET_RELAY14_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_14s
                        MOVLW   D'14'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_14s:
                        MOVLW   _RESET_RELAY15_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_15r
                        MOVLW   D'15'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_15r:
                        MOVLW   _SET_RELAY15_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_15s
                        MOVLW   D'15'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_15s:
                        MOVLW   _RESET_RELAY16_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_16r
                        MOVLW   D'16'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_16r:
                        MOVLW   _SET_RELAY16_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_16s
                        MOVLW   D'16'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_16s:
                        MOVLW   _RESET_RELAY17_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_17r
                        MOVLW   D'17'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_17r:
                        MOVLW   _SET_RELAY17_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_17s
                        MOVLW   D'17'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_17s:
                        MOVLW   _RESET_RELAY18_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_18r
                        MOVLW   D'18'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_18r:
                        MOVLW   _SET_RELAY18_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_18s
                        MOVLW   D'18'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_18s:
                        MOVLW   _RESET_RELAY19_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_19r
                        MOVLW   D'19'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_19r:
                        MOVLW   _SET_RELAY19_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_19s
                        MOVLW   D'19'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_19s:
                        MOVLW   _RESET_RELAY20_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_20r
                        MOVLW   D'20'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_20r:
                        MOVLW   _SET_RELAY20_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_20s
                        MOVLW   D'20'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_20s:
                        MOVLW   _RESET_RELAY21_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_21r
                        MOVLW   D'21'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_21r:
                        MOVLW   _SET_RELAY21_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_21s
                        MOVLW   D'21'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_21s:
                        MOVLW   _RESET_RELAY22_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_22r
                        MOVLW   D'22'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_22r:
                        MOVLW   _SET_RELAY22_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_22s
                        MOVLW   D'22'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_22s:
                        MOVLW   _RESET_RELAY23_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_23r
                        MOVLW   D'23'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_23r:
                        MOVLW   _SET_RELAY23_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_23s
                        MOVLW   D'23'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_23s:
                        MOVLW   _RESET_RELAY24_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_24r
                        MOVLW   D'24'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_24r:
                        MOVLW   _SET_RELAY24_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_24s
                        MOVLW   D'24'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_24s:
                        MOVLW   _RESET_RELAY25_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_25r
                        MOVLW   D'25'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_25r:
                        MOVLW   _SET_RELAY25_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_25s
                        MOVLW   D'25'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_25s:
                        MOVLW   _RESET_RELAY26_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_26r
                        MOVLW   D'26'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_26r:
                        MOVLW   _SET_RELAY26_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_26s
                        MOVLW   D'26'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_26s:
                        MOVLW   _RESET_RELAY27_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_27r
                        MOVLW   D'27'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_27r:
                        MOVLW   _SET_RELAY27_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_27s
                        MOVLW   D'27'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_27s:
                        MOVLW   _RESET_RELAY28_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_28r
                        MOVLW   D'28'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_28r:
                        MOVLW   _SET_RELAY28_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_28s
                        MOVLW   D'28'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_28s:
                        MOVLW   _RESET_RELAY29_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_29r
                        MOVLW   D'29'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_29r:
                        MOVLW   _SET_RELAY29_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_29s
                        MOVLW   D'29'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_29s:
                        MOVLW   _RESET_RELAY30_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_30r
                        MOVLW   D'30'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_30r:
                        MOVLW   _SET_RELAY30_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_30s
                        MOVLW   D'30'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_30s:
                        MOVLW   _RESET_RELAY31_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_31r
                        MOVLW   D'31'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_31r:
                        MOVLW   _SET_RELAY31_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_31s
                        MOVLW   D'31'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_31s:
                        MOVLW   _RESET_RELAY32_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_32r
                        MOVLW   D'32'
                        CALL    DeactivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_32r:
                        MOVLW   _SET_RELAY32_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_32s
                        MOVLW   D'32'
                        CALL    ActivateRelay
                        BRA     CMD_POUT_Ret
CMD_POUT_023_32s:
                        MOVLW   _BYE_Num
                        SUBWF   temp,w
                        BNZ     CMD_POUT_023_32t
; $$$
                        BSF     CMD_Flags,_BYE_Flag
                        BRA     CMD_POUT_Ret
CMD_POUT_023_32t:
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
QuitCommandInit:
                        BCF     Flag,_Quit
                        Return
;--------------------------------------------------------------------
QuitCommand:
                        BSF     Flag,_Quit
                        RETURN
;--------------------------------------------------------------------
CheckQuitCommand:
                        BCF     STATUS,Z
                        BTFSC   Flag,_Quit
                        BSF     STATUS,Z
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
; check if parameter address is  _EEi_SERIAL1_BAUDRATE
                        MOVFF   KeepEE_AddressH,WREG
                        SUBLW   HIGH    _EEi_SERIAL1_BAUDRATE
                        BNZ     VerifyParamValue02      ; try other parameter
                        MOVFF   KeepEE_AddressL,WREG
                        SUBLW   LOW     _EEi_SERIAL1_BAUDRATE
                        BNZ     VerifyParamValue02      ; try other parameter
; parameter verified successfully
; $$$ verify value
;                        CALL    PO_DebugMessage         ; $$$ remove later

                        MOVLW   HIGH    _EEi_SERIAL1_BAUDRATE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_BAUDRATE
                        MOVWF   iEE_AddressL
                        CALL    VerifyBaudString
                        BNZ     VerifyParamValue01      ; if error
#if 1
                        MOVLW   HIGH    _EEi_SERIAL1_SPBRG_H
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_SPBRG_H
                        MOVWF   iEE_AddressL
                        MOVFF   SPBRG_ValueH,WREG
                        CALL    IntEE_Write

                        MOVLW   HIGH    _EEi_SERIAL1_SPBRG_L
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL1_SPBRG_L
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
; check if parameter address is  _EEi_SERIAL2_BAUDRATE
                        MOVFF   KeepEE_AddressH,WREG
                        SUBLW   HIGH    _EEi_SERIAL2_BAUDRATE
                        BNZ     VerifyParamValue03      ; try other parameter
                        MOVFF   KeepEE_AddressL,WREG
                        SUBLW   LOW     _EEi_SERIAL2_BAUDRATE
                        BNZ     VerifyParamValue03      ; try other parameter
; parameter verified successfully
; $$$ verify value
;                       CALL    PO_DebugMessage         ; $$$ remove later

                        MOVLW   HIGH    _EEi_SERIAL2_BAUDRATE
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_BAUDRATE
                        MOVWF   iEE_AddressL
                        CALL    VerifyBaudString
                        BNZ     VerifyParamValue01      ; if error
#if 1
                        MOVLW   HIGH    _EEi_SERIAL2_SPBRG_H
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_SPBRG_H
                        MOVWF   iEE_AddressL
                        MOVFF   SPBRG_ValueH,WREG
                        CALL    IntEE_Write

                        MOVLW   HIGH    _EEi_SERIAL2_SPBRG_L
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_SERIAL2_SPBRG_L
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
SerialTestCommand:
#if 0
; $$$ DELETEME 
MyCounter       SET     BlockNumberH
                CALL    InitSerial1
                CALL    InitSerial2
TstLoop:
                CALL    RX_TX1
                CALL    RX_TX2
                
                CALL    TX1_QueueStatusEmpty
                BNZ     Tst001
                MOVLW   0xAA
                CALL    PutByteToTX1_Queue
Tst001:
                CALL    TX2_QueueStatusEmpty
                BNZ     Tst002
                MOVLW   0xAA
                CALL    PutByteToTX2_Queue
Tst002:
                BRA     TstLoop

#endif
#if 0
; $$$ DELETEME 
MyCounter       SET     BlockNumberH
                CALL    InitSerial1
                CALL    InitSerial2
                MOVLW   'A'-1
                MOVWF   MyCounter
TstLoop:
                INCF    MyCounter,f
                MOVLW   'z'+1
                SUBWF   MyCounter,w
                MOVLW   'A'
                BTFSC   STATUS,Z
                MOVWF   MyCounter
        
                CALL    RX_TX1
                CALL    RX_TX2
                CALL    Delay10ms
                
                CALL    TX1_QueueStatusEmpty
                BNZ     Tst001
                MOVF    MyCounter,w
                CALL    PutByteToTX1_Queue
Tst001:
                CALL    TX2_QueueStatusEmpty
                BNZ     Tst002
                MOVF    MyCounter,w
                CALL    PutByteToTX2_Queue
Tst002:
                BRA     TstLoop

#endif
                        MOVFF   CurrentOperationMode,WREG
                        SUBLW   _CONFIG_MODE
                        BZ     SerialTestCommandRun
; Error message
                        MOVLW   HIGH    SerialTestNS_Msg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTestNS_Msg
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    FlushSerial1_LocalMode
                        CALL    FlushSerial2_LocalMode
;                        CALL    FlushBuffersLocalMode

                        GOTO    SerialTestCommandRet
SerialTestCommandRun:
                        CALL    InitSerial1_9600
                        CALL    InitSerial2_9600
; Display welcome message
                        MOVLW   HIGH    SerialTestStartMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTestStartMsg
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                        CALL    ExpectCharFromSerial1
                        MOVWF   temp
                        SUBLW   CR
                        BNZ     SerialTestCommandRet
; ENTER pressed
                        CALL    TestS2_9600
                        CALL    FlushSerial1_LocalMode
                        CALL    TestS2_14400
                        CALL    FlushSerial1_LocalMode
                        CALL    TestS2_19200
                        CALL    FlushSerial1_LocalMode
                        CALL    TestS2_28800
                        CALL    FlushSerial1_LocalMode
                        CALL    TestS2_38400
                        CALL    FlushSerial1_LocalMode
                        CALL    TestS2_57600
                        CALL    FlushSerial1_LocalMode
                        CALL    TestS2_115200
                        CALL    FlushSerial1_LocalMode
                        CALL    InitSerial2_9600

; Test SERIAL1
                        MOVLW   HIGH    Serial1_TestStartMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     Serial1_TestStartMsg
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    FlushSerial1_LocalMode

                        CALL    FlushSerial2_RXTX_LocalMode

                        CALL    ExpectCharFromSerial2
                        MOVWF   temp
                        SUBLW   CR
                        BNZ     SerialTestCommandRet

; ENTER pressed
                        CALL    TestS1_9600
                        CALL    FlushSerial2_LocalMode
                        CALL    TestS1_14400
                        CALL    FlushSerial2_LocalMode
                        CALL    TestS1_19200
                        CALL    FlushSerial2_LocalMode
                        CALL    TestS1_28800
                        CALL    FlushSerial2_LocalMode
                        CALL    TestS1_38400
                        CALL    FlushSerial2_LocalMode
                        CALL    TestS1_57600
                        CALL    FlushSerial2_LocalMode
                        CALL    TestS1_115200
                        CALL    FlushSerial2_LocalMode
; Finish message
                        MOVLW   HIGH    Serial1_TestFinMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     Serial1_TestFinMsg
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage

                        CALL    FlushSerial2_LocalMode

                        CALL    InitSerial1_9600
                        CALL    ExpectCharFromSerial1
; any key
;                        MOVWF   temp
;                        SUBLW   CR
;                        BNZ     SerialTestCommandRet
SerialTestCommandRet:
                        CALL    InitSerial1_9600
                        CALL    InitSerial2_9600
                        RETURN

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
S2_DisplayMessage:
                        MOVLW   0xFF
                        MOVWF   ByteCounter
S2_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      S2_DisplayMessageRet
                        CLRWDT
                        CALL    PutByteToTX2_Queue
                        DECF    ByteCounter,f
                        BZ      S2_DisplayMessageRetErr
                        BRA     S2_DisplayMessage01
S2_DisplayMessageRet:
                        RETURN
S2_DisplayMessageRetErr:
                        MOVLW   _NoEndOfDataDetected
                        CALL    CriticalErrorReboot
                        BRA     S2_DisplayMessageRet

;--------------------------------------------------------------------
TestS1_9600:
                        MOVLW   HIGH    SerialTesting9600
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting9600
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_9600
                        CALL    RunTestShowStatusS2
                        RETURN

;--------------------------------------------------------------------
TestS1_14400:
                        MOVLW   HIGH    SerialTesting14400
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting14400
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_14400
                        CALL    RunTestShowStatusS2
                        RETURN

;--------------------------------------------------------------------
TestS1_19200:
                        MOVLW   HIGH    SerialTesting19200
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting19200
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_19200
                        CALL    RunTestShowStatusS2
                        RETURN

;--------------------------------------------------------------------
TestS1_28800:
                        MOVLW   HIGH    SerialTesting28800
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting28800
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_28800
                        CALL    RunTestShowStatusS2
                        RETURN

;--------------------------------------------------------------------
TestS1_38400:
                        MOVLW   HIGH    SerialTesting38400
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting38400
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_38400
                        CALL    RunTestShowStatusS2
                        RETURN
;--------------------------------------------------------------------
TestS1_57600:
                        MOVLW   HIGH    SerialTesting57600
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting57600
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_57600
                        CALL    RunTestShowStatusS2
                        RETURN
;--------------------------------------------------------------------
TestS1_115200:
                        MOVLW   HIGH    SerialTesting115200
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting115200
                        MOVWF   TBLPTRL
                        CALL    S2_DisplayMessage
                        CALL    RunTestS1_115200
                        CALL    RunTestShowStatusS2
                        RETURN

;--------------------------------------------------------------------
TestS2_9600:
                        MOVLW   HIGH    SerialTesting9600
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting9600
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_9600
                        CALL    RunTestShowStatus
                        RETURN

;--------------------------------------------------------------------
TestS2_14400:
                        MOVLW   HIGH    SerialTesting14400
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting14400
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_14400
                        CALL    RunTestShowStatus
                        RETURN

;--------------------------------------------------------------------
TestS2_19200:
                        MOVLW   HIGH    SerialTesting19200
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting19200
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_19200
                        CALL    RunTestShowStatus
                        RETURN

;--------------------------------------------------------------------
TestS2_28800:
                        MOVLW   HIGH    SerialTesting28800
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting28800
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_28800
                        CALL    RunTestShowStatus
                        RETURN

;--------------------------------------------------------------------
TestS2_38400:
                        MOVLW   HIGH    SerialTesting38400
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting38400
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_38400
                        CALL    RunTestShowStatus
                        RETURN
;--------------------------------------------------------------------
TestS2_57600:
                        MOVLW   HIGH    SerialTesting57600
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting57600
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_57600
                        CALL    RunTestShowStatus
                        RETURN
;--------------------------------------------------------------------
TestS2_115200:
                        MOVLW   HIGH    SerialTesting115200
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SerialTesting115200
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    RunTestS2_115200
                        CALL    RunTestShowStatus
                        RETURN


;--------------------------------------------------------------------
RunTestShowStatus:
                        BNZ     RunTestShowStatusFail
                        MOVLW   HIGH    PassedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PassedMsg
                        MOVWF   TBLPTRL
                        BRA     RunTestShowStatusNxt
RunTestShowStatusFail:
                        MOVLW   HIGH    FailedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     FailedMsg
                        MOVWF   TBLPTRL
RunTestShowStatusNxt:
                        CALL    CMD_DisplayMessage
RunTestShowStatusRet:
                        RETURN

;--------------------------------------------------------------------
RunTestShowStatusS2:
                        BNZ     RunTestShowStatusFailS2
                        MOVLW   HIGH    PassedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PassedMsg
                        MOVWF   TBLPTRL
                        BRA     RunTestShowStatusS2_Nxt
RunTestShowStatusFailS2:
                        MOVLW   HIGH    FailedMsg
                        MOVWF   TBLPTRH
                        MOVLW   LOW     FailedMsg
                        MOVWF   TBLPTRL
RunTestShowStatusS2_Nxt:
                        CALL    S2_DisplayMessage
RunTestShowStatusS2_Ret:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_9600:
; initialize S1 @ 9600
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1

                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'9600'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'9600'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt
RunTestNxtS1:
; reset/clear Serial1 buffers
RunTestS1_9600_R1:
                        CALL    RX_TX1
                        CALL    RX1_QueueStatusEmpty
                        BZ      RunTestS1_9600_R1a       ; no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        BRA     RunTestS1_9600_R1
RunTestS1_9600_R1a:
                        CALL    TX1_QueueStatusEmpty
                        BNZ     RunTestS1_9600_R1
; write test pattern
                        MOVLW   0xF0
                        MOVWF   XmodemByteCounter
                        MOVLW   0xFF
                        MOVWF   XmodemTempChar
RunTestS1_9600_L1:
                        MOVF    XmodemTempChar,w
                        CALL    PutByteToTX1_Queue
                        DECF    XmodemTempChar,f
                        DECF    XmodemByteCounter,f
                        BNZ     RunTestS1_9600_L1
; send data
RunTestS1_9600_S1:
                        CALL    RX_TX1
                        CALL    TX1_QueueStatusEmpty
                        BNZ     RunTestS1_9600_S1       ; no data from SERIAL2
; read/verify
                        MOVLW   0xF0
                        MOVWF   XmodemByteCounter
                        MOVLW   0xFF
                        MOVWF   XmodemTempChar
RunTestS1_9600_V1:
                        CALL    RX_TX1
                        CALL    RX1_QueueStatusEmpty
                        BZ      RunTestS1_9600_V1f       ; no data from SERIAL2
                        CALL    GetByteFromRX1_Queue
#if 0
                MOVWF   SPBRG1
                CALL    CMD_DisplayHexValue
                MOVLW   ' '
                MOVWF   CMD_SendChar
                MOVF    XmodemTempChar,w
                CALL    CMD_DisplayHexValue
                MOVLW   CR
                MOVWF   CMD_SendChar
                MOVLW   LF
                MOVWF   CMD_SendChar
                     MOVF    SPBRG1,w
                CALL    FlushSerial1_LocalMode
#endif
                        SUBWF   XmodemTempChar,w
                        BNZ     RunTestS1_9600_Err
                        DECF    XmodemTempChar,f
                        DECF    XmodemByteCounter,f
                        BNZ     RunTestS1_9600_V1
                        BRA     RunTestS1_9600_Ok
RunTestS1_9600_V1f:
                        BRA     RunTestS1_9600_Err
RunTestS1_9600_Ok:
                        BSF     STATUS,Z
                        RETURN
RunTestS1_9600_Err:
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_14400:
; initialize S1 @ 14400
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1

                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'14400'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'14400'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt

                        GOTO    RunTestNxtS1
;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_19200:
; initialize S1 @ 19200
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'19200'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'19200'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt

                        GOTO    RunTestNxtS1
;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_28800:
; initialize S1 @ 28800
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'28800'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'28800'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt

                        GOTO    RunTestNxtS1
;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_38400:
; initialize S1 @ 38400
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'38400'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'38400'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt

                        GOTO    RunTestNxtS1
;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_57600:
; initialize S1 @ 57600
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'57600'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'57600'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt

                        GOTO    RunTestNxtS1
;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS1_115200:
; initialize S1 @ 115200
                        BSF     TRISC,_RX1
                        BCF     TRISC,_TX1
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'115200'/D'16'-1)
                        MOVWF   SPBRGH1
                        MOVLW   LOW  (CLOCK/D'115200'/D'16'-1)
                        MOVWF   SPBRG1
                        CALL    InitSerial1_Nxt

                        GOTO    RunTestNxtS1

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_9600:
; initialize S2 @ 9600
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'9600'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW  (CLOCK/D'9600'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt
RunTestNxtS2:
; reset/clear Serial2 buffers
RunTestS2_9600_R1:
                        CALL    RX_TX2
                        CALL    RX2_QueueStatusEmpty
                        BZ      RunTestS2_9600_R1a       ; no data from SERIAL2
                        CALL    GetByteFromRX2_Queue
                        BRA     RunTestS2_9600_R1
RunTestS2_9600_R1a:
                        CALL    TX2_QueueStatusEmpty
                        BNZ     RunTestS2_9600_R1
; write test pattern
                        MOVLW   0xF0
                        MOVWF   XmodemByteCounter
                        MOVLW   0xFF
                        MOVWF   XmodemTempChar
RunTestS2_9600_L1:
                        MOVF    XmodemTempChar,w
                        CALL    PutByteToTX2_Queue
                        DECF    XmodemTempChar,f
                        DECF    XmodemByteCounter,f
                        BNZ     RunTestS2_9600_L1
; send data
RunTestS2_9600_S1:
                        CALL    RX_TX2
                        CALL    TX2_QueueStatusEmpty
                        BNZ     RunTestS2_9600_S1       ; no data from SERIAL2
; read/verify
                        MOVLW   0xF0
                        MOVWF   XmodemByteCounter
                        MOVLW   0xFF
                        MOVWF   XmodemTempChar
RunTestS2_9600_V1:
                        CALL    RX_TX2
                        CALL    RX2_QueueStatusEmpty
                        BZ      RunTestS2_9600_V1f       ; no data from SERIAL2
                        CALL    GetByteFromRX2_Queue
#if 0
                MOVWF   SPBRG2
                CALL    CMD_DisplayHexValue
                MOVLW   ' '
                MOVWF   CMD_SendChar
                MOVF    XmodemTempChar,w
                CALL    CMD_DisplayHexValue
                MOVLW   CR
                MOVWF   CMD_SendChar
                MOVLW   LF
                MOVWF   CMD_SendChar
                     MOVF    SPBRG2,w
                CALL    FlushSerial1_LocalMode
#endif
                        SUBWF   XmodemTempChar,w
                        BNZ     RunTestS2_9600_Err
                        DECF    XmodemTempChar,f
                        DECF    XmodemByteCounter,f
                        BNZ     RunTestS2_9600_V1
                        BRA     RunTestS2_9600_Ok
RunTestS2_9600_V1f:
                        BRA     RunTestS2_9600_Err
RunTestS2_9600_Ok:
                        BSF     STATUS,Z
                        RETURN
RunTestS2_9600_Err:
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_14400:
; initialize S2 @ 14400
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'14400'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW (CLOCK/D'14400'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt

                        GOTO    RunTestNxtS2

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_19200:
; initialize S2 @ 19200
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'19200'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW (CLOCK/D'19200'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt

                        GOTO    RunTestNxtS2

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_28800:
; initialize S2 @ 28800
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'28800'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW  (CLOCK/D'28800'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt

                        GOTO    RunTestNxtS2
;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_38400:
; initialize S2 @ 38400
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'38400'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW (CLOCK/D'38400'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt

                        GOTO    RunTestNxtS2

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_57600:
; initialize S2 @ 14400
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'57600'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW (CLOCK/D'57600'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt

                        GOTO    RunTestNxtS2

;--------------------------------------------------------------------
; out: zero flag is set is OK
RunTestS2_115200:
; initialize S2 @ 115200
                        BSF     TRISG,_RX2
                        BCF     TRISG,_TX2
                        BCF     TXSTA1,BRGH
; select 16-bit
                        BSF     BAUDCON1,BRG16
; write fixed data
                        MOVLW   HIGH (CLOCK/D'115200'/D'16'-1)
                        MOVWF   SPBRGH2
                        MOVLW   LOW  (CLOCK/D'115200'/D'16'-1)
                        MOVWF   SPBRG2
                        CALL    InitSerial2_Nxt

                        GOTO    RunTestNxtS2

;--------------------------------------------------------------------
PassedMsg:
                        DB      'P','a'
                        DB      's','s'
                        DB      'e','d'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
FailedMsg:
                        DB      'F','a'
                        DB      'i','l'
                        DB      'e','d'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
SerialTesting9600:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '9','6'
                        DB      '0','0'
                        DB      '.','.'
                        DB      '.',' '
                        DB      0x00,0x00

;--------------------------------------------------------------------
SerialTesting14400:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '1','4'
                        DB      '4','0'
                        DB      '0','.'
                        DB      '.','.'
                        DB      0x00,0x00
;--------------------------------------------------------------------
SerialTesting19200:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '1','9'
                        DB      '2','0'
                        DB      '0','.'
                        DB      '.','.'
                        DB      0x00,0x00
;--------------------------------------------------------------------
SerialTesting28800:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '2','8'
                        DB      '8','0'
                        DB      '0','.'
                        DB      '.','.'
                        DB      0x00,0x00
;--------------------------------------------------------------------
SerialTesting38400:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '3','8'
                        DB      '4','0'
                        DB      '0','.'
                        DB      '.','.'
                        DB      0x00,0x00
;--------------------------------------------------------------------
SerialTesting57600:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '5','7'
                        DB      '6','0'
                        DB      '0','.'
                        DB      '.','.'
                        DB      0x00,0x00
;--------------------------------------------------------------------
SerialTesting115200:
                        DB      'T','e'
                        DB      's','t'
                        DB      'i','n'
                        DB      'g',' '
                        DB      '1','1'
                        DB      '5','2'
                        DB      '0','0'
                        DB      '.',' '
                        DB      0x00,0x00

;--------------------------------------------------------------------
SerialTestStartMsg:
                        DB      CR,LF
                        DB      'C','o'
                        DB      'n','n'
                        DB      'e','c'
                        DB      't',' '
                        DB      'l','o'
                        DB      'o','p'
                        DB      'b','a'
                        DB      'c','k'
                        DB      ' ','c'
                        DB      'a','b'
                        DB      'l','e'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '2',' '
                        DB      'a','n'
                        DB      'd',' '
                        DB      'p','r'
                        DB      'r','e'
                        DB      's','s'
                        DB      ' ','E'
                        DB      'n','t'
                        DB      'e','r'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'c','o'
                        DB      'n','t'
                        DB      'i','n'
                        DB      'u','e'
                        DB      '.',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
; "Connect loopback to SERIAL1 and reconnect terminal cable to SERIAL2.
;  Then press ENTER to continue."
Serial1_TestStartMsg:
                        DB      CR,LF
                        DB      'C','o'
                        DB      'n','n'
                        DB      'e','c'
                        DB      't',' '
                        DB      'l','o'
                        DB      'o','p'
                        DB      'b','a'
                        DB      'c','k'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '1',' '
                        DB      'a','n'
                        DB      'd',' '
                        DB      'r','e'
                        DB      'c','o'
                        DB      'n','n'
                        DB      'e','c'
                        DB      't',' '
                        DB      't','e'
                        DB      'r','m'
                        DB      'i','n'
                        DB      'a','l'
                        DB      ' ','c'
                        DB      'a','b'
                        DB      'l','e'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '2','.'
                        DB      CR,LF
                        DB      'T','h'
                        DB      'e','n'
                        DB      ' ','p'
                        DB      'r','e'
                        DB      's','s'
                        DB      ' ','E'
                        DB      'N','T'
                        DB      'E','R'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'c','o'
                        DB      'n','t'
                        DB      'i','n'
                        DB      'u','e'
                        DB      '.',' '
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
; "This command can be run only in CONFIG mode."
SerialTestNS_Msg:
                        DB      CR,LF
                        DB      'T','h'
                        DB      'i','s'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      ' ','c'
                        DB      'a','n'
                        DB      ' ','b'
                        DB      'e',' '
                        DB      'r','u'
                        DB      'n',' '
                        DB      'o','n'
                        DB      'l','y'
                        DB      ' ','i'
                        DB      'n',' '
                        DB      'C','O'
                        DB      'N','F'
                        DB      'I','G'
                        DB      ' ','m'
                        DB      'o','d'
                        DB      'e','.'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
; "Now connect terminal cable back to SERIAL1 and press ENTER to continue."
Serial1_TestFinMsg:
                        DB      CR,LF
                        DB      'N','o'
                        DB      'w',' '
                        DB      'c','o'
                        DB      'n','n'
                        DB      'e','c'
                        DB      't',' '
                        DB      't','e'
                        DB      'r','m'
                        DB      'i','n'
                        DB      'a','l'
                        DB      ' ','c'
                        DB      'a','b'
                        DB      'l','e'
                        DB      ' ','b'
                        DB      'a','c'
                        DB      'k',' '
                        DB      't','o'
                        DB      ' ','S'
                        DB      'E','R'
                        DB      'I','A'
                        DB      'L','1'
                        DB      ' ','a'
                        DB      'n','d'
                        DB      ' ','p'
                        DB      'r','e'
                        DB      's','s'
                        DB      ' ','E'
                        DB      'N','T'
                        DB      'E','R'
                        DB      ' ','t'
                        DB      'o',' '
                        DB      'c','o'
                        DB      'n','t'
                        DB      'i','n'
                        DB      'u','e'
                        DB      '.',' '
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
ExpectCharFromSerial1:
                        CALL    RX_TX1
                        CALL    RX1_QueueStatusEmpty
                        BZ      ExpectCharFromSerial1 ; still no data from SERIAL1
                        CALL    GetByteFromRX1_Queue
                        RETURN

;--------------------------------------------------------------------
ExpectCharFromSerial2:
                        CALL    RX_TX2
                        CALL    RX2_QueueStatusEmpty
                        BZ      ExpectCharFromSerial2 ; still no data from SERIAL2
                        CALL    GetByteFromRX2_Queue
                        RETURN

#if 1
;--------------------------------------------------------------------
; Flush SERIAL1
FlushSerial1_LocalMode:
                        CALL    RX_TX1
                        CALL    TX1_QueueStatusEmpty
                        BNZ     FlushSerial1_LocalMode             ; still data to be sent
                        RETURN
;--------------------------------------------------------------------
; Flush SERIAL2
FlushSerial2_LocalMode:
                        CALL    RX_TX2
                        CALL    TX2_QueueStatusEmpty
                        BNZ     FlushSerial2_LocalMode             ; still data to be sent
                        RETURN

;--------------------------------------------------------------------
FlushSerial2_RXTX_LocalMode:
                        CALL    RX_TX2
                        CALL    TX2_QueueStatusEmpty
                        BNZ     FlushSerial2_LocalMode             ; still data to be sent
                        CALL    RX2_QueueStatusEmpty
                        BZ      FlushSerial2_RXTX_LocalModeRet             ; still data to be sent
                        CALL    GetByteFromTX2_Queue
                        BRA     FlushSerial2_RXTX_LocalMode
FlushSerial2_RXTX_LocalModeRet:
                        RETURN
#endif
