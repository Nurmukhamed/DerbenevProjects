;------- Project "LOGTERM" -------
; Date: 2006-0209

; Status: in progress
; Schema: 2006-0117

#define CLOCK   D'7372800'
#define PIC18F252   1

#if PIC18F252
#define _NEXT_CMD   4   ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2   ; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD  1   ; length of GOTO instruction for PIC16
#endif

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '6'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '2'
#define VERSION_STRING08        '0'
#define VERSION_STRING09        '9'
#define VERSION_STRING10        'a'


            TITLE   "PROJECT"
            LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

            CONFIG  OSC=HS
            CONFIG  PWRT=OFF
            CONFIG  BOR=OFF, BORV=25
            CONFIG  WDT=OFF, WDTPS=128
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

; check if have TMR0 overflow interrupt enabled
                        BTFSS   PIE1,TMR1IE
                        BRA     IntHandleNext01
; TIMER1 interrupt enabled
; check if have TMR0 overflow interrupt
                        BTFSS   PIR1,TMR1IF
                        BRA     IntHandleNext01 ; check next interrupt source
; clear flag
                        BCF     PIR1,TMR1IF
;                        BRA     IntHandleTMR1_Done
IntHandleTMR1_Done:
                        BRA     IntHandleRet
IntHandleNext01:
; should never get here (unexpected interrupt)
                        MOVLW   _UnexpectedIntHigh
                        GOTO    CriticalErrorReboot
IntHandleRet:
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
#include        "24LC256.asm"
#include        "actled.asm"
#include        "ser252.asm"
#include        "cmd_rdr.asm"
#include        "ds1820tp.asm"
#include        "ds1820tm.asm"
#include        "ds1820r.asm"
#include        "dly_p18.asm"
#include        "ee_data.asm"
#include        "pcf8583c.asm"
#include        "cmd_rl.asm"
#include        "int_ee.asm"

;--------------------------------------------------------------------
StartBoot:
                CLRF    INTCON
                CALL    PoweronInit
#if 0
; $$$ TEST
                LFSR    FSR1,CommandStringBuffer
                MOVLW   '1'
                MOVWF   POSTINC1
                MOVLW   '2'
                MOVWF   POSTINC1
                MOVLW   ':'
                MOVWF   POSTINC1
                MOVLW   '3'
                MOVWF   POSTINC1
                MOVLW   '4'
                MOVWF   POSTINC1
                MOVLW   ':'
                MOVWF   POSTINC1
                MOVLW   '5'
                MOVWF   POSTINC1
                MOVLW   '6'
                MOVWF   POSTINC1
                CLRF    INDF1
                        CALL    ParseHHMMSS
                HALT
#endif
                CALL    PowerupDelay
#if 1
; activate LED
                CALL    SetActLED_OnNow

                CALL    InitSerial
                CALL    DetectTerminalActivity
                BTFSC   STATUS,Z
                CALL    TerminalMenu
; deactivate LED
                CALL    SetActLED_OffNow
; init
#endif
                CALL    ProcessActLED_Init
                CALL    SetActLED_Ready
#if 0
; TEST ONLY
                CALL    EE_Init
                CALL    EnableEE_Write

                CLRF    EE_AddressH
                CLRF    EE_AddressL
                MOVLW   0x12
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVLW   0x23
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVLW   0x34
                CALL    WriteByteToEE
        INCF    EE_AddressH,f
        CLRF    EE_AddressL
                MOVLW   0xAB
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVLW   0xBC
                CALL    WriteByteToEE
        MOVLW   0x7F
        MOVWF   EE_AddressH
        CLRF    EE_AddressL
                MOVLW   0xDE
                CALL    WriteByteToEE

                CALL    DisableEE_Write
                CALL    SetEE_Standby

                CLRWDT
                CLRF    INTCON
;                CALL    WriteByteToEE_Vfy
#endif

                CALL    EE_Init
                CALL    InitSerial
; check if external EEPROM is full
                CALL    EE_LogGetCurrentLine
                BTFSS   STATUS,Z
                GOTO     MainLoopFinished

                CALL    PCF_Init
                CALL    CheckTimeCriteriaInit
;--------------------------------------------------------------------
MainLoop:
                CLRWDT
;                CALL    SetActLED_OnNow
;                CALL    Delay100ms
;                CALL    SetActLED_OffNow
                CALL    EnableWakeupTimer
; idle wait
                SLEEP
                CALL    DisableWakeupTimer
; measure and display temperature
                CALL    SetActLED_OnNow
;                CALL    Delay100ms
;                CALL    SetActLED_OffNow
;                CALL    Delay100ms

                CALL    ReadCurrentTime
                CALL    CheckTimeCriteria
                BNZ     MainLoopSkip
#if 0
                CALL    DisplayCurrentTime
                CALL    DisplayTemperature
#else
                CALL    ReadCurrentDate
                CALL    ReadCurrentTime
                CALL    ReadSensors
                CALL    EnableEE_Write
                CALL    EE_LogAddLine
                BTFSS   STATUS,Z
                GOTO     MainLoopFinished       ; if overflow
                CALL    SetEE_Standby
#endif
MainLoopSkip:
                CALL    FlushSerialBuffer
                CALL    SetActLED_OffNow
                BTFSC   PIR1,RCIF  ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                CALL    TerminalMenuFromMain

                GOTO    MainLoop

;--------------------------------------------------------------------
; Show data on terminal
EE_LogRead:
                CLRF    TempCounterH
                CLRF    TempCounterL
EE_LogRead01:
                MOVLW   HIGH (_ExtEE_Size>>4)
                SUBWF   TempCounterH,w
                BNZ     EE_LogRead02
                MOVLW   LOW (_ExtEE_Size>>4)
                SUBWF   TempCounterL,w
                BNZ     EE_LogRead02
                BRA     EE_LogReadRet
EE_LogRead02:
                MOVF    TempCounterH,w
                MOVWF   EE_AddressH
                MOVF    TempCounterL,w
                MOVWF   EE_AddressL
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                MOVLW   0xF0
                ANDWF   EE_AddressL,f
; clear first byte of each string (to 0xFF)
                CALL    ReadByteFromEE
                SUBLW   0xFF
                BZ      EE_LogReadRet

                CALL    CMD_DisplayCRLF
                        MOVF    EE_AddressH,w
                        CALL    CMD_DisplayHexValue
                        MOVF    EE_AddressL,w
                        CALL    CMD_DisplayHexValue
                        MOVLW   '>'
                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
; YY
                        CALL    ReadByteFromEE
                        CALL    CMD_DisplayHexValue
                        MOVLW   '-'
                        CALL    CMD_SendChar
                        CALL    IncEE_Address
; MM
                        CALL    ReadByteFromEE
                        CALL    CMD_DisplayHexValue
                        MOVLW   '-'
                        CALL    CMD_SendChar
                        CALL    IncEE_Address
; DD
                        CALL    ReadByteFromEE
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        CALL    IncEE_Address
; HH
                        CALL    ReadByteFromEE
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        CALL    IncEE_Address
; MM
                        CALL    ReadByteFromEE
                        CALL    CMD_DisplayHexValue
                        MOVLW   ':'
                        CALL    CMD_SendChar
                        CALL    IncEE_Address
; SS
                        CALL    ReadByteFromEE
                        CALL    CMD_DisplayHexValue
                        MOVLW   ' '
                        CALL    CMD_SendChar
                        CALL    IncEE_Address
; temperature #0
                        CALL    ReadByteFromEE
                        MOVWF   DSSIGN
                        CALL    IncEE_Address
                        CALL    ReadByteFromEE
                        MOVWF   DSMAG
                        CALL    IncEE_Address
; check sign
            MOVF    DSSIGN,f
            BCF     STATUS,C
            BTFSS   STATUS,Z
            BSF     STATUS,C
            RRCF    DSMAG,w

; Display temperature on terminal and place to [FSR1]
            LFSR    FSR1,EnvTemperatureText
            CALL    ConvertTemperatureToText
            LFSR    FSR1,EnvTemperatureText
            CALL    T_DisplayMessageFSR1

                        MOVLW   ','
                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
; temperature #1
                        CALL    ReadByteFromEE
                        MOVWF   DSSIGN
                        CALL    IncEE_Address
                        CALL    ReadByteFromEE
                        MOVWF   DSMAG
                        CALL    IncEE_Address
; check sign
            MOVF    DSSIGN,f
            BCF     STATUS,C
            BTFSS   STATUS,Z
            BSF     STATUS,C
            RRCF    DSMAG,w

; Display temperature on terminal and place to [FSR1]
            LFSR    FSR1,EnvTemperatureText
            CALL    ConvertTemperatureToText
            LFSR    FSR1,EnvTemperatureText
            CALL    T_DisplayMessageFSR1

                        CALL    FlushSerialBuffer

                INCF    TempCounterL,f
                BTFSC   STATUS,Z
                INCF    TempCounterH,f
                BRA     EE_LogRead01

EE_LogReadRet:
                RETURN

;--------------------------------------------------------------------
; Read EEPROM Status
; out: LogCounterH, LogCounterL - last free position
; out: sero flag is set if OK (free space available)
EE_LogGetCurrentLine:
; look for 0xFF (if found then it is the last free)
                CLRF    TempCounterH
                CLRF    TempCounterL
EE_LogGetCurrentLine01:
                MOVLW   HIGH (_ExtEE_Size>>4)
                SUBWF   TempCounterH,w
                BNZ     EE_LogGetCurrentLine02
                MOVLW   LOW (_ExtEE_Size>>4)
                SUBWF   TempCounterL,w
                BNZ     EE_LogGetCurrentLine02
; return
; no free space
                BRA     EE_LogGetCurrentLineErr
EE_LogGetCurrentLine02:
                MOVF    TempCounterH,w
                MOVWF   EE_AddressH
                MOVF    TempCounterL,w
                MOVWF   EE_AddressL

                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                MOVLW   0xF0
                ANDWF   EE_AddressL,f
; clear first byte of each string (to 0xFF)
                CALL    ReadByteFromEE
                SUBLW   0xFF
                BZ      EE_LogGetCurrentLineOk
;
                INCF    TempCounterL,f
                BTFSC   STATUS,Z
                INCF    TempCounterH,f
                BRA     EE_LogGetCurrentLine01
EE_LogGetCurrentLineOk:
; write result
                MOVF    TempCounterH,w
                MOVWF   LogCounterH
                MOVF    TempCounterL,w
                MOVWF   LogCounterL
                BSF     STATUS,Z
                RETLW   0x00
EE_LogGetCurrentLineErr:
                BCF     STATUS,Z
                RETLW   0xFF

;--------------------------------------------------------------------
; Add data to current line and move to next
; in/out: LogCounterH, LogCounterL, Years, Months, Days, Hours, Minutes, S0_DSSIGN, S0_DSMAG, S1_DSSIGN, S1_DSMAG
; out: zero flag is clear if OVERFLOW
EE_LogAddLine:
; check overflow condition
                MOVLW   HIGH (_ExtEE_Size>>4)
                SUBWF   LogCounterH,w
                BNZ     EE_LogAddLine01
                MOVLW   LOW (_ExtEE_Size>>4)
                SUBWF   LogCounterL,w
                BNZ     EE_LogAddLine01
; return
                BRA     EE_LogAddLineOverflow
EE_LogAddLine01:
                MOVF    LogCounterH,w
                MOVWF   EE_AddressH
                MOVF    LogCounterL,w
                MOVWF   EE_AddressL

                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                MOVLW   0xF0
                ANDWF   EE_AddressL,f
; Write date
                MOVF    Years,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    Months,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    Days,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
; write time
                MOVF    Hours,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    Minutes,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    Seconds,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
; Write temperature values
                MOVF    S0_DSSIGN,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    S0_DSMAG,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    S1_DSSIGN,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
                MOVF    S1_DSMAG,w
                CALL    WriteByteToEE
                CALL    IncEE_Address
; move to next position
                CALL    IncLogCounter
; result is OK
                BSF     STATUS,Z
                RETLW   0x00
EE_LogAddLineOverflow:
                BCF     STATUS,Z
                RETLW   0xFF

;--------------------------------------------------------------------
IncLogCounter:
                INCF    LogCounterL,f
                BTFSC   STATUS,Z
                INCF    LogCounterH,f
                RETURN

;--------------------------------------------------------------------
_ExtEE_Size     EQU     0x8000  ; for 24LC256
EE_ClearCommand:
                CLRF    TempCounterH
                CLRF    TempCounterL

EE_ClearCommand01:
                MOVLW   HIGH (_ExtEE_Size>>4)
                SUBWF   TempCounterH,w
                BNZ     EE_ClearCommand02
                MOVLW   LOW (_ExtEE_Size>>4)
                SUBWF   TempCounterL,w
                BNZ     EE_ClearCommand02
; return
                BRA     EE_ClearCommandRet
EE_ClearCommand02:
                MOVF    TempCounterH,w
                MOVWF   EE_AddressH
                MOVF    TempCounterL,w
                MOVWF   EE_AddressL
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                RLCF    EE_AddressL,f
                RLCF    EE_AddressH,f
                MOVLW   0xF0
                ANDWF   EE_AddressL,f
; clear first byte of each string (to 0xFF)
                MOVLW   0xFF
                MOVWF   EE_Data
                CALL    WriteByteToEE
;
                INCF    TempCounterL,f
                BTFSC   STATUS,Z
                INCF    TempCounterH,f
                BRA     EE_ClearCommand01
EE_ClearCommandRet:
                CLRF    LogCounterH
                CLRF    LogCounterL
                RETURN

;--------------------------------------------------------------------
CheckTimeCriteriaInit:
;                MOVF    Minutes,w
                MOVF    Seconds,w
                MOVWF   RT_MinutesPrev
                BCF     Flag,_TimeEventActive
                RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (time is right)
;  active every 30 minutes (aligning with time) only once
CheckTimeCriteria:
                BTFSC   Flag,_TimeEventActive
                BRA     CheckTimeCriteria01     ; wait for time change
; check if minutes is 0x0N 0x3N
                MOVF    Minutes,w
;                MOVF    Seconds,w
                ANDLW   0xF0
                MOVWF   temp
                MOVLW   0x00
                SUBWF   temp,w
                BZ      CheckTimeCriteria02     ; 0x0N
                MOVLW   0x30
                SUBWF   temp,w
                BZ      CheckTimeCriteria02     ; 0x3N
                BRA     CheckTimeCriteriaRetNone
CheckTimeCriteria01:
; compare current time with previous
                MOVF    Minutes,w
;                MOVF    Seconds,w
                ANDLW   0xF0
                MOVWF   temp
                MOVF    RT_MinutesPrev,w
;                MOVF    RT_SecondsPrev,w
                ANDLW   0xF0
                SUBWF   temp,w
                BZ      CheckTimeCriteriaRetNone        ; time not changed
; time changed
; reset flag and copy current time to previous
                CALL    CheckTimeCriteriaInit
                BRA     CheckTimeCriteriaRetNone
CheckTimeCriteria02:
; copy current time to previous
                MOVF    Minutes,w
;                MOVF    Seconds,w
                MOVWF   RT_MinutesPrev
;                MOVWF   RT_SecondsPrev
                BSF     Flag,_TimeEventActive   ; flag to indicate one-time event
                BSF     STATUS,Z
                RETLW   0x00
CheckTimeCriteriaRetNone:
                BCF     STATUS,Z
                RETLW   0xFF

;--------------------------------------------------------------------
; flash LED three times, no measure temperature here (to conserve energy)
MainLoopFinished:
                CALL    SetEE_Standby
MainLoopFinished01:
                CLRWDT
                MOVLW   D'5'
                MOVWF   FlashCounter
MainLoopFinished02:
                CALL    SetActLED_OnNow
                CALL    Delay100ms
                CALL    SetActLED_OffNow
                CALL    Delay100ms
                CALL    Delay100ms
                DECFSZ  FlashCounter,f
                BRA     MainLoopFinished02
; prepare to sleep
                CALL    EnableWakeupTimer
; idle wait
                SLEEP
                CALL    DisableWakeupTimer

                GOTO    MainLoopFinished01

;--------------------------------------------------------------------
FlushSerialBuffer:
; clear RX queue
FlushSerialBuffer01:
                CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      FlushSerialBuffer02  ; empty
                CALL    GetByteFromRX_Queue
                CALL    PutByteToTX_Queue
                BRA     FlushSerialBuffer01
FlushSerialBuffer02:
; clear TX queue
                CALL    TX_QueueStatusEmpty
                BZ      FlushSerialBuffer03  ; empty
                BRA     FlushSerialBuffer01
FlushSerialBuffer03:
                RETURN
;--------------------------------------------------------------------
DisableWakeupTimer:
; stop counting
                BCF     T1CON,TMR1ON
                
                CLRF    PIR1    ; clear TMR1IF
; disable interrupts
                BCF     INTCON,PEIE
                BCF     PIE1,TMR1IE
                BCF     INTCON,GIE
                RETURN
;--------------------------------------------------------------------
EnableWakeupTimer:
#if 1
; enable clock oscillator
                CLRF    PIR1    ; clear TMR1IF
; enable interrupts
                BSF     INTCON,PEIE
                BSF     PIE1,TMR1IE
; set timer 1 operation
; Prescaler is set to 1:8
;                MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)|(1<<T1CKPS1)|(1<<T1CKPS0)     ; 1:8
                MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)|(1<<T1CKPS1)     ; 1:4
;                MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)|(1<<T1CKPS0)     ; 1:2
;                MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)        ; 1:1
                MOVWF   T1CON
; enable 16-bit operations for TIMER1
                BSF     T1CON,RD16
; Preload timer1
_Timer1Preload  EQU     0x0000
                MOVLW   HIGH    _Timer1Preload
                MOVWF   TMR1H
                MOVLW   LOW     _Timer1Preload
                MOVWF   TMR1L
; turn on timer1
                BSF     T1CON,TMR1ON
; note: interrupt on overflow from 0xFFFF to 0x0000
#endif
; enable global interrupt bit
                BSF     INTCON,GIE
                RETURN
;--------------------------------------------------------------------
MainDelay:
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
TerminalMenuFromMain:
                CALL    SetActLED_OnNow
                CALL    InitSerial
                GOTO    Terminal
TerminalMenu:
                CALL    SetActLED_OnNow
                CALL    InitSerial
                GOTO    Terminal
#include    "term.asm"
#if 0
                CALL    SetActLED_OffNow
                RETURN
#endif
;--------------------------------------------------------------------
CriticalErrorReboot:
; disable interrupts
                CLRF    INTCON
; write error code to EEPROM
            MOVWF   ErrorCode

;        MOVLW   HIGH     _EEi_ErrorCode
;        MOVWF   EE_AddressH
        MOVLW   LOW     _EEi_ErrorCode
        MOVWF   iEE_AddressL

; no need to write the error code if it is already there
                CALL    IntEE_Read
                SUBWF   ErrorCode,w
                BZ      CriticalErrorReboot01

                CALL    EnableEE_Write

                MOVF    ErrorCode,w
                CALL    IntEE_Write
                MOVF    ErrorCode,w

CriticalErrorReboot01:

                CALL    DisableEE_Write
                CALL    SetEE_Standby
                
                MOVLW   'E'
                CALL    T_SendChar
                MOVLW   'r'
                CALL    T_SendChar
                MOVLW   'r'
                CALL    T_SendChar
                MOVLW   ':'
                CALL    T_SendChar
                MOVF    ErrorCode,w
                CALL    T_DisplayHexValue
                CALL    FlushSerialBuffer
CriticalErrorLoop:
                        CLRWDT
                        BSF   _ACT_LED_PORT,_ACT_LED_BIT
                        CALL    Delay100ms
                        BCF   _ACT_LED_PORT,_ACT_LED_BIT
                        CALL    Delay100ms
                        BRA     CriticalErrorLoop

;--------------------------------------------------------------------
PowerupDelay:
                        MOVLW   0xFF
                        MOVWF   DelayValueH
PowerupDelayLoop1:
                        CLRWDT
                        MOVLW   0xFF
                        MOVWF   DelayValueL
PowerupDelayLoop2:
                        NOP
                        NOP
                        DECFSZ  DelayValueL,f
                        BRA     PowerupDelayLoop2

                        DECFSZ  DelayValueH,f
                        BRA     PowerupDelayLoop1
                        RETURN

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
                    RETURN

;--------------------------------------------------------------------

            END
