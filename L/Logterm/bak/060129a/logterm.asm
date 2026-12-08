;------- Project "LOGTERM" -------
; Date: 2006-0128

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

;--------------------------------------------------------------------
StartBoot:
                CLRF    INTCON
                CALL    PoweronInit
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
                HALT
;                CALL    WriteByteToEE_Vfy
#endif

                CALL    EE_Init
;                CALL    EnableWakeupTimer
;                CALL    EnableEE_Write
;                CALL    DisplayTemperature
;--------------------------------------------------------------------
MainLoop:
            CLRWDT
                CALL    SetActLED_OnNow
                CALL    Delay100ms
                CALL    SetActLED_OffNow
                CALL    Delay100ms
;                CALL    Delay100ms
;                CALL    EnableWakeupTimer
;                SLEEP
;                CALL    DisableWakeupTimer
; measure and display temperature
                CALL    DisplayTemperature
                CALL    FlushSerialBuffer
                CALL    Delay1s
;                CALL    ProcessActLED
;                CALL    MainDelay
            GOTO    MainLoop
;--------------------------------------------------------------------
FlushSerialBuffer:
; clear RX queue
FlushSerialBuffer01:
                CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      FlushSerialBuffer02  ; empty
                CALL    GetByteFromRX_Queue
;                CALL    PutByteToTX_Queue
                BRA     FlushSerialBuffer01
FlushSerialBuffer02:
; clear TX queue
                CALL    RX_TX
                CALL    TX_QueueStatusEmpty
                BZ      FlushSerialBuffer03  ; empty
                BRA     FlushSerialBuffer02
FlushSerialBuffer03:
                RETURN
;--------------------------------------------------------------------
DisableWakeupTimer:
; stop counting
            BCF     T1CON,TMR1ON
; disable interrupts
            BCF     INTCON,PEIE
            BCF     PIE1,TMR1IE
                RETURN
;--------------------------------------------------------------------
EnableWakeupTimer:
#if 1
; enable clock oscillator
            CLRF    PIR1    ; clear TMR1IF
; enable interrupts
            BSF     INTCON,PEIE
            BSF     PIE1,TMR1IE
;            BSF     INTCON,GIE
; set timer 1 operation
; Prescaler is set to 1:8
            MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)|(1<<T1CKPS1)|(1<<T1CKPS0)     ; 1:8
;            MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)|(1<<T1CKPS0)     ; 1:2
;            MOVLW   (1<<T1OSCEN)|(1<<T1SYNC)|(1<<TMR1CS)        ; 1:1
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
TerminalMenu:
#include    "term.asm"

;--------------------------------------------------------------------
CriticalErrorReboot:
; disable interrupts
                CLRF    INTCON
; write error code to EEPROM
            MOVWF   ErrorCode

                CALL    EnableEE_Write

        MOVLW   HIGH     _EEe_ErrorCode
        MOVWF   EE_AddressH
        MOVLW   LOW     _EEe_ErrorCode
        MOVWF   EE_AddressL

                MOVF    ErrorCode,w
                CALL    WriteByteToEE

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
