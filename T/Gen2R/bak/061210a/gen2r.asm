; Date: 2006-1210
;------- Project 'Gen2R' -------
; Status: in progress
#define CLOCK   D'8000000'
#define PIC18F252      1

#if PIC18F252
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD      1       ; length of GOTO instruction for PIC16
#endif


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
#if 0
                                GOTO    CriticalErrorHalt
#endif

;--------------------------------------------------------------------
                                CALL    InitFreqButtonM
                                CALL    InitFreqButtonP
                                CALL    InitW1_ButtonM
                                CALL    InitW1_ButtonP
                                CALL    InitW2_ButtonM
                                CALL    InitW2_ButtonP

                                CALL    ReadDataFromEE
                                CALL    GetTMR0_Data

                                CALL    PrepareInterrupts
                                CALL    EnableInterrupts
MainLoop:
                                CLRWDT
                                CALL    CheckFreqButtonM
                                CALL    CheckFreqButtonP
                                CALL    UpdateFreq
                                CALL    UpdateFreqLED

;                                CALL    CheckW1_ButtonM
;                                CALL    CheckW1_ButtonP
;                                CALL    CheckW2_ButtonM
;                                CALL    CheckW2_ButtonP

                                GOTO    MainLoop
                                RETURN

;--------------------------------------------------------------------
UpdateFreq:
#if 1
; for testing
                                BTFSS   FreqButtonM_Flags,_ButtonCurrentlyPressed
                                CALL    W1_LED_Off
                                BTFSC   FreqButtonM_Flags,_ButtonCurrentlyPressed
                                CALL    W1_LED_On
#endif

                                BTFSS   FreqButtonM_Flags,_ButtonCurrentlyPressed
                                BRA     UpdateFreq01

                                BTFSS   FreqButtonM_Flags,_ButtonTimeout
                                BRA     UpdateFreq01
; update value
                                CALL    ClearFreqButtonM_Counter
                                BCF     FreqButtonM_Flags,_ButtonTimeout
                                CALL    DecFreqValue
                                CALL    GetTMR0_Data
;                                BRA     UpdateFreq01
UpdateFreq01:
                                BTFSS   FreqButtonP_Flags,_ButtonCurrentlyPressed
                                BRA     UpdateFreq02
                                BTFSS   FreqButtonP_Flags,_ButtonTimeout
                                BRA     UpdateFreq02
; update value
                                CALL    ClearFreqButtonP_Counter
                                BCF     FreqButtonP_Flags,_ButtonTimeout
                                CALL    IncFreqValue
                                CALL    GetTMR0_Data
                                BRA     UpdateFreq02
UpdateFreq02:

;
UpdateFreqRet:
                                RETURN

;--------------------------------------------------------------------
UpdateFreqLED:
                                BTFSC   LATC,_FreqOut
                                CALL    FreqLED_On
                                BTFSS   LATC,_FreqOut
                                CALL    FreqLED_Off
                                RETURN

;--------------------------------------------------------------------
; get values from EEPROM
ReadDataFromEE:
#if 1
; for testing only               
                                MOVLW   0x80
                                MOVWF   FreqValue
#endif
; $$$
                                RETURN

;--------------------------------------------------------------------
; decrement value, do not rollover, keep minimum (0x00)
DecFreqValue:
                                MOVF    FreqValue,f
                                BTFSC   STATUS,Z
                                RETURN
                                DECF    FreqValue,f
                                RETURN
;--------------------------------------------------------------------
; increment value, do not rollover, keep maximum (0xFF)
IncFreqValue:
                                INCF    FreqValue,w
                                BTFSC   STATUS,Z
                                RETURN
                                INCF    FreqValue,f
                                RETURN

;--------------------------------------------------------------------
; get data from program memory based on FreqValue
; in: FreqValue
; out: TMR0_ValueH, TMR0_ValueL
GetTMR0_Data:
                        MOVLW   (FmTable>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    FmTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     FmTable
                        MOVWF   TBLPTRL

                        MOVF    FreqValue,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        MOVF    FreqValue,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        TBLRD   *+
                        MOVF    TABLAT,w
                BCF     INTCON,GIE
                        MOVWF   TMR0_ValueL
                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   TMR0_ValueH
                BSF     INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
CriticalErrorHalt:
CriticalErrorHaltLoop:
                        CLRWDT
                        CALL    Delay100ms
                        CALL    FreqLED_On
                        CALL    W1_LED_On
                        CALL    W2_LED_On
                        CALL    Delay100ms
                        CALL    FreqLED_Off
                        CALL    W1_LED_Off
                        CALL    W2_LED_Off
                        GOTO    CriticalErrorHaltLoop

;--------------------------------------------------------------------
FreqLED_On:
                        BSF     LATC,_FREQ_LED
                        RETURN
;--------------------------------------------------------------------
FreqLED_Off:
                        BCF     LATC,_FREQ_LED
                        RETURN
;--------------------------------------------------------------------
W1_LED_On:
                        BSF     LATC,_W1_LED
                        RETURN
;--------------------------------------------------------------------
W1_LED_Off:
                        BCF     LATC,_W1_LED
                        RETURN
;--------------------------------------------------------------------
W2_LED_On:
                        BSF     LATC,_W2_LED
                        RETURN
;--------------------------------------------------------------------
W2_LED_Off:
                        BCF     LATC,_W2_LED
                        RETURN

;--------------------------------------------------------------------
PrepareInterrupts:
; enable TMR0 - Fmain
; internal OSC clock
;                                MOVLW   (1<<PSA) ; no prescaler
;                                MOVLW   (1<<T0PS1)    ; prescaler 1:8
                                MOVLW   (1<<T0PS1)|(1<<T0PS0)   ; prescaler 1:16
                                MOVWF   T0CON
                                BSF     T0CON,TMR0ON

                                MOVFF   TMR0_ValueH,TMR0H
                                MOVFF   TMR0_ValueL,TMR0L

                                BCF     INTCON,TMR0IF
                                BSF     INTCON,TMR0IE
; set HIGH priority for TMR0 interrupt
                                BSF     INTCON1,TMR0IP

#if 0
; enable TMR1 - P1
; prescaler is set to 1:1
                                MOVLW   (1<<RD16)|(1<<NOT_T1SYNC)
                                MOVWF   T1CON
; preload TMR1
                                CALL    PreloadTMR1
                                
                                BSF     T1CON,TMR1ON
; enable interrupts
                                BCF     PIR1,TMR1IF
                                BSF     PIE1,TMR1IE
#endif
                                RETURN

;--------------------------------------------------------------------
EnableInterrupts:
                                MOVLW   (1<<GIE)|(1<<PEIE)|(1<<TMR0IE)
                                MOVWF   INTCON
                                RETURN

;--------------------------------------------------------------------
PreloadTMR1:
                                MOVLW   HIGH    (0xFFFF-D'417')
                                MOVWF   TMR1H
                                MOVLW   LOW     (0xFFFF-D'417')
                                MOVWF   TMR1L
                                RETURN

;--------------------------------------------------------------------
IntHandleHigh:
; the following three lines needed when used priority interrupts
                        MOVFF   STATUS,Int_KeepSTATUS   ; save STATUS register
                        MOVFF   WREG,Int_KeepWREG       ; save working register
                        MOVFF   BSR,Int_KeepBSR         ; save BSR register

                        MOVFF   PCLATU,Int_KeepPCLATU
                        MOVFF   PCLATH,Int_KeepPCLATH

                        MOVFF   FSR2H,Int_KeepFSR2H     ; save FSR2
                        MOVFF   FSR2L,Int_KeepFSR2L     ;

                        CLRF    PCLATU

        CALL    W2_LED_On

; select RAM bank 0 for handling routines
                        MOVLB   0x00

; check for TMR1 overflow interrupt condition
                        BTFSS   INTCON,TMR0IE
                        BRA     IntHandleHigh00a
                        BTFSS   INTCON,TMR0IF
                        BRA     IntHandleHigh00a
; Preload TMR0
                                MOVF    TMR0_ValueH,w
                                MOVWF   TMR0H
                                MOVF    TMR0_ValueL,w
                                MOVWF   TMR0L
                        BCF     INTCON,TMR0IF

                        BTG     LATC,_FreqOut              ; Update output (Main Frequency)
IntHandleHigh00a:

                        BTFSS   PIR1,TMR1IE
                        BRA     IntHandleHigh01
; check for TMR1 overflow interrupt condition
                        BTFSS   PIR1,TMR1IF
                        BRA     IntHandleHigh01
; reload timer
;                        BTG     LATC,_FreqOut              ; Update output (Main Frequency)
;                        CALL    PreloadTMR1

                                MOVLW   HIGH    (0xFFFF-D'417')
                                MOVWF   TMR1H
                                MOVLW   LOW     (0xFFFF-D'417')
                                MOVWF   TMR1L

                        BCF     PIR1,TMR1IF
;                        BRA     IntHandleNxt01
IntHandleHigh01:
        CALL    W2_LED_Off
; Restore registers
                        MOVFF   Int_KeepFSR2L,FSR2L     ; restore FSR
                        MOVFF   Int_KeepFSR2H,FSR2H

                        MOVFF   Int_KeepPCLATH,PCLATH
                        MOVFF   Int_KeepPCLATU,PCLATU

                        MOVFF   Int_KeepBSR,BSR         ; restore BSR register
                        MOVFF   Int_KeepWREG,WREG       ; restore working register
                        MOVFF   Int_KeepSTATUS,STATUS   ; restore STATUS register

                        RETFIE

;--------------------------------------------------------------------
IntHandleLow:
                        CLRF    INTCON
                        RETFIE

;--------------------------------------------------------------------
#include                "dly_p18.asm"
#include                "but1p18b.asm"
#include                "fm_tbl.asm"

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

