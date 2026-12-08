; Date: 2006-0708
;------- Project 'S_CL610' -------
; Status: initial

#define CLOCK   D'4000000'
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
                        CALL    PowerOnDelay

#if 0
          GOTO    CriticalError
#endif
                        CALL    InitSerial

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
_SendCR                 EQU     ($-Branch_Table1)       ; 0x01
                        GOTO    SendCR
_WaitPrompt             EQU     ($-Branch_Table1)       ; 0x01
                        GOTO    WaitPrompt
_SendCommand            EQU     ($-Branch_Table1)       ; 0x01
                        GOTO    SendCommand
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
                        GOTO    SetState

;--------------------------------------------------------------------
SendCR:
                        MOVLW   0x0D
                        CALL    PutByteToTX_Queue

                        CALL    SetActLED_WaitReady
; change state
                        MOVLW   _WaitPrompt
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
WaitPrompt:
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    WaitPrompt01
                        CALL    GetByteFromRX_Queue
; check for '>'
                        SUBLW   '>'
                        BTFSS   STATUS,Z
                        GOTO    WaitPrompt01
; change state
                        MOVLW   _SendCommand
                        CALL    SetState
                        GOTO    WaitPromptRet
WaitPrompt01:
                        GOTO    WaitPromptRet
WaitPromptRet:
                        RETURN

;--------------------------------------------------------------------
SendCommand:
;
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
                        
#if 0
;--------------------------------------------------------------------
CriticalError:
                        CALL    SelectNone
; wait for WDT reset
                        CLRF    INTCON
HaltLoop:
                        GOTO    HaltLoop

#endif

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
