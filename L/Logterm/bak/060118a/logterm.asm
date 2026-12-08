;------- Project 'LOGTERM" -------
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
            LIST P=18F2620

#include <p18f252.inc>        ; processor specific variable definitions

            CONFIG  OSC=HS
            CONFIG  PWRT=OFF
            CONFIG  BOREN=OFF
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

            ORG 0000h
            GOTO    StartBoot

StartBoot:

MainLoop:
            CLRWDT
            GOTO    MainLoop

;--------------------------------------------------------------------
            END
