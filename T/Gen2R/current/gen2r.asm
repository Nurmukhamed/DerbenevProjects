; Date: 2006-1212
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
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
Loop:
                CALL    DecWR_Counter
                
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
                                BCF     Flag,_DataModified

                                CALL    GetTMR0_Data
                                CALL    GetTMR1_Data
                                CALL    GetTMR3_Data

                                CALL    PrepareInterrupts
                                CALL    EnableInterrupts
MainLoop:
                                CLRWDT
                                CALL    CheckFreqButtonM
                                CALL    CheckFreqButtonP
                                CALL    UpdateFreq
;                                CALL    UpdateFreqLED

                                CALL    CheckW1_ButtonM
                                CALL    CheckW1_ButtonP
                                CALL    UpdateW1
;                                CALL    UpdateW1_LED

                                CALL    CheckW2_ButtonM
                                CALL    CheckW2_ButtonP
                                CALL    UpdateW2
;                                CALL    UpdateW2_LED

                                CALL    WriteCurrentDataToEE    ; writes modified data to EEPROM after inactivity timeout
                                GOTO    MainLoop
                                RETURN

;--------------------------------------------------------------------
UpdateFreq:
#if 0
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
UpdateW1:
#if 0
; for testing
                                BTFSS   W1_ButtonM_Flags,_ButtonCurrentlyPressed
                                CALL    W1_LED_Off
                                BTFSC   W1_ButtonM_Flags,_ButtonCurrentlyPressed
                                CALL    W1_LED_On
#endif

                                BTFSS   W1_ButtonM_Flags,_ButtonCurrentlyPressed
                                BRA     UpdateW1_01

                                BTFSS   W1_ButtonM_Flags,_ButtonTimeout
                                BRA     UpdateW1_01
; update value
                                CALL    ClearW1_ButtonM_Counter
                                BCF     W1_ButtonM_Flags,_ButtonTimeout
                                CALL    DecW1_Value
                                CALL    GetTMR1_Data
;                                BRA     UpdateW1_01
UpdateW1_01:
                                BTFSS   W1_ButtonP_Flags,_ButtonCurrentlyPressed
                                BRA     UpdateW1_02
                                BTFSS   W1_ButtonP_Flags,_ButtonTimeout
                                BRA     UpdateW1_02
; update value
                                CALL    ClearW1_ButtonP_Counter
                                BCF     W1_ButtonP_Flags,_ButtonTimeout
                                CALL    IncW1_Value
                                CALL    GetTMR1_Data
                                BRA     UpdateW1_02
UpdateW1_02:

;
UpdateW1_Ret:
                                RETURN

;--------------------------------------------------------------------
UpdateW2:
#if 0
; for testing
                                BTFSS   W2_ButtonM_Flags,_ButtonCurrentlyPressed
                                CALL    W2_LED_Off
                                BTFSC   W2_ButtonM_Flags,_ButtonCurrentlyPressed
                                CALL    W2_LED_On
#endif

                                BTFSS   W2_ButtonM_Flags,_ButtonCurrentlyPressed
                                BRA     UpdateW2_01

                                BTFSS   W2_ButtonM_Flags,_ButtonTimeout
                                BRA     UpdateW2_01
; update value
                                CALL    ClearW2_ButtonM_Counter
                                BCF     W2_ButtonM_Flags,_ButtonTimeout
                                CALL    DecW2_Value
                                CALL    GetTMR3_Data
;                                BRA     UpdateW2_01
UpdateW2_01:
                                BTFSS   W2_ButtonP_Flags,_ButtonCurrentlyPressed
                                BRA     UpdateW2_02
                                BTFSS   W2_ButtonP_Flags,_ButtonTimeout
                                BRA     UpdateW2_02
; update value
                                CALL    ClearW2_ButtonP_Counter
                                BCF     W2_ButtonP_Flags,_ButtonTimeout
                                CALL    IncW2_Value
                                CALL    GetTMR3_Data
                                BRA     UpdateW2_02
UpdateW2_02:

;
UpdateW2_Ret:
                                RETURN

;--------------------------------------------------------------------
UpdateFreqLED:
                                BTFSC   LATC,_FreqOut
                                CALL    FreqLED_On
                                BTFSS   LATC,_FreqOut
                                CALL    FreqLED_Off
                                RETURN

;--------------------------------------------------------------------
UpdateW1_LED:
                                BTFSC   LATC,_OUT1
                                CALL    W1_LED_On
                                BTFSS   LATC,_OUT1
                                CALL    W1_LED_Off
                                RETURN

;--------------------------------------------------------------------
UpdateW2_LED:
                                BTFSC   LATC,_OUT2
                                CALL    W2_LED_On
                                BTFSS   LATC,_OUT2
                                CALL    W2_LED_Off
                                RETURN

;--------------------------------------------------------------------
WriteCurrentDataToEE:
                                BTFSS   Flag,_DataModified
                                BRA     WriteCurrentDataToEE_Ret
                                CALL    DecWR_Counter
                                BNZ     WriteCurrentDataToEE_Ret
; write modified data
;        GOTO    CriticalErrorHalt
                                MOVLW   _EEi_FreqValue
                                MOVWF   iEE_Address
                                MOVF    FreqValue,w
                                CALL    IntEE_Write

                                MOVLW   _EEi_W1_Value
                                MOVWF   iEE_Address
                                MOVF    W1_Value,w
                                CALL    IntEE_Write

                                MOVLW   _EEi_W2_Value
                                MOVWF   iEE_Address
                                MOVF    W2_Value,w
                                CALL    IntEE_Write

                                BCF     Flag,_DataModified
WriteCurrentDataToEE_Ret:
                                RETURN

;--------------------------------------------------------------------
; out: Zero flag is set of 0x000000
DecWR_Counter:
                                MOVF    EE_CountdownG,w
                                IORWF   EE_CountdownH,w
                                IORWF   EE_CountdownL,w
                                BZ      DecWR_CounterZ
; decrement
                                DECF    EE_CountdownL,f
                                INCF    EE_CountdownL,w
                                BNZ     DecWR_CounterNZ

                                DECF    EE_CountdownH,f
                                INCF    EE_CountdownH,w
                                BNZ     DecWR_CounterNZ

                                DECF    EE_CountdownG,f
                                INCF    EE_CountdownG,w
                                BNZ     DecWR_CounterNZ
DecWR_CounterZ:
                                BSF     STATUS,Z
                                RETLW   0x00
DecWR_CounterNZ:
                                BCF     STATUS,Z
                                RETLW   0xFF

;--------------------------------------------------------------------
SetWR_Counter:
                                MOVLW   0x00
                                MOVWF   EE_CountdownG
                                MOVLW   0x70
                                MOVWF   EE_CountdownH
                                MOVLW   0xFF
                                MOVWF   EE_CountdownL
                                RETURN

;--------------------------------------------------------------------
; get values from EEPROM
ReadDataFromEE:
; verify EEPROM checksum
                                MOVLW   _EEi_Checksum
                                MOVWF   iEE_Address
                                CALL    IntEE_Read
                                SUBLW   HIGH    _EEi_ChecksumValue
                                BNZ     ReadDataFromEE_Defaults
                                INCF    iEE_Address,f
                                CALL    IntEE_Read
                                SUBLW   LOW     _EEi_ChecksumValue
                                BNZ     ReadDataFromEE_Defaults
#if 0
; for testing only               
                                MOVLW   0x80
                                MOVWF   FreqValue
                                MOVLW   0x80
                                MOVWF   W1_Value
                                MOVLW   0x80
                                MOVWF   W2_Value
#endif
ReadDataFromEE01:
                                MOVLW   _EEi_FreqValue
                                MOVWF   iEE_Address
                                CALL    IntEE_Read
                                MOVWF   FreqValue

                                MOVLW   _EEi_W1_Value
                                MOVWF   iEE_Address
                                CALL    IntEE_Read
                                MOVWF   W1_Value

                                MOVLW   _EEi_W2_Value
                                MOVWF   iEE_Address
                                CALL    IntEE_Read
                                MOVWF   W2_Value

                                RETURN
;--------------------------------------------------------------------
ReadDataFromEE_Defaults:
; write default values to EEPROM
                                MOVLW   _EEi_FreqValue
                                MOVWF   iEE_Address
                                MOVLW   0x80    ; Data
                                CALL    IntEE_Write

                                MOVLW   _EEi_W1_Value
                                MOVWF   iEE_Address
                                MOVLW   0x80    ; Data
                                CALL    IntEE_Write

                                MOVLW   _EEi_W2_Value
                                MOVWF   iEE_Address
                                MOVLW   0x80    ; Data
                                CALL    IntEE_Write
; update checksum
                                MOVLW   _EEi_Checksum
                                MOVWF   iEE_Address
                                MOVLW   HIGH    _EEi_ChecksumValue
                                CALL    IntEE_Write
                                INCF    iEE_Address,f
                                MOVLW   LOW     _EEi_ChecksumValue
                                CALL    IntEE_Write
                                GOTO    ReadDataFromEE01
;                                RETURN
                                
;--------------------------------------------------------------------
; decrement value, do not rollover, keep minimum (0x00)
DecFreqValue:
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
                                MOVF    FreqValue,f
                                BTFSC   STATUS,Z
                                RETURN
                                DECF    FreqValue,f
                                RETURN
;--------------------------------------------------------------------
; increment value, do not rollover, keep maximum (0xFF)
IncFreqValue:
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
                                INCF    FreqValue,w
                                BTFSC   STATUS,Z
                                RETURN
                                INCF    FreqValue,f
                                RETURN

;--------------------------------------------------------------------
; decrement value, do not rollover, keep minimum (0x00)
DecW1_Value:
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
                                MOVF    W1_Value,f
                                BTFSC   STATUS,Z
                                RETURN
                                DECF    W1_Value,f
                                RETURN
;--------------------------------------------------------------------
; increment value, do not rollover, keep maximum (0xFF)
IncW1_Value:
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
                                INCF    W1_Value,w
                                BTFSC   STATUS,Z
                                RETURN
                                INCF    W1_Value,f
                                RETURN

;--------------------------------------------------------------------
; decrement value, do not rollover, keep minimum (0x00)
DecW2_Value:
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
                                MOVF    W2_Value,f
                                BTFSC   STATUS,Z
                                RETURN
                                DECF    W2_Value,f
                                RETURN
;--------------------------------------------------------------------
; increment value, do not rollover, keep maximum (0xFF)
IncW2_Value:
                CALL    SetWR_Counter
                BSF     Flag,_DataModified
                                INCF    W2_Value,w
                                BTFSC   STATUS,Z
                                RETURN
                                INCF    W2_Value,f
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
; get data from program memory based on W1_Value
; in: W1_Value
; out: TMR1_ValueH, TMR1_ValueL
GetTMR1_Data:
                        MOVLW   (W1_Table>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    W1_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     W1_Table
                        MOVWF   TBLPTRL

                        MOVF    W1_Value,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        MOVF    W1_Value,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        TBLRD   *+
                        MOVF    TABLAT,w
                BCF     INTCON,GIE
                        MOVWF   TMR1_ValueL
                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   TMR1_ValueH
                BSF     INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
#define                 W2_Table        W1_Table
;--------------------------------------------------------------------
; get data from program memory based on W2_Value
; in: W2_Value
; out: TMR3_ValueH, TMR3_ValueL
GetTMR3_Data:
                        MOVLW   (W2_Table>>D'16')&0xFF
                        MOVWF   TBLPTRU
                        MOVLW   HIGH    W2_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     W2_Table
                        MOVWF   TBLPTRL

                        MOVF    W2_Value,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        MOVF    W2_Value,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRU,f

                        TBLRD   *+
                        MOVF    TABLAT,w
                BCF     INTCON,GIE
                        MOVWF   TMR3_ValueL
                        TBLRD   *+
                        MOVF    TABLAT,w
                        MOVWF   TMR3_ValueH
                BSF     INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
CriticalErrorHalt:
                        CLRF    INTCON  ; disable interrupts
; turn OFF outputs
                        BCF     LATC,_OUT1
                        BCF     LATC,_OUT2
                        BCF     LATC,_FreqOut
; flash all LEDs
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

#if 1
; enable TMR1 - P1
; prescaler is set to 1:1
                                MOVLW   (1<<RD16)|(1<<NOT_T1SYNC)
                                MOVWF   T1CON
; preload TMR1
                                MOVFF   TMR1_ValueH,TMR1H
                                MOVFF   TMR1_ValueL,TMR1L
                                
                                BSF     T1CON,TMR1ON
; enable interrupts
                                BCF     PIR1,TMR1IF
                                BSF     PIE1,TMR1IE
#endif
#if 1
; enable TMR3
                                MOVLW   (1<<RD16)
                                MOVWF   T3CON

; preload TMR2
                                MOVFF   TMR3_ValueH,TMR3H
                                MOVFF   TMR3_ValueL,TMR3L

; set HIGH priority for TMR3 interrupt
                                BSF     IPR2,TMR3IP

                                BSF     T2CON,TMR3ON
; enable interrupts
                                BCF     PIR2,TMR3IF
                                BSF     PIE2,TMR3IE
#endif
                                RETURN

;--------------------------------------------------------------------
EnableInterrupts:
                                MOVLW   (1<<GIE)|(1<<PEIE)|(1<<TMR0IE)
                                MOVWF   INTCON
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

; select RAM bank 0 for handling routines
                        MOVLB   0x00

                        BTFSS   PIR1,TMR1IE
                        BRA     IntHandleHigh00s
; check for TMR1 overflow interrupt condition
                        BTFSS   PIR1,TMR1IF
                        BRA     IntHandleHigh00s
; stop TMR1, Reset OUT1
                        BCF     LATC,_OUT1
                BCF     LATC,_W1_LED
                        BCF     T1CON,TMR1ON
                        BCF     PIR1,TMR1IF
IntHandleHigh00s:                        
                        BTFSS   PIR2,TMR3IE
                        BRA     IntHandleHigh00t
; check for TMR3 overflow interrupt condition
                        BTFSS   PIR2,TMR3IF
                        BRA     IntHandleHigh00t
; stop TMR3, Reset OUT2
                        BCF     LATC,_OUT2
                BCF     LATC,_W2_LED
                        BCF     T3CON,TMR3ON
                        BCF     PIR2,TMR3IF
IntHandleHigh00t:

; check for TMR1 overflow interrupt condition
                        BTFSS   INTCON,TMR0IE
                        BRA     IntHandleHigh00c
                        BTFSS   INTCON,TMR0IF
                        BRA     IntHandleHigh00c
; Preload TMR0
                                MOVF    TMR0_ValueH,w
                                MOVWF   TMR0H
                                MOVF    TMR0_ValueL,w
                                MOVWF   TMR0L
                        BCF     INTCON,TMR0IF

                        BTG     LATC,_FreqOut              ; Update output (Main Frequency)
;IntHandleHigh00a:

                        BTFSS   LATC,_FreqOut           ; LOW to HIGH transition
                        BRA     IntHandleHigh00b        ; skip
                BSF     LATC,_FREQ_LED
; Set OUT1
                        BSF     LATC,_OUT1
                BSF     LATC,_W1_LED
; Preload TMR1
                        MOVFF   TMR1_ValueH,TMR1H
                        MOVFF   TMR1_ValueL,TMR1L
                        BSF     T1CON,TMR1ON

                        BCF     PIR1,TMR1IF
                        BRA     IntHandleHigh00c
; HIGH to LOW transition
IntHandleHigh00b:
                BCF     LATC,_FREQ_LED
; Set OUT2
                        BSF     LATC,_OUT2
                BSF     LATC,_W2_LED
; Preload TMR3
                        MOVFF   TMR3_ValueH,TMR3H
                        MOVFF   TMR3_ValueL,TMR3L
                        BSF     T3CON,TMR3ON

                        BCF     PIR2,TMR3IF
IntHandleHigh00c:
IntHandleHigh01:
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
#include                "w1_tbl.asm"
#include                "eeprom.asm"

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

