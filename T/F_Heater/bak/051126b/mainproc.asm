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
        MOVLW   D'31'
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



