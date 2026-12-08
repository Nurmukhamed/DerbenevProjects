;--------------------------------------------------------------------
                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
        __CONFIG _CP_ON & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

_STATUS_LED     EQU     0x3

                ORG     0x0000

                GOTO    PowerOn

                ORG     0x0004
                GOTO    IntHandle
        
                ORG     0x0008
;--------------------------------------------------------------------
PowerOn:
                CALL    PowerOnInit

MainLoop:
                CALL    DenProc
                GOTO    MainLoop


;--------------------------------------------------------------------
DenProc:
                CALL    StatusLED_On
                CALL    StatusLED_Off
                RETURN

;--------------------------------------------------------------------
PowerOnInit:
                BSF     STATUS,RP0
                BCF     PORTB,_STATUS_LED       ;TRISB,_STATUS_LED
                BCF     STATUS,RP0
                RETURN

;--------------------------------------------------------------------
StatusLED_On:
                BSF     PORTB,_STATUS_LED
                RETURN
;--------------------------------------------------------------------
StatusLED_Off:
                BCF     PORTB,_STATUS_LED
                RETURN

;--------------------------------------------------------------------
IntHandle:
                CLRF    INTCON
                RETURN



                END
