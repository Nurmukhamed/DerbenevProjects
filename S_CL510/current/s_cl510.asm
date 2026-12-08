; Date: 2007-0311
;------- Project 'S_CL510' -------
; Status: initial

#define CLOCK   D'7372800'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
       __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF
; also works
;        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_NOCLKOUT & _MCLRE_ON & _LVP_OFF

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
#include        "ram.asm"
#include        "actled16.asm"

;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit
                        CALL    InitSerial
                        CALL    PowerOnDelay

#if 0
          GOTO    CriticalError
#endif

                        CALL    MainProcInit
                        CALL    ProcessActLED_Init
;--------------------------------------------------------------------
                        BSF     INTCON,GIE
MainCycle:
                        CLRWDT
                        CALL    ProcessActLED
                        CALL    MainProc
                        GOTO    MainCycle

;--------------------------------------------------------------------
MainProcInit:
                        CALL    InitState
                        RETURN

;--------------------------------------------------------------------
MainProc:
; Fixed Timing: 14 cycles (Not incl. CALL)
                        MOVLW   _NumberOfStates
                        SUBWF   State,w                 ; W:=State-nn
                        BTFSC   STATUS,C
                        GOTO    BranchError             ; C=0 if (-)
                        MOVF    State,w
                        MOVWF   OffsetL

                        MOVLW   LOW Branch_Table1       ;
                        ADDWF   OffsetL,f                ; Offset is [00..10h]
                        MOVLW   HIGH Branch_Table1
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    OffsetL,w                
                        MOVWF   PCL                     ; load computed offset in PCL
Branch_Table1:
_Init                   EQU     ($-Branch_Table1)       ; 0x00
                        GOTO    InitState               ; 0
_SendCR                 EQU     ($-Branch_Table1)       ;
                        GOTO    SendCR
_WaitPrompt             EQU     ($-Branch_Table1)       ;
                        GOTO    WaitPrompt
_SensorCheck            EQU     ($-Branch_Table1)       ; 
                        GOTO    SensorCheck
_PowerOnCommand01       EQU     ($-Branch_Table1)       ; 
                        GOTO    PowerOnCommand01
_PowerOnCommand02       EQU     ($-Branch_Table1)       ; 
                        GOTO    PowerOnCommand02
_SendCR_01              EQU     ($-Branch_Table1)       ; 
                        GOTO    SendCR_01
_WaitPrompt01           EQU     ($-Branch_Table1)       ;
                        GOTO    WaitPrompt01
_RGB_HD_Command01       EQU     ($-Branch_Table1)       ;
                        GOTO    RGB_HD_Command01
_RGB_HD_Command02       EQU     ($-Branch_Table1)       ;
                        GOTO    RGB_HD_Command02
_PowerOffCommand01      EQU     ($-Branch_Table1)       ; 
                        GOTO    PowerOffCommand01
_PowerOffCommand02      EQU     ($-Branch_Table1)       ; 
                        GOTO    PowerOffCommand02

BranchTable1_End        EQU     $
_NumberOfStates         EQU     BranchTable1_End-Branch_Table1
BranchError:            
; System error
                        MOVLW   _BranchError    ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
SetState:
                        MOVWF   State
                        RETURN

;--------------------------------------------------------------------
InitState:
                        MOVLW   _SendCR
                        CALL    SetState
                        CALL    SetActLED_Off
                        RETURN

;--------------------------------------------------------------------
SendCR:
                        MOVLW   0x0D
                        CALL    PutByteToTX_Queue

                        CALL    SetActLED_WaitReady
                        CALL    SetWaitPromptTimeout
                        CALL    ClearElapsedTime
; change state
                        MOVLW   _WaitPrompt
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
WaitPrompt:
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    WaitPromptA
                        CALL    GetByteFromRX_Queue
; check for '>'
                        SUBLW   '>'
                        BTFSS   STATUS,Z
                        GOTO    WaitPromptA
; change state
                        MOVLW   _SensorCheck
                        CALL    SetState
                        GOTO    WaitPromptRet
WaitPromptA:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitPromptB
; timeout
                        MOVLW   _SendCR         ;_SensorCheck    
                        CALL    SetState
                        GOTO    WaitPromptRet
WaitPromptB:
WaitPromptRet:
                        RETURN

;--------------------------------------------------------------------
SendCR_01:
                        MOVLW   0x0D
                        CALL    PutByteToTX_Queue

                        CALL    SetActLED_WaitReady
                        CALL    SetWaitPromptTimeout
                        CALL    ClearElapsedTime
; change state
                        MOVLW   _WaitPrompt01
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
WaitPrompt01:
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    WaitPromptA01
                        CALL    GetByteFromRX_Queue
; check for '>'
                        SUBLW   '>'
                        BTFSS   STATUS,Z
                        GOTO    WaitPromptA01
; change state
                        MOVLW   _RGB_HD_Command01
                        CALL    SetState
                        GOTO    WaitPrompt01_Ret
WaitPromptA01:
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    WaitPromptB01
; timeout
                        MOVLW   _SendCR         ;_RGB_HD_Command01
                        CALL    SetState
                        GOTO    WaitPrompt01_Ret
WaitPromptB01:
WaitPrompt01_Ret:
                        RETURN

;--------------------------------------------------------------------
RGB_HD_Command01:
                        MOVLW   'x'
                        CALL    PutByteToTX_Queue
                        MOVLW   '2'
                        CALL    PutByteToTX_Queue
                        MOVLW   '5'
                        CALL    PutByteToTX_Queue
;                        MOVLW   '3'
;                        CALL    PutByteToTX_Queue
;                        MOVLW   'x'
;                        CALL    PutByteToTX_Queue
                        MOVLW   0x0D
                        CALL    PutByteToTX_Queue

                        CALL    SetIntercommandTimeout    ; 
                        CALL    ClearElapsedTime

                        CALL    SetActLED_Ring
; change state
                        MOVLW   _RGB_HD_Command02
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
RGB_HD_Command02:
                        CALL    RX_TXi
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    RGB_HD_Command02_Ret
; timeout
; change state
                        CALL    ReadSensor
                        BTFSS   STATUS,Z
                        GOTO    RGB_HD_Command02_Off
; On
                        CALL    ClearElapsedTime
                        GOTO    RGB_HD_Command02_Ret
RGB_HD_Command02_Off:
                        MOVLW   _SendCR
                        CALL    SetState
                        GOTO    RGB_HD_Command02_Ret
RGB_HD_Command02_Ret:
                        RETURN
;--------------------------------------------------------------------
SensorCheck:
                        CALL    ReadSensor
                        MOVLW   _PowerOnCommand01
                        BTFSS   STATUS,Z
                        MOVLW   _PowerOffCommand01
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
PowerOnCommand01:
                        MOVLW   'x'
                        CALL    PutByteToTX_Queue
;                        MOVLW   '0'
;                        CALL    PutByteToTX_Queue
                        MOVLW   '0'
                        CALL    PutByteToTX_Queue
                        MOVLW   '1'
                        CALL    PutByteToTX_Queue
;                        MOVLW   'x'
;                        CALL    PutByteToTX_Queue
                        MOVLW   0x0D
                        CALL    PutByteToTX_Queue

                        CALL    SetWaitForPowerOnTimeout
                        CALL    ClearElapsedTime

                        CALL    SetActLED_Ring
; change state
                        MOVLW   _PowerOnCommand02
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
PowerOnCommand02:
                        CALL    RX_TXi
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    PowerOnCommand02_Ret
; timeout
; change state
                        MOVLW   _SendCR_01
                        CALL    SetState
;                        GOTO    PowerOnCommand02_Ret
PowerOnCommand02_Ret:
                        RETURN

;--------------------------------------------------------------------
PowerOffCommand01:
                        MOVLW   'x'
                        CALL    PutByteToTX_Queue
;                        MOVLW   '0'
;                        CALL    PutByteToTX_Queue
                        MOVLW   '0'
                        CALL    PutByteToTX_Queue
                        MOVLW   '2'
                        CALL    PutByteToTX_Queue
;                        MOVLW   'x'
;                        CALL    PutByteToTX_Queue
                        MOVLW   0x0D
                        CALL    PutByteToTX_Queue

                        CALL    SetWaitForPowerOffTimeout
                        CALL    ClearElapsedTime

                        CALL    SetActLED_Ring
; change state
                        MOVLW   _PowerOffCommand02
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
PowerOffCommand02:
                        CALL    RX_TXi
                        CALL    IncElapsedTime
                        CALL    TimeoutCheck
                        BTFSS   STATUS,Z
                        GOTO    PowerOffCommand02_Ret
; timeout
; change state
                        MOVLW   _SendCR
                        CALL    SetState
;                        GOTO    PowerOffCommand02_Ret
PowerOffCommand02_Ret:
                        RETURN

;--------------------------------------------------------------------
StatusLED_On:
                        BSF     RAMportB,_STATUS_LED
                        CALL    UpdatePortB
                        RETURN

;--------------------------------------------------------------------
StatusLED_Off:
                        BCF     RAMportB,_STATUS_LED
                        CALL    UpdatePortB
                        RETURN

;--------------------------------------------------------------------
UpdatePortA:
                        MOVF    RAMportA,w
                        MOVWF   PORTA
                        RETURN
;--------------------------------------------------------------------
UpdatePortB:
                        MOVF    RAMportB,w
                        MOVWF   PORTB
                        RETURN

;--------------------------------------------------------------------
; empty RX queue
RX_TXi:
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    RX_TXi_Ret
                        CALL    GetByteFromRX_Queue
RX_TXi_Ret:
                        RETURN


;--------------------------------------------------------------------
IntHandle:
;                       CLRF    INTCON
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
        retfie                  ; return from interrupt
;                RETFIE
;--------------------------------------------------------------------
GetRX_Data:
                MOVF    RCREG,w
                RETURN

;--------------------------------------------------------------------
#include        "ser_hw02.asm"
#include        "delays.asm"
#include        "timeout.asm"

;--------------------------------------------------------------------
; out: zero flag is set of LOW level
ReadSensor:
                        BCF     STATUS,Z
                        BTFSS   PORTB,_SENSOR_IN
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
CriticalErrorReboot:
                        GOTO    CriticalError
;--------------------------------------------------------------------
CriticalError:
                        BSF     STATUS,RP0
                        BCF     PORTB,_TX       ; TRISB
                        BCF     STATUS,RP0

                        MOVLW   D'50'
                        MOVWF   LoopCounter
CriticalErrorLoop:
                        CLRWDT
                        BSF     PORTB,_STATUS_LED
                        CALL    Delay100ms
                        CLRWDT
                        BCF     PORTB,_STATUS_LED
                        CALL    Delay100ms
                        DECFSZ  LoopCounter,f
                        GOTO    CriticalErrorLoop
HaltLoop:
                        GOTO    HaltLoop        ; Wait WDT RESET
                        
;--------------------------------------------------------------------
PowerOnDelay:
                        MOVLW   0xFF
                        MOVWF   temp
PowerOnDelayLoop:
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        CLRWDT
                        DECFSZ  temp,f
                        GOTO    PowerOnDelayLoop
                        RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
; turn off comparators
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON
#endif
; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0
; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
                        MOVLW   _Init_A
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                        MOVLW   _Init_B
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        BCF     STATUS,RP0

                        CLRF    PORTA           ;
                        CLRF    PORTB           ;
                        CLRF    RAMportA
                        CLRF    RAMportB
                        RETURN

                        END
