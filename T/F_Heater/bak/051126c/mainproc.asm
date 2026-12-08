;--------------------------------------------------------------------
; Main process

; constants used:
;_MainProcessError      EQU     0x00

;--------------------------------------------------------------------
; Used memory:
;MainProcessState       EQU     BASERAM+0x00
;MainProcessOffset      EQU     BASERAM+0x01

;--------------------------------------------------------------------
MainProcess:
                        MOVLW   _NumberOfMainProcessStates
                        SUBWF   MainProcessState,w                 ; W:=State-nn
                        BTFSC   STATUS,C
                        GOTO    MainProcessError             ; C=0 if (-)
                        MOVF    MainProcessState,w
                        MOVWF   MainProcessOffset

                        MOVLW   LOW MainProcessBranchTable               ;
                        ADDWF   MainProcessOffset,f                ; Offset is [00..10h]
                        MOVLW   HIGH MainProcessBranchTable
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    MainProcessOffset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
MainProcessBranchTable:
_MainProcessInit        EQU     ($-MainProcessBranchTable)       ; 0x00
                        GOTO    MainProcessInit
_WaitForIgnitionOn      EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    WaitForIgnitionOn
_ConfigurationMode      EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    ConfigurationMode
_IgnitionOn             EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    IgnitionOn
_IgnitionOff            EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    IgnitionOff
MainProcessBranchTableEnd       EQU     $
_NumberOfMainProcessStates      EQU     MainProcessBranchTableEnd-MainProcessBranchTable
MainProcessError:            
; System error
                        MOVLW   _MainProcessError  ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
MainProcessInit:
; reset outputs
                        MOVLW   _WaitForIgnitionOn
                        MOVWF   MainProcessState
                        RETURN
;--------------------------------------------------------------------
WaitForIgnitionOn:
                        CALL    ReadIgnitionStatus
                        BTFSS   STATUS,Z
                        GOTO    WaitForIgnitionOnO1
; ignition is ON
                        BTFSC   Button0_Flags,_ButtonCurrentlyPressed
                        CALL    ButtonConfigurationMode

                        MOVLW   _IgnitionOn
                        MOVWF   MainProcessState
                        GOTO    WaitForIgnitionOnRet
WaitForIgnitionOnO1:
; ignition is OFF
; set screen to "---"
                        CALL    SetScreenToMinus
                        GOTO    WaitForIgnitionOnRet
WaitForIgnitionOnRet:
                        RETURN

;--------------------------------------------------------------------
ConfigurationMode:
                        RETURN

;--------------------------------------------------------------------
IgnitionOn:
                        CALL    DisplayTemperature
                        CALL    SetFuelDependingOnTemp
;                    CALL    DieselFuelOff
;                    CALL    OilFuelOn

                        CALL    ReadIgnitionStatus
                        BTFSC   STATUS,Z
                        GOTO    IgnitionOnO1
; ignition is OFF
                    BCF     INTCON,GIE
                    CALL        SetScreenToE
                    CALL    Buzzer
                    BSF     INTCON,GIE
                        MOVLW   _IgnitionOff
                        MOVWF   MainProcessState
                        GOTO    IgnitionOnRet
IgnitionOnO1:
                        GOTO    IgnitionOnRet
IgnitionOnRet:
                        RETURN

;--------------------------------------------------------------------
IgnitionOff:
                        CALL    DisplayTemperature
                        CALL    SetFuelDependingOnTemp

                        CALL    ReadIgnitionStatus
                        BTFSS   STATUS,Z
                        GOTO    IgnitionOffO1
; ignition is ON
                    BCF     INTCON,GIE
                    CALL        SetScreenToE
                    CALL    Buzzer
                    BSF     INTCON,GIE
                        MOVLW   _IgnitionOn
                        MOVWF   MainProcessState
                        GOTO    IgnitionOffRet
IgnitionOffO1:
                        GOTO    IgnitionOffRet
IgnitionOffRet:
                        RETURN

;--------------------------------------------------------------------
; in: OilTemperature
; 
SetFuelDependingOnTemp:
                        MOVLW   _iEE_Temperature
                        MOVWF   EE_Address
                        CALL    EE_Read
; $$$ for testing only
        MOVLW   D'33'
;                        MOVWF   temp
;                        MOVF    temp,w
                        SUBWF   OilTemperature,w
                        BTFSS   STATUS,C
                        GOTO    SetFuelDependingOnTemp01        ; OilTemperature<temp
; OilTemperature>=temp
                        CALL    DieselFuelOff
                        CALL    OilFuelOn
                        GOTO    SetFuelDependingOnTempRet
SetFuelDependingOnTemp01:
                        CALL    DieselFuelOn
                        CALL    OilFuelOff
                        GOTO    SetFuelDependingOnTempRet
SetFuelDependingOnTempRet:
                        RETURN

;--------------------------------------------------------------------
ButtonConfigurationMode:
; set initial screen to '---','   '
                        MOVLW   _MinusSign
                        CALL    GetLED_Digit
                        MOVWF   LED_Digit0
                        MOVWF   LED_Digit1
                        MOVWF   LED_Digit2
; wait till button released
ButtonConfigurationMode01:
                        CLRWDT
                        CALL    CheckButton0
                        BTFSC   Button0_Flags,_ButtonCurrentlyPressed
                        GOTO    ButtonConfigurationMode01       ; pressed
; released

;--------------------------------------------------------------------
; read values from EEPROM

;;                        CALL    ReadConfigFromEE
;;                        MOVF    MaxVoltageL,w
        MOVLW   D'50'
        MOVWF   UserTemperature
                        MOVWF   BinL
                        CLRF    BinH

                        CALL    BIN2BCD
; result is here
                        MOVF    bcd2,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit2
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit1
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit0

;                       MOVLW   0x00
;                       MOVWF   EnterDigit0
;                       MOVWF   EnterDigit1
;                       MOVWF   EnterDigit2

                        CALL    ReloadLED_Digits

                        CALL    SetButtonConfigTimeout
                        CALL    ClearElapsedTime
; Modify digit 2
                        CALL    UpdateLED_FlagsInit
                        MOVLW   (1<<_DisableSeg2)|(1<<_DisableSeg1)|(1<<_DisableSeg0)
                        MOVWF   LED_FlagsMask
                BCF     Flag,_SetButtonFirstEntry
                BSF     Flag,_CountUp
ConfigModeMD_L01:
                        CLRWDT
;                        CALL    ConfigLoopDelay
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSC   STATUS,Z
                        GOTO    ConfigModeMD_L01Fin0
                        CALL    CheckButton0
                        BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                        GOTO    ConfigModeMD_L01N    ;  not pressed
; button pressed
                        CALL    ClearElapsedTime
; check first entry flag
                BTFSC   Flag,_SetButtonFirstEntry
                GOTO    ConfigModeMD_L01B               ; already done
; set flag
                        BSF     Flag,_SetButtonFirstEntry
; toggle flag
                MOVLW   (1<<_CountUp)
                XORWF   Flag,f
                GOTO    ConfigModeMD_L01B
ConfigModeMD_L01N:
                BCF     Flag,_SetButtonFirstEntry
ConfigModeMD_L01B:
                BTFSS   Button0_Flags,_ButtonTimeout
                GOTO    ConfigModeMD_L01B1
                CALL    UpdateUserTemperature
                BCF     Button0_Flags,_ButtonTimeout
;                CALL    ClearButton0_Counter
                CALL    ReloadLED_Digits
ConfigModeMD_L01B1:

                        CALL    UpdateLED_Flags
                        GOTO    ConfigModeMD_L01
ConfigModeMD_L01Fin0:
; re-enable selected digit
                        BCF     LED_Flags,_DisableSeg2
                        BCF     LED_Flags,_DisableSeg1
                        BCF     LED_Flags,_DisableSeg0
                        RETURN
;--------------------------------------------------------------------
ConfigLoopDelay:
                        MOVLW   0xFF
                        MOVWF   DelayValueH
ConfigLoopDelay01:
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        NOP
                        DECFSZ  DelayValueH,f
                        GOTO    ConfigLoopDelay01
                        RETURN

;--------------------------------------------------------------------
; in: Flag,_CountUp
; in/out: UserTemperature
UpdateUserTemperature:

                        BTFSS   Flag,_CountUp
                        GOTO    UpdateUserTemperatureM01
; increment
                        INCF    UserTemperature,f
                        MOVLW   _UserTemperatureHigh
                        SUBWF   UserTemperature,w
                        BTFSC   STATUS,C
                        DECF    UserTemperature,f
                        GOTO    UpdateUserTemperatureRet
UpdateUserTemperatureM01:
; decrement
                        DECF    UserTemperature,f
                        MOVLW   _UserTemperatureLow
                        SUBWF   UserTemperature,w
                        BTFSS   STATUS,C
                        INCF    UserTemperature,f
                        GOTO    UpdateUserTemperatureRet
UpdateUserTemperatureRet:
                        MOVF    UserTemperature,w
                        MOVWF   BinL
                        CLRF    BinH

                        CALL    BIN2BCD
; result is here
                        MOVF    bcd2,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit2
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit1
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit0

;                        CALL    ReloadLED_Digits
                        RETURN

;--------------------------------------------------------------------
SetScreenToE:
                        MOVLW   0x0E
                        CALL    GetLED_Digit
                        MOVWF   LED_Digit0
                        CALL    Refresh0
                        RETURN
;--------------------------------------------------------------------
Buzzer:
#if 1
;--------------------------------------------------------------------
                MOVLW   D'18'
                MOVWF   temp
op6:            bsf             flags,0        ;two tone high pitch
                movlw           2               ;sweep delay timer
                movwf           temp1           ;
                movlw           D'255'             ;
                movwf           temp2           ;sweep = 255
                movlw           D'50'              ;
                movwf           temp3           ;pitch preset to 25
siren6          bsf             PORTB,_SPEAKER   ;beeper on
                call            pit             ;variable pitch
                bcf             PORTB,_SPEAKER   ;beeper off
                call            pit             ;variable pitch
                decfsz          temp1,f      ;delay sweep
                goto            siren6          ;

                movlw           2               ;reset delayed sweep
                movwf           temp1           ;
                decfsz          temp2,f      ;sweep timer
                goto            siren6          ;
                btfsc           flags,0        ;test if high or low
                goto            m5              ;
                goto            m6              ;
m5              movlw           D'20'              ;
                movwf           temp3           ;
                bcf             flags,0        ;
                goto            siren6          ;
m6              movlw           D'50'              ;
                movwf           temp3           ;
                bsf             flags,0        ;
                DECFSZ          temp,f
                goto            siren6          ;
                RETURN
#endif
#if 1
; buzzer
                MOVLW   D'255'
                MOVWF   temp
op9:            movlw           D'40'              ;buzzer
                movwf           temp3           ;pitch preset to 25
                movlw           2               ;
                movwf           length          ;lenth timer
siren10         bsf             PORTB,_SPEAKER  ;beeper on
                call            pit             ;variable pitch
                bcf             PORTB,_SPEAKER  ;beeper off
                call            pit             ;variable pitch
                decfsz          length,f        ;
                goto            siren10         ;
                movlw           2               ;reset lenth timer
                movwf           length          ;
                movlw           D'255'          ;
                movwf           temp3           ;pitch preset to 25
siren11         bsf             PORTB,_SPEAKER  ;beeper on
                call            pit             ;variable pitch
                bcf             PORTB,_SPEAKER  ;beeper off
                call            pit             ;variable pitch
                decfsz          length,f        ;
                goto            siren11         ;
                movlw           2               ;reset lenth timer
                movwf           length          ;
                DECFSZ          temp,f
                goto            op9             ;
                RETURN

pit             movf            temp3,w         ;
                movwf           temp4           ;
g               clrwdt                          ;kick dog
                decfsz          temp4,f         ;
                goto            g               ;
                retlw           0               ;
#endif
