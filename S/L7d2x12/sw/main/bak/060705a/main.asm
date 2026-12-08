; Date: 2006-0701
;------- Project 'S\L7d2x12 Main part' -------
; Status: initial

#define CLOCK   D'4000000'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
       __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_ON & _LVP_OFF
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
;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit


                        CALL    InitSerial
                        CALL    PowerOn
;    GOTO    Test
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
;MainCycle01a:
;                        CLRWDT
;                        CALL    RX_TX
;                        CALL    CheckTX_QueueStatusEmpty
;                        BTFSS   STATUS,Z
;                        GOTO    MainCycle01a
MainCycle01:
                        GOTO    MainCycle
;--------------------------------------------------------------------
Test:
; increment HIGH
                CLRF    CurrentData
Test001:
                        SWAPF   CurrentData,w
                        MOVWF   temp
                        INCF    temp,w
                        ANDLW   0x0F
                        MOVWF   temp
                        SWAPF   temp,f
                        MOVLW   0x0F
                        ANDWF   CurrentData,w
                        IORWF   temp,w
                        MOVWF   CurrentData
                GOTO    Test001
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

;POWER, P.MODE, STD, RECALL, первая цифра, вторая цифра

;--------------------------------------------------------------------
DecodeCommandInit:
                        CALL    InitState
                        RETURN

;--------------------------------------------------------------------
DecodeCommand:
                        MOVWF   CurrentData
; Fixed Timing: 14 cycles (Not incl. CALL)
                        MOVLW   _NumberOfStates
                        SUBWF   State,w                 ; W:=State-nn
                        BTFSC   STATUS,C
                        GOTO    BranchError             ; C=0 if (-)
                        MOVF    State,w
                        MOVWF   Offset

                        MOVLW   LOW Branch_Table1       ;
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
_WaitForIR_Code         EQU     ($-Branch_Table1)       ; 0x01
                        GOTO    WaitForIR_Code
_CorrectionCmdFirst     EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdFirst
_CorrectionCmdH_First   EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdH_First
_CorrectionCmdH         EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdH
_CorrectionCmdH_Send    EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdH_Send
_CorrectionCmdL_First   EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdL_First
_CorrectionCmdL         EQU     ($-Branch_Table1)       ;
                        GOTO    CorrectionCmdL
_TestCmd01              EQU     ($-Branch_Table1)       ;
                        GOTO    TestCmd01
_TestCmd02              EQU     ($-Branch_Table1)       ;
                        GOTO    TestCmd02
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
                        MOVLW   _WaitForIR_Code
                        GOTO    SetState

;--------------------------------------------------------------------
WaitForIR_Code:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code01
; prepare initial data
                        MOVLW   0x00
                        MOVWF   DataToSend
; change state
                        MOVLW   _CorrectionCmdFirst
                        CALL    SetState
                        GOTO    WaitForIR_CodeRet
WaitForIR_Code01:
                        MOVF    CurrentData,w
                        SUBLW   _ChannelDown
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code01a

                        MOVLW   _TestCmd02
                        CALL    SetState
                        GOTO    WaitForIR_CodeRet
WaitForIR_Code01a:

                        MOVF    CurrentData,w
                        SUBLW   _Power
                        BTFSS   STATUS,Z
                        GOTO    WaitForIR_Code02
                        CALL    TogglePower
                        GOTO    WaitForIR_CodeRet
WaitForIR_Code02:
WaitForIR_CodeRet:
                        RETURN

;--------------------------------------------------------------------
TestCmd01:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVLW   0x00
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
TestCmd02:
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVLW   0x23
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdFirst:
; send initial data to initial module
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVF    DataToSend,w
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _CorrectionCmdH_First
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdFirstRet
CorrectionCmdFirstRet:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdH_First:
; send initial data to initial module
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x31
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _CorrectionCmdH
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdH_FirstRet
CorrectionCmdH_FirstRet:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdH:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_01
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    CorrectionCmdH_Ret
CorrectionCmdH_01:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeUp
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdH_02
; increment HIGH
                        SWAPF   DataToSend,w
                        MOVWF   temp
                        INCF    temp,w
                        ANDLW   0x0F
                        MOVWF   temp
                        SWAPF   temp,f
                        MOVLW   0x0F
                        ANDWF   DataToSend,w
                        IORWF   temp,w
                        MOVWF   DataToSend

                        MOVLW   _CorrectionCmdH_Send
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdH_Ret
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdH_Ret
CorrectionCmdH_02:

CorrectionCmdH_Ret:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdH_Send:
; send initial data to initial module
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x01
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVF    DataToSend,w
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _CorrectionCmdH
                        CALL    SetState
                        GOTO    DecodeCommand
;                        GOTO    CorrectionCmdH_SendRet
CorrectionCmdH_SendRet:
                        RETURN


;--------------------------------------------------------------------
CorrectionCmdL_First:
; send initial data to initial module
                        MOVLW   0x55
                        CALL    PutByteToTX_Queue
                        MOVLW   0xAA
                        CALL    PutByteToTX_Queue
                        MOVLW   0x30
                        CALL    PutByteToTX_Queue
                        MOVLW   0xFF                    ; target - 0xFF=ANY
                        CALL    PutByteToTX_Queue
                        MOVF    DataToSend,w
                        CALL    PutByteToTX_Queue
; change state
                        MOVLW   _CorrectionCmdL
                        CALL    SetState
                        GOTO    CorrectionCmdL_FirstRet
CorrectionCmdL_FirstRet:
                        RETURN

;--------------------------------------------------------------------
CorrectionCmdL:
                        MOVF    CurrentData,w
                        SUBLW   _Mute
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_01
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        GOTO    CorrectionCmdL_Ret
CorrectionCmdL_01:
                        MOVF    CurrentData,w
                        SUBLW   _VolumeUp
                        BTFSS   STATUS,Z
                        GOTO    CorrectionCmdL_02
; increment LOW
; $$$               
                        GOTO    CorrectionCmdL_Ret
; return to main
; change state
                        MOVLW   _WaitForIR_Code
                        CALL    SetState
                        GOTO    CorrectionCmdL_Ret
CorrectionCmdL_02:

CorrectionCmdL_Ret:
                        RETURN

#if 0
;--------------------------------------------------------------------
DecodeCommand:
; keep WREG
                        MOVWF   CommandCode
#if 1
                        MOVF    CommandCode,w
                        SUBLW   _Power
                        BTFSS   STATUS,Z
                        GOTO    DecodeCommand01
#endif
; toggle power
                        MOVLW   (1<<_DeviceON)
                        XORWF   DeviceStatus,f
                        BTFSC   DeviceStatus,_DeviceON
                        CALL    PowerOn
                        BTFSS   DeviceStatus,_DeviceON
                        CALL    PowerOff
                        GOTO    DecodeCommandRet
DecodeCommand01:
DecodeCommandRet:
                        RETURN
#endif

;--------------------------------------------------------------------
TogglePower:
; toggle power
                        MOVLW   (1<<_DeviceON)
                        XORWF   DeviceStatus,f
                        BTFSC   DeviceStatus,_DeviceON
                        CALL    PowerOn
                        BTFSS   DeviceStatus,_DeviceON
                        CALL    PowerOff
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
