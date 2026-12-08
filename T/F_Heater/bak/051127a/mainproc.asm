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
_IgnitionOn             EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    IgnitionOn
_IgnitionOff            EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    IgnitionOff
_Cleaning               EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    Cleaning
_CleaningFinished       EQU     ($-MainProcessBranchTable)       ; 
                        GOTO    CleaningFinished
MainProcessBranchTableEnd       EQU     $
_NumberOfMainProcessStates      EQU     MainProcessBranchTableEnd-MainProcessBranchTable
MainProcessError:            
; System error
                        MOVLW   _MainProcessError  ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
MainProcessInit:
; reset outputs
                        CALL    DieselFuelOff
                        CALL    OilFuelOff

                        MOVLW   _IgnitionOff
                        MOVWF   MainProcessState
                        RETURN

;--------------------------------------------------------------------
IgnitionOn:
                        CALL    DisplayTemperature
                        CALL    SetFuelDependingOnTemp

; check button
;                        BTFSC   Button0_Flags,_ButtonCurrentlyPressed
;                        GOTO    IgnitionOnCL

                        CALL    ReadIgnitionStatus
                        BTFSC   STATUS,Z
                        GOTO    IgnitionOn01
; ignition is OFF
                        BTFSC   Flag,_DieselFuel
                        GOTO    IgnitionOn00
                        MOVLW   D'20'
                        MOVWF   LoopCounter
IgnitionOffBadLoop00:
                    BCF     INTCON,GIE
                        CALL    SelectNone
                    CALL    Buzzer01
                    BSF     INTCON,GIE
                CALL    SetScreenToOFF
#if 1
                        CALL    SetSecondTimeout        ; $$$
                        CALL    ClearElapsedTime
IgnitionOffBadLoop01:
                        CALL    ReadIgnitionStatus
                        BTFSC   STATUS,Z
                        GOTO    IgnitionOffBadLoopExit  ; false detection
; OFF
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    IgnitionOffBadLoop01
                        DECFSZ  LoopCounter,f
                        GOTO    IgnitionOffBadLoop00
IgnitionOffBadLoopExit:
#endif
IgnitionOn00:
                        MOVLW   _IgnitionOff
                        MOVWF   MainProcessState
                        GOTO    IgnitionOnRet
; Ignition is ON
IgnitionOn01:
                        CALL    ReadLevelSensorStatus
                        BTFSS   STATUS,Z
                        CALL    LowDieselFuelAlarm
; check button to start cleaning
                        BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                        GOTO    IgnitionOn01A
; pressed
                        BTFSC     Flag,_SetButtonFirstEntry
                        GOTO    IgnitionOn01B
                        BSF     Flag,_SetButtonFirstEntry
; change state
                        CALL    SetSecondTimeout
                        CALL    ClearElapsedTime
                        MOVLW   0x04        ; as BCD digit (0x00..0x09)
                        MOVWF   CountdownH
                        CLRF    CountdownL
; set flag
                        BSF     Flag,_SetButtonFirstEntry
                        MOVLW   _Cleaning
                        MOVWF   MainProcessState
                        GOTO    IgnitionOnRet
; button not pressed
IgnitionOn01A:
                        BCF     Flag,_SetButtonFirstEntry
                        GOTO    IgnitionOn01F
; flag was set (from previous state)
IgnitionOn01B:
                        GOTO    IgnitionOn01F
IgnitionOn01F:
                        GOTO    IgnitionOnRet
IgnitionOnRet:
                        RETURN

;--------------------------------------------------------------------
IgnitionOff:
                        CALL    SetScreenToMinus
;                        CALL    DisplayTemperature
;                        CALL    SetFuelDependingOnTemp
                        CALL    DieselFuelOff
                        CALL    OilFuelOff

                        CALL    ReadIgnitionStatus
                        BTFSS   STATUS,Z
                        GOTO    IgnitionOffO1
; ignition is ON
                        BTFSC   Button0_Flags,_ButtonCurrentlyPressed
                        CALL    ButtonConfigurationMode

                        MOVLW   _IgnitionOn
                        MOVWF   MainProcessState
                        GOTO    IgnitionOffRet
IgnitionOffO1:
                        GOTO    IgnitionOffRet
IgnitionOffRet:
                        RETURN

;--------------------------------------------------------------------
Cleaning:
                        CALL    DieselFuelOn
                        CALL    OilFuelOff

                        CALL    ReadIgnitionStatus
                        BTFSC   STATUS,Z
                        GOTO    Cleaning01
; ignition is OFF
;                        BTFSC   Flag,_DieselFuel
;                        GOTO    IgnitionOn00
;                    BCF     INTCON,GIE
;                    CALL    SetScreenToE
;                    CALL    Buzzer
;                    BSF     INTCON,GIE

                        MOVLW   _IgnitionOff
                        MOVWF   MainProcessState
                        GOTO    CleaningRet
Cleaning01:
; ignition is ON
                        CALL    ReadLevelSensorStatus
                        BTFSS   STATUS,Z
                        CALL    LowDieselFuelAlarm
; check button to "cancel" cleaning
                        BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                        GOTO    Cleaning01A
; pressed
                        BTFSC     Flag,_SetButtonFirstEntry
                        GOTO    Cleaning01B
                        BSF     Flag,_SetButtonFirstEntry
; change state
                        MOVLW   _IgnitionOn
                        MOVWF   MainProcessState
                        GOTO    CleaningRet
; button not pressed
Cleaning01A:
                        BCF     Flag,_SetButtonFirstEntry
                        GOTO    Cleaning01F
; flag was set (from previous state)
Cleaning01B:
; do nothing
                        GOTO    Cleaning01G
Cleaning01F:
                        GOTO    Cleaning01G
Cleaning01G:

                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    Cleaning01F2
; timeout
                        MOVF    CountdownL,w
                        BTFSS   STATUS,Z
                        GOTO    Cleaning01A1
; set L to 0x59
                        MOVLW   0x59
                        MOVWF   CountdownL
; dec H byte
                        MOVF    CountdownH,w
                        BTFSS   STATUS,Z
                        GOTO    Cleaning01B1
; countdown finished
                        MOVLW   _IgnitionOff
                        MOVWF   MainProcessState
                        GOTO    CleaningRet
Cleaning01B1:
                        CALL    DecBCD
                        MOVWF   CountdownH
                        GOTO    Cleaning01F1
Cleaning01A1:
                        CALL    DecBCD
                        MOVWF   CountdownL
                        GOTO    Cleaning01F1
Cleaning01F1:
; reactivate timing
                        CALL    SetSecondTimeout
                        CALL    ClearElapsedTime
Cleaning01F2:
; update screen
; result is here
                        MOVF    CountdownH,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit2
                        SWAPF   CountdownL,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit1
                        MOVF    CountdownL,w
                        ANDLW   0x0F
                        MOVWF   EnterDigit0

                        CALL    ReloadLED_Digits
                        BCF     LED_Digit2,_NotSegH

                        GOTO    CleaningRet
Cleaning02:
                        GOTO    CleaningRet
CleaningRet:
                        RETURN

;--------------------------------------------------------------------
CleaningFinished:
                        CALL    SetScreenToMinus
                        RETURN

;--------------------------------------------------------------------
; in: OilTemperature
; out: Flag,_DieselFuel
SetFuelDependingOnTemp:
                        MOVLW   _iEE_Temperature
                        MOVWF   EE_Address
                        CALL    EE_Read
                        SUBWF   OilTemperature,w
                        BTFSS   STATUS,C
                        GOTO    SetFuelDependingOnTemp01        ; OilTemperature<temp
; OilTemperature>=temp
                        BCF     Flag,_DieselFuel
                        CALL    DieselFuelOff
                        CALL    OilFuelOn
                        GOTO    SetFuelDependingOnTempRet
SetFuelDependingOnTemp01:
                        BSF     Flag,_DieselFuel
                        CALL    DieselFuelOn
                        CALL    OilFuelOff
                        GOTO    SetFuelDependingOnTempRet
SetFuelDependingOnTempRet:
                        RETURN

;--------------------------------------------------------------------
ButtonConfigurationMode:
; set initial screen to "---"
                        CALL    SetScreenToMinus
; wait till button released
ButtonConfigurationMode01:
                        CLRWDT
                        CALL    CheckButton0
                        BTFSC   Button0_Flags,_ButtonCurrentlyPressed
                        GOTO    ButtonConfigurationMode01       ; pressed
; released

;--------------------------------------------------------------------
; read values from EEPROM

                        CALL    ReadConfigFromEE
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
; write updated Temperature to EEPROM
                        MOVLW   _iEE_Temperature
                        MOVWF   EE_Address
                        MOVF    UserTemperature,w
                        MOVWF   EE_Data
                        CALL    EE_Write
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
SetScreenToOFF:
                        CALL    GetSym_0
                        MOVWF   LED_Digit2
                        CALL    GetSym_F
                        MOVWF   LED_Digit1
                        MOVWF   LED_Digit0
                        RETURN
;--------------------------------------------------------------------
LowDieselFuelAlarm:
LowDieselFuelAlarmLoop:
                        CALL    ReadIgnitionStatus
                        BTFSS   STATUS,Z
                        GOTO    LowDieselFuelAlarmExit
; ON
                        CALL    ReadLevelSensorStatus
                        BTFSC   STATUS,Z
                        GOTO    LowDieselFuelAlarmExit  ; Diesel fuel level is OK
; LOW
;                        CALL    SetScreenToMinus
                        CALL    SelectNone
                        BCF     INTCON,GIE
                        CALL    Buzzer02
                        BSF     INTCON,GIE
; update LED
                        CALL    GetSym_Space
                        MOVWF   LED_Digit2
                        CALL    GetSym_L
                        MOVWF   LED_Digit1
                        CALL    GetSym_0
                        MOVWF   LED_Digit0

                        CALL    SetSecondTimeout        ; $$$
                        CALL    ClearElapsedTime
LowDieselFuelAlarmLoop01:
                        CALL    ReadIgnitionStatus
                        BTFSS   STATUS,Z
                        GOTO    LowDieselFuelAlarmExit
; ON
                        CALL    ReadLevelSensorStatus
                        BTFSC   STATUS,Z
                        GOTO    LowDieselFuelAlarmExit  ; Diesel fuel level is OK

                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    LowDieselFuelAlarmLoop01
                        GOTO    LowDieselFuelAlarmLoop
LowDieselFuelAlarmExit:
                        RETURN

;--------------------------------------------------------------------
Buzzer01:
#if 1
;--------------------------------------------------------------------
                MOVLW   D'1'    ;D'18'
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
#if 0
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
#endif
#if 1
pit             movf            temp3,w         ;
                movwf           temp4           ;
g               clrwdt                          ;kick dog
                decfsz          temp4,f         ;
                goto            g               ;
                retlw           0               ;
#endif
Buzzer02:
#if 1
                MOVLW   D'1'
                MOVWF   temp
op13:           bsf             flags,0        ;double sweep fast
                movlw           D'200'             ;
                movwf           temp3           ;pitch preset to 25
siren15         bsf             PORTB,_SPEAKER   ;beeper on
                call            pit             ;variable pitch
                bcf             PORTB,_SPEAKER   ;beeper off
                call            pit             ;variable pitch
                decfsz          temp3,f      ;
                goto            siren15         ;
                movlw           D'200'             ;
                movwf           temp3           ;
                DECFSZ          temp,f
                goto            siren15         ;
#endif

