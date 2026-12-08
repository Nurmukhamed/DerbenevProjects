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

;                        CALL    StartupLED_Flash

                        CALL    PWM_Init
                        CALL    ProcessActLED_Init

                        CALL    SetActLED_Ready
;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
                        CALL    MainCycleDelay
                        CALL    ProcessActLED
                        GOTO    MainCycle

;--------------------------------------------------------------------
MainCycleDelay:
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1

                        GOTO    $+1
                        GOTO    $+1
                        GOTO    $+1
                        RETURN

;--------------------------------------------------------------------
IntHandle:
                        CLRF    INTCON
                        RETFIE

;--------------------------------------------------------------------
PWM_Init:
; set PWM period
                        MOVLW   D'70'
                        BSF     STATUS,RP0
                        MOVWF   PR2 & 0x7F
                        BCF     STATUS,RP0
; 
                        BCF     CCP1CON,CCP1X
                        BCF     CCP1CON,CCP1Y
; set PWM duty cycle
                        MOVLW   D'30'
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
CriticalErrorReboot:
                        GOTO    0x0000          ; Reset

;--------------------------------------------------------------------
#include        "actled16.asm"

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
