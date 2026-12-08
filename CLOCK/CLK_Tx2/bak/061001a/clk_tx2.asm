; Date: 2006-1001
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
                CONFIG  OSC=HS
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
                                GOTO    MainLoop

;--------------------------------------------------------------------
MainLoop:
                                CLRWDT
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
#endif
;                                CALL    ReadCurrentTime
                        CALL    DisplayTemperature
                        CALL    UpdateScreen
                                CALL    SelectBrightness
;                                CALL    DisplayMMSS
                                GOTO    MainLoop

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
CriticalErrorReboot:
; $$$ to do
                                RESET

;--------------------------------------------------------------------
SelectBrightness:
                                BCF     LATC,_PWM_DIM
                                RETURN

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

