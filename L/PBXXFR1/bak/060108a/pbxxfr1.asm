; Date: 2006-0105
;----------------------- Project 'PBXXFR1' --------------------------
; Status: initial

#define CLOCK   D'7372800'      ; 7.3728MHz
#define PIC18F452   1

;--------------------------------------------------------------------

;******************************************************************************
;   This file is a basic template for assembly code for a PIC18F452. Copy     *
;   this file into your project directory and modify or add to it as needed.  *
;                                                                             *
;   The PIC18FXXX architecture allows two interrupt configurations. This      *
;   template code is written for priority interrupt levels and the IPEN bit   *
;   in the RCON register must be set to enable priority levels. If IPEN is    *
;   left in its default zero state, only the interrupt vector at 0x008 will   *
;   be used and the WREG_TEMP, BSR_TEMP and STATUS_TEMP variables will not    *
;   be needed.                                                                *
;                                                                             *
;   Refer to the MPASM User's Guide for additional information on the         *
;   features of the assembler.                                                *
;                                                                             *
;   Refer to the PIC18FXX2 Data Sheet for additional information on the       *
;   architecture and instruction set.                                         *
;                                                                             *
;******************************************************************************
;                                                                             *
;    Filename:                                                                *
;    Date:                                                                    *
;    File Version:                                                            *
;                                                                             *
;    Author:                                                                  *
;    Company:                                                                 *
;                                                                             * 
;******************************************************************************
;                                                                             *
;    Files required:         P18F452.INC                                      *
;                                                                             *
;******************************************************************************

        LIST P=18F452           ;directive to define processor
#include <P18F452.INC>  ;processor specific variable definitions

;--------------------------------------------------------------------
#include    "pins.asm"
#include    "const.asm"
#include    "ram.asm"

;******************************************************************************
;Configuration bits
;Microchip has changed the format for defining the configuration bits, please 
;see the .inc file for futher details on notation.  Below are a few examples.



;   Oscillator Selection:
        CONFIG  CPB=ON, CPD=ON
        CONFIG  CP0=ON, CP1=ON, CP2=ON, CP3=ON
        CONFIG  WRT0=OFF, WRT1=OFF, WRT2=OFF, WRT3=OFF
        CONFIG  WRTB=OFF, WRTD=OFF,WRTC=OFF
        CONFIG  EBTR0=OFF, EBTR1=OFF, EBTR2=OFF, EBTR3=OFF
        CONFIG  OSCS=OFF, OSC = HS
        CONFIG  PWRT=ON, WDT=OFF
        CONFIG  BOR=ON, BORV=42
        CONFIG  WDTPS=128
        CONFIG  CCP2MUX=OFF
        CONFIG  LVP=OFF
        CONFIG  STVR=ON                         ; enable RESET on stack overflow

;******************************************************************************
;Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

                CBLOCK  0x080
                WREG_TEMP       ;variable used for context saving 
                STATUS_TEMP     ;variable used for context saving
                BSR_TEMP        ;variable used for context saving
                ENDC

                CBLOCK  0x000
                EXAMPLE         ;example of a variable in access RAM
                ENDC

;******************************************************************************
#if 0
;EEPROM data
; Data to be programmed into the Data EEPROM is defined here
                ORG     0xf00000

                DE      "Test Data",0,1,2,3,4,5
#endif

;******************************************************************************
;Reset vector
; This code will start executing when a reset occurs.

                ORG     0x0000

                GOTO    ResetVector             ;go to start of main code

;******************************************************************************
;High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

                ORG     0x0008

                bra     HighInt         ;go to high priority interrupt routine

;******************************************************************************
;Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                ORG     0x0018

                movff   STATUS,STATUS_TEMP      ;save STATUS register
                movff   WREG,WREG_TEMP          ;save working register
                movff   BSR,BSR_TEMP            ;save BSR register

;       *** low priority interrupt code goes here ***


                movff   BSR_TEMP,BSR            ;restore BSR register
                movff   WREG_TEMP,WREG          ;restore working register
                movff   STATUS_TEMP,STATUS      ;restore STATUS register
                retfie

;******************************************************************************
;High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;       *** high priority interrupt code goes here ***


                retfie  FAST

;--------------------------------------------------------------------
#include    "ser452.asm"
#include    "cmd_rdr.asm"
#include    "actled.asm"
#include    "cmd_parser.asm"
#include    "eei452.asm"
#include    "eei_map.asm"

;--------------------------------------------------------------------
ResetVector:
                CLRF    INTCON
                CALL    PoweronInit

                CALL    InitSerial
                CALL    DetectTerminalActivity
                BTFSC   STATUS,Z
                CALL    TerminalMenu

                CALL    ProcessActLED_Init
                CALL    SetActLED_Ready
;--------------------------------------------------------------------
MainLoop:
                CLRWDT
                CALL    ProcessActLED
                GOTO    MainLoop

;--------------------------------------------------------------------
; out: zero flag is set if terminal activity detected
DetectTerminalActivity:
                        CALL    ME_ClearElapsedTime
                        CALL    ME_SetTerminalTimeout
DetectTerminalActivity01:
                CLRWDT
                BTFSC   PIR1,RCIF  ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     DetectTerminalActivityOk

                CALL    ME_IncTimeTimeoutCheck
                BZ      DetectTerminalActivityNone

                GOTO    DetectTerminalActivity01
DetectTerminalActivityOk:
                MOVF    RCREG,W        ; $$$ change to RCREG2 later
; terminal activity detected
                        BSF     STATUS,Z
                        RETLW   0x00
DetectTerminalActivityNone:
; terminal activity is not detected
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
TerminalMenu:
#include    "term.asm"

;--------------------------------------------------------------------
_TerminalTimeout                EQU     D'15000'                ;
_TerminalTimeoutG               EQU     D'5'
ME_SetTerminalTimeout:
                        MOVLW   _TerminalTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _TerminalTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _TerminalTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
                        CLRF    ME_ElapsedTimeG
                        CLRF    ME_ElapsedTimeH
                        CLRF    ME_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
                        INCFSZ  ME_ElapsedTimeL,f
                        BRA     ME_IE0
                        INCFSZ  ME_ElapsedTimeH,f
                        BRA     ME_IncElapsedTimeRet
                        INCF    ME_ElapsedTimeG,f
                        RETURN
ME_IE0:
                        BRA     ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
ME_IncTimeTimeoutCheck:
                        RCALL   ME_IncElapsedTime
;                       BRA     ME_TimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ME_TimeoutG,w           ;
                        SUBWF   ME_ElapsedTimeG,w               ; W:=ElapsedTimeG-nn
                        BNZ     ME_TE_TimeoutG          ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ME_TimeoutH,w           ;
                        SUBWF   ME_ElapsedTimeH,w               ; W:=ElapsedTimeH-nn
                        BNZ     ME_TE_TimeoutL
; Compare lower bytes
                        MOVF    ME_TimeoutL,W           ;
                        SUBWF   ME_ElapsedTimeL,w               ;W:=ElapsedTimeL-nn
                        BNC     ME_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_TE_TimeoutG:
                        BRA     ME_TE_TimeoutG1
ME_TE_TimeoutG1:
                        NOP
ME_TE_TimeoutL:
                        NOP
                        BNC     ME_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
CriticalErrorReboot:
; flash leds
; $$$
                    RESET

;--------------------------------------------------------------------
ActLED_On:
                    BSF LATB,_ActLED
                    RETURN

;--------------------------------------------------------------------
ActLED_Off:
                    BCF LATB,_ActLED
                    RETURN

;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
                        MOVWF   temp
                        MOVLW   'a'
                        SUBWF   temp,w
                        BNC     ToUpperErr
                        MOVLW   'z'+1
                        SUBWF   temp,w
                        BC      ToUpperErr
                        MOVLW   'a'-'A'
                        SUBWF   temp,w
                        RETURN
; no change otherwise
ToUpperErr:
                        MOVF    temp,w
                        RETURN

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:  w=0x00.. 0x09
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToDigit:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BTFSS   STATUS,C
                        SUBLW   ('0'-1-('9'+1))
; C=0 if W='0'..'9'
                        BC      ConvertCharToDigitErr
                        MOVLW   '0'
                        SUBWF   temp,w
; result is SUCCESS
                        BCF     STATUS,Z
                        RETURN
ConvertCharToDigitErr:
; result is FAILURE
                        BSF     STATUS,Z
                        RETLW   0x00    ; return 0x00

;--------------------------------------------------------------------
PoweronInit:
; initialize ports
; PORTA
                    CLRF    LATA
                    MOVLW   (1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                    MOVWF   ADCON1
                    MOVLW   (1<<ADCS1)
                    MOVWF   ADCON0
                    MOVLW   _Init_A
                    MOVWF   TRISA
; PORTB
                    CLRF    LATB
                    MOVLW   _Init_B
                    MOVWF   TRISB
; PORTC
                    CLRF    LATC
                    MOVLW   _Init_B
                    MOVWF   TRISC
; PORTD
                    CLRF    LATD
                    MOVLW   _Init_B
                    MOVWF   TRISD
; PORTE
                    MOVLW   (1<<_NOT_CHIP_ENABLE)|(1<<_PLAY_REC)
                    MOVWF   LATE
                    MOVLW   _Init_E
                    MOVWF   TRISE
                    RETURN

;******************************************************************************
;End of program

                END
