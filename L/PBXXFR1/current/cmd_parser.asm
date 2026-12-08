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
_VerNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Ver
_HelpNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Help
_QuestionNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _QuestionData
;_SetDefaultsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
;                        DW      _Set_Defaults
_TestNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Test
_RecordNum              EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Record
_PlayNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Play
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
_Play:
                        DB      'p','l'
                        DB      'a','y'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Record:
                        DB      'r','e'
                        DB      'c','o'
                        DB      'r','d'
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
_Test:
                        DB      'T','E'
                        DB      'S','T'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Exit:
                        DB      'E','X'
                        DB      'I','T'
                        DB      0x00,0x00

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
                        DW      _OPERATOR_NUMBER        ; S
                        DW      _EEi_OPERATOR_NUMBER    ;
                        DW      (TYPE_STRING<<8)|_EEi_OPERATOR_NUMBER_Length  ; type & length

                        DW      _SERIAL_NUMBER          ; S
                        DW      _EEi_SERIAL_NUMBER      ;
                        DW      (TYPE_STRING<<8)|_EEi_SERIAL_NUMBER_Length   ; type & length

                        DW      _OH_VOLTAGE             ; Byte
                        DW      _EEi_OH_VOLTAGE         ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _NUMBER_LENGTH          ; Byte
                        DW      _EEi_NUMBER_LENGTH      ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _FLASH_TIME             ; Word
                        DW      _EEi_FLASH_TIME         ;
                        DW      (TYPE_WORD<<8)|D'1'     ; type & length

                        DW      _FLASH_WAIT             ; Word
                        DW      _EEi_FLASH_WAIT         ;
                        DW      (TYPE_WORD<<8)|D'1'     ; type & length

; end of parameters
                        DW      0x0000
                        DW      0x0000

                        DW      0x0000
;--------------------------------------------------------------------
_OPERATOR_NUMBER:
                        DB      'O','P'
                        DB      'E','R'
                        DB      'A','T'
                        DB      'O','R'
                        DB      '_','N'
                        DB      'U','M'
                        DB      'B','E'
                        DB      'R',0x00
_SERIAL_NUMBER:
                        DB      'S','E'
                        DB      'R','I'
                        DB      'A','L'
                        DB      '_','N'
                        DB      'U','M'
                        DB      'B','E'
                        DB      'R',0x00
_OH_VOLTAGE:
                        DB      'O','H'
                        DB      '_','V'
                        DB      'O','L'
                        DB      'T','A'
                        DB      'G','E'
                        DB      0x00,0x00

_NUMBER_LENGTH:
                        DB      'N','U'
                        DB      'M','B'
                        DB      'E','R'
                        DB      '_','L'
                        DB      'E','N'
                        DB      'G','T'
                        DB      'H',0x00
_FLASH_TIME:
                        DB      'F','L'
                        DB      'A','S'
                        DB      'H','_'
                        DB      'T','I'
                        DB      'M','E'
                        DB      0x00,0x00
_FLASH_WAIT:
                        DB      'F','L'
                        DB      'A','S'
                        DB      'H','_'
                        DB      'W','A'
                        DB      'I','T'
                        DB      0x00,0x00

;--------------------------------------------------------------------
;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
                        CALL    ConvertCharToDigit
                        BZ      ParseParamDecimal8_Err
                        MOVWF   temp
; check range
                        MOVLW   D'9'+1
                        SUBWF   temp,w
                        BNC     ParseParamDecimal8_Nxt      ; temp<10 (0..9)
; range error
                        BRA     ParseParamDecimal8_Err
ParseParamDecimal8_Nxt:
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
                        BC      ParseParamDecimal8_Overflow
; OK
                        BCF     STATUS,Z
                        RETLW   0x00
ParseParamDecimal8_Overflow:
                        MOVLW   _ParseParamDecimal8_Overflow
                        CALL    CriticalErrorReboot
; clear result on error
                        CLRF    Digit8
                        BRA     ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
ParseParamDecimal8_Err:
                        BSF     STATUS,Z
                        RETLW   0x00

