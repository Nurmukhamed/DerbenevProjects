; Date: 2006-0820a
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
#define VERSION_STRING_06 '0'
#define VERSION_STRING_07 '8'
#define VERSION_STRING_08 '2'
#define VERSION_STRING_09 '0'
#define VERSION_STRING_10 'a'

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
                        CALL    MainProcessInit
                        CALL    ProcessActLED_Init

                        CALL    InitSerial
; enable interrupts
                        BSF     INTCON,GIE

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
; in: CommandBuffer[] - zero-terminated string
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
                        
                        GOTO    RunCommandRet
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
; "PING" command
                        MOVLW   _AlarmState
                        SUBWF   State,w
                        BTFSS   STATUS,Z
                        GOTO    RunCommandPingOk
; send "ALARM"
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
                        GOTO    RunCommandRet
RunCommandPingOk:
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
                        GOTO    RunCommandRet
RunCommand00b:
                        GOTO    RunCommandRet
RunCommandRetNone:
                        GOTO    RunCommandRet
RunCommandRet:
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
                        MOVLW   D'47'
                        BSF     STATUS,RP0
                        MOVWF   PR2 & 0x7F
                        BCF     STATUS,RP0
; 
                        BCF     CCP1CON,CCP1X
                        BCF     CCP1CON,CCP1Y
; set PWM duty cycle
                        MOVLW   D'20'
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
                        RETLW   ' '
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
