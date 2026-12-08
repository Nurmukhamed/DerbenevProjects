; Date: 2006-0701
;------- Project 'S\L7d2x12 Main part' -------
; Status: initial

#define CLOCK   D'4000000'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
;       __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_ON & _LVP_OFF
        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_NOCLKOUT & _MCLRE_ON & _LVP_OFF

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
;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit


                        CALL    InitSerial
                        CALL    PowerOn
;                        GOTO    Test
                        CALL    DecodeCommandInit
;--------------------------------------------------------------------
                        BSF     INTCON,GIE
MainCycle:
                        CLRWDT
                        CALL    RX_TX
                        CALL    CheckRX_QeueStatusEmpty
                        BTFSC   STATUS,Z
                        GOTO    MainCycle01
                        CALL    GetByteFromRX_Queue
                        CALL    DecodeCommand
;                        MOVF    CommandCode,w
;                        CALL    PutByteToTX_Queue
;                        MOVLW   0x55
;                        CALL    PutByteToTX_Queue
MainCycle01a:
                        CLRWDT
                        CALL    RX_TX
                        CALL    CheckTX_QueueStatusEmpty
                        BTFSS   STATUS,Z
                        GOTO    MainCycle01a
MainCycle01:
                        GOTO    MainCycle
;--------------------------------------------------------------------
Test:
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0x02
                        CALL    PutByteToTX_Queue
                        MOVLW   0x03
                        CALL    PutByteToTX_Queue
                        MOVLW   0x04
                        CALL    PutByteToTX_Queue
                        MOVLW   0x05
                        CALL    PutByteToTX_Queue
                        MOVLW   0x06
                        CALL    PutByteToTX_Queue
                        MOVLW   0x07
                        CALL    PutByteToTX_Queue

                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        CALL    GetByteFromTX_Queue
                        GOTO    $
;--------------------------------------------------------------------
; Key codes
_Power                  EQU     0x81
_Mute                   EQU     0x82
_VolumeUp               EQU     0x83
_ChannelUp              EQU     0x84
_VolumeDown             EQU     0x85
_ChannelDown            EQU     0x86
_ChannelPlus10          EQU     0x87
_Recall                 EQU     0x88
_P_Mode                 EQU     0x8A
_ModeDown               EQU     0x8B
_ModeUp                 EQU     0x8C
_Std                    EQU     0x8D
_Sleep                  EQU     0x8E
_TV_Video               EQU     0x8F

;--------------------------------------------------------------------
DecodeCommandInit:
                        RETURN
;--------------------------------------------------------------------
DecodeCommand:
                        MOVWF   CommandCode
                        SUBLW   _Power
                        BTFSS   STATUS,Z
                        GOTO    DecodeCommand01
; toggle power
                        MOVLW   (1<<_Poweron)
                        XORWF   Flag,f
                        BTFSC   Flag,_Poweron
                        CALL    PowerOn
                        BTFSS   Flag,_Poweron
                        CALL    PowerOff
                        GOTO    DecodeCommandRet
DecodeCommand01:
DecodeCommandRet:
                        RETURN

;--------------------------------------------------------------------
PowerOn:
                        BSF     RAMportB,_PS_ON
                        CALL    UpdatePortB
                        RETURN

;--------------------------------------------------------------------
PowerOff:
                        BCF     RAMportB,_PS_ON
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
CriticalError:
                        BSF     STATUS,RP0
                        BCF     PORTB,_TX       ; TRISB
                        BCF     STATUS,RP0

                        MOVLW   D'50'
                        MOVWF   LoopCounter
CriticalErrorLoop:
                        CLRWDT
                        BSF     PORTB,_TX
                        CALL    Delay100ms
                        CLRWDT
                        BCF     PORTB,_TX
                        CALL    Delay100ms
                        DECFSZ  LoopCounter,f
                        GOTO    CriticalErrorLoop
HaltLoop:
                        GOTO    HaltLoop        ; Wait WDT RESET
                        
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
