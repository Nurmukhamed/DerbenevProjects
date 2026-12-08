; Date: 2014-0311a
;------- Project 'T\HMTR' -------
; Status: in progress

#define CLOCK   D'4000000'
#define PIC16F684       0
#define LED_COMMON_ANODE        1
#define DEBUG   0

; to display on LED
#define _VersionDigitH	0x0
#define _VersionDigitL	0x3


                                TITLE   "PROJECT"               
                                LIST P=16F688

#include <p16f688.inc>        ; processor specific variable definitions
;       __CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
        __CONFIG _CP_ON & _WDT_OFF & _BOD_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF & _IESO_OFF & _FCMEN_OFF

                                INCLUDE "ram.asm"
                                INCLUDE "pins.asm"
                                INCLUDE "const.asm"

                                ORG     0000h
        
                                 GOTO    Start           ; 0000
                                NOP                     ; 0001
                                NOP                     ; 0002
                                NOP                     ; 0003
                                GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
Start:
                                CALL    PowerOnInit
        
                                CALL    RelayOff

                                CALL    CheckEE_Valiity

				CALL	ReadBrightnessLevel

                                CALL    LED_RefreshInit

                                CALL    ADC_Init

                                CALL    InitButton0
                                CALL    InitButton1
; clear display
                                CALL    SetScreenToSpace

                                BCF     LED_Flags,_FlashDigit0
                                BCF     LED_Flags,_FlashDigit1
                                BCF     LED_Flags,_FlashDigit2

                                CALL    MainProcessInit

;--------------------------------------------------------------------
MainCycle:
                                CLRWDT
                                CALL    ADC_Process
                                CALL    LED_Refresh
                                CALL    CheckButton0
                                CALL    CheckButton1
                                CALL    MainProcess
                                GOTO    MainCycle

;--------------------------------------------------------------------
MainProcess:
                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                      ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainProcError           ; C=0 if (-)
                                MOVF    MainProcessState,w
                                MOVWF   Offset

                                MOVLW   LOW MainProcessTable            ;
                                ADDWF   Offset,f                ; Offset is [00..10h]
                                MOVLW   HIGH MainProcessTable
                                BTFSC   STATUS,C
                                ADDLW   1
                                MOVWF   PCLATH
                                MOVF    Offset,w                
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessTable:
_MainInitState                  EQU     ($-MainProcessTable)    ; 0x00
                                GOTO    MainInitState           ; 0
_MainPowerupDelayState          EQU     ($-MainProcessTable)    ; 
                                GOTO    MainPowerupDelayState                   ; 
_MainCheckVoltageState          EQU     ($-MainProcessTable)    ; 
                                GOTO    MainCheckVoltageState                   ; 
_MainVerifyLowVoltage           EQU     ($-MainProcessTable)    ; 
                                GOTO    MainVerifyLowVoltage                    ; 
_MainShowULO_Sign               EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowULO_Sign                        ; 
_MainShowULO_Value              EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowULO_Value                       ; 
_MainModifyULO_Value            EQU     ($-MainProcessTable)    ; 
                                GOTO    MainModifyULO_Value                     ; 
_MainShowUHI_Sign               EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowUHI_Sign                        ; 
_MainShowUHI_Value              EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowUHI_Value                       ; 
_MainModifyUHI_Value            EQU     ($-MainProcessTable)    ; 
                                GOTO    MainModifyUHI_Value                     ; 
_MainShowTOF_Sign               EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowTOF_Sign                        ; 
_MainShowTOF_Value              EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowTOF_Value                       ; 
_MainModifyTOF_Value            EQU     ($-MainProcessTable)    ; 
                                GOTO    MainModifyTOF_Value                     ; 
_MainOFF_HI_01                  EQU     ($-MainProcessTable)    ; 
                                GOTO    MainOFF_HI_01                   ; 
_MainOFF_HI_02                  EQU     ($-MainProcessTable)    ; 
                                GOTO    MainOFF_HI_02                   ; 
_MainOFF_HI_03                  EQU     ($-MainProcessTable)    ; 
                                GOTO    MainOFF_HI_03                   ; 
_MainOFF_LO_01                  EQU     ($-MainProcessTable)    ; 
                                GOTO    MainOFF_LO_01                   ; 
_MainOFF_LO_02                  EQU     ($-MainProcessTable)    ; 
                                GOTO    MainOFF_LO_02                   ; 
_MainOFF_LO_03                  EQU     ($-MainProcessTable)    ; 
                                GOTO    MainOFF_LO_03                   ; 
_MainShowVersion                EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowVersion         ; 
_MainShowADC_Value              EQU     ($-MainProcessTable)    ; 
                                GOTO    MainShowADC_Value       ; 
;_MainShowBR_Sign               EQU     ($-MainProcessTable)    ; 
;                                GOTO    MainShowBR_Sign                        ; 
;_MainShowBR_Value              EQU     ($-MainProcessTable)    ; 
;                                GOTO    MainShowBR_Value                       ; 
;_MainModifyBR_Value            EQU     ($-MainProcessTable)    ; 
;                                GOTO    MainModifyBR_Value                     ; 
MainProcessTableEnd             EQU     $
_NumberOfMainProcessStates      EQU     MainProcessTableEnd-MainProcessTable
MainProcError:          
; System error
                                MOVLW   _MainProcError  ; error code
                                GOTO    CriticalError

;--------------------------------------------------------------------
MainProcessInit:
                                MOVLW   _MainInitState
                                GOTO    SetMainProcessState
;--------------------------------------------------------------------
SetMainProcessState:
                                MOVWF   MainProcessState
                                RETURN

;--------------------------------------------------------------------
MainInitState:
                                CALL    SetPowerupTimeout
                                CALL    ClearElapsedTime
                                CALL    SetScreenToDash
; change state
                                MOVLW   _MainPowerupDelayState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
MainPowerupDelayState:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainPowerupDelayStateRet

                                MOVLW   _MainShowADC_Value
                                CALL    SetMainProcessState
;				GOTO	MainPowerupDelayStateRet
MainPowerupDelayStateRet:
                                RETURN

;--------------------------------------------------------------------
MainShowADC_Value:
                                BTFSS   LED_Flags,_ADC_ResultUpdated
                                GOTO    MainShowADC_ValueRet
                                BCF     LED_Flags,_ADC_ResultUpdated

				MOVF	ADC_ResultH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit2
				SWAPF	ADC_ResultL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1

				MOVF	ADC_ResultL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
MainShowADC_ValueRet:
				RETURN

;--------------------------------------------------------------------
MainShowVersion:
                                BTFSC   Button1_Flags,_ButtonCurrentlyPressed
				GOTO	MainShowVersionRet
; change state
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
				GOTO	MainShowVersionRet
MainShowVersionRet:
				RETURN

;--------------------------------------------------------------------
MainCheckVoltageStateInit:
;                                MOVLW   _IntervalCounterValueHigh
;                                MOVWF   IntervalCounterHigh
;                                MOVLW   0x01
;                                MOVWF   IntervalCounterLow
                                BSF     Flag,_FirstEntry
                                RETURN

;--------------------------------------------------------------------
MainCheckVoltageState:
; check buttons
; ignore pressed state if went to here from other states
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                BCF     Flag,_FirstEntry
                                BTFSC   Flag,_FirstEntry
                                GOTO    MainCheckVoltageState0

                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainCheckVoltageState0
; change state
                                CALL    MainShowULO_SignInit
                                MOVLW   _MainShowULO_Sign
                                CALL    SetMainProcessState
                                GOTO    MainCheckVoltageStateRet
MainCheckVoltageState0:

; check high voltage (upon first detection)
                                BTFSC   Flag,_HighVoltageShutoff
                                GOTO    MainCheckVoltageStateHV

; one-time update only to improve speed
                                BTFSS   LED_Flags,_ADC_ResultUpdated
                                GOTO    MainCheckVoltageStateC
                                BCF     LED_Flags,_ADC_ResultUpdated
                                CALL    CopyVoltageToLED
                                CALL    DisableFlash
MainCheckVoltageStateC:
                                CALL    CheckVoltageIfHigh
                                BTFSC   STATUS,Z
                                GOTO    MainCheckVoltageStateHV		; too high voltage

                                CALL    CheckVoltageIfLow
                                BTFSC   STATUS,Z
                                GOTO    MainCheckVoltageStateL		; too low voltage
; voltage is OK
                                GOTO    MainCheckVoltageStateON
; too high voltage
; EMERGENCY OFF (External entry)
EmergencyOffHi:
MainCheckVoltageStateHV:
; disconnect output!
                                CALL    RelayOff
; remember voltage value
                                MOVF    VoltageH,w
                                MOVWF   ActualVoltageH
                                MOVF    VoltageL,w
                                MOVWF   ActualVoltageL

                                CALL    MainOFF_HI_01_Init
                                MOVLW   _MainOFF_HI_01
                                CALL    SetMainProcessState
                                GOTO    MainCheckVoltageStateRet
; low voltage
MainCheckVoltageStateL:
				CALL	MainVerifyLowVoltageInit
				MOVLW	_MainVerifyLowVoltage
				CALL	SetMainProcessState
				GOTO	MainCheckVoltageStateRet

MainCheckVoltageStateON:
; input voltage is in allowed range, activate output
                                CALL    RelayOn
; activate decimal point
                                CALL    SetDecimalPoint

;                                MOVLW   _IntervalCounterValueLow
;                                MOVWF   IntervalCounterLow
MainCheckVoltageStateRet:
                                RETURN

;--------------------------------------------------------------------
MainVerifyLowVoltageInit:
				CALL	Set1secTimeout
				CALL	ClearElapsedTime
				RETURN

;--------------------------------------------------------------------
MainVerifyLowVoltage:
; check high voltage (upon first detection)
                                BTFSC   Flag,_HighVoltageShutoff
                                GOTO    EmergencyOffHi

; one-time update only to improve speed
                                BTFSS   LED_Flags,_ADC_ResultUpdated
                                GOTO    MainVerifyLowVoltageC
                                BCF     LED_Flags,_ADC_ResultUpdated
                                CALL    CopyVoltageToLED
                                CALL    DisableFlash
MainVerifyLowVoltageC:
                                CALL    CheckVoltageIfHigh
                                BTFSC   STATUS,Z
                                GOTO    EmergencyOffHi		; too high voltage

                                CALL    CheckVoltageIfLow
                                BTFSC   STATUS,Z
                                GOTO    MainVerifyLowVoltage01		; too low voltage
; voltage is OK, back toMainCheckVoltageState 
				CALL	MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
				GOTO	MainVerifyLowVoltageRet

MainVerifyLowVoltage01:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainVerifyLowVoltage02
; timeout
; too low voltage during specified time!!!
; disconnect output!
                                CALL    RelayOff
; remember voltage value
                                MOVF    VoltageH,w
                                MOVWF   ActualVoltageH
                                MOVF    VoltageL,w
                                MOVWF   ActualVoltageL

                                CALL    MainOFF_LO_01_Init
                                MOVLW   _MainOFF_LO_01
                                CALL    SetMainProcessState
                                GOTO    MainVerifyLowVoltageRet
MainVerifyLowVoltage02:
                                GOTO    MainVerifyLowVoltageRet
MainVerifyLowVoltageRet:
				RETURN

;--------------------------------------------------------------------
MainShowULO_SignInit:
; turn OFF output in manual modes
                                CALL    RelayOff

                                CALL    SetScreenTo_uLO
                                BCF     Button1_Flags,_ButtonTimeout
                                RETURN

;--------------------------------------------------------------------
MainShowULO_Sign:
; wait for the button to be released
                                BTFSC   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowULO_Sign01
; button not pressed
; change state
                                CALL    MainShowULO_ValueInit
                                MOVLW   _MainShowULO_Value
                                CALL    SetMainProcessState
                                GOTO    MainShowULO_SignRet
MainShowULO_Sign01:
                                BTFSS   Button1_Flags,_ButtonTimeout
                                GOTO    MainShowULO_SignRet
; change state
                                CALL    MainModifyULO_ValueInit
                                MOVLW   _MainModifyULO_Value
                                CALL    SetMainProcessState
MainShowULO_SignRet:
                                RETURN

;--------------------------------------------------------------------
MainShowULO_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime

                                CALL    CopyULO_ToLED
                                BCF     Button1_Flags,_ButtonTimeout
;                               BSF     Flag,_FirstEntry
                                RETURN

;--------------------------------------------------------------------
MainShowULO_Value:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowULO_Value01
; exit if pressed
; change state
                                CALL    MainShowUHI_SignInit
                                MOVLW   _MainShowUHI_Sign
                                CALL    SetMainProcessState
                                GOTO    MainShowULO_ValueRet

MainShowULO_Value01:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainShowULO_ValueRet
; timeout
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
MainShowULO_ValueRet:
                                RETURN

;--------------------------------------------------------------------
MainModifyULO_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime
                                CALL    EnableFlash
                                CALL    CopyULO_ToLED
                                CALL    SetLongPressCounterSm
                                RETURN

;--------------------------------------------------------------------
MainModifyULO_Value:
#if 1
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainModifyULO_Value00
; timeout
                                CALL    SetLongPressCounterLrg
                                CALL    DisableFlash
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
#endif
MainModifyULO_Value00:
                                BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyULO_Value01a

                                CALL    ClearElapsedTime

                                BTFSS   Flag,_FirstEntryC
                                GOTO    MainModifyULO_Value01b
; change direction on each press
                                MOVLW   1<<_Direction
                                XORWF   Flag,f
                                BCF     Flag,_FirstEntryC
MainModifyULO_Value01b:
                                BTFSS   Button0_Flags,_ButtonTimeout
                                GOTO    MainModifyULO_Value01
; update Minutes
                                CALL    ClearButton0_Counter
                                BCF     Button0_Flags,_ButtonTimeout
; update value
                                CALL    ModifyULO
                                CALL    CopyULO_ToLED

                                GOTO    MainModifyULO_Value01
MainModifyULO_Value01a:
                                BSF     Flag,_FirstEntryC
                                GOTO    MainModifyULO_Value01
MainModifyULO_Value01:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyULO_Value02a

                                BTFSS   Flag,_FirstEntry
                                GOTO    MainModifyULO_Value02f
                                BCF     Flag,_FirstEntry
; button pressed
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                CALL    SetLongPressCounterLrg
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainModifyULO_ValueRet
MainModifyULO_Value02a:
                                BSF     Flag,_FirstEntry
MainModifyULO_Value02f:
                                GOTO    MainModifyULO_ValueRet
MainModifyULO_ValueRet:
                                RETURN

;--------------------------------------------------------------------
MainShowUHI_SignInit:
; turn OFF output in manual modes
                                CALL    RelayOff
                                CALL    SetScreenTo_uHI
                                BCF     Button1_Flags,_ButtonTimeout
                                RETURN

;--------------------------------------------------------------------
MainShowUHI_Sign:
; wait for the button to be released
                                BTFSC   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowUHI_Sign01
; button not pressed
; change state
                                CALL    MainShowUHI_ValueInit
                                MOVLW   _MainShowUHI_Value
                                CALL    SetMainProcessState
                                GOTO    MainShowUHI_SignRet
MainShowUHI_Sign01:
                                BTFSS   Button1_Flags,_ButtonTimeout
                                GOTO    MainShowUHI_SignRet
; change state
                                CALL    MainModifyUHI_ValueInit
                                MOVLW   _MainModifyUHI_Value
                                CALL    SetMainProcessState
MainShowUHI_SignRet:
                                RETURN

;--------------------------------------------------------------------
MainShowUHI_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime

                                CALL    CopyUHI_ToLED
                                BCF     Button1_Flags,_ButtonTimeout
;                               BSF     Flag,_FirstEntry
                                RETURN

;--------------------------------------------------------------------
MainShowUHI_Value:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowUHI_Value01
; exit if pressed
; change state
                                CALL    MainShowTOF_SignInit
                                MOVLW   _MainShowTOF_Sign
                                CALL    SetMainProcessState
                                GOTO    MainShowUHI_ValueRet

MainShowUHI_Value01:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainShowUHI_ValueRet
; timeout
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
MainShowUHI_ValueRet:
                                RETURN

;--------------------------------------------------------------------
MainModifyUHI_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime
                                CALL    EnableFlash
                                CALL    CopyUHI_ToLED
                                CALL    SetLongPressCounterSm
                                RETURN

;--------------------------------------------------------------------
MainModifyUHI_Value:
#if 1
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainModifyUHI_Value00
; timeout
                                CALL    SetLongPressCounterLrg
                                CALL    DisableFlash
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
#endif
MainModifyUHI_Value00:
                                BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyUHI_Value01a

                                CALL    ClearElapsedTime

                                BTFSS   Flag,_FirstEntryC
                                GOTO    MainModifyUHI_Value01b
; change direction on each press
                                MOVLW   1<<_Direction
                                XORWF   Flag,f
                                BCF     Flag,_FirstEntryC
MainModifyUHI_Value01b:
                                BTFSS   Button0_Flags,_ButtonTimeout
                                GOTO    MainModifyUHI_Value01
; update Minutes
                                CALL    ClearButton0_Counter
                                BCF     Button0_Flags,_ButtonTimeout
; update value
                                CALL    ModifyUHI
                                CALL    CopyUHI_ToLED

                                GOTO    MainModifyUHI_Value01
MainModifyUHI_Value01a:
                                BSF     Flag,_FirstEntryC
                                GOTO    MainModifyUHI_Value01
MainModifyUHI_Value01:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyUHI_Value02a

                                BTFSS   Flag,_FirstEntry
                                GOTO    MainModifyUHI_Value02f
                                BCF     Flag,_FirstEntry
; button pressed
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                CALL    SetLongPressCounterLrg
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainModifyUHI_ValueRet
MainModifyUHI_Value02a:
                                BSF     Flag,_FirstEntry
MainModifyUHI_Value02f:
                                GOTO    MainModifyUHI_ValueRet
MainModifyUHI_ValueRet:
                                RETURN

;--------------------------------------------------------------------
MainShowTOF_SignInit:
; turn OFF output in manual modes
                                CALL    RelayOff
                                CALL    SetScreenTo_tOF
                                BCF     Button1_Flags,_ButtonTimeout
                                RETURN

;--------------------------------------------------------------------
MainShowTOF_Sign:
; wait for the button to be released
                                BTFSC   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowTOF_Sign01
; button not pressed
; change state
                                CALL    MainShowTOF_ValueInit
                                MOVLW   _MainShowTOF_Value
                                CALL    SetMainProcessState
                                GOTO    MainShowTOF_SignRet
MainShowTOF_Sign01:
                                BTFSS   Button1_Flags,_ButtonTimeout
                                GOTO    MainShowTOF_SignRet
; change state
                                CALL    MainModifyTOF_ValueInit
                                MOVLW   _MainModifyTOF_Value
                                CALL    SetMainProcessState
MainShowTOF_SignRet:
                                RETURN

;--------------------------------------------------------------------
MainShowTOF_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime

                                CALL    CopyTOF_ToLED
                                BCF     Button1_Flags,_ButtonTimeout
;                               BSF     Flag,_FirstEntry
                                RETURN

;--------------------------------------------------------------------
MainShowTOF_Value:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowTOF_Value01
; exit if pressed
; change state
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
;;                                CALL    MainShowBR_SignInit
;;                                MOVLW   _MainShowBR_Sign
                                CALL    SetMainProcessState
                                GOTO    MainShowTOF_ValueRet

MainShowTOF_Value01:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainShowTOF_ValueRet
; timeout
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
MainShowTOF_ValueRet:
                                RETURN

;--------------------------------------------------------------------
MainModifyTOF_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime
                                CALL    EnableFlash
                                CALL    CopyTOF_ToLED
                                CALL    SetLongPressCounterSm
                                RETURN

;--------------------------------------------------------------------
MainModifyTOF_Value:
#if 1
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainModifyTOF_Value00
; timeout
                                CALL    SetLongPressCounterLrg
                                CALL    DisableFlash
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
#endif
MainModifyTOF_Value00:
                                BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyTOF_Value01a

                                CALL    ClearElapsedTime

                                BTFSS   Flag,_FirstEntryC
                                GOTO    MainModifyTOF_Value01b
; change direction on each press
                                MOVLW   1<<_Direction
                                XORWF   Flag,f
                                BCF     Flag,_FirstEntryC
MainModifyTOF_Value01b:
                                BTFSS   Button0_Flags,_ButtonTimeout
                                GOTO    MainModifyTOF_Value01
; update Minutes
                                CALL    ClearButton0_Counter
                                BCF     Button0_Flags,_ButtonTimeout
; update value
                                CALL    ModifyTOF
                                CALL    CopyTOF_ToLED

                                GOTO    MainModifyTOF_Value01
MainModifyTOF_Value01a:
                                BSF     Flag,_FirstEntryC
                                GOTO    MainModifyTOF_Value01
MainModifyTOF_Value01:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyTOF_Value02a

                                BTFSS   Flag,_FirstEntry
                                GOTO    MainModifyTOF_Value02f
                                BCF     Flag,_FirstEntry
; button pressed
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                CALL    SetLongPressCounterLrg
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainModifyTOF_ValueRet
MainModifyTOF_Value02a:
                                BSF     Flag,_FirstEntry
MainModifyTOF_Value02f:
                                GOTO    MainModifyTOF_ValueRet
MainModifyTOF_ValueRet:
                                RETURN

#if 0
;--------------------------------------------------------------------
MainShowBR_SignInit:
; turn OFF output in manual modes
                                CALL    RelayOff

                                CALL    SetScreenTo_brt
                                BCF     Button1_Flags,_ButtonTimeout
                                RETURN

;--------------------------------------------------------------------
MainShowBR_Sign:
; wait for the button to be released
                                BTFSC   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowBR_Sign01
; button not pressed
; change state
                                CALL    MainShowBR_ValueInit
                                MOVLW   _MainShowBR_Value
                                CALL    SetMainProcessState
                                GOTO    MainShowBR_SignRet
MainShowBR_Sign01:
                                BTFSS   Button1_Flags,_ButtonTimeout
                                GOTO    MainShowBR_SignRet
; change state
                                CALL    MainModifyBR_ValueInit
                                MOVLW   _MainModifyBR_Value
                                CALL    SetMainProcessState
MainShowBR_SignRet:
                                RETURN

;--------------------------------------------------------------------
MainShowBR_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime

                                CALL    CopyBR_ToLED
                                BCF     Button1_Flags,_ButtonTimeout
;                               BSF     Flag,_FirstEntry
                                RETURN

;--------------------------------------------------------------------
MainShowBR_Value:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainShowBR_Value01
; exit if pressed
; change state
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainShowBR_ValueRet

MainShowBR_Value01:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainShowBR_ValueRet
; timeout
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
MainShowBR_ValueRet:
                                RETURN

;--------------------------------------------------------------------
MainModifyBR_ValueInit:
                                CALL    Set5secTimeout
                                CALL    ClearElapsedTime
                                CALL    EnableFlash
                                CALL    CopyBR_ToLED
                                CALL    SetLongPressCounterSm
                                RETURN

;--------------------------------------------------------------------
MainModifyBR_Value:
#if 1
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainModifyBR_Value00
; timeout
                                CALL    SetLongPressCounterLrg
                                CALL    DisableFlash
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
#endif
MainModifyBR_Value00:
                                BTFSS   Button0_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyBR_Value01a

                                CALL    ClearElapsedTime

                                BTFSS   Flag,_FirstEntryC
                                GOTO    MainModifyBR_Value01b
; change direction on each press
                                MOVLW   1<<_Direction
                                XORWF   Flag,f
                                BCF     Flag,_FirstEntryC
MainModifyBR_Value01b:
                                BTFSS   Button0_Flags,_ButtonTimeout
                                GOTO    MainModifyBR_Value01
;
                                CALL    ClearButton0_Counter
                                BCF     Button0_Flags,_ButtonTimeout
; update value
                                CALL    ModifyBR
                                CALL    CopyBR_ToLED

                                GOTO    MainModifyBR_Value01
MainModifyBR_Value01a:
                                BSF     Flag,_FirstEntryC
                                GOTO    MainModifyBR_Value01
MainModifyBR_Value01:
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainModifyBR_Value02a

                                BTFSS   Flag,_FirstEntry
                                GOTO    MainModifyBR_Value02f
                                BCF     Flag,_FirstEntry
; button pressed
                                BSF     Flag,_FirstEntryC
                                BCF     Flag,_Direction

                                CALL    SetLongPressCounterLrg
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainModifyBR_ValueRet
MainModifyBR_Value02a:
                                BSF     Flag,_FirstEntry
MainModifyBR_Value02f:
                                GOTO    MainModifyBR_ValueRet
MainModifyBR_ValueRet:
                                RETURN
#endif

;--------------------------------------------------------------------
MainOFF_HI_01_Init:
                                CALL    Set1secTimeout
                                CALL    ClearElapsedTime
                                CALL    EnableFlash
                                CALL    SetScreenTo_OFF
                                CALL    SetCountdownTimer
                                RETURN
;--------------------------------------------------------------------
MainOFF_HI_01:
; check buttons
; ignote pressed state if went to here from other states
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                BCF     Flag,_FirstEntry
                                BTFSC   Flag,_FirstEntry
                                GOTO    MainOFF_HI_01a

                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainOFF_HI_01a
; change state
				CALL	DisableFlash
                                CALL    MainShowULO_SignInit
                                MOVLW   _MainShowULO_Sign
                                CALL    SetMainProcessState
                                GOTO    MainOFF_HI_02_Ret
MainOFF_HI_01a:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_HI_01_Ret
; timeout
                                CALL    DecCountdownTimer
                                BTFSC   STATUS,Z
                                GOTO    MainOFF_HI_Fin  ; OFF time finished

                                CALL    SetScreenTo_uHI

                                CALL    Set1secTimeout
                                CALL    ClearElapsedTime

                                MOVLW   _MainOFF_HI_02
                                CALL    SetMainProcessState
MainOFF_HI_01_Ret:
                                RETURN

;--------------------------------------------------------------------
MainOFF_HI_02:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_HI_02_Ret
; timeout
                                CALL    DecCountdownTimer
                                BTFSC   STATUS,Z
                                GOTO    MainOFF_HI_Fin  ; OFF time finished

                                CALL    Set1secTimeout
                                CALL    ClearElapsedTime

                                CALL    CopyActVoltage_ToLED
                                MOVLW   _MainOFF_HI_03
                                CALL    SetMainProcessState
MainOFF_HI_02_Ret:
                                RETURN

;--------------------------------------------------------------------
MainOFF_HI_03:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_HI_03_Ret
; timeout
                                CALL    DecCountdownTimer
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_HI_03a
; OFF time finished
; EXTERNAL ENTRY
MainOFF_HI_Fin:
                                CALL    DisableFlash
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainOFF_HI_03_Ret
MainOFF_HI_03a:
                                CALL    ClearElapsedTime
                                CALL    SetScreenTo_OFF
                                MOVLW   _MainOFF_HI_01
                                CALL    SetMainProcessState
;                               GOTO    MainOFF_HI_03_Ret
MainOFF_HI_03_Ret:
                                RETURN

;--------------------------------------------------------------------
MainOFF_LO_01_Init:
                                CALL    Set1secTimeout
                                CALL    ClearElapsedTime
                                CALL    EnableFlash
                                CALL    SetScreenTo_OFF
                                CALL    SetCountdownTimer
                                RETURN
;--------------------------------------------------------------------
MainOFF_LO_01:
; check buttons
; ignore pressed state if went to here from other states
                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                BCF     Flag,_FirstEntry
                                BTFSC   Flag,_FirstEntry
                                GOTO    MainOFF_LO_01a

                                BTFSS   Button1_Flags,_ButtonCurrentlyPressed
                                GOTO    MainOFF_LO_01a
; change state
				CALL	DisableFlash
                                CALL    MainShowULO_SignInit
                                MOVLW   _MainShowULO_Sign
                                CALL    SetMainProcessState
                                GOTO    MainOFF_LO_02_Ret
MainOFF_LO_01a:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_LO_01_Ret
; timeout
                                CALL    DecCountdownTimer
                                BTFSC   STATUS,Z
                                GOTO    MainOFF_LO_Fin  ; OFF time finished

                                CALL    SetScreenTo_uLO

                                CALL    Set1secTimeout
                                CALL    ClearElapsedTime

                                MOVLW   _MainOFF_LO_02
                                CALL    SetMainProcessState
MainOFF_LO_01_Ret:
                                RETURN

;--------------------------------------------------------------------
MainOFF_LO_02:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_LO_02_Ret
; timeout
                                CALL    DecCountdownTimer
                                BTFSC   STATUS,Z
                                GOTO    MainOFF_LO_Fin  ; OFF time finished

                                CALL    Set1secTimeout
                                CALL    ClearElapsedTime

                                CALL    CopyActVoltage_ToLED
                                MOVLW   _MainOFF_LO_03
                                CALL    SetMainProcessState
MainOFF_LO_02_Ret:
                                RETURN

;--------------------------------------------------------------------
MainOFF_LO_03:
                                CALL    IncElapsedTime
                                CALL    TimeoutCheck
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_LO_03_Ret
; timeout
                                CALL    DecCountdownTimer
                                BTFSS   STATUS,Z
                                GOTO    MainOFF_LO_03a
; OFF time finished
MainOFF_LO_Fin:
                                CALL    DisableFlash
                                CALL    MainCheckVoltageStateInit
                                MOVLW   _MainCheckVoltageState
                                CALL    SetMainProcessState
                                GOTO    MainOFF_LO_03_Ret
MainOFF_LO_03a:
                                CALL    ClearElapsedTime
                                CALL    SetScreenTo_OFF
                                MOVLW   _MainOFF_LO_01
                                CALL    SetMainProcessState
;                               GOTO    MainOFF_LO_03_Ret
MainOFF_LO_03_Ret:
                                RETURN

;--------------------------------------------------------------------
SetCountdownTimer:
                                MOVLW   EE_TimeToOffH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   OffTimeCountdownH
                                MOVLW   EE_TimeToOffL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   OffTimeCountdownL
                                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if finished (0x0000)
DecCountdownTimer:
                                DECF    OffTimeCountdownL,f
                                INCF    OffTimeCountdownL,w
                                BTFSS   STATUS,Z
                                GOTO    DecCountdownTimerFinNZ
                                DECF    OffTimeCountdownH,f
                                INCF    OffTimeCountdownH,w
                                BTFSC   STATUS,Z
                                GOTO    DecCountdownTimerFinZ
DecCountdownTimerFinNZ:
                                BCF     STATUS,Z
                                RETLW   0xFF
DecCountdownTimerFinZ:
; set to 0x0000
                                CLRF    OffTimeCountdownL
                                CLRF    OffTimeCountdownH
                                BSF     STATUS,Z
                                RETLW   0x00

;--------------------------------------------------------------------
; in: VoltageH, VoltageL; EE_MinVoltageH, EE_MinVoltageL (in EEPROM)
; zero flag is set if TOO LOW ( < Min)
CheckVoltageIfLow:
                                MOVLW   EE_MinVoltageH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                SUBWF   VoltageH,w
                                BTFSS   STATUS,Z
                                GOTO    CheckVoltageIfLowNZ
                                MOVLW   EE_MinVoltageL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                SUBWF   VoltageL,w
CheckVoltageIfLowNZ:
                                BTFSS   STATUS,C        ; 
                                GOTO    CheckVoltageIfLowRetZ
; 
                                BCF     STATUS,Z
                                RETLW   0xFF
CheckVoltageIfLowRetZ:
                                BSF     STATUS,Z
                                RETLW   0x00

;--------------------------------------------------------------------
; in: VoltageH, VoltageL; EE_MaxVoltageH, EE_MaxVoltageL (in EEPROM)
; zero flag is set if TOO HIGH ( > Max)
CheckVoltageIfHigh:
                                MOVLW   EE_MaxVoltageH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVF    VoltageH,w
                                SUBWF   EE_Data,w
                                BTFSS   STATUS,Z
                                GOTO    CheckVoltageIfHighNZ
                                MOVLW   EE_MaxVoltageL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVF    VoltageL,w
                                SUBWF   EE_Data,w
CheckVoltageIfHighNZ:
                                BTFSS   STATUS,C        ; 
                                GOTO    CheckVoltageIfHighRetZ
; 
                                BCF     STATUS,Z
                                RETLW   0xFF
CheckVoltageIfHighRetZ:
                                BSF     STATUS,Z
                                RETLW   0x00

;--------------------------------------------------------------------
DisableFlash:
                                BCF     LED_Flags,_FlashDigit0
                                BCF     LED_Flags,_FlashDigit1
                                BCF     LED_Flags,_FlashDigit2
                                RETURN

;--------------------------------------------------------------------
EnableFlash:
                                BSF     LED_Flags,_FlashDigit0
                                BSF     LED_Flags,_FlashDigit1
                                BSF     LED_Flags,_FlashDigit2
                                RETURN

;--------------------------------------------------------------------
CopyVersionToLED:
				MOVLW	_VersionDigitL
				CALL	GetLED_Digit
				MOVWF	Digit0
				MOVLW	_VersionDigitH
				CALL	GetLED_Digit
				MOVWF	Digit1
				CALL	GetSym_r
				MOVWF	Digit2
				RETURN

;--------------------------------------------------------------------
; write LOW threshold value (EE_MinVoltageH, EE_MinVoltageL to LED area in decimal)
CopyULO_ToLED:
                                MOVLW   EE_MinVoltageH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinH
                                MOVLW   EE_MinVoltageL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
CopyBinToLED:
                                CALL    BIN2BCD
                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                MOVF    bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit0
                                SWAPF   bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit1
                                MOVF    bcd2,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit2
                                RETURN

;--------------------------------------------------------------------
; write HI threshold value (EE_MaxVoltageH, EE_MaxVoltageL to LED area in decimal)
CopyUHI_ToLED:
                                MOVLW   EE_MaxVoltageH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinH
                                MOVLW   EE_MaxVoltageL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
; write tOF value (EE_TimeToOffH, EE_TimeToOffL to LED area in decimal)
CopyTOF_ToLED:
                                MOVLW   EE_TimeToOffH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinH
                                MOVLW   EE_TimeToOffL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
; write BR value (EE_BrightnessLevel to LED area in decimal)
CopyBR_ToLED:
                                MOVLW   EE_BrightnessLevel
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
                                CLRF    BinH
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
; write ActualVoltage value (ActualVoltageH, ActualVoltageL to LED area in decimal)
CopyActVoltage_ToLED:
                                MOVF    ActualVoltageH,w
                                MOVWF   BinH
                                MOVF    ActualVoltageL,w
                                MOVWF   BinL
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
; in: Flag,_Direction
ModifyULO:
; read
                                MOVLW   EE_MinVoltageH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinH
                                MOVLW   EE_MinVoltageL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
; modify
                                BTFSS   Flag,_Direction
                                GOTO    ModifyULO_Dec
; inc
                                INCF    BinL,f
                                BTFSC   STATUS,Z
                                INCF    BinH,w
; compare
                                MOVF    BinH,w
                                SUBLW   HIGH    _LowThresholdMax
                                BTFSS   STATUS,Z
                                GOTO    ModifyULO_CDZ
                                MOVF    BinL,w
                                SUBLW   LOW     _LowThresholdMax
ModifyULO_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyULO_CD0
; V>max, set to min
                                MOVLW   HIGH    _LowThresholdMin
                                MOVWF   BinH
                                MOVLW   LOW     _LowThresholdMin
                                MOVWF   BinL
ModifyULO_CD0:

; write                 
                                GOTO    ModifyUL1_CD0
ModifyULO_Dec:
; _LowThresholdMin
                                DECF    BinL,f
                                INCF    BinL,w
                                BTFSC   STATUS,Z
                                DECF    BinH,w
; compare
                                MOVLW   HIGH    _LowThresholdMin
                                SUBWF   BinH,w
                                BTFSS   STATUS,Z
                                GOTO    ModifyUL1_CDZ
                                MOVLW   LOW     _LowThresholdMin
                                SUBWF   BinL,w
ModifyUL1_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyUL1_CD0
; V<min, set to max
                                MOVLW   HIGH    _LowThresholdMax
                                MOVWF   BinH
                                MOVLW   LOW     _LowThresholdMax
                                MOVWF   BinL
ModifyUL1_CD0:
; write
                                MOVLW   EE_MinVoltageH
                                MOVWF   EE_Address
                                MOVF    BinH,w
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_MinVoltageL
                                MOVWF   EE_Address
                                MOVF    BinL,w
                                MOVWF   EE_Data
                                CALL    EE_Write

                                CALL    CopyBinToLED

;                               GOTO    ModifyULO_Ret
ModifyULO_Ret:
                                RETURN

;--------------------------------------------------------------------
; in: Flag,_Direction
ModifyUHI:
; read
                                MOVLW   EE_MaxVoltageH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinH
                                MOVLW   EE_MaxVoltageL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
; modify
                                BTFSS   Flag,_Direction
                                GOTO    ModifyUHI_Dec
; inc
                                INCF    BinL,f
                                BTFSC   STATUS,Z
                                INCF    BinH,w
; compare
                                MOVF    BinH,w
                                SUBLW   HIGH    _HighThresholdMax
                                BTFSS   STATUS,Z
                                GOTO    ModifyUHI_CDZ
                                MOVF    BinL,w
                                SUBLW   LOW     _HighThresholdMax
ModifyUHI_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyUHI_CD0
; V>max, set to min     
                                MOVLW   HIGH    _HighThresholdMin
                                MOVWF   BinH
                                MOVLW   LOW     _HighThresholdMin
                                MOVWF   BinL
ModifyUHI_CD0:

; write                 
                                GOTO    ModifyUH1_CD0
ModifyUHI_Dec:
; _LowThresholdMin
                                DECF    BinL,f
                                INCF    BinL,w
                                BTFSC   STATUS,Z
                                DECF    BinH,w
; compare
                                MOVLW   HIGH    _HighThresholdMin
                                SUBWF   BinH,w
                                BTFSS   STATUS,Z
                                GOTO    ModifyUH1_CDZ
                                MOVLW   LOW     _HighThresholdMin
                                SUBWF   BinL,w
ModifyUH1_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyUH1_CD0
; V<min, set to max
                                MOVLW   HIGH    _HighThresholdMax
                                MOVWF   BinH
                                MOVLW   LOW     _HighThresholdMax
                                MOVWF   BinL
ModifyUH1_CD0:
; write
                                MOVLW   EE_MaxVoltageH
                                MOVWF   EE_Address
                                MOVF    BinH,w
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_MaxVoltageL
                                MOVWF   EE_Address
                                MOVF    BinL,w
                                MOVWF   EE_Data
                                CALL    EE_Write

                                CALL    CopyBinToLED

;                               GOTO    ModifyUHI_Ret
ModifyUHI_Ret:
                                RETURN

;--------------------------------------------------------------------
; in: Flag,_Direction
ModifyTOF:
; read
                                MOVLW   EE_TimeToOffH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinH
                                MOVLW   EE_TimeToOffL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
; modify
                                BTFSS   Flag,_Direction
                                GOTO    ModifyTOF_Dec
; inc
                                INCF    BinL,f
                                BTFSC   STATUS,Z
                                INCF    BinH,w
; compare
                                MOVF    BinH,w
                                SUBLW   HIGH    _TimeToOffMax
                                BTFSS   STATUS,Z
                                GOTO    ModifyTOF_CDZ
                                MOVF    BinL,w
                                SUBLW   LOW     _TimeToOffMax
ModifyTOF_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyTOF_CD0
; V>max, set to min
                                MOVLW   HIGH    _TimeToOffMin
                                MOVWF   BinH
                                MOVLW   LOW     _TimeToOffMin
                                MOVWF   BinL
ModifyTOF_CD0:

; write                 
                                GOTO    ModifyTO1_CD0
ModifyTOF_Dec:
; _TimeToOffMin
                                DECF    BinL,f
                                INCF    BinL,w
                                BTFSC   STATUS,Z
                                DECF    BinH,w
; compare
                                MOVLW   HIGH    _TimeToOffMin
                                SUBWF   BinH,w
                                BTFSS   STATUS,Z
                                GOTO    ModifyTO1_CDZ
                                MOVLW   LOW     _TimeToOffMin
                                SUBWF   BinL,w
ModifyTO1_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyTO1_CD0
; V<min, set to max
                                MOVLW   HIGH    _TimeToOffMax
                                MOVWF   BinH
                                MOVLW   LOW     _TimeToOffMax
                                MOVWF   BinL
ModifyTO1_CD0:
; write                         
                                MOVLW   EE_TimeToOffH
                                MOVWF   EE_Address
                                MOVF    BinH,w
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_TimeToOffL
                                MOVWF   EE_Address
                                MOVF    BinL,w
                                MOVWF   EE_Data
                                CALL    EE_Write

                                CALL    CopyBinToLED

;                               GOTO    ModifyTOF_Ret
ModifyTOF_Ret:
                                RETURN

;--------------------------------------------------------------------
; in: Flag,_Direction
ModifyBR:
; read
                                MOVLW   EE_BrightnessLevel
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BinL
                                CLRF	BinH
; modify
                                BTFSS   Flag,_Direction
                                GOTO    ModifyBR_Dec
; inc
                                INCF    BinL,f
                                BTFSC   STATUS,Z
                                INCF    BinH,w
; compare
                                MOVF    BinH,w
                                SUBLW   HIGH    _BrightnessLevelMax
                                BTFSS   STATUS,Z
                                GOTO    ModifyBR_CDZ
                                MOVF    BinL,w
                                SUBLW   LOW     _BrightnessLevelMax
ModifyBR_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyBR_CD0
; V>max, set to min
                                MOVLW   HIGH    _BrightnessLevelMin
                                MOVWF   BinH
                                MOVLW   LOW     _BrightnessLevelMin
                                MOVWF   BinL
ModifyBR_CD0:

; write                 
                                GOTO    ModifyBR1_CD0
ModifyBR_Dec:
; if zero then disable decrement
				MOVF	BinL,w
				IORWF	BinH,w
				BTFSC	STATUS,Z
				GOTO	ModifyBR_DecS
; _BrightnessLevelMin
                                DECF    BinL,f
                                INCF    BinL,w
                                BTFSC   STATUS,Z
                                DECF    BinH,w
ModifyBR_DecS:
; compare
                                MOVLW   HIGH    _BrightnessLevelMin
                                SUBWF   BinH,w
                                BTFSS   STATUS,Z
                                GOTO    ModifyTO1_CDZ
                                MOVLW   LOW     _BrightnessLevelMin
                                SUBWF   BinL,w
ModifyBR1_CDZ:
                                BTFSC   STATUS,C
                                GOTO    ModifyBR1_CD0
; V<min, set to max
                                MOVLW   HIGH    _BrightnessLevelMax
                                MOVWF   BinH
                                MOVLW   LOW     _BrightnessLevelMax
                                MOVWF   BinL
ModifyBR1_CD0:
; write                         
                                MOVLW   EE_BrightnessLevel
                                MOVWF   EE_Address
                                MOVF    BinL,w
                                MOVWF   EE_Data
                                CALL    EE_Write

				MOVF	BinL,w
				MOVWF	BrightnessLevel

                                CALL    CopyBinToLED

;                               GOTO    ModifyBR_Ret
ModifyBR_Ret:
                                RETURN

;--------------------------------------------------------------------
; write ADC value (VoltageH, VoltageL to LED area in decimal)
CopyVoltageToLED:
                                MOVF    VoltageH,w
                                MOVWF   BinH
                                MOVF    VoltageL,w
                                MOVWF   BinL
                                CALL    BIN2BCD
                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                MOVF    bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit0
                                SWAPF   bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit1
                                MOVF    bcd2,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit2
                                RETURN                  

;--------------------------------------------------------------------
SetDecimalPoint:
#if LED_COMMON_ANODE
                                BCF     Digit0,7
#else
                                BSF     Digit0,7
#endif
                                RETURN

;--------------------------------------------------------------------
SetScreenTo_uLO:
                                CALL    GetSym_u
                                MOVWF   Digit2
                                CALL    GetSym_L
                                MOVWF   Digit1
                                CALL    GetSym_0
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenTo_uHI:
                                CALL    GetSym_u
                                MOVWF   Digit2
                                CALL    GetSym_H
                                MOVWF   Digit1
                                CALL    GetSym_I
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenTo_tOF:
                                CALL    GetSym_t
                                MOVWF   Digit2
                                CALL    GetSym_0
                                MOVWF   Digit1
                                CALL    GetSym_F
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenTo_OFF:
                                CALL    GetSym_0
                                MOVWF   Digit2
                                CALL    GetSym_F
                                MOVWF   Digit1
                                CALL    GetSym_F
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenTo_brt:
                                CALL    GetSym_b
                                MOVWF   Digit2
                                CALL    GetSym_r
                                MOVWF   Digit1
                                CALL    GetSym_t
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenToDash:
                                CALL    GetSym_Minus
                                MOVWF   Digit2
                                MOVWF   Digit1
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenToSpace:
                                CALL    GetSym_Space
                                MOVWF   Digit2
                                MOVWF   Digit1
                                MOVWF   Digit0
                                RETURN

;--------------------------------------------------------------------
IntHandle:
                                CLRF    INTCON
                                RETFIE

;--------------------------------------------------------------------
#include                        "led7seg.asm"
#include                        "refresh.asm"
#include                        "buttons.asm"
#include                        "bin2bcd1.asm"
#include                        "adc688.asm"
#include                        "ee688.asm"
#include                        "eeprom.asm"
#include                        "timeout.asm"

;--------------------------------------------------------------------
UpdateLatch:
; initial state
                                MOVWF   temp
                                MOVF    RAMportC,w
                                BCF     RAMportC,_SH_CP
                                BCF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 7
                                BCF     RAMportC,_DATA
                                BTFSC   temp,7
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 7
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 6
                                BCF     RAMportC,_DATA
                                BTFSC   temp,6
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 6
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 5
                                BCF     RAMportC,_DATA
                                BTFSC   temp,5
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 5
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 4
                                BCF     RAMportC,_DATA
                                BTFSC   temp,4
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 4                   
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 3
                                BCF     RAMportC,_DATA
                                BTFSC   temp,3
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 3
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 2
                                BCF     RAMportC,_DATA
                                BTFSC   temp,2
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 2
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC

; 1
                                BCF     RAMportC,_DATA
                                BTFSC   temp,1
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 1
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; 0                             
                                BCF     RAMportC,_DATA
                                BTFSC   temp,0
                                BSF     RAMportC,_DATA
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch bit 0                   
                                BSF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_SH_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
; latch final value
                                BSF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC
                                BCF     RAMportC,_ST_CP
                                MOVF    RAMportC,w
                                MOVWF   PORTC

                                RETURN

;--------------------------------------------------------------------
CriticalError:
                                MOVWF   ErrorCode
; disconnect output
                                CALL    RelayOff
;
                                MOVLW   0x0E
                                CALL    GetLED_Digit
                                CALL    SetSegH
                                MOVWF   Digit2
; show error code
                                MOVF    ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit0
                                SWAPF   ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit1
; flashing mode
                                BSF     LED_Flags,_FlashDigit0
                                BSF     LED_Flags,_FlashDigit1
                                BSF     LED_Flags,_FlashDigit2

CriticalErrorLoop:
                                CLRWDT
                                CALL    LED_Refresh
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    $+1
                                GOTO    CriticalErrorLoop
                                                
;--------------------------------------------------------------------
RelayOn:
                                BSF     RAMportA,_Relay
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                RETURN
;--------------------------------------------------------------------
RelayOff:
                                BCF     RAMportA,_Relay
                                MOVF    RAMportA,w
                                MOVWF   PORTA
                                RETURN
                        
;--------------------------------------------------------------------
CheckEE_Valiity:
; verify checksum
                                MOVLW   EE_ChecksumH
                                MOVWF   EE_Address
                                CALL    EE_Read
                                SUBLW   HIGH    _EE_ChecksumValue
                                BTFSS   STATUS,Z
                                GOTO    CheckEE_ValiityErr
                                MOVLW   EE_ChecksumL
                                MOVWF   EE_Address
                                CALL    EE_Read
                                SUBLW   LOW     _EE_ChecksumValue
                                BTFSS   STATUS,Z
                                GOTO    CheckEE_ValiityErr
; checksum is OK
                                RETURN
CheckEE_ValiityErr:
; set default values
; set checksum
                                MOVLW   EE_ChecksumH
                                MOVWF   EE_Address
                                MOVLW   HIGH _EE_ChecksumValue
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_ChecksumL
                                MOVWF   EE_Address
                                MOVLW   LOW _EE_ChecksumValue
                                MOVWF   EE_Data
                                CALL    EE_Write
; Default MinVoltage
                                MOVLW   EE_MinVoltageH
                                MOVWF   EE_Address
                                MOVLW   HIGH _DefaultMinVoltage
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_MinVoltageL
                                MOVWF   EE_Address
                                MOVLW   LOW _DefaultMinVoltage
                                MOVWF   EE_Data
                                CALL    EE_Write
; Default MaxVoltage
                                MOVLW   EE_MaxVoltageH
                                MOVWF   EE_Address
                                MOVLW   HIGH _DefaultMaxVoltage
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_MaxVoltageL
                                MOVWF   EE_Address
                                MOVLW   LOW _DefaultMaxVoltage
                                MOVWF   EE_Data
                                CALL    EE_Write

; Default TimeToOff
                                MOVLW   EE_TimeToOffH
                                MOVWF   EE_Address
                                MOVLW   HIGH _DefaultTimeToOff
                                MOVWF   EE_Data
                                CALL    EE_Write
                                MOVLW   EE_TimeToOffL
                                MOVWF   EE_Address
                                MOVLW   LOW _DefaultTimeToOff
                                MOVWF   EE_Data
                                CALL    EE_Write

; Default BrightnessLevel
                                MOVLW   EE_BrightnessLevel
                                MOVWF   EE_Address
                                MOVLW   _DefaultBrightnessLevel
                                MOVWF   EE_Data
                                CALL    EE_Write
                                RETURN
;--------------------------------------------------------------------
ReadBrightnessLevel:
                                MOVLW   EE_BrightnessLevel
                                MOVWF   EE_Address
                                CALL    EE_Read
                                MOVWF   BrightnessLevel
				RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
                                BCF     STATUS,RP1
                                BCF     STATUS,RP0

                                CLRF    INTCON

; turn off comparators
                                CLRF    PORTA
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON0

                                CLRF    PIR1
; calibration
;                               MOVLW   0xFF    ; Maximum frequency
                                MOVLW   0x80    ; center frequency

;                               BSF     STATUS,RP0
;                               MOVWF   OSCCAL & 0x7F

;                               MOVLW   (1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
;                               MOVWF   OPTION_REG & 0x7F
;                               BCF     STATUS,RP0


; select internal 8MHz frequency
                                BSF     STATUS,RP0
                                MOVLW   (1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)|(1<<SCS)
                                MOVWF   OSCCON
                                BCF     STATUS,RP0

; initialize PORTC
                                BCF     STATUS,RP0
                                CLRF    PORTC
                                BSF     STATUS,RP0
;                               MOVLW   0x01                            ; set only one ANALOG input (RA0)
                                MOVLW   0x00
                                MOVWF   ANSEL                           ; set PORTC as DIGITAL I/O
                                MOVLW   _Init_C
                                MOVWF   PORTC   ; TRISC         ; Set data direction for PORTC
                                BCF     STATUS,RP0                      

; Set Bank 1 (80h -ffh)
                                BSF     STATUS,RP0
                                MOVLW   _Init_A
                                MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                                BCF     STATUS,RP0

                                RETURN
#include "adc_table.asm"
;--------------------------------------------------------------------
                                END
