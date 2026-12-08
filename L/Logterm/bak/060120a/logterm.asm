;------- Project "LOGTERM" -------
; Date: 2006-0118

; Status: initial
; Schema: 2006-0117

#define CLOCK   D'7372800'
#define PIC18F252   1

#define HW_RX_INTERRUPT 1
#define HW_TX_INTERRUPT 0

#if PIC18F252
#define _NEXT_CMD   4   ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2   ; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD  1   ; length of GOTO instruction for PIC16
#endif


            TITLE   "PROJECT"
            LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

            CONFIG  OSC=HS
            CONFIG  PWRT=OFF
            CONFIG  BOR=ON, BORV=25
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
#include    "const.asm"
#include    "pins.asm"
#include    "ram.asm"

;--------------------------------------------------------------------

            ORG 0000h
            GOTO    StartBoot
;--------------------------------------------------------------------
; High priority interrupt vector and routine
            ORG 0x0008
            GOTO    IntHandleHigh
;           bra HighInt     ; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code can be removed if low priority interrupts are not used.

            ORG 0x0018
            MOVLW   _UnexpectedIntLow
            GOTO    CriticalErrorReboot
;            GOTO    IntHandleLow
;--------------------------------------------------------------------
IntHandleHigh:
            RETFIE

;--------------------------------------------------------------------
StartBoot:
; enable clock oscillator
            BSF     T1CON,T1OSCEN
            CLRF    PIR1    ; clear TMR1IF
; enable interrupts
            BSF     INTCON,PEIE
            BSF     PIE1,TMR1IE
;            BSF     INTCON,GIE
; set timer 1 operation
            MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)
            MOVWF   T1CON
; turn on timer1
            BSF     T1CON,TMR1ON
MainLoop:
            CLRWDT
            GOTO    MainLoop

;--------------------------------------------------------------------
#include    "24LC256.asm"

;--------------------------------------------------------------------
CriticalErrorReboot:
;
            MOVWF   ErrorCode
            RESET
;--------------------------------------------------------------------

            END
