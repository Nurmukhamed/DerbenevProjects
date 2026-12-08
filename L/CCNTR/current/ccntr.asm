; Date: 2006-1005a
;------- Project 'CCNTR' -------
; Status: in progress

#define CLOCK   D'7372800'
#define PIC16F628A      1
#define DEBUG   0

#define VERSION_STRING_01 '2'
#define VERSION_STRING_02 '0'
#define VERSION_STRING_03 '0'
#define VERSION_STRING_04 '6'
#define VERSION_STRING_05 '-'
#define VERSION_STRING_06 '1'
#define VERSION_STRING_07 '0'
#define VERSION_STRING_08 '0'
#define VERSION_STRING_09 '5'
#define VERSION_STRING_10 'a'

#define HW_RX_INTERRUPT 1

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
IntHandle:
#if HW_RX_INTERRUPT
; Saving PIC16 context

        movwf   WREG_TEMP       ; save WREG
        movf    STATUS,W        ; store STATUS in WREG
        clrf    STATUS          ; change to file register bank0
        movwf   STATUS_TEMP     ; save STATUS value
        movf    PCLATH,W        ; store PCLATH in WREG
        movwf   PCLATH_TEMP     ; save PCLATH value
        MOVF    FSR,W
        MOVWF   IntKeepFSR
        clrf    PCLATH          ; change to program memory page0

#if 1
; TMR0 interrupt routine
                        BTFSS   INTCON,T0IE
                        GOTO    IntHandle01f     ; TMR0 interrupt disabled

                        BTFSS   INTCON,T0IF
                        GOTO    IntHandle01f     ; TMR0 interrupt not occured
; clear interrupt condition
                        BCF     INTCON,T0IF
; decrement counter
                        DECF    RT_CounterL,f
                        INCFSZ  RT_CounterL,w
                        GOTO    IntHandle01a
                        DECF    RT_CounterH,f
                        INCFSZ  RT_CounterH,w
                        GOTO    IntHandle01a
; preload counter
_RT_CounterValue        EQU     CLOCK/D'4'/D'256'/D'8'       ;  D'8' is TMR0 prescaler
                        MOVLW   HIGH    _RT_CounterValue
                        MOVWF   RT_CounterH
                        MOVLW   LOW     _RT_CounterValue
                        MOVWF   RT_CounterL

; increment timing variables every ONE SECOND
                        INCFSZ  RT_SecondsValueL,f
                        GOTO    IntHandle01a
                        INCFSZ  RT_SecondsValueH,f
                        GOTO    IntHandle01a
                        INCFSZ  RT_SecondsValueG,f
                        GOTO    IntHandle01a    ; should never happen
IntHandle01a:

IntHandle01f:
#endif

;
        clrf    STATUS          ; select bank 0
;        GOTO    CriticalError

        BCF     STATUS,Z
        bsf     STATUS,RP0      ; change to bank1 if RCIF set
        btfsc   PIE1 & 0x7F ,RCIE       ; test RCIE only if RCIF set
        GOTO    RX_IntHandle
IntHandle01C:
        clrf    STATUS          ; select bank 0
;        btfsc   PIR1,TXIF       ; test for TXIF transmit interrupt
;        bsf     STATUS,RP0      ; change to bank1 if TXIF set
;        btfsc   PIE1,TXIE       ; test TXIE only if TXIF set
;        call    PutTXData       ; if TXIF and TXIE set, do transmit

; Restore PIC16 context
        clrf    STATUS          ; select bank 0
        MOVF    IntKeepFSR,w
        MOVWF   FSR
        movf    PCLATH_TEMP,W   ; store saved PCLATH value in WREG
        movwf   PCLATH          ; restore PCLATH
        movf    STATUS_TEMP,W   ; store saved STATUS value in WREG
        movwf   STATUS          ; restore STATUS
        swapf   WREG_TEMP,F     ; prepare WREG to be restored
        swapf   WREG_TEMP,W     ; restore WREG keeping STATUS bits
#else
        ERROR   "Not supported"
#endif
                RETFIE
;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit

                        CALL    StartupLED_Flash

#if 0
; DEBUG
                        MOVLW   0x0D
                        MOVWF   temp
; check if we have free space in the memory
                        MOVLW   CommandBufferLength
                        SUBWF   DataCounter,w
                        BTFSC   STATUS,C   
                        GOTO    CMD_ProcessOvfl
; we have free space
                        MOVLW   CommandBuffer
                        MOVWF   FSR
                        MOVF    DataCounter,w
                        ADDWF   FSR,f
; place data
                        MOVF    temp,w
                        MOVWF   INDF
                        INCF    DataCounter,f

#endif

                        CALL    PWM_Init
                        CALL    SetDefaultDarkTime
                        CALL    MainProcessInit
                        CALL    ProcessActLED_Init

                        CALL    InitSerial
; enable interrupts
                        BSF     INTCON,GIE

                        CALL    CMD_ProcessInit
#if 0
; TEST ONLY
        MOVLW   0x00
        MOVWF   BinG
        MOVLW   0x00
        MOVWF   BinH
        MOVLW   0x00
        MOVWF   BinL
        CALL    BIN2BCD
        CALL    DisplayBCD_Value
        GOTO    $

#endif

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
                        CLRF    DataCounter
;                        MOVLW   CommandBuffer
;                        MOVWF   DataPointer
                        RETURN

;--------------------------------------------------------------------
CMD_Process:
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    CMD_ProcessRet
; read data
                        CALL    GetByteFromRX_Queue
                        MOVWF   TempChar
; check if we have free space in the memory
                        MOVLW   CommandBufferLength
                        SUBWF   DataCounter,w
                        BTFSC   STATUS,C   
                        GOTO    CMD_ProcessOvfl
; we have free space
                        CALL    CalculateBufAddr
; place data to buffer
                        MOVF    TempChar,w
                        CALL    ToUpper
                        MOVWF   INDF
                        INCF    DataCounter,f
; echo data to terminal
                        MOVF    TempChar,w
                        CALL    PutByteToTX_Queue
; check if <CR> then run command
                        MOVLW   CR
                        SUBWF   TempChar,w
                        BTFSS   STATUS,Z
                        GOTO    CMD_ProcessRet
; zero-terminate string
                        DECF    DataCounter,f
                        CALL    CalculateBufAddr
                        INCF    DataCounter,f
                        CLRF    INDF
                        CALL    RunCommand
                        BTFSS   STATUS,Z
                        CALL    SendError       ; if undetected command
                        CALL    SendPrompt
; reset buffer
                        CALL    CMD_ProcessInit
                        GOTO    CMD_ProcessRet
CMD_ProcessOvfl:
; show error string
                        MOVLW   HIGH BufferOverflowMessageString
                        MOVWF   DataSetAddrH
                        MOVLW   LOW BufferOverflowMessageString
                        MOVWF   DataSetAddrL
                        MOVLW   _BufferOverflowMsgStringLength
                        MOVWF   DataSetLength

                        CALL    DisplayMessage
                        CALL    SendPrompt
; reset buffer
                        CALL    CMD_ProcessInit
                        GOTO    CMD_ProcessRet
CMD_ProcessRet:
                        RETURN

;--------------------------------------------------------------------
CalculateBufAddr:
                        MOVLW   CommandBuffer
                        MOVWF   FSR
                        MOVF    DataCounter,w
                        ADDWF   FSR,f
                        RETURN
;--------------------------------------------------------------------
SendPrompt:
                        MOVLW   CR
                        CALL    PutByteToTX_Queue
                        MOVLW   LF
                        CALL    PutByteToTX_Queue
                        MOVLW   '>'
                        CALL    PutByteToTX_Queue
                        RETURN

;--------------------------------------------------------------------
SendError:
                        MOVLW   CR
                        CALL    PutByteToTX_Queue
                        MOVLW   LF
                        CALL    PutByteToTX_Queue
                        MOVLW   'E'
                        CALL    PutByteToTX_Queue
                        MOVLW   'R'
                        CALL    PutByteToTX_Queue
                        MOVLW   'R'
                        CALL    PutByteToTX_Queue
                        MOVLW   'O'
                        CALL    PutByteToTX_Queue
                        MOVLW   'R'
                        CALL    PutByteToTX_Queue
                        MOVLW   CR
                        CALL    PutByteToTX_Queue
                        MOVLW   LF
                        CALL    PutByteToTX_Queue
                        RETURN

;--------------------------------------------------------------------
; in: CommandBuffer[] - zero-terminated string
; out: zero flag is set if success (valid command)
RunCommand:
                        MOVLW   CommandBuffer
                        MOVWF   FSR
;
                        MOVF    INDF,w
                        BTFSC   STATUS,Z
                        GOTO    RunCommandRetNone       ; empty string
; check for '?'
                        MOVLW   '?'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommand00a   ; try next cmd
; '?',CR
                        INCF    FSR,f
                        MOVLW   0x00
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; show help string
                        MOVLW   HIGH HelpMessageString
                        MOVWF   DataSetAddrH
                        MOVLW   LOW HelpMessageString
                        MOVWF   DataSetAddrL
                        MOVLW   _HelpMessageStringLength
                        MOVWF   DataSetLength

                        CALL    DisplayMessage
                        
                        GOTO    RunCommandRetZ
RunCommand00a:
                        MOVLW   'P'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommand00b
                        INCF    FSR,f
                        MOVLW   'I'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
                        INCF    FSR,f
                        MOVLW   'N'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
                        INCF    FSR,f
                        MOVLW   'G'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; check zero-termination
                        INCF    FSR,f
                        MOVLW   0x00
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; "PING" command
                        MOVLW   _AlarmState01
                        SUBWF   State,w
                        BTFSC   STATUS,Z
                        GOTO    RunCommandPingAlarm
                        MOVLW   _AlarmState02
                        SUBWF   State,w
                        BTFSC   STATUS,Z
                        GOTO    RunCommandPingAlarm
                        GOTO    RunCommandPingOk
RunCommandPingAlarm:
; send "ALARM"
                        CALL    SendAlarm
                        GOTO    RunCommandRetZ
RunCommandPingOk:
                        CALL    SendOK
                        GOTO    RunCommandRetZ
RunCommand00b:
; check for 'T'
                        MOVLW   'T'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommand00c   ; try next cmd
; check '='
                        INCF    FSR,f
                        MOVLW   '='
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; "T=" command detected
                        CLRF    SettingTimeH
                        CLRF    SettingTimeL
; Parse decimal number
ParseT01:
                        INCF    FSR,f
                        MOVF    INDF,w
                        BTFSC   STATUS,Z
                        GOTO    ParseT01_Fin
                        CALL    ConvertCharToDigit
                        BTFSS   STATUS,Z
                        GOTO    ParseT01_FinErr
; digit is OK, add to SettingTime
                        MOVWF   Data01          ; keep WREG
                        CALL    T_Multiply10
; restore WREG
                        MOVF    Data01,w
                        ADDWF   SettingTimeL,f
                        BTFSC   STATUS,C
                        INCF    SettingTimeH,f
                        
                        GOTO    ParseT01
ParseT01_FinErr:
                        CALL    SetDefaultDarkTime
                        GOTO    RunCommandRetNone
ParseT01_Fin:
#if 1
; display result
                        CALL    T_DisplayCRLF
                        MOVF    SettingTimeH,w
                        CALL    DisplayHexValue
                        MOVF    SettingTimeL,w
                        CALL    DisplayHexValue
#endif
                        GOTO    RunCommandRetZ
#if 0
; "T" command
Loop:
; show RT_Seconds
                        CALL    T_DisplayCRLF
; copy RT_Seconds to temp RAM
; disable interrupts to prevent time validity errors
DisLoop:
                        BCF     INTCON,GIE
                        BTFSC   INTCON,GIE
                        GOTO    DisLoop

                        MOVF    RT_SecondsValueG,w
                        MOVWF   Data01
                        MOVF    RT_SecondsValueH,w
                        MOVWF   Data02
                        MOVF    RT_SecondsValueL,w
                        MOVWF   Data03
                        BSF     INTCON,GIE

                        MOVF    Data01,w
                        CALL    DisplayHexValue
                        MOVF    Data02,w
                        CALL    DisplayHexValue
                        MOVF    Data03,w
                        CALL    DisplayHexValue
        GOTO    Loop
                        CALL    T_DisplayCRLF
                        GOTO    RunCommandRetZ
#endif
RunCommand00c:
; check for 'A'
                        MOVLW   'A'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommand00d   ; try next cmd
                        INCF    FSR,f
                        MOVLW   'T'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
                        INCF    FSR,f
                        MOVLW   'A'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommand00c1
; check zero-termination
                        INCF    FSR,f
                        MOVLW   0x00
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; "ATA" command
                        CALL    T_DisplayCRLF
#if 0
; display hex value
                        MOVF    ObjectCounterG,w
                        CALL    DisplayHexValue
                        MOVF    ObjectCounterH,w
                        CALL    DisplayHexValue
                        MOVF    ObjectCounterL,w
                        CALL    DisplayHexValue
#else
; display decimal value
                        MOVF    ObjectCounterG,w
                        MOVWF   BinG
                        MOVF    ObjectCounterH,w
                        MOVWF   BinH
                        MOVF    ObjectCounterL,w
                        MOVWF   BinL
                        CALL    BIN2BCD
                        CALL    DisplayBCD_Value
; display delimiter ('_')
                        MOVLW   '_'
                        CALL    T_SendChar
                        CALL    ReadRT_Seconds

                        CALL    BIN2BCD
                        CALL    DisplayBCD_Value
#endif
                        CALL    T_DisplayCRLF
                        GOTO    RunCommandRetZ
RunCommand00c1:
                        MOVLW   'I'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; check zero-termination
                        INCF    FSR,f
                        MOVLW   0x00
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; "ATI" command
                        CALL    T_DisplayCRLF
; display decimal value
                        MOVF    ObjectCounterG,w
                        MOVWF   BinG
                        MOVF    ObjectCounterH,w
                        MOVWF   BinH
                        MOVF    ObjectCounterL,w
                        MOVWF   BinL
                        CALL    BIN2BCD
                        CALL    DisplayBCD_Value
; display delimiter ('_')
                        MOVLW   '_'
                        CALL    T_SendChar
                        CALL    ReadRT_Seconds

                        CALL    BIN2BCD
                        CALL    DisplayBCD_Value

                        CALL    ClearObjectCounter
                        CALL    ClearRT_Variables
                        GOTO    RunCommandRetZ
RunCommand00d:
; check for 'I'
                        MOVLW   'I'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommand00e   ; try next cmd
                        INCF    FSR,f
                        MOVLW   'N'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
                        INCF    FSR,f
                        MOVLW   'I'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
                        INCF    FSR,f
                        MOVLW   'T'
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; check zero-termination
                        INCF    FSR,f
                        MOVLW   0x00
                        SUBWF   INDF,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandRetNone
; "INIT" command
                        CALL    ClearObjectCounter
                        CALL    ClearRT_Variables
                        CALL    SendOK
                        GOTO    RunCommandRetZ
RunCommand00e:
; $$$ try next cmd
                        GOTO    RunCommandRetNone
RunCommandRetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF
RunCommandRetZ:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
SendOK:
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
                        MOVLW   'O'
                        CALL    T_SendChar
                        MOVLW   'K'
                        CALL    T_SendChar
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
                        RETURN

;--------------------------------------------------------------------
SendAlarm:
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
                        MOVLW   'A'
                        CALL    T_SendChar
                        MOVLW   'L'
                        CALL    T_SendChar
                        MOVLW   'A'
                        CALL    T_SendChar
                        MOVLW   'R'
                        CALL    T_SendChar
                        MOVLW   'M'
                        CALL    T_SendChar
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
                        RETURN

;--------------------------------------------------------------------
ReadRT_Seconds:
DisLoop1:
                        BCF     INTCON,GIE
                        BTFSC   INTCON,GIE
                        GOTO    DisLoop1

                        MOVF    RT_SecondsValueG,w
                        MOVWF   BinG
                        MOVF    RT_SecondsValueH,w
                        MOVWF   BinH
                        MOVF    RT_SecondsValueL,w
                        MOVWF   BinL
                        BSF     INTCON,GIE
                        RETURN

;--------------------------------------------------------------------
T_DisplayCRLF:
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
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
_WaitForObject01        EQU     ($-Branch_Table1)
                        GOTO    WaitForObject01
_WaitForObject02        EQU     ($-Branch_Table1)
                        GOTO    WaitForObject02
;_CheckRequiredInterval  EQU     ($-Branch_Table1)       ;
;                        GOTO    CheckRequiredInterval
_WaitForObjectToPass01  EQU     ($-Branch_Table1)       ;
                        GOTO    WaitForObjectToPass01
_WaitForObjectToPass02  EQU     ($-Branch_Table1)       ;
                        GOTO    WaitForObjectToPass02
_AlarmState01           EQU     ($-Branch_Table1)       ;
                        GOTO    AlarmState01
_AlarmState02           EQU     ($-Branch_Table1)       ;
                        GOTO    AlarmState02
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

                        CALL    WaitForObject01_Init
                        MOVLW   _WaitForObject01
                        CALL    SetState
                        CLRF    IntervalCounter
                        RETURN
;--------------------------------------------------------------------
IncIntervalCounter:
                        INCF    IntervalCounter,f
                        MOVF    IntervalCounter,w
                        SUBLW   0x02    ; max
                        BTFSS   STATUS,C
                        CLRF    IntervalCounter    ; if>max then clear
                        RETURN
                        
;--------------------------------------------------------------------
WaitForObject01_Init:
                        CALL    StartPWM
                        CLRF    EventCounter
                        CALL    SetActiveIntervalTimeout
                        CALL    ClearElapsedTime
                        RETURN
;--------------------------------------------------------------------
WaitForObject01:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObject01_Ret
; timeout - got required interval
; check IR presense
                        CALL    IR_SensorCheck
                        BTFSC   STATUS,Z
                        GOTO    WaitForObject01nd
; IR not present - object (possibly) present
                        CALL    SetActLED_OnNow
;                        CALL    SetActLED_On
;
                        INCF    EventCounter,f          ; increment, and prevent overflow
                        MOVLW   D'6'+1            ; 6*25ms=150ms length
                        SUBWF   EventCounter,w
                        BTFSC   STATUS,C
                        DECF    EventCounter,f

                        MOVLW   D'6'              ; 6*25ms=150ms length
                        SUBWF   EventCounter,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForObject01f
; object detected, change state
;                        CALL    WaitForObjectToPass01_Init

                        CALL    WaitForObject01_Init            ; the same init

                        CALL    SetActiveIntervalTimeoutP
                        CALL    ClearElapsedTime1
                        CALL    SetWaitForObjectToPassTimeout1

                        CALL    SetActLED_WaitForObjectToPass
                        MOVLW   _WaitForObjectToPass01
                        CALL    SetState
                        GOTO    WaitForObject01_Ret
; false detection - IR present
WaitForObject01nd:
                        GOTO    WaitForObject01f
; apply pause interval without PWM
WaitForObject01f:
                        CALL    StopPWM
                        CALL    IncIntervalCounter
                        CALL    SetPassiveIntervalTimeout
                        CALL    ClearElapsedTime

                        MOVLW   _WaitForObject02
                        CALL    SetState
                        GOTO    WaitForObject01_Ret
WaitForObject01_Ret:
                        RETURN

;--------------------------------------------------------------------
WaitForObject02:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObject02_Ret
; timeout - got required interval
                        CALL    StartPWM
                        CALL    SetActiveIntervalTimeout
                        CALL    ClearElapsedTime
                        MOVLW   _WaitForObject01
                        CALL    SetState
                        GOTO    WaitForObject02_Ret
WaitForObject02_Ret:
                        RETURN

;--------------------------------------------------------------------
WaitForObjectToPass01:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass01_Ret
; timeout - got required interval
; check IR presense
                        CALL    IR_SensorCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass01nd
; IR present - object (possibly) passed
                        CALL    ClearElapsedTime1
;                        CALL    SetActLED_OnNow
;                        CALL    SetActLED_On
;
                        INCF    EventCounter,f          ; increment, and prevent overflow
                        MOVLW   D'6'+1            ; 6*25ms=150ms length
                        SUBWF   EventCounter,w
                        BTFSC   STATUS,C
                        DECF    EventCounter,f

                        MOVLW   D'6'            ; 6*25ms=150ms length
                        SUBWF   EventCounter,w
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass01f
; IR present, object passed (SUCCESS)
                        CALL    SetActLED_WaitForObject

                        CALL    WaitForObject01_Init
                        CALL    IncObjectCounter
                        MOVLW   _WaitForObject01
                        CALL    SetState
                        GOTO    WaitForObjectToPass01_Ret
; IR not present, wait for timeout
WaitForObjectToPass01nd:
                        CALL    IncElapsedTime1
                        CALL    TimeoutCheck1
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass01f
; timeout - got required interval
#if 1
                        CALL    SetActLED_Error
; change state to ALARM
                        CALL    WaitForObject01_Init            ; the same init

                        MOVLW   _AlarmState01
                        CALL    SetState
                        GOTO    WaitForObjectToPass01_Ret
#endif
                        GOTO    WaitForObjectToPass01f
; apply pause interval without PWM
WaitForObjectToPass01f:
                        CALL    StopPWM
                        CALL    IncIntervalCounter
                        CALL    SetPassiveIntervalTimeoutP
                        CALL    ClearElapsedTime

                        MOVLW   _WaitForObjectToPass02
                        CALL    SetState
                        GOTO    WaitForObjectToPass01_Ret
WaitForObjectToPass01_Ret:
                        RETURN

;--------------------------------------------------------------------
WaitForObjectToPass02:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass02_Ret
; timeout - got required interval
                        CALL    StartPWM
                        CALL    SetActiveIntervalTimeoutP
                        CALL    ClearElapsedTime
                        MOVLW   _WaitForObjectToPass01
                        CALL    SetState
                        GOTO    WaitForObjectToPass02_Ret
WaitForObjectToPass02_Ret:
                        RETURN

;--------------------------------------------------------------------
AlarmState01:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    AlarmState01_Ret
; timeout - got required interval
; check IR presense
                        CALL    IR_SensorCheck
                        BTFSS   STATUS,Z
                        GOTO    AlarmState01nd
; IR present - object (possibly) passed
                        CALL    ClearElapsedTime1
;                        CALL    SetActLED_OnNow
;                        CALL    SetActLED_On
;
                        INCF    EventCounter,f          ; increment, and prevent overflow
                        MOVLW   D'6'+1            ; 6*25ms=150ms length
                        SUBWF   EventCounter,w
                        BTFSC   STATUS,C
                        DECF    EventCounter,f

                        MOVLW   D'6'            ; 6*25ms=150ms length
                        SUBWF   EventCounter,w
                        BTFSS   STATUS,Z
                        GOTO    AlarmState01f
; IR present, object passed (SUCCESS)
                        CALL    SetActLED_WaitForObject

                        CALL    WaitForObject01_Init
                        CALL    IncObjectCounter
                        MOVLW   _WaitForObject01
                        CALL    SetState
                        GOTO    AlarmState01_Ret
; IR not present, wait for timeout
AlarmState01nd:
                        CALL    IncElapsedTime1
                        CALL    TimeoutCheck1
                        BTFSS   STATUS,Z
                        GOTO    AlarmState01f
; timeout - got required interval
; do nothing, just stay here
#if 0
                        CALL    SetActLED_Error
; change state to ALARM
                        MOVLW   _AlarmState
                        CALL    SetState
                        GOTO    AlarmState01_Ret
#endif
                        GOTO    AlarmState01f
; apply pause interval without PWM
AlarmState01f:
                        CALL    StopPWM
                        CALL    IncIntervalCounter
                        CALL    SetPassiveIntervalTimeoutP
                        CALL    ClearElapsedTime

                        MOVLW   _AlarmState02
                        CALL    SetState
                        GOTO    AlarmState01_Ret
AlarmState01_Ret:
                        RETURN

;--------------------------------------------------------------------
AlarmState02:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    AlarmState02_Ret
; timeout - got required interval
                        CALL    StartPWM
                        CALL    SetActiveIntervalTimeoutP
                        CALL    ClearElapsedTime
                        MOVLW   _AlarmState01
                        CALL    SetState
                        GOTO    AlarmState02_Ret
AlarmState02_Ret:
                        RETURN

#if 0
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
                        MOVLW   _WaitForObjectToPass01
                        CALL    SetState
                        GOTO    CheckRequiredIntervalRet
CheckRequiredIntervalNA:
; back to WaitForObject state
                        CALL    SetActLED_WaitForObject
                        CALL    WaitForObject01_Init
                        MOVLW   _WaitForObject01
                        CALL    SetState
                        GOTO    CheckRequiredIntervalRet
CheckRequiredIntervalRet:
                        RETURN
#endif

;--------------------------------------------------------------------
#if 0
WaitForObjectToPass01:
                        CALL    IR_SensorCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPass01a
; IR present, object passed (SUCCESS)
                        CALL    IncObjectCounter
                        CALL    SetActLED_WaitForObject

                        CALL    WaitForObject01_Init
                        MOVLW   _WaitForObject01
                        CALL    SetState
                        GOTO    WaitForObjectToPassRet
WaitForObjectToPass01a:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitForObjectToPassRet
; timeout
                        CALL    SetActLED_Error
; send string to terminal
#if 0
; used for testing
                        CALL    SendAlarm
#endif
; change state to ALARM
                        MOVLW   _AlarmState
                        CALL    SetState
                        GOTO    WaitForObjectToPassRet
WaitForObjectToPassRet:
                        RETURN
#endif

;--------------------------------------------------------------------
AlarmState:
                        CALL    IR_SensorCheck
                        BTFSS   STATUS,Z
                        GOTO    AlarmStateRet
; IR present - begin all over again
                        CALL    SetActLED_WaitForObject

                        CALL    WaitForObject01_Init
                        MOVLW   _WaitForObject01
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
                        INCFSZ  ObjectCounterL,f
                        GOTO    IncObjectCounterRet
                        INCFSZ  ObjectCounterH,f
                        GOTO    IncObjectCounterRet
                        INCFSZ  ObjectCounterG,f
                        GOTO    IncObjectCounterRet
; keep max.value (0xFFFFFF), though this code should never happen under normal conditions
                        MOVLW   0xFF
                        MOVWF   ObjectCounterG
                        MOVWF   ObjectCounterH
                        MOVWF   ObjectCounterL
IncObjectCounterRet:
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
                        MOVLW   D'50'   ; D'47' 
                        BSF     STATUS,RP0
                        MOVWF   PR2 & 0x7F
                        BCF     STATUS,RP0
; 
                        BCF     CCP1CON,CCP1X
                        BCF     CCP1CON,CCP1Y
; set PWM duty cycle
                        CALL    StartPWM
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
StartPWM:
; set PWM duty cycle
                        MOVLW   D'20'
                        MOVWF   CCPR1L
                        RETURN                        
;--------------------------------------------------------------------
StopPWM:
; set PWM duty cycle to 0x00
                        MOVLW   0x00
                        MOVWF   CCPR1L
                        RETURN                        

;--------------------------------------------------------------------
CriticalError:
CriticalErrorReboot:
                        MOVWF   ErrorCode
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
                        MOVLW   'E'
                        CALL    T_SendChar
                        MOVLW   'r'
                        CALL    T_SendChar
                        MOVLW   'r'
                        CALL    T_SendChar
                        MOVLW   'o'
                        CALL    T_SendChar
                        MOVLW   'r'
                        CALL    T_SendChar
                        MOVLW   ' '
                        CALL    T_SendChar
                        MOVLW   'c'
                        CALL    T_SendChar
                        MOVLW   'o'
                        CALL    T_SendChar
                        MOVLW   'd'
                        CALL    T_SendChar
                        MOVLW   'e'
                        CALL    T_SendChar
                        MOVLW   ':'
                        CALL    T_SendChar
                        MOVF    ErrorCode,w
                        CALL    DisplayHexValue
                        MOVLW   CR
                        CALL    T_SendChar
                        MOVLW   LF
                        CALL    T_SendChar
                        GOTO    0x0000          ; Reset

;--------------------------------------------------------------------
#include        "actled16.asm"
#include        "ser_hw02.asm"
#include        "timeout.asm"
#include        "timeout1.asm"
#include        "delays.asm"
#include        "bin2bcd2.asm"
#include        "mul16x16.asm"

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
; change register of English letters to uppercase
; in: W [a..z]
; out:W [A..Z]
ToUpper:
                        MOVWF   temp
                        MOVLW   'a'
                        SUBWF   temp,w
                        BNC     ToUpperErr
                        MOVLW   'z'+1
                        SUBWF   temp,w
                        BC      ToUpperErr
                        MOVLW   'a'-'A'
                        SUBWF   temp,w
                        RETURN
ToUpperErr:
; do nothing if source char is out of valid range
                        MOVF    temp,w
                        RETURN

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        CALL    DisplayHex01
; Process lower 4 Bits
                        MOVF    HexValue,w
                        CALL    DisplayHex01
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
DisplayHex01:
                        ANDLW   0Fh
                        SUBLW   .10-1
                        BTFSC   STATUS,C
                        GOTO    NumberL
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        GOTO    NumberL1
NumberL:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
NumberL1:
                        GOTO    T_SendChar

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

                        CALL    ClearRT_Variables
; enable TMR0 for hardware (using interrupts) clock
; change prescaler to TMR0
                        CLRWDT
                        BSF     STATUS,RP0
; set TMR0 rate to 1:8
                        MOVLW   (1<<NOT_RBPU)|(1<<INTEDG)|(1<<PS1)
                        MOVWF   OPTION_REG & 0x7F
                        BCF     STATUS,RP0
; enable TMR0 interrupt
                        BCF     INTCON,T0IF     ; clear interrupt condition
                        BSF     INTCON,T0IE
                        RETURN

;--------------------------------------------------------------------
ClearRT_Variables:
; initialize variables
                        CLRF    RT_SecondsValueL
                        CLRF    RT_SecondsValueH
                        CLRF    RT_SecondsValueG

; preload interrupt counter
                        MOVLW   HIGH    _RT_CounterValue
                        MOVWF   RT_CounterH
                        MOVLW   LOW     _RT_CounterValue
                        MOVWF   RT_CounterL
                        RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
DisplayMessage:
                        CLRF    ByteCounter ; pointer
DisplayMessage01:
; get data byte from program memory
                        MOVF    ByteCounter,w
                        CALL    GetDataByte
                        CALL    T_SendChar

                        INCF    ByteCounter,f
                        INCF    ByteCounter,w
                        SUBWF   DataSetLength,w
                        BTFSC   STATUS,C
                        GOTO    DisplayMessage01
                        RETURN

;--------------------------------------------------------------------
T_SendChar:
                        CALL    PutByteToTX_Queue
T_SendCharWaitSend:
                        CLRWDT
                        CALL    RX_TX
                        CALL    CheckTX_QueueStatusEmpty
                        BTFSS   STATUS,Z
                        GOTO    T_SendCharWaitSend
                        RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
                        MOVWF   Offset
                        MOVF    DataSetAddrL,w
                        ADDWF   Offset,f        
                        MOVF    DataSetAddrH,w
                        BTFSC   STATUS,C
                        ADDLW   0x01
                        MOVWF   PCLATH
                        MOVF    Offset,w
                        MOVWF   PCL

;--------------------------------------------------------------------
; in: bcd1, bcd2, bcd3, bcd4 (from High to Low)
; skip leading zeroes
DisplayBCD_Value:
                        BSF     Flag,_Zero
; bcd1
                        SWAPF   bcd1,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
                        MOVF    bcd1,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
; bcd2
                        SWAPF   bcd2,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
                        MOVF    bcd2,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
; bcd3
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
; bcd4
                        SWAPF   bcd4,w
                        ANDLW   0x0F
                        CALL    DisplayBCD_Char
                        MOVF    bcd4,w
                        ANDLW   0x0F

                        BCF     Flag,_Zero      ; display any char
                        CALL    DisplayBCD_Char

                        RETURN
;--------------------------------------------------------------------
DisplayBCD_Char:
;                        MOVWF   temp    ; keep WREG
                        IORLW   0x00    ; '0'?
                        BTFSS   STATUS,Z
                        GOTO    DisplayBCD_CharNZ
                        BTFSS   Flag,_Zero
                        GOTO    DisplayBCD_CharPrt
; skip leading zeroes
                        RETURN
DisplayBCD_CharNZ:
                        BCF     Flag,_Zero
DisplayBCD_CharPrt:
                        CALL    ConvertHexToChar
                        GOTO    T_SendChar
;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:  w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
                        MOVWF   temp
                        SUBLW   0x0F
                        BTFSS   STATUS,C
                        GOTO    ConvertHexToCharErr

                        MOVF    temp,w
                        SUBLW   0x09
                        BTFSS   STATUS,C
                        GOTO    ConvertHexToChar1
                        MOVLW   '0'
ConvertHexToChar0:
                        ADDWF   temp,w
ConvertHexToCharRet:
                        BCF     STATUS,Z
                        RETURN
ConvertHexToChar1:
                        MOVLW   'A'-0x0A
                        GOTO    ConvertHexToChar0                       
ConvertHexToCharErr:
                        MOVF    temp,w
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: w='0'..'9' - valid range
; out:  w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if OK
; used RAM: temp
; OK
ConvertCharToDigit:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BTFSC   STATUS,C
                        GOTO    ConvertCharToDigitErr

                        MOVF    temp,w
                        SUBLW   '9'
                        BTFSS   STATUS,C
                        GOTO    ConvertCharToDigitErr
                        MOVLW   '0'
                        SUBWF   temp,w
ConvertCharToDigitRet:
                        BSF     STATUS,Z
                        RETURN
ConvertCharToDigitErr:
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
SetDefaultDarkTime:
                        MOVLW   HIGH    _DefaultDarkTime
                        MOVWF   SettingTimeH
                        MOVLW   LOW     _DefaultDarkTime
                        MOVWF   SettingTimeL
                        RETURN

;--------------------------------------------------------------------
; in: SettingTimeH,SettingTimeL
; out: SettingTimeH,SettingTimeL
; mod: temp, temp1
T_Multiply10:
                        MOVF    SettingTimeH,w
                        MOVWF   temp
                        MOVF    SettingTimeL,w
                        MOVWF   temp1
; *2
                        BCF     STATUS,C
                        RLF     SettingTimeL,f
                        RLF     SettingTimeH,f
; *2
                        BCF     STATUS,C
                        RLF     SettingTimeL,f
                        RLF     SettingTimeH,f
; +1
                        MOVF    temp1,w
                        ADDWF   SettingTimeL,f
                        BTFSC   STATUS,C
                        INCF    SettingTimeH,f
                        MOVF    temp,w
                        ADDWF   SettingTimeH,f
; *2
                        BCF     STATUS,C
                        RLF     SettingTimeL,f
                        RLF     SettingTimeH,f

                        RETURN

;--------------------------------------------------------------------
HelpMessageString:
                        RETLW   CR
                        RETLW   LF
                        RETLW   LF
                        RETLW   'C'
                        RETLW   'C'
                        RETLW   'N'
                        RETLW   'T'
                        RETLW   'R'
                        RETLW   ' '
                        RETLW   'R'
                        RETLW   'e'
                        RETLW   'v'
                        RETLW   '.'
                        RETLW   VERSION_STRING_01
                        RETLW   VERSION_STRING_02
                        RETLW   VERSION_STRING_03
                        RETLW   VERSION_STRING_04
                        RETLW   VERSION_STRING_05
                        RETLW   VERSION_STRING_06
                        RETLW   VERSION_STRING_07
                        RETLW   VERSION_STRING_08
                        RETLW   VERSION_STRING_09
                        RETLW   VERSION_STRING_10
                        RETLW   CR
                        RETLW   LF

_HelpMessageStringLength   EQU     $-HelpMessageString

;--------------------------------------------------------------------
BufferOverflowMessageString:
                        RETLW   CR
                        RETLW   LF
                        RETLW   LF
                        RETLW   'C'
                        RETLW   'o'
                        RETLW   'm'
                        RETLW   'm'
                        RETLW   'a'
                        RETLW   'n'
                        RETLW   'd'
                        RETLW   ' '
                        RETLW   'b'
                        RETLW   'u'
                        RETLW   'f'
                        RETLW   'f'
                        RETLW   'e'
                        RETLW   'r'
                        RETLW   ' '
                        RETLW   'o'
                        RETLW   'v'
                        RETLW   'e'
                        RETLW   'r'
                        RETLW   'f'
                        RETLW   'l'
                        RETLW   'o'
                        RETLW   'w'
                        RETLW   CR
                        RETLW   LF

_BufferOverflowMsgStringLength   EQU     $-BufferOverflowMessageString

;--------------------------------------------------------------------
                        END
