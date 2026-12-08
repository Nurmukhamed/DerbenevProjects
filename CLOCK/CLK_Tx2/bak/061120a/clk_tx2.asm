; Date: 2006-1120
;------- Project 'CLK_Tx2' -------
; Status: in progress
#define CLOCK   D'4000000'
#define PIC18F252      1

#if PIC18F252
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD      1       ; length of GOTO instruction for PIC16
#endif

#define DEBUG_NO_DS1820 0


                        TITLE   "PROJECT"
                        LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions
                CONFIG  OSC=XT
                CONFIG  PWRT=OFF
                CONFIG  WDT=ON
                CONFIG  LVP=OFF
                CONFIG  CP0=ON
                CONFIG  CP1=ON
                CONFIG  CP2=ON
                CONFIG  CP3=ON
                CONFIG  CPB=ON
                CONFIG  WRT0=OFF
                CONFIG  WRT1=OFF
                CONFIG  WRT2=OFF
                CONFIG  WRT3=OFF
                CONFIG  WRTB=OFF
                CONFIG  WRTC=OFF
                CONFIG  WRTD=OFF

;--------------------------------------------------------------------

                        ORG     0000h

                        GOTO    Start

#INCLUDE                "ram.asm"
#INCLUDE                "pins.asm"
#INCLUDE                "const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

                        ORG     0x0008

                        GOTO    IntHandleHigh

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                        ORG     0x0018
                        GOTO    IntHandleLow
;--------------------------------------------------------------------
Start:
                                CALL    PowerOnInit

                                MOVLW   _SpaceSign
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                CALL    UpdateScreen

                                CALL    PowerupDelay

                                CALL    PCF_Init

                                CALL    SetMainInitState
                                GOTO    MainLoop
;--------------------------------------------------------------------
MainLoop:
                                CLRWDT
                                CALL    MainProcess
                                GOTO    MainLoop
#if 0
        MOVLW   0xFF
        MOVWF   DSSIGN
        MOVLW   0x93
        MOVWF   DSMAG
        CALL    ConvertTemperatureToLED
        HALT
; TESTING ONLY
                                MOVLW   0x01
                                MOVWF   Hours
                                MOVLW   0x23
                                MOVWF   Minutes
                                CALL    DisplayTime
                                CALL    MainloopDelay
                                GOTO    MainLoop
#endif
                                CALL    ReadCurrentTime
;                        CALL    DisplayTemperature
                        CALL    UpdateScreen
                                CALL    SelectBrightness
                                CALL    DisplayMMSS
                                GOTO    MainLoop

;--------------------------------------------------------------------
MainProcess:
                        MOVF    MainProcessState,w

                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainBranchError                ; C=0 if (-)
                                MOVF    MainProcessState,w
                                MOVWF   ProcessMainOffsetL
                                CLRF    ProcessMainOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    ProcessMainOffsetL,f
                                RLCF    ProcessMainOffsetH,f
                                RLCF    ProcessMainOffsetL,f
                                RLCF    ProcessMainOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW MainBranchTable            ;
                                ADDWF   ProcessMainOffsetL,f             ;
                                MOVLW   HIGH MainBranchTable
                                ADDWFC  ProcessMainOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessMainOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainBranchTable:
_MainInitState                  EQU     ($-MainBranchTable)/_NEXT_CMD  ; 00
                                GOTO    MainInitState
_MainShowTimeState              EQU     ($-MainBranchTable)/_NEXT_CMD  ; 00
                                GOTO    MainShowTimeState
_HoursCorrectionState           EQU     ($-MainBranchTable)/_NEXT_CMD  ; 00
                                GOTO    HoursCorrectionState
MainBranchTable_End             EQU     $
_NumberOfMainProcessStates      EQU     (MainBranchTable_End-MainBranchTable)/_NEXT_CMD
MainBranchError:               
; System error
                                MOVLW   _MainBranchError       ; error code
                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetMainProcessState:
                                MOVWF   MainProcessState
                                RETURN
;--------------------------------------------------------------------
SetMainInitState:
                                CALL    InitFlashCounter

                                MOVLW   _MainInitState
                                CALL    SetMainProcessState
                                RETURN
;--------------------------------------------------------------------
MainInitState:
                                CALL    InitSelectButton
                                CALL    InitCorrectionButton

                                MOVLW   _MainShowTimeState
                                CALL    SetMainProcessState
                                RETURN
;--------------------------------------------------------------------
MainShowTimeState:
                                CALL    CheckSelectButton
                                BTFSS   SelectButtonFlags,_ButtonPressed
                                BRA     MainShowTimeState01
; button pressed, move to HoursCorrection state
                                MOVLW   _HoursCorrectionState
                                CALL    SetMainProcessState
                                RETURN
MainShowTimeState01:
#if 0
; for TESTING
                        CALL    DisplayTemperature
                        CALL    UpdateScreen
#else
                                CALL    ReadCurrentTime
;                        CALL    DisplayTemperature
                                CALL    DisplayHHMM
                                CALL    UpdateDecimalPoint
                        CALL    UpdateScreen
#endif
                                RETURN

;--------------------------------------------------------------------
HoursCorrectionState:
                                CALL    UpdateFlashCounter
                                CALL    FlashHHdMM
                                RETURN

;--------------------------------------------------------------------
InitFlashCounter:
                                BCF     Flag,_Flash
InitFlashCounterC:
                                MOVLW   0x03
                                MOVWF   FlashCounterH
                                MOVLW   0xFF
                                MOVWF   FlashCounterL
                                RETURN

;--------------------------------------------------------------------
; in/out: Flag,_Flash
UpdateFlashCounter:
                                DECF    FlashCounterL,f
                                INCF    FlashCounterL,w
                                BNZ     UpdateFlashCounterRet
                                DECF    FlashCounterH,f
                                INCF    FlashCounterH,w
                                BNZ     UpdateFlashCounterRet

                                CALL    InitFlashCounterC

                                BTG     Flag,_Flash
UpdateFlashCounterRet:
                                RETURN

;--------------------------------------------------------------------
; Flash Hours, Display Minutes
; in: Flag,_Flash
FlashHHdMM:
                                BTFSC   Flag,_Flash
                                BRA     FlashHHdMM_Z

                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
                                BRA     FlashHHdMM_01
FlashHHdMM_Z:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
;                                BRA     FlashHHdMM_01
FlashHHdMM_01:
;
                                SWAPF   Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; in: Minutes, Seconds (BCD)
DisplayMMSS:
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
;
                                SWAPF   Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
; in: Hours, Minutes (BCD)
DisplayHHMM:
DisplayTime:
                                SWAPF   Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
;
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN
;--------------------------------------------------------------------
; Update Decimal point according to PCF_INT
UpdateDecimalPoint:
                                BCF     LED_Digit2,7    ; segment H
                                BTFSC   PORTB,_PCF_INT
                                BSF     LED_Digit2,7    ; segment H
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
UpdateScreen:
                                CALL    DeselectAllRegs
                                MOVF    LED_Digit3,w
                                CALL    SetRegData
                                CALL    SelectReg3
                                CALL    DeselectReg3

                                MOVF    LED_Digit2,w
                                CALL    SetRegData
                                CALL    SelectReg2
                                CALL    DeselectReg2

                                MOVF    LED_Digit1,w
                                CALL    SetRegData
                                CALL    SelectReg1
                                CALL    DeselectReg1

                                MOVF    LED_Digit0,w
                                CALL    SetRegData
                                CALL    SelectReg0
                                CALL    DeselectReg0
                                RETURN

;--------------------------------------------------------------------
MainloopDelay:
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        NOP
                        RETURN

;--------------------------------------------------------------------
DeselectAllRegs:
                                BCF     LATB,_RegSelect0
                                BCF     LATB,_RegSelect1
                                BCF     LATB,_RegSelect2
                                BCF     LATB,_RegSelect3
                                RETURN

;--------------------------------------------------------------------
SelectReg3:
                                BSF     LATB,_RegSelect3
                                RETURN
;--------------------------------------------------------------------
DeselectReg3:
                                BCF     LATB,_RegSelect3
                                RETURN
;--------------------------------------------------------------------
SelectReg2:
                                BSF     LATB,_RegSelect2
                                RETURN
;--------------------------------------------------------------------
DeselectReg2:
                                BCF     LATB,_RegSelect2
                                RETURN
;--------------------------------------------------------------------
SelectReg1:
                                BSF     LATB,_RegSelect1
                                RETURN
;--------------------------------------------------------------------
DeselectReg1:
                                BCF     LATB,_RegSelect1
                                RETURN
;--------------------------------------------------------------------
SelectReg0:
                                BSF     LATB,_RegSelect0
                                RETURN
;--------------------------------------------------------------------
DeselectReg0:
                                BCF     LATB,_RegSelect0
                                RETURN

;--------------------------------------------------------------------
; in: WREG
SetRegData:
                                BTFSS   WREG,2
                                BCF     LATB,_DATA2
                                BTFSC   WREG,2
                                BSF     LATB,_DATA2
#if 1
                                BCF     WREG,_PWM_DIM
#endif
                                MOVWF   PORTC           ; LED DATA port except RC2, which is used for PWM
                                RETURN
;--------------------------------------------------------------------
CriticalErrorHalt:
; $$$ to be done
                                GOTO    CriticalErrorReboot
CriticalErrorReboot:
                                MOVWF   ErrorCode
                                CALL    DisplayErrorCodeHex
DeadLoop:
                                CLRWDT
                                CLRF    INTCON
                                GOTO    DeadLoop
; $$$ to do
                                RESET
;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCodeHex:
                                MOVLW   0x0E
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                CALL    GetSym_r
;                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
;
                                SWAPF   ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    ErrorCode,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
; update screen
                                CALL    UpdateScreen
                                RETURN

;--------------------------------------------------------------------
SelectBrightness:
;                                BCF     LATC,_PWM_DIM
                                GOTO    SetBrightnessLevel
                                RETURN
;--------------------------------------------------------------------
_BrightnessLevel0x01            EQU     0x0040

; in: W=BrightnessLevel=[0x01..0x0A]
SetBrightnessLevel:
; $$$ range check                                

; set PWM operating mode
                                MOVLW   (1<<CCP1M3)|(1<<CCP1M2)
                                MOVWF   CCP1CON

; set TMR2 prescale value to D'16'
                                MOVLW   (1<<T2CKPS1)
                                MOVWF   T2CON
; set PWM Duty cycle
; update lower bits
                                MOVLW   LOW     _BrightnessLevel0x01
                                MOVWF   CCPR1L
; update higher bits
                                MOVLW   HIGH    _BrightnessLevel0x01    ; CCP1CON - bits 5,4
                                BCF     CCP1CON,4
                                BTFSC   WREG,0
                                BSF     CCP1CON,4
                                BCF     CCP1CON,5
                                BTFSC   WREG,1
                                BSF     CCP1CON,5
; enable TMR2
                                BSF     T2CON,TMR2ON
                                RETURN

;--------------------------------------------------------------------
; out: PWM_DataH, PWM_DataL
GetBrightnessPWM:
                        MOVWF   temp
; check command number range
                        MOVLW   _MaxBrightness
                        SUBWF   temp,w
                        BC      GetBrightnessPWM_RetErr   ; CommandNumber>=

                        MOVLW   HIGH    BrightnessPWM_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BrightnessPWM_Table
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    temp,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   PWM_DataL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   PWM_DataH
; Result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
GetBrightnessPWM_RetErr:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
BrightnessPWM_Table:
                        DW      0x0050
                        DW      0x00A0
ModemCMD_TableEnd:
_MaxBrightness          EQU     ($-BrightnessPWM_Table)/2    ; max allowed+1

;--------------------------------------------------------------------
PowerOnInit:
                                MOVLB   0x00
; reset control register
                                BCF     RCON,IPEN       ; Disable priority levels on interrupts (16CXXX Compatibility mode)
; initialize PORTA

                                CLRF    LATA
                                MOVLW   _Init_A
                                MOVWF   TRISA
; configure PORTA as digital I/O
                                MOVLW   (1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)
                                MOVWF   ADCON1
; initialize PORTB
                                CLRF    LATB
                                MOVLW   _Init_B
                                MOVWF   TRISB
; initialize PORTC
                                CLRF    LATC
                                MOVLW   _Init_C
                                MOVWF   TRISC
; 
                                CLRF    INTCON
                                RETURN

;--------------------------------------------------------------------
IntHandleHigh:
                                CLRF    INTCON
                                RETFIE
;--------------------------------------------------------------------

IntHandleLow:
                                CLRF    INTCON
                                RETFIE

;--------------------------------------------------------------------
PowerupDelay:
                                MOVLW   0xFF
PowerupDelay01:
                                NOP
                                NOP
                                NOP
                                NOP
                                NOP
                                NOP
                                CLRWDT
                                DECFSZ  WREG,f
                                BRA     PowerupDelay01
                                RETURN

;--------------------------------------------------------------------
#include                "pcf8583d.asm"
#include                "led7seg.asm"
#include                "ds1820r1.asm"
#include                "ds1820tp.asm"
#include                "ds1820tm.asm"
#include                "but1p18.asm"
#include                "timeout.asm"

;--------------------------------------------------------------------
#if PIC18F252
;       FILL    (RESET), 0x4000*_NEXT_CMD_REL-$-0x20
#else
        ERROR   "Not supported PIC"
#endif
;

#if $>=0x8000
        ERROR   "Out of program memory"
#endif
;--------------------------------------------------------------------
                        END

