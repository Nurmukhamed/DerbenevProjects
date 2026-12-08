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
#if 0
; get next string number (if wildcards used)
GetParameterNumberNext:
                        RETURN
#endif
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
ErrorParsingCmdParamValueMsg:
                        DB      CR,LF
                        DB      'I','n'
                        DB      'c','o'
                        DB      'r','r'
                        DB      'e','c'
                        DB      't',' '
                        DB      'v','a'
                        DB      'l','u'
                        DB      'e',CR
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
NotCompletedMsg:
                        DB      CR,LF
                        DB      'N','o'
                        DB      't',' '
                        DB      'c','o'
                        DB      'm','p'
                        DB      'l','e'
                        DB      't','e'
                        DB      'd','.'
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
_SetDefaultsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Set_Defaults
_ClearErrorsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Clear_Errors
_LoopbackTestNum        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Loopback_Test
_RelayTestNum           EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Relay_Test
_RAM_TestNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RAM_Test
_ET_Num	                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _ET
_InputsTestNum          EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Inputs_Test
_ModemTestNum           EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Modem_Test
_SerialTestNum          EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Serial_Test
_SetSystemPasswordNum   EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_SYSTEM_PASSWORD
_SetConfigPasswordNum   EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_CONFIG_PASSWORD
_TransparentCom1_Num    EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _TRANSPARENT_COM1
_TransparentCom2_Num    EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _TRANSPARENT_COM2
_Data_Num               EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _DATA_
_DataOkNum              EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _DATA_OK
_UpdateX_Num            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _UpdateX
_ShowCountersNum        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show_Counters
_QuitNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Quit_
_SHOW_RELAYS_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SHOW_RELAYS_
_RESET_RELAYS_Num       EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAYS_
_SET_RELAY01_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY01_
_RESET_RELAY01_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY01_
_SET_RELAY02_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY02_
_RESET_RELAY02_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY02_
_SET_RELAY03_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY03_
_RESET_RELAY03_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY03_
_SET_RELAY04_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY04_
_RESET_RELAY04_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY04_
_SET_RELAY05_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY05_
_RESET_RELAY05_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY05_
_SET_RELAY06_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY06_
_RESET_RELAY06_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY06_
_SET_RELAY07_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY07_
_RESET_RELAY07_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY07_
_SET_RELAY08_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY08_
_RESET_RELAY08_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY08_
_SET_RELAY09_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY09_
_RESET_RELAY09_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY09_
_SET_RELAY10_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY10_
_RESET_RELAY10_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY10_
_SET_RELAY11_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY11_
_RESET_RELAY11_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY11_
_SET_RELAY12_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY12_
_RESET_RELAY12_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY12_
_SET_RELAY13_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY13_
_RESET_RELAY13_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY13_
_SET_RELAY14_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY14_
_RESET_RELAY14_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY14_
_SET_RELAY15_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY15_
_RESET_RELAY15_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY15_
_SET_RELAY16_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY16_
_RESET_RELAY16_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY16_
_SET_RELAY17_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY17_
_RESET_RELAY17_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY17_
_SET_RELAY18_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY18_
_RESET_RELAY18_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY18_
_SET_RELAY19_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY19_
_RESET_RELAY19_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY19_
_SET_RELAY20_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY20_
_RESET_RELAY20_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY20_
_SET_RELAY21_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY21_
_RESET_RELAY21_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY21_
_SET_RELAY22_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY22_
_RESET_RELAY22_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY22_
_SET_RELAY23_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY23_
_RESET_RELAY23_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY23_
_SET_RELAY24_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY24_
_RESET_RELAY24_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY24_
_SET_RELAY25_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY25_
_RESET_RELAY25_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY25_
_SET_RELAY26_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY26_
_RESET_RELAY26_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY26_
_SET_RELAY27_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY27_
_RESET_RELAY27_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY27_
_SET_RELAY28_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY28_
_RESET_RELAY28_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY28_
_SET_RELAY29_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY29_
_RESET_RELAY29_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY29_
_SET_RELAY30_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY30_
_RESET_RELAY30_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY30_
_SET_RELAY31_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY31_
_RESET_RELAY31_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY31_
_SET_RELAY32_Num        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _SET_RELAY32_
_RESET_RELAY32_Num      EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _RESET_RELAY32_
_BYE_Num		EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
			DW      _BYE_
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
_ET:
                        DB      'E','T'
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
_Serial_Test:
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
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
_TRANSPARENT_COM1:
                        DB      'T','R'
                        DB      'A','N'
                        DB      'S','P'
                        DB      'A','R'
                        DB      'E','N'
                        DB      'T','_'
                        DB      'C','O'
                        DB      'M','1'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_TRANSPARENT_COM2:
                        DB      'T','R'
                        DB      'A','N'
                        DB      'S','P'
                        DB      'A','R'
                        DB      'E','N'
                        DB      'T','_'
                        DB      'C','O'
                        DB      'M','2'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_DATA_:
                        DB      'D','A'
                        DB      'T','A'
                        DB      '?',0x00

;--------------------------------------------------------------------
_DATA_OK:
                        DB      'D','A'
                        DB      'T','A'
                        DB      '_','O'
                        DB      'K',0x00

;--------------------------------------------------------------------
_UpdateX:
                        DB      'U','P'
                        DB      'D','A'
                        DB      'T','E'
                        DB      'X',0x00

;--------------------------------------------------------------------
_Show_Counters:
                        DB      'S','H'
                        DB      'O','W'
                        DB      '_','C'
                        DB      'O','U'
                        DB      'N','T'
                        DB      'E','R'
                        DB      'S',0x00

;--------------------------------------------------------------------
_Quit_:
                        DB      'Q','U'
                        DB      'I','T'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_QuestionData           DB      '?',0x00

;--------------------------------------------------------------------
_SHOW_RELAYS_:
                        DB      'S','H'
                        DB      'O','W'
                        DB      '_','R'
                        DB      'E','L'
                        DB      'A','Y'
                        DB      'S',0x00
;--------------------------------------------------------------------
_RESET_RELAYS_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','S'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_SET_RELAY01_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '1',0x00
;--------------------------------------------------------------------
_RESET_RELAY01_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '1',0x00
;--------------------------------------------------------------------
_SET_RELAY02_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '2',0x00
;--------------------------------------------------------------------
_RESET_RELAY02_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '2',0x00
;--------------------------------------------------------------------
_SET_RELAY03_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '3',0x00
;--------------------------------------------------------------------
_RESET_RELAY03_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '3',0x00
;--------------------------------------------------------------------
_SET_RELAY04_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '4',0x00
;--------------------------------------------------------------------
_RESET_RELAY04_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '4',0x00
;--------------------------------------------------------------------
_SET_RELAY05_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '5',0x00
;--------------------------------------------------------------------
_RESET_RELAY05_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '5',0x00
;--------------------------------------------------------------------
_SET_RELAY06_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '6',0x00
;--------------------------------------------------------------------
_RESET_RELAY06_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '6',0x00
;--------------------------------------------------------------------
_SET_RELAY07_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '7',0x00
;--------------------------------------------------------------------
_RESET_RELAY07_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '7',0x00
;--------------------------------------------------------------------
_SET_RELAY08_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '8',0x00
;--------------------------------------------------------------------
_RESET_RELAY08_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '8',0x00
;--------------------------------------------------------------------
_SET_RELAY09_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '9',0x00
;--------------------------------------------------------------------
_RESET_RELAY09_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','0'
                        DB      '9',0x00
;--------------------------------------------------------------------
_SET_RELAY10_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '0',0x00
;--------------------------------------------------------------------
_RESET_RELAY10_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '0',0x00
;--------------------------------------------------------------------
_SET_RELAY11_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '1',0x00
;--------------------------------------------------------------------
_RESET_RELAY11_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '1',0x00
;--------------------------------------------------------------------
_SET_RELAY12_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '2',0x00
;--------------------------------------------------------------------
_RESET_RELAY12_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '2',0x00
;--------------------------------------------------------------------
_SET_RELAY13_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '3',0x00
;--------------------------------------------------------------------
_RESET_RELAY13_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '3',0x00
;--------------------------------------------------------------------
_SET_RELAY14_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '4',0x00
;--------------------------------------------------------------------
_RESET_RELAY14_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '4',0x00
;--------------------------------------------------------------------
_SET_RELAY15_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '5',0x00
;--------------------------------------------------------------------
_RESET_RELAY15_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '5',0x00
;--------------------------------------------------------------------
_SET_RELAY16_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '6',0x00
;--------------------------------------------------------------------
_RESET_RELAY16_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '6',0x00
;--------------------------------------------------------------------
_SET_RELAY17_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '7',0x00
;--------------------------------------------------------------------
_RESET_RELAY17_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '7',0x00
;--------------------------------------------------------------------
_SET_RELAY18_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '8',0x00
;--------------------------------------------------------------------
_RESET_RELAY18_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '8',0x00
;--------------------------------------------------------------------
_SET_RELAY19_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '9',0x00
;--------------------------------------------------------------------
_RESET_RELAY19_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','1'
                        DB      '9',0x00
;--------------------------------------------------------------------
_SET_RELAY20_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '0',0x00
;--------------------------------------------------------------------
_RESET_RELAY20_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '0',0x00
;--------------------------------------------------------------------
_SET_RELAY21_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '1',0x00
;--------------------------------------------------------------------
_RESET_RELAY21_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '1',0x00
;--------------------------------------------------------------------
_SET_RELAY22_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '2',0x00
;--------------------------------------------------------------------
_RESET_RELAY22_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '2',0x00
;--------------------------------------------------------------------
_SET_RELAY23_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '3',0x00
;--------------------------------------------------------------------
_RESET_RELAY23_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '3',0x00
;--------------------------------------------------------------------
_SET_RELAY24_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '4',0x00
;--------------------------------------------------------------------
_RESET_RELAY24_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '4',0x00
;--------------------------------------------------------------------
_SET_RELAY25_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '5',0x00
;--------------------------------------------------------------------
_RESET_RELAY25_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '5',0x00
;--------------------------------------------------------------------
_SET_RELAY26_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '6',0x00
;--------------------------------------------------------------------
_RESET_RELAY26_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '6',0x00
;--------------------------------------------------------------------
_SET_RELAY27_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '7',0x00
;--------------------------------------------------------------------
_RESET_RELAY27_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '7',0x00
;--------------------------------------------------------------------
_SET_RELAY28_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '8',0x00
;--------------------------------------------------------------------
_RESET_RELAY28_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '8',0x00
;--------------------------------------------------------------------
_SET_RELAY29_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '9',0x00
;--------------------------------------------------------------------
_RESET_RELAY29_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','2'
                        DB      '9',0x00
;--------------------------------------------------------------------
_SET_RELAY30_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','3'
                        DB      '0',0x00
;--------------------------------------------------------------------
_RESET_RELAY30_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','3'
                        DB      '0',0x00
;--------------------------------------------------------------------
_SET_RELAY31_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','3'
                        DB      '1',0x00
;--------------------------------------------------------------------
_RESET_RELAY31_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','3'
                        DB      '1',0x00
;--------------------------------------------------------------------
_SET_RELAY32_:
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','3'
                        DB      '2',0x00
;--------------------------------------------------------------------
_RESET_RELAY32_:
                        DB      'R','E'
                        DB      'S','E'
                        DB      'T','_'
                        DB      'R','E'
                        DB      'L','A'
                        DB      'Y','3'
                        DB      '2',0x00

;--------------------------------------------------------------------
_BYE_:
                        DB      'B','Y'
                        DB      'E',0x00

;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam (bits 6..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
                        DW      _SITE_ID                ; S
                        DW      _EEi_SITE_ID            ;
                        DW      (TYPE_STRING<<8)|_EEi_SITE_ID_Length  ; type & length

                        DW      _SERIAL_NUMBER          ; S
                        DW      _EEi_SERIAL_NUMBER      ;
                        DW      (TYPE_STRING<<8)|_EEi_SERIAL_NUMBER_Length   ; type & length

                        DW      _DIALOUT_RETRIES        ; Byte
                        DW      _EEi_DIALOUT_RETRIES    ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _LAST_ERROR             ; Byte
                        DW      _EEi_LAST_ERROR         ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

;                       DW      _CONFIG_PASSWORD        ; String
;                       DW      _EEi_CONFIG_PASSWORD    ; 
;                       DW      (TYPE_STRING<<8)|D'8'   ; type & length

;                       DW      _SYSTEM_PASSWORD        ; String
;                       DW      _EEi_SYSTEM_PASSWORD    ; 
;                       DW      (TYPE_STRING<<8)|D'7'   ; type & length

                        DW      _MODEM_INIT_STRING      ; String
                        DW      _EEi_MODEM_INIT_STRING  ; 
                        DW      (TYPE_STRING<<8)|D'32'  ; type & length

                        DW      _DIALOUT_STRING         ; String
                        DW      _EEi_DIALOUT_STRING     ; 
                        DW      (TYPE_STRING<<8)|D'32'  ; type & length

                        DW      _PASSWORD_TO_SEB        ; String
                        DW      _EEi_PASSWORD_TO_SEB    ; 
                        DW      (TYPE_STRING<<8)|D'8'   ; type & length

                        DW      _PASSWORD_FROM_SEB      ; String
                        DW      _EEi_PASSWORD_FROM_SEB  ; 
                        DW      (TYPE_STRING<<8)|D'8'   ; type & length

                        DW      _COM1_NAME              ; S
                        DW      _EEi_COM1_NAME          ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _COM2_NAME              ; S
                        DW      _EEi_COM1_NAME          ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _COM1_MODE              ; Byte
                        DW      _EEi_COM1_MODE          ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _COM2_MODE              ; Byte
                        DW      _EEi_COM2_MODE          ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _HOST_MODE              ; Byte
                        DW      _EEi_HOST_MODE          ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _SENSOR_ID01            ; S
                        DW      _EEi_SENSOR_ID01        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID02            ; S
                        DW      _EEi_SENSOR_ID02        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID03            ; S
                        DW      _EEi_SENSOR_ID03        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID04            ; S
                        DW      _EEi_SENSOR_ID04        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID05            ; S
                        DW      _EEi_SENSOR_ID05        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID06            ; S
                        DW      _EEi_SENSOR_ID06        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID07            ; S
                        DW      _EEi_SENSOR_ID07        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID08            ; S
                        DW      _EEi_SENSOR_ID08        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID09            ; S
                        DW      _EEi_SENSOR_ID09        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID10            ; S
                        DW      _EEi_SENSOR_ID10        ;
                        DW      (TYPE_STRING<<8)|D'15'  ; type & length

                        DW      _SENSOR_ID11            ; S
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

                        DW      _SERIAL1_BAUDRATE       ; Word
                        DW      _EEi_SERIAL1_BAUDRATE   ;
                        DW      (TYPE_STRING<<8)|D'7'     ; type & length

                        DW      _SERIAL2_BAUDRATE       ; Word
                        DW      _EEi_SERIAL2_BAUDRATE   ;
                        DW      (TYPE_STRING<<8)|D'7'     ; type & length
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
_LAST_ERROR:
                        DB      'L','A'
                        DB      'S','T'
                        DB      '_','E'
                        DB      'R','R'
                        DB      'O','R'
                        DB      0x00,0x00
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
                        DB      'M','2'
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
_HOST_MODE:
                        DB      'H','O'
                        DB      'S','T'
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
                        DB      'M','2'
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
_SERIAL1_BAUDRATE:
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '1','_'
                        DB      'B','A'
                        DB      'U','D'
                        DB      'R','A'
                        DB      'T','E'
                        DB      0x00,0x00
_SERIAL2_BAUDRATE:
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '2','_'
                        DB      'B','A'
                        DB      'U','D'
                        DB      'R','A'
                        DB      'T','E'
                        DB      0x00,0x00

;--------------------------------------------------------------------
