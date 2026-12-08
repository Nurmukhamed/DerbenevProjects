; Date: 2006-0818
;------- Project 'CCNTR' -------
; Status: initial

#define CLOCK   D'7372800'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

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

                        CALL    StartupLED_Flash

                        CALL    PWM_Init
                        CALL    MainProcessInit
                        CALL    ProcessActLED_Init

                        CALL    CMD_ProcessInit

                        CALL    ClearObjectCounter
;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
                        CALL    ProcessActLED
                        CALL    MainProcess
                        CALL    CMD_Process
                        GOTO    MainCycle

;--------------------------------------------------------------------
CMD_ProcessInit:
                        CALL    InitSerial
                        RETURN

;--------------------------------------------------------------------
CMD_Process:
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    CMD_ProcessRet
; read data
                        CALL    GetByteFromRX_Queue
; we have received data
CMD_ProcessRet:
                        RETURN

;--------------------------------------------------------------------
MainProcessInit:
                        GOTO    SetInitState

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
MainProcess:
                        MOVLW   _NumberOfStates
                        SUBWF   State,w                 ; W:=State-nn
                        BTFSC   STATUS,C
                        GOTO    BranchError             ; C=0 if (-)
                        MOVF    State,w
                        MOVWF   Offset

                        MOVLW   LOW Branch_Table1               ;
                        ADDWF   Offset,f                ; Offset is [00..10h]
                        MOVLW   HIGH Branch_Table1
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    Offset,w                
                        MOVWF   PCL                     ; load computed offset in PCL
Branch_Table1:
_Init                   EQU     ($-Branch_Table1)       ; 0x00
                        GOTO    InitState               ; 0
_WaitForObject          EQU     ($-Branch_Table1)
                        GOTO    WaitForObject
_CheckRequiredInterval  EQU     ($-Branch_Table1)       ;
                        GOTO    CheckRequiredInterval
_WaitForObjectToPass    EQU     ($-Branch_Table1)       ;
                        GOTO    WaitForObjectToPass
_AlarmState             EQU     ($-Branch_Table1)       ;
                        GOTO    AlarmState
BranchTable1_End        EQU     $
_NumberOfStates         EQU     BranchTable1_End-Branch_Table1
BranchError:            
; System error
                        MOVLW   _BranchError    ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
SetInitState:
                        MOVLW   _Init
;--------------------------------------------------------------------
SetState:
                        MOVWF   State
                        RETURN
;--------------------------------------------------------------------
InitState:
                        CALL    SetActLED_WaitForObject
                        MOVLW   _WaitForObject
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
WaitForObject:
                        CALL    IR_SensorCheck
                        BTFSC   STATUS,Z
                        GOTO    WaitForObjectRet
; IR not present - object (possibly) present
                        CALL    SetActLED_OnNow
                        CALL    SetActLED_On

                        CALL    SetRequiredIntervalTimeout
                        CALL    ClearElapsedTime

                        MOVLW   _CheckRequiredInterval
                        CALL    SetState
                        GOTO    WaitForObjectRet
WaitForObjectRet:
                        RETURN
;--------------------------------------------------------------------
CheckRequiredInterval:
                        CALL    IR_SensorCheck
                        BTFSC   STATUS,Z
                        GOTO    CheckRequiredIntervalNA ; IR present - false alarm
; IR not present - object (possibly) present
                        
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    CheckRequiredIntervalRet
; timeout - got required interval
                        CALL    SetActLED_WaitForObjectToPass
                        CALL    SetWaitForObjectToPassTimeout
                        CALL    ClearElapsedTime
                        MOVLW   _WaitForObjectToPass
                        CALL    SetState
                        GOTO    CheckRequiredIntervalRet
CheckRequiredIntervalNA:
; back to WaitForObject state
                        CALL    SetActLED_WaitForObject
                        MOVLW   _WaitForObject
                        CALL    SetState
                        GOTO    CheckRequiredIntervalRet
CheckRequiredIntervalRet:
                        RETURN
;--------------------------------------------------------------------
WaitForObjectToPass:
                        CALL    IR_SensorCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass01
; IR present, object passed (SUCCESS)
                        CALL    IncObjectCounter
                        CALL    SetActLED_WaitForObject
                        MOVLW   _WaitForObject
                        CALL    SetState
                        GOTO    WaitForObjectToPassRet
WaitForObjectToPass01:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    CheckRequiredIntervalRet
; timeout
                        CALL    SetActLED_Error
; change state to ALARM
                        MOVLW   _AlarmState
                        CALL    SetState
                        GOTO    WaitForObjectToPassRet
WaitForObjectToPassRet:
                        RETURN
;--------------------------------------------------------------------
AlarmState:
                        CALL    IR_SensorCheck
                        BTFSS   STATUS,Z
                        GOTO    AlarmStateRet
; IR present - begin all over again
                        CALL    SetActLED_WaitForObject
                        MOVLW   _WaitForObject
                        CALL    SetState
                        GOTO    AlarmStateRet
AlarmStateRet:
                        RETURN

;--------------------------------------------------------------------
ClearObjectCounter:
                        CLRF    ObjectCounterG
                        CLRF    ObjectCounterH
                        CLRF    ObjectCounterL
                        RETURN

;--------------------------------------------------------------------
IncObjectCounter:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if IR radiation detected
IR_SensorCheck:
                        BCF     STATUS,Z
                        BTFSS   PORTA,_IR_Det
                        BSF     STATUS,Z        ; LOW level if IR frequency present
                        RETURN

;--------------------------------------------------------------------
PWM_Init:
; set PWM period
                        MOVLW   D'47'
                        BSF     STATUS,RP0
                        MOVWF   PR2 & 0x7F
                        BCF     STATUS,RP0
; 
                        BCF     CCP1CON,CCP1X
                        BCF     CCP1CON,CCP1Y
; set PWM duty cycle
                        MOVLW   D'16'
                        MOVWF   CCPR1L
; set PORTB(PWM) to OUT
                        BSF     STATUS,RP0
                        BCF     PORTB,_CCP1     ; TRISB
                        BCF     STATUS,RP0
; enable TMR2
                        MOVLW   (1<<TMR2ON)
                        MOVWF   T2CON
; Configure CCP module for PWM operations
                        BSF     CCP1CON,CCP1M3
                        BSF     CCP1CON,CCP1M2
                        BCF     CCP1CON,CCP1M1
                        BCF     CCP1CON,CCP1M0

                        RETURN

;--------------------------------------------------------------------
CriticalError:
CriticalErrorReboot:
                        GOTO    0x0000          ; Reset

;--------------------------------------------------------------------
#include        "actled16.asm"
#include        "ser_hw02.asm"
#include        "timeout.asm"
#include        "delays.asm"

;--------------------------------------------------------------------
StartupLED_Flash:
                        CALL    SetActLED_OnNow
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    SetActLED_OffNow
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    Delay100ms
                        CALL    Delay100ms
                        RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
                                CLRF    PORTA
; turn off comparators
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON
                        BCF     STATUS,RP1
                        BSF     STATUS,RP0

                        MOVLW   _Init_A
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA

                        BCF     STATUS,RP0
#endif
; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0
; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
                        MOVLW   _Init_B
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        BCF     STATUS,RP0

                        CLRF    PORTB           ;

                        CLRF    RAMportA

                        CLRF    RAMportB
                        RETURN

                        END
