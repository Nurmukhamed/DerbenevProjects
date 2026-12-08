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
ParseTermParamWord:
; init
                        CLRF    Digit16H
                        CLRF    Digit16L
ParseTermParamWordLoop:
                        MOVF    POSTINC2,w
                        BZ      ParseTermParamWordOk
                        CALL    ParseParamDecimal16
                        BZ      ParseTermParamRetErr
                        BRA     ParseTermParamWordLoop
ParseTermParamWordOk:
                        MOVF	Digit16H,w
                        CALL    IntEE_Write     ;
			CALL	IncIntEE_Address
                        MOVF	Digit16L,w
                        CALL    IntEE_Write     ;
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
DeviceCommandsTable:
_ShowNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show
_SetNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Set
_VerNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Ver
_HelpNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Help
_Show_SensorsNum        EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show_Sensors
_Show_EventsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show_Events
_Show_PowerNum          EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show_Power
_QuestionNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _QuestionData
_DateNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Date
_TimeNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Time
_StatusNum              EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Status
_RebootNum              EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Reboot
_TransparentNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Transparent
_SetDefaultsNum         EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Set_Defaults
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
_Ver:
                        DB      'v','e'
                        DB      'r',0x00

;--------------------------------------------------------------------
_Help:
                        DB      'h','e'
                        DB      'l','p'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Show_Sensors:
                        DB      'S','H'
                        DB      'O','W'
                        DB      '_','S'
                        DB      'E','N'
                        DB      'S','O'
                        DB      'R','S'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Show_Events:
                        DB      'S','H'
                        DB      'O','W'
                        DB      '_','E'
                        DB      'V','E'
                        DB      'N','T'
                        DB      'S',0x00
;--------------------------------------------------------------------
_Show_Power:
                        DB      'S','H'
                        DB      'O','W'
                        DB      '_','P'
                        DB      'O','W'
                        DB      'E','R'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Status:
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_Reboot:
                        DB      'R','E'
                        DB      'B','O'
                        DB      'O','T'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_QuestionData           DB      '?',0x00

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
_Transparent:
                        DB      't','r'
                        DB      'a','n'
                        DB      's','p'
                        DB      'a','r'
                        DB      'e','n'
                        DB      't',0x00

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

                        DW      _LAST_ERROR             ; Byte
                        DW      _EEi_LAST_ERROR         ;
                        DW      (TYPE_BYTE<<8)|D'1'     ; type & length

                        DW      _MIX_TIME	        ; Byte
                        DW      _EEi_MIX_TIME           ;
                        DW      (TYPE_BYTE<<8)|_EEi_MIX_TIME_Length   ; type & length

                        DW      _UseDensitySensor       ; Byte
                        DW      _EEi_UseDensitySensor   ;
                        DW      (TYPE_BYTE<<8)|_EEi_UseDensitySensorLength   ; type & length

                        DW      _Destination_Number     ; Byte
                        DW      _EEi_Destination_Number ;
                        DW      (TYPE_BYTE<<8)|_EEi_Destination_NumberLength   ; type & length

                        DW      _Max_Voltage        	; Word
                        DW      _EEi_Max_Voltage        ;
                        DW      (TYPE_WORD<<8)|_EEi_Max_Voltage_Length   ; type & length

                        DW      _Min_Voltage        	; Word
                        DW      _EEi_Min_Voltage        ;
                        DW      (TYPE_WORD<<8)|_EEi_Min_Voltage_Length   ; type & length

                        DW      _Power_Monitoring        	; byte
                        DW      _EEi_Power_Monitoring        ;
                        DW      (TYPE_BYTE<<8)|_EEi_Power_Monitoring_Length   ; type & length

                        DW      _E_Number        	; byte
                        DW      _EEi_E_Number        	;
                        DW      (TYPE_BYTE<<8)|_EEi_E_Number_Length   ; type & length

;                       DW      _CONFIG_PASSWORD        ; String
;                       DW      _EEi_CONFIG_PASSWORD    ; 
;                       DW      (TYPE_STRING<<8)|D'8'   ; type & length

;                       DW      _SYSTEM_PASSWORD        ; String
;                       DW      _EEi_SYSTEM_PASSWORD    ; 
;                       DW      (TYPE_STRING<<8)|D'7'   ; type & length

;                        DW      _SERIAL1_BAUDRATE       ; Word
;                        DW      _EEi_SERIAL1_BAUDRATE   ;
;                        DW      (TYPE_STRING<<8)|D'7'     ; type & length

;                        DW      _SERIAL2_BAUDRATE       ; Word
;                        DW      _EEi_SERIAL2_BAUDRATE   ;
;                        DW      (TYPE_STRING<<8)|D'7'     ; type & length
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
;--------------------------------------------------------------------
_LAST_ERROR:
                        DB      'L','A'
                        DB      'S','T'
                        DB      '_','E'
                        DB      'R','R'
                        DB      'O','R'
			DB	0x00,0x00

;--------------------------------------------------------------------
_MIX_TIME:
                        DB      'M','I'
                        DB      'X','_'
                        DB      'T','I'
                        DB      'M','E'
			DB	0x00,0x00
;--------------------------------------------------------------------
_UseDensitySensor:
                        DB      'U','S'
                        DB      'E','D'
                        DB      'E','N'
                        DB      'S','I'
                        DB      'T','Y'
                        DB      'S','E'
                        DB      'N','S'
                        DB      'O','R'
			DB	0x00,0x00
;--------------------------------------------------------------------
_Destination_Number:
                        DB      'D','E'
                        DB      'S','T'
                        DB      'I','N'
                        DB      'A','T'
                        DB      'I','O'
                        DB      'N','_'
                        DB      'N','U'
                        DB      'M','B'
                        DB      'E','R'
			DB	0x00,0x00
;--------------------------------------------------------------------
_Min_Voltage:
                        DB      'M','I'
                        DB      'N','_'
                        DB      'V','O'
                        DB      'L','T'
                        DB      'A','G'
                        DB      'E',0x00
;--------------------------------------------------------------------
_Max_Voltage:
                        DB      'M','A'
                        DB      'X','_'
                        DB      'V','O'
                        DB      'L','T'
                        DB      'A','G'
                        DB      'E',0x00
;--------------------------------------------------------------------
_Power_Monitoring:
                        DB      'P','O'
                        DB      'W','E'
                        DB      'R','_'
                        DB      'M','O'
                        DB      'N','I'
                        DB      'T','O'
                        DB      'R','I'
                        DB      'N','G'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_E_Number:
                        DB      'E','_'
                        DB      'N','U'
                        DB      'M','B'
                        DB      'E','R'
                        DB      0x00,0x00

;--------------------------------------------------------------------
