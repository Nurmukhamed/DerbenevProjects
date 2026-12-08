; Date: 2004-1016
;------- Project 'SMGUARD main part' -------
; Status: in progress
; Schema: 2004-0307
#define LI_ION_BATTERY  0

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '4'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '1'
#define VERSION_STRING07        '0'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '6'
#define VERSION_STRING10        'a'

#define CLOCK   D'7372800'
#define PIC18F2620      1

#define HW_RX_INTERRUPT 1
#define HW_TX_INTERRUPT 0

#if PIC18F2620
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD      1       ; length of GOTO instruction for PIC16
#endif

#define MY_DEBUG        0
#define DEBUG_NO_DS1820 0
#define USE_SELF_DESTRUCT       0


                        TITLE   "PROJECT"
                        LIST P=18F2620

#include <p18f2620.inc>        ; processor specific variable definitions
#if 0
#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG       _CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H

        __CONFIG        _CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H

;__CONFIG       _CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
        __CONFIG        _CONFIG2L, _BOR_ON_2L & _BORV_27_2L & _PWRT_OFF_2L
        __CONFIG        _CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
;       __CONFIG        _CONFIG2H, _WDT_OFF_2H & _WDTPS_128_2H
; enable PWM on RB3
        __CONFIG        _CONFIG3H, _CCP2MX_OFF_3H
        __CONFIG        _CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
        __CONFIG        _CONFIG5L, _CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
;       __CONFIG        _CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
        __CONFIG        _CONFIG5H, _CPB_ON_5H & _CPD_ON_5H
        __CONFIG        _CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

        __CONFIG        _CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;       __CONFIG        _CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

        __CONFIG        _CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;       __CONFIG        _CONFIG7H, _EBTRB_OFF_7H
        __CONFIG        _CONFIG7H, _EBTRB_ON_7H
#endif
#if 1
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

#endif

; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

;--------------------------------------------------------------------

                        ORG     0000h
                        GOTO    StartBoot

#INCLUDE                "ram.asm"
#INCLUDE                "pins.asm"
#INCLUDE                "const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

                        ORG     0x0008

                        GOTO    Start_0x0500+_NEXT_CMD
;                       bra     HighInt         ; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                        ORG     0x0018
                        GOTO    Start_0x0500+_NEXT_CMD*2
;--------------------------------------------------------------------
#if 0
IntHandleLow:
; Variable definitions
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
#endif

;--------------------------------------------------------------------
PowerOnInit:
                                MOVLB   0x00
; reset control register
                                BCF     RCON,IPEN       ; Disable priority levels on interrupts (16CXXX Compatibility mode)
;                               BSF     RCON,IPEN       ; Enable priority levels on interrupts

; initialize PORTA
                                MOVLW   (1<<_NotBlueLED)
                                MOVWF   LATB

                                CLRF    LATA
; right justified result
; ADFM=1
; AN0 - analogue input, AN3=Vref+, AN2=Vref-, others are digital i/o
; PCFG3=1,PCFG2=1,PCFG1=1,PCFG0=1
                                MOVLW   (1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                                MOVWF   ADCON1

                                MOVLW   _Init_A
                                MOVWF   TRISA
; initialize PORTB
                                MOVLW   _Init_B
                                MOVWF   TRISB
; initialize PORTC
                                MOVLW   _Init_C
                                MOVWF   TRISC
; 
                                CLRF    INTCON
; Disable Timer0 interrupt
;                               BCF     INTCON,TMR0IE   ; disabled by CLRF INTCON
; stop timer0
                                BCF     T0CON,TMR0ON

; set low priority for INT1, INT2
                                BCF     INTCON3,INT1IP
                                BCF     INTCON3,INT2IP

#if 0
; interrupt on rising edge (for INT0)
                                BSF     INTCON2,INTEDG0
; interrupt on rising edge (for INT1)
                                BSF     INTCON2,INTEDG1
; interrupt on rising edge (for INT2)
                                BSF     INTCON2,INTEDG2
#endif
                                RETURN
#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
StartBoot:
#include                "bootldr.asm"
                        GOTO    Start_0x0500
                        FILL    (RESET), (Start_0x0500-$)
;--------------------------------------------------------------------
; Bootloader:
                        ORG     0x0500
Start_0x0500:
                        GOTO    Start           ; start
                        GOTO    IntHandle       ; IntHandleHigh
                        GOTO    IntHandleLow    ; not used - should never occur
#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
IntHandle:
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
                        BTFSS   INTCON,TMR0IE
                        BRA     IntHandle01
; check if have TMR0 overflow interrupt
                        BTFSS   INTCON,TMR0IF
                        BRA     IntHandle01
; TMR0 overflow
; disable TMR0 and clear event
#if DEBUG_NO_DS1820
                MOVLW   _Trap01
                GOTO    CriticalErrorReboot
#else
                RCALL   DS1820_ProcessHandler
                BCF     INTCON,TMR0IF
#endif
IntHandle01:
; check if we have RX interrupts enabled
                        BTFSC   PIE1,RCIE
                        GOTO    RX_IntHandle
IntHandle01C:
;IntHandle02:
;                       GOTO    TX_IntHandle
;IntHandle02C:
#if 1           ; 0 is for testing only
; check INT0 event and set flag _Sensor0_Event if _Sensor0_Enabled==1
                        BTFSS   INTCON,INT0IE
                        BRA     IntHandle02a
                        BTFSS   INTCON,INT0IF
                        BRA     IntHandle02a
                MOVFF   AlarmSensorFlags,WREG
                BTFSC   WREG,_Sensor0_Enabled
                BSF     WREG,_Sensor0_Event
                MOVFF   WREG,AlarmSensorFlags
                        BCF     INTCON,INT0IF
IntHandle02a:
; check INT1 event and set flag _Sensor1_Event if _Sensor1_Enabled==1
                        BTFSS   INTCON3,INT1IE
                        BRA     IntHandle02b
                        BTFSS   INTCON3,INT1IF
                        BRA     IntHandle02b
                MOVFF   AlarmSensorFlags,WREG
                BTFSC   WREG,_Sensor1_Enabled
                BSF     WREG,_Sensor1_Event
                MOVFF   WREG,AlarmSensorFlags
                        BCF     INTCON3,INT1IF
IntHandle02b:
; check INT2 event and set flag _Sensor2_Event if _Sensor2_Enabled==1
                        BTFSS   INTCON3,INT2IE
                        BRA     IntHandle02c
                        BTFSS   INTCON3,INT2IF
                        BRA     IntHandle02c
                MOVFF   AlarmSensorFlags,WREG
                BTFSC   WREG,_Sensor2_Enabled
                BSF     WREG,_Sensor2_Event
                MOVFF   WREG,AlarmSensorFlags
                        BCF     INTCON3,INT2IF
IntHandle02c:
#endif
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
                        MOVLW   _UnexpectedInt0x18
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;       *** high priority interrupt code goes here ***

                RESET   ;               GOTO    Start
;               RETFIE  FAST

#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
; Main program
Start:
                        MOVLB   0x00
;                       CLRWDT
                        CALL    PowerOnInit
#if !MY_DEBUG
                        CALL    PowerupDelay
                        CALL    T_ShowVersion
; check start type (power-on, stack error etc)
; and show result by flashing LED
                        CALL    CheckStartupType
#endif
WarmStart:

#if 0
        CALL    CheckForEmptyPassword
                LFSR    FSR1,SMS_SenderNumber
        MOVLW   '5'
        MOVWF   POSTINC1
        MOVLW   '5'
        MOVWF   POSTINC1
        MOVLW   '5'
        MOVWF   POSTINC1
        MOVLW   '8'
        MOVWF   POSTINC1
        MOVLW   '5'
        MOVWF   POSTINC1
        MOVLW   '6'
        MOVWF   POSTINC1
        MOVLW   '4'
        MOVWF   POSTINC1
        MOVLW   0x00
        MOVWF   POSTINC1
        CALL    CalculateSenderNumberLength

;       bra     $
#endif

                        CALL    IntEE_Init
                        BCF     AlarmFlags,_BusyOnDS1820
                        CALL    InitHW_SerialTX_RX

                        CALL    InitSerial
#if MY_DEBUG
; test
        LFSR    FSR2,ME_TimeString
        MOVLW   '0'
        MOVWF   POSTINC2
        MOVLW   '4'
        MOVWF   POSTINC2
        MOVLW   '/'
        MOVWF   POSTINC2
        MOVLW   '0'
        MOVWF   POSTINC2
        MOVLW   '5'
        MOVWF   POSTINC2
        MOVLW   '/'
        MOVWF   POSTINC2
        MOVLW   '0'
        MOVWF   POSTINC2
        MOVLW   '1'
        MOVWF   POSTINC2
        MOVLW   ','
        MOVWF   POSTINC2
        MOVLW   0x00
        MOVWF   POSTINC2
        CALL    ReadTimeStringValues
        BRA     $
;       CALL    ClearNotifyTable
;       CALL    SortNotifyTable

        MOVLW   D'11'
        MOVWF   hh_Value
        MOVLW   D'22'
        MOVWF   mm_Value
aaaa:
        CALL    Add_hh_mm_toNotifyTable
        BRA     aaaa
;aaa:
;               CALL    BattTempADC_Math
;       BRA     aaa
#endif
;--------------------------------------------------------------------
                        CALL    VerifyEE_Config

                        CALL    VariablesInit

                        CALL    ReadNotifyTableFromIntEEPROM

                        CALL    ProcessME_Init
                        CALL    ProcessME_LED_Init
                        CALL    ProcessUser_Init
                        CALL    ProcessUserLED_Init
                        CALL    ProcessBatteryInit
                        CALL    ProcessBATTERY_LED_Init
                        CALL    ME_SourcePowerMonitorInit
                        CALL    ME_BatteryPowerMonitorInit
                        CALL    DetectTerminalActivityInit

                        BCF     AlarmFlags,_DoNotDisableInterrupts

                        CALL    EnableInterrupts

;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
                        CLRWDT
                        CALL    ProcessME

; sends current char to terminal from TTX_Buffer
                        CALL    TTX_SendProcess

                        CLRWDT
                        CALL    ProcessME
                        CALL    ProcessME_LED

                        CLRWDT
                        CALL    ProcessUser
                        CALL    ProcessUserLED

                        CLRWDT
; Check DS1820 status, do not read ADC result if DS1820 is active
                        CALL    DS1820_StatusCheck              ; Z=1 if not active
                        BTFSC   STATUS,Z
                        CALL    ProcessBattery

                        CALL    ProcessBatteryLED

                        CALL    DetectTerminalActivity
                        BTFSC   STATUS,Z
                        GOTO    TerminalMenu
                        BRA     MainLoop

#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
#if 0
;--------------------------------------------------------------------
; if BSR!=0x00 then error
CheckBSR:
                MOVFF   BSR,WREG
; check for zero
                MOVF    WREG,w
                BTFSC   STATUS,Z
                RETURN
                MOVLW   _BSR_IsNotZero
                GOTO    CriticalErrorReboot
#endif
;--------------------------------------------------------------------
VariablesInit:
                        MOVLW   0xFF
                        MOVWF   ME_ProcessStatePrev
                        MOVWF   BatteryMainProcessStatePrev
;                       MOVFF   WREG,ErrorCodePrev
;                       MOVFF   WREG,ErrorCodePrev0
                        CLRF    NumberOfAttemptsToCall
                        RETURN
;--------------------------------------------------------------------
#INCLUDE                "eeprom.asm"
;--------------------------------------------------------------------
; also adds result text to display on terminal (if needed)
; in: DSSIGN, DSMAG
; in: FSR1-string address
; out: [FSR1] - zero-terminated string
;  or 'NA' if error
ConvertTemperatureToText:
; keep FSR1
                        MOVFF   FSR1H,EnvKeepFSR1H
                        MOVFF   FSR1L,EnvKeepFSR1L
; verify tempareture data range
                        MOVLW   0xFF
                        SUBWF   DSSIGN,w
                        BNZ     ConvertTemperatureToTextVP
; '-' sign
; verify [0x92..0xFF]
                        MOVLW   0x92
                        SUBWF   DSMAG,w
                        BNC     ConvertTemperatureToTextError
; valid '-' range
                        MOVLW   '-'
                        MOVWF   POSTINC1
; get result from table
                        MOVLW   HIGH    DS1820_TableMinus
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DS1820_TableMinus
                        MOVWF   TBLPTRL
                        BRA     ConvertTemperatureNxt
ConvertTemperatureToTextVP:
; verify valid '+' range [0x00..0xFA]
                        MOVLW   0xFA+1
                        SUBWF   DSMAG,w
                        BC      ConvertTemperatureToTextError
; valid '+' range
                        MOVLW   '+'
                        MOVWF   POSTINC1
; get result from table
                        MOVLW   HIGH    DS1820_TablePlus
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DS1820_TablePlus
                        MOVWF   TBLPTRL
ConvertTemperatureNxt:
; *2 (element size)
                        MOVF    DSMAG,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f

                        MOVF    DSMAG,w
                        ADDWF   TBLPTRL,f
                        MOVLW   0x00
                        ADDWFC  TBLPTRH,f

; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVFF   WREG,EnvTemperatureD

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVFF   WREG,EnvTemperatureI
; we have valid result

; show temperature (exclude leading zeroes)
                BCF     Flag,_Success
                        MOVFF   EnvTemperatureI,WREG
                        SWAPF   WREG,w
                        ANDLW   0x0F
                BTFSS   STATUS,Z
                BSF     Flag,_Success
                        BTFSS   Flag,_Success
                        BRA     ConvertTemperatureToTextVP1     ;"0"
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1
ConvertTemperatureToTextVP1:
                        MOVFF   EnvTemperatureI,WREG
                        ANDLW   0x0F
                BTFSS   STATUS,Z
                BRA     ConvertTemperatureToTextVP1a
; "00"
                BTFSS   Flag,_Success
                        GOTO    ConvertTemperatureToTextVP2
ConvertTemperatureToTextVP1a:
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1
ConvertTemperatureToTextVP2:
                        MOVFF   EnvTemperatureD,WREG
                        SWAPF   WREG,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1
                        MOVLW   '.'
                        MOVWF   POSTINC1
                        MOVFF   EnvTemperatureD,WREG
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1
                        BRA     ConvertTemperatureToTextTZ
ConvertTemperatureToTextError:
                        MOVLW   'N'
                        MOVWF   POSTINC1
                        MOVLW   'A'
                        MOVWF   POSTINC1
ConvertTemperatureToTextTZ:
                        MOVLW   0x00
                        MOVWF   POSTINC1
                        BRA     ConvertTemperatureToTextRet
ConvertTemperatureToTextRet:
; restore FSR
                        MOVFF   EnvKeepFSR1L,FSR1L
                        MOVFF   EnvKeepFSR1H,FSR1H
                BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                BRA     ConvertTemperatureToTextSk
                CALL    QT_DisplayMessage
                CALL    QT_DisplayCRLF
ConvertTemperatureToTextSk:
; restore FSR again
                        MOVFF   EnvKeepFSR1L,FSR1L
                        MOVFF   EnvKeepFSR1H,FSR1H
                        RETURN

#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
DS1820_ProcessHandler:
                                MOVLW   _NumberOfDS1820_ProcStates
                                SUBWF   DS1820_ProcessState,w                   ; W:=State-nn
                                BC      DS1820_BranchError              ; C=0 if (-)
                                MOVF    DS1820_ProcessState,w
#if _NEXT_CMD_REL==2
                                ADDWF   DS1820_ProcessState,w
#else
                ERROR
#endif
                                MOVWF   InterruptDS1820_Temp

                                MOVLW   LOW DS1820_Branch_Table ;
                                ADDWF   InterruptDS1820_Temp,f          ;
                                MOVLW   HIGH DS1820_Branch_Table
                                BTFSC   STATUS,C
                                ADDLW   1
                                MOVWF   PCLATH
                                MOVF    InterruptDS1820_Temp,w          
                                MOVWF   PCL                     ; load computed offset in PCL
; aling to the nn00 address
;                       ORG     (($>>8)+1)*D'256'
DS1820_Branch_Table:
_DS1820_Init                    EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_Init
_DS1820_StartReset              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartReset
_DS1820_StopReset               EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StopReset
_DS1820_ReadPresense01          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_ReadPresense01
_DS1820_ReadPresense02          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_ReadPresense02
_DS1820_StartCmd01              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmd01
_DS1820_StartCmd02              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmd02
_DS1820_Wait                    EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_Wait
_DS1820_StartCmdRead00          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmdRead00
_DS1820_StartCmdRead01          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmdRead01
_DS1820_StartCmdRead02          EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmdRead02
_DS1820_StartReset02            EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartReset02
_DS1820_StopReset02             EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StopReset02
_DS1820_StartCmd03              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmd03
_DS1820_StartCmd04              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_StartCmd04
_DS1820_FinishedOk              EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_FinishedOk
_DS1820_FinishedError           EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_FinishedError
_DS1820_Completed               EQU     ($-DS1820_Branch_Table)/_NEXT_CMD_REL
                                BRA     DS1820_Completed
DS1820_BranchTable_End          EQU     $
_NumberOfDS1820_ProcStates      EQU     (DS1820_BranchTable_End-DS1820_Branch_Table)/_NEXT_CMD_REL
DS1820_BranchError:             
                                RETURN
#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
DS1820_Init:
                                BCF     Flag,_DS1820_TemperatureValid

                                BSF     AlarmFlags,_BusyOnDS1820        ;
; Set high priority to TMR0 interrupt
;                               BSF     INTCON2,TMR0IP
; Set low priority to TMR0 interrupt
                                BCF     INTCON2,TMR0IP
; Enable Timer0 interrupt
                                BCF     INTCON,TMR0IF
                                BSF     INTCON,TMR0IE

                                RCALL   DS1820_StartReset
                                RETURN
;--------------------------------------------------------------------
; check DS1820 conversion status:
; out: zero flag is set if conversion is finished (with success or failure)
; out: zero flag is clear if conversion is in progress
DS1820_StatusCheck:
                                BCF     STATUS,Z
                                BTFSS   AlarmFlags,_BusyOnDS1820
                                BSF     STATUS,Z
                                RETURN

;--------------------------------------------------------------------
DS1820_StartReset:
                                CLRF    DSMAG
                                CLRF    DSSIGN
; set MASTER LOW
                                BCF     DSTRIS,_DS1820
                                BCF     DSPORT_OUT,_DS1820
; change state
                                MOVLW   _DS1820_StopReset
                                MOVWF   DS1820_ProcessState
                                RCALL   PreloadTMR0_500us
                                RETURN
;--------------------------------------------------------------------
DS1820_StopReset:
; set MASTER HIZ
                                BSF     DSTRIS,_DS1820
; change state
                                MOVLW   _DS1820_ReadPresense01
                                MOVWF   DS1820_ProcessState
                                BRA     PreloadTMR0_60us
;                               RETURN
;--------------------------------------------------------------------
DS1820_ReadPresense01:
; read data (should be LOW)
                                BTFSC   DSPORT_IN,_DS1820
                                BRA     DS1820_ReadPresense01_Err
; change state
                                MOVLW   _DS1820_ReadPresense02
                                MOVWF   DS1820_ProcessState
;                               RCALL   PreloadTMR0_500us
                                RCALL   PreloadTMR0_720us
                                BRA     DS1820_ReadPresense01_Ret
; no presense pulse detected
DS1820_ReadPresense01_Err:
;               CALL    BatteryLEDoff
#if 0
                                RCALL   PreloadTMR0_NextTry
; start over
                                MOVLW   _DS1820_StartReset
                                MOVWF   DS1820_ProcessState
#else
; set MASTER HIZ
                                BSF     DSTRIS,_DS1820
; change state
                                MOVLW   _DS1820_FinishedError
                                MOVWF   DS1820_ProcessState
#endif
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_ReadPresense01_Ret
DS1820_ReadPresense01_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_ReadPresense02:
; read data (should be HIGH)
                                BTFSS   DSPORT_IN,_DS1820
                                BRA     DS1820_ReadPresense02_Err
;
; change state
;               CALL    BatteryLEDon
                                MOVLW   _DS1820_StartCmd01
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0xCC                    ; Skip PROM command
                                MOVFF   WREG,DS1820_Command
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_ReadPresense02_Ret
; no presense pulse detected
DS1820_ReadPresense02_Err:
#if 0
;               CALL    BatteryLEDoff
                                RCALL   PreloadTMR0_NextTry
; start over
                                MOVLW   _DS1820_StartReset
                                MOVWF   DS1820_ProcessState
#else
; set MASTER HIZ
                                BSF     DSTRIS,_DS1820
; change state
                                MOVLW   _DS1820_FinishedError
                                MOVWF   DS1820_ProcessState
#endif
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_ReadPresense02_Ret
DS1820_ReadPresense02_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmd01:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                                RCALL   DS_SendCurrentBit
                                BZ      DS1820_StartCmd01_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd01_Ret
DS1820_StartCmd01_Fin:
; change state
                                MOVLW   _DS1820_StartCmd02
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x44                    ; START CONVERT command
                                MOVFF   WREG,DS1820_Command
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd01_Ret
DS1820_StartCmd01_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmd02:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                                RCALL   DS_SendCurrentBit
                                BZ      DS1820_StartCmd02_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd02_Ret
DS1820_StartCmd02_Fin:
; change state
                                MOVLW   _DS1820_Wait
                                MOVWF   DS1820_ProcessState
; init parameters
                                RCALL   PreloadTMR0_1s
                                BRA     DS1820_StartCmd02_Ret
DS1820_StartCmd02_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_Wait:
; change state
                                MOVLW   _DS1820_StartCmdRead00
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x00
                                MOVFF   WREG,DS1820_ReadData
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter

                                RCALL   PreloadTMR0_1000us
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmdRead00:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                                RCALL   DS_ReadCurrentBit
                                BZ      DS1820_StartCmdRead00_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_Fin:
; got STATUS result
                                MOVFF   DS1820_ReadData,WREG
                                SUBLW   0xFF
                                BNZ     DS1820_StartCmdRead00_NotReady
; DS1820 is READY
; change state
                                MOVLW   _DS1820_StartReset02
                                MOVWF   DS1820_ProcessState

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_NotReady:
; set MASTER HIZ
                                BSF     DSTRIS,_DS1820
; change state
                                MOVLW   _DS1820_FinishedError
                                MOVWF   DS1820_ProcessState

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartReset02:
; set MASTER LOW
                                BCF     DSTRIS,_DS1820
                                BCF     DSPORT_OUT,_DS1820
; change state
                                MOVLW   _DS1820_StopReset02
                                MOVWF   DS1820_ProcessState
                                RCALL   PreloadTMR0_500us
                                RETURN
;--------------------------------------------------------------------
DS1820_StopReset02:
; set MASTER HIZ
                                BSF     DSTRIS,_DS1820
; change state
                                MOVLW   _DS1820_StartCmd03
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0xCC                    ; Skip PROM command
                                MOVFF   WREG,DS1820_Command
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter
;                               RCALL   PreloadTMR0_500us
                                RCALL   PreloadTMR0_720us
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmd03:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                                RCALL   DS_SendCurrentBit
                                BZ      DS1820_StartCmd03_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd03_Ret
DS1820_StartCmd03_Fin:
; change state
                                MOVLW   _DS1820_StartCmd04
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0xBE                    ; READ SCRATCHPAD command
                                MOVFF   WREG,DS1820_Command
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd03_Ret
DS1820_StartCmd03_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmd04:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                                RCALL   DS_SendCurrentBit
                                BZ      DS1820_StartCmd04_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd04_Ret
DS1820_StartCmd04_Fin:
; change state
                                MOVLW   _DS1820_StartCmdRead01
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x00
                                MOVFF   WREG,DS1820_ReadData
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd04_Ret
DS1820_StartCmd04_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_StartCmdRead01:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                CALL    DS_ReadCurrentBit
                                BZ      DS1820_StartCmdRead01_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd01_Ret
DS1820_StartCmdRead01_Fin:
; got MAGNITUDE result
                                MOVFF   DS1820_ReadData,WREG
                                MOVWF   DSMAG
; change state
                                MOVLW   _DS1820_StartCmdRead02
                                MOVWF   DS1820_ProcessState
; init parameters
                                MOVLW   0x00
                                MOVFF   WREG,DS1820_ReadData
                                MOVLW   0x08
                                MOVFF   WREG,DS1820_BitCounter

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmdRead01_Ret
DS1820_StartCmdRead01_Ret:
                                RETURN
;--------------------------------------------------------------------
DS1820_StartCmdRead02:
; set data LOW
                                BCF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
                                RCALL   DS_ReadCurrentBit
                                BZ      DS1820_StartCmdRead02_Fin
; continue to process next bits
                                MOVFF   WREG,DS1820_BitCounter
;
                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmd02_Ret
DS1820_StartCmdRead02_Fin:
; got DSSIGN result
                                MOVFF   DS1820_ReadData,WREG
                                MOVWF   DSSIGN
; set MASTER HIZ
                                BSF     DSTRIS,_DS1820
; change state
                                MOVLW   _DS1820_FinishedOk
                                MOVWF   DS1820_ProcessState

                                RCALL   PreloadTMR0_1000us
                                BRA     DS1820_StartCmdRead02_Ret
DS1820_StartCmdRead02_Ret:
                                RETURN

;--------------------------------------------------------------------
DS1820_FinishedOk:
                                BSF     Flag,_DS1820_TemperatureValid
; change state
                                MOVLW   _DS1820_Completed
                                MOVWF   DS1820_ProcessState

                                RCALL   PreloadTMR0_1000us
                                RETURN
;--------------------------------------------------------------------
DS1820_FinishedError:
                                BCF     Flag,_DS1820_TemperatureValid
; change state
                                MOVLW   _DS1820_Completed
                                MOVWF   DS1820_ProcessState

                                RCALL   PreloadTMR0_1000us
                                RETURN
;--------------------------------------------------------------------
DS1820_Completed:
; set MASTER HIGH
                                BSF     DSPORT_OUT,_DS1820
                                BCF     DSTRIS,_DS1820
; stop timer0
                                BCF     T0CON,TMR0ON
; Disable Timer0 interrupt
                                BCF     INTCON,TMR0IE
; set free flag
                                BCF     AlarmFlags,_BusyOnDS1820
; do nothing
                                RETURN
;--------------------------------------------------------------------
DS1820_Stop:
                                CLRF    TMR0L
; stop timer 0
                                BCF     T0CON,TMR0ON
; clear timer
                                CLRF    TMR0L
                                CLRF    TMR0H
; reset timer interrupt flag
                                BCF     INTCON,TMR0IF
; Disable Timer0 interrupt
                                BCF     INTCON,TMR0IE
; set free flag
                                BCF     AlarmFlags,_BusyOnDS1820
                                RETURN
;--------------------------------------------------------------------
PreloadTMR0_NextTry:
; set TIMER0 to 16-bit mode (int. clock)
                        MOVLW   (1<<PSA)
                        MOVWF   T0CON
; Preload Timer0 to 5000us  @ 7.3728MHz 
_TMR0_5000us            EQU     (D'65536'-D'5000'*D'1000'/D'543')
                        MOVLW   HIGH    _TMR0_5000us
                        MOVWF   TMR0H
                        MOVLW   LOW     _TMR0_5000us
                        MOVWF   TMR0L
; start timer 0
                        BSF     T0CON,TMR0ON
                        RETURN

;--------------------------------------------------------------------
PreloadTMR0_60us:
; set TIMER0 to 16-bit mode (int. clock)
                MOVLW   (1<<PSA)
                MOVWF   T0CON
; Preload Timer0 to 60us @ 7.3728MHz
_TMR0_60us      EQU     (D'65536'-D'60'*D'1000'/D'543')
                MOVLW   HIGH    _TMR0_60us
                MOVWF   TMR0H
                MOVLW   LOW     _TMR0_60us
                MOVWF   TMR0L
; start timer0
                BSF     T0CON,TMR0ON
                RETURN

;--------------------------------------------------------------------
PreloadTMR0_500us:
; set TIMER0 to 16-bit mode (int. clock)
                MOVLW   (1<<PSA)
                MOVWF   T0CON
; Preload Timer0 to 500us @ 7.3728MHz
_TMR0_500us     EQU     (D'65536'-D'500'*D'1000'/D'543')
                MOVLW   HIGH    _TMR0_500us
                MOVWF   TMR0H
                MOVLW   LOW     _TMR0_500us
                MOVWF   TMR0L
; Start timer0
                BSF     T0CON,TMR0ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR0_720us:
; set TIMER0 to 16-bit mode (int. clock)
                MOVLW   (1<<PSA)
                MOVWF   T0CON
; Preload Timer0 to 720us @ 7.3728MHz
_TMR0_720us     EQU     (D'65536'-D'720'*D'1000'/D'543')
                MOVLW   HIGH    _TMR0_720us
                MOVWF   TMR0H
                MOVLW   LOW     _TMR0_720us
                MOVWF   TMR0L
; start timer 0
                BSF     T0CON,TMR0ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR0_1000us:
; set TIMER0 to 16-bit mode (int. clock)
                MOVLW   (1<<PSA)
                MOVWF   T0CON
; Preload Timer0 to 100us @ 7.3728MHz
_TMR0_1000us    EQU     (D'65536'-D'1000'*D'1000'/D'543')
                MOVLW   HIGH    _TMR0_1000us
                MOVWF   TMR0H
                MOVLW   LOW     _TMR0_1000us
                MOVWF   TMR0L
; start timer 0
                BSF     T0CON,TMR0ON
                RETURN
;--------------------------------------------------------------------
PreloadTMR0_1s:
; set TIMER0 to 16-bit mode (int. clock)
                MOVLW   (1<<T0PS2)|(1<<T0PS1)|(1<<T0PS0)        ; (1<<PSA)
                MOVWF   T0CON
; Preload Timer0 to 1s @ 7.3728MHz
_TMR0_1sX256    EQU     (D'65536'-D'7200'*D'1000'/D'543')
                MOVLW   HIGH    _TMR0_1sX256
                MOVWF   TMR0H
                MOVLW   LOW     _TMR0_1sX256
                MOVWF   TMR0L
; start timer 0
                BSF     T0CON,TMR0ON
                RETURN
#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
; in/out: DS1820_Command
; mod: DS1820_DelayValue
DS_SendCurrentBit:
; delay 1us min
                                BRA     $+_NEXT_CMD_REL
                                BRA     $+_NEXT_CMD_REL
                                BRA     $+_NEXT_CMD_REL
                                BRA     $+_NEXT_CMD_REL
; check if data=1 then set HIGH
                                MOVFF   DS1820_Command,WREG
                                RRCF    WREG,f
                                MOVFF   WREG,DS1820_Command
                                BTFSC   STATUS,C
                                BSF     DSPORT_OUT,_DS1820
; Delay 60us min (111 cmd @ 7.3728MHz)
                                MOVLW   D'22'
                                MOVWF   DS1820_DelayValue
                                RCALL   DS1820_DalayRoutine     ;
; set data HIGHZ
                                BSF     DSTRIS,_DS1820
; check if all bits processed
                                MOVFF   DS1820_BitCounter,WREG
                                DECF    WREG,f
                                RETURN
;--------------------------------------------------------------------
; Delay n*5+4
; in: DS1820_DelayValue
DS1820_DalayRoutine:
                                CLRWDT
DS1820_DalayRoutine01:
                                NOP
                                NOP
                                DECFSZ  DS1820_DelayValue,f
                                BRA     DS1820_DalayRoutine01   ; *5
                                RETURN
;--------------------------------------------------------------------
; in/out: DS1820_ReadData
; mod: DS1820_BitCounter
; mod: DS1820_DelayValue
DS_ReadCurrentBit:
; delay 1us min
                                BRA     $+_NEXT_CMD_REL
                                BRA     $+_NEXT_CMD_REL
; set HighZ
                                BSF     DSTRIS,_DS1820
; delay 1us min
                                BRA     $+_NEXT_CMD_REL
                                BRA     $+_NEXT_CMD_REL
; Read data
                                BCF     STATUS,C
                                BTFSC   DSPORT_IN,_DS1820
                                BSF     STATUS,C

                                MOVFF   DS1820_ReadData,WREG
                                RRCF    WREG,f
                                MOVFF   WREG,DS1820_ReadData

; Delay 60us min (111 cmd @ 7.3728MHz)
                                MOVLW   D'22'
                                MOVWF   DS1820_DelayValue
                                RCALL   DS1820_DalayRoutine
; check if all bits processed
                                MOVFF   DS1820_BitCounter,WREG
                                DECF    WREG,f
                                RETURN
;--------------------------------------------------------------------
; checks validity of EEPROM configuration and set default config if needed
VerifyEE_Config:
; verify EEPROM checksum
                        MOVLW   HIGH    _EEe_ChecksumH
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ChecksumH
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        SUBLW   HIGH    _EEe_ChecksumValue
                        BTFSS   STATUS,Z
                        GOTO    VerifyEE_ConfigChecksumError
                        MOVLW   LOW _EEe_ChecksumL
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        SUBLW   LOW     _EEe_ChecksumValue
                        BTFSS   STATUS,Z
                        GOTO    VerifyEE_ConfigChecksumError
VerifyEE_ConfigRead:
; checksum verified ok
; Read EEPROM parameters
; read "TraceME_Commands"
                        MOVLW   HIGH    _EEe_TraceME_CommandsFlag
                        MOVWF   EE_AddressH
                        MOVLW   LOW _EEe_TraceME_CommandsFlag
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     TraceToTerminalFlag,_TraceME_CommandsFlag
                        BTFSS   STATUS,Z
                        BSF     TraceToTerminalFlag,_TraceME_CommandsFlag
; read "TraceDebugMessages"
                        MOVLW   HIGH    _EEe_TraceDebugMessagesFlag
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceDebugMessagesFlag
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BTFSS   STATUS,Z
                        BSF     TraceToTerminalFlag,_TraceDebugMessagesFlag
; read "TraceME_Responses"
                        MOVLW   HIGH    _EEe_TraceME_Responses
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceME_Responses
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     TraceToTerminalFlag,_TraceME_ResponsesFlag
                        BTFSS   STATUS,Z
                        BSF     TraceToTerminalFlag,_TraceME_ResponsesFlag
; read "TraceME_ProcessChange"
                        MOVLW   HIGH    _EEe_TraceME_ProcessChange
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceME_ProcessChange
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     TraceToTerminalFlag,_TraceME_ProcessChangeFlag
                        BTFSS   STATUS,Z
                        BSF     TraceToTerminalFlag,_TraceME_ProcessChangeFlag
; read "TraceBatteryProcessChange"
                        MOVLW   HIGH    _EEe_TraceBatteryProcessChange
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceBatteryProcessChange
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     TraceToTerminalFlag,_TraceBatteryProcessChangeFlag
                        BTFSS   STATUS,Z
                        BSF     TraceToTerminalFlag,_TraceBatteryProcessChangeFlag
; read "TraceBatteryParameters"
                        MOVLW   HIGH    _EEe_TraceBatteryParameters
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceBatteryParameters
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     TraceToTerminalFlag,_TraceBatteryParametersFlag
                        BTFSS   STATUS,Z
                        BSF     TraceToTerminalFlag,_TraceBatteryParametersFlag
; read "NotifyonLowBattery"
                        MOVLW   HIGH    _EEe_NotifyOnLowBattery
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnLowBattery
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read

                        MOVLB   (BatteryPowerMonitorFlag>>8)
                        BCF     BatteryPowerMonitorFlag,_NotifyOnLowBattery,BANKED
                        BTFSS   STATUS,Z
                        BSF     BatteryPowerMonitorFlag,_NotifyOnLowBattery,BANKED
                        MOVLB   0x00
; read "BatteryLevelLow"
                        MOVLW   HIGH    _EEe_BatteryLevelLow
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_BatteryLevelLow
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,BatteryLevelLow
; read "BatteryLevelMinOk"
                        MOVLW   HIGH    _EEe_BatteryLevelMinOk
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_BatteryLevelMinOk
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,BatteryLevelMinOk
; read "NotifyOnPowerLoss"
                        MOVLW   HIGH    _EEe_NotifyOnPowerLoss
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnPowerLoss
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read

                        MOVLB   (PowerMonitorFlag>>8)
                        BCF     PowerMonitorFlag,_NotifyOnPowerLoss,BANKED
                        BTFSS   STATUS,Z
                        BSF     PowerMonitorFlag,_NotifyOnPowerLoss,BANKED
                        MOVLB   0x00
; read "NotifyOnPowerRestore"
                        MOVLW   HIGH    _EEe_NotifyOnPowerRestore
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnPowerRestore
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read

                        MOVLB   (PowerMonitorFlag>>8)
                        BCF     PowerMonitorFlag,_NotifyOnPowerRestore,BANKED
                        BTFSS   STATUS,Z
                        BSF     PowerMonitorFlag,_NotifyOnPowerRestore,BANKED
                        MOVLB   0x00
; read "PowerLossCountdown"
                        MOVLW   HIGH    _EEe_PowerLossCountdown
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_PowerLossCountdown
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,PowerLossCountdown
; read "PowerRestoreCountdown"
                        MOVLW   HIGH    _EEe_PowerRestoreCountdown
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_PowerRestoreCountdown
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,PowerRestoreCountdown
; read "NotifyOnLowME_Battery"
                        MOVLW   HIGH    _EEe_NotifyOnLowME_Battery
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnLowME_Battery
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read

                        MOVLB   (ME_BatteryMonitorFlag>>8)
                        BCF     ME_BatteryMonitorFlag,_NotifyOnLowME_Battery,BANKED
                        BTFSS   STATUS,Z
                        BSF     ME_BatteryMonitorFlag,_NotifyOnLowME_Battery,BANKED
                        MOVLB   0x00
; read "ME_BatteryLevelLow"
                        MOVLW   HIGH    _EEe_ME_BatteryLevelLow
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ME_BatteryLevelLow
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,ME_BatteryLevelLow
; read "ME_BatteryLevelMinOk"
                        MOVLW   HIGH    _EEe_ME_BatteryLevelMinOk
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ME_BatteryLevelMinOk
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,ME_BatteryLevelMinOk
; read "NotifyOnHighTemperature"
                        MOVLW   HIGH    _EEe_NotifyOnHighTemperature
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnHighTemperature
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read

                        MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BCF     EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperature,BANKED
                        BTFSS   STATUS,Z
                        BSF     EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperature,BANKED
                        MOVLB   0x00
; read "NotifyOnLowTemperature"
                        MOVLW   HIGH    _EEe_NotifyOnLowTemperature
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnLowTemperature
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read

                        MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BCF     EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperature,BANKED
                        BTFSS   STATUS,Z
                        BSF     EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperature,BANKED
                        MOVLB   0x00
; read "TemperatureThresholdHigh"
                        MOVLW   HIGH    _EEe_TemperatureThresholdHigh
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TemperatureThresholdHigh
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,TemperatureThresholdHigh
; read "TemperatureThresholdLow"
                        MOVLW   HIGH    _EEe_TemperatureThresholdLow
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TemperatureThresholdLow
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,TemperatureThresholdLow
; read "TemperatureDelta"
                        MOVLW   HIGH    _EEe_TemperatureDelta
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TemperatureDelta
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,TemperatureDelta
; read "UseOut0"
                        MOVLW   HIGH    _EEe_UseOut0
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_UseOut0
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BTFSC   STATUS,Z
                        BSF     TRIS_SENSOR2
                        BTFSS   STATUS,Z
                        BCF     TRIS_SENSOR2
; read "UseSensor0"
                        MOVLW   HIGH    _EEe_UseSensor0
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_UseSensor0
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags>>8)
                        BCF     AlarmSensorFlags,_Sensor0_Enabled,BANKED
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags,_Sensor0_Enabled,BANKED
                MOVLB   0x00
; read "UseSensor1"
                        MOVLW   HIGH    _EEe_UseSensor1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_UseSensor1
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags>>8)
                        BCF     AlarmSensorFlags,_Sensor1_Enabled,BANKED
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags,_Sensor1_Enabled,BANKED
                MOVLB   0x00
; read "UseSensor2"
                        MOVLW   HIGH    _EEe_UseSensor2
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_UseSensor2
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags>>8)
                        BCF     AlarmSensorFlags,_Sensor2_Enabled,BANKED
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags,_Sensor2_Enabled,BANKED
                MOVLB   0x00
; check if UseSensor2=1, then should be (UseOut0=0, which is TRIS_SENSOR2=1) as prerequisite
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor2_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      V_EE_R01        ; UseSensor2=0, nothing to check
; check prerequisite
                        BTFSC   TRIS_SENSOR2
                        BRA     V_EE_R01        ; prerequisite is ok
; going to use Sensor2, however port configured for output, which is obviously wrong
; display warning message
                        MOVLW   HIGH    Sensor2_ConfigErrorMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     Sensor2_ConfigErrorMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
V_EE_R01:
; read "DoNotSendSMS"
                        MOVLW   HIGH    _EEe_DoNotSendSMS
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DoNotSendSMS
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BCF     ME_Flags,_DoNotSendSMS
                        BTFSS   STATUS,Z
                        BSF     ME_Flags,_DoNotSendSMS
; read "Sensor0_ActiveLevel"
                        MOVLW   HIGH    _EEe_Sensor0_ActiveLevel
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor0_ActiveLevel
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags1>>8)
                        BCF     AlarmSensorFlags1,_Sensor0_ActiveLevel
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags1,_Sensor0_ActiveLevel
                MOVLB   0x00
; read "Sensor1_ActiveLevel"
                        MOVLW   HIGH    _EEe_Sensor1_ActiveLevel
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor1_ActiveLevel
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags1>>8)
                        BCF     AlarmSensorFlags1,_Sensor1_ActiveLevel
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags1,_Sensor1_ActiveLevel
                MOVLB   0x00
; read "Sensor2_ActiveLevel"
                        MOVLW   HIGH    _EEe_Sensor2_ActiveLevel
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor2_ActiveLevel
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags1>>8)
                        BCF     AlarmSensorFlags1,_Sensor2_ActiveLevel
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags1,_Sensor2_ActiveLevel
                MOVLB   0x00
; read "Sensor0_AlarmDelay"
                        MOVLW   HIGH    _EEe_Sensor0_AlarmDelay
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor0_AlarmDelay
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,Sensor0_AlarmDelay
; read "ActivationDelay"
                        MOVLW   HIGH    _EEe_ActivationDelay
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivationDelay
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        MOVFF   WREG,ActivationDelay
; read "AllowButtonDisarm"
                        MOVLW   HIGH    _EEe_AllowButtonDisarm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_AllowButtonDisarm
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                MOVLB   (AlarmSensorFlags>>8)
                        BCF     AlarmSensorFlags,_AllowButtonDisarm,BANKED
                        BTFSS   STATUS,Z
                        BSF     AlarmSensorFlags,_AllowButtonDisarm,BANKED
                MOVLB   0x00
; all parameters are read
                        BRA     VerifyEE_ConfigRet
ExtEE_WriteError:
                        MOVLW   _ExtEE_ChecksumError
                        GOTO    CriticalErrorReboot     ; if miscompare

VerifyEE_ConfigChecksumError:
; display message on terminal
                        MOVLW   HIGH    EE_ChecksumErrorMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     EE_ChecksumErrorMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
; initializing checksum
                        MOVLW   HIGH _EEe_ChecksumH
                        MOVWF   EE_AddressH
                        MOVLW   LOW _EEe_ChecksumH
                        MOVWF   EE_AddressL
                        MOVLW   HIGH    _EEe_ChecksumValue
                        CALL    ExtEE_Write
                        BNZ     ExtEE_WriteError

                        MOVLW   HIGH    _EEe_ChecksumL
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ChecksumL
                        MOVWF   EE_AddressL
                        MOVLW   LOW     _EEe_ChecksumValue
                        CALL    ExtEE_Write
                        BNZ     ExtEE_WriteError
; set default parameters
; set empty device ID
                        MOVLW   HIGH    _EEe_DeviceID
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeviceID
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set empty Service center number
                        MOVLW   HIGH    _EEe_ServiceCenterNumber
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ServiceCenterNumber
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set empty Report Number
                        MOVLW   HIGH    _EEi_ReportNumber1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber1
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    IntEE_Write
; set "ActivateOutput0" to "ON0"
                        MOVLW   HIGH    _EEe_ActivateOutput0
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivateOutput0
                        MOVWF   EE_AddressL
                        MOVLW   'O'
                        CALL    ExtEE_WriteInc
                        MOVLW   'N'
                        CALL    ExtEE_WriteInc
                        MOVLW   '0'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "ActivateOutput1" to "ON1"
                        MOVLW   HIGH    _EEe_ActivateOutput1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivateOutput1
                        MOVWF   EE_AddressL
                        MOVLW   'O'
                        CALL    ExtEE_WriteInc
                        MOVLW   'N'
                        CALL    ExtEE_WriteInc
                        MOVLW   '1'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "ActivateOutput2" to "ON2"
                        MOVLW   HIGH    _EEe_ActivateOutput2
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivateOutput2
                        MOVWF   EE_AddressL
                        MOVLW   'O'
                        CALL    ExtEE_WriteInc
                        MOVLW   'N'
                        CALL    ExtEE_WriteInc
                        MOVLW   '2'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "DeactivateOutput0" to "OFF0"
                        MOVLW   HIGH    _EEe_DeactivateOutput0
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeactivateOutput0
                        MOVWF   EE_AddressL
                        MOVLW   'O'
                        CALL    ExtEE_WriteInc
                        MOVLW   'F'
                        CALL    ExtEE_WriteInc
                        MOVLW   'F'
                        CALL    ExtEE_WriteInc
                        MOVLW   '0'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "Deactivate output1" to "OFF1"
                        MOVLW   HIGH    _EEe_DeactivateOutput1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeactivateOutput1
                        MOVWF   EE_AddressL
                        MOVLW   'O'
                        CALL    ExtEE_WriteInc
                        MOVLW   'F'
                        CALL    ExtEE_WriteInc
                        MOVLW   'F'
                        CALL    ExtEE_WriteInc
                        MOVLW   '1'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "DeactivateOutput2" to "OFF2"
                        MOVLW   HIGH    _EEe_DeactivateOutput2
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeactivateOutput2
                        MOVWF   EE_AddressL
                        MOVLW   'O'
                        CALL    ExtEE_WriteInc
                        MOVLW   'F'
                        CALL    ExtEE_WriteInc
                        MOVLW   'F'
                        CALL    ExtEE_WriteInc
                        MOVLW   '2'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "NotifyOnActivationByButton" to 0x00
                        MOVLW   HIGH    _EEe_NotifyOnActivationByButton
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnActivationByButton
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "NotifyOnActivationBySMS" to 0x00
                        MOVLW   HIGH    _EEe_NotifyOnActivationBySMS
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnActivationBySMS
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "SMS_StringToArm" to "ARM"
                        MOVLW   HIGH    _EEe_SMS_StringToArm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToArm
                        MOVWF   EE_AddressL
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'R'
                        CALL    ExtEE_WriteInc
                        MOVLW   'M'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "SMS_StringToDisarm" to "DISARM"
                        MOVLW   HIGH    _EEe_SMS_StringToDisarm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToDisarm
                        MOVWF   EE_AddressL
                        MOVLW   'D'
                        CALL    ExtEE_WriteInc
                        MOVLW   'I'
                        CALL    ExtEE_WriteInc
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'R'
                        CALL    ExtEE_WriteInc
                        MOVLW   'M'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "SMS_StringToClear" to "CLEAR"
                        MOVLW   HIGH    _EEe_SMS_StringToClear
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToClear
                        MOVWF   EE_AddressL
                        MOVLW   'C'
                        CALL    ExtEE_WriteInc
                        MOVLW   'L'
                        CALL    ExtEE_WriteInc
                        MOVLW   'E'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'R'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "SMS_StringToGetStatus" to "STATUS"
                        MOVLW   HIGH    _EEe_SMS_StringToGetStatus
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToGetStatus
                        MOVWF   EE_AddressL
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   'T'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'T'
                        CALL    ExtEE_WriteInc
                        MOVLW   'U'
                        CALL    ExtEE_WriteInc
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "SMS_StringArmed" to "ARMED"
                        MOVLW   HIGH    _EEe_SMS_StringArmed
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringArmed
                        MOVWF   EE_AddressL
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'R'
                        CALL    ExtEE_WriteInc
                        MOVLW   'M'
                        CALL    ExtEE_WriteInc
                        MOVLW   'E'
                        CALL    ExtEE_WriteInc
                        MOVLW   'D'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "SMS_StringDisarmed" to "DISARMED"
                        MOVLW   HIGH    _EEe_SMS_StringDisarmed
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringDisarmed
                        MOVWF   EE_AddressL
                        MOVLW   'D'
                        CALL    ExtEE_WriteInc
                        MOVLW   'I'
                        CALL    ExtEE_WriteInc
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'R'
                        CALL    ExtEE_WriteInc
                        MOVLW   'M'
                        CALL    ExtEE_WriteInc
                        MOVLW   'E'
                        CALL    ExtEE_WriteInc
                        MOVLW   'D'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
#if 0
; set "SMS_StringAlarm" to "ALARM"
                        MOVLW   HIGH    _EEe_SMS_StringAlarm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringAlarm
                        MOVWF   EE_AddressL
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'L'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'R'
                        CALL    ExtEE_WriteInc
                        MOVLW   'M'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
#endif
; set "SMS_StringToDisable" to "DISABLE"
                        MOVLW   HIGH    _EEe_SMS_StringToDisable
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToDisable
                        MOVWF   EE_AddressL
                        MOVLW   'D'
                        CALL    ExtEE_WriteInc
                        MOVLW   'I'
                        CALL    ExtEE_WriteInc
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'B'
                        CALL    ExtEE_WriteInc
                        MOVLW   'L'
                        CALL    ExtEE_WriteInc
                        MOVLW   'E'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "SMS_StringToEnable" to "ENABLE"
                        MOVLW   HIGH    _EEe_SMS_StringToEnable
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToEnable
                        MOVWF   EE_AddressL
                        MOVLW   'E'
                        CALL    ExtEE_WriteInc
                        MOVLW   'N'
                        CALL    ExtEE_WriteInc
                        MOVLW   'A'
                        CALL    ExtEE_WriteInc
                        MOVLW   'B'
                        CALL    ExtEE_WriteInc
                        MOVLW   'L'
                        CALL    ExtEE_WriteInc
                        MOVLW   'E'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set "NumberOfCallsOnAlarm" to 0x00
                        MOVLW   HIGH    _EEe_NumberOfCallsOnAlarm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NumberOfCallsOnAlarm
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; additional parameters
; set "TraceME_Commands" to 0x00 (off)
                        MOVLW   HIGH    _EEe_TraceME_CommandsFlag
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceME_CommandsFlag
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "TraceDebugMessages" to 0x00 (off)
                        MOVLW   HIGH    _EEe_TraceDebugMessagesFlag
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceDebugMessagesFlag
                        MOVWF   EE_AddressL
                MOVLW   0x00
                        CALL    ExtEE_Write
; set "TraceME_Responses" to 0x00 (off)
                        MOVLW   HIGH    _EEe_TraceME_Responses
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceME_Responses
                        MOVWF   EE_AddressL
                MOVLW   0x00
                        CALL    ExtEE_Write
; set "TraceME_ProcessChange" to 0x00 (off)
                        MOVLW   HIGH    _EEe_TraceME_ProcessChange
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceME_ProcessChange
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "TraceBatteryProcessChange" to 0x00 (off)
                        MOVLW   HIGH    _EEe_TraceBatteryProcessChange
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceBatteryProcessChange
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "TraceBatteryParameters" to 0x00 (off)
                        MOVLW   HIGH    _EEe_TraceBatteryParameters
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TraceBatteryParameters
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "NotifyOnLowBattery" to 0x00 (off)
                        MOVLW   HIGH    _EEe_NotifyOnLowBattery
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnLowBattery
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "BatteryLevelLow" to D'30'
                        MOVLW   HIGH    _EEe_BatteryLevelLow
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_BatteryLevelLow
                        MOVWF   EE_AddressL
                        MOVLW   D'30'
                        CALL    ExtEE_Write
; set "BatteryLevelMinOk" to D'30'
                        MOVLW   HIGH    _EEe_BatteryLevelMinOk
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_BatteryLevelMinOk
                        MOVWF   EE_AddressL
                        MOVLW   D'50'
                        CALL    ExtEE_Write
; set "NotifyOnLowME_Battery" to 0x00 (off)
                        MOVLW   HIGH    _EEe_NotifyOnLowME_Battery
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnLowME_Battery
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "ME_BatteryLevelLow" to D'30'
                        MOVLW   HIGH    _EEe_ME_BatteryLevelLow
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ME_BatteryLevelLow
                        MOVWF   EE_AddressL
                        MOVLW   D'30'
                        CALL    ExtEE_Write
; set "ME_BatteryLevelMinOk" to D'60'
                        MOVLW   HIGH    _EEe_ME_BatteryLevelMinOk
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ME_BatteryLevelMinOk
                        MOVWF   EE_AddressL
                        MOVLW   D'60'
                        CALL    ExtEE_Write
; set "NotifyOnLowTemperature" to 0x00 (off)
                        MOVLW   HIGH    _EEe_NotifyOnLowTemperature
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnLowTemperature
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "NotifyOnHighTemperature" to 0x00 (off)
                        MOVLW   HIGH    _EEe_NotifyOnHighTemperature
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnHighTemperature
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "TemperatureThresholdHigh" to D'50'
                        MOVLW   HIGH    _EEe_TemperatureThresholdHigh
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TemperatureThresholdHigh
                        MOVWF   EE_AddressL
                        MOVLW   D'50'
                        CALL    ExtEE_Write
; set "TemperatureThresholdLow" to D'0'
                        MOVLW   HIGH    _EEe_TemperatureThresholdLow
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TemperatureThresholdLow
                        MOVWF   EE_AddressL
                        MOVLW   D'0'
                        CALL    ExtEE_Write
; set "TemperatureDelta" to D'2'
                        MOVLW   HIGH    _EEe_TemperatureDelta
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_TemperatureDelta
                        MOVWF   EE_AddressL
                        MOVLW   D'2'
                        CALL    ExtEE_Write
; set "NotifyOnPowerLoss" to 0x00 (off)
                        MOVLW   HIGH    _EEe_NotifyOnPowerLoss
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnPowerLoss
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "NotifyOnPowerRestore" to 0x00 (off)
                        MOVLW   HIGH    _EEe_NotifyOnPowerRestore
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_NotifyOnPowerRestore
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; set "PowerLossCountdown" to D'1'
                        MOVLW   HIGH    _EEe_PowerLossCountdown
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_PowerLossCountdown
                        MOVWF   EE_AddressL
                        MOVLW   D'1'
                        CALL    ExtEE_Write
; set "PowerRestoreCountdown" to D'1'
                        MOVLW   HIGH    _EEe_PowerRestoreCountdown
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_PowerRestoreCountdown
                        MOVWF   EE_AddressL
                        MOVLW   D'1'
                        CALL    ExtEE_Write
; set empty ReportNumberToCall
                        MOVLW   HIGH    _EEe_ReportNumberToCall
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ReportNumberToCall
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write

; set empty ListenNumber
                        MOVLW   HIGH    _EEe_ListenNumber
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ListenNumber
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write

; reset flag _DoNotSendSMS
                        MOVLW   HIGH    _EEe_DoNotSendSMS
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DoNotSendSMS
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
; Set Sensor0_ActiveLevel to 1
                        MOVLW   HIGH    _EEe_Sensor0_ActiveLevel
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor0_ActiveLevel
                        MOVWF   EE_AddressL
                        MOVLW   0xFF
                        CALL    ExtEE_Write
; Set Sensor1_ActiveLevel to 1
                        MOVLW   HIGH    _EEe_Sensor1_ActiveLevel
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor1_ActiveLevel
                        MOVWF   EE_AddressL
                        MOVLW   0xFF
                        CALL    ExtEE_Write
; Set Sensor2_ActiveLevel to 1
                        MOVLW   HIGH    _EEe_Sensor2_ActiveLevel
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor2_ActiveLevel
                        MOVWF   EE_AddressL
                        MOVLW   0xFF
                        CALL    ExtEE_Write
; set Sensor0_Message to "S0"
                        MOVLW   HIGH    _EEe_Sensor0_Message
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor0_Message
                        MOVWF   EE_AddressL
                        MOVLW   'S'
                        CALL    ExtEE_Write
                        CALL    IncEE_Address
                        MOVLW   '0'
                        CALL    ExtEE_Write
                        CALL    IncEE_Address
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set Sensor1_Message to "S1"
                        MOVLW   HIGH    _EEe_Sensor1_Message
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor1_Message
                        MOVWF   EE_AddressL
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   '1'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set Sensor2_Message to "S2"
                        MOVLW   HIGH    _EEe_Sensor2_Message
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor2_Message
                        MOVWF   EE_AddressL
                        MOVLW   'S'
                        CALL    ExtEE_WriteInc
                        MOVLW   '2'
                        CALL    ExtEE_WriteInc
                        MOVLW   0x00            ; zero-termination
                        CALL    ExtEE_Write
; set Sensor0_AlarmDelay to 0x01
                        MOVLW   HIGH    _EEe_Sensor0_AlarmDelay
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor0_AlarmDelay
                        MOVWF   EE_AddressL
                        MOVLW   0x01
                        CALL    ExtEE_Write
; set ActivationDelay to D'10'
                        MOVLW   HIGH    _EEe_ActivationDelay
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivationDelay
                        MOVWF   EE_AddressL
                        MOVLW   D'10'
                        CALL    ExtEE_Write
; set AllowButtonDisarm to on
                        MOVLW   HIGH    _EEe_AllowButtonDisarm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_AllowButtonDisarm
                        MOVWF   EE_AddressL
                        MOVLW   0xFF
                        CALL    ExtEE_Write

; read all necessary parameters from EEPROM
                        GOTO    VerifyEE_ConfigRead
VerifyEE_ConfigRet:
                        RETURN
;--------------------------------------------------------------------
; update flag according to current port state
DetectTerminalActivityInit:
                        BCF     TraceToTerminalFlag,_TRX_PortStatePrev
                        BTFSC   PORTC,_TRX
                        BSF     TraceToTerminalFlag,_TRX_PortStatePrev
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data on serial port detected
DetectTerminalActivity:
; get current port state
                        BCF     TraceToTerminalFlag,_TRX_PortState
                        BTFSC   PORTC,_TRX
                        BSF     TraceToTerminalFlag,_TRX_PortState
; compare with previous state
                        MOVLW   0x00
                        BTFSC   TraceToTerminalFlag,_TRX_PortState
                        XORLW   0xFF
                        BTFSC   TraceToTerminalFlag,_TRX_PortStatePrev
                        XORLW   0xFF
                        BTFSS   STATUS,Z
                        BRA     TerminalActivityDetected
                        BCF     STATUS,Z
                        RETLW   0xFF
TerminalActivityDetected:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; Fixed Timing:
; USER process
ProcessBattery:
                                MOVLW   _NumberOfBatteryProcessStates
                                SUBWF   BATTERY_ProcessState,w                  ; W:=State-nn
                                BC      BATTERY_BranchError             ; C=0 if (-)
                                MOVF    BATTERY_ProcessState,w
#if _NEXT_CMD_REL==2
                                ADDWF   BATTERY_ProcessState,w
#else
                ERROR
#endif
                                MOVWF   ProcessBatteryOffset

                                MOVLW   LOW BATTERY_Branch_Table        ;
                                ADDWF   ProcessBatteryOffset,f          ;
                                MOVLW   HIGH BATTERY_Branch_Table
                                BTFSC   STATUS,C
                                ADDLW   1
                                MOVWF   PCLATH
                                MOVF    ProcessBatteryOffset,w          
                                MOVWF   PCL                     ; load computed offset in PCL
BATTERY_Branch_Table:
_BATTERY_InitState              EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_InitState               ; 0
_BATTERY_DisconnectInput01      EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_DisconnectInput01
_BATTERY_DisconnectInput02      EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_DisconnectInput02
_BATTERY_ConnectAN0_In          EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_ConnectAN0_In
_BATTERY_StartAN0_In            EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_StartAN0_In
_BATTERY_GetAN0_In              EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_GetAN0_In
_BATTERY_ConnectAN0_Out         EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_ConnectAN0_Out
_BATTERY_StartAN0_Out           EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_StartAN0_Out
_BATTERY_GetAN0_Out             EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_GetAN0_Out
_BATTERY_ConnectAN1             EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_ConnectAN1
_BATTERY_StartAN1               EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_StartAN1
_BATTERY_GetAN1                 EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_GetAN1
_BATTERY_ConnectAN2             EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_ConnectAN2
_BATTERY_StartAN2               EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_StartAN2
_BATTERY_GetAN2                 EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_GetAN2
_BATTERY_ConnectAN4             EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_ConnectAN4
_BATTERY_StartAN4               EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_StartAN4
_BATTERY_GetAN4                 EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_GetAN4
_BATTERY_CollectData            EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_CollectData
_BATTERY_CalcBatteryVoltage     EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_CalcBatteryVoltage
_BATTERY_CalcChargeCurrent      EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_CalcChargeCurrent
_BATTERY_CalcSecondaryVoltage   EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_CalcSecondaryVoltage
_BATTERY_CalcBatteryTemperature EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_CalcBatteryTemperature
_BATTERY_CalcSourceVoltage      EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_CalcSourceVoltage
_BATTERY_ProcessBatteryMain     EQU     ($-BATTERY_Branch_Table)/_NEXT_CMD_REL
                                BRA     BATTERY_ProcessBatteryMain
BATTERY_BranchTable_End         EQU     $
_NumberOfBatteryProcessStates   EQU     (BATTERY_BranchTable_End-BATTERY_Branch_Table)/_NEXT_CMD_REL
BATTERY_BranchError:            
; System error
                                MOVLW   _BATTERY_BranchError    ; error code
                                GOTO    CriticalErrorReboot

#if 0
;--------------------------------------------------------------------
BATTERY_MainProcess:
; Subprocess (Battery control - specific to battery chemistry)
                        RCALL   ProcessBatteryMain
                        MOVLW   _BATTERY_ConnectAN0_In
                        MOVWF   BATTERY_ProcessState
                                RETURN
#endif
;--------------------------------------------------------------------
ProcessBatteryInit:
                                MOVLW   _BATTERY_InitState
                                MOVWF   BATTERY_ProcessState

; initialize battery temperature value on powerup
                                MOVLW   0x00
                                MOVFF   WREG,BatteryTemperatureI
; Enable current detect sensors (connect GND)
                                BCF     LATA,_NotEnableCurrentDet
                                RETURN
;--------------------------------------------------------------------
BATTERY_InitState:
; hardware PWM init and set to OFF
; ??? clear timer2
                        CLRF    TMR2
; set PWM period
;                       MOVLW   0xFF    ; 0xFF - T is about 140mks @ 7.3728MHz
;                       MOVLW   0x3F    ; 0x3F - T is about 40mks
                        MOVLW   0x9F    ; 0x9F - T is about 80mks
                        MOVWF   PR2
                        BCF     T2CON,T2CKPS1
;                       BSF     T2CON,T2CKPS1   ; 1x -Prescaler is 16
; set prescaler 1:1
                        BCF     T2CON,T2CKPS0
                        BCF     T2CON,T2OUTPS0
                        BCF     T2CON,T2OUTPS1
                        BCF     T2CON,T2OUTPS2
                        BCF     T2CON,T2OUTPS3
; enable PWM mode
                        MOVLW   (1<<CCP2M3)|(1<<CCP2M2)
; reset DC2B1, DC2B2
                        MOVWF   CCP2CON
; enable timer2
                        BSF     T2CON,TMR2ON
;
; set duty cycle
                        CALL    PWM_LevelInit

; init variables
                        MOVLW   0x00    ; D'256'
                        MOVWF   ADC_SampleCounter

                        CLRF    V_SourceADC_H
                        CLRF    V_SourceADC_L

                        CLRF    V_Batt_In_ADC_H
                        CLRF    V_Batt_In_ADC_L

                        CLRF    V_Batt_ADC_H
                        CLRF    V_Batt_ADC_L

                        CALL    ClearBatteryDataSum
; change state
                                MOVLW   _BATTERY_DisconnectInput01
                                MOVWF   BATTERY_ProcessState
; init subprocess
                        CALL    ProcessBatteryMainInit
                        CALL    ResetBatteryCapacity
                        RETURN

;--------------------------------------------------------------------
ClearBatteryDataSum:
                        CLRF    SumV_Batt_In_ADC_G
                        CLRF    SumV_Batt_In_ADC_H
                        CLRF    SumV_Batt_In_ADC_L

                        CLRF    SumV_Batt_ADC_G
                        CLRF    SumV_Batt_ADC_H
                        CLRF    SumV_Batt_ADC_L

                        CLRF    SumV_SourceADC_G
                        CLRF    SumV_SourceADC_H
                        CLRF    SumV_SourceADC_L

                MOVLB   (SumV_SecondaryADC_G>>8)
                        CLRF    SumV_SecondaryADC_G,BANKED
                        CLRF    SumV_SecondaryADC_H,BANKED
                        CLRF    SumV_SecondaryADC_L,BANKED
                MOVLB   0x00

                        CLRF    SumT_Batt_ADC_G
                        CLRF    SumT_Batt_ADC_H
                        CLRF    SumT_Batt_ADC_L
                        RETURN
;--------------------------------------------------------------------
BATTERY_DisconnectInput01:
                        CALL    PWM_LevelInit
; change state
                        MOVLW   _BATTERY_DisconnectInput02
                        MOVWF   BATTERY_ProcessState
                        RETURN

;--------------------------------------------------------------------
BATTERY_DisconnectInput02:
; change state
                        MOVLW   _BATTERY_ConnectAN0_In
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN0_In:
; initialize ADC
; set operating mode for PORTA

                        CLRF    LATA

; AN0,  Vref- (on AN2), Vref+ (on AN3)
; result is right-justified
                        MOVLW   (1<<ADFM)|(1<<PCFG0)|(1<<PCFG1)|(1<<PCFG2)|(1<<PCFG3)
                        MOVWF   ADCON1
; select AN0 source
                        MOVLW   (1<<ADON)|(1<<ADCS1)    ; OSC/32
                        MOVWF   ADCON0

                                MOVLW   _Init_A
                                MOVWF   TRISA

; check if DS1820 port is configured for output (it should be!)
                BTFSC   TRISB,_DS1820
                BRA     UnexpectedTrisState01
; select primary voltage source to measure
                        BCF     LATA,_MuxSel1
                        BCF     LATA,_MuxSel2
                        BCF     LATB,_MuxSel0
; change state
                        MOVLW   _BATTERY_StartAN0_In
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
UnexpectedTrisState01:
                MOVLW   _UnexpectedTrisState01
                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
BATTERY_StartAN0_In:
                        RCALL   ADC_Start
; change state
                        MOVLW   _BATTERY_GetAN0_In
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_GetAN0_In:
                        BTFSS   ADCON0,NOT_DONE
                        BRA     BATTERY_GetAN0_02In
;
                        BRA     BATTERY_GetAN0In_Ret
BATTERY_GetAN0_02In:
; Check DS1820 status, do not read ADC result if DS1820 is active
; get result
                        MOVF    ADRESH,w
                        MOVWF   V_SourceADC_H
                        MOVF    ADRESL,w
                        MOVWF   V_SourceADC_L
; check result range
                        MOVLW   HIGH    D'1023'+1
                        SUBWF   V_SourceADC_H,w
                        BC      ADC_ResultOutOfRange
; result is OK
; change state
                        MOVLW   _BATTERY_ConnectAN0_Out
                        MOVWF   BATTERY_ProcessState

                        BRA     BATTERY_GetAN0In_Ret
BATTERY_GetAN0In_Ret:
                        RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN0_Out:
; select secondary voltage source to measure
                BSF     LATB,_MuxSel0
                BCF     LATA,_MuxSel1
                BCF     LATA,_MuxSel2
; change state
                        MOVLW   _BATTERY_StartAN0_Out
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_StartAN0_Out:
                        RCALL   ADC_Start
; change state
                        MOVLW   _BATTERY_GetAN0_Out
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_GetAN0_Out:
                        BTFSS   ADCON0,NOT_DONE
                        BRA     BATTERY_GetAN0_02Out
;
                        BRA     BATTERY_GetAN0Out_Ret
BATTERY_GetAN0_02Out:
; get result
                        MOVFF   ADRESH,V_SecondaryADC_H
                        MOVFF   ADRESL,V_SecondaryADC_L
; check result range
                        MOVLW   HIGH    D'1023'+1
                MOVLB   (V_SecondaryADC_H>>8)
                        SUBWF   V_SecondaryADC_H,w
                MOVLB   0x00
                        BC      ADC_ResultOutOfRange
; result is OK
; change state
                        MOVLW   _BATTERY_ConnectAN1
                        MOVWF   BATTERY_ProcessState
;                       BRA     BATTERY_GetAN0Out_Ret
BATTERY_GetAN0Out_Ret:
                        RETURN
;--------------------------------------------------------------------
ADC_ResultOutOfRange:
                        MOVLW   _ADC_ResultOutOfRange
                        GOTO    CriticalError
;--------------------------------------------------------------------
BATTERY_ConnectAN1:
; select charge voltage (before current detection resistor)
                BCF     LATB,_MuxSel0
                BSF     LATA,_MuxSel1
                BCF     LATA,_MuxSel2
; remaining init is the same
; change state
                        MOVLW   _BATTERY_StartAN1
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_StartAN1:
                        RCALL   ADC_Start
; change state
                        MOVLW   _BATTERY_GetAN1
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_GetAN1:
                        BTFSS   ADCON0,NOT_DONE
                        BRA     BATTERY_GetAN1_02
;
                        BRA     BATTERY_GetAN1_Ret
BATTERY_GetAN1_02:
; check if we enabled measuring process
                        BTFSC   LATA,_NotEnableCurrentDet
                        BRA     BATTERY_GetAN1_03
; get result
                        MOVFF   ADRESH,V_Batt_In_ADC_H
                        MOVFF   ADRESL,V_Batt_In_ADC_L
; check result range
                        MOVLW   HIGH    (D'1023'+1)
                        SUBWF   V_Batt_In_ADC_H,w
                        BC      ADC_ResultOutOfRange
; result is OK
                        BRA     BATTERY_GetAN1_04
BATTERY_GetAN1_03:
                        CLRF    V_Batt_In_ADC_H
                        CLRF    V_Batt_In_ADC_L
;                       BRA     BATTERY_GetAN1_04
BATTERY_GetAN1_04:
; we have valid result
; change state
                        MOVLW   _BATTERY_ConnectAN2
                        MOVWF   BATTERY_ProcessState

;                       BRA     BATTERY_GetAN1_Ret
BATTERY_GetAN1_Ret:
                        RETURN

;--------------------------------------------------------------------
BATTERY_ConnectAN2:
; select charge voltage (after current detection resistor == on battery)
                BSF     LATB,_MuxSel0
                BSF     LATA,_MuxSel1
                BCF     LATA,_MuxSel2

                        MOVLW   _BATTERY_StartAN2
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_StartAN2:
                        RCALL   ADC_Start
; change state
                        MOVLW   _BATTERY_GetAN2
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_GetAN2:
                        BTFSS   ADCON0,NOT_DONE
                        BRA     BATTERY_GetAN2_02
;
                        BRA     BATTERY_GetAN2_Ret
BATTERY_GetAN2_02:
; get result
                        MOVF    ADRESH,w
                        MOVWF   V_Batt_ADC_H
                        MOVF    ADRESL,w
                        MOVWF   V_Batt_ADC_L
; check result range
                        MOVLW   HIGH    (D'1023'+1)
                        SUBWF   V_Batt_ADC_H,w
                        BC      ADC_ResultOutOfRange
; result is OK
; we have valid result
; change state
                        MOVLW   _BATTERY_ConnectAN4
                        MOVWF   BATTERY_ProcessState

;                       BRA     BATTERY_GetAN2_Ret
BATTERY_GetAN2_Ret:
                        RETURN

;--------------------------------------------------------------------
BATTERY_ConnectAN4:
; battery temperature data
                BCF     LATB,_MuxSel0
                BCF     LATA,_MuxSel1
                BSF     LATA,_MuxSel2

                        MOVLW   _BATTERY_StartAN4
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_StartAN4:
                        RCALL   ADC_Start
; change state
                        MOVLW   _BATTERY_GetAN4
                        MOVWF   BATTERY_ProcessState
                        RETURN
;--------------------------------------------------------------------
BATTERY_GetAN4:
                        BTFSS   ADCON0,NOT_DONE
                        BRA     BATTERY_GetAN4_02
;
                        BRA     BATTERY_GetAN4_Ret
BATTERY_GetAN4_02:

; check if we enabled measuring process
                        BTFSC   LATA,_NotEnableCurrentDet
                        BRA     BATTERY_GetAN4_03
; get result
                        MOVF    ADRESH,w
                        MOVWF   T_Batt_ADC_H
                        MOVF    ADRESL,w
                        MOVWF   T_Batt_ADC_L
; check result range
                        MOVLW   HIGH    (D'1023'+1)
                        SUBWF   T_Batt_ADC_H,w
                        BC      ADC_ResultOutOfRange
; result is OK
                        BRA     BATTERY_GetAN4_04
BATTERY_GetAN4_03:
; reset result if sensor not enabled
                        CLRF    T_Batt_ADC_H
                        CLRF    T_Batt_ADC_L
;                       BRA     BATTERY_GetAN4_04
BATTERY_GetAN4_04
; we have valid result
; change state
                        MOVLW   _BATTERY_CollectData
                        MOVWF   BATTERY_ProcessState

;                       BRA     BATTERY_GetAN4_Ret
BATTERY_GetAN4_Ret:
                        RETURN

;--------------------------------------------------------------------
ADC_Start:
; start ADC operations
                        BSF     ADCON0,GO
                        RETURN
;--------------------------------------------------------------------
BATTERY_CollectData:
; add current voltage values to the sum
; source voltage
                        MOVF    V_SourceADC_L,w
                        ADDWF   SumV_SourceADC_L,f
                        MOVF    V_SourceADC_H,w
                        ADDWFC  SumV_SourceADC_H,f
                        MOVLW   0x00
                        ADDWFC  SumV_SourceADC_G,f
#if 1
; secondary voltage
                MOVLB   (V_SecondaryADC_H>>8)
                        MOVF    V_SecondaryADC_L,w,BANKED
                        ADDWF   SumV_SecondaryADC_L,f,BANKED
                        MOVF    V_SecondaryADC_H,w,BANKED
                        ADDWFC  SumV_SecondaryADC_H,f,BANKED
                        MOVLW   0x00
                        ADDWFC  SumV_SecondaryADC_G,f,BANKED
                MOVLB   0x00
#endif
; Voltage on battery (before current detect sensor)
                        MOVF    V_Batt_In_ADC_L,w
                        ADDWF   SumV_Batt_In_ADC_L,f
                        MOVF    V_Batt_In_ADC_H,w
                        ADDWFC  SumV_Batt_In_ADC_H,f
                        MOVLW   0x00
                        ADDWFC  SumV_Batt_In_ADC_G,f
; Battery Voltage
                        MOVF    V_Batt_ADC_L,w
                        ADDWF   SumV_Batt_ADC_L,f
                        MOVF    V_Batt_ADC_H,w
                        ADDWFC  SumV_Batt_ADC_H,f
                        MOVLW   0x00
                        ADDWFC  SumV_Batt_ADC_G,f
; Battery temperature
                        MOVF    T_Batt_ADC_L,w
                        ADDWF   SumT_Batt_ADC_L,f
                        MOVF    T_Batt_ADC_H,w
                        ADDWFC  SumT_Batt_ADC_H,f
                        MOVLW   0x00
                        ADDWFC  SumT_Batt_ADC_G,f
;
                        DECF    ADC_SampleCounter,f
                        BZ      BATTERY_CollectData01
; all measures not yet completed
; change state
                        MOVLW   _BATTERY_ConnectAN0_In
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
BATTERY_CollectData01:
; measures completed
; Keep results
                        MOVFF   SumV_SourceADC_G,V_SourceADC_H
                        MOVFF   SumV_SourceADC_H,V_SourceADC_L

                        MOVFF   SumV_SecondaryADC_G,V_SecondaryADC_H
                        MOVFF   SumV_SecondaryADC_H,V_SecondaryADC_L

                        MOVFF   SumV_Batt_In_ADC_G,V_Batt_In_ADC_H
                        MOVFF   SumV_Batt_In_ADC_H,V_Batt_In_ADC_L

                        MOVFF   SumT_Batt_ADC_G,T_Batt_ADC_H
                        MOVFF   SumT_Batt_ADC_H,T_Batt_ADC_L
; change state
                        MOVLW   _BATTERY_CalcBatteryVoltage
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
;--------------------------------------------------------------------
BATTERY_CalcBatteryVoltage:

; calculate battery voltage
                        MOVFF   V_Batt_In_ADC_H,ADC_DataH
                        MOVFF   V_Batt_In_ADC_L,ADC_DataL
                        CALL    BatteryVoltage05_Math
                        MOVFF   ADC_DataH,BatteryInVoltageI
                        MOVFF   ADC_DataL,BatteryInVoltageD

                        MOVFF   V_Batt_ADC_H,ADC_DataH
                        MOVFF   V_Batt_ADC_L,ADC_DataL
                        CALL    BatteryVoltage05_Math
                        MOVFF   ADC_DataH,BatteryVoltageI
                        MOVFF   ADC_DataL,BatteryVoltageD
; change state
                        MOVLW   _BATTERY_CalcChargeCurrent
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
;--------------------------------------------------------------------
BATTERY_CalcChargeCurrent:
; convert BatteryInVoltageI, BatteryInVoltageD to binary (BatteryInVoltageBinH, BatteryInVoltageBinL)
                MOVFF   BatteryInVoltageI,BCD_H
                MOVFF   BatteryInVoltageD,BCD_L
                CALL    BCD2BIN
                MOVFF   BinH,BatteryInVoltageBinH
                MOVFF   BinL,BatteryInVoltageBinL
; convert BatteryVoltageI, BatteryVoltageD to binary (BatteryVoltageBinH, BatteryVoltageBinL)
                MOVFF   BatteryVoltageI,BCD_H
                MOVFF   BatteryVoltageD,BCD_L
                CALL    BCD2BIN
                MOVFF   BinH,BatteryVoltageBinH
                MOVFF   BinL,BatteryVoltageBinL
; Calculate charge current = (BatteryInVoltageBin-BatteryVoltageBin)/(0.5) (*10mA)
; A=B-C                 
                MOVF    BatteryVoltageBinH,w            ;  Process the High Byte First
                SUBWF   BatteryInVoltageBinH,w          ;
                MOVWF   ChargeCurrentH          ;  Store the Result
                MOVF    BatteryVoltageBinL,w    ;  Process the Low Byte
                SUBWF   BatteryInVoltageBinL,w  ;
                MOVWF   ChargeCurrentL
                BTFSS   STATUS,C                ;  If "subwf"
                DECF    ChargeCurrentH,f        ; 
; *2
                        BCF     STATUS,C
                        RLCF    ChargeCurrentL,f
                        RLCF    ChargeCurrentH,f
; if charge current<0 then set it to zero
                        BTFSS   ChargeCurrentH,7
                        BRA     ValidChargeCurrentResult
                        CLRF    ChargeCurrentL
                        CLRF    ChargeCurrentH
ValidChargeCurrentResult:

; change state
                        MOVLW   _BATTERY_CalcSecondaryVoltage
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
;--------------------------------------------------------------------
BATTERY_CalcSecondaryVoltage:
; calculate PIC (secondary) voltage
                        MOVFF   V_SecondaryADC_H,ADC_DataH
                        MOVFF   V_SecondaryADC_L,ADC_DataL
                        CALL    SourceVoltage06_Math
                        MOVFF   ADC_DataH,OutputVoltageI
                        MOVFF   ADC_DataL,OutputVoltageD
; change state
                        MOVLW   _BATTERY_CalcBatteryTemperature
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
;--------------------------------------------------------------------
BATTERY_CalcBatteryTemperature:
; Calculate Battery Temperature
; Correct ADC value considering current power voltage (which is possibly not 5.00V)
; ADC[@5V]=ADC[@CurrentVoltage]*5V/Current_Voltage

; keep result in ADC_DataH, ADC_DataL
                                MOVFF   T_Batt_ADC_H,ADC_DataH
                                MOVFF   T_Batt_ADC_L,ADC_DataL

;  Math is used to correct ADC according to voltage level to ensure temperature accuracy
                                CALL    BattTempADC_Math
; restore result from ADC_DataH, ADC_DataL
;;                              MOVFF   ADC_DataH,T_Batt_ADC_H
;;                              MOVFF   ADC_DataL,T_Batt_ADC_L

; check ADC range validity
_ADC_BatteryTempMin             EQU     D'381'-1
                                MOVLW   HIGH    _ADC_BatteryTempMin
                                SUBWF   ADC_DataH,w
                                BNZ     BATTERY_CalculateDataC01
                                MOVLW   LOW     _ADC_BatteryTempMin
                                SUBWF   ADC_DataL,w
BATTERY_CalculateDataC01:
                                BNC     BATTERY_CalculateDataC02
;  ADC (BatteryTemperature) > _ADC_BatteryTempMin
; ADC-=_ADC_BatteryTempMin
                                MOVLW   LOW     _ADC_BatteryTempMin
                                SUBWF   ADC_DataL,f
                                MOVLW   HIGH    _ADC_BatteryTempMin
                                SUBWFB  ADC_DataH,f
; continue
                                BRA     BATTERY_CalculateDataC03
BATTERY_CalculateDataC02:
; ADC (BatteryTemperature) <= _ADC_BatteryTempMin
; set ADC to 0x0000
                                MOVLW   0x00
                                MOVWF   ADC_DataH
                                MOVWF   ADC_DataL
;                               BRA     BATTERY_CalculateDataC03
BATTERY_CalculateDataC03:

; get result from table
                        MOVLW   HIGH    ADC_BattTempBCD_Data
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ADC_BattTempBCD_Data
                        MOVWF   TBLPTRL
; *1 (element size)
                        MOVF    ADC_DataL,w
                        ADDWF   TBLPTRL,f
                        MOVF    ADC_DataH,w
                        ADDWFC  TBLPTRH,f

; test - get table data
                        TBLRD   *               ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVFF   WREG,BatteryTemperatureI
; we have valid result

; change state
                        MOVLW   _BATTERY_CalcSourceVoltage
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
;--------------------------------------------------------------------
BATTERY_CalcSourceVoltage:
; calculate result
; source voltage
                        MOVFF   V_SourceADC_H,ADC_DataH
                        MOVFF   V_SourceADC_L,ADC_DataL
                        CALL    SourceVoltage16_Math
                        MOVFF   ADC_DataH,SourceVoltageI
                        MOVFF   ADC_DataL,SourceVoltageD

; Display parameters if needed
                        BTFSS   TraceToTerminalFlag,_TraceBatteryParametersFlag
                        BRA     BATTERY_DisplayParametersSkip
#if 1
; display input voltage
                MOVLW   'I'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar

                MOVF    SourceVoltageI,w
                CALL    DisplayHexValue
                MOVLW   '.'
                CALL    QT_SendChar
                MOVF    SourceVoltageD,w
                CALL    DisplayHexValue
#endif
#if 1
; display secondary voltage
                MOVLW   ' '
                CALL    QT_SendChar
                MOVLW   'P'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar

                MOVFF   OutputVoltageI,WREG
                CALL    DisplayHexValue
                MOVLW   '.'
                CALL    QT_SendChar
                MOVFF   OutputVoltageD,WREG
                CALL    DisplayHexValue
#endif
; Display battery voltages (before current detector and directly on battery)
; check if measuring resistors connected to GND
                        BTFSC   LATA,_NotEnableCurrentDet
                        BRA     BATTERY_CalculateDataB
                MOVLW   ' '
                CALL    QT_SendChar
                MOVLW   'A'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar
                MOVF    BatteryInVoltageI,w
                CALL    DisplayHexValue
                MOVLW   '.'
                CALL    QT_SendChar
                MOVF    BatteryInVoltageD,w
                CALL    DisplayHexValue

                MOVLW   ' '
                CALL    QT_SendChar
                MOVLW   'B'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar
                MOVF    BatteryVoltageI,w
                CALL    DisplayHexValue
                MOVLW   '.'
                CALL    QT_SendChar
                MOVF    BatteryVoltageD,w
                CALL    DisplayHexValue
BATTERY_CalculateDataB:
; check if measuring resistors connected to GND
                        BTFSC   LATA,_NotEnableCurrentDet
                        BRA     BATTERY_CalculateDataEn
                MOVLW   ' '
                CALL    QT_SendChar
                MOVLW   'C'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar
                MOVF    ChargeCurrentH,w
                CALL    DisplayHexValue
                MOVLW   '.'
                CALL    QT_SendChar
                MOVF    ChargeCurrentL,w
                CALL    DisplayHexValue
; display battery capacity
                MOVLW   ' '
                CALL    QT_SendChar
                MOVLW   'c'
                CALL    QT_SendChar
                MOVLW   ':'
                MOVFF   BatteryCapacity,WREG
                CALL    DisplayHexValue
BATTERY_CalculateDataEn:
; display battery temperature
                MOVLW   ' '
                CALL    QT_SendChar
                MOVLW   'T'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar
                        MOVFF   BatteryTemperatureI,WREG
; KTY81-220 - for positive figures
                        ADDLW   -D'55'
#if 1
; BCD
                MOVWF   BinL
                CLRF    BinH
                CALL    Bin2BCD
                MOVLW   0x0F
                ANDWF   bcd2,w
                BZ      BS_01
                ADDLW   '0'
                CALL    QT_SendChar
BS_01:
                MOVF    bcd3,w
#endif
                CALL    DisplayHexValue

                CALL    QT_DisplayCRLF
BATTERY_DisplayParametersSkip:

; change state
                        MOVLW   _BATTERY_ProcessBatteryMain
                        MOVWF   BATTERY_ProcessState
                        BRA     BATTERY_CalculateDataRet
BATTERY_CalculateDataRet:
                        RETURN
;--------------------------------------------------------------------
BATTERY_ProcessBatteryMain:
; init variables
                        MOVLW   0x00    ; D'256'
                        MOVWF   ADC_SampleCounter

; Subprocess (Battery control - specific to battery chemistry)
                        RCALL   ProcessBatteryMain

; prepare for the next cycle
                        RCALL   ClearBatteryDataSum
; change state
                        MOVLW   _BATTERY_ConnectAN0_In
                        MOVWF   BATTERY_ProcessState
                        RETURN

;--------------------------------------------------------------------
; in: (from LOW to HIGH) TempResult0+0, TempResult0+1, TempResult1+0, TempResult1+1
; in: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
; result: TempArg1+0,TempArg1+1, TempArg0+0, TempArg0+1
; used: TempByte0, TempByte1, TempByte2, TempByte3
; Multiply
TempResult0     SET     SumV_Batt_In_ADC_G      ; word
TempArg0        SET     SumV_Batt_In_ADC_L      ; word
TempResult1     SET     SumV_Batt_ADC_H         ; word
TempArg1        SET     SumV_SourceADC_G        ; word
TempByte0       SET     SumV_SourceADC_L
TempByte1       SET     bcd1
TempByte2       SET     bcd2
TempByte3       SET     bcd3
TempByte4       SET     BinL
Mul32x32:
L0x03C3:
                movf   TempArg1+0,W
                movwf  TempByte0
                movf   TempArg1+1,W
                movwf  TempByte1
                movf   TempArg0+0,W
                movwf  TempByte2
                movf   TempArg0+1,W
                movwf  TempByte3
                clrf   TempArg0+0
                clrf   TempArg0+1
                clrf   TempArg1+0
                clrf   TempArg1+1
L0x03D0:
                bcf    STATUS,C
                rrcf    TempByte3,f
                rrcf    TempByte2,f
                rrcf    TempByte1,f
                rrcf    TempByte0,f
                btfss  STATUS,C
                BRA     L0x03E5
                movf   TempResult0+0,W
                addwf  TempArg1+0,f
                movf   TempResult0+1,W
                btfsc  STATUS,C
                incfsz TempResult0+1,W
                addwf  TempArg1+1,f
                movf   TempResult1+0,W
                btfsc  STATUS,C
                incfsz TempResult1+0,W
                addwf  TempArg0+0,f
                movf   TempResult1+1,W
                btfsc  STATUS,C
                incfsz TempResult1+1,W
                addwf  TempArg0+1,f
L0x03E5:
                movf   TempByte0,W
                iorwf  TempByte1,W
                iorwf  TempByte2,W
                iorwf  TempByte3,W
                btfsc  STATUS,Z
                BRA     L0x03F1
                bcf    STATUS,C
                rlcf    TempResult0+0,f
                rlcf    TempResult0+1,f
                rlcf    TempResult1+0,f
                rlcf    TempResult1+1,f
                BRA     L0x03D0
L0x03F1:
                retlw  0x00
;--------------------------------------------------------------------
; out: (from LOW to HIGH) TempArg1+0, TempArg1+1, TempArg0+0, TempArg0+1
Divide:
L0x034E:
                clrf   TempByte4
                clrf   TempByte0
                clrf   TempByte1
                clrf   TempByte2
                clrf   TempByte3
                movf   TempResult0+0,W
                iorwf  TempResult0+1,W
                iorwf  TempResult1+0,W
                iorwf  TempResult1+1,W
                btfsc  STATUS,Z
                retlw  0x00
                movlw  0xC0
                andwf  TempByte4,f
                BRA     L0x0363
L0x035D:
                bcf    STATUS,C
                rlcf    TempResult0+0,f
                rlcf    TempResult0+1,f
                rlcf    TempResult1+0,f
                rlcf    TempResult1+1,f
                incf   TempByte4,f
L0x0363:
                btfss  TempResult1+1,0x7
                BRA     L0x035D
                incf   TempByte4,f
L0x0366:
                bcf    STATUS,C
                rlcf    TempByte0,f
                rlcf    TempByte1,f
                rlcf    TempByte2,f
                rlcf    TempByte3,f
                movf   TempResult1+1,W
                subwf  TempArg0+1,W
                btfss  STATUS,Z
                BRA     L0x0379
                movf   TempResult1+0,W
                subwf  TempArg0+0,W
                btfss  STATUS,Z
                BRA     L0x0379
                movf   TempResult0+1,W
                subwf  TempArg1+1,W
;               btfss  STATUS,Z
;               BRA     L0x0379
        BNZ     L0x0379
                movf   TempResult0+0,W
                subwf  TempArg1+0,W
L0x0379:
;               btfss  STATUS,C
                BNC     L0x038A
                bsf    TempByte0,0x0
                movf   TempResult0+0,W
                subwf  TempArg1+0,f
                movf   TempResult0+1,W
                btfss  STATUS,C
                incfsz TempResult0+1,W
                subwf  TempArg1+1,f
                movf   TempResult1+0,W
                btfss  STATUS,C
                incfsz TempResult1+0,W
                subwf  TempArg0+0,f
                movf   TempResult1+1,W
                btfss  STATUS,C
                incfsz TempResult1+1,W
                subwf  TempArg0+1,f
L0x038A:
                bcf    STATUS,C
                rrcf    TempResult1+1,f
                rrcf    TempResult1+0,f
                rrcf    TempResult0+1,f
                rrcf    TempResult0+0,f
                decf   TempByte4,f
                movf   TempByte4,W
                andlw  0x3F
                btfss  STATUS,Z
                BRA     L0x0366
                btfss  TempByte4,0x6
                BRA     L0x03A3
                bcf    STATUS,C
                movlw  0xFF
                addwf  TempArg1+0,f
                comf   TempArg1+0,f
                btfss  STATUS,C
                addwf  TempArg1+1,f
                comf   TempArg1+1,f
                btfss  STATUS,C
                addwf  TempArg0+0,f
                comf   TempArg0+0,f
                btfss  STATUS,C
                addwf  TempArg0+1,f
                comf   TempArg0+1,f
L0x03A3:
                movf   TempArg1+0,W
                movwf  TempResult0+0
                movf   TempArg1+1,W
                movwf  TempResult0+1
                movf   TempArg0+0,W
                movwf  TempResult1+0
                movf   TempArg0+1,W
                movwf  TempResult1+1
                movf   TempByte0,W
                movwf  TempArg1+0
                movf   TempByte1,W
                movwf  TempArg1+1
                movf   TempByte2,W
                movwf  TempArg0+0
                movf   TempByte3,W
                movwf  TempArg0+1
                btfss  TempByte4,0x7
                BRA     L0x03F1
                bcf    STATUS,C
                movlw  0xFF
                addwf  TempArg1+0,f
                comf   TempArg1+0,f
                btfss  STATUS,C
                addwf  TempArg1+1,f
                comf   TempArg1+1,f
                btfss  STATUS,C
                addwf  TempArg0+0,f
                comf   TempArg0+0,f
                btfss  STATUS,C
                addwf  TempArg0+1,f
                comf   TempArg0+1,f
                BRA     L0x03F1

;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
; in: OutputVoltageI, OutputVoltageD
BattTempADC_Math:
        MOVFF   ADC_DataL,TempResult0+0
        MOVFF   ADC_DataH,TempResult0+1
                CLRF    TempResult1+0
                CLRF    TempResult1+1
_test2          EQU     D'500'
                MOVLW   LOW     _test2
                MOVWF   TempArg1+0
                MOVLW   HIGH    _test2
                MOVWF   TempArg1+1
                CLRF    TempArg0+0
                CLRF    TempArg0+1
                RCALL   Mul32x32
; verify result range
                MOVF    TempArg0+1,f
                BTFSS   STATUS,Z
                BRA     BattT_MathError

;_test3         EQU     D'480'
;               MOVLW   LOW     _test3
;               movwf  TempResult0+0
;               MOVLW   HIGH    _test3
;               movwf  TempResult0+1
                        MOVFF   OutputVoltageI,BCD_H
                        MOVFF   OutputVoltageD,BCD_L
                        RCALL   BCD2BIN
                        MOVFF   BinH,TempResult0+1
                        MOVFF   BinL,TempResult0+0
                movlw  0x00
                movwf  TempResult1+0
                movlw  0x00
                movwf  TempResult1+1
                RCALL   L0x034E         ; divide ?
#if 0
; verify result range
                MOVF    TempArg0+0,f
                BNZ     BattT_MathError
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError
#endif
; 
                MOVFF   TempArg1+0,ADC_DataL
                MOVFF   TempArg1+1,ADC_DataH
                        RETURN
;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
SourceVoltage16_Math:
; ADC*D'1600'/D'1023'
        MOVFF   ADC_DataL,TempResult0+0
        MOVFF   ADC_DataH,TempResult0+1
                CLRF    TempResult1+0
                CLRF    TempResult1+1
_test2a         EQU     D'1600'
                MOVLW   LOW     _test2a
                MOVWF   TempArg1+0
                MOVLW   HIGH    _test2a
                MOVWF   TempArg1+1
                CLRF    TempArg0+0
                CLRF    TempArg0+1
                RCALL   Mul32x32
; verify result range
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError

_test3a         EQU     D'1023'
                MOVLW   LOW     _test3a
                movwf  TempResult0+0
                MOVLW   HIGH    _test3a
                movwf  TempResult0+1
                movlw  0x00
                movwf  TempResult1+0
                movlw  0x00
                movwf  TempResult1+1
                RCALL   L0x034E         ; divide ?
#if 0
; verify result range
                MOVF    TempArg0+0,f
                BNZ     BattT_MathError
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError
#endif
; 
; got binary result
                MOVFF   TempArg1+0,BinL
                MOVFF   TempArg1+1,BinH
; convert to BCD
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
                CALL    Bin2BCD
                MOVFF   bcd2,ADC_DataH
                MOVFF   bcd3,ADC_DataL
                        RETURN
;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
SourceVoltage06_Math:
; ADC*D'600'/D'1023'
        MOVFF   ADC_DataL,TempResult0+0
        MOVFF   ADC_DataH,TempResult0+1
                CLRF    TempResult1+0
                CLRF    TempResult1+1
V600:           EQU     D'600'
                MOVLW   LOW     V600
                MOVWF   TempArg1+0
                MOVLW   HIGH    V600
                MOVWF   TempArg1+1
                CLRF    TempArg0+0
                CLRF    TempArg0+1
                RCALL   Mul32x32
; verify result range
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError

                MOVLW   LOW     _test3a ; D'1023'
                movwf  TempResult0+0
                MOVLW   HIGH    _test3a
                movwf  TempResult0+1
                movlw  0x00
                movwf  TempResult1+0
                movlw  0x00
                movwf  TempResult1+1
                RCALL   L0x034E         ; divide ?
#if 1
; verify result range
                MOVF    TempArg0+0,f
                BNZ     BattT_MathError
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError
#endif
; 
; got binary result
                MOVFF   TempArg1+0,BinL
                MOVFF   TempArg1+1,BinH
; convert to BCD
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
                CALL    Bin2BCD
                MOVFF   bcd2,ADC_DataH
                MOVFF   bcd3,ADC_DataL
                        RETURN
#if 1
;--------------------------------------------------------------------
; in/out: ADC_DataH, ADC_DataL
BatteryVoltage05_Math:
; ADC*D'500'/D'1023'
        MOVFF   ADC_DataL,TempResult0+0
        MOVFF   ADC_DataH,TempResult0+1
                CLRF    TempResult1+0
                CLRF    TempResult1+1
_V500:          EQU     D'500'
                MOVLW   LOW     _V500
                MOVWF   TempArg1+0
                MOVLW   HIGH    _V500
                MOVWF   TempArg1+1
                CLRF    TempArg0+0
                CLRF    TempArg0+1
                RCALL   Mul32x32
; verify result range
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError

                MOVLW   LOW     _test3a ; D'1023'
                movwf  TempResult0+0
                MOVLW   HIGH    _test3a
                movwf  TempResult0+1
                movlw  0x00
                movwf  TempResult1+0
                movlw  0x00
                movwf  TempResult1+1
                RCALL   L0x034E         ; divide ?
#if 1
; verify result range
                MOVF    TempArg0+0,f
                BNZ     BattT_MathError
                MOVF    TempArg0+1,f
                BNZ     BattT_MathError
#endif
; 
; got binary result
                MOVFF   TempArg1+0,BinL
                MOVFF   TempArg1+1,BinH
; convert to BCD
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
                CALL    Bin2BCD
                MOVFF   bcd2,ADC_DataH
                MOVFF   bcd3,ADC_DataL
                        RETURN
#endif
;--------------------------------------------------------------------
BattT_MathError:
                        MOVLW   _BattT_MathError
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
; in: BCD_L,BCD_H
; out: BinH, BinL
BCD2BIN:
                        CLRF    BinH
                        CLRF    BinL
                        SWAPF   BCD_H,w
                        ANDLW   0x0F
; +
                        ADDWF   BinL,f
                        BTFSC   STATUS,C
                        INCF    BinH,f
; *10
                        RCALL   Multiply10

                        MOVF    BCD_H,w
                        ANDLW   0x0F
; +
                        ADDWF   BinL,f
                        BTFSC   STATUS,C
                        INCF    BinH,f
; *10
                        RCALL   Multiply10

                        SWAPF   BCD_L,w
                        ANDLW   0x0F
; +
                        ADDWF   BinL,f
                        BTFSC   STATUS,C
                        INCF    BinH,f
; *10
                        RCALL   Multiply10

                        MOVF    BCD_L,w
                        ANDLW   0x0F
; +
                        ADDWF   BinL,f
                        BTFSC   STATUS,C
                        INCF    BinH,f
                        RETURN
;--------------------------------------------------------------------
; in: BinH,BinL
; out: BinH,BinL
; mod: temp, temp1
Multiply10:
                        MOVFF   BinH,temp
                        MOVFF   BinL,temp1
; *2
                        BCF     STATUS,C
                        RLCF    BinL,f
                        RLCF    BinH,f
; *2
                        BCF     STATUS,C
                        RLCF    BinL,f
                        RLCF    BinH,f
; +1
                        MOVF    temp1,w
                        ADDWF   BinL,f
                        BTFSC   STATUS,C
                        INCF    BinH,f
                        MOVF    temp,w
                        ADDWF   BinH,f
; *2
                        BCF     STATUS,C
                        RLCF    BinL,f
                        RLCF    BinH,f

                        RETURN

#if LI_ION_BATTERY
#include        "li-ion.asm"
#else
#include        "ni-mh_x3.asm"
#endif

;--------------------------------------------------------------------
#INCLUDE        "butt_one.asm"


;--------------------------------------------------------------------
ProcessBATTERY_LED_Init:
                        MOVLW   _BATTERY_LED_Off
                        MOVWF   BATTERY_LED_State
                        CALL    SetBATTERY_LED_OnTimeout
                        GOTO    ClearBATTERY_LED_ElapsedTime
;                       RETURN

;--------------------------------------------------------------------
ProcessME_LED_Init:
                        BRA     UpdateME_LED_Init
;                       RETURN
;--------------------------------------------------------------------
ProcessME_LED:
                        BRA     UpdateME_LED
;                       RETURN
;--------------------------------------------------------------------
UpdateME_LED_Init:
                        RCALL   SetME_LED_OnTimeout
                        BRA     ClearME_LED_ElapsedTime
;                       RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetME_LED_OffTimeout:
; check ME_LED_State range
                        MOVLW   _MaxME_LED_State
                        SUBWF   ME_LED_State,w
                        BC      SetME_LED_OnTimeout_Err ; CommandNumber>=

                        MOVLW   HIGH    ME_LED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_LED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     SetME_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetME_LED_OnTimeout:
; check ME_LED_State range
                        MOVLW   _MaxME_LED_State
                        SUBWF   ME_LED_State,w
                        BC      SetME_LED_OnTimeout_Err ; CommandNumber>=

                        MOVLW   HIGH    ME_LED_ON_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_LED_ON_Table
                        MOVWF   TBLPTRL
SetME_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
                        MOVF    ME_LED_State,w
                ADDWF   ME_LED_State,w
                ADDWF   ME_LED_State,w
                ADDWF   ME_LED_State,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   ME_LED_TimeoutL

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   ME_LED_TimeoutH

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   ME_LED_TimeoutG
                        RETURN
;--------------------------------------------------------------------
SetME_LED_OnTimeout_Err:
                MOVLW   _ME_LED_StateOutOfRangeError
                GOTO    CriticalErrorNQT
;--------------------------------------------------------------------
_ME_LED_Unit100ms       EQU     0x00E8
ME_LED_ON_Table:
; 0
                        DW      D'1'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 1
                        DW      D'49'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'5'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'50'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'1'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'2'*_ME_LED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
ME_LED_OFF_Table:
; 0
                        DW      0xFFFF
                        DB      0xFF,0x00
; 1
                        DW      D'1'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'5'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'10'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'50'*_ME_LED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'2'*_ME_LED_Unit100ms
                        DB      0x00,0x00
                        
;--------------------------------------------------------------------
UpdateME_LED:
                        MOVF    ME_LED_StatePrev,w
                        SUBWF   ME_LED_State,w
                        BNZ     UpdateME_LED_01

                        RCALL   IncME_LED_ElapsedTime
                        RCALL   ME_LED_TimeoutCheck
                        BZ      ToggleME_LED_T
                        RETURN
; force immediate update on status change
UpdateME_LED_01:
                        MOVFF   ME_LED_State,ME_LED_StatePrev
;--------------------------------------------------------------------
ToggleME_LED_T:
                        RCALL   ClearME_LED_ElapsedTime
                        BTG     LATB,_WhiteLED

                        BTFSS   LATB,_WhiteLED
                        RCALL   SetME_LED_OffTimeout
                        BTFSC   LATB,_WhiteLED
                        RCALL   SetME_LED_OnTimeout
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearME_LED_ElapsedTime:
                        CLRF    ME_LED_ElapsedTimeG
                        CLRF    ME_LED_ElapsedTimeH
                        CLRF    ME_LED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncME_LED_ElapsedTime:
                        INCFSZ  ME_LED_ElapsedTimeL,f
                        BRA     ME_LED_IE0
                        INCFSZ  ME_LED_ElapsedTimeH,f
                        BRA     IncME_LED_ElapsedTimeRet
                        INCF    ME_LED_ElapsedTimeG,f
                        RETURN
ME_LED_IE0:
                        BRA     IncME_LED_ElapsedTimeRet
IncME_LED_ElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ME_LED_TimeoutG,w               ;
                        SUBWF   ME_LED_ElapsedTimeG,w           ; W:=ElapsedTimeG-nn
                        BNZ     ME_LED_TE_TimeoutG              ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ME_LED_TimeoutH,w               ;
                        SUBWF   ME_LED_ElapsedTimeH,w           ; W:=ElapsedTimeH-nn
                        BNZ     ME_LED_TE_TimeoutL
; Compare lower bytes
                        MOVF    ME_LED_TimeoutL,W               ;
                        SUBWF   ME_LED_ElapsedTimeL,w           ;W:=ElapsedTimeL-nn
                        BNC     ME_LED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ME_LED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_LED_TE_TimeoutG:
                        BRA     ME_LED_TE_TimeoutG1
ME_LED_TE_TimeoutG1:
                        NOP
ME_LED_TE_TimeoutL:
                        NOP
                        BNC     ME_LED_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_LED_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
; in: Sensor0_AlarmDelay
; Delay 0x0nnFFF, where nn=Sensor0_AlarmDelay
USER_ActivatedTimeout:
                        MOVFF   ActivationDelay,WREG
                        SWAPF   WREG,W
                        ANDLW   0x0F
                        MOVWF   USER_TimeoutG
                        MOVFF   ActivationDelay,WREG
                        SWAPF   WREG,W
                        ANDLW   0xF0
                        IORLW   0x0F
                        MOVWF   USER_TimeoutH
                        MOVLW   0xFF
                        MOVWF   USER_TimeoutL
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
USER_ClearElapsedTime:
                        CLRF    USER_ElapsedTimeG
                        CLRF    USER_ElapsedTimeH
                        CLRF    USER_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
USER_IncElapsedTimeChk:
                        INCFSZ  USER_ElapsedTimeL,f
                        BRA     USER_IE0
                        INCFSZ  USER_ElapsedTimeH,f
                        BRA     USER_IncElapsedTimeRet
                        INCF    USER_ElapsedTimeG,f
;                       RETURN
USER_IE0:
;                       BRA     USER_IncElapsedTimeRet
USER_IncElapsedTimeRet:
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
USER_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    USER_TimeoutG,w         ;
                        SUBWF   USER_ElapsedTimeG,w             ; W:=ElapsedTimeG-nn
                        BNZ     USER_TE_TimeoutG                ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    USER_TimeoutH,w         ;
                        SUBWF   USER_ElapsedTimeH,w             ; W:=ElapsedTimeH-nn
                        BNZ     USER_TE_TimeoutL
; Compare lower bytes
                        MOVF    USER_TimeoutL,W         ;
                        SUBWF   USER_ElapsedTimeL,w             ;W:=ElapsedTimeL-nn
                        BNC     USER_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
USER_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
USER_TE_TimeoutG:
                        BRA     USER_TE_TimeoutG1
USER_TE_TimeoutG1:
                        NOP
USER_TE_TimeoutL:
                        NOP
                        BNC     USER_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
USER_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0xFF

;--------------------------------------------------------------------
ProcessUser_Init:
; clear flags
                        RCALL   ClearAlarmEvents
                        RCALL   SetUSER_InitState
; initialize button checking routine
                        BRA     InitArmDisarmButton
;                       RETURN
;--------------------------------------------------------------------
; Reset Sensor Event flags and SMS sending flags
ClearAlarmEvents:
                MOVLB   (AlarmSensorFlags>>8)
                        BCF     AlarmSensorFlags,_Sensor0_Event,BANKED
                        BCF     AlarmSensorFlags,_Sensor1_Event,BANKED
                        BCF     AlarmSensorFlags,_Sensor2_Event,BANKED
                        MOVLW   ((1<<_ActivateAlarmSMS0)|(1<<_ActivateAlarmSMS1)|(1<<_ActivateAlarmSMS2)|(1<<_AlarmSMS0_Sent)|(1<<_AlarmSMS1_Sent)|(1<<_AlarmSMS2_Sent))^0xFF
                        ANDWF   AlarmMessageFlags,f,BANKED
                MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
; Fixed Timing:
; USER process
ProcessUser:
                                MOVLW   _NumberOfUSER_ProcessStates
                                SUBWF   USER_ProcessState,w                     ; W:=State-nn
                                BC      USER_BranchError                ; C=0 if (-)
                                MOVF    USER_ProcessState,w
#if _NEXT_CMD_REL==2
                                ADDWF   USER_ProcessState,w
#else
                ERROR
#endif
                                MOVWF   ProcessUserOffset

                                MOVLW   LOW USER_Branch_Table   ;
                                ADDWF   ProcessUserOffset,f             ;
                                MOVLW   HIGH USER_Branch_Table
                                BTFSC   STATUS,C
                                ADDLW   1
                                MOVWF   PCLATH
                                MOVF    ProcessUserOffset,w             
                                MOVWF   PCL                     ; load computed offset in PCL
USER_Branch_Table:
_USER_InitState                 EQU     ($-USER_Branch_Table)/_NEXT_CMD_REL
                                BRA     USER_InitState          ; 0
_USER_ReadyState                EQU     ($-USER_Branch_Table)/_NEXT_CMD_REL
                                BRA     USER_ReadyState         ; 
_USER_ActivatedState            EQU     ($-USER_Branch_Table)/_NEXT_CMD_REL
                                BRA     USER_ActivatedState     ; 
_USER_ArmedState                EQU     ($-USER_Branch_Table)/_NEXT_CMD_REL
                                BRA     USER_ArmedState ; 
_USER_PreAlarmState             EQU     ($-USER_Branch_Table)/_NEXT_CMD_REL
                                BRA     USER_PreAlarmState      ; 
_USER_AlarmState                EQU     ($-USER_Branch_Table)/_NEXT_CMD_REL
                                BRA     USER_AlarmState ; 
USER_BranchTable_End            EQU     $
_NumberOfUSER_ProcessStates     EQU     (USER_BranchTable_End-USER_Branch_Table)/_NEXT_CMD_REL
USER_BranchError:               
; System error
                                MOVLW   _USER_BranchError       ; error code
                                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
SetUSER_InitState:
                                MOVLW   _USER_InitState
                                MOVWF   USER_ProcessState
                                RETURN
;--------------------------------------------------------------------
USER_InitState:
                                BRA     USER_ReadyStateToActivate
;                               BRA     USER_PrepareToArm
;--------------------------------------------------------------------
USER_ReadyState:
                                RCALL   CheckArmDisarmButton
                                BTFSS   ArmDisarmButtonFlags,_ButtonCurrentlyPressed
                                BRA     USER_ReadyState01
; check flag
                                BTFSC   Flag,_ArmDisarmButtonEntry
                                BRA     USER_ReadyStateRet
                                BSF     Flag,_ArmDisarmButtonEntry
; change state on
USER_ReadyStateToActivate:
                                MOVLW   _USER_ActivatedState
                                MOVWF   USER_ProcessState

                                MOVLW   _USER_LED_Activated
                                MOVWF   USER_LED_State
                                RCALL   USER_ActivatedTimeout           ;
                                RCALL   USER_ClearElapsedTime           ;
                                BRA     USER_ReadyStateRet
USER_ReadyState01:
                                BCF     Flag,_ArmDisarmButtonEntry
USER_ReadyStateRet:
                                RETURN
;--------------------------------------------------------------------
USER_ActivatedState:
                        CALL    CheckArmDisarmButton
                        BTFSS   ArmDisarmButtonFlags,_ButtonCurrentlyPressed
                        BRA     USER_ActivatedState01
; check flag
                        BTFSC   Flag,_ArmDisarmButtonEntry
                        BRA     USER_ActivatedState02
                        BSF     Flag,_ArmDisarmButtonEntry
; change state on
                        RCALL   USER_PrepareToDisarmNB
                        BRA     USER_ActivatedStateRet
USER_ActivatedState01:
                        BCF     Flag,_ArmDisarmButtonEntry
USER_ActivatedState02:
                        RCALL   USER_IncElapsedTimeChk
                        BNZ     USER_ActivatedStateRet  ; continue to wait
; timeout
                        RCALL   USER_PrepareToArm

USER_ActivatedStateRet:
                        RETURN
;--------------------------------------------------------------------
; called from ProcessME ('ARM' SMS command)
USER_PrepareToArm:
; activate sensors
                        RCALL   DisableAndClearINT0
                        RCALL   DisableAndClearINT1
                        RCALL   DisableAndClearINT2

;                       RCALL   ClearINT0
;                       RCALL   ClearINT1
;                       RCALL   ClearINT2

; clear flags
                        RCALL   ClearAlarmEvents

; enable corresponding interrupt pins according to enabled Sensors
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor0_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BTFSS   STATUS,Z
                        RCALL   EnableINT0

                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor1_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BTFSS   STATUS,Z
                        RCALL   EnableINT1

                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor2_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BTFSS   STATUS,Z
                        RCALL   EnableINT2
; change to Armed
                        MOVLW   _USER_ArmedState
                        MOVWF   USER_ProcessState

                        MOVLW   _USER_LED_Armed
                        MOVWF   USER_LED_State
                        RETURN

;--------------------------------------------------------------------
; called from ProcessME ("DISARM" SMS command)
USER_PrepareToDisarm:
                                CALL    InitArmDisarmButton
                                BCF     Flag,_ArmDisarmButtonEntry
; with no button initialisation
USER_PrepareToDisarmNB:
                                RCALL   DisableAndClearINT0
                                RCALL   DisableAndClearINT1
                                RCALL   DisableAndClearINT2

; clear flags
                                RCALL   ClearAlarmEvents

                                MOVLW   _USER_ReadyState
                                MOVWF   USER_ProcessState

                                MOVLW   _USER_LED_Ready
                                MOVWF   USER_LED_State
                                RETURN
;--------------------------------------------------------------------
; called from ProcessME ("CLEAR" SMS command)
USER_PrepareToClear:
                                RCALL   DisableAndClearINT0
                                RCALL   DisableAndClearINT1
                                RCALL   DisableAndClearINT2

                                CALL    InitArmDisarmButton

                                BCF     Flag,_ArmDisarmButtonEntry
; clear flags
                                RCALL   ClearAlarmEvents

                                MOVLW   _USER_ActivatedState
                                MOVWF   USER_ProcessState

                                MOVLW   _USER_LED_Activated
                                MOVWF   USER_LED_State

                                RCALL   USER_ActivatedTimeout
                                BRA     USER_ClearElapsedTime
;                               RETURN
;--------------------------------------------------------------------
EnableINT0:
                MOVLB   (AlarmSensorFlags1>>8)
                BTFSC   AlarmSensorFlags1,_Sensor0_ActiveLevel
                BSF     INTCON2,INTEDG0         ; interrupt on rising edge (for INT0)
                BTFSS   AlarmSensorFlags1,_Sensor0_ActiveLevel
                BCF     INTCON2,INTEDG0         ; interrupt on falling edge (for INT0)
                MOVLB   0x00
                        BSF     INTCON,INT0IE
                        RETURN
;--------------------------------------------------------------------
DisableINT0:
                        BCF     INTCON,INT0IE
                        RETURN
;--------------------------------------------------------------------
ClearINT0:
                        BCF     INTCON,INT0IF
                        RETURN
;--------------------------------------------------------------------
DisableAndClearINT0:
                        BCF     INTCON,INT0IE
                        BCF     INTCON,INT0IF
                        RETURN
;--------------------------------------------------------------------
EnableINT1:
                MOVLB   (AlarmSensorFlags1>>8)
                BTFSC   AlarmSensorFlags1,_Sensor1_ActiveLevel
                BSF     INTCON2,INTEDG1         ; interrupt on rising edge (for INT1)
                BTFSS   AlarmSensorFlags1,_Sensor1_ActiveLevel
                BCF     INTCON2,INTEDG1         ; interrupt on falling edge (for INT1)
                MOVLB   0x00
                        BSF     INTCON3,INT1IE
                        RETURN
;--------------------------------------------------------------------
DisableINT1:
                        BCF     INTCON3,INT1IE
                        RETURN
;--------------------------------------------------------------------
ClearINT1:
                        BCF     INTCON3,INT1IF
                        RETURN
;--------------------------------------------------------------------
DisableAndClearINT1:
                        BCF     INTCON3,INT1IE
                        BCF     INTCON3,INT1IF
                        RETURN
;--------------------------------------------------------------------
EnableINT2:
                MOVLB   (AlarmSensorFlags1>>8)
                BTFSC   AlarmSensorFlags1,_Sensor2_ActiveLevel
                BSF     INTCON2,INTEDG2         ; interrupt on rising edge (for INT2)
                BTFSS   AlarmSensorFlags1,_Sensor2_ActiveLevel
                BCF     INTCON2,INTEDG2         ; interrupt on falling edge (for INT2)
                MOVLB   0x00
                        BSF     INTCON3,INT2IE
                        RETURN
;--------------------------------------------------------------------
DisableINT2:
                        BCF     INTCON3,INT2IE
                        RETURN
;--------------------------------------------------------------------
ClearINT2:
                        BCF     INTCON3,INT2IF
                        RETURN
;--------------------------------------------------------------------
DisableAndClearINT2:
                        BCF     INTCON3,INT2IE
                        BCF     INTCON3,INT2IF
                        RETURN

;--------------------------------------------------------------------
; if active level detected then set Event flag for Sensor0
; in: AlarmSensorFlags,_Sensor0_Enabled
USR_CheckSensor0_Level:
; check if sensor enabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor0_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      USR_CheckSensor0_LevelRet
; sensor enabled
; check 0,0 condition
                MOVLB   (AlarmSensorFlags1>>8)
                        MOVLW   (1<<_Sensor0_ActiveLevel)
                        ANDWF   AlarmSensorFlags1,w,BANKED
                MOVLB   0x00
                        BNZ     USR_CheckSensor0_LevelH
; 0,x
                        BTFSC   PORTB,INT0
                        BRA     USR_CheckSensor0_LevelRet       ; 0,1
; 0,0
; Active LOW level detected
                        BRA     USR_CheckSensor0_LevelSet
; check 1,1 condition
USR_CheckSensor0_LevelH:
; 1,x
                        BTFSS   PORTB,INT0
                        BRA     USR_CheckSensor0_LevelRet       ; 1,0
; 1,1
; Active HIGH level detected
;                       BRA     USR_CheckSensor0_LevelSet
USR_CheckSensor0_LevelSet:
                MOVLB   (AlarmSensorFlags>>8)
                        BSF     AlarmSensorFlags,_Sensor0_Event,BANKED
                MOVLB   0x00
USR_CheckSensor0_LevelRet:
                        RETURN

;--------------------------------------------------------------------
; if active level detected then set Event flag for Sensor1
; in: AlarmSensorFlags,_Sensor1_Enabled
USR_CheckSensor1_Level:
; check if sensor enabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor1_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      USR_CheckSensor1_LevelRet
; sensor enabled
; check 0,0 condition
                MOVLB   (AlarmSensorFlags1>>8)
                        MOVLW   (1<<_Sensor1_ActiveLevel)
                        ANDWF   AlarmSensorFlags1,w,BANKED
                MOVLB   0x00
                        BNZ     USR_CheckSensor1_LevelH
; 0,x
                        BTFSC   PORTB,INT1
                        BRA     USR_CheckSensor1_LevelRet       ; 0,1
; 0,0
; Active LOW level detected
                        BRA     USR_CheckSensor1_LevelSet
; check 1,1 condition
USR_CheckSensor1_LevelH:
; 1,x
                        BTFSS   PORTB,INT1
                        BRA     USR_CheckSensor1_LevelRet       ; 1,0
; 1,1
; Active HIGH level detected
;                       BRA     USR_CheckSensor1_LevelSet
USR_CheckSensor1_LevelSet:
                MOVLB   (AlarmSensorFlags>>8)
                        BSF     AlarmSensorFlags,_Sensor1_Event,BANKED
                MOVLB   0x00
USR_CheckSensor1_LevelRet:
                        RETURN

;--------------------------------------------------------------------
; if active level detected then set Event flag for Sensor2
; in: AlarmSensorFlags,_Sensor2_Enabled
USR_CheckSensor2_Level:
; check if sensor enabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor2_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      USR_CheckSensor2_LevelRet
; sensor enabled
; check 0,0 condition
                MOVLB   (AlarmSensorFlags1>>8)
                        MOVLW   (1<<_Sensor2_ActiveLevel)
                        ANDWF   AlarmSensorFlags1,w,BANKED
                MOVLB   0x00
                        BNZ     USR_CheckSensor2_LevelH
; 0,x
                        BTFSC   PORTB,INT2
                        BRA     USR_CheckSensor2_LevelRet       ; 0,1
; 0,0
; Active LOW level detected
                        BRA     USR_CheckSensor2_LevelSet
; check 1,1 condition
USR_CheckSensor2_LevelH:
; 1,x
                        BTFSS   PORTB,INT2
                        BRA     USR_CheckSensor2_LevelRet       ; 1,0
; 1,1
; Active HIGH level detected
;                       BRA     USR_CheckSensor2_LevelSet
USR_CheckSensor2_LevelSet:
                MOVLB   (AlarmSensorFlags>>8)
                        BSF     AlarmSensorFlags,_Sensor2_Event,BANKED
                MOVLB   0x00
USR_CheckSensor2_LevelRet:
                        RETURN

;--------------------------------------------------------------------
; checks Sensor0 (if Enabled)
; out: zero flag is set if sensor Activated
; out: if sensor Activated then flag _ActivateAlarmSMS0 is set
USR_CheckSensor0:
; check Sensor 0
                        MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor0_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                        MOVLB   0x00
                                BZ      USR_CheckSensor0_N
                        MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor0_Event)
                        ANDWF   AlarmSensorFlags,w,BANKED
                        MOVLB   0x00
                        BZ      USR_CheckSensor0_RetNone
; sensor on INT0 activated
; enable SMS sending for Sensor0
                        MOVLB   (AlarmMessageFlags>>8)
                        BSF     AlarmMessageFlags,_ActivateAlarmSMS0,BANKED
                        MOVLB   0x00

                        BSF     STATUS,Z
                        RETLW   0x00
; Sensor 0 is not enabled - update flags
USR_CheckSensor0_N:
                        MOVLB   (AlarmMessageFlags>>8)
                        BCF     AlarmMessageFlags,_ActivateAlarmSMS0,BANKED
                        MOVLB   0x00
USR_CheckSensor0_RetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
; checks Sensor1 (if Enabled)
; out: zero flag is set if sensor Activated
; out: if sensor Activated then flag _ActivateAlarmSMS1 is set
USR_CheckSensor1:
; check Sensor 1
                        MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor1_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                        MOVLB   0x00
                                BZ      USR_CheckSensor1_N
                        MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor1_Event)
                        ANDWF   AlarmSensorFlags,w,BANKED
                        MOVLB   0x00
                        BZ      USR_CheckSensor1_RetNone
; sensor on INT1 activated
; enable SMS sending for Sensor1
                        MOVLB   (AlarmMessageFlags>>8)
                        BSF     AlarmMessageFlags,_ActivateAlarmSMS1,BANKED
                        MOVLB   0x00

                        BSF     STATUS,Z
                        RETLW   0x00
; Sensor 1 is not enabled - update flags
USR_CheckSensor1_N:
                        MOVLB   (AlarmMessageFlags>>8)
                        BCF     AlarmMessageFlags,_ActivateAlarmSMS1,BANKED
                        MOVLB   0x00
USR_CheckSensor1_RetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
; checks Sensor2 (if Enabled)
; out: zero flag is set if sensor Activated
; out: if sensor Activated then flag _ActivateAlarmSMS2 is set
USR_CheckSensor2:
; check Sensor 2
                        MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor2_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                        MOVLB   0x00
                                BZ      USR_CheckSensor2_N
                        MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor2_Event)
                        ANDWF   AlarmSensorFlags,w,BANKED
                        MOVLB   0x00
                        BZ      USR_CheckSensor2_RetNone
; sensor on INT2 activated
; enable SMS sending for Sensor2
                        MOVLB   (AlarmMessageFlags>>8)
                        BSF     AlarmMessageFlags,_ActivateAlarmSMS2,BANKED
                        MOVLB   0x00

                        BSF     STATUS,Z
                        RETLW   0x00
; Sensor 2 is not enabled - update flags
USR_CheckSensor2_N:
                        MOVLB   (AlarmMessageFlags>>8)
                        BCF     AlarmMessageFlags,_ActivateAlarmSMS2,BANKED
                        MOVLB   0x00
USR_CheckSensor2_RetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
USER_ArmedState:
; checks active level presense
                RCALL   USR_CheckSensor0_Level
                RCALL   USR_CheckSensor1_Level
                RCALL   USR_CheckSensor2_Level

; check Sensor 0
                                RCALL   USR_CheckSensor0
                                BNZ     USER_ArmedState01_0C
; sensor on INT0 activated
                                MOVLW   _USER_LED_PreAlarm
                                MOVWF   USER_LED_State

                                CALL    USER_AlarmTimeout
                                RCALL   USER_ClearElapsedTime
; change state
                                MOVLW   _USER_PreAlarmState
                                MOVWF   USER_ProcessState
                                BRA     USER_ArmedStateRet
USER_ArmedState01_0C:
; check Sensor 1
                                RCALL   USR_CheckSensor1
                                BNZ     USER_ArmedState02_0C
; sensor on INT1 activated
                                MOVLW   _USER_LED_Alarm
                                MOVWF   USER_LED_State

                                RCALL   USER_ClearElapsedTime
; change state
                                MOVLW   _USER_AlarmState
                                MOVWF   USER_ProcessState
                                BRA     USER_ArmedStateRet
USER_ArmedState02_0C:
; check Sensor 2
                                RCALL   USR_CheckSensor2
                                BNZ     USER_ArmedState03_0C
; sensor on INT1 activated
                                MOVLW   _USER_LED_Alarm
                                MOVWF   USER_LED_State

                                RCALL   USER_ClearElapsedTime
; change state
                                MOVLW   _USER_AlarmState
                                MOVWF   USER_ProcessState
                                BRA     USER_ArmedStateRet
USER_ArmedState03_0C:

;USER_ArmedState01:
                                RCALL   CheckArmDisarmButton
                                BTFSS   ArmDisarmButtonFlags,_ButtonCurrentlyPressed
                                BRA     USER_ArmedState02
; check flag
                                BTFSC   Flag,_ArmDisarmButtonEntry
                                BRA     USER_ArmedStateRet
                                BSF     Flag,_ArmDisarmButtonEntry
; change state on
;       MOVLW   'R'
;       CALL    QT_SendChar
                                RCALL   USER_PrepareToDisarmNB
                                BRA     USER_ArmedStateRet
USER_ArmedState02:
                                BCF     Flag,_ArmDisarmButtonEntry
;                               BRA     USER_ArmedStateRet
USER_ArmedStateRet:
                                RETURN
;--------------------------------------------------------------------
USER_PreAlarmState:
                                CALL    CheckArmDisarmButton
                                BTFSS   ArmDisarmButtonFlags,_ButtonCurrentlyPressed
                                BRA     USER_PreAlarmState01
; check flag
                                BTFSC   Flag,_ArmDisarmButtonEntry
                                BRA     USER_PreAlarmState02
                                BSF     Flag,_ArmDisarmButtonEntry
; change state on
                                RCALL   USER_PrepareToDisarmNB
                                BRA     USER_PreAlarmStateRet
USER_PreAlarmState01:
                                BCF     Flag,_ArmDisarmButtonEntry
USER_PreAlarmState02:
                        RCALL   USER_IncElapsedTimeChk
                        BNZ     USER_PreAlarmStateRet   ; continue to wait
; timeout
; ALARM CONDITION
; change state
                        MOVLW   _USER_AlarmState
                        MOVWF   USER_ProcessState
; enable SMS sending for Sensor0
                MOVLB   (AlarmMessageFlags>>8)
                BSF     AlarmMessageFlags,_ActivateAlarmSMS0,BANKED
                MOVLB   0x00

#if 1
; enable calls for ME process (if NumberOfCallsOnAlarm>0)
; Read number of attempts to call from EEPROM
                MOVLW   HIGH    _EEe_NumberOfCallsOnAlarm
                MOVWF   EE_AddressH
                MOVLW   LOW     _EEe_NumberOfCallsOnAlarm
                MOVWF   EE_AddressL
                CALL    ExtEE_Read
                MOVWF   NumberOfAttemptsToCall
#endif
                        MOVLW   _USER_LED_Alarm
                        MOVWF   USER_LED_State
USER_PreAlarmStateRet:
                        RETURN

;--------------------------------------------------------------------
USER_AlarmState:
; check if button enabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_AllowButtonDisarm)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      USER_AlarmState01       ; no further checking
; check button state            
                        CALL    CheckArmDisarmButton
                        BTFSS   ArmDisarmButtonFlags,_ButtonCurrentlyPressed
                        BRA     USER_AlarmState01
; check flag
                                BTFSC   Flag,_ArmDisarmButtonEntry
                                BRA     USER_AlarmState01a              ; USER_ArmedStateRet
                                BSF     Flag,_ArmDisarmButtonEntry
; reset user process to "Ready"
                        RCALL   USER_PrepareToDisarmNB
                        BRA     USER_AlarmStateRet
USER_AlarmState01:
                        BCF     Flag,_ArmDisarmButtonEntry
USER_AlarmState01a:
; checks active level presense
                RCALL   USR_CheckSensor0_Level
                RCALL   USR_CheckSensor1_Level
                RCALL   USR_CheckSensor2_Level
; check Sensor 0
                                RCALL   USR_CheckSensor0
; check Sensor 1
                                RCALL   USR_CheckSensor1
; check Sensor 2
                                RCALL   USR_CheckSensor2
USER_AlarmStateRet:
                        RETURN
;--------------------------------------------------------------------
; button check routine
; out: corresponding bit is set if button pressed
#if 0
HW_ButtonCheck:
                        MOVLW   0xFF
                        XORWF   PORTB,w
                        ANDLW   (1<<_ArmDisarmButton)
                        RETURN
#endif
;--------------------------------------------------------------------
ProcessUserLED_Init:
                        CALL    UpdateUSER_LED_Init
                        RETURN
;--------------------------------------------------------------------
ProcessUserLED:
                        GOTO    UpdateUSER_LED
;                       RETURN
;--------------------------------------------------------------------
ProcessME_Init:
                MOVLW   _NoME_Response
                MOVWF   ME_LED_State
                        BRA     SetME_InitState
;                       RETURN
;--------------------------------------------------------------------
; ME process
ProcessME:
; check process state change
                        MOVF    ME_ProcessStatePrev,w
                        SUBWF   ME_ProcessState,w
                        BZ      ProcessME_same
; process state changed
                BTFSS   TraceToTerminalFlag,_TraceME_ProcessChangeFlag
                BRA     ProcessME_same
; trace this event
                CALL    QT_DisplayCRLF
                MOVLW   'M'
                CALL    QT_SendChar
                MOVF    ME_ProcessStatePrev,w
                CALL    DisplayHexValue
                MOVLW   '>'
                CALL    QT_SendChar
                MOVF    ME_ProcessState,w
                CALL    DisplayHexValue
                CALL    QT_DisplayCRLF
ProcessME_same:
                        MOVFF   ME_ProcessState,ME_ProcessStatePrev

                                MOVLW   _NumberOfME_ProcessStates
                                SUBWF   ME_ProcessState,w                       ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    ME_BranchError          ; C=0 if (-)
                                MOVF    ME_ProcessState,w
                                MOVWF   ProcessME_OffsetL
                                CLRF    ProcessME_OffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    ProcessME_OffsetL,f
                                RLCF    ProcessME_OffsetH,f
                                RLCF    ProcessME_OffsetL,f
                                RLCF    ProcessME_OffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW ME_BranchTable              ;
                                ADDWF   ProcessME_OffsetL,f             ;
                                MOVLW   HIGH ME_BranchTable
                                ADDWFC  ProcessME_OffsetH,w
                                MOVWF   PCLATH
                                MOVF    ProcessME_OffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
ME_BranchTable:
_ME_InitState                   EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_InitState                            ; 0
_ME_CheckIfAvail01              EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIfAvail01                       ; 1
_ME_CheckIfAvail02              EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIfAvail02                       ; 
_ME_CheckIfSiemens01            EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIfSiemens01                     ; 
_ME_CheckIfSiemens02            EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIfSiemens02                     ; 
_ME_CheckModel01                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckModel01                         ; 
_ME_CheckModel02                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckModel02                         ; 
_ME_CheckSW_Rev01               EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckSW_Rev01                        ; 
_ME_CheckSW_Rev02               EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckSW_Rev02                        ; 
_ME_CheckIMEI_01                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIMEI_01                         ; 
_ME_CheckIMEI_02                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIMEI_02                         ; 
_ME_CheckPIN_Status01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckPIN_Status01                    ; 
_ME_CheckPIN_Status02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckPIN_Status02                    ; 
_ME_ReadSIM_CardID_01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadSIM_CardID_01                    ; 
_ME_ReadSIM_CardID_02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadSIM_CardID_02                    ; 
_ME_CheckSMS_Format01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckSMS_Format01                    ; 
_ME_CheckSMS_Format02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckSMS_Format02                    ; 
_ME_SetSMS_PDU_Mode01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SetSMS_PDU_Mode01                    ; 
_ME_SetSMS_PDU_Mode02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SetSMS_PDU_Mode02                    ; 
_ME_CheckAT_01                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckAT_01                           ; 
_ME_CheckAT_02                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckAT_02                           ; 
_ME_SetNetworkReg01             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SetNetworkReg01                      ; 
_ME_SetNetworkReg02             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SetNetworkReg02                      ; 
_ME_CheckNetworkReg01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckNetworkReg01                    ; 
_ME_CheckNetworkReg02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckNetworkReg02                    ; 
_ME_UnsetNetworkReg01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_UnsetNetworkReg01                    ; 
_ME_UnsetNetworkReg02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_UnsetNetworkReg02                    ; 
_ME_CheckBatteryStatus01        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckBatteryStatus01                 ; 
_ME_CheckBatteryStatus02        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckBatteryStatus02                 ; 
_ME_GetEnvTemperature01         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_GetEnvTemperature01                  ; 
_ME_GetEnvTemperature02         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_GetEnvTemperature02                  ; 
_ME_ReadCurrentTime01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadCurrentTime01                    ; 
_ME_ReadCurrentTime02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadCurrentTime02                    ; 
_ME_PauseState01                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PauseState01                         ; 
_ME_PauseState02                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PauseState02                         ; 
_ME_PrepareNotToGetCallerID_01  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PrepareNotToGetCallerID_01           ; 
_ME_PrepareNotToGetCallerID_02  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PrepareNotToGetCallerID_02           ; 
_ME_PrepareToGetCallerID_01     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PrepareToGetCallerID_01              ; 
_ME_PrepareToGetCallerID_02     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PrepareToGetCallerID_02              ; 
_ME_CheckStatus01               EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckStatus01                        ; 
_ME_CheckStatus02               EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckStatus02                        ; 
_ME_RingDetect01                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_RingDetect01                         ; 
_ME_RingDetect02                EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_RingDetect02                         ; 
_ME_TerminateIncomingCall01     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_TerminateIncomingCall01              ; 
_ME_TerminateIncomingCall02     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_TerminateIncomingCall02              ; 
_ME_CheckIncomingSMS_01         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIncomingSMS_01                  ; 
_ME_CheckIncomingSMS_02         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckIncomingSMS_02                  ; 
_ME_SelectSMS_Storage01         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SelectSMS_Storage01                  ; 
_ME_SelectSMS_Storage02         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SelectSMS_Storage02                  ; 
_ME_ReadSMS_01                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadSMS_01                           ; 
_ME_ReadSMS_02                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadSMS_02                           ; 
_ME_DecodeIncomingSMS_01        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DecodeIncomingSMS_01                 ; 
_ME_DecodeIncomingSMS_02        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DecodeIncomingSMS_02                 ; 
_ME_GetTimeString01             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_GetTimeString01
_ME_GetTimeString02             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_GetTimeString02
_ME_SendStatusSMS_01            EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendStatusSMS_01
_ME_SendStatusSMS_01A           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendStatusSMS_01A
_ME_SendStatusSMS_01B           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendStatusSMS_01B
_ME_SendSMS_01                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_01
_ME_SendSMS_02                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_02
_ME_SendSMS_03                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_03
_ME_SendSMS_03A                 EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_03A
_ME_SendSMS_04                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_04
_ME_SendSMS_04W                 EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_04W
_ME_DeleteIncomingSMS_01        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DeleteIncomingSMS_01                 ; 
_ME_DeleteIncomingSMS_02        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DeleteIncomingSMS_02                 ; 
_ME_DeleteIncomingSMS_03        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DeleteIncomingSMS_03                 ; 
_ME_ReadCurrentTime20           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_ReadCurrentTime20
_ME_Sensor0_Monitor             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_Sensor0_Monitor
_ME_Sensor0_Monitor01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_Sensor0_Monitor01
_ME_Sensor1_Monitor             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_Sensor1_Monitor
_ME_Sensor1_Monitor01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_Sensor1_Monitor01
_ME_Sensor2_Monitor             EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_Sensor2_Monitor
_ME_Sensor2_Monitor01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_Sensor2_Monitor01
_ME_SourcePowerMonitor          EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SourcePowerMonitor
_ME_SourcePowerMonitor01        EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SourcePowerMonitor01
_ME_BatteryPowerMonitor         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_BatteryPowerMonitor
_ME_BatteryPowerMonitor01       EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_BatteryPowerMonitor01
_ME_BatteryMonitor              EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_BatteryMonitor
_ME_BatteryMonitor01            EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_BatteryMonitor01
_ME_EnvTemperatureMonitor       EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_EnvTemperatureMonitor
_ME_EnvTemperatureMonitor01     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_EnvTemperatureMonitor01
_ME_AutoNotifyCheck01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_AutoNotifyCheck01
_ME_AutoNotifyCheck02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_AutoNotifyCheck02
_ME_AutoNotifySend01            EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_AutoNotifySend01
_ME_AutoNotifySend02            EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_AutoNotifySend02
_ME_MakeCall01                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_MakeCall01                   ; 
_ME_MakeCall02                  EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_MakeCall02                   ; 
_ME_CheckCallStatus01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckCallStatus01            ; 
_ME_CheckCallStatus02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckCallStatus02            ; 
_ME_TerminateOutgoingCall01     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_TerminateOutgoingCall01
_ME_TerminateOutgoingCall02     EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_TerminateOutgoingCall02
_ME_DeleteLastNumberRedialMem01 EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DeleteLastNumberRedialMem01
_ME_DeleteLastNumberRedialMem02 EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_DeleteLastNumberRedialMem02
_ME_PrepareToListen01           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PrepareToListen01
_ME_PrepareToListen02           EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PrepareToListen02
_ME_CheckListenStatus01         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckListenStatus01
_ME_CheckListenStatus02         EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_CheckListenStatus02
_ME_PreFlightCheck              EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PreFlightCheck
_ME_PreFlightCheckWait          EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_PreFlightCheckWait
_ME_SendSMS_00S                 EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_00S
_ME_SendSMS_00L                 EQU     ($-ME_BranchTable)/_NEXT_CMD
                                GOTO    ME_SendSMS_00L
ME_BranchTable_End              EQU     $
_NumberOfME_ProcessStates       EQU     (ME_BranchTable_End-ME_BranchTable)/_NEXT_CMD
ME_BranchError:         
; System error
                        MOVLW   _ME_BranchError ; error code
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
SetME_InitState:
                        CALL    SMS_StorageSelectorInit

                        MOVLW   _ME_PreFlightCheck
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_InitState:
; 
                        MOVLW   _NoME_Response
                        MOVWF   ME_LED_State
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_PreFlightCheck:
; check configuration
                        MOVLW   _ME_ConfigError
                        MOVWF   ME_LED_State

; verify if Service center number and report number are set (not empty)
                        MOVLW   HIGH    _EEe_ServiceCenterNumber
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ServiceCenterNumber
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        BZ      ME_PreFlightCheckNS     ; SC number not set

                        MOVLW   HIGH    _EEi_ReportNumber1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber1
                        MOVWF   EE_AddressL
                        CALL    IntEE_Read
                        BZ      ME_PreFlightCheckRet    ; report number not set

; continue operations
                        MOVLW   _ME_InitState
                        CALL    SetME_ProcessState
                        BRA     ME_PreFlightCheckRet
ME_PreFlightCheckNS:
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
                        MOVLW   _ME_PreFlightCheckWait
                        CALL    SetME_ProcessState
ME_PreFlightCheckRet:
                        RETURN
;--------------------------------------------------------------------
ME_PreFlightCheckWait:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_PreFlightCheckWaitRet        ; continue to wait
; timeout
                        MOVLW   _ME_PreFlightCheck
                        CALL    SetME_ProcessState
ME_PreFlightCheckWaitRet:
                        RETURN

;--------------------------------------------------------------------
; in: W: ME_State to go after "pause" (idle loops)
ME_PauseStateInit:
                        MOVFF   WREG,ME_PauseStateToKeep
                        MOVLW   _ME_PauseState01
                        CALL    SetME_ProcessState
; do not log process change
                        MOVFF   ME_ProcessState,ME_ProcessStatePrev
                        RETURN
;--------------------------------------------------------------------
ME_PauseState01:
                        CALL    ME_SetME_IntercommandTimeout
                        CALL    ME_ClearElapsedTime

                        MOVLW   _ME_PauseState02
                        CALL    SetME_ProcessState
; do not log process change
                        MOVFF   ME_ProcessState,ME_ProcessStatePrev
                        RETURN
;--------------------------------------------------------------------
ME_PauseState02:
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_PauseState02t                ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
ME_PauseState02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_PauseState02_Ret     ; continue to wait
; timeout
; change to the next state
                        MOVFF   ME_PauseStateToKeep,WREG
                        CALL    SetME_ProcessState
; do not log process change
                        MOVFF   ME_ProcessState,ME_ProcessStatePrev
ME_PauseState02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckIfAvail01:
; Check if ME is available
; send "AT" command
                MOVLW   D'01'
                        CALL    SendCommandToME
                        BZ      ME_CheckIfAvail01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ME_CheckIfAvail02
                        GOTO    SetME_ProcessState
ME_CheckIfAvail01_Err:
                        MOVLW   _Me_Error02A
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_CheckIfAvail02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckIfAvail02t              ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BZ      ME_CheckIfAvail02_OK
ME_CheckIfAvail02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckIfAvail02_Ret   ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckIfAvail02_Nothing
;                       BTFSS   Flag,_Passed
;                       BRA     ME_CheckIfAvail02_Err
ME_CheckIfAvail02_OK:
; OK received
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckIfSiemens01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
ME_CheckIfAvail02_Err:
; ME Response is not 'OK'
ME_CheckIfAvail02_Nothing:
                        GOTO    NoME_Response
ME_CheckIfAvail02_Ret:
                        RETURN
;--------------------------------------------------------------------
NoME_Response:
; no response at all
                        MOVLW   _NoME_Response
                        MOVWF   ME_LED_State
; change state
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_CheckIfSiemens01:
; Issue manufacturer ID code
                MOVLW   D'06'
                        CALL    SendCommandToME
                        BZ      ME_CheckIfSiemens01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        MOVLW   _AnswerSIEMENS
                        CALL    ME_VerifyAnswerInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
                        CALL    ExpectOK_Init
; change state
                        MOVLW   _ME_CheckIfSiemens02
                        BRA     ME_CheckIfSiemens01S
ME_CheckIfSiemens01_Err:
                        MOVLW   _Me_Error02B
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
ME_CheckIfSiemens01S:
                        RCALL   SetME_ProcessState
ME_CheckIfSiemens01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckIfSiemens02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckIfSiemens02t            ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                CALL    ExpectOK
                BZ      ME_CheckIfSiemens02_Fin
                        BRA     ME_CheckIfSiemens02t
ME_CheckIfSiemensOk:
; change state
; $$$
                MOVLW   _ME_CheckPIN_Status01
;                       MOVLW   _ME_CheckModel01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
ME_CheckIfSiemens02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckIfSiemens02_Ret
ME_CheckIfSiemens02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckIfSiemens02_Ret ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckIfSiemens02_Nothing
ME_CheckIfSiemens02_Fin:
                        BTFSC   Flag,_Passed
                        BRA     ME_CheckIfSiemensOk
; ME is not 'SIEMENS' 
                        GOTO    ME_Unsupported
ME_CheckIfSiemens02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_Unsupported:
                        MOVLW   _UnsupportedME
                        MOVWF   ME_LED_State
; change state
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_CheckModel01:
; Issue model ID code
                MOVLW   D'08'
                        CALL    SendCommandToME
                        BZ      ME_CheckModel01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        MOVLW   _AnswerC35i
                        CALL    ME_VerifyAnswerInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
                        CALL    ExpectOK_Init
; change state
                        MOVLW   _ME_CheckModel02
                        GOTO    SetME_ProcessState
ME_CheckModel01_Err:
                        MOVLW   _Me_Error02C
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_CheckModel02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_CheckModel02t                ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                CALL    ExpectOK
                BZ      ME_CheckModelFin
                        BRA     ME_CheckModel02t
ME_CheckModel02_Nothing:
                        GOTO    NoME_Response
ME_CheckModelOK:
; change state
                        MOVLW   _ME_CheckSW_Rev01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
ME_CheckModel02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckModel02_Ret     ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckModel02_Nothing
ME_CheckModelFin:
                        BTFSC   Flag,_Passed
                        BRA     ME_CheckModelOK
; ME is not supported model
                        GOTO    ME_Unsupported
ME_CheckModel02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckSW_Rev01:
; Issue software revision
                MOVLW   D'34'
                        CALL    SendCommandToME
                        BZ      ME_CheckSW_Rev01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        MOVLW   _Answer18       ; _Answer24
                        CALL    ME_VerifyAnswerInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
                        CALL    ExpectOK_Init
; change state
                        MOVLW   _ME_CheckSW_Rev02
                        GOTO    SetME_ProcessState
ME_CheckSW_Rev01_Err:
                        MOVLW   _Me_Error02O
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
ME_CheckSW_Rev01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckSW_Rev02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_CheckSW_Rev02t               ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                CALL    ExpectOK
                BZ      ME_CheckSW_RevFin
                        BRA     ME_CheckSW_Rev02t
ME_CheckSW_Rev02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckSW_Rev02_Ret
ME_CheckSW_RevOK:
; change state
                        MOVLW   _ME_CheckIMEI_01
                        GOTO    SetME_ProcessState
ME_CheckSW_Rev02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckSW_Rev02_Ret    ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckSW_Rev02_Nothing
ME_CheckSW_RevFin:
                        BTFSC   Flag,_Passed
                        BRA     ME_CheckSW_RevOK

                        GOTO    ME_Unsupported
ME_CheckSW_Rev02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckIMEI_01:
; Output phone serial number
                MOVLW   D'18'
                        CALL    SendCommandToME
                        BZ      ME_CheckIMEI_01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
;                       RCALL   ME_VerifyIMEI_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        CALL    ExpectOK_Init
; change state
                        MOVLW   _ME_CheckIMEI_02
                        BRA     ME_CheckIMEI_01S
ME_CheckIMEI_01_Err:
                        MOVLW   _Me_Error02D
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
ME_CheckIMEI_01S:
                        GOTO    SetME_ProcessState
ME_CheckIMEI_01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckIMEI_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_CheckIMEI_02t        ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
;       RCALL   ME_VerifyIMEI
;       BTFSC   STATUS,Z
; assume valid IMEI detected
                        BSF     Flag,_Passed    ; string detected
                CALL    ExpectOK
                BZ      ME_CheckIMEI_Fin
;                       BRA     ME_CheckIMEI_02t
ME_CheckIMEI_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckIMEI_02_Ret     ; continue to wait

; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckIMEI_02_Nothing
ME_CheckIMEI_Fin:
                        BTFSC   Flag,_Passed
                        BRA     ME_CheckIMEI_OK
; IMEI is not supported
                        GOTO    ME_Unsupported
ME_CheckIMEI_02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckIMEI_02_Ret
ME_CheckIMEI_OK:
; change state
                        MOVLW   _ME_CheckPIN_Status01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
ME_CheckIMEI_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_CheckPIN_Status01:
; Check if ME is available
; send "AT+CPIN?" command
                MOVLW   D'28'
                        CALL    SendCommandToME
                        BZ      ME_CheckPIN_Status01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckPIN_Status02
                        RCALL   SetME_ProcessState

                        MOVLW   _AnswerCPIN_READY
                        CALL    ME_VerifyAnswerInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
                        BRA     ME_CheckPIN_Status01_Ret
                        CALL    ExpectOK_Init
ME_CheckPIN_Status01_Err:
                        MOVLW   _Me_Error02E
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_CheckPIN_Status01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckPIN_Status02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckPIN_Status02t           ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed    ; '+CPIN: READY' detected
                CALL    ExpectOK
                BZ      ME_CheckPIN_Status02_Fin
                        BRA     ME_CheckPIN_Status02t
ME_CheckPIN_Status02_Fin:
                        BTFSS   Flag,_Passed
                        BRA     ME_CheckPIN_Status02t
ME_CheckPIN_Status02_OK:
; READY received
; change state
                        MOVLW   _ME_ReadSIM_CardID_01
                        BRA     ME_CheckPIN_Status02S
ME_CheckPIN_Status_02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckPIN_Status02_Ret
ME_CheckPIN_Status02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckPIN_Status02_Ret        ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckPIN_Status_02_Nothing
                        BTFSC   Flag,_Passed
                        BRA     ME_CheckPIN_Status02_OK
; Waiting PIN
                        MOVLW   _WaitingPIN
                        MOVWF   ME_LED_State
                        MOVLW   _ME_CheckIfAvail01
ME_CheckPIN_Status02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
ME_CheckPIN_Status02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_ReadSIM_CardID_01:
; send "AT^SCID" command
                MOVLW   D'32'
                        CALL    SendCommandToME
                        BZ      ME_ReadSIM_CardID_01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_ReadSIM_CardID_02
                        RCALL   SetME_ProcessState

                        CALL    ExpectOK_Init
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
                        BRA     ME_ReadSIM_CardID_01_Ret
ME_ReadSIM_CardID_01_Err:
                        MOVLW   _Me_Error02F
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_ReadSIM_CardID_01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_ReadSIM_CardID_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_ReadSIM_CardID_02t           ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
;               CALL    ME_VerifyAnswer
;               BTFSC   STATUS,Z
; assume valid SIM card ID
                        BSF     Flag,_Passed    ; OK detected
                CALL    ExpectOK
                BZ      ME_ReadSIM_CardID_02_Fin
                        BRA     ME_ReadSIM_CardID_02t
ME_ReadSIM_CardID_02_OK:
; change state
                        MOVLW   _ME_CheckSMS_Format01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
;                       BRA     ME_ReadSIM_CardID_02_Ret
ME_ReadSIM_CardID_02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_ReadSIM_CardID_02_Ret
ME_ReadSIM_CardID_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_ReadSIM_CardID_02_Ret        ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_ReadSIM_CardID_02_Nothing
ME_ReadSIM_CardID_02_Fin:
                        BTFSC   Flag,_Passed
                        BRA     ME_ReadSIM_CardID_02_OK
; not supported SIM card ID
                        GOTO    ME_Unsupported
ME_ReadSIM_CardID_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_CheckSMS_Format01:
; Check SMS format
; send "AT+CMGF?" command
                MOVLW   D'35'
                        CALL    SendCommandToME
                        BTFSC   STATUS,Z
                        BRA     ME_CheckSMS_Format01_Err
ME_CheckSMS_Format01_OK:
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckSMS_Format02
                        RCALL   SetME_ProcessState

                        MOVLW   _AnswerPDU_Mode
                        CALL    ME_VerifyAnswerInit
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        CALL    ExpectOK_Init
                        BRA     ME_CheckSMS_Format01_Ret
ME_CheckSMS_Format01_Err:
                        MOVLW   _Me_Error02P
                        CALL    CriticalError
; continue anyway
                        BRA     ME_CheckSMS_Format01_OK
ME_CheckSMS_Format01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckSMS_Format02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckSMS_Format02t           ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed    ; answer detected
                CALL    ExpectOK
                BZ      ME_CheckSMS_Format02_Fin
ME_CheckSMS_Format02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckSMS_Format02_Ret        ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckSMS_Format02_Nothing
ME_CheckSMS_Format02_Fin:
                        BTFSC   Flag,_Passed
                        BRA     ME_CheckSMS_Format02_OK
; other result
                        MOVLW   _ME_SetSMS_PDU_Mode01
                        BRA     ME_CheckSMS_Format02S
; PDU mode
ME_CheckSMS_Format02_OK:
                        MOVLW   _ME_SetNetworkReg01
ME_CheckSMS_Format02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
;                       BRA     ME_CheckSMS_Format02_Ret
ME_CheckSMS_Format02_Nothing:
                        CALL    NoME_Response
ME_CheckSMS_Format02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SetSMS_PDU_Mode01:
                        MOVLW   _ME_SetSMS_PDU_Mode02
                        RCALL   SetME_ProcessState
                        RETURN
;--------------------------------------------------------------------
ME_SetSMS_PDU_Mode02:
                        MOVLW   _ME_SetNetworkReg01
                        RCALL   SetME_ProcessState
                        RETURN
;--------------------------------------------------------------------
ME_CheckAT_01:
; Check if ME is available
; send "AT" command
                MOVLW   D'01'
                        CALL    SendCommandToME
                        BTFSC   STATUS,Z
                        BRA     ME_CheckAT_01_Err

                        CALL    ME_SetWaitDataTimeoutShort
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckAT_02
                        RCALL   SetME_ProcessState

                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        BRA     ME_CheckAT_01_Ret
ME_CheckAT_01_Err:
                        MOVLW   _Me_Error02G
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_CheckAT_01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckAT_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BTFSC   STATUS,Z
                        BRA     ME_CheckAT_02t          ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                BZ      ME_CheckAT_02_OK
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed    ; 'OK' detected

                        BRA     ME_CheckAT_02t
ME_CheckAT_02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckAT_02_Ret
ME_CheckAT_02_OK:
; change state
                        MOVLW   _ME_SetNetworkReg01
                        BRA     ME_CheckAT_02S
;                       RCALL   SetME_ProcessState
;                       BRA     ME_CheckAT_02_Ret
ME_CheckAT_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckAT_02_Ret       ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckAT_02_Nothing
;
;                       BTFSC   Flag,_Passed
;                       BRA     ME_CheckAT_02_OK
; change state
                        MOVLW   _ME_CheckAT_01
ME_CheckAT_02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
ME_CheckAT_02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_SetNetworkReg01:
; Set Network registration mode (enable extra information about LAC and CID)
                MOVLW   D'21'
                        CALL    SendCommandToME
                        BTFSC   STATUS,Z
                        BRA     ME_SetNetworkReg01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_SetNetworkReg02
                        RCALL   SetME_ProcessState
; initialize
                        CALL    ExpectOK_Init

                        CALL    ParseNetworkRegInit
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        BRA     ME_SetNetworkReg01_Ret
ME_SetNetworkReg01_Err:
                        MOVLW   _Me_Error03A
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_SetNetworkReg01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_SetNetworkReg02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BTFSC   STATUS,Z
                        BRA     ME_SetNetworkReg02t     ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp

                        CALL    ExpectOK
                BZ      ME_SetNetworkReg02_C
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed

                        BRA     ME_SetNetworkReg02t
ME_SetNetworkReg02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_SetNetworkReg02_Ret
ME_SetNetworkReg02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_SetNetworkReg02_Ret  ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_SetNetworkReg02_Nothing

                        BTFSS   Flag,_Passed
                        BRA     ME_SetNetworkReg02noreg
ME_SetNetworkReg02_C:
                        MOVLW   _ME_CheckNetworkReg01
ME_SetNetworkReg02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
;                       BRA     ME_SetNetworkReg02_Ret
ME_SetNetworkReg02noreg:
; change state
                MOVLW   _ME_CheckAT_01
                BRA     ME_SetNetworkReg02S
;               RCALL   SetME_ProcessState
;                       BRA     ME_SetNetworkReg02_Ret
ME_SetNetworkReg02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_CheckNetworkReg01:
; Check Network registration
                MOVLW   D'20'
                        CALL    SendCommandToME
                        BZ      ME_CheckNetworkReg01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckNetworkReg02
                        RCALL   SetME_ProcessState
; initialize
                        CALL    ExpectOK_Init

                        CALL    ParseNetworkRegInit
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        BRA     ME_CheckNetworkReg01_Ret
ME_CheckNetworkReg01_Err:
                        MOVLW   _Me_Error02H
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_CheckNetworkReg01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_CheckNetworkReg02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckNetworkReg02t   ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp

                CALL    ParseNetworkReg
                BTFSC   STATUS,Z
                BSF     Flag,_Passed

                        CALL    ExpectOK
                        BZ      ME_CheckNetworkReg02b   ; 'OK' string detected

                        BRA     ME_CheckNetworkReg02t
ME_CheckNetworkReg02b:
                        BTFSS   Flag,_Passed
                        BRA     ME_CheckNetworkReg02b1
; update last valid LAC and CID
                        CALL    UpdateLastValidCID
; print LAC and CID if available
                        CALL    PrintLAC_CID
                        BRA     ME_CheckNetworkReg02reg
ME_CheckNetworkReg02b1:
                        BRA     ME_CheckNetworkReg02t

ME_CheckNetworkReg02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckNetworkReg02_Ret        ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckNetworkReg02_Nothing

                        BTFSS   Flag,_Passed
                        BRA     ME_CheckNetworkReg02noreg
ME_CheckNetworkReg02reg:
                        MOVLW   _ConnectedToNetwork
                        MOVWF   ME_LED_State
                        MOVLW   _ME_UnsetNetworkReg01
ME_CheckNetworkReg02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_CheckNetworkReg02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckNetworkReg02_Ret
ME_CheckNetworkReg02noreg:
; change state
                        MOVLW   _WaitingNetwork
                        MOVWF   ME_LED_State
                        MOVLW   _ME_CheckAT_01
                        BRA     ME_CheckNetworkReg02S
ME_CheckNetworkReg02err:
                        BCF     Flag,_Passed
;                       BRA     ME_CheckNetworkReg02t
ME_CheckNetworkReg02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_UnsetNetworkReg01:
; Reset Network registration mode (disable extra information about LAC and CID)
                MOVLW   D'47'
                        CALL    SendCommandToME
                        BZ      ME_UnsetNetworkReg01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_UnsetNetworkReg02
                        RCALL   SetME_ProcessState
; parse answer
                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        BRA     ME_UnsetNetworkReg01_Ret
ME_UnsetNetworkReg01_Err:
                        MOVLW   _Me_Error03D
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_UnsetNetworkReg01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_UnsetNetworkReg02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_UnsetNetworkReg02t   ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp

                        CALL    ExpectOK
                BZ      ME_UnsetNetworkReg02_C
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed
                        BRA     ME_UnsetNetworkReg02t
ME_UnsetNetworkReg02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_UnsetNetworkReg02_Ret        ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_UnsetNetworkReg02_Nothing

                        BTFSS   Flag,_Passed
                        BRA     ME_UnsetNetworkReg02noreg
ME_UnsetNetworkReg02_C:
                        MOVLW   _ME_CheckBatteryStatus01
ME_UnsetNetworkReg02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_UnsetNetworkReg02noreg:
; change state
                        MOVLW   _ME_CheckAT_01
                        BRA     ME_UnsetNetworkReg02S
ME_UnsetNetworkReg02_Nothing:
                        CALL    NoME_Response
ME_UnsetNetworkReg02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_CheckBatteryStatus01:
; Check ME battery status
; AT+CBC
                MOVLW   D'12'
                        CALL    SendCommandToME
                        BTFSC   STATUS,Z
                        BRA     ME_CheckBatteryStatus01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckBatteryStatus02
                        RCALL   SetME_ProcessState
; parse answer
                        CALL    ExpectOK_Init

                        CALL    ParseCBC_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        BRA     ME_CheckBatteryStatus01_Ret
ME_CheckBatteryStatus01_Err:
                        MOVLW   _Me_Error02Y
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_CheckBatteryStatus01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_CheckBatteryStatus02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckBatteryStatus02t        ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp

                CALL    ParseCBC
                BTFSC   STATUS,Z
                BSF     Flag,_Passed

                        CALL    ExpectOK
                        BZ      ME_CheckBatteryStatus02_C

                        BRA     ME_CheckBatteryStatus02t
ME_CheckBatteryStatus02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_CheckBatteryStatus02_Ret
ME_CheckBatteryStatus02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckBatteryStatus02_Ret     ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckBatteryStatus02_Nothing

ME_CheckBatteryStatus02_C:
                BTFSS   Flag,_Passed
                BRA     ME_CheckBatteryStatus02NA

; print ME_BatteryStatus and ME_ChargeLevel
                        CALL    PrintME_BatteryStatus
; change state
#if DEBUG_NO_DS1820
                        MOVLW   _ME_ReadCurrentTime01   ;_ME_PrepareNotToGetCallerID_01
#else
                        MOVLW   _ME_GetEnvTemperature01
#endif
                        BRA     ME_CheckBatteryStatus02S
ME_CheckBatteryStatus02NA:
; change state
#if DEBUG_NO_DS1820
                        MOVLW   _ME_ReadCurrentTime01   ;_ME_PrepareNotToGetCallerID_01
#else
                        MOVLW   _ME_GetEnvTemperature01
#endif
ME_CheckBatteryStatus02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
;                       BRA     ME_CheckBatteryStatus02_Ret

ME_CheckBatteryStatus02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_GetEnvTemperature01:
#if DEBUG_NO_DS1820
        MOVLW   _Trap02
        GOTO    CriticalErrorReboot
#endif
; Send all characters from the queue to terminal
                        CALL    TTX_QueueStatus
                        BNZ     ME_GetEnvTemperature01_Ret
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BNZ     ME_GetEnvTemperature01_Ret
                BSF     AlarmFlags,_DoNotDisableInterrupts
; nothing in queues
                        CALL    ME_SetWaitEnvTemperatureTimeout
                        CALL    ME_ClearElapsedTime

                        CALL    DisableHW_RX_TX
; init result string
                        LFSR    FSR2,EnvTemperatureText
                        CLRF    INDF2           ; set empty string
; set DS1820 busy flag and initialize DS1820 process
                        CALL    DS1820_Init
; change state
                        MOVLW   _ME_GetEnvTemperature02
                        RCALL   SetME_ProcessState
ME_GetEnvTemperature01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_GetEnvTemperature02:
                        CALL    ME_IncTime_TimeoutCheck
                        BZ      ME_GetEnvTemperature02fin
; check if DS1820 process finished before timeout
                        CALL    DS1820_StatusCheck
                        BZ      ME_GetEnvTemperature02fin       ; temperature conversion finished

                        BRA     ME_GetEnvTemperature02_Ret      ; continue to wait
ME_GetEnvTemperature02fin:
; timeout
                        CALL    DS1820_Stop
                BCF     AlarmFlags,_DoNotDisableInterrupts
; re-enable RX/TX interrupts
                        CALL    InitHW_SerialTX_RX
; check DS1820 result
                        BTFSS   Flag,_DS1820_TemperatureValid
                        BRA     ME_GetEnvTemperature02a
; Store temperature value (in Degrees)
; check sign
                        MOVF    DSSIGN,f
                        BCF     STATUS,C
                        BTFSS   STATUS,Z
                        BSF     STATUS,C
                        RRCF    DSMAG,w
                MOVFF   WREG,EnvTemperature

; Display temperature on terminal and place to [FSR1]
                        LFSR    FSR1,EnvTemperatureText
                        CALL    ConvertTemperatureToText
#if 0
                        MOVLW   'T'
                        CALL    QT_SendChar
                        MOVLW   'E'
                        CALL    QT_SendChar
                        MOVF    DSSIGN,w
                        CALL    DisplayHexValue
                        MOVF    DSMAG,W
                        CALL    DisplayHexValue
                        CALL    QT_DisplayCRLF
#endif
ME_GetEnvTemperature02a:
; change state
                        MOVLW   _ME_ReadCurrentTime01   ;_ME_PrepareNotToGetCallerID_01
                        RCALL   SetME_ProcessState
ME_GetEnvTemperature02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_ReadCurrentTime01:
; prepare where to go after
                        MOVLW   _ME_ReadCurrentTime02
                        MOVFF   WREG,ME_StateNext
; start process
                        MOVLW   _ME_GetTimeString01
                        BRA     SetME_ProcessState

;--------------------------------------------------------------------
ME_ReadCurrentTime02:
                        MOVLW   _ME_PrepareNotToGetCallerID_01
                        BRA     SetME_ProcessState

;--------------------------------------------------------------------
ME_PrepareNotToGetCallerID_01:
; Check if have Caller ID detection enabled
;;              BTFSS   Flag,_DisplayCallingPartyNumber
;;              BRA     ME_PrepareNotToGetCallerID_02c
; only then we need to disable it (to make it easier to detect RING) (?)
;;              BCF     Flag,_DisplayCallingPartyNumber

; Do not display telephone number of calling party (disable unsolicited messages)
                MOVLW   D'22'
                        CALL    SendCommandToME
                        BZ      ME_PrepareNotToGetCallerID01_Err
ME_PrepareNotToGetCallerID01_OK:
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_PrepareNotToGetCallerID_02
                        RCALL   SetME_ProcessState
; expected answer
                        CALL    ExpectOK_Init
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
                        BRA     ME_PrepareNotToGetCallerID01_Ret
ME_PrepareNotToGetCallerID01_Err:
                        MOVLW   _Me_Error02I
                        CALL    CriticalError
; continue anyway
                        BRA     ME_PrepareNotToGetCallerID01_OK
ME_PrepareNotToGetCallerID01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_PrepareNotToGetCallerID_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_PrepareNotToGetCallerID_02a          ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                CALL    ExpectOK
                BZ      ME_PrepareNotToGetCallerID_02c  ; if 'OK'
;                       BTFSC   STATUS,Z
;                       BSF     Flag,_Passed    ; string detected
ME_PrepareNotToGetCallerID_02a:
;                       BRA     ME_PrepareNotToGetCallerID_02r
ME_PrepareNotToGetCallerID_02r:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_PrepareNotToGetCallerID02_Ret        ; continue to wait
; timeout
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_PrepareNotToGetCallerID_02d
;                       BTFSC   Flag,_Passed    ; string detected
;                       BRA     ME_PrepareNotToGetCallerID_02c  ; success
; cannot deactivate Caller ID functionality
; continue anyway
; change state
ME_PrepareNotToGetCallerID_02c:         ; external entry 
                        MOVLW   _ME_CheckStatus01
ME_PrepareNotToGetCallerID_02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_PrepareNotToGetCallerID_02d:
                        CALL    NoME_Response
                        MOVLW   _ME_CheckIfAvail01
                        BRA     ME_PrepareNotToGetCallerID_02S
ME_PrepareNotToGetCallerID02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_PrepareToGetCallerID_01:
; Display telephone number of calling party (enable unsolicited messages)
                MOVLW   D'17'
                        CALL    SendCommandToME
                        BZ      ME_PrepareToGetCallerID_01_Err
ME_PrepareToGetCallerID_01_OK:
                        CALL    ME_SetWaitDataTimeoutShort
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_PrepareToGetCallerID_02
                        RCALL   SetME_ProcessState
; expected answer
                        CALL    ExpectOK_Init
;                       BCF     ME_Flags,_ME_AnswerOK
                        BCF     ME_Flags,_ResponseReceived
                        BRA     ME_PrepareToGetCallerID_01_Ret
ME_PrepareToGetCallerID_01_Err:
                        MOVLW   _Me_Error02J
                        CALL    CriticalError
; continue anyway
                        BRA     ME_PrepareToGetCallerID_01_OK
ME_PrepareToGetCallerID_01_Ret:
                        RETURN
;--------------------------------------------------------------------
SetME_ProcessState:
                        MOVWF   ME_ProcessState
                        RETURN
;--------------------------------------------------------------------
ME_PrepareToGetCallerID_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_PrepareToGetCallerID_02t             ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_PrepareToGetCallerID_02C
;                       BRA     ME_PrepareToGetCallerID_02t
ME_PrepareToGetCallerID_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_PrepareToGetCallerID_02_Ret  ; continue to wait
; timeout
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_PrepareToGetCallerID_02d
; cannot activate Caller ID functionality
; continue anyway
ME_PrepareToGetCallerID_02C:
; Set flag
;;                      BSF     Flag,_DisplayCallingPartyNumber

                        CALL    RingDetectInit
                        BCF     ME_Flags,_RingDetected

                        CALL    GetNumberOfCallingPartyInit
                        BCF     ME_Flags,_AnswerNeeded
                        CLRF    RingsCounter

                        BCF     ME_Flags,_ME_AnswerRing
                        CALL    ME_WaitRingTimeout
                        CALL    ME_ClearElapsedTime     ;&&&
; change state
                        MOVLW   _ME_RingDetect01
ME_PrepareToGetCallerID_02S:
                        GOTO    SetME_ProcessState
;                       GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       BRA     ME_PrepareToGetCallerID_02_Ret

ME_PrepareToGetCallerID_02d:
                        CALL    NoME_Response
                        MOVLW   _ME_CheckIfAvail01
                        BRA     ME_PrepareToGetCallerID_02S
;                       RCALL   SetME_ProcessState
;                       BRA     ME_PrepareToGetCallerID_02_Ret
ME_PrepareToGetCallerID_02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckStatus01:
; Query the telephone status
                MOVLW   D'09'
                        CALL    SendCommandToME
                        BTFSC   STATUS,Z
                        BRA     ME_CheckStatus01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; initialize
                        CALL    ExpectOK_Init
; expected answer
                CALL    RingDetectInit
                        MOVLW   _AnswerIncomingCall
                        CALL    ME_VerifyAnswerInit
                        BCF     ME_Flags,_ME_AnswerRing
                        BCF     ME_Flags,_ResponseReceived
; change state
                        MOVLW   _ME_CheckStatus02
                        RCALL   SetME_ProcessState
                        BRA     ME_CheckStatus01_Ret
ME_CheckStatus01_Err:
                        MOVLW   _Me_Error02K
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_CheckStatus01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckStatus02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_CheckStatus02t               ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    RingDetect
                        BTFSC   STATUS,Z
                        BSF     ME_Flags,_ME_AnswerRing ; RING detected
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     ME_Flags,_ME_AnswerRing ; status string detected
                CALL    ExpectOK
                BZ      ME_CheckStatus02_fin
                        BRA     ME_CheckStatus02t
ME_CheckStatus02_IC:
; Status is "Incoming call"
; change state
                        MOVLW   _ME_PrepareToGetCallerID_01
                        BRA     ME_CheckStatus02S
ME_CheckStatus02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckStatus02_Ret    ; continue to wait
; timeout
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckStatus02d
ME_CheckStatus02_fin:
; check if incoming ring detected
                        BTFSC   ME_Flags,_ME_AnswerRing
                        BRA     ME_CheckStatus02_IC
; continue anyway
; change state
                        MOVLW   _ME_SelectSMS_Storage01 ;
ME_CheckStatus02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_CheckStatus02d:
                        CALL    NoME_Response
                        MOVLW   _ME_CheckIfAvail01
                        BRA     ME_CheckStatus02S
ME_CheckStatus02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_RingDetect01:
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from ME
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_RingDetect01t                ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    GetNumberOfCallingParty
                        CALL    RingDetect
                        BZ      ME_RingDetect01b        ; ring detected
ME_RingDetect01t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_RingDetect01_Ret     ; continue to wait
; timeout
                MOVLW   _ConnectedToNetwork
                MOVWF   ME_LED_State

                        MOVLW   _ME_TerminateIncomingCall01
                        RCALL   SetME_ProcessState
                        BRA     ME_RingDetect01_Ret     ;_Ret
ME_RingDetect01b:
                BTFSC   ME_Flags,_RingDetected
                BRA     ME_RingDetect01b_Skip
; for testing only
;       MOVLW   '*'
;       CALL    QT_SendChar
                BSF     ME_Flags,_RingDetected
                INCF    RingsCounter,f
                MOVLW   _NumberOfRingsBeforeAnswer
                SUBWF   RingsCounter,w
                BTFSC   STATUS,C
                BSF     ME_Flags,_AnswerNeeded  ; RingsCounter>=
ME_RingDetect01b_Skip:

; change ME status LED
                MOVLW   _Ring
                MOVWF   ME_LED_State
; change state
#if 1
                        BTFSS   ME_Flags,_AnswerNeeded
                        BRA     ME_RingDetect01_C2
; print number if available
                BTFSS   ME_Flags,_CallingPartyIdentified
                BRA     ME_RingDetect01_Reject

                CALL    PrintCallingPartyNumber
                        CALL    VerifyCallingPartyNumber
                BCF     Flag,_Success
                BTFSC   STATUS,Z
                BSF     Flag,_Success   ; set flag if caller is verified OK

                MOVLW   '+'             ; if the caller is valid
                BTFSS   STATUS,Z
                MOVLW   '-'     ; unverified caller - reject
                CALL    QT_SendChar

                        MOVLW   _ME_PrepareToListen01           ; if the caller is valid
                        BTFSS   Flag,_Success
                        MOVLW   _ME_TerminateIncomingCall01     ; unverified caller - reject
                        BRA     ME_RingDetect01_Fin
ME_RingDetect01_Reject:
                        MOVLW   _ME_TerminateIncomingCall01     ; empty number string - reject
ME_RingDetect01_Fin:
                        RCALL   SetME_ProcessState
                        BRA     ME_CheckStatus02_Ret
ME_RingDetect01_C2:
                MOVLW   _Ring
                MOVWF   ME_LED_State
                        MOVLW   _ME_RingDetect02
                        RCALL   SetME_ProcessState
                        CALL    ME_RingLED_Timeout
                        CALL    ME_ClearElapsedTime
                        CALL    RingDetectInit
                BCF     ME_Flags,_RingDetected
                        BRA     ME_CheckStatus02_Ret
#endif
ME_RingDetect01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_RingDetect02:
; ring detection routine and getting the number of calling party
; waits for <CR><LF>RING<CR><LF> from ME
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_RingDetect02a                ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp

                        CALL    GetNumberOfCallingParty
                        CALL    RingDetect
                        BZ      ME_RingDetect02b        ; ring detected
ME_RingDetect02a:
                        BRA     ME_RingDetect02t
ME_RingDetect02b:
                BTFSC   ME_Flags,_RingDetected
                BRA     ME_RingDetect02b_Skip
; for testing only
        MOVLW   '*'
        CALL    QT_SendChar
                BSF     ME_Flags,_RingDetected
                INCF    RingsCounter,f
                MOVLW   _NumberOfRingsBeforeAnswer
                SUBWF   RingsCounter,w
                BTFSC   STATUS,C
                BSF     ME_Flags,_AnswerNeeded  ; RingsCounter>=
ME_RingDetect02b_Skip:
                CALL    RingDetectInit
ME_RingDetect02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_RingDetect02_Ret     ; continue to wait
; timeout
; change ME status LED
                MOVLW   _ConnectedToNetwork     ; $$$ change later
                MOVWF   ME_LED_State

                        CALL    RingDetectInit
                BCF     ME_Flags,_RingDetected
                        CALL    ME_WaitRingTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_RingDetect01
                        GOTO    SetME_ProcessState
;                       GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_RingDetect02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_PrepareToListen01:
; Prepare to listen (anwser incoming call)
                MOVLW   D'46'
                        CALL    SendCommandToME
                        BZ      ME_PrepareToListen01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_PrepareToListen02
                        RCALL   SetME_ProcessState
; expected answer
                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ME_AnswerOK
                        BRA     ME_PrepareToListen01_Ret
ME_PrepareToListen01_Err:
                        MOVLW   _Me_Error03B
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState
ME_PrepareToListen01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_PrepareToListen02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_PrepareToListen02t   ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp

                        CALL    ExpectOK
                        BZ      ME_PrepareToListen02_OK
                        BRA     ME_PrepareToListen02t
ME_PrepareToListen02_OK:
; set incoming call duration restriction
                        CALL    InitInCallLength
; change state
                        MOVLW   _ME_CheckListenStatus01 ;
ME_PrepareToListen02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_PrepareToListen02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_PrepareToListen02_Ret        ; continue to wait
; timeout
; answer is not OK
; change state
                        MOVLW   _ME_TerminateIncomingCall01     ;
                        BRA     ME_PrepareToListen02S
;                       RCALL   SetME_ProcessState
ME_PrepareToListen02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckListenStatus01:
; Query the telephone status (AT+CPAS)
                MOVLW   D'09'
                        CALL    SendCommandToME
                        BZ      ME_CheckListenStatus01_Err

                        CALL    ME_SetWaitCallStatusTimeout     ; about 1 sec
                        CALL    ME_ClearElapsedTime
; expected answer
                        MOVLW   _CallInProgress
                        CALL    ME_VerifyAnswerInit
                        BCF     ME_Flags,_ResponseReceived
                        BCF     ME_Flags,_ME_AnswerOK           ; clear detection flag
                        CALL    ExpectOK_Init
; change state
                        MOVLW   _ME_CheckListenStatus02
                        CALL    SetME_ProcessState
                        BRA     ME_CheckListenStatus01_Ret
ME_CheckListenStatus01_Err:
                        MOVLW   _Me_Error03C
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        RCALL   SetME_ProcessState      ;
ME_CheckListenStatus01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckListenStatus02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_CheckListenStatus02t         ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     ME_Flags,_ME_AnswerOK   ; status string detected
;               CALL    ExpectOK
;               BZ      ME_CheckListenStatus02fin
                        BRA     ME_CheckListenStatus02t
; call in progress
ME_CheckListenStatus02_OK:
; limit listen time duration
                        CALL    DecCallLength
                        BZ      ME_CheckListenStatus02_Term             ; disconnect the listener
; change state
                        MOVLW   _ME_CheckListenStatus01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_CheckListenStatus02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckListenStatus02_Ret      ; continue to wait
; timeout
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckListenStatus02d
ME_CheckListenStatus02fin:
; check if call in progress
                        BTFSC   ME_Flags,_ME_AnswerOK
                        BRA     ME_CheckListenStatus02_OK
ME_CheckListenStatus02_Term:
; change state
                        MOVLW   _ME_TerminateIncomingCall01     ;
ME_CheckListenStatus02S:
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       CALL    SetME_ProcessState
;                       BRA     ME_CheckListenStatus02_Ret
ME_CheckListenStatus02d:
; if no answer from ME
; try to terminate call anyway
                        BRA     ME_CheckListenStatus02_Term
ME_CheckListenStatus02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_TerminateIncomingCall01:
; Terminate call
                MOVLW   D'16'
                        CALL    SendCommandToME
                        BZ      ME_TerminateIncomingCall01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ME_AnswerOK
; change state
                        MOVLW   _ME_TerminateIncomingCall02
                        BRA     ME_TerminateIncomingCall01_C
ME_TerminateIncomingCall01_Err:
                        MOVLW   _Me_Error02L
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
ME_TerminateIncomingCall01_C:
                        CALL    SetME_ProcessState
ME_TerminateIncomingCall01_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_TerminateIncomingCall02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_TerminateIncomingCall02t     ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_TerminateIncomingCall02_OK
                        BRA     ME_TerminateIncomingCall02t
ME_TerminateIncomingCall02_OK:
; change state
                        MOVLW   _ME_SelectSMS_Storage01 ;
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
;                       BRA     ME_TerminateIncomingCall02_Ret
ME_TerminateIncomingCall02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_TerminateIncomingCall02_Ret  ; continue to wait
; timeout
; go there anyway
                        BRA     ME_TerminateIncomingCall02_OK
ME_TerminateIncomingCall02_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_SelectSMS_Storage01:
                        MOVLW   0x00    ; "ME"
                        SUBWF   SMS_StorageSelector,w
                        BZ      ME_SelectSMS_Storage01_ME
                        MOVLW   0x01    ; "SM"
                        SUBWF   SMS_StorageSelector,w
                        BZ      ME_SelectSMS_Storage01_SM
; unexpected condition
                        MOVLW   _SMS_StorageValueOutOfRange
                        GOTO    CriticalErrorReboot
ME_SelectSMS_Storage01_SM:
                        MOVLW   D'30'
                        BRA     ME_SelectSMS_Storage01C
ME_SelectSMS_Storage01_ME:
                        MOVLW   D'48'
ME_SelectSMS_Storage01C:
                        CALL    SendCommandToME
                        BZ      ME_SelectSMS_Storage01_Err
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        CALL    ExpectOK_Init
;                       BCF     ME_Flags,_ME_AnswerOK
; change state
                        MOVLW   _ME_SelectSMS_Storage02
                        RCALL   SetME_ProcessState
                        BRA     ME_SelectSMS_Storage01_Ret
ME_SelectSMS_Storage01_Err:
                        MOVLW   _Me_Error02L    ; $$$
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        CALL    SetME_ProcessState
ME_SelectSMS_Storage01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SelectSMS_Storage02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_SelectSMS_Storage02t ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_SelectSMS_Storage02_OK
                        BRA     ME_SelectSMS_Storage02t
ME_SelectSMS_Storage02_OK:
; change state
                        MOVLW   _ME_CheckIncomingSMS_01 ; $$$
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       RCALL   SetME_ProcessState
;                       BRA     ME_SelectSMS_Storage02_Ret
ME_SelectSMS_Storage02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_SelectSMS_Storage02_Ret      ; continue to wait
; timeout
; go there anyway
                        BRA     ME_SelectSMS_Storage02_OK
ME_SelectSMS_Storage02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckIncomingSMS_01:
; W: AT+CPMS?<CR>
; R: +CPMS: <mem1>,<used1>,<total1>,<mem2>,<used2>,<total2>,<mem3>,<used3>,<total3>
                MOVLW   D'29'
                        CALL    SendCommandToME
                        BZ      ME_CheckIncomingSMS_01_Err
ME_CheckIncomingSMS_01_OK:
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_CheckIncomingSMS_02
                        RCALL   SetME_ProcessState

                        CALL    ME_ParseSMS_StorageInit
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
                        CALL    ExpectOK_Init
                        BRA     ME_CheckIncomingSMS_01_Ret
ME_CheckIncomingSMS_01_Err:
                        MOVLW   _Me_Error02Q    ; $$$
                        CALL    CriticalError
; continue anyway
                        BRA     ME_CheckIncomingSMS_01_OK
ME_CheckIncomingSMS_01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckIncomingSMS_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX
                        CALL    RX_QueueStatus
                        BZ      ME_CheckIncomingSMS_02t         ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_ParseSMS_Storage
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed    ; success
                CALL    ExpectOK
                BZ      ME_CheckIncomingSMS_02_Fin      ; 'OK' detected
ME_CheckIncomingSMS_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckIncomingSMS_02_Ret      ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckIncomingSMS_02_No
ME_CheckIncomingSMS_02_Fin:
                        BTFSS   Flag,_Passed
                        BRA     ME_CheckIncomingSMS_02_Err
; set next available SMS storage
                        CALL    SMS_StorageSelectorNext
; read necessary parameters:
                        MOVF    SMSS_Mem1_Used,w
                        MOVWF   NumberOfSMS_Used
                        MOVF    SMSS_Mem1_Total,w
                        MOVWF   NumberOfSMS_Total
; check if 'used'>0, which means that there are messages to read
                        MOVF    NumberOfSMS_Used,f
                        BNZ     ME_CheckIncomingSMS_02_Next
; no messages to read, skip reading procedure
                        MOVLW   _ME_ReadCurrentTime20
                        GOTO    SetME_ProcessState
                        BRA     ME_CheckIncomingSMS_02_Ret
ME_CheckIncomingSMS_02_Next:
; init variables
                        MOVLW   0x01
                        MOVWF   SMS_ReadIndex
                        MOVLW   _ME_ReadSMS_01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
;                       BRA     ME_CheckIncomingSMS_02_Ret
ME_CheckIncomingSMS_02_Err:
; set 'default' parameters
                        CLRF    NumberOfSMS_Used
                        CLRF    NumberOfSMS_Total
                        BRA     ME_CheckIncomingSMS_02_Next
ME_CheckIncomingSMS_02_No:
                        CALL    NoME_Response
ME_CheckIncomingSMS_02_Ret:
                        RETURN

;--------------------------------------------------------------------
; in: SMS_ReadIndex: 0x01..NumberOfSMS_Total
; out: zero flag is set if error
SendSMS_ReadIndex:
                MOVF    SMS_ReadIndex,w
                BZ      SendSMS_IndexError
; send current SMS index (in decimal)
        CLRF    BinH
        MOVF    SMS_ReadIndex,w
        MOVWF   BinL
        CALL    Bin2BCD ; result is: bcd1, bcd2, bcd3 (MSB to LSB)
                BCF     Flag,_Passed
; check range
        MOVF    bcd1,f
        BNZ     SendSMS_IndexError
        MOVLW   0xF0
        ANDWF   bcd2,w
        BNZ     SendSMS_IndexError
        MOVLW   0x0F
        ANDWF   bcd2,w
        BZ      SendSMS_ReadIndexSkip01
                BSF     Flag,_Passed
        CALL    ConvertDigitToChar
        BZ      SendSMS_IndexError
        CALL    PutByteToTX_Queue
        BZ      SendSMS_IndexError
SendSMS_ReadIndexSkip01:
        SWAPF   bcd3,w
        ANDLW   0x0F
                BTFSS   Flag,_Passed    ; set if leading non-zero was detected before
                BZ      SendSMS_ReadIndexSkip02
        CALL    ConvertDigitToChar
        BZ      SendSMS_IndexError
        CALL    PutByteToTX_Queue
        BZ      SendSMS_IndexError
SendSMS_ReadIndexSkip02:
        MOVF    bcd3,w
        ANDLW   0x0F
        CALL    ConvertDigitToChar
        BZ      SendSMS_IndexError
        CALL    PutByteToTX_Queue
        BZ      SendSMS_IndexError
#if 0
                MOVLW   D'10'+1
                SUBWF   SMS_ReadIndex,w
                BC      SendSMS_IndexError      ; >=(D'10'+1)
; check if '10'
                MOVLW   D'10'
                SUBWF   SMS_ReadIndex,w
                BZ      SendSMS_Index01
; send <index> (single char)
                MOVLW   '0'
                ADDWF   SMS_ReadIndex,w
                CALL    PutByteToTX_Queue
                BZ      SendSMS_IndexError
                BRA     SendSMS_IndexOk
; send '1','0'
SendSMS_Index01:
                MOVLW   '1'
                CALL    PutByteToTX_Queue
                BZ      SendSMS_IndexError
                MOVLW   '0'
                CALL    PutByteToTX_Queue
                BZ      SendSMS_IndexError
SendSMS_IndexOk:
#endif
                BCF     STATUS,Z
                RETURN
SendSMS_IndexError:
                BSF     STATUS,Z
                RETLW   0x00
;--------------------------------------------------------------------
ME_ReadSMS_01:
; Read in an SMS
; AT+CMGR=<index>
                MOVLW   D'38'
                CALL    SendCommandToME
                BZ      ME_ReadSMS_01_Err
; send index
                RCALL   SendSMS_ReadIndex
                BZ      ME_ReadSMS_01_Err
; send <CR>
                MOVLW   CR
                CALL    PutByteToTX_Queue
                BZ      ME_ReadSMS_01_Err


; initialize
                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ME_AnswerOK

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime

                        CALL    ParseReadSMS_ResponseInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
; change state
                        MOVLW   _ME_ReadSMS_02
                        RCALL   SetME_ProcessState
                        BRA     ME_ReadSMS_01_Ret
ME_ReadSMS_01_Err:
                        MOVLW   _Me_Error02R
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
ME_ReadSMS_01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_ReadSMS_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_ReadSMS_02t          ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ParseReadSMS_Response
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed    ; SMS detected (non-zero length)

                        CALL    ExpectOK
                BZ      ME_ReadSMS_02_OK
                        BRA     ME_ReadSMS_02t
ME_ReadSMS_02_Nothing:
                        CALL    NoME_Response
                        BRA     ME_ReadSMS_02_Ret
ME_ReadSMS_02_OK:
; verify length
                MOVF    SMS_Length,w
                BNZ     ME_ReadSMS_02_OKa
; Current SMS is empty
                GOTO    ME_DeleteIncomingSMS_03_OK
ME_ReadSMS_02_OKa:
; current SMS is not empty
; change state
        CALL    PrintSMSC_Number
        CALL    PDU_Decode
        BZ      ME_ReadSMS_02_OK1       ; unsuccessful decoding - delete SMS
; print details if successful SMS decoding
        CALL    PrintSenderNumber
        CALL    PrintSMS_Text
; check if source of SMS-command is the number from EEPROM
                CALL    VerifySenderNumber
                MOVLW   _ME_DecodeIncomingSMS_01        ; authorized source number
                BTFSS   STATUS,Z
                MOVLW   _ME_DeleteIncomingSMS_01        ; not authorized source number
                RCALL   SetME_ProcessState
                        BRA     ME_ReadSMS_02_Ret
; unsuccessful SMS decoding
ME_ReadSMS_02_OK1:
;       CALL    PrintSMS_Text
                        MOVLW   _ME_DeleteIncomingSMS_01
                        GOTO    SetME_ProcessState
ME_ReadSMS_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_ReadSMS_02_Ret       ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_ReadSMS_02_Nothing
        CALL    PrintPDU_DataBuffer
                        BTFSC   Flag,_Passed
                        BRA     ME_ReadSMS_02_OK
; zero-length SMS (???)
; change state
                        MOVLW   _ME_DeleteIncomingSMS_01
                        RCALL   SetME_ProcessState
ME_ReadSMS_02_Ret:
                        RETURN

;--------------------------------------------------------------------
; Verify CallingPartyNumber
; in: CallingPartyNumberBuffer
; ==any number (if ListenerNumber ='*')
; ==ReportNumber (from EEPROM) - both are zero-terminated strings
; ==ListenerNumber (from EEPROM) - both are zero-terminated strings
; out: zero flag is set if compare successful
VerifyCallingPartyNumber:
; check for any allowed listener number ('*')
                        MOVLW   HIGH    _EEe_ListenNumber
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ListenNumber
                        MOVWF   EE_AddressL
                        CALL    ExtEE_Read
                        SUBLW   '*'
                        BZ      VerifyCallingPartyNumberOk      ; zero flag is set if OK
; compare calling number with ReportNumber1,2,3
                        LFSR    FSR1,CallingPartyNumberBuffer
                        RCALL   VerifySenderNumber0E
                        BZ      VerifyCallingPartyNumberOk
; compare calling number with ListenNumber
                        LFSR    FSR1,CallingPartyNumberBuffer
                        MOVLW   HIGH    _EEe_ListenNumber
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ListenNumber
                        MOVWF   EE_AddressL
                        RCALL   VerifySenderNumber01
; out: zero flag is set if compare successful
                        RETURN
VerifyCallingPartyNumberOk:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; Verify if SMS_SenderNumber is equal one of ReportNumber1,2,3 (from EEPROM) - both are zero-terminated strings
; out: zero flag is set if compare successful
VerifySenderNumber:
                        LFSR    FSR1,SMS_SenderNumber
VerifySenderNumber0E:
                        RCALL   KeepFSR1
; 1 
                        MOVLW   HIGH    _EEi_ReportNumber1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber1
                        MOVWF   EE_AddressL
                        RCALL   VerifySenderNumber01
                        BZ      VerifySenderNumberRetOk
; 2
                        RCALL   RestoreFSR1
                        MOVLW   HIGH    _EEi_ReportNumber2
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber2
                        MOVWF   EE_AddressL
                        RCALL   VerifySenderNumber01
                        BZ      VerifySenderNumberRetOk
; 3
                        RCALL   RestoreFSR1
                        MOVLW   HIGH    _EEi_ReportNumber3
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber3
                        MOVWF   EE_AddressL
                        RCALL   VerifySenderNumber01
                        BZ      VerifySenderNumberRetOk
                        BRA     VerifySenderNumberRetNone
VerifySenderNumber01:
                        CALL    IntEE_Read
                        SUBWF   INDF1,w
                        BNZ     VerifySenderNumberRetNone
                        MOVF    INDF1,w
                        BZ      VerifySenderNumberRetOk         ; finished OK
; compare next char
                        MOVF    POSTINC1,w      ; dummy read
                        CALL    IncEE_Address
                        BRA     VerifySenderNumber01
VerifySenderNumberRetOk:
                        BSF     STATUS,Z
                        RETLW   0x00
VerifySenderNumberRetNone:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
KeepFSR1:
                        MOVFF   FSR1H,PDU_DecKeepFSR2H
                        MOVFF   FSR1L,PDU_DecKeepFSR2L
                        RETURN
;--------------------------------------------------------------------
RestoreFSR1:
                        MOVFF   PDU_DecKeepFSR2H,FSR1H
                        MOVFF   PDU_DecKeepFSR2L,FSR1L
                        RETURN
;--------------------------------------------------------------------
; copies ReportNumber1 to SMS_SenderNumber buffer
CopyReportNumber1_ToDA:
                        LFSR    FSR1,SMS_SenderNumber

                        MOVLW   HIGH    _EEi_ReportNumber1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber1
                        MOVWF   EE_AddressL
CopyReportNumber1_ToDA01:
                        CALL    IntEE_Read
                        MOVWF   POSTINC1
                        MOVF    WREG,w
                        BZ      CopyReportNumber1_ToDA_Fin
                        CALL    IncEE_Address
                        BRA     CopyReportNumber1_ToDA01
CopyReportNumber1_ToDA_Fin:
                        RETURN
;--------------------------------------------------------------------
ME_DecodeIncomingSMS_01:
                BCF     Flag,_Exit

                LFSR    FSR1,SMS_MessageData
;ME_DecodeIncomingSMS_01nxt:
                CALL    ChkActivateOutput0
                BNZ     ME_DecodeIncomingSMS_01a_n1
; enable Out0
                        BSF     LATC,_Out0
;;              BTFSS   Flag,_Exit
;;              BRA     ME_DecodeIncomingSMS_01nxt
                BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01a_n1:
                LFSR    FSR1,SMS_MessageData
                CALL    ChkActivateOutput1
                BNZ     ME_DecodeIncomingSMS_01a_n2
; enable Out1
                        BSF     LATC,_Out1
;;              BTFSS   Flag,_Exit
;;              BRA     ME_DecodeIncomingSMS_01nxt
                BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01a_n2:
                LFSR    FSR1,SMS_MessageData
                CALL    ChkActivateOutput2
                BNZ     ME_DecodeIncomingSMS_01a_n
; enable Out2
                        BSF     LATC,_Out2
;;              BTFSS   Flag,_Exit
;;              BRA     ME_DecodeIncomingSMS_01nxt
                BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01a_n:
                LFSR    FSR1,SMS_MessageData
                CALL    ChkDeactivateOutput0
                BNZ     ME_DecodeIncomingSMS_01b_n1
; disable Out0
                        BCF     LATC,_Out0
;;              BTFSS   Flag,_Exit
;;              BRA     ME_DecodeIncomingSMS_01nxt
                BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01b_n1:
                LFSR    FSR1,SMS_MessageData
                CALL    ChkDeactivateOutput1
                BNZ     ME_DecodeIncomingSMS_01b_n2
; disable Out1
                        BCF     LATC,_Out1
;;              BTFSS   Flag,_Exit
;;              BRA     ME_DecodeIncomingSMS_01nxt
                BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01b_n2:
                LFSR    FSR1,SMS_MessageData
                CALL    ChkDeactivateOutput2
                BNZ     ME_DecodeIncomingSMS_01b_n
; disable Out2
                        BCF     LATC,_Out2
;;              BTFSS   Flag,_Exit
;;              BRA     ME_DecodeIncomingSMS_01nxt
                BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01b_n:
; check for "STATUS"
                LFSR    FSR1,SMS_MessageData
                CALL    ChkStatus
                BNZ     ME_DecodeIncomingSMS_01c_n
; "STATUS" detected
; set retry counter
                MOVLW   0x03
                MOVFF   WREG,SMS_SendAttemptsCounter
; change state
                        MOVLW   _ME_SendStatusSMS_01
                        RCALL   SetME_ProcessState
                        BRA     ME_DecodeIncomingSMS_Ret
ME_DecodeIncomingSMS_01c_n:
; check for "Arm"
                        LFSR    FSR1,SMS_MessageData
                        CALL    ChkArm
                        BNZ     ME_DecodeIncomingSMS_01d_n
; "Arm" detected
; modify USER process
                        CALL    USER_PrepareToArm
                        BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01d_n:
; check for "Disarm"
                        LFSR    FSR1,SMS_MessageData
                        CALL    ChkDisarm
                        BNZ     ME_DecodeIncomingSMS_01e_n
; "Disarm" detected
; modify USER process
                        CALL    USER_PrepareToDisarm
                        BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01e_n:
                        LFSR    FSR1,SMS_MessageData
                        CALL    ChkClear
                        BNZ     ME_DecodeIncomingSMS_01f_n
; "Clear" detected
; modify USER process
                        CALL    USER_PrepareToClear
                        BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01f_n:
                        LFSR    FSR1,SMS_MessageData
                        CALL    ChkDisable
                        BNZ     ME_DecodeIncomingSMS_01g_n
; "Disable" detected
; set flag to disable all messages
                        BSF     ME_Flags,_DoNotSendSMS
; set flag _DoNotSendSMS
                        MOVLW   HIGH    _EEe_DoNotSendSMS
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DoNotSendSMS
                        MOVWF   EE_AddressL
                        MOVLW   0xFF
                        CALL    ExtEE_Write
                        BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01g_n:
                        LFSR    FSR1,SMS_MessageData
                        CALL    ChkEnable
                        BNZ     ME_DecodeIncomingSMS_01h_n
; "Enable" detected
; clear flag to Enable all messages
                        BCF     ME_Flags,_DoNotSendSMS
; clear flag _DoNotSendSMS
                        MOVLW   HIGH    _EEe_DoNotSendSMS
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DoNotSendSMS
                        MOVWF   EE_AddressL
                        MOVLW   0x00
                        CALL    ExtEE_Write
                        BRA     ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01h_n:
; try to decode next command
; $$$
; change state
ME_DecodeIncomingSMS_01_Exit:
                        MOVLW   _ME_DecodeIncomingSMS_02
                        RCALL   SetME_ProcessState
ME_DecodeIncomingSMS_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_DecodeIncomingSMS_02:
                        MOVLW   _ME_DeleteIncomingSMS_01
                        BRA     SetME_ProcessState
;                       RETURN
;--------------------------------------------------------------------
; in: ME_StateNext
; out: ME_TimeString (zero-terminated)
ME_GetTimeString01:
; Get time string from ME:
; AT+CCLK?<CR>
                MOVLW   D'44'
                        CALL    SendCommandToME
                        BZ      ME_GetTimeString01_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; parse answer
                        CALL    ParseTimeStringInit
                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ME_GetTimeString02
                        GOTO    SetME_ProcessState
ME_GetTimeString01_Err:
                        MOVLW   _Me_Error02A1
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
ME_GetTimeString01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_GetTimeString02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_GetTimeString02t     ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                CALL    ParseTimeString
                BTFSC   STATUS,Z
                BSF     Flag,_Passed    ; got time string
                        CALL    ExpectOK
                        BZ      ME_GetTimeString02fin   ; got 'OK'
;                       BRA     ME_GetTimeString02t
ME_GetTimeString02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_GetTimeString02_Ret  ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_GetTimeString02_Nothing
                        CALL    NoME_Response
                        BRA     ME_GetTimeString02_Ret
ME_GetTimeString02fin:
                        BTFSS   Flag,_Passed
                        BRA     ME_GetTimeString02none
; print time string if success
                        CALL    PrintTimeString
ME_GetTimeString02none:
; return to the specified state
                        MOVFF   ME_StateNext,WREG
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
ME_GetTimeString02_Nothing:
; no response
                        BRA     ME_GetTimeString02fin   ; go there anyway
;                       MOVLW   _ME_CheckAT_01
;                       GOTO    SetME_ProcessState
ME_GetTimeString02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SendStatusSMS_01:
; give up if necessary
        MOVFF   SMS_SendAttemptsCounter,WREG
        IORLW   0x00
        BZ      ME_SendStatusSMS_01_Exit
        DECF    WREG,f
        MOVFF   WREG,SMS_SendAttemptsCounter

; prepare where to go after
                        MOVLW   _ME_SendStatusSMS_01A
                        MOVFF   WREG,ME_StateNext
; start process
                        MOVLW   _ME_GetTimeString01
                        GOTO    SetME_ProcessState
ME_SendStatusSMS_01_Exit:
                MOVLW   _ME_DeleteIncomingSMS_01
                        GOTO    SetME_ProcessState

;--------------------------------------------------------------------
ME_SendStatusSMS_01A:
; remember ME_Flags,_DoNotSendSMS flag state
                BSF     Flag1,_Keep
                BTFSS   ME_Flags,_DoNotSendSMS
                BCF     Flag1,_Keep
; TEMPORARILY ALLOW SENDING "STATUS" SMS
                BCF     ME_Flags,_DoNotSendSMS
; prepare SMS text
                CALL    PrepareStatusSMS_Text
; 
; prepare where to go after
                MOVLW   _ME_SendStatusSMS_01B
                MOVFF   WREG,ME_StateNext
; set destination number to Sender number
; (do nothing as we already have it in SMS_SenderNumber buffer)
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
ME_SendStatusSMS_01A_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SendStatusSMS_01B:
; restore ME_Flags,_DoNotSendSMS flag state
                BSF     ME_Flags,_DoNotSendSMS
                BTFSS   Flag1,_Keep
                BCF     ME_Flags,_DoNotSendSMS
#if 0
; verify send result
                        BTFSC   AlarmFlags,_SMS_SentOK
                        BRA     ME_SendStatusSMS_01Ba
; retry sending SMS
                        MOVLW   _ME_SendStatusSMS_01
                        GOTO    SetME_ProcessState
ME_SendStatusSMS_01Ba:
#endif
                        MOVLW   _ME_DeleteIncomingSMS_01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
; Send an SMS as defined in _NumberOfAttemptsToSendSMS
; in: SMS_MessageData - zero-terminated string
; out: AlarmFlags,_SMS_SentOK
; mod: ME_StateNext
ME_SendSMS_00S:
                        MOVFF   ME_StateNext,SMS_KeepState
; initialize retry counter
                        MOVLW   _NumberOfAttemptsToSendSMS
                        MOVWF   NumberOfAttemptsToSendSMS
; prepare where to go after
                        MOVLW   _ME_SendSMS_00L
                        MOVFF   WREG,ME_StateNext
; start send process
                        MOVLW   _ME_SendSMS_01
                        CALL    SetME_ProcessState
                        RETURN
;--------------------------------------------------------------------
ME_SendSMS_00L:
; verify send result
                        BTFSC   AlarmFlags,_SMS_SentOK
                        BRA     ME_SendSMS_00L_OK
; retry sending SMS if still have attempts remaining
                        MOVF    NumberOfAttemptsToSendSMS,f
                        BZ      ME_SendSMS_00L_Fail
; prepare where to go after (this loop)
                        MOVLW   _ME_SendSMS_00L
                        MOVFF   WREG,ME_StateNext
; start send process again
                        MOVLW   _ME_SendSMS_01
                        CALL    SetME_ProcessState
                        BRA     ME_SendSMS_00L_Ret
; SMS sent successfully
ME_SendSMS_00L_OK:
;                       BSF     AlarmFlags,_SMS_SentOK
                        BRA     ME_SendSMS_00L_Fin
ME_SendSMS_00L_Fail:
;                       BCF     AlarmFlags,_SMS_SentOK
                        BRA     ME_SendSMS_00L_Fin
ME_SendSMS_00L_Ret:
                        RETURN
; return to specified state
ME_SendSMS_00L_Fin:
                        MOVFF   SMS_KeepState,WREG
                        CALL    SetME_ProcessState
                        RETURN
;--------------------------------------------------------------------
; sends SMS
; in: SMS_MessageData - message text
; in: ME_StateNext - where to return on exit
; out: AlarmFlags,_SMS_SentOK
ME_SendSMS_01:
#if 1
; TEST -works OK
; print outgoing message text
                CALL    PrintSMS_Text
#endif
#if 1
; for debugging purposes
                BTFSS   ME_Flags,_DoNotSendSMS
                BRA     ME_SendSMS_01a
                BSF     AlarmFlags,_SMS_SentOK
                GOTO    ME_SendSMS_Exit
ME_SendSMS_01a:
#endif
                        BCF     AlarmFlags,_SMS_SentOK
                        CALL    SendSMS_Command
                        BZ      ME_SendSMS_01_Err

                        CALL    ME_WaitSMS_CMD_PromptTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        MOVLW   _AnswerPrompt
                        CALL    ME_VerifyAnswerInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived
; change state
                        MOVLW   _ME_SendSMS_02
                        GOTO    SetME_ProcessState
ME_SendSMS_ExitErr:
                        BCF     AlarmFlags,_SMS_SentOK
                        BRA     ME_SendSMS_Exit
ME_SendSMS_Exit:
                        MOVFF   ME_StateNext,WREG
                        GOTO    SetME_ProcessState
ME_SendSMS_01_Err:
                        MOVLW   _Me_Error02V
                        CALL    CriticalErrorNQT
                BRA     ME_SendSMS_ExitErr
;;                      MOVLW   _ME_CheckIfAvail01
;;                      GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_SendSMS_02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_SendSMS_02t          ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BZ      ME_SendSMS_02_GotPrompt
                BRA     ME_SendSMS_02t
ME_SendSMS_02_GotPrompt:
; prompt '>' detected
; change state
                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
                        MOVLW   _ME_SendSMS_03  
                        GOTO    SetME_ProcessState      ;
ME_SendSMS_02_Nothing:
; no ME response
                        GOTO    ME_SendSMS_ExitErr
ME_SendSMS_02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_SendSMS_02_Ret       ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_SendSMS_02_Nothing
; unsuccessful sending
                        BRA     ME_SendSMS_ExitErr
ME_SendSMS_02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SendSMS_03:
; prepare SMS header
                        CALL    SendSMS_Header
                        BZ      ME_SendSMS_03_Err

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_SendSMS_03A
                        GOTO    SetME_ProcessState      ;
ME_SendSMS_03_Err:
                        MOVLW   _Me_Error02W
                        CALL    CriticalErrorNQT
                        GOTO    ME_SendSMS_ExitErr
ME_SendSMS_03_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SendSMS_03A:
; send user data portion portion of data
                        CALL    SendSMS_UserData
                        BZ      ME_SendSMS_03A_Err
; expected answer
                        MOVLW   _AnswerCMGS
                        CALL    ME_VerifyAnswerInit
                        BCF     Flag,_Passed
                        BCF     ME_Flags,_ResponseReceived

                        CALL    ExpectOK_Init
                        CALL    ME_WaitSMS_OK_ResponseTimeout
                        CALL    ME_ClearElapsedTime
                        MOVLW   _ME_SendSMS_04
                        GOTO    SetME_ProcessState
ME_SendSMS_03A_Err:
                        MOVLW   _Me_Error02A2
                        CALL    CriticalErrorNQT
                        GOTO    ME_SendSMS_ExitErr
ME_SendSMS_03A_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_SendSMS_04:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_SendSMS_04t          ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
                        CALL    ExpectOK
                        BZ      ME_SendSMS_04_Ok
                        BRA     ME_SendSMS_04t
ME_SendSMS_04_Ok:
; got answer 'OK'
                BTFSS   Flag,_Passed
                BRA     ME_SendSMS_04_Other             ; unsuccessful sending
                        BSF     AlarmFlags,_SMS_SentOK  ; success

                CALL    ME_SetSMS_SendingTimeout
                CALL    ME_ClearElapsedTime
                        MOVLW   _ME_SendSMS_04W
                        CALL    SetME_ProcessState      ;
                        BRA     ME_SendSMS_04_Ret
ME_SendSMS_04_Nothing:
                        CALL    NoME_Response
                        BRA     ME_SendSMS_04_Ret
ME_SendSMS_04t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_SendSMS_04_Ret       ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_SendSMS_04_Nothing
ME_SendSMS_04_Other:
; unsuccessful sending
                        BCF     AlarmFlags,_SMS_SentOK
                        GOTO    ME_SendSMS_ExitErr
ME_SendSMS_04_Ret:
                        RETURN

;--------------------------------------------------------------------
ME_SendSMS_04W:
; wait idle here
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_SendSMS_04Wt         ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        BRA     ME_SendSMS_04Wt
ME_SendSMS_04Wt:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_SendSMS_04W_Ret      ; continue to wait
; timeout
                        GOTO    ME_SendSMS_Exit
ME_SendSMS_04W_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_DeleteIncomingSMS_01:
                        MOVLW   _ME_DeleteIncomingSMS_02
                        GOTO    SetME_ProcessState

;--------------------------------------------------------------------
ME_DeleteIncomingSMS_02:
; Delete an SMS
; AT+CMGD=<index>
; Prepare SMS index (1..10)
                MOVLW   D'42'
                CALL    SendCommandToME
                BZ      ME_DeleteIncomingSMS_02_Err
; send index
                CALL    SendSMS_ReadIndex
                BZ      ME_DeleteIncomingSMS_02_Err
; send <CR>
                MOVLW   CR
                CALL    PutByteToTX_Queue
                BZ      ME_DeleteIncomingSMS_02_Err


                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
; change state
                        MOVLW   _ME_DeleteIncomingSMS_03
                        GOTO    SetME_ProcessState
ME_DeleteIncomingSMS_02_Err:
                        MOVLW   _Me_Error02X
                        CALL    CriticalError
ME_DeleteIncomingSMS_02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_DeleteIncomingSMS_03:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_DeleteIncomingSMS_03t                ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_DeleteIncomingSMS_03_OK
                        BRA     ME_DeleteIncomingSMS_03t
ME_DeleteIncomingSMS_03_Nothing:
                        GOTO    NoME_Response
; also external entry
ME_DeleteIncomingSMS_03_OK:
; increment SMS index. if index>max then finish
                INCF    SMS_ReadIndex,f
                MOVF    SMS_ReadIndex,w
                SUBWF   NumberOfSMS_Total,w     ;       D'10'
                MOVLW   0x01
                BTFSS   STATUS,C
                MOVWF   SMS_ReadIndex
                BRA     ME_DeleteIncomingSMS_03_Fin

ME_DeleteIncomingSMS_03t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_DeleteIncomingSMS_03_Ret     ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_DeleteIncomingSMS_03_Nothing

;                       BTFSC   Flag,_Passed
;                       BRA     ME_DeleteIncomingSMS_03_OK
; other condition
ME_DeleteIncomingSMS_03_Fin:
; change state
                        MOVLW   0x01
                        SUBWF   SMS_ReadIndex,w

                        MOVLW   _ME_ReadSMS_01          ; 
                        BTFSC   STATUS,Z
                        MOVLW   _ME_ReadCurrentTime20   ;
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
ME_DeleteIncomingSMS_03_Ret:

                        RETURN
;--------------------------------------------------------------------
ME_ReadCurrentTime20:
; prepare where to go after
                        MOVLW   _ME_Sensor0_Monitor     ;
                        MOVFF   WREG,ME_StateNext
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_Sensor0_Monitor:
; check if this sensor disabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor0_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      ME_Sensor0_Monitor20    ; no further checking

; check if we need to send an alarm SMS for this sensor
                MOVLB   (AlarmMessageFlags>>8)
                        MOVLW   (1<<_ActivateAlarmSMS0)
                        ANDWF   AlarmMessageFlags,w,BANKED
                MOVLB   0x00
                        BZ      ME_Sensor0_Monitor20    ; no further checking
; check if we already sent an SMS
                MOVLB   (AlarmMessageFlags>>8)
                        MOVLW   (1<<_AlarmSMS0_Sent)
                        ANDWF   AlarmMessageFlags,w,BANKED
                MOVLB   0x00
                        BNZ     ME_Sensor0_Monitor20            ; sent already
; we need to send an SMS
; set flag to avoid duplicate messages
                MOVLB   (AlarmMessageFlags>>8)
                        BSF     AlarmMessageFlags,_AlarmSMS0_Sent,BANKED
                MOVLB   0x00
; notify ("Sensor0" event)
; Add DeviceID
                        LFSR    FSR1,SMS_MessageData
                        CALL    CopyDeviceID_ToINDF1
; Add user-defined message for sensor 0
                        MOVLW   HIGH    _EEe_Sensor0_Message
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor0_Message
                        MOVWF   EE_AddressL
                        CALL    CopyExtEE_MsgToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate
                        CLRF    POSTINC1
; 
; prepare where to go after
                MOVLW   _ME_Sensor0_Monitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S         ;_ME_SendSMS_01
                        GOTO    SetME_ProcessState
ME_Sensor0_Monitor20:
                        MOVLW   _ME_Sensor1_Monitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_Sensor0_Monitor01:
                        MOVLW   _ME_Sensor1_Monitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_Sensor1_Monitor:
; check if this sensor disabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor1_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      ME_Sensor1_Monitor20    ; no further checking

; check if we need to send an alarm SMS for this sensor
                MOVLB   (AlarmMessageFlags>>8)
                        MOVLW   (1<<_ActivateAlarmSMS1)
                        ANDWF   AlarmMessageFlags,w,BANKED
                MOVLB   0x00
                        BZ      ME_Sensor1_Monitor20    ; no further checking
; check if we already sent an SMS
                MOVLB   (AlarmMessageFlags>>8)
                        MOVLW   (1<<_AlarmSMS1_Sent)
                        ANDWF   AlarmMessageFlags,w,BANKED
                MOVLB   0x00
                        BNZ     ME_Sensor1_Monitor20            ; sent already
; we need to send an SMS
; set flag to avoid duplicate messages
                MOVLB   (AlarmMessageFlags>>8)
                        BSF     AlarmMessageFlags,_AlarmSMS1_Sent,BANKED
                MOVLB   0x00
; Add DeviceID
                        LFSR    FSR1,SMS_MessageData
                        CALL    CopyDeviceID_ToINDF1

; Add user-defined message for sensor 1
                        MOVLW   HIGH    _EEe_Sensor1_Message
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor1_Message
                        MOVWF   EE_AddressL
                        CALL    CopyExtEE_MsgToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate
                        CLRF    POSTINC1
;
; prepare where to go after
                MOVLW   _ME_Sensor1_Monitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
ME_Sensor1_Monitor20:
                        MOVLW   _ME_Sensor2_Monitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_Sensor1_Monitor01:
                        MOVLW   _ME_Sensor2_Monitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_Sensor2_Monitor:
; check if this sensor disabled
                MOVLB   (AlarmSensorFlags>>8)
                        MOVLW   (1<<_Sensor2_Enabled)
                        ANDWF   AlarmSensorFlags,w,BANKED
                MOVLB   0x00
                        BZ      ME_Sensor2_Monitor20    ; no further checking

; check if we need to send an alarm SMS for this sensor
                MOVLB   (AlarmMessageFlags>>8)
                        MOVLW   (1<<_ActivateAlarmSMS2)
                        ANDWF   AlarmMessageFlags,w,BANKED
                MOVLB   0x00
                        BZ      ME_Sensor2_Monitor20    ; no further checking
; check if we already sent an SMS
                MOVLB   (AlarmMessageFlags>>8)
                        MOVLW   (1<<_AlarmSMS2_Sent)
                        ANDWF   AlarmMessageFlags,w,BANKED
                MOVLB   0x00
                        BNZ     ME_Sensor2_Monitor20            ; sent already
; we need to send an SMS
; set flag to avoid duplicate messages
                MOVLB   (AlarmMessageFlags>>8)
                        BSF     AlarmMessageFlags,_AlarmSMS2_Sent,BANKED
                MOVLB   0x00
; notify ("Sensor2" event)
; Add DeviceID
                        LFSR    FSR1,SMS_MessageData
                        CALL    CopyDeviceID_ToINDF1

; Add user-defined message for sensor 2
                        MOVLW   HIGH    _EEe_Sensor2_Message
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_Sensor2_Message
                        MOVWF   EE_AddressL
                        CALL    CopyExtEE_MsgToINDF1

; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate
                        CLRF    POSTINC1
 
; 
; prepare where to go after
                MOVLW   _ME_Sensor2_Monitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
ME_Sensor2_Monitor20:
                        MOVLW   _ME_SourcePowerMonitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_Sensor2_Monitor01:
                        MOVLW   _ME_SourcePowerMonitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_SourcePowerMonitorInit:
#if (PowerMonitorFlag>>8)!=0x01
        ERROR   "Should be in RAM page 01"
#endif
                        MOVLB   (PowerMonitorFlag>>8)
                        BCF     PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
; set flag to avoid "Power restored" message on power-up
                        BSF     PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED
                        MOVLB   0x00
                        MOVFF   PowerLossCountdown,PowerLossCountdownTemp
                        MOVFF   PowerRestoreCountdown,PowerRestoreCountdownTemp
                        RETURN
;--------------------------------------------------------------------
ME_SourcePowerMonitor:
                        RCALL   CheckSourcePowerPresenseFlag
                        BNZ     ME_SourcePowerMonitor01a
; source power is not present
                MOVLB   (PowerMonitorFlag>>8)
                        BTFSC   PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
                        BRA     ME_SourcePowerMonitor50         ; already notified, skip
; 
                        DECF    PowerLossCountdownTemp,f,BANKED
                        BNZ     ME_SourcePowerMonitor50         ; interval not verified

                        BSF     PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
                        BCF     PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED

                        BTFSS   PowerMonitorFlag,_NotifyOnPowerLoss,BANKED
                        BRA     ME_SourcePowerMonitor02
                MOVLB   0x00
; notify ("Power Loss" event)
                        CALL    PreparePowerLostSMS_Text
; 
; prepare where to go after
                MOVLW   _ME_SourcePowerMonitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
ME_SourcePowerMonitor02:
                        BRA     ME_SourcePowerMonitor50
ME_SourcePowerMonitor01a:
; source power present
                        MOVFF   PowerLossCountdown,PowerLossCountdownTemp
;                       BRA     ME_SourcePowerMonitor50

ME_SourcePowerMonitor50:
                        RCALL   CheckSourcePowerPresenseFlag
                        BZ      ME_SourcePowerMonitor51
; source power is present
                MOVLB   (PowerMonitorFlag>>8)
                        BTFSC   PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED
                        BRA     ME_SourcePowerMonitor90         ; already notified, skip
; 
                        DECF    PowerRestoreCountdownTemp,f,BANKED
                        BNZ     ME_SourcePowerMonitor90         ; interval not verified

                MOVLB   (PowerMonitorFlag>>8)
                        BSF     PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED
                        BCF     PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
                        BTFSS   PowerMonitorFlag,_NotifyOnPowerRestore,BANKED
                        BRA     ME_SourcePowerMonitor52
                MOVLB   0x00
; notify ("Power Restored" event)
                        CALL    PreparePowerRestoredSMS_Text
; 
; prepare where to go after
                MOVLW   _ME_SourcePowerMonitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
;
                        BRA     ME_SourcePowerMonitor90
ME_SourcePowerMonitor52:
                        BRA     ME_SourcePowerMonitor50
ME_SourcePowerMonitor51:
; source power is not present
                        MOVFF   PowerRestoreCountdown,PowerRestoreCountdownTemp
                        BRA     ME_SourcePowerMonitor90
ME_SourcePowerMonitor90:
                MOVLB   0x00

ME_SourcePowerMonitorRet:
                        MOVLW   _ME_SourcePowerMonitor01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
;ME_SourcePowerMonitorRetOnly:
                        RETURN
;--------------------------------------------------------------------
ME_SourcePowerMonitor01:
                        MOVLW   _ME_BatteryPowerMonitor
                        GOTO    SetME_ProcessState

;--------------------------------------------------------------------
SetSourcePowerPresenseFlag:
#if (PowerMonitorFlag>>8)!=0x01
        ERROR   "Should be in RAM page 01"
#endif
                        MOVLB   (PowerMonitorFlag>>8)
                        BSF     PowerMonitorFlag,_SourcePowerPresent,BANKED
                        MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
ClearSourcePowerPresenseFlag:
#if (PowerMonitorFlag>>8)!=0x01
        ERROR   "Should be in RAM page 01"
#endif
                        MOVLB   (PowerMonitorFlag>>8)
                        BCF     PowerMonitorFlag,_SourcePowerPresent,BANKED
                        MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if flag is clear (power not present)
CheckSourcePowerPresenseFlag:
#if (PowerMonitorFlag>>8)!=0x01
        ERROR   "Should be in RAM page 01"
#endif
                        MOVLB   (PowerMonitorFlag>>8)
                        BCF     STATUS,Z
                        BTFSS   PowerMonitorFlag,_SourcePowerPresent,BANKED
                        BSF     STATUS,Z
                        MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
ME_BatteryPowerMonitorInit:
#if (PowerMonitorFlag>>8)!=0x01
        ERROR   "Should be in RAM page 01"
#endif
                        MOVLB   (BatteryPowerMonitorFlag>>8)
                        BCF     BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
                        MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
ME_BatteryPowerMonitor:
                MOVLB   (BatteryPowerMonitorFlag>>8)
                        BTFSC   BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
                        BRA     ME_BatteryPowerMonitor50                ; already notified, skip
; check if battery capacity is low
                        MOVF    BatteryLevelLow,w,BANKED
                        SUBWF   BatteryCapacity,w,BANKED
                        BC      ME_BatteryPowerMonitor10        ; Capacity>=LowLevel,OK
; Capacity is less
                        BSF     BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
; Check configuration flag
                        BTFSS   BatteryPowerMonitorFlag,_NotifyOnLowBattery,BANKED
                        BRA     ME_BatteryPowerMonitor90        ; notification disabled in configuration
                MOVLB   0x00
; notify ("Low battery" event)
                        LFSR    FSR1,SMS_MessageData
                        MOVLW   HIGH    SMS_LowBatteryMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SMS_LowBatteryMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1Z
; 
; prepare where to go after
                MOVLW   _ME_BatteryPowerMonitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
ME_BatteryPowerMonitor10:
                        BRA     ME_BatteryPowerMonitor90
; already notified
ME_BatteryPowerMonitor50:
; check if battery capacity is more than minimum OK level
                        MOVF    BatteryLevelMinOk,w,BANKED
                        SUBWF   BatteryCapacity,w,BANKED
                        BC      ME_BatteryPowerMonitor20        ; Capacity>=MinOkLevel

                        BRA     ME_BatteryPowerMonitor90
ME_BatteryPowerMonitor20:
; reset flag
                        BCF     BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
                        BRA     ME_BatteryPowerMonitor90
ME_BatteryPowerMonitor90:
                MOVLB   0x00
                        MOVLW   _ME_BatteryPowerMonitor01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_BatteryPowerMonitor01:
                        MOVLW   _ME_BatteryMonitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_BatteryMonitorInit:
#if (ME_BatteryMonitorFlag>>8)!=0x01
        ERROR   "Should be in RAM page 01"
#endif
                        MOVLB   ME_BatteryMonitorFlag>>8
                        BCF     ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
                        MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
ME_BatteryMonitor:
; source power is not present
                MOVLB   ME_BatteryMonitorFlag>>8
                        BTFSC   ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
                        BRA     ME_BatteryMonitor50             ; already notified, skip
; check if battery capacity is low
                        MOVF    ME_BatteryLevelLow,w,BANKED
                        SUBWF   ME_BatteryChargeLevel,w,BANKED
                        BC      ME_BatteryMonitor10     ; Capacity>=LowLevel,OK
; Capacity is less
                        BSF     ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
; Check configuration flag
                        BTFSS   ME_BatteryMonitorFlag,_NotifyOnLowME_Battery,BANKED
                        BRA     ME_BatteryMonitor90     ; notification disabled in configuration
                MOVLB   0x00

; notify ("Low ME battery" event)
                        LFSR    FSR1,SMS_MessageData
                        MOVLW   HIGH    SMS_LowME_BatteryMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SMS_LowME_BatteryMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1Z
; 
; prepare where to go after
                MOVLW   _ME_BatteryMonitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
ME_BatteryMonitor10:
                        BRA     ME_BatteryMonitor90
; already notified
ME_BatteryMonitor50:
; check if battery capacity is more than minimum OK level
                        MOVF    ME_BatteryLevelMinOk,w,BANKED
                        SUBWF   ME_BatteryChargeLevel,w,BANKED
                        BC      ME_BatteryMonitor20     ; Charge>=MinOkLevel

                        BRA     ME_BatteryMonitor90
ME_BatteryMonitor20:
; reset flag
                        BCF     ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
                        BRA     ME_BatteryMonitor90
ME_BatteryMonitor90:
                MOVLB   0x00
                        MOVLW   _ME_BatteryMonitor01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_BatteryMonitor01:
                        MOVLW   _ME_EnvTemperatureMonitor
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_EnvTemperatureMonitorInit:
                MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BSF     EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone,BANKED
                        BSF     EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone,BANKED
                MOVLB   0x00
                        RETURN
;--------------------------------------------------------------------
ME_EnvTemperatureMonitor:
; check if we have a valid result from DS1820
                        BTFSS   Flag,_DS1820_TemperatureValid
                        BRA     ME_EnvTemperatureMonitorNA
; LOW temperature checking
                MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BTFSC   EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone,BANKED
                        BRA     ME_EnvTemperatureMonitor20              ; already notified, skip
; check if EnvTemperature is less than low threshold
; compare LOW threshold
                        MOVFF   TemperatureThresholdLow,WREG
                        MOVLB   EnvTemperatureMonitorFlag>>8
                        SUBWF   EnvTemperature,w,BANKED
                MOVLB   0x00
                        BNN     ME_EnvTemperatureMonitor10      ; temperature is not too low
                MOVLB   (EnvTemperatureMonitorFlag>>8)
; ME_EnvTemperatureMonitorTooLow
                        BSF     EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone,BANKED
                MOVLB   0x00
; notify ("Temperature is below lower threshold" event)
                        CALL    PrepareTemperatureTooLowSMS_Text
; 
; prepare where to go after
                MOVLW   _ME_EnvTemperatureMonitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNuber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
; already notified
ME_EnvTemperatureMonitor20:
; check if EnvTemperature is more than (low threshold+delta)
; compare LOW threshold
                        MOVFF   TemperatureThresholdLow,WREG
                        ADDWF   TemperatureDelta,w,BANKED
                MOVLB   (EnvTemperature>>8)
                        SUBWF   EnvTemperature,w,BANKED
                MOVLB   0x00
                        BN      ME_EnvTemperatureMonitor10      ; temperature is less
                MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BCF     EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone
                        BRA     ME_EnvTemperatureMonitor50
; temperature is not too low
ME_EnvTemperatureMonitor10:
                        BRA     ME_EnvTemperatureMonitor50
; already notified
ME_EnvTemperatureMonitor50:
; HIGH temperature checking
                MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BTFSC   EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone,BANKED
                        BRA     ME_EnvTemperatureMonitor20a             ; already notified, skip
; check if EnvTemperature is more than high threshold
; compare LOW threshold
                        MOVFF   TemperatureThresholdHigh,WREG
                MOVLB   (EnvTemperatureMonitorFlag>>8)
                        SUBWF   EnvTemperature,w,BANKED
                MOVLB   0x00
                        BN      ME_EnvTemperatureMonitor10a     ; temperature is not too high
                MOVLB   (EnvTemperatureMonitorFlag>>8)
; ME_EnvTemperatureMonitorTooHigh
                        BSF     EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone,BANKED
                MOVLB   0x00
; notify ("Temperature is above upper threshold" event)
                        CALL    PrepareTempTooHighSMS_Text
; 
; prepare where to go after
                MOVLW   _ME_EnvTemperatureMonitor01
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
; already notified
ME_EnvTemperatureMonitor20a:
; check if EnvTemperature is less than (high threshold-delta)
; compare LOW threshold
                        MOVFF   TemperatureDelta,WREG
                        SUBWF   TemperatureThresholdHigh,w,BANKED
                MOVLB   (ME_BatteryMonitorFlag>>8)
                        SUBWF   EnvTemperature,w,BANKED
                MOVLB   0x00
                        BNN     ME_EnvTemperatureMonitor10a     ; temperature is more
                MOVLB   (EnvTemperatureMonitorFlag>>8)
                        BCF     EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone
                        BRA     ME_EnvTemperatureMonitor50a
; temperature is not too low
ME_EnvTemperatureMonitor10a:
;                       BRA     ME_EnvTemperatureMonitor50a
ME_EnvTemperatureMonitor50a
;                       BRA     ME_EnvTemperatureMonitor90
ME_EnvTemperatureMonitor90:
                MOVLB   0x00
ME_EnvTemperatureMonitorNA:
                        MOVLW   _ME_EnvTemperatureMonitor01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_EnvTemperatureMonitor01:
                        MOVLW   _ME_AutoNotifyCheck01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_AutoNotifyCheck01:
; prepare where to go after
                        MOVLW   _ME_AutoNotifyCheck02
                        MOVFF   WREG,ME_StateNext
; start process
                        MOVLW   _ME_GetTimeString01
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_AutoNotifyCheck02:
                        CALL    ReadTimeStringValues
                        CALL    CheckNotifyTime
                        BTFSS   STATUS,Z
                        BRA     ME_AutoNotifyCheck02r           ; time not verified
; current time > at least one entry from NotifyTimeTable
; check if flag is set then do not send SMS (for this first entry only)
                        BTFSS   Flag1,_DoNotNotifyOnStartup
                        BRA     ME_AutoNotifyCheck02a
; clear flag to allow notifications when needed
ME_AutoNotifyCheck02r:
                        BCF     Flag1,_DoNotNotifyOnStartup
                        MOVLW   _ME_MakeCall01
                        BRA     ME_AutoNotifyCheck02s
ME_AutoNotifyCheck02a:
                        MOVLW   _ME_AutoNotifySend01
ME_AutoNotifyCheck02s:
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_AutoNotifySend01:
; prepare SMS text
                CALL    PrepareAutoStatusSMS_Text
; 
; prepare where to go after
                MOVLW   _ME_AutoNotifySend02
                MOVFF   WREG,ME_StateNext
; set destination number to be ReportNumber1
                CALL    CopyReportNumber1_ToDA
; start send process
                        MOVLW   _ME_SendSMS_00S
                        GOTO    SetME_ProcessState
;--------------------------------------------------------------------
ME_AutoNotifySend02:
                        MOVLW   _ME_MakeCall01
                        GOTO    SetME_ProcessState
                        
;--------------------------------------------------------------------
ME_MakeCall01:
                        MOVF    NumberOfAttemptsToCall,f
                        BNZ     ME_MakeCall01a
; do not make a call
                        MOVLW   _ME_SetNetworkReg01
                        CALL    SetME_ProcessState
                        BRA     ME_MakeCall01_Ret
ME_MakeCall01a:
                        MOVLW   'A'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   'T'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   'D'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   'T'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
#if 1
; get number to dial from EEPROM
; Read Report Number from EEPROM
                        MOVLW   HIGH    _EEe_ReportNumberToCall
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ReportNumberToCall
                        MOVWF   EE_AddressL
ME_MakeCall01b:
                        CALL    ExtEE_Read
                        MOVFF   WREG,CharTemp1
                        IORLW   0x00
                        BZ      ME_MakeCall01c
                                CALL    PutByteToTX_Queue
                                BZ      ME_MakeCall01_Err
                        CALL    IncEE_Address
                        BRA     ME_MakeCall01b
ME_MakeCall01c:

#endif
#if 0
; for testing only
                        MOVLW   '5'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   '5'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   '5'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   '8'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   '5'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   '6'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   '4'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
#endif
; ';' to indicate voice (not data) call
                        MOVLW   ';'
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
                        MOVLW   CR
                        CALL    PutByteToTX_Queue
                        BZ      ME_MakeCall01_Err
; expected answer
                        CALL    ExpectOK_Init
                        CALL    ME_WaitOutgoinCallTimeout       ; ME_SetWaitDataTimeout
; change state
                        MOVLW   _ME_MakeCall02
                        GOTO    SetME_ProcessState
ME_MakeCall01_Err:
                        MOVLW   _Me_Error02S
                        CALL    CriticalError
                        MOVLW   _ME_CheckIfAvail01
                        GOTO    SetME_ProcessState
ME_MakeCall01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_MakeCall02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_MakeCall02t  ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_MakeCall02_OK
                        BRA     ME_MakeCall02t
ME_MakeCall02_OK:
; initialize counter
                        RCALL   InitOutCallLength
; change state
                        MOVLW   _ME_CheckCallStatus01   ;
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
;                       GOTO    SetME_ProcessState
ME_MakeCall02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_MakeCall02_Ret       ; continue to wait
; timeout
; change state
; go there anyway
                        BRA     ME_MakeCall02_OK
ME_MakeCall02_Ret:
                        RETURN
;--------------------------------------------------------------------
InitOutCallLength:
                        MOVLW   HIGH    _OutCallLength
                        MOVWF   CallLengthH
                        MOVLW   LOW     _OutCallLength
                        MOVWF   CallLengthL
                        RETURN
;--------------------------------------------------------------------
InitInCallLength:
                        MOVLW   HIGH    _InCallLength
                        MOVWF   CallLengthH
                        MOVLW   LOW     _InCallLength
                        MOVWF   CallLengthL
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 0x0000 (minimum reached)
DecCallLength:
                        MOVF    CallLengthH,w
                        IORWF   CallLengthL,w
                        BZ      DecCallLengthRetZ
; dec
                        DECF    CallLengthL,f
                        INCF    CallLengthL,w
                        BNZ     DecCallLength01
                        DECF    CallLengthH,f
DecCallLength01:
                        BCF     STATUS,Z
                        RETLW   0xFF
; timeout
DecCallLengthRetZ:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
ME_CheckCallStatus01:
; Query the telephone status
                MOVLW   D'09'
                        CALL    SendCommandToME
                        BZ      ME_CheckCallStatus01_Err

                        CALL    ME_SetWaitCallStatusTimeout
                        CALL    ME_ClearElapsedTime
; expected answer
                        MOVLW   _CallInProgress
                        CALL    ME_VerifyAnswerInit
                        BCF     ME_Flags,_ResponseReceived
                        BCF     Flag,_Passed
;                       CALL    ExpectOK_Init
; change state
                        MOVLW   _ME_CheckCallStatus02
                        GOTO    SetME_ProcessState
ME_CheckCallStatus01_Err:
                        MOVLW   _Me_Error02K
                        CALL    CriticalError
                        CALL    NoME_Response
E_CheckCallStatus01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_CheckCallStatus02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_CheckCallStatus02t           ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ME_VerifyAnswer
                        BTFSC   STATUS,Z
                        BSF     Flag,_Passed
;                       CALL    ExpectOK
;                       BZ      ME_CheckCallStatus02_OK
;                       BRA     ME_CheckCallStatus02t
ME_CheckCallStatus02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_CheckCallStatus02_Ret        ; continue to wait
; timeout
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_CheckCallStatus02d

                        BTFSS   Flag,_Passed
                        BRA     ME_CheckCallStatus02_Fail
; call in progress
; change state
; Dec counter, one loop is supposed to be 1 second appx.
                        RCALL   DecCallLength
                        BNZ     ME_CheckCallStatus02_C
; reset attempts counter (assume that the call is successful)
                        CALL    ClearAttemptsToCall
                        BRA     ME_CheckCallStatus02_Term
ME_CheckCallStatus02_C:
                        MOVLW   _ME_CheckCallStatus01
                        GOTO    SetME_ProcessState              ; 
ME_CheckCallStatus02_Fail:
; other answer
                        CALL    DecAttemptsToCall
; change state
ME_CheckCallStatus02_Term:
                        MOVLW   _ME_TerminateOutgoingCall01
                        GOTO    SetME_ProcessState              ; 
ME_CheckCallStatus02d:
; if no answer from ME
                        GOTO    NoME_Response
ME_CheckCallStatus02_Ret:
                        RETURN
;--------------------------------------------------------------------
DecAttemptsToCall:
; decrement number of call attempts (keep it to be 0x00 if it was 0x00)
                        MOVF    NumberOfAttemptsToCall,f
                        BTFSS   STATUS,Z
                        DECF    NumberOfAttemptsToCall,f
                        RETURN
;--------------------------------------------------------------------
ClearAttemptsToCall:
                        CLRF    NumberOfAttemptsToCall
                        RETURN
;--------------------------------------------------------------------
ME_TerminateOutgoingCall01:
; Terminate call
                MOVLW   D'16'
                        CALL    SendCommandToME
                        BZ      ME_TerminateOutgoingCall01_Err

                        CALL    ME_TerminateCallTimeout ; ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime
; change state
                        MOVLW   _ME_TerminateOutgoingCall02
                        CALL    SetME_ProcessState
; expected answer
                        CALL    ExpectOK_Init
                        GOTO    ME_TerminateOutgoingCall01_Ret
ME_TerminateOutgoingCall01_Err:
                        MOVLW   _Me_Error02T
                        CALL    CriticalError
                        CALL    NoME_Response
ME_TerminateOutgoingCall01_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_TerminateOutgoingCall02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BZ      ME_TerminateOutgoingCall02t     ; empty queue
; we have data received
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_TerminateOutgoingCall02_OK
                        BRA     ME_TerminateOutgoingCall02t
ME_TerminateOutgoingCall02_OK:
; change state
                        MOVLW   _ME_DeleteLastNumberRedialMem01 ; _ME_CheckNetworkReg01 ;
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_TerminateOutgoingCall02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_TerminateOutgoingCall02_Ret  ; continue to wait
; timeout
; go there anyway
                        BRA     ME_TerminateOutgoingCall02_OK
ME_TerminateOutgoingCall02_Ret:
                        RETURN
;--------------------------------------------------------------------
ME_DeleteLastNumberRedialMem01:
; send "AT^SDLD" command
                MOVLW   D'40'
                        CALL    SendCommandToME
                        BTFSC   STATUS,Z
                        BRA     ME_DeleteLastNumberRedialMem01_E

                        CALL    ME_SetWaitDataTimeout
                        CALL    ME_ClearElapsedTime

                        CALL    ExpectOK_Init
                        BCF     ME_Flags,_ResponseReceived
; change state
                        MOVLW   _ME_DeleteLastNumberRedialMem02
                        CALL    SetME_ProcessState
ME_DeleteLastNumberRedialMem01_E:
                        MOVLW   _Me_Error02U
                        CALL    CriticalError
                        CALL    NoME_Response
ME_DeleteLastNumberRedialMem01_R:
                        RETURN
;--------------------------------------------------------------------
ME_DeleteLastNumberRedialMem02:
; Wait for the command to complete
; send/receive
                        CALL    RX_TX

                        CALL    RX_QueueStatus
                        BTFSC   STATUS,Z
                        BRA     ME_DeleteLastNumberRedialMem02t         ; empty queue
; we have data received
                        BSF     ME_Flags,_ResponseReceived
                        CALL    GetByteFromRX_Queue
                CALL    QT_SendCharME_Resp
                        CALL    ExpectOK
                        BZ      ME_DeleteLastNumberRedialMem02_K
                        BRA     ME_DeleteLastNumberRedialMem02t
ME_DeleteLastNumberRedialMem02_K:
; change state
                        MOVLW   _ME_SetNetworkReg01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_DeleteLastNumberRedialMem02t:
                        CALL    ME_IncTime_TimeoutCheck
                        BNZ     ME_DeleteLastNumberRedialMem02_R        ; continue to wait
; timeout
; check if we have received something
                        BTFSS   ME_Flags,_ResponseReceived
                        BRA     ME_DeleteLastNumberRedialMem02_N
; change state
                        MOVLW   _ME_CheckAT_01
                        GOTO    ME_PauseStateInit       ; pause (idle loops), then specified state
ME_DeleteLastNumberRedialMem02_N:
                        CALL    NoME_Response
                        BRA     ME_DeleteLastNumberRedialMem02_R
ME_DeleteLastNumberRedialMem02_R:
                        RETURN

;--------------------------------------------------------------------
; copies CurrentLAC and CurrentCID values (if they are read from ME)
;  to LastValidLAC and LastValidCID
UpdateLastValidCID:
; check current LAC and CID for validity
                        MOVF    CurrentLAC+0,w
                        IORWF   CurrentLAC+1,w
                        IORWF   CurrentCID+0,w
                        IORWF   CurrentCID+1,w
                        BZ      UpdateLastValidCID_NA
; valid values - update
                        MOVFF   CurrentLAC+0,LastValidLAC+0
                        MOVFF   CurrentLAC+1,LastValidLAC+1
                        MOVFF   CurrentCID+0,LastValidCID+0
                        MOVFF   CurrentCID+1,LastValidCID+1
UpdateLastValidCID_NA:
                        RETURN

;--------------------------------------------------------------------
; in: CurrentLAC (word), CurrentCID (word)
PrintLAC_CID:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintLAC_CID_Ret
; check for zero
                        MOVF    CurrentLAC+0,w
                        IORWF   CurrentLAC+1,w
                        IORWF   CurrentCID+0,w
                        IORWF   CurrentCID+1,w
                        BZ      PrintLAC_CID_NotAvailable
; LAC
                        CALL    QT_DisplayCRLF
                        MOVF    CurrentLAC+1,w
                        CALL    DisplayHexValue
                        MOVF    CurrentLAC+0,w
                        CALL    DisplayHexValue
                        MOVLW   ':'
                        CALL    QT_SendChar
                        MOVF    CurrentCID+1,w
                        CALL    DisplayHexValue
                        MOVF    CurrentCID+0,w
                        CALL    DisplayHexValue
                        CALL    QT_DisplayCRLF
PrintLAC_CID_NotAvailable:
PrintLAC_CID_Ret:
                        RETURN

;--------------------------------------------------------------------
; in: ME_BatteryStatus, ME_BatteryChargeLevel
; mod: temp
PrintME_BatteryStatus:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintME_BatteryStatusRet
; check for zero
                        MOVFF   ME_BatteryStatus,WREG
                        MOVWF   temp
                        MOVFF   ME_BatteryChargeLevel,WREG
                        IORWF   temp,w
                        BZ      PrintME_BatteryStatusNA
; 
                        CALL    QT_DisplayCRLF
                        MOVFF   ME_BatteryStatus,WREG
                        CALL    DisplayHexValue
                        MOVLW   ':'
                        CALL    QT_SendChar
                        MOVFF   ME_BatteryChargeLevel,WREG
                        CALL    DisplayHexValue
                        CALL    QT_DisplayCRLF
PrintME_BatteryStatusNA:
PrintME_BatteryStatusRet:
                        RETURN

;--------------------------------------------------------------------
; in: CallingPartyNumberBuffer - zero-terminated string
PrintCallingPartyNumber:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintCallingPartyNumberRet
                LFSR    FSR1,CallingPartyNumberBuffer
                MOVF    INDF1,f
                BZ      PrintCallingPartyNumberRet
                MOVLW   '>'
                CALL    QT_SendChar
PrintCallingPartyNumber01:
                MOVF    POSTINC1,w
                BZ      PrintCallingPartyNumberRet
                CALL    QT_SendChar
                BRA     PrintCallingPartyNumber01
                CALL    QT_DisplayCRLF
PrintCallingPartyNumberRet:
                RETURN
;--------------------------------------------------------------------
; in: SMS_ServCenterNumber
PrintSMSC_Number:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintSMSC_NumberRet
                LFSR    FSR1,SMS_ServCenterNumber
                MOVF    INDF1,f
                BZ      PrintSMSC_NumberRet     ; nothing to print

                CALL    QT_DisplayCRLF
                MOVLW   'S'
                CALL    QT_SendChar
                MOVLW   'C'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar

PrintSMSC_Number01:
                MOVF    POSTINC1,w
                BZ      PrintSMSC_Number02      
                CALL    QT_SendChar
; $$$ insert range check here
                BRA     PrintSMSC_Number01
PrintSMSC_Number02:
                CALL    QT_DisplayCRLF
PrintSMSC_NumberRet:
                RETURN

;--------------------------------------------------------------------
; in: SMS_SenderNumber
PrintSenderNumber:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintSenderNumberRet
                LFSR    FSR1,SMS_SenderNumber
                MOVF    INDF1,f
                BZ      PrintSenderNumberRet    ; nothing to print

                CALL    QT_DisplayCRLF
                MOVLW   'N'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar

PrintSenderNumber01:
                MOVF    POSTINC1,w
                BZ      PrintSenderNumber02     
                CALL    QT_SendChar
; $$$ insert range check here
                BRA     PrintSenderNumber01
PrintSenderNumber02:
                CALL    QT_DisplayCRLF
PrintSenderNumberRet:
                RETURN

;--------------------------------------------------------------------
; in: SMS_MessageData (zero-terminated string)
PrintSMS_Text:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintSMS_TextRet
                LFSR    FSR1,SMS_MessageData
                MOVF    INDF1,f
                BZ      PrintSMS_TextRet        ; nothing to print

                CALL    QT_DisplayCRLF
                MOVLW   'T'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar

PrintSMS_Text01:
                MOVF    POSTINC1,w
                BZ      PrintSMS_Text02
                CALL    QT_SendChar
; $$$ insert range check here
                BRA     PrintSMS_Text01
PrintSMS_Text02:
                CALL    QT_DisplayCRLF
PrintSMS_TextRet:
                RETURN

;--------------------------------------------------------------------
; in: PDU_DataBuffer (zero-terminated string)
PrintPDU_DataBuffer:
#if 0
                MOVLW   '*'
                CALL    QT_SendChar

                MOVLW   HIGH    PDU_BinaryDataBuffer
                MOVWF   FSR1H
                MOVLW   LOW     PDU_BinaryDataBuffer
                MOVWF   FSR1L

PrintPDU_DataBuffer01:
                MOVF    POSTINC1,w
                BZ      PrintPDU_DataBuffer02   
                CALL    QT_SendChar
; $$$ insert range check here
                BRA     PrintPDU_DataBuffer01
PrintPDU_DataBuffer02:
                MOVLW   '*'
                CALL    QT_SendChar
                CALL    QT_DisplayCRLF
#endif
                        RETURN

;--------------------------------------------------------------------
; in: W: StringNumber
ME_VerifyAnswerInit:
                        MOVWF   StringNumber
                        CLRF    CharOffset
                        MOVLW   HIGH    ME_AnswerTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_AnswerTable
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; test - get table data
;;                      TBLRD   *+              ; get low byte of address from program memory
;;                      MOVF    TABLAT,w
;;                      MOVWF   StringLength
                CLRF    StringLength
                BCF     ME_Flags,_ME_VerifySuccess
                        RETURN
;--------------------------------------------------------------------
ME_VerifyAnswer:
; in: current char from RX buffer
; in: StringNumber
; out: zero flag is set if specified char string is detected
                        MOVWF   ME_TempChar
; check if we have success result
                BTFSC   ME_Flags,_ME_VerifySuccess
                BRA     ME_VerifyAnswerOk                       ; success

                        RCALL   GetVerifyChar
                        SUBWF   ME_TempChar,w
                        BNZ     ME_VerifyAnswerNoneC
; check if have zero-termination
                        INCF    CharOffset,f
                        RCALL   GetVerifyChar
                        IORLW   0x00
                        BNZ     ME_VerifyAnswer01
ME_VerifyAnswer01y:
; verified successfully
                BSF     ME_Flags,_ME_VerifySuccess
                BRA     ME_VerifyAnswerOk                       ; success
ME_VerifyAnswer01:
; range check
                INCF    CharOffset,w
                BNZ     ME_VerifyAnswer01a
; if == 0xFF
                MOVLW   _RangeCheckError
                GOTO    CriticalErrorReboot
ME_VerifyAnswer01a:
                        BRA     ME_VerifyAnswerNone
ME_VerifyAnswerOk:
; string detected
                        MOVF    ME_TempChar,w
                        BSF     STATUS,Z
                        RETURN
ME_VerifyAnswerNoneC:
                        CLRF    CharOffset
; try to verify as the first char
                        RCALL   GetVerifyChar
                        SUBWF   ME_TempChar,w
                        BNZ     ME_VerifyAnswerNone
; first char verified successfully
; check if have zero-termination
                        INCF    CharOffset,f
                        RCALL   GetVerifyChar
                        IORLW   0x00
                        BNZ     ME_VerifyAnswer01
; success
                        BRA     ME_VerifyAnswer01y
ME_VerifyAnswerNone:
                        MOVF    ME_TempChar,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: StringLength, CharOffset
; out: W: expected char
GetVerifyChar:
;                       MOVF    StringLength,w
; range check (???)
        MOVLW   0xFF
        SUBWF   CharOffset,w
        BC      GetVerifyCharError

; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        ADDWF   CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                                RETURN
GetVerifyCharError:
                        RETLW   0xFF

;--------------------------------------------------------------------
ParseNetworkRegInit:
                        MOVLW   0x00
                        MOVWF   CurrentLAC+0
                        MOVWF   CurrentLAC+1
                        MOVWF   CurrentCID+0
                        MOVWF   CurrentCID+1

                        MOVLW   _PNR_ParsePrefix
                        MOVWF   PNR_State
                        CLRF    PNR_CharOffset
                        CLRF    FirstParam
                        CLRF    NetRegStatus
;                       CLRF    QuoteCount
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: CurrentLAC, CurrentCID (they are 0x0000 if not available)
; out: zero flag is set if ME is successfully registered
;  (NetRegStatus==1 [Checked in] or NetRegStatus==5 [Registered, roaming])
ParseNetworkReg:
; keep char
                        MOVWF   PNR_TempChar
                        RCALL   ParseNetworkRegBr
; verify result
                        MOVLW   _PNR_ParseFinished
                        SUBWF   PNR_State,w
                        BZ      ParseNetworkReg01
                        MOVLW   _PNR_ParseFinishedAll
                        SUBWF   PNR_State,w
                        BZ      ParseNetworkReg01
ParseNetworkRegNA:
; restore char
                        MOVF    PNR_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseNetworkReg01:
; verify NetRegStatus
                        MOVLW   0x01            ; Checked in
                        SUBWF   NetRegStatus,w
                        BZ      ParseNetworkRegRetOk
                        MOVLW   0x05            ; Registered, roaming
                        SUBWF   NetRegStatus,w
                        BZ      ParseNetworkRegRetOk
                        BRA     ParseNetworkRegNA
ParseNetworkRegRetOk:
                        MOVF    PNR_TempChar,w
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
ParseNetworkRegBr:
                        MOVLW   _NumberOfPNR_ProcessStates
                        SUBWF   PNR_State,w                     ; W:=State-nn
;                       BTFSC   STATUS,C
                        BC      PNR_BranchError         ; C=0 if (-)
                        MOVF    PNR_State,w
#if _NEXT_CMD_REL==2
                        ADDWF   PNR_State,w
#else
        ERROR
#endif
                        MOVWF   PNR_Offset

                        MOVLW   LOW PNR_Branch_Table    ;
                        ADDWF   PNR_Offset,f            ;
                        MOVLW   HIGH PNR_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    PNR_Offset,w            
                        MOVWF   PCL                     ; load computed offset in PCL
PNR_Branch_Table:
_PNR_ParsePrefix        EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParsePrefix
_PNR_ParseFirstParam    EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseFirstParam
_PNR_ParseNetRegStatus  EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseNetRegStatus
_PNR_ParseLAC           EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseLAC
_PNR_ParseCID           EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseCID
_PNR_ParseFinishedErr   EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseFinishedErr
_PNR_ParseFinished      EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseFinished
_PNR_ParseFinishedAll   EQU     ($-PNR_Branch_Table)/_NEXT_CMD_REL
                        BRA     PNR_ParseFinishedAll
PNR_BranchTableEnd      EQU     $
_NumberOfPNR_ProcessStates      EQU     (PNR_BranchTableEnd-PNR_Branch_Table)/_NEXT_CMD_REL
PNR_BranchError:                
; System error
                        MOVLW   _PNR_BranchError        ; error code
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
PNR_ParsePrefix:
; verify current char
                        RCALL   GetPNR_Char
                        IORLW   0x00
                        BZ      PNR_ParsePrefixFinOk    ; finished OK
; compare current
                        SUBWF   PNR_TempChar,w
                        BNZ     PNR_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PNR_ParsePrefixFinOk0:
                        INCF    PNR_CharOffset,f
                        BRA     PNR_ParsePrefixRet
PNR_ParsePrefixFinErr:
; try to verify as the first
                        CLRF    PNR_CharOffset
                        RCALL   GetPNR_Char
                        SUBWF   PNR_TempChar,w
                        BZ      PNR_ParsePrefixFinOk0
                        BRA     PNR_ParsePrefixRet
PNR_ParsePrefixFinOk:
                        MOVLW   _PNR_ParseFirstParam
                        MOVWF   PNR_State
                        BRA     PNR_ParseFirstParam
PNR_ParsePrefixRet:
                        RETURN
;--------------------------------------------------------------------
; in: PNR_CharOffset
; out: W: expected char (depending on PNR_CharOffset)
; <CR><LF>+CREG:' '
GetPNR_Char:
                        MOVF    PNR_CharOffset,w
                        SUBLW   _GetPNR_DataLength      ; 
                        BNC     GetPNR_CharError
                        MOVLW   HIGH    ME_GetPNR_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetPNR_CharTable
                        ADDWF   PNR_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetPNR_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetPNR_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'R','E'
                        DB      'G',':'
                        DB      ' ',0x00
_GetPNR_DataLength      EQU     0x09

;--------------------------------------------------------------------
PNR_ParseFirstParam:
                        MOVF    PNR_TempChar,w
                        SUBLW   CR
                        BZ      PNR_ParseFirstParamFinAll
                        MOVF    PNR_TempChar,w
                        SUBLW   ','
                        BZ      PNR_ParseFirstParamFin

                        MOVFF   FirstParam,Digit8
                        MOVF    PNR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      PNR_ParseFirstParamErr
                        MOVFF   Digit8,FirstParam
; continue to parse next char
                        BRA     PNR_ParseFirstParamRet
; all parsing finished
PNR_ParseFirstParamFinAll:
                        MOVLW   _PNR_ParseFinished
                        MOVWF   PNR_State
                        BRA     PNR_ParseFirstParamRet
; parsing of current parameter finished
PNR_ParseFirstParamFin:
                        MOVLW   _PNR_ParseNetRegStatus
                        MOVWF   PNR_State
                        BRA     PNR_ParseFirstParamRet
; incorrect parameter value (not decimal digit)
PNR_ParseFirstParamErr:
                        MOVLW   _PNR_ParseFinishedErr
                        MOVWF   PNR_State
                        BRA     PNR_ParseFirstParamRet
PNR_ParseFirstParamRet:
                        RETURN
;--------------------------------------------------------------------
PNR_ParseNetRegStatus:
                        MOVF    PNR_TempChar,w
                        SUBLW   CR
                        BZ      PNR_ParseNetRegStatusFinAll
                        MOVF    PNR_TempChar,w
                        SUBLW   ','
                        BZ      PNR_ParseNetRegStatusFin

                        MOVFF   NetRegStatus,Digit8
                        MOVF    PNR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      PNR_ParseNetRegStatusErr
                        MOVFF   Digit8,NetRegStatus
; continue to parse next char
                        BRA     PNR_ParseNetRegStatusRet
; all parsing finished
PNR_ParseNetRegStatusFinAll:
                        MOVLW   _PNR_ParseFinished
                        MOVWF   PNR_State
                        BRA     PNR_ParseNetRegStatusRet
; parsing of current parameter finished
PNR_ParseNetRegStatusFin:
                        MOVLW   _PNR_ParseLAC
                        MOVWF   PNR_State
                        BRA     PNR_ParseNetRegStatusRet
; incorrect parameter value (not decimal digit)
PNR_ParseNetRegStatusErr:
                        MOVLW   _PNR_ParseFinishedErr
                        MOVWF   PNR_State
                        BRA     PNR_ParseNetRegStatusRet
PNR_ParseNetRegStatusRet:
                        RETURN
;--------------------------------------------------------------------
ParseTimeStringInit:
                        LFSR    FSR1,ME_TimeString
                        MOVFF   FSR1H,GPN_TextAddrH
                        MOVFF   FSR1L,GPN_TextAddrL
                        CLRF    POSTINC1
                        MOVF    POSTDEC1,w
                        MOVLW   _PTS_ParsePrefix
                        MOVWF   PTS_State
                        CLRF    PTS_CharOffset
;                       CLRF    QuoteCount
                        RETURN

;--------------------------------------------------------------------
PrintTimeString:
                        BTFSS   TraceToTerminalFlag,_TraceDebugMessagesFlag
                        BRA     PrintTimeStringRet
                CALL    QT_DisplayCRLF
                MOVLW   'T'
                CALL    QT_SendChar
                MOVLW   'S'
                CALL    QT_SendChar
                MOVLW   ':'
                CALL    QT_SendChar
                        LFSR    FSR1,ME_TimeString
PrintTimeString01:
                        MOVF    POSTINC1,w
                        BZ      PrintTimeStringFin
                        CALL    QT_SendChar
                        BRA     PrintTimeString01
PrintTimeStringFin:
                CALL    QT_DisplayCRLF
PrintTimeStringRet:
                        RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_TimeString
; out: zero flag is set if ok
; mod: FSR1
ParseTimeString:
; keep char
                        MOVWF   PTS_TempChar
                        RCALL   ParseTimeStringBr
; verify result
                        MOVLW   _PTS_ParseFinished
                        SUBWF   PTS_State,w
                        BZ      ParseTimeString01
ParseTimeStringNA:
; restore char
                        MOVF    PTS_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseTimeString01:
                        BRA     ParseTimeStringOk
;                       BRA     ParseTimeStringNA
ParseTimeStringOk:
                        MOVF    PNR_TempChar,w
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
; in: ME_TimeString
; out: ME_TimeYY, ME_TimeMM, ME_TimeDD, ME_TimeHours, ME_TimeMinutes, ME_TimeSeconds
; (currently ME_TimeDD only)
; mod: FSR2
; out: zero flag is set if OK
ReadTimeStringValues:
; initialize variables
                        LFSR    FSR2,ME_TimeString
                        CLRF    ME_TimeYY
                        CLRF    ME_TimeMM
                        CLRF    ME_TimeDD
                        CLRF    ME_TimeHours
                        CLRF    ME_TimeMinutes
; Read ME_TimeYY
ReadTimeStringValues01:
; check for EOL
                        MOVF    INDF2,w
                        SUBLW   0x00
                        BZ      ReadTimeStringValuesRetFin
; check for delimeter
                        MOVF    INDF2,w
                        SUBLW   '/'
                        BZ      ReadTimeStringValues02s
                        MOVFF   ME_TimeYY,Digit8
                        MOVF    POSTINC2,w
                        CALL    ParseParamDecimal8
                        BZ      ReadTimeStringValuesRetErr
                        MOVFF   Digit8,ME_TimeYY
                        BRA     ReadTimeStringValues01
; Read ME_TimeMM
ReadTimeStringValues02s:
                        MOVF    POSTINC2,w      ; dummy read
ReadTimeStringValues02:
; check for EOL
                        MOVF    INDF2,w
                        SUBLW   0x00
                        BZ      ReadTimeStringValuesRetFin
; check for delimeter
                        MOVF    INDF2,w
                        SUBLW   '/'
                        BZ      ReadTimeStringValues03s
                        MOVFF   ME_TimeMM,Digit8
                        MOVF    POSTINC2,w
                        CALL    ParseParamDecimal8
                        BZ      ReadTimeStringValuesRetErr
                        MOVFF   Digit8,ME_TimeMM
                        BRA     ReadTimeStringValues02
; Read ME_TimeDD
ReadTimeStringValues03s:
                        MOVF    POSTINC2,w      ; dummy read
ReadTimeStringValues03:
; check for EOL
                        MOVF    INDF2,w
                        SUBLW   0x00
                        BZ      ReadTimeStringValuesRetFin
; check for delimeter
                        MOVF    INDF2,w
                        SUBLW   ','
                        BZ      ReadTimeStringValues04s
                        MOVFF   ME_TimeDD,Digit8
                        MOVF    POSTINC2,w
                        CALL    ParseParamDecimal8
                        BZ      ReadTimeStringValuesRetErr
                        MOVFF   Digit8,ME_TimeDD
                        BRA     ReadTimeStringValues03
ReadTimeStringValues04s:
; Read ME_TimeHours
                        MOVF    POSTINC2,w      ; dummy read
ReadTimeStringValues04:
; check for EOL
                        MOVF    INDF2,w
                        SUBLW   0x00
                        BZ      ReadTimeStringValuesRetFin
; check for delimeter
                        MOVF    INDF2,w
                        SUBLW   ':'
                        BZ      ReadTimeStringValues05s
                        MOVFF   ME_TimeHours,Digit8
                        MOVF    POSTINC2,w
                        CALL    ParseParamDecimal8
                        BZ      ReadTimeStringValuesRetErr
                        MOVFF   Digit8,ME_TimeHours
                        BRA     ReadTimeStringValues04
ReadTimeStringValues05s:
; Read ME_TimeMinutes
                        MOVF    POSTINC2,w      ; dummy read
ReadTimeStringValues05:
; check for EOL
                        MOVF    INDF2,w
                        SUBLW   0x00
                        BZ      ReadTimeStringValuesRetFin
; check for delimeter
                        MOVF    INDF2,w
                        SUBLW   ':'
                        BZ      ReadTimeStringValues06s
                        MOVFF   ME_TimeMinutes,Digit8
                        MOVF    POSTINC2,w
                        CALL    ParseParamDecimal8
                        BZ      ReadTimeStringValuesRetErr
                        MOVFF   Digit8,ME_TimeMinutes
                        BRA     ReadTimeStringValues05
ReadTimeStringValues06s:
                        MOVF    POSTINC2,w      ; dummy read
; $$$ other parameters
ReadTimeStringValuesRetFin:
; verify parameters
ReadTimeStringValuesRetOk:
                        BSF     STATUS,Z
                        RETLW   0x00
ReadTimeStringValuesRetErr:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
ParseTimeStringBr:
                        MOVLW   _NumberOfPTS_ProcessStates
                        SUBWF   PTS_State,w                     ; W:=State-nn
;                       BTFSC   STATUS,C
                        BC      PTS_BranchError         ; C=0 if (-)
                        MOVF    PTS_State,w
#if _NEXT_CMD_REL==2
                        ADDWF   PTS_State,w
#else
        ERROR
#endif
                        MOVWF   PTS_Offset

                        MOVLW   LOW PTS_Branch_Table    ;
                        ADDWF   PTS_Offset,f            ;
                        MOVLW   HIGH PTS_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    PTS_Offset,w            
                        MOVWF   PCL                     ; load computed offset in PCL
PTS_Branch_Table:
_PTS_ParsePrefix        EQU     ($-PTS_Branch_Table)/_NEXT_CMD_REL
                        BRA     PTS_ParsePrefix
_PTS_ParseQuoteBegin    EQU     ($-PTS_Branch_Table)/_NEXT_CMD_REL
                        BRA     PTS_ParseQuoteBegin
_PTS_ParseTime          EQU     ($-PTS_Branch_Table)/_NEXT_CMD_REL
                        BRA     PTS_ParseTime
_PTS_ParseFinishedErr   EQU     ($-PTS_Branch_Table)/_NEXT_CMD_REL
                        BRA     PTS_ParseFinishedErr
_PTS_ParseFinished      EQU     ($-PTS_Branch_Table)/_NEXT_CMD_REL
                        BRA     PTS_ParseFinished
_PTS_ParseFinishedAll   EQU     ($-PTS_Branch_Table)/_NEXT_CMD_REL
                        BRA     PTS_ParseFinishedAll
PTS_BranchTableEnd      EQU     $
_NumberOfPTS_ProcessStates      EQU     (PTS_BranchTableEnd-PTS_Branch_Table)/_NEXT_CMD_REL
PTS_BranchError:                
; System error
                        MOVLW   _PTS_BranchError        ; error code
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
PTS_ParsePrefix:
; verify current char
                        RCALL   GetPTS_Char
                        IORLW   0x00
                        BZ      PTS_ParsePrefixFinOk    ; finished OK
; compare current
                        SUBWF   PTS_TempChar,w
                        BNZ     PTS_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PTS_ParsePrefixFinOk0:
                        INCF    PTS_CharOffset,f
                        BRA     PTS_ParsePrefixRet
PTS_ParsePrefixFinErr:
; try to verify as the first
                        CLRF    PTS_CharOffset
                        RCALL   GetPTS_Char
                        SUBWF   PTS_TempChar,w
                        BZ      PTS_ParsePrefixFinOk0
                        BRA     PTS_ParsePrefixRet
PTS_ParsePrefixFinOk:
                        MOVLW   _PTS_ParseQuoteBegin
                        MOVWF   PTS_State
                        BRA     PTS_ParseQuoteBegin
PTS_ParsePrefixRet:
                        RETURN
;--------------------------------------------------------------------
PTS_ParseQuoteBegin:
                        MOVF    PTS_TempChar,w
                        SUBLW   '"'
                        BZ      PTS_ParseQuoteBeginFin
; continue to parse next char
                        BRA     PTS_ParseQuoteBeginErr
; parsing of current parameter finished
PTS_ParseQuoteBeginFin:
                        MOVLW   _PTS_ParseTime
                        MOVWF   PTS_State
                        BRA     PTS_ParseQuoteBeginRet
; incorrect parameter value (not quote)
PTS_ParseQuoteBeginErr:
                        MOVLW   _PTS_ParseFinishedErr
                        MOVWF   PTS_State
                        BRA     PTS_ParseQuoteBeginRet
PTS_ParseQuoteBeginRet:
                        RETURN

;--------------------------------------------------------------------
; in: PTS_CharOffset
; out: W: expected char (depending on PNR_CharOffset)
; <CR><LF>+CCLK:' '
GetPTS_Char:
                        MOVF    PTS_CharOffset,w
                        SUBLW   _GetPTS_DataLength      ; 
                        BNC     GetPTS_CharError
                        MOVLW   HIGH    ME_GetPTS_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetPTS_CharTable
                        ADDWF   PTS_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetPTS_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetPTS_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'C','L'
                        DB      'K',':'
                        DB      ' ',0x00
_GetPTS_DataLength      EQU     0x09

;--------------------------------------------------------------------
PTS_ParseTime:
                        MOVF    PTS_TempChar,w
                        SUBLW   '"'
                        BZ      PTS_ParseTimeFin
; place to buffer
                        MOVFF   GPN_TextAddrH,FSR1H
                        MOVFF   GPN_TextAddrL,FSR1L
                        MOVFF   PTS_TempChar,POSTINC1
                        MOVFF   FSR1H,GPN_TextAddrH
                        MOVFF   FSR1L,GPN_TextAddrL
; verify range
; $$$
; continue to parse next char
                        BRA     PTS_ParseTimeRet
; parsing of current parameter finished
PTS_ParseTimeFin:
; zero-terminate buffer
                        CLRF    POSTINC1
                        MOVLW   _PTS_ParseFinished
                        MOVWF   PTS_State
                        BRA     PTS_ParseTimeRet
PTS_ParseTimeErr:
                        MOVLW   _PTS_ParseFinishedErr
                        MOVWF   PTS_State
                        BRA     PTS_ParseTimeRet
PTS_ParseTimeRet:
                        RETURN
;--------------------------------------------------------------------
PTS_ParseFinishedAll:
PTS_ParseFinishedErr:
PTS_ParseFinished:
                        RETURN

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
                        CALL    ConvertCharToDigit
                        BZ      PNR_ParseParamDecimal8_Err
                        MOVWF   temp
; check range
                        MOVLW   D'9'+1
                        SUBWF   temp,w
                        BNC     PNR_ParseParamDecimal8_Nxt      ; temp<10 (0..9)
; range error
                        BRA     PNR_ParseParamDecimal8_Err
PNR_ParseParamDecimal8_Nxt:
; Param*=D'10'
                        MOVF    Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        ADDWF   Digit8,w
                        MOVWF   Digit8
; + detected digit
                        ADDWF   temp,w
                        ADDWF   Digit8,f
; overflow check
                        BC      PNR_ParseParamDecimal8_Overflow
; OK
                        BCF     STATUS,Z
                        RETLW   0x00
PNR_ParseParamDecimal8_Overflow:
                        MOVLW   _PNR_ParseParamDecimal8_Overflow
                        CALL    CriticalErrorNQT
; clear result on error
                        CLRF    Digit8
                        BRA     PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; in: current char ('0'..'9', 'A','F' expected)
; out: zero flag is set if error
; in/out: Hex16H, Hex16L
ParseParamHex16:
                        CALL    ConvertCharToHex
                        BZ      PNR_ParseParamHex16_Err
                        MOVWF   temp
; check range
PNR_ParseParamHex16_Nxt:
; overflow check
                        MOVLW   0xF0
                        ANDWF   Hex16H,w
                        BNZ     PNR_ParseParamHex16_Overflow
; Param*=D'16'
                        SWAPF   Hex16H,f
                        MOVLW   0xF0
                        ANDWF   Hex16H,f
                        SWAPF   Hex16L,f
                        MOVLW   0x0F
                        ANDWF   Hex16L,w
                        IORWF   Hex16H,f
                        MOVLW   0xF0
                        ANDWF   Hex16L,f
; + detected digit
                        MOVF    temp,w
                        ADDWF   Hex16L,f
; OK
                        BCF     STATUS,Z
                        RETLW   0xFF
PNR_ParseParamHex16_Overflow:
                        MOVLW   _PNR_ParseParamHex16_Overflow
                        CALL    CriticalErrorNQT
                        BRA     PNR_ParseParamHex16_Err
; incorrect parameter value (not hex digit)
PNR_ParseParamHex16_Err:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
PNR_ParseLAC:
                        MOVF    PNR_TempChar,w
                        SUBLW   CR
                        BZ      PNR_ParseLAC_FinAll
                        MOVF    PNR_TempChar,w
                        SUBLW   ','
                        BZ      PNR_ParseLAC_Fin
; ignore quote mark
; needs correction sometime later
                        MOVF    PNR_TempChar,w
                        SUBLW   '"'
                        BZ      PNR_ParseLAC_Next
                        MOVFF   CurrentLAC+0,Hex16L
                        MOVFF   CurrentLAC+1,Hex16H
                        MOVF    PNR_TempChar,w
                        CALL    ParseParamHex16
                        BZ      PNR_ParseLAC_Err
                        MOVFF   Hex16L,CurrentLAC+0
                        MOVFF   Hex16H,CurrentLAC+1
PNR_ParseLAC_Next:
; continue to parse next char
                        BRA     PNR_ParseLAC_Ret
; all parsing finished
PNR_ParseLAC_FinAll:
                        MOVLW   _PNR_ParseFinished
                        MOVWF   PNR_State
                        BRA     PNR_ParseLAC_Ret
; parsing of current parameter finished
PNR_ParseLAC_Fin:
                        MOVLW   _PNR_ParseCID
                        MOVWF   PNR_State
                        BRA     PNR_ParseLAC_Ret
; incorrect parameter value (not hex digit)
PNR_ParseLAC_Err:
                        MOVLW   _PNR_ParseFinishedErr
                        MOVWF   PNR_State
                        BRA     PNR_ParseLAC_Ret
PNR_ParseLAC_Ret:
                        RETURN
;--------------------------------------------------------------------
PNR_ParseCID:
                        MOVF    PNR_TempChar,w
                        SUBLW   CR
                        BZ      PNR_ParseCID_FinAll
                        MOVF    PNR_TempChar,w
                        SUBLW   ','
                        BZ      PNR_ParseCID_Fin
; ignore quote mark
; needs correction sometime later
                        MOVF    PNR_TempChar,w
                        SUBLW   '"'
                        BZ      PNR_ParseCID_Next
                        MOVFF   CurrentCID+0,Hex16L
                        MOVFF   CurrentCID+1,Hex16H
                        MOVF    PNR_TempChar,w
                        CALL    ParseParamHex16
                        BZ      PNR_ParseCID_Err
                        MOVFF   Hex16L,CurrentCID+0
                        MOVFF   Hex16H,CurrentCID+1
PNR_ParseCID_Next:
; continue to parse next char
                        BRA     PNR_ParseCID_Ret
; all parsing finished
PNR_ParseCID_FinAll:
                        MOVLW   _PNR_ParseFinished
                        MOVWF   PNR_State
                        BRA     PNR_ParseCID_Ret
; parsing of current parameter finished
PNR_ParseCID_Fin:
                        MOVLW   _PNR_ParseFinished      ; no more parameters expected
                        MOVWF   PNR_State
                        BRA     PNR_ParseCID_Ret
; incorrect parameter value (not hex digit)
PNR_ParseCID_Err:
                        MOVLW   _PNR_ParseFinishedErr
                        MOVWF   PNR_State
                        BRA     PNR_ParseCID_Ret
PNR_ParseCID_Ret:
                        RETURN
;--------------------------------------------------------------------
PNR_ParseFinishedErr:
                        RETURN
;--------------------------------------------------------------------
PNR_ParseFinished:
; do nothing
                        RETURN
;--------------------------------------------------------------------
PNR_ParseFinishedAll:
                        RETURN

;--------------------------------------------------------------------
ParseCBC_Init:
                        MOVLW   0x00
                        MOVFF   WREG,ME_BatteryStatus
                        MOVFF   WREG,ME_BatteryChargeLevelTemp

                        CLRF    PCBC_CharOffset
                        MOVLW   _PCBC_ParsePrefix
                        MOVWF   PCBC_State

                        RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_BatteryStatus,ME_BatteryChargeLevelTemp
; out: ME_BatteryChargeLevel (when finished OK)
; out: zero flag is set if we have a valid result
ParseCBC:
; keep char
                        MOVWF   PCBC_TempChar
                        RCALL   ParseCBC_Br
; verify result
                        MOVLW   _PCBC_ParseFinished
                        SUBWF   PCBC_State,w
                        BZ      ParseCBC_01
                        MOVLW   _PCBC_ParseFinishedAll
                        SUBWF   PCBC_State,w
                        BZ      ParseCBC_01
ParseCBC_NA:
; restore char
                        MOVF    PCBC_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseCBC_01:
; verify ME_BatteryStatus
                        MOVFF   ME_BatteryStatus,WREG
                        SUBLW   0x00            ; ME is supplied from battery
                        BZ      ParseCBC_01a    ;ParseCBC_RetOk
                        MOVFF   ME_BatteryStatus,WREG
                        SUBLW   0x01            ; ME has battery but is not supplied from there
                        BZ      ParseCBC_01a    ;ParseCBC_RetOk
                        BRA     ParseCBC_NA
; ME_BatteryStatusOk
ParseCBC_01a:
; verify ME_BatteryChargeLevelTemp
                        MOVFF   ME_BatteryChargeLevelTemp,WREG
                        SUBLW   D'100'+1        ; ME is supplied from battery
                        BC      ParseCBC_RetOk
                        BRA     ParseCBC_NA     ; out of range
ParseCBC_RetOk:
                MOVFF   ME_BatteryChargeLevelTemp,ME_BatteryChargeLevel
                        MOVF    PCBC_TempChar,w
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
ParseCBC_Br:
                        MOVLW   _NumberOfPCBC_ProcessStates
                        SUBWF   PCBC_State,w                    ; W:=State-nn
;                       BTFSC   STATUS,C
                        BC      PCBC_BranchError                ; C=0 if (-)
                        MOVF    PCBC_State,w
#if _NEXT_CMD_REL==2
                        ADDWF   PCBC_State,w
#else
        ERROR
#endif
                        MOVWF   PCBC_Offset

                        MOVLW   LOW PCBC_Branch_Table   ;
                        ADDWF   PCBC_Offset,f           ;
                        MOVLW   HIGH PCBC_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    PCBC_Offset,w           
                        MOVWF   PCL                     ; load computed offset in PCL
PCBC_Branch_Table:
_PCBC_ParsePrefix       EQU     ($-PCBC_Branch_Table)/_NEXT_CMD_REL
                        BRA     PCBC_ParsePrefix
_PCBC_ParseFirstParam   EQU     ($-PCBC_Branch_Table)/_NEXT_CMD_REL
                        BRA     PCBC_ParseFirstParam
_PCBC_ParseSecondParam  EQU     ($-PCBC_Branch_Table)/_NEXT_CMD_REL
                        BRA     PCBC_ParseSecondParam
_PCBC_ParseFinishedErr  EQU     ($-PCBC_Branch_Table)/_NEXT_CMD_REL
                        BRA     PCBC_ParseFinishedErr
_PCBC_ParseFinished     EQU     ($-PCBC_Branch_Table)/_NEXT_CMD_REL
                        BRA     PCBC_ParseFinished
_PCBC_ParseFinishedAll  EQU     ($-PCBC_Branch_Table)/_NEXT_CMD_REL
                        BRA     PCBC_ParseFinishedAll
PCBC_BranchTableEnd     EQU     $
_NumberOfPCBC_ProcessStates     EQU     (PCBC_BranchTableEnd-PCBC_Branch_Table)/_NEXT_CMD_REL
PCBC_BranchError:               
; System error
                        MOVLW   _PCBC_BranchError       ; error code
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
PCBC_ParsePrefix:
; verify current char
                        RCALL   GetPCBC_Char
                        IORLW   0x00
                        BZ      PCBC_ParsePrefixFinOk   ; finished OK
; compare current
                        SUBWF   PCBC_TempChar,w
                        BNZ     PCBC_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PCBC_ParsePrefixFinOk0:
                        INCF    PCBC_CharOffset,f
                        BRA     PCBC_ParsePrefixRet
PCBC_ParsePrefixFinErr:
; try to verify as the first
                        CLRF    PCBC_CharOffset
                        RCALL   GetPCBC_Char
                        SUBWF   PCBC_TempChar,w
                        BZ      PCBC_ParsePrefixFinOk0
                        BRA     PCBC_ParsePrefixRet
PCBC_ParsePrefixFinOk:
                        MOVLW   _PCBC_ParseFirstParam
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseFirstParam
PCBC_ParsePrefixRet:
                        RETURN
;--------------------------------------------------------------------
; in: PCBC_CharOffset
; out: W: expected char (depending on PCBC_CharOffset)
; <CR><LF>+CBC:' '
GetPCBC_Char:
                        MOVF    PCBC_CharOffset,w
                        SUBLW   _GetPCBC_DataLength     ; 
                        BNC     GetPCBC_CharError
                        MOVLW   HIGH    ME_GetPCBC_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetPCBC_CharTable
                        ADDWF   PCBC_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetPCBC_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetPCBC_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'B','C'
                        DB      ':',' '
                        DB      0x00,0x00
_GetPCBC_DataLength     EQU     0x08

;--------------------------------------------------------------------
PCBC_ParseFirstParam:
                        MOVF    PCBC_TempChar,w
                        SUBLW   CR
                        BZ      PCBC_ParseFirstParamFinAll
                        MOVF    PCBC_TempChar,w
                        SUBLW   ','
                        BZ      PCBC_ParseFirstParamFin

                        MOVFF   ME_BatteryStatus,Digit8
                        MOVF    PCBC_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      PCBC_ParseFirstParamErr
                        MOVFF   Digit8,ME_BatteryStatus
; continue to parse next char
                        BRA     PCBC_ParseFirstParamRet
; all parsing finished
PCBC_ParseFirstParamFinAll:
                        MOVLW   _PCBC_ParseFinished
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseFirstParamRet
; parsing of current parameter finished
PCBC_ParseFirstParamFin:
                        MOVLW   _PCBC_ParseSecondParam
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseFirstParamRet
; incorrect parameter value (not decimal digit)
PCBC_ParseFirstParamErr:
                        MOVLW   _PCBC_ParseFinishedErr
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseFirstParamRet
PCBC_ParseFirstParamRet:
                        RETURN

;--------------------------------------------------------------------
PCBC_ParseSecondParam:
                        MOVF    PCBC_TempChar,w
                        SUBLW   CR
                        BZ      PCBC_ParseSecondParamFinAll
                        MOVF    PCBC_TempChar,w
                        SUBLW   ','
                        BZ      PCBC_ParseSecondParamFin

                        MOVFF   ME_BatteryChargeLevelTemp,Digit8
                        MOVF    PCBC_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      PCBC_ParseSecondParamErr
                        MOVFF   Digit8,ME_BatteryChargeLevelTemp
; continue to parse next char
                        BRA     PCBC_ParseSecondParamRet
; all parsing finished
PCBC_ParseSecondParamFinAll:
                        MOVLW   _PCBC_ParseFinished
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseSecondParamRet
; parsing of current parameter finished
PCBC_ParseSecondParamFin:
                        MOVLW   _PCBC_ParseFinished
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseSecondParamRet
; incorrect parameter value (not decimal digit)
PCBC_ParseSecondParamErr:
                        MOVLW   _PCBC_ParseFinishedErr
                        MOVWF   PCBC_State
                        BRA     PCBC_ParseSecondParamRet
PCBC_ParseSecondParamRet:
                        RETURN

;--------------------------------------------------------------------
PCBC_ParseFinishedErr:
                        RETURN
;--------------------------------------------------------------------
PCBC_ParseFinished:
; do nothing
                        RETURN
;--------------------------------------------------------------------
PCBC_ParseFinishedAll:
                        RETURN

;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:  w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
                        MOVWF   temp
                        SUBLW   0x0F
                        BNC     ConvertHexToCharErr

                        MOVF    temp,w
                        SUBLW   0x09
                        BNC     ConvertHexToChar1
                        MOVLW   '0'
ConvertHexToChar0:
                        ADDWF   temp,w
ConvertHexToCharRet:
                        BCF     STATUS,Z
                        RETURN
ConvertHexToChar1:
                        MOVLW   'A'-0x0A
                        BRA     ConvertHexToChar0                       
ConvertHexToCharErr:
                        MOVF    temp,w
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: W [0x00..0x09]
; out: zero flag is set if error (W is out of range)
ConvertDigitToChar:
                        MOVWF   temp
; check for allowable '0'..'9'
                        MOVLW   0x09+1
                        SUBWF   temp,w
                        BC      ConvertDigitToCharErr
                        MOVLW   '0'
                        ADDWF   temp,w
; number char verified ok
                        BCF     STATUS,Z
                        RETURN
ConvertDigitToCharErr:
                        MOVF    temp,w
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
ParseReadSMS_ResponseInit:
                        MOVLW   _SMSR_ParsePrefix
                        MOVWF   SMSR_ParseState
                        CLRF    SMSR_CharOffset
                        CLRF    SMS_Stat
                        CLRF    SMS_Alpha
                        CLRF    SMS_Length
;
                        CLRF    SMS_LengthOfSMSC_Info
                        CLRF    SMS_TypeOfAddressOfSenderNumber
; init SMS_ServCenterNumber
                        LFSR    FSR1,SMS_ServCenterNumber
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
; Parse answer of this type:
; +CMGR: <stat>,,<length><CR><LF>PDU<CR><LF>
; out: 
;  SMS_ServCenterNumber
;  PDU_BinaryDataBuffer
ParseReadSMS_Response:
; keep char
                        MOVWF   SMSR_TempChar
                        CALL    ME_ParseSMSR_Br
; verify result
                        MOVLW   _SMSR_ParseFinished
                        SUBWF   SMSR_ParseState,w
                        BZ      ParseSMSR_01
                        MOVLW   _SMSR_ParseFinishedAll
                        SUBWF   SMSR_ParseState,w
                        BZ      ParseSMSR_01
; result is unsuccessful
ParseSMSR_NA:
; restore char
                        MOVF    SMSR_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseSMSR_01:
; verify parameters
#if 0
; display parameters
                CALL    QT_DisplayCRLF
                MOVLW   '['
                CALL    QT_SendChar
                MOVF    SMS_Stat,w
                CALL    DisplayHexValue

                MOVLW   '-'
                CALL    QT_SendChar
                MOVF    SMS_Alpha,w
                CALL    DisplayHexValue

                MOVLW   '-'
                CALL    QT_SendChar
                MOVF    SMS_Length,w
                CALL    DisplayHexValue

                MOVLW   ']'
                CALL    QT_SendChar
                CALL    QT_DisplayCRLF
#endif
;                       BRA     ParseSMSR_NA
ParseSMSR_RetOk:
                        MOVF    SMSR_TempChar,w
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
ME_ParseSMSR_Br:
                        MOVLW   _NumberOfSMSR_ProcessStates
                        SUBWF   SMSR_ParseState,w                       ; W:=State-nn
                        BTFSC   STATUS,C
                        BRA     SMSR_BranchError                ; C=0 if (-)
                        MOVF    SMSR_ParseState,w
#if _NEXT_CMD_REL==2
                        ADDWF   SMSR_ParseState,w
#else
        ERROR
#endif
                        MOVWF   SMSR_Offset

                        MOVLW   LOW SMSR_Branch_Table   ;
                        ADDWF   SMSR_Offset,f           ;
                        MOVLW   HIGH SMSR_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    SMSR_Offset,w           
                        MOVWF   PCL                     ; load computed offset in PCL
SMSR_Branch_Table:
_SMSR_ParsePrefix       EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParsePrefix
_SMSR_ParseStat         EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseStat
_SMSR_ParseAlpha        EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseAlpha
_SMSR_ParseLength       EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseLength
_SMSR_ParsePDU_ExpectLF EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParsePDU_ExpectLF
_SMSR_ParseSMSC_Len     EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseSMSC_Len
_SMSR_ParseSMSC_TOA     EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseSMSC_TOA
_SMSR_ParseSMSC_Number  EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseSMSC_Number
_SMSR_ParsePDU          EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParsePDU
_SMSR_ParseFinLF        EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseFinLF
_SMSR_ParseFinished     EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseFinished
_SMSR_ParseFinishedErr  EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseFinishedErr
_SMSR_ParseFinishedAll  EQU     ($-SMSR_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSR_ParseFinishedAll
SMSR_BranchTableEnd     EQU     $
_NumberOfSMSR_ProcessStates     EQU     (SMSR_BranchTableEnd-SMSR_Branch_Table)/_NEXT_CMD_REL
SMSR_BranchError:               
; System error
                        MOVLW   _SMSR_BranchError       ; error code
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
SMSR_ParsePrefix:
; verify current char
                        CALL    GetSMSR_Char
                        IORLW   0x00
                        BZ      SMSR_ParsePrefixFinOk   ; finished OK
; compare current
                        SUBWF   SMSR_TempChar,w
                        BNZ     SMSR_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
SMSR_ParsePrefixFinOk0:
                        INCF    SMSR_CharOffset,f
                        BRA     SMSR_ParsePrefixRet
SMSR_ParsePrefixFinErr:
; try to verify as the first
                        CLRF    SMSR_CharOffset
                        CALL    GetSMSR_Char
                        SUBWF   SMSR_TempChar,w
                        BZ      SMSR_ParsePrefixFinOk0
                        BRA     SMSR_ParsePrefixRet
SMSR_ParsePrefixFinOk:
                        MOVLW   _SMSR_ParseStat
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseStat
SMSR_ParsePrefixRet:
                        RETURN
;--------------------------------------------------------------------
; in: SMSR_CharOffset
; out: W: expected char (depending on SMSR_CharOffset)
; <CR><LF>+CMGR:' '
GetSMSR_Char:
                        MOVF    SMSR_CharOffset,w
                        SUBLW   _GetSMSR_DataLength     ; 
                        BNC     GetSMSR_CharError
                        MOVLW   HIGH    ME_GetSMSR_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetSMSR_CharTable
                        ADDWF   SMSR_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetSMSR_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetSMSR_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'M','G'
                        DB      'R',':'
                        DB      ' ',0x00
_GetSMSR_DataLength     EQU     0x09
;--------------------------------------------------------------------
; in/out: SMS_Stat
SMSR_ParseStat:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
                        BZ      SMSR_ParseStatFinAll
                        MOVF    SMSR_TempChar,w
                        SUBLW   ','
                        BZ      SMSR_ParseStatFin

                        MOVFF   SMS_Stat,Digit8
                        MOVF    SMSR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSR_ParseStatErr
                        MOVFF   Digit8,SMS_Stat
; continue to parse next char
                        BRA     SMSR_ParseStatRet
; all parsing finished
SMSR_ParseStatFinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseStatRet
; parsing of current parameter finished
SMSR_ParseStatFin:
                        MOVLW   _SMSR_ParseAlpha
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseStatRet
; incorrect parameter value (not decimal digit)
SMSR_ParseStatErr:
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseStatRet
SMSR_ParseStatRet:
                        RETURN
;--------------------------------------------------------------------
; in/out: SMS_Alpha
SMSR_ParseAlpha:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
                        BZ      SMSR_ParseAlphaFinAll
                        MOVF    SMSR_TempChar,w
                        SUBLW   ','
                        BZ      SMSR_ParseAlphaFin

                        MOVFF   SMS_Alpha,Digit8
                        MOVF    SMSR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSR_ParseAlphaErr
                        MOVFF   Digit8,SMS_Alpha
; continue to parse next char
                        BRA     SMSR_ParseAlphaRet
; all parsing finished
SMSR_ParseAlphaFinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseAlphaRet
; parsing of current parameter finished
SMSR_ParseAlphaFin:
                        MOVLW   _SMSR_ParseLength
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseAlphaRet
; incorrect parameter value (not decimal digit)
SMSR_ParseAlphaErr:
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseAlphaRet
SMSR_ParseAlphaRet:
                        RETURN
;--------------------------------------------------------------------
; in/out: SMS_Length
SMSR_ParseLength:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
;                       BZ      SMSR_ParseLengthFinAll
;                       MOVF    SMSR_TempChar,w
;                       SUBLW   ','
                        BZ      SMSR_ParseLengthFin
; verify length
                        MOVFF   SMS_Length,Digit8
                        MOVF    SMSR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSR_ParseLengthErr
                        MOVFF   Digit8,SMS_Length
; continue to parse next char
                        BRA     SMSR_ParseLengthRet
; all parsing finished
SMSR_ParseLengthFinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseLengthRet
; parsing of current parameter finished
SMSR_ParseLengthFin:
                        MOVLW   _SMSR_ParsePDU_ExpectLF
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseLengthRet
; incorrect parameter value (not decimal digit)
SMSR_ParseLengthErr:
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseLengthRet
SMSR_ParseLengthRet:
                        RETURN
;--------------------------------------------------------------------
SMSR_ParsePDU_ExpectLF:
                        MOVF    SMSR_TempChar,w
                        SUBLW   LF
                        BNZ     SMSR_ParsePDU_ExpectLF_FinAll
; change state
                        MOVLW   _SMSR_ParseSMSC_Len
                        MOVWF   SMSR_ParseState
; init variables
                        BSF     Flag,_LowOrHigh
                        CLRF    SMSR_TempLength
                        MOVF    SMSR_TempChar,w
                        BRA     SMSR_ParsePDU_ExpectLF_Ret
; all parsing finished
SMSR_ParsePDU_ExpectLF_FinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParsePDU_ExpectLF_Ret
SMSR_ParsePDU_ExpectLF_Ret:
                        RETURN
;--------------------------------------------------------------------
; in/out: SMS_LengthOfSMSC_Info
SMSR_ParseSMSC_Len:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
                        BZ      SMSR_ParseSMSC_LenFinAll
;                       MOVF    SMSR_TempChar,w
;                       SUBLW   ','
;                       BZ      SMSR_ParseSMSC_LenFin

                        MOVFF   SMS_LengthOfSMSC_Info,Digit8
                        MOVF    SMSR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSR_ParseSMSC_LenErr
                        MOVFF   Digit8,SMS_LengthOfSMSC_Info

                        INCF    SMSR_TempLength,f
                        MOVLW   D'2'
                        SUBWF   SMSR_TempLength,w
                        BC      SMSR_ParseSMSC_LenFin   ; >=2
; continue to parse next char
                        BRA     SMSR_ParseSMSC_LenRet
; all parsing finished
SMSR_ParseSMSC_LenFinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseSMSC_LenRet
; parsing of current parameter finished
SMSR_ParseSMSC_LenFin:
                        MOVLW   _SMSR_ParseSMSC_TOA
                        MOVWF   SMSR_ParseState
;
                        CLRF    SMSR_TempLength
                        BRA     SMSR_ParseSMSC_LenRet
; incorrect parameter value (not decimal digit)
SMSR_ParseSMSC_LenErr:
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseSMSC_LenRet
SMSR_ParseSMSC_LenRet:
                        RETURN
;--------------------------------------------------------------------
; in/out: SMS_TypeOfAddressOfSenderNumber
SMSR_ParseSMSC_TOA:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
                        BZ      SMSR_ParseSMSC_TOA_FinAll
;                       MOVF    SMSR_TempChar,w
;                       SUBLW   ','
;                       BZ      SMSR_ParseSMSC_TOA_Fin

                        MOVFF   SMS_TypeOfAddressOfSenderNumber,Digit8
                        MOVF    SMSR_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSR_ParseSMSC_TOA_Err
                        MOVFF   Digit8,SMS_TypeOfAddressOfSenderNumber

                        INCF    SMSR_TempLength,f
                        MOVLW   D'2'
                        SUBWF   SMSR_TempLength,w
                        BC      SMSR_ParseSMSC_TOA_Fin  ; >=2
; continue to parse next char
                        BRA     SMSR_ParseSMSC_TOA_Ret
; all parsing finished
SMSR_ParseSMSC_TOA_FinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseSMSC_TOA_Ret
; parsing of current parameter finished
SMSR_ParseSMSC_TOA_Fin:
; verify TOA value (should be D'91'???)
                        MOVLW   D'91'
                        SUBWF   SMS_TypeOfAddressOfSenderNumber,w
                        BNZ     SMSR_ParseSMSC_TOA_Err01
; init variables
                        CLRF    SMSR_SC_NumLength
                        CLRF    SMSR_TempLength
                        BSF     Flag,_LowOrHigh

                        MOVLW   _SMSR_ParseSMSC_Number
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseSMSC_TOA_Ret
; incorrect parameter value (not decimal digit)
SMSR_ParseSMSC_TOA_Err:
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseSMSC_TOA_Ret
; incorrect parameter value (not expected '91')
SMSR_ParseSMSC_TOA_Err01:
                MOVLW   _SMSR_ParseFinishedErr01
                CALL    CriticalErrorNQT
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseSMSC_TOA_Ret
SMSR_ParseSMSC_TOA_Ret:
                        RETURN
;--------------------------------------------------------------------
; out: SMS_ServCenterNumber (zero-terminated string)
SMSR_ParseSMSC_Number:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
                        BZ      SMSR_ParseSMSC_NumberFinAll
;                       MOVF    SMSR_TempChar,w
;                       SUBLW   ','
;                       BZ      SMSR_ParseSMSC_NumberFin

; verify current char
                        MOVF    SMSR_TempChar,w
                        CALL    ConvertCharToHex
                        BZ      SMSR_ParseSMSC_NumberErr
; place current char to NumberBuffer
        LFSR    FSR1,SMS_ServCenterNumber
                MOVF    SMSR_SC_NumLength,w
                ADDWF   FSR1L,f
                BTFSC   STATUS,C
                INCF    FSR1H,f

; check low/high position
                BTFSS   SMSR_SC_NumLength,0
                BRA     SMSR_ParseSMSC_Number01
;
;               DECF    FSR1,f          ; does not work
                MOVF    POSTDEC1,f      ; do nothing just dec FSR1
                MOVF    INDF1,w
                MOVFF   SMSR_TempChar,INDF1
                MOVFF   WREG,PREINC1
                BRA     SMSR_ParseSMSC_Number02 
SMSR_ParseSMSC_Number01:
                MOVF    SMSR_TempChar,w
                MOVWF   INDF1
SMSR_ParseSMSC_Number02:
                BTFSC   SMSR_SC_NumLength,0
                INCF    SMSR_TempLength,f

                INCF    SMSR_SC_NumLength,f
; compare with length of SMSC information
                        DECF    SMS_LengthOfSMSC_Info,w
                        SUBWF   SMSR_TempLength,w
                        BC      SMSR_ParseSMSC_NumberFin        ; >=len
; continue to parse next char
                        BRA     SMSR_ParseSMSC_NumberRet
; all parsing finished
SMSR_ParseSMSC_NumberFinAll:
                        MOVLW   _SMSR_ParseFinishedAll
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParseSMSC_NumberRet
; parsing of current parameter finished
SMSR_ParseSMSC_NumberFin:
; zero-terminate number
                CLRF    INDF1
                        MOVLW   _SMSR_ParsePDU
                        MOVWF   SMSR_ParseState
; init variables
                        BSF     Flag,_LowOrHigh

                        MOVLW   HIGH    PDU_BinaryDataBuffer
                        MOVWF   PDU_DataBufferPointerH
                        MOVLW   LOW     PDU_BinaryDataBuffer
                        MOVWF   PDU_DataBufferPointerL

                        CLRF    SMSR_TempLength

                        MOVF    SMSR_TempChar,w
                        BRA     SMSR_ParseSMSC_NumberRet
; incorrect parameter value (not decimal digit)
SMSR_ParseSMSC_NumberErr:
                MOVLW   _SMSR_ParseSMSC_NumberErr
                CALL    CriticalErrorNQT
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
;                       BRA     SMSR_ParseSMSC_NumberRet
SMSR_ParseSMSC_NumberRet:
                        RETURN
;--------------------------------------------------------------------
; reads PDU and places it to PDU_DataBuffer
SMSR_ParsePDU:
                        MOVF    SMSR_TempChar,w
                        SUBLW   CR
                        BZ      SMSR_ParsePDU_FinLF
;
                        MOVF    PDU_DataBufferPointerH,w
                        MOVWF   FSR2H
                        MOVF    PDU_DataBufferPointerL,w
                        MOVWF   FSR2L
                        MOVF    SMSR_TempChar,w

; place current char to PDU buffer (as a hex digit)
        MOVF    SMSR_TempChar,w
        CALL    ConvertCharToHex
        BZ      SMSR_ParsePDU_NotHEX_Error
        MOVWF   temp
; 
; check where to place current hex digit (bits 7..4 or 3..0)
; prepare '0' bits
        MOVLW   0xF0
        BTFSC   Flag,_LowOrHigh
        MOVLW   0x0F
        ANDWF   INDF2,f
; 
        BTFSC   Flag,_LowOrHigh
        SWAPF   temp,f
        MOVF    temp,w
        IORWF   INDF2,f

        BTG     Flag,_LowOrHigh

        BTFSS   Flag,_LowOrHigh
        BRA     SMSR_ParsePDU_00
                        INCF    PDU_DataBufferPointerL,f
                        BTFSC   STATUS,Z
                        INCF    PDU_DataBufferPointerH,f
SMSR_ParsePDU_00:
; compare
                        MOVLW   HIGH    (PDU_BinaryDataBuffer+_PDU_BinaryDataBufferLength)
                        SUBWF   PDU_DataBufferPointerH,w
                        BNZ     PDU_NotZ
                        MOVLW   LOW     (PDU_BinaryDataBuffer+_PDU_BinaryDataBufferLength)
                        SUBWF   PDU_DataBufferPointerL,w
PDU_NotZ:
                        BNC     SMSR_ParsePDU_01
; PDU_DataBufferPointer is out of specified range
                DECF    PDU_DataBufferPointerL,f
                        MOVLW   _PDU_ReadBufferOverflow
                        CALL    CriticalErrorNQT
                BRA     SMSR_ParsePDU_Ret
SMSR_ParsePDU_NotHEX_Error:
                        MOVLW   _SMSR_ParsePDU_NotHEX_Error
                        CALL    CriticalErrorNQT
                        BRA     SMSR_ParsePDU_Ret
SMSR_ParsePDU_01:
                        BRA     SMSR_ParsePDU_Ret
SMSR_ParsePDU_FinLF:
                        MOVLW   _SMSR_ParseFinLF
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParsePDU_Ret
; all parsing finished
SMSR_ParsePDU_FinAll:
; zero-terminate buffer
                        MOVF    PDU_DataBufferPointerH,w
                        MOVWF   FSR2H
                        MOVF    PDU_DataBufferPointerL,w
                        MOVWF   FSR2L
                        MOVLW   0x00
                        MOVWF   INDF2

                        MOVLW   _SMSR_ParseFinished
                        MOVWF   SMSR_ParseState
                        BRA     SMSR_ParsePDU_Ret
SMSR_ParsePDU_Ret:
                        RETURN
;--------------------------------------------------------------------
SMSR_ParseFinLF:
                        MOVF    SMSR_TempChar,w
                        SUBLW   LF
                        BZ      SMSR_ParsePDU_FinAll
                        MOVLW   _SMSR_ParseFinishedErr
                        MOVWF   SMSR_ParseState
                        RETURN
;--------------------------------------------------------------------
SMSR_ParseFinished:
                        RETURN
SMSR_ParseFinishedAll:
                        RETURN
;--------------------------------------------------------------------
SMSR_ParseFinishedErr:
                        RETURN
;--------------------------------------------------------------------
ME_ParseSMS_StorageInit:
                        MOVLW   _SMSS_ParsePrefix
                        MOVWF   SMSS_ParseState
                        CLRF    SMSS_CharOffset
                        CLRF    SMSS_Mem1_Used
                        CLRF    SMSS_Mem1_Total
                        CLRF    SMSS_Mem2_Used
                        CLRF    SMSS_Mem2_Total
                        CLRF    SMSS_Mem3_Used
                        CLRF    SMSS_Mem3_Total
                        RETURN
;--------------------------------------------------------------------
SMS_StorageSelectorInit:
                        CLRF    SMS_StorageSelector
                        RETURN
;--------------------------------------------------------------------
; SMS_StorageSelector: {0,1}
SMS_StorageSelectorNext:
; increment byte. if byte>max then clear
                        INCF    SMS_StorageSelector,f
                        MOVF    SMS_StorageSelector,w
                        SUBLW   0x01    ; max
                        BTFSS   STATUS,C
                        CLRF    SMS_StorageSelector
                        RETURN
;--------------------------------------------------------------------
; in: SMS_StorageSelector
; out: W: 'M' if SMS_StorageSelector=0x00; 'S' if SMS_StorageSelector=0x01;
GetFirstSMS_CharType:
                        MOVF    SMS_StorageSelector,w
                        BTFSC   STATUS,Z
                        RETLW   'M'
                        DECF    WREG,w
                        BTFSC   STATUS,Z
                        RETLW   'S'
                        RETLW   0xFF    ; error
;--------------------------------------------------------------------
; in: SMS_StorageSelector
; out: W: 'E' if SMS_StorageSelector=0x00; 'M' if SMS_StorageSelector=0x01;
GetSecondSMS_CharType:
                        MOVF    SMS_StorageSelector,w
                        BTFSC   STATUS,Z
                        RETLW   'E'
                        DECF    WREG,w
                        BTFSC   STATUS,Z
                        RETLW   'M'
                        RETLW   0xFF    ; error
;--------------------------------------------------------------------
; Parse answer of this type:
; +CPMS: "ME",4,10,"ME",4,10,"ME",4,10  - if SMS_StorageSelector=0x00 ("ME")
; +CPMS: "SM",4,10,"SM",4,10,"SM",4,10  - if SMS_StorageSelector=0x01 ("SM")
ME_ParseSMS_Storage:
; keep char
                        MOVWF   SMSS_TempChar
                        CALL    ME_ParseSMSS_Br
; verify result
                        MOVLW   _SMSS_ParseFinished
                        SUBWF   SMSS_ParseState,w
                        BZ      ParseSMSS_01
                        MOVLW   _SMSS_ParseFinishedAll
                        SUBWF   SMSS_ParseState,w
                        BZ      ParseSMSS_01
; result is unsuccessful
ParseSMSS_NA:
; restore char
                        MOVF    SMSS_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseSMSS_01:
; verify parameters
; for the case of "SM" type memory for Mem1,Mem2,Mem3
; SMSS_Mem1_Used==SMSS_Mem2_Used==SMSS_Mem3_Used
                        MOVF    SMSS_Mem1_Used,w
                        SUBWF   SMSS_Mem2_Used,w
                        BNZ     ParseSMSS_NA
                        MOVF    SMSS_Mem1_Used,w
                        SUBWF   SMSS_Mem3_Used,w
                        BNZ     ParseSMSS_NA
; SMSS_Mem1_Total==SMSS_Mem2_Total==SMSS_Mem3_Total==D'10
                        MOVF    SMSS_Mem1_Total,w
                        SUBWF   SMSS_Mem2_Total,w
                        BNZ     ParseSMSS_NA
                        MOVF    SMSS_Mem1_Total,w
                        SUBWF   SMSS_Mem3_Total,w
                        BNZ     ParseSMSS_NA

                        MOVF    SMSS_TempChar,w
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
ME_ParseSMSS_Br:
                        MOVLW   _NumberOfSMSS_ProcessStates
                        SUBWF   SMSS_ParseState,w                       ; W:=State-nn
                        BTFSC   STATUS,C
                        BRA     SMSS_BranchError                ; C=0 if (-)
                        MOVF    SMSS_ParseState,w
#if _NEXT_CMD_REL==2
                        ADDWF   SMSS_ParseState,w
#else
        ERROR
#endif
                        MOVWF   SMSS_Offset

                        MOVLW   LOW SMSS_Branch_Table   ;
                        ADDWF   SMSS_Offset,f           ;
                        MOVLW   HIGH SMSS_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    SMSS_Offset,w           
                        MOVWF   PCL                     ; load computed offset in PCL
SMSS_Branch_Table:
_SMSS_ParsePrefix       EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParsePrefix
_SMSS_ParseMem1_Type    EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem1_Type
_SMSS_ParseMem1_Used    EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem1_Used
_SMSS_ParseMem1_Total   EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem1_Total
_SMSS_ParseMem2_Type    EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem2_Type
_SMSS_ParseMem2_Used    EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem2_Used
_SMSS_ParseMem2_Total   EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem2_Total
_SMSS_ParseMem3_Type    EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem3_Type
_SMSS_ParseMem3_Used    EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem3_Used
_SMSS_ParseMem3_Total   EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseMem3_Total
_SMSS_ParseFinished     EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseFinished
_SMSS_ParseFinishedErr  EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseFinishedErr
_SMSS_ParseFinishedAll  EQU     ($-SMSS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMSS_ParseFinishedAll
SMSS_BranchTableEnd     EQU     $
_NumberOfSMSS_ProcessStates     EQU     (SMSS_BranchTableEnd-SMSS_Branch_Table)/_NEXT_CMD_REL
SMSS_BranchError:               
; System error
                        MOVLW   _SMSS_BranchError       ; error code
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
SMSS_ParsePrefix:
; verify current char
                        CALL    GetSMSS_Char
                        IORLW   0x00
                        BZ      SMSS_ParsePrefixFinOk   ; finished OK
; compare current
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
SMSS_ParsePrefixFinOk0:
                        INCF    SMSS_CharOffset,f
                        BRA     SMSS_ParsePrefixRet
SMSS_ParsePrefixFinErr:
; try to verify as the first
                        CLRF    SMSS_CharOffset
                        CALL    GetSMSS_Char
                        SUBWF   SMSS_TempChar,w
                        BZ      SMSS_ParsePrefixFinOk0
                        BRA     SMSS_ParsePrefixRet
SMSS_ParsePrefixFinOk:
                        CLRF    SMSS_StringLength
;                       CLRF    SMSS_String+0
;                       CLRF    SMSS_String+1
                        MOVLW   _SMSS_ParseMem1_Type
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_Type
SMSS_ParsePrefixRet:
                        RETURN
;--------------------------------------------------------------------
; in: SMSS_CharOffset
; out: W: expected char (depending on SMSS_CharOffset)
; <CR><LF>+CPMS:' '
GetSMSS_Char:
                        MOVF    SMSS_CharOffset,w
                        SUBLW   _GetSMSS_DataLength     ; 
                        BNC     GetSMSS_CharError
                        MOVLW   HIGH    ME_GetSMSS_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetSMSS_CharTable
                        ADDWF   SMSS_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetSMSS_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetSMSS_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'P','M'
                        DB      'S',':'
                        DB      ' ',0x00
_GetSMSS_DataLength     EQU     0x09
;--------------------------------------------------------------------
; should be "ME" or "SM" according to SMS_StorageSelector, otherwise error
SMSS_ParseMem1_Type:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem1_TypeFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem1_TypeFin
; ignore quote mark
; needs correction sometime later
                        MOVF    SMSS_TempChar,w
                        SUBLW   '"'
                        BZ      SMSS_ParseMem1_TypeNext
; verify that memory is "SM"
                        MOVLW   D'2'
                        SUBWF   SMSS_StringLength,w
                        BC      SMSS_ParseMem1_TypeErr
; check if this is first char
                        MOVF    SMSS_StringLength,f
                        BNZ     SMSS_ParseMem1_CheckSecond
                        RCALL   GetFirstSMS_CharType    ; MOVLW 'S'
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParseMem1_TypeErr
                        BRA     SMSS_ParseMem1_CheckNext
SMSS_ParseMem1_CheckSecond:
                        DECF    SMSS_StringLength,w
                        BNZ     SMSS_ParseMem1_TypeErr
                        RCALL   GetSecondSMS_CharType   ; MOVLW 'M'
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParseMem1_TypeErr
;                       BRA     SMSS_ParseMem1_CheckNext
SMSS_ParseMem1_CheckNext:
                        INCF    SMSS_StringLength,f
SMSS_ParseMem1_TypeNext:
; continue to parse next char
                        BRA     SMSS_ParseMem1_TypeRet
; all parsing finished
SMSS_ParseMem1_TypeFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_TypeRet
; parsing of current parameter finished
SMSS_ParseMem1_TypeFin:
                        MOVLW   _SMSS_ParseMem1_Used
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_TypeRet
; incorrect parameter value (not hex digit)
SMSS_ParseMem1_TypeErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_TypeRet
SMSS_ParseMem1_TypeRet:
                        RETURN
;--------------------------------------------------------------------
SMSS_ParseMem1_Used:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem1_UsedFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem1_UsedFin

                        MOVFF   SMSS_Mem1_Used,Digit8
                        MOVF    SMSS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSS_ParseMem1_UsedErr
                        MOVFF   Digit8,SMSS_Mem1_Used
; continue to parse next char
                        BRA     SMSS_ParseMem1_UsedRet
; all parsing finished
SMSS_ParseMem1_UsedFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_UsedRet
; parsing of current parameter finished
SMSS_ParseMem1_UsedFin:
                        MOVLW   _SMSS_ParseMem1_Total
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_UsedRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem1_UsedErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_UsedRet
SMSS_ParseMem1_UsedRet:
                        RETURN
;--------------------------------------------------------------------
SMSS_ParseMem1_Total:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem1_TotalFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem1_TotalFin

                        MOVFF   SMSS_Mem1_Total,Digit8
                        MOVF    SMSS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSS_ParseMem1_TotalErr
                        MOVFF   Digit8,SMSS_Mem1_Total
; continue to parse next char
                        BRA     SMSS_ParseMem1_TotalRet
; all parsing finished
SMSS_ParseMem1_TotalFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_TotalRet
; parsing of current parameter finished
SMSS_ParseMem1_TotalFin:
                        CLRF    SMSS_StringLength
                        MOVLW   _SMSS_ParseMem2_Type
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_TotalRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem1_TotalErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem1_TotalRet
SMSS_ParseMem1_TotalRet:
                        RETURN
;--------------------------------------------------------------------
; should be "SM", otherwise error
SMSS_ParseMem2_Type:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem2_TypeFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem2_TypeFin
; ignore quote mark
; needs correction sometime later
                        MOVF    SMSS_TempChar,w
                        SUBLW   '"'
                        BZ      SMSS_ParseMem2_TypeNext
; verify that memory is "SM"
                        MOVLW   D'2'
                        SUBWF   SMSS_StringLength,w
                        BC      SMSS_ParseMem2_TypeErr
; check if this is first char
                        MOVF    SMSS_StringLength,f
                        BNZ     SMSS_ParseMem2_CheckSecond
                        RCALL   GetFirstSMS_CharType    ; MOVLW 'S'
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParseMem2_TypeErr
                        BRA     SMSS_ParseMem2_CheckNext
SMSS_ParseMem2_CheckSecond:
                        DECF    SMSS_StringLength,w
                        BNZ     SMSS_ParseMem2_TypeErr
                        RCALL   GetSecondSMS_CharType   ; MOVLW 'M'
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParseMem2_TypeErr
                        BRA     SMSS_ParseMem2_CheckNext
SMSS_ParseMem2_CheckNext:
                        INCF    SMSS_StringLength,f
SMSS_ParseMem2_TypeNext:
; continue to parse next char
                        BRA     SMSS_ParseMem2_TypeRet
; all parsing finished
SMSS_ParseMem2_TypeFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_TypeRet
; parsing of current parameter finished
SMSS_ParseMem2_TypeFin:
                        MOVLW   _SMSS_ParseMem2_Used
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_TypeRet
; incorrect parameter value (not hex digit)
SMSS_ParseMem2_TypeErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_TypeRet
SMSS_ParseMem2_TypeRet:
                        RETURN
;--------------------------------------------------------------------
; in: SMSS_TempChar
; out: SMSS_Mem2_Used
SMSS_ParseMem2_Used:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem2_UsedFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem2_UsedFin

                        MOVFF   SMSS_Mem2_Used,Digit8
                        MOVF    SMSS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSS_ParseMem2_UsedErr
                        MOVFF   Digit8,SMSS_Mem2_Used
; continue to parse next char
                        BRA     SMSS_ParseMem2_UsedRet
; all parsing finished
SMSS_ParseMem2_UsedFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_UsedRet
; parsing of current parameter finished
SMSS_ParseMem2_UsedFin:
                        MOVLW   _SMSS_ParseMem2_Total
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_UsedRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem2_UsedErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_UsedRet
SMSS_ParseMem2_UsedRet:
                        RETURN
;--------------------------------------------------------------------
SMSS_ParseMem2_Total:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem2_TotalFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem2_TotalFin

                        MOVFF   SMSS_Mem2_Total,Digit8
                        MOVF    SMSS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSS_ParseMem2_TotalErr
                        MOVFF   Digit8,SMSS_Mem2_Total
; continue to parse next char
                        BRA     SMSS_ParseMem2_TotalRet
; all parsing finished
SMSS_ParseMem2_TotalFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_TotalRet
; parsing of current parameter finished
SMSS_ParseMem2_TotalFin:
                        CLRF    SMSS_StringLength
                        MOVLW   _SMSS_ParseMem3_Type
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_TotalRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem2_TotalErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem2_TotalRet
SMSS_ParseMem2_TotalRet:
                        RETURN
;--------------------------------------------------------------------
; should be "SM", otherwise error
SMSS_ParseMem3_Type:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem3_TypeFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem3_TypeFin
; ignore quote mark
; needs correction sometime later
                        MOVF    SMSS_TempChar,w
                        SUBLW   '"'
                        BZ      SMSS_ParseMem3_TypeNext
; verify that memory is "SM"
                        MOVLW   D'2'
                        SUBWF   SMSS_StringLength,w
                        BC      SMSS_ParseMem3_TypeErr
; check if this is first char
                        MOVF    SMSS_StringLength,f
                        BNZ     SMSS_ParseMem3_CheckSecond
                        RCALL   GetFirstSMS_CharType    ; MOVLW 'S'
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParseMem3_TypeErr
                        BRA     SMSS_ParseMem3_CheckNext
SMSS_ParseMem3_CheckSecond:
                        DECF    SMSS_StringLength,w
                        BNZ     SMSS_ParseMem3_TypeErr
                        RCALL   GetSecondSMS_CharType   ; MOVLW 'M'
                        SUBWF   SMSS_TempChar,w
                        BNZ     SMSS_ParseMem3_TypeErr
                        BRA     SMSS_ParseMem3_CheckNext
SMSS_ParseMem3_CheckNext:
                        INCF    SMSS_StringLength,f
SMSS_ParseMem3_TypeNext:
; continue to parse next char
                        BRA     SMSS_ParseMem3_TypeRet
; all parsing finished
SMSS_ParseMem3_TypeFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_TypeRet
; parsing of current parameter finished
SMSS_ParseMem3_TypeFin:
                        MOVLW   _SMSS_ParseMem3_Used
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_TypeRet
; incorrect parameter value (not hex digit)
SMSS_ParseMem3_TypeErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_TypeRet
SMSS_ParseMem3_TypeRet:
                        RETURN
;--------------------------------------------------------------------
; in: SMSS_TempChar
; out: SMSS_Mem3_Used
SMSS_ParseMem3_Used:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem3_UsedFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem3_UsedFin

                        MOVFF   SMSS_Mem3_Used,Digit8
                        MOVF    SMSS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSS_ParseMem3_UsedErr
                        MOVFF   Digit8,SMSS_Mem3_Used
; continue to parse next char
                        BRA     SMSS_ParseMem3_UsedRet
; all parsing finished
SMSS_ParseMem3_UsedFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_UsedRet
; parsing of current parameter finished
SMSS_ParseMem3_UsedFin:
                        MOVLW   _SMSS_ParseMem3_Total
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_UsedRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem3_UsedErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_UsedRet
SMSS_ParseMem3_UsedRet:
                        RETURN
;--------------------------------------------------------------------
; in: SMSS_TempChar
; out: SMSS_Mem3_Total
SMSS_ParseMem3_Total:
                        MOVF    SMSS_TempChar,w
                        SUBLW   CR
                        BZ      SMSS_ParseMem3_TotalFinAll
                        MOVF    SMSS_TempChar,w
                        SUBLW   ','
                        BZ      SMSS_ParseMem3_TotalFin

                        MOVFF   SMSS_Mem3_Total,Digit8
                        MOVF    SMSS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMSS_ParseMem3_TotalErr
                        MOVFF   Digit8,SMSS_Mem3_Total
; continue to parse next char
                        BRA     SMSS_ParseMem3_TotalRet
; all parsing finished
SMSS_ParseMem3_TotalFinAll:
                        MOVLW   _SMSS_ParseFinished
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_TotalRet
; parsing of current parameter finished
SMSS_ParseMem3_TotalFin:
                        MOVLW   _SMSS_ParseFinishedAll  ; all done
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_TotalRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem3_TotalErr:
                        MOVLW   _SMSS_ParseFinishedErr
                        MOVWF   SMSS_ParseState
                        BRA     SMSS_ParseMem3_TotalRet
SMSS_ParseMem3_TotalRet:
                        RETURN
;--------------------------------------------------------------------
SMSS_ParseFinished:
                        RETURN
;--------------------------------------------------------------------
SMSS_ParseFinishedAll:
                        RETURN
;--------------------------------------------------------------------
SMSS_ParseFinishedErr:
                        RETURN
;--------------------------------------------------------------------
GetNumberOfCallingPartyInit:
; Clear number buffer
                        LFSR    FSR2,CallingPartyNumberBuffer
                        MOVLW   _CallingPartyNumberBufferLength
                        MOVWF   WREG
GNCP_Init01:
                        CLRF    POSTINC2
                        DECFSZ  WREG,f
                        BRA     GNCP_Init01

                        BCF     ME_Flags,_CallingPartyIdentified
                        CLRF    GNCP_CharOffset
                        MOVLW   _GNCP_PrefixDet
                        MOVWF   GNCP_ProcessState
                        RETURN
;--------------------------------------------------------------------
_GNCP_PrefixDet         EQU     0x00
_GNCP_GetNumber         EQU     0x01
_GNCP_Success           EQU     0x02
_GNCP_Fail              EQU     0x03
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: CallingPartyNumberBuffer
; in/out: ME_Flags(_CallingPartyIdentified) - sets if needed
GetNumberOfCallingParty:
; keep W
                        MOVWF   GNCP_Temp

                        MOVLW   _NumberOfGNCP_ProcessStates
                        SUBWF   GNCP_ProcessState,w             ; W:=State-nn
                        BTFSC   STATUS,C
                        BRA     GNCP_BranchError                ; C=0 if (-)
                        MOVF    GNCP_ProcessState,w
#if _NEXT_CMD==4
                        ADDWF   GNCP_ProcessState,w
                        ADDWF   GNCP_ProcessState,w
                        ADDWF   GNCP_ProcessState,w
#else
        ERROR
#endif
                        MOVWF   GNCP_Offset

                        MOVLW   LOW GNCP_Branch_Table   ;
                        ADDWF   GNCP_Offset,f           ;
                        MOVLW   HIGH GNCP_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    GNCP_Offset,w           
                        MOVWF   PCL                     ; load computed offset in PCL
GNCP_Branch_Table:
_GNCP_PrefixDet                 EQU     ($-GNCP_Branch_Table)/_NEXT_CMD
                                GOTO    GNCP_PrefixDetState
_GNCP_GetNumber                 EQU     ($-GNCP_Branch_Table)/_NEXT_CMD
                                GOTO    GNCP_GetNumberState
_GNCP_Success                   EQU     ($-GNCP_Branch_Table)/_NEXT_CMD
                                GOTO    GNCP_SuccessState
_GNCP_Fail                      EQU     ($-GNCP_Branch_Table)/_NEXT_CMD
                                GOTO    GNCP_FailState
GNCP_BranchTable_End            EQU     $
_NumberOfGNCP_ProcessStates     EQU     (GNCP_BranchTable_End-GNCP_Branch_Table)/_NEXT_CMD
#if _NumberOfGNCP_ProcessStates>=(256/4)
        ERROR   "Need corrections"
#endif
GNCP_BranchError:               
; System error
                        MOVLW   _GNCP_BranchError       ; error code
                        GOTO    CriticalErrorReboot
;                       BRA     GNCP_FailState
;--------------------------------------------------------------------
GNCP_PrefixDetState:
; verify prefix <CR><LF>+CLIP:<Space>"+
; verify Status
                        MOVLW   _GNCP_DataLength
                        SUBWF   GNCP_CharOffset,w
                        BNC     GNCP_PrefixDetState01   ; <_length

                        MOVLW   _GNCP_GetNumber
                        MOVWF   GNCP_ProcessState
                        BRA     GNCP_PrefixDetStateRet
GNCP_PrefixDetState01:
                        RCALL   GetNCP_Char
                        SUBWF   GNCP_Temp,w
                        BZ      GNCP_PrefixDetState02   ; current char verified
; current char not verified
                        CLRF    GNCP_CharOffset
; try to verify as the first char
                        RCALL   GetNCP_Char
                        SUBWF   GNCP_Temp,w
                        BZ      GNCP_PrefixDetState02
                        CLRF    GNCP_CharOffset
                        BRA     GNCP_PrefixDetStateRet
GNCP_PrefixDetState02:
                        INCF    GNCP_CharOffset,f
; check if we have verified all buffer
                        MOVLW   _GNCP_DataLength
                        SUBWF   GNCP_CharOffset,w
                        BNC     GNCP_PrefixDetState03
; prefix detected OK, prepare to get the number
                        MOVLW   _GNCP_GetNumber
                        MOVWF   GNCP_ProcessState
                        CLRF    GNCP_NumberLength
GNCP_PrefixDetState03:
GNCP_PrefixDetStateRet:
                        MOVF    GNCP_Temp,w
                        RETURN

;--------------------------------------------------------------------
GNCP_GetNumberState:
; verify number and place it to CallingPartyNumberBuffer
; (format is '+'apppnnnnnnn)
; check for "
                        MOVLW   '"'
                        SUBWF   GNCP_Temp,w
                        BZ      GNCP_GetNumberFin
;                       MOVLW   ','
;                       SUBWF   GNCP_Temp,w
;                       BZ      GNCP_GetNumberFin
; check for allowable '+','0'..'9'
                        MOVLW   '+'
                        SUBWF   GNCP_Temp,w
                        BZ      GNCP_GetNumber02
                        MOVLW   '0'
                        SUBWF   GNCP_Temp,w
                        BNC     GNCP_GetNumber02_Fin
                        MOVLW   '9'+1
                        SUBWF   GNCP_Temp,w
                        BC      GNCP_GetNumber02_Fin
; number char verified ok
; place it to memory
GNCP_GetNumber02:
                        INCF    GNCP_NumberLength,f
; verify number buffer length
                        MOVLW   _CallingPartyNumberBufferLength+1
                        SUBWF   GNCP_NumberLength,w
                        BNC     GNCP_GetNumber02_OK     ; <
; number buffer overflow
                        DECF    GNCP_NumberLength,f
                MOVLW   _GNCP_NumberBufferOverflow
                CALL    CriticalErrorNQT
                        BRA     GNCP_GetNumberRet
GNCP_GetNumber02_OK:
        LFSR    FSR1,CallingPartyNumberBuffer
                        DECF    GNCP_NumberLength,w
                        ADDWF   FSR1L,f
                        MOVLW   0x00
                        ADDWFC  FSR1H,f
; place char
                        MOVF    GNCP_Temp,w
                        MOVWF   INDF1
                        BRA     GNCP_GetNumberRet
GNCP_GetNumberFin:
;  check number length
                        MOVF    GNCP_NumberLength,f
                        BZ      GNCP_GetNumber02_Fin
; zero-terminate string
                LFSR    FSR1,CallingPartyNumberBuffer
                        MOVF    GNCP_NumberLength,w
                        ADDWF   FSR1L,f
                        MOVLW   0x00
                        ADDWFC  FSR1H,f
                        CLRF    INDF1

                        MOVLW   _GNCP_Success
                        MOVWF   GNCP_ProcessState
                        BSF     ME_Flags,_CallingPartyIdentified
                        BRA     GNCP_GetNumberRet
GNCP_GetNumber02_Fin:
                        MOVLW   _GNCP_Fail
                        MOVWF   GNCP_ProcessState
;                       BRA     GNCP_GetNumberRet
GNCP_GetNumberRet:
                        MOVF    GNCP_Temp,w
                        RETURN
;--------------------------------------------------------------------
GNCP_SuccessState:
                        MOVF    GNCP_Temp,w
                        RETURN
;--------------------------------------------------------------------
GNCP_FailState:
                        MOVF    GNCP_Temp,w
                        RETURN
;--------------------------------------------------------------------
; in: GNCP_CharOffset
; out: W: expected char
GetNCP_Char:
                        MOVF    GNCP_CharOffset,w
                        SUBLW   _GNCP_DataLength-1
                        BNC     GetNCP_CharError
                        MOVLW   HIGH    ME_GetNCP_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetNCP_CharTable
                        ADDWF   GNCP_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetNCP_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetNCP_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'L','I'
                        DB      'P',':'
                        DB      ' ','"'
                        DB      '+',0x00
_GNCP_DataLength        EQU     D'11'

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if ring detected
RingDetect:
                        MOVWF   RingDataTemp
; verify Status
                        MOVLW   _RingDataLength
                        SUBWF   RingDetectStatus,w
                        BC      RingDetectOk    ; RingDetectStatus>=_RingDataLength

                        RCALL   GetRingChar
                        SUBWF   RingDataTemp,w
                        BNZ     RingDetectNoneC
; 
RingDetect01:
                        INCF    RingDetectStatus,f
; check if we have verified all buffer
                        MOVLW   _RingDataLength
                        SUBWF   RingDetectStatus,w
                        BC      RingDetectOk

                        BRA     RingDetectNone
RingDetectOk:
; ring detected
                        MOVF    RingDataTemp,w
                        BSF     STATUS,Z
                        RETURN
RingDetectNoneC:
                        CLRF    RingDetectStatus
; try to verify as the first char
                        RCALL   GetRingChar
                        SUBWF   RingDataTemp,w
                        BC      RingDetect01
                        CLRF    RingDetectStatus
RingDetectNone:
                        MOVF    RingDataTemp,w
                        BCF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
_RingDataLength         EQU     0x08

;--------------------------------------------------------------------
; in: RingDetectStatus
; out: W: expected char
GetRingChar:
                        MOVF    RingDetectStatus,w
                        SUBLW   _RingDataLength-1
                        BNC     GetRingCharError
                        MOVLW   HIGH    ME_GetRingCharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetRingCharTable
                        ADDWF   RingDetectStatus,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetRingCharError:
                        RETLW   0xFF
ME_GetRingCharTable:
                        DB      CR,LF
                        DB      'R','I'
                        DB      'N','G'
                        DB      CR,LF
_RingDataLength         EQU     D'8'

;--------------------------------------------------------------------
RingDetectInit:
                        CLRF    RingDetectStatus
                        RETURN

;--------------------------------------------------------------------
PrepareTemperatureTooLowSMS_Text:
                        LFSR    FSR1,SMS_MessageData
; Add DeviceID
                        CALL    CopyDeviceID_ToINDF1

; Add Env.temperature string
                        CALL    CopyTemperatureToINDF1

                        MOVLW   '<'
                        MOVWF   POSTINC1

                        MOVFF   TemperatureThresholdLow,WREG
                        CALL    CopyTempText_W_ToINDF1

                        CALL    CopySpaceToINDF1

                        MOVLW   HIGH    SMS_LowTemperatureMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SMS_LowTemperatureMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate string
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
PrepareTempTooHighSMS_Text:
                        LFSR    FSR1,SMS_MessageData
; Add DeviceID
                        CALL    CopyDeviceID_ToINDF1

; Add Env.temperature string
                        CALL    CopyTemperatureToINDF1
                        MOVLW   '>'
                        MOVWF   POSTINC1

                        MOVFF   TemperatureThresholdHigh,WREG
                        CALL    CopyTempText_W_ToINDF1

                        CALL    CopySpaceToINDF1

                        MOVLW   HIGH    SMS_HighTemperatureMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SMS_HighTemperatureMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate string
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
PreparePowerLostSMS_Text:
                        LFSR    FSR1,SMS_MessageData
; Add DeviceID
                        CALL    CopyDeviceID_ToINDF1

                        MOVLW   HIGH    SMS_PowerLostMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SMS_PowerLostMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate string
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
PreparePowerRestoredSMS_Text:
                        LFSR    FSR1,SMS_MessageData
; Add DeviceID
                        CALL    CopyDeviceID_ToINDF1

                        MOVLW   HIGH    SMS_PowerRestoredMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     SMS_PowerRestoredMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate string
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
PrepareAutoStatusSMS_Text:
; prepare SMS text
                        LFSR    FSR1,SMS_MessageData
; Add DeviceID
                        CALL    CopyDeviceID_ToINDF1
; Add "AutoStatus: "
                        MOVLW   HIGH    AutoStatusMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     AutoStatusMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1

                        CALL    CopyUserProcessStatusToINDF1

; Add Env.temperature string
                        CALL    CopyTemperatureToINDF1

                        CALL    CopySpaceToINDF1
                        CALL    CopyLAC_CID_ToINDF1

                        CALL    CopySpaceToINDF1
                        CALL    CopyME_BattChargeLevelToINDF1
; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate string
                        CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
; in: CurrentLAC, CurrentCID, ME_BatteryChargeLevelTemp and other params
; out: SMS_MessageData - SMS status text string (zero-terminated)
; mod: FSR1
PrepareStatusSMS_Text:
; prepare SMS text
                LFSR    FSR1,SMS_MessageData
; Add DeviceID
                        CALL    CopyDeviceID_ToINDF1
; Add "Status: "
                        MOVLW   HIGH    StatusMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StatusMessage
                        MOVWF   TBLPTRL
                        CALL    CopyProgMemDataToINDF1

                        CALL    CopyUserProcessStatusToINDF1

                        CALL    CopySpaceToINDF1
                        CALL    CopyLAC_CID_ToINDF1
                        CALL    CopySpaceToINDF1

                        CALL    CopyME_BattChargeLevelToINDF1
                        CALL    CopySpaceToINDF1

; Add Env.temperature string
                        CALL    CopyTemperatureToINDF1

; Add Timestamp
                        CALL    CopySpaceToINDF1
                        CALL    CopyTimeStampToINDF1
; zero-terminate string
                CLRF    INDF1
                        RETURN
;--------------------------------------------------------------------
CopyME_BattChargeLevelToINDF1:
; show ME battery charge level
                MOVLW   'M'
                MOVWF   POSTINC1
                MOVLW   'B'
                MOVWF   POSTINC1
                MOVLW   ':'
                MOVWF   POSTINC1
                        MOVFF   ME_BatteryChargeLevelTemp,WREG
#if 1
; BCD
                MOVWF   BinL
                CLRF    BinH
                CALL    Bin2BCD
                MOVLW   0x0F
                ANDWF   bcd2,w
                BZ      MBS_01
                ADDLW   '0'
                MOVWF   POSTINC1
MBS_01:
                SWAPF   bcd3,w
                ANDLW   0x0F
                CALL    ConvertHexToChar
                MOVWF   POSTINC1
                MOVF    bcd3,w
                ANDLW   0x0F
                CALL    ConvertHexToChar
                MOVWF   POSTINC1
#endif
                        RETURN

;--------------------------------------------------------------------
; in: CurrentLAC (word), CurrentCID (word)
; in: FSR1
; mod: FSR1
CopyLAC_CID_ToINDF1:
; Add current LAC
; H
                        SWAPF   CurrentLAC+1,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1

                        MOVF    CurrentLAC+1,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1
; L
                        SWAPF   CurrentLAC+0,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1

                        MOVF    CurrentLAC+0,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1

                        MOVLW   ':'
                        MOVWF   POSTINC1
; add current CID
; H
                        SWAPF   CurrentCID+1,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1

                        MOVF    CurrentCID+1,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1
; L
                        SWAPF   CurrentCID+0,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1

                        MOVF    CurrentCID+0,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        MOVWF   POSTINC1

                        RETURN

;--------------------------------------------------------------------
; Adds message to display on the terminal
; in: [FSR1] - zero -terminated message
QT_DisplayMessage:

QT_DisplayMessage01:
                                MOVF    POSTINC1,w
                                BZ      QT_DisplayMessageRet
                                RCALL   QT_SendChar
                                BRA     QT_DisplayMessage01
QT_DisplayMessageRet:
                                RETURN
;--------------------------------------------------------------------
QT_DisplayCRLF:
                        MOVLW   CR
                        RCALL   QT_SendChar
                        MOVLW   LF
                        BRA     QT_SendChar
;--------------------------------------------------------------------
; in: W: char
; in: TraceToTerminalFlag,_TraceME_ResponsesFlag
QT_SendCharME_Resp:
                        BTFSC   TraceToTerminalFlag,_TraceME_ResponsesFlag
                        RCALL   QT_SendChar
                        RETURN
;--------------------------------------------------------------------
; in: W: char
; in: AlarmFlags,_BusyOnDS1820
; ignores data if busy on DS1820 processing
QT_SendChar:
                        BTFSC   AlarmFlags,_BusyOnDS1820
                        BRA     QT_SendCharRet                  ; do nothing
                        CALL    PutByteToTTX_Queue
                        BNZ     QT_SendCharRet
#if 0
                        MOVLW   _TTX_QueueOverflowError
                        CALL    CriticalErrorNQT
#endif
QT_SendCharRet:
                        RETURN
;--------------------------------------------------------------------
;#include               "ser_hw02.asm"
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE    D'19200'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
#define SPBRG_VALUE     D'23'
;--------------------------------------------------------------------
InitHW_SerialTX_RX:
; initialize SPBRG
                BSF     TXSTA,BRGH
                MOVLW   SPBRG_VALUE
                MOVWF   SPBRG
; enable async. serial port:
; RC7 as RX and RC6 as TX
                BCF     TXSTA,SYNC      ; async. mode
                BCF     TRISC,6         ; TRISCC6 must be cleared
                BSF     TRISC,7         ; TRISC7 must be set
; disable address detection
                BCF     RCSTA,ADDEN
                BCF     RCSTA,RX9       ; select 8-bit reception
; select 8-bit reception
                BCF     RCSTA,RX9
; set serial port enable bit (configures port bits as serial RX/TX)
                BSF     RCSTA,SPEN      

; if interrupts used
; set RCIE
#if HW_RX_INTERRUPT
; hardware interrupts
                BSF     PIE1,RCIE
                BSF     INTCON,PEIE
; set high priority
;               BSF     IPR1,RCIP
#else
                BCF     PIE1,RCIE
                BCF     INTCON,PEIE
#endif

; enable reception (Continuous Receive Enable bit)
                BSF     RCSTA,CREN      ;

; init variables
                MOVLW   HIGH    TX_DataBuffer
                MOVWF   TX_DataPointerH
                MOVLW   LOW     TX_DataBuffer
                MOVWF   TX_DataPointerL
;
                CLRF    TX_ByteCounterH
                CLRF    TX_ByteCounterL

; init variables
                MOVLW   HIGH    RX_DataBuffer
                MOVWF   RX_DataPointerH
                MOVLW   LOW     RX_DataBuffer
                MOVWF   RX_DataPointerL
;
                CLRF    RX_ByteCounterH
                CLRF    RX_ByteCounterL
                BCF     Flag,_ME_RX_Performance

; if interrupts used
; set TXIE
#if HW_TX_INTERRUPT
; hardware interrupts
                BSF     PIE1,TXIE
                BSF     INTCON,PEIE
; set high priority
                BSF     IPR1,TXIP
#else
                BCF     PIE1,TXIE
#endif
; enable transmission
; set TXEN
                BSF     TXSTA,TXEN
                RETURN
;--------------------------------------------------------------------
DisableHW_RX_TX:
; clear serial port enable bit (configures port bits as serial RX/TX)
;               BCF     RCSTA,SPEN      

                BCF     INTCON,PEIE
#if HW_RX_INTERRUPT
; hardware interrupts
                BCF     PIE1,RCIE
; clear PIR1,RCIF       ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                MOVF    RCREG,w
#endif
#if HW_TX_INTERRUPT
; hardware interrupts
                BCF     PIE1,TXIE
#endif
                        RETURN
;--------------------------------------------------------------------
; used memory: ReceivedByte
; mod: Flag
; calls PutByteToRX_Queue if needed
RX_IntHandle:
#if HW_RX_INTERRUPT
; check if we have received something
                BTFSS   PIR1,RCIF       ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     iRX_DataNotReceived
; data received
                MOVF    RCSTA,w
                MOVWF   RX_ErrorCode
        MOVF    RCREG,w
                MOVWF   ReceivedByte
; check for errors and clear them
        BCF     Flag,_RX_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX_Error
; get received byte anyway
                        MOVF    ReceivedByte,w
                        RCALL   iPutByteToRX_Queue
                        BZ      iRX_Overflow
                BTFSC   Flag,_RX_Error
                BRA     iRX_TX_Error
iRX_DataNotReceived:
; reset flag
                BCF     Flag,_ME_RX_Performance,ACCESS
                        BCF     STATUS,Z
                        MOVLW   0xFF
                        GOTO    IntHandle01C
iRX_Overflow:
                MOVLW   _iRX_QueueOverflow
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     iRX_TX_Error
#endif
iRX_TX_Error:
                        BSF     STATUS,Z
; RET
                        MOVLW   0x00
                        GOTO    IntHandle01C
;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX_INTERRUPT not used
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX:
#if 1
; send using no interrupts
; check if we have something to send
                        CALL    TX_QueueStatus
                        BZ      RX_TX_NothingToSend     ; empty queue
; send current byte from TX_Queue if we can
                        CALL    HW_SerialCheckTX_Status
                        BNZ     RX_TX_01        ; previous data in TXREG still not sent
; data sent
                        CALL    GetByteFromTX_Queue
                        BNZ     RX_TX_00
; should never happen
                MOVLW   _RX_TX_ShouldNeverHappenError
                GOTO    CriticalErrorReboot             ;       CriticalErrorNQT
                        BRA     RX_TX_Error
RX_TX_00:
;                       CALL    HW_SerialSendByte
                        MOVWF   TXREG
                BTFSC   TraceToTerminalFlag,_TraceME_CommandsFlag
                CALL    QT_SendChar
                        BRA     RX_TX_01
;RX_TX_Err01:
;                       BRA     RX_TX_Error
;                       BRA     RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif

#if !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
                BTFSS   PIR1,RCIF       ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
                BTFSS   Flag,_ME_RX_Performance
                BRA     RX_TX_01ss
                MOVLW   _ME_RX_PossibleDataLoss
                CALL    CriticalError
RX_TX_01ss:
                BSF     Flag,_ME_RX_Performance

                MOVF    RCSTA,w
                MOVWF   RX_ErrorCode
;               CALL    HW_SerialReceiveByte
        MOVF    RCREG,w
                MOVWF   ReceivedByte
; check for errors and clear them
        BCF     Flag,_RX_Error
                MOVLW   (1<<FERR)|(1<<OERR)
                ANDWF   RX_ErrorCode,w
                BTFSS   STATUS,Z
                BCF     RCSTA,CREN
                BTFSS   STATUS,Z
                BSF     RCSTA,CREN
        BTFSS   STATUS,Z
        BSF     Flag,_RX_Error
; get received byte anyway
                        MOVF    ReceivedByte,w
                        RCALL   PutByteToRX_Queue       ;
                        BZ      RX_TX_Err01
                BTFSC   Flag,_RX_Error
                BRA     RX_TX_Error
RX_DataNotReceived:
; reset flag
                BCF     Flag,_ME_RX_Performance
#else
; nothing is done here - ISR is used
#endif
; result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
RX_TX_Error:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
                        MOVWF   TXREG
                        RETURN
#if 0
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
                        MOVWF   KeepW_Send
                        RCALL   HW_SerialSendByte
HW_SerialSendByteW_01:
                        RCALL   HW_SerialCheckTX_Status
                        BNZ     HW_SerialSendByteW_01
; data sent
                        MOVF    KeepW_Send,w
                        RETURN
#endif
;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
                        ANDLW   0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;                       BTFSS   TXSTA,TRMT

                        BTFSS   PIR1,TXIF       ; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
                        ADDLW   0x01
                        RETURN
#if 0
;--------------------------------------------------------------------
; out: zero flag is set if data can be sent (TSR is empty)
; out: W: {0,1}
HW_SerialCheckTSR_Status:
; check if TX register is empty (data sent)
                        ANDLW   0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
                        BTFSS   TXSTA,TRMT
                        ADDLW   0x01
                        RETURN
#endif
;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
HW_SerialReceiveByte:
; read USART receive buffer
                        MOVF    RCREG,w
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX_QueueStatus:
                        MOVF    TX_ByteCounterH,w
                        IORWF   TX_ByteCounterL,w
                        RETURN

;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2, temp
PutByteToTX_Queue:
; keep WREG
                        MOVFF   WREG,QTX_KeepWREG
; check integrity
                        RCALL   ChkTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
                        MOVLW   HIGH    _TX_DataBufferLength
                        SUBWF   TX_ByteCounterH,w
                        BNZ     PutByteToTX_Queue01
                        MOVLW   LOW     _TX_DataBufferLength
                        SUBWF   TX_ByteCounterL,w
                        BC      PutByteToTX_QueueFullErr                ; queue is full
PutByteToTX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    TX_DataPointerL,w
                        ADDWF   TX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    TX_DataPointerH,w
                        ADDWFC  TX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX_DataBufferEnd
                        BNZ     PutByteToTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX_DataBufferEnd
PutByteToTX_Queue01a:
                        BC      PutByteToTX_Queue02     ; no correction needed
; select desired position from the beginning
#if 1
                        MOVLW   LOW     _TX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _TX_DataBufferLength
                        SUBWFB  FSR2H,f
#else
                        MOVLW   HIGH    TX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX_DataBuffer
                        MOVWF   FSR2L
#endif
PutByteToTX_Queue02:
; place data there
                        MOVFF   QTX_KeepWREG,INDF2
; increment counter
                        INCF    TX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
                        BCF     STATUS,Z        ; ok
                        BRA     PutByteToTX_QueueRestW
PutByteToTX_QueueFullErr:
#if 1
; remove this later
                MOVLW   _TX_QueueOverflowError
                CALL    CriticalErrorNQT
#endif
; queue overflow error
                        BSF     STATUS,Z
PutByteToTX_QueueRestW:
                        MOVFF   QTX_KeepWREG,WREG
                        RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                        MOVLW   HIGH    TX_DataBuffer
                        SUBWF   TX_DataPointerH,w
                        BNZ     ChkTX_DataPointerValidity01
                        MOVLW   LOW     TX_DataBuffer
                        SUBWF   TX_DataPointerL,w
ChkTX_DataPointerValidity01:
                        BNC     ChkTX_DataPointerValidityErr
;
                        MOVF    TX_DataPointerH,w
                        SUBLW   HIGH    TX_DataBufferEnd
                        BNZ     ChkTX_DataPointerValidity02
                        MOVF    TX_DataPointerL,w
                        SUBLW   LOW     TX_DataBufferEnd
ChkTX_DataPointerValidity02:
                        BNC     ChkTX_DataPointerValidityErr
; verify DataCounter
                        MOVF    TX_ByteCounterH,w
                        SUBLW   HIGH    _TX_DataBufferLength
                        BNZ     ChkTX_DataPointerValidity03
                        MOVF    TX_ByteCounterL,w
                        SUBLW   LOW     _TX_DataBufferLength
ChkTX_DataPointerValidity03:
                        BNC     ChkTX_DataPointerValidityErr
; verified OK
                        BCF     STATUS,Z
                        RETLW   0xFF
ChkTX_DataPointerValidityErr:
; Unexpected condition
                MOVLW   _TX_PTR_IntegrityError
                GOTO    CriticalErrorReboot
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
; mod: FSR2, TX_Temp
GetByteFromTX_Queue:
; check integrity
                        RCALL   ChkTX_DataPointersIntegrity
; check if have something in the TX queue
                        CALL    TX_QueueStatus
                        BNZ     GetByteFromTX_Queue01
; error (empty queue)
;GetByteFromTX_QueueEmptyError:
                        MOVLW   0x00
                        BSF     STATUS,Z
                        BRA     GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

; get byte from current pointer and move pointer to the next location
                        MOVFF   TX_DataPointerL,FSR2L
                        MOVFF   TX_DataPointerH,FSR2H
                        MOVFF   POSTINC2,TX_Temp
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    TX_DataBufferEnd
                        BNZ     GetByteFromTX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     TX_DataBufferEnd
GetByteFromTX_Queue01a:
                BC      GetByteFromTX_Queue02   ; no correction needed
; select desired position from the beginning
                        MOVLW   HIGH    TX_DataBuffer
                        MOVWF   FSR2H
                        MOVLW   LOW     TX_DataBuffer
                        MOVWF   FSR2L
GetByteFromTX_Queue02:
; update pointer
                        MOVFF   FSR2L,TX_DataPointerL
                        MOVFF   FSR2H,TX_DataPointerH
; decrement counter
                        DECF    TX_ByteCounterL,f
                        INFSNZ  TX_ByteCounterL,w
                        DECF    TX_ByteCounterH,f
; get current char from the queue
                        MOVFF   TX_Temp,WREG
                        BCF     STATUS,Z
GetByteFromTX_QueueRet:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QueueStatus:
                        MOVF    RX_ByteCounterH,w
                        IORWF   RX_ByteCounterL,w
                        RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX_Queue:
; keep WREG
                        MOVFF   WREG,RXQ_Temp
; check integrity
                        RCALL   ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
                        MOVLW   HIGH    _RX_DataBufferLength
                        SUBWF   RX_ByteCounterH,w
                        BNZ     iPutByteToRX_Queue01
                        MOVLW   LOW     _RX_DataBufferLength
                        SUBWF   RX_ByteCounterL,w
                        BZ      iPutByteToRX_QueueFullErr               ; queue is full
iPutByteToRX_Queue01:
; we have free space in buffer
; calculate address of "last free" location
                        MOVF    RX_DataPointerL,w
                        ADDWF   RX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    RX_DataPointerH,w
                        ADDWFC  RX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    RX_DataBufferEnd
                        BNZ     iPutByteToRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     RX_DataBufferEnd
iPutByteToRX_Queue01a:
                        BC      iPutByteToRX_Queue02    ; no correction needed
; select desired position from the beginning
                        MOVLW   LOW     _RX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _RX_DataBufferLength
                        SUBWFB  FSR2H,f
iPutByteToRX_Queue02:
; place data there
                        MOVFF   RXQ_Temp,INDF2
; increment counter
                        INCF    RX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    RX_ByteCounterH,f
; Result is OK
                        BCF     STATUS,Z
                        BRA     iPutByteToRX_QueueRestW
iPutByteToRX_QueueFullErr:
#if 1
; remove this later
        MOVLW   _RX_QueueOverflowError
        CALL    CriticalErrorNQT
#endif
; Queue overflow
                        BSF     STATUS,Z
; Restore W
iPutByteToRX_QueueRestW:
                        MOVFF   RXQ_Temp,WREG
                        RETURN
#if 0
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
PutByteToRX_Queue:
; keep WREG
                        MOVFF   WREG,RXQ_Temp
; check integrity
                        RCALL   ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
                        MOVLW   HIGH    _RX_DataBufferLength
                        SUBWF   RX_ByteCounterH,w
                        BNZ     PutByteToRX_Queue01
                        MOVLW   LOW     _RX_DataBufferLength
                        SUBWF   RX_ByteCounterL,w
                        BZ      PutByteToRX_QueueFullErr                ; queue is full
PutByteToRX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
                        MOVF    RX_DataPointerL,w
                        ADDWF   RX_ByteCounterL,w
                        MOVWF   FSR2L
                        MOVF    RX_DataPointerH,w
                        ADDWFC  RX_ByteCounterH,w
                        MOVWF   FSR2H
; check if location exceeds right border then count from the beginning
                        MOVF    FSR2H,w
                        SUBLW   HIGH    RX_DataBufferEnd
                        BNZ     PutByteToRX_Queue01a
                        MOVF    FSR2L,w
                        SUBLW   LOW     RX_DataBufferEnd
PutByteToRX_Queue01a:
                        BC      PutByteToRX_Queue02     ; no correction needed
; select desired position from the beginning
                        MOVLW   LOW     _RX_DataBufferLength
                        SUBWF   FSR2L,f
                        MOVLW   HIGH    _RX_DataBufferLength
                        SUBWFB  FSR2H,f
PutByteToRX_Queue02:
; place data there
                        MOVFF   RXQ_Temp,INDF2
; increment counter
                        INCF    RX_ByteCounterL,f
                        BTFSC   STATUS,Z
                        INCF    RX_ByteCounterH,f
; Result is OK
                        BCF     STATUS,Z
                        BRA     PutByteToRX_QueueRestW
PutByteToRX_QueueFullErr:
#if 1
; remove this later
        MOVLW   _RX_QueueOverflowError
        CALL    CriticalErrorNQT
#endif
; Queue overflow
                        BSF     STATUS,Z
; Restore W
PutByteToRX_QueueRestW:
                        MOVFF   RXQ_Temp,WREG
                        RETURN
#endif
;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
                MOVLW   HIGH    RX_DataBuffer
                SUBWF   RX_DataPointerH,w
                BNZ     ChkRX_DataPointerValidity01
                MOVLW   LOW     RX_DataBuffer
                SUBWF   RX_DataPointerL,w
ChkRX_DataPointerValidity01:
                BNC     ChkRX_DataPointerValidityErr
;
                MOVF    RX_DataPointerH,w
                SUBLW   HIGH    RX_DataBufferEnd
                BNZ     ChkRX_DataPointerValidity02
                MOVF    RX_DataPointerL,w
                SUBLW   LOW     RX_DataBufferEnd
ChkRX_DataPointerValidity02:
                BNC     ChkRX_DataPointerValidityErr
; verify DataCounter
                MOVF    RX_ByteCounterH,w
                SUBLW   HIGH    _RX_DataBufferLength
                BNZ     ChkRX_DataPointerValidity03
                MOVF    RX_ByteCounterL,w
                SUBLW   LOW     _RX_DataBufferLength
ChkRX_DataPointerValidity03:
                BNC     ChkRX_DataPointerValidityErr
; verified OK
                BCF     STATUS,Z
                RETLW   0xFF
ChkRX_DataPointerValidityErr:
        MOVLW   _RX_PTR_IntegrityError
        GOTO    CriticalErrorReboot
;               BSF     STATUS,Z
;               RETLW   0x00
;--------------------------------------------------------------------
; out: W: data
; in/out: RX_DataPointerH, RX_DataPointerL, RX_ByteCounterH, RX_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX_Queue:
; check integrity
                RCALL   ChkRX_DataPointersIntegrity
; check if have something in the RX queue
                CALL    RX_QueueStatus
                BNZ     GetByteFromRX_Queue01
; error (empty queue)
;GetByteFromRX_QueueEmptyError:
                MOVLW   0x00
                BSF     STATUS,Z
                BRA     GetByteFromRX_QueueRet
GetByteFromRX_Queue01:

; get byte from current pointer and move pointer to the next location
                MOVF    RX_DataPointerL,w
                MOVWF   FSR2L
                MOVF    RX_DataPointerH,w
                MOVWF   FSR2H
                MOVF    POSTINC2,W
                MOVWF   temp
; check if location exceeds right border then count from the beginning
                MOVF    FSR2H,w
                SUBLW   HIGH    RX_DataBufferEnd
                BNZ     GetByteFromRX_Queue01a
                MOVF    FSR2L,w
                SUBLW   LOW     RX_DataBufferEnd
GetByteFromRX_Queue01a:
                BC      GetByteFromRX_Queue02   ; no correction needed
; select desired position from the beginning
                MOVLW   HIGH    RX_DataBuffer
                MOVWF   FSR2H
                MOVLW   LOW     RX_DataBuffer
                MOVWF   FSR2L
GetByteFromRX_Queue02:
; update pointer
                MOVF    FSR2H,w
                MOVWF   RX_DataPointerH
                MOVF    FSR2L,w
                MOVWF   RX_DataPointerL
; decrement counter
                DECF    RX_ByteCounterL,f
                INFSNZ  RX_ByteCounterL,w
                DECF    RX_ByteCounterH,f
; get current char
                MOVF    temp,w
                BCF     STATUS,Z
GetByteFromRX_QueueRet:
                RETURN
;--------------------------------------------------------------------
; end of ser_hw02.asm

;--------------------------------------------------------------------
UpdateUSER_LED_Init:
                        MOVLW   _USER_LED_Ready
                        MOVWF   USER_LED_State
                        RCALL   SetUSER_LED_OnTimeout
                        RCALL   ClearUSER_LED_ElapsedTime
                        RETURN

;--------------------------------------------------------------------
UserLEDon:
                        BCF     LATB,_NotBlueLED
                        RETURN
;--------------------------------------------------------------------
UserLEDoff:
                        BSF     LATB,_NotBlueLED
                        RETURN

;--------------------------------------------------------------------
ME_LEDon:
                        BSF     LATB,_WhiteLED
                        RETURN
;--------------------------------------------------------------------
ME_LEDoff:
                        BCF     LATB,_WhiteLED
                        RETURN

;--------------------------------------------------------------------
BatteryLEDon:
                        BSF     LATB,_BatteryLED
                        RETURN
;--------------------------------------------------------------------
BatteryLEDoff:
                        BCF     LATB,_BatteryLED
                        RETURN
;--------------------------------------------------------------------
OutputLEDsOn:
; reprogram Out0 to output
                        BCF     TRISB,INT2
                        BSF     LATB,INT2

                        BSF     LATC,_Out1
                        BSF     LATC,_Out2
                        RETURN
;--------------------------------------------------------------------
OutputLEDsOff:
; reprogram Out0 to input
                        BSF     TRISB,INT2
                        BCF     LATB,INT2

                        BCF     LATC,_Out1
                        BCF     LATC,_Out2
                        RETURN

;--------------------------------------------------------------------
;#include               "timeout.asm"

;--------------------------------------------------------------------
; Sets timing value depending on BATTERY_LED_State
SetBATTERY_LED_OffTimeout:
; check USER_LED_State range
                        MOVLW   _MaxBATTERY_LED_State
                        SUBWF   BATTERY_LED_State,w
                        BTFSC   STATUS,C
                        GOTO    SetBATTERY_LED_OnTimeout_Err    ; CommandNumber>=

                        MOVLW   HIGH    BATTERY_LED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BATTERY_LED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     SetBATTERY_LED_OnTimeout01
;--------------------------------------------------------------------
#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
; Sets timing value depending on BATTERY_LED_State
SetBATTERY_LED_OnTimeout:
; check BATTERY_LED_State range
                        MOVLW   _MaxBATTERY_LED_State
                        SUBWF   BATTERY_LED_State,w
                        BTFSC   STATUS,C
                        GOTO    SetBATTERY_LED_OnTimeout_Err    ; CommandNumber>=

                        MOVLW   HIGH    BATTERY_LED_ON_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BATTERY_LED_ON_Table
                        MOVWF   TBLPTRL
SetBATTERY_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
                        MOVF    BATTERY_LED_State,w
                ADDWF   BATTERY_LED_State,w
                ADDWF   BATTERY_LED_State,w
                ADDWF   BATTERY_LED_State,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   BATTERY_LED_TimeoutL

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   BATTERY_LED_TimeoutH

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   BATTERY_LED_TimeoutG
                        RETURN
SetBATTERY_LED_OnTimeout_Err:
                MOVLW   _BATTERY_LED_StateOutOfRangeErr
                CALL    CriticalErrorReboot
                        RETURN
;--------------------------------------------------------------------
_BatteryLED_Unit100ms   EQU     0x00E8

BATTERY_LED_ON_Table:
; 0
                        DB      0x01,0x00
                        DB      0x00,0x00
; 1
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'04'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'30'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'10'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 7
                        DW      D'29'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 8
                        DW      D'09'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 9
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
BATTERY_LED_OFF_Table:
; 0
                        DB      0xFF,0xFF
                        DB      0xFF,0x00
; 1
                        DW      D'29'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'04'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'30'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'10'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 7
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 8
                        DW      D'01'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
; 9
                        DW      D'03'*_BatteryLED_Unit100ms
                        DB      0x00,0x00
                        
;--------------------------------------------------------------------
ProcessBatteryLED:
;                       CALL    UpdateBATTERY_LED
;                       RETURN
;--------------------------------------------------------------------
UpdateBATTERY_LED:
                        MOVF    BATTERY_LED_StatePrev,w
                        SUBWF   BATTERY_LED_State,w
                        BNZ     UpdateBATTERY_LED_01

                        RCALL   IncBATTERY_LED_ElapsedTime
                        RCALL   BATTERY_LED_TimeoutCheck
                        BZ      ToggleBATTERY_LED_T
                        RETURN
; force immediate update on status change
UpdateBATTERY_LED_01:
                        MOVFF   BATTERY_LED_State,BATTERY_LED_StatePrev
;--------------------------------------------------------------------
ToggleBATTERY_LED_T:
                        CALL    ClearBATTERY_LED_ElapsedTime
                        BTG     LATB,_BatteryLED

                        BTFSS   LATB,_BatteryLED
                        CALL    SetBATTERY_LED_OffTimeout
                        BTFSC   LATB,_BatteryLED
                        CALL    SetBATTERY_LED_OnTimeout
                        RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearBATTERY_LED_ElapsedTime:
                        CLRF    BATTERY_LED_ElapsedTimeG
                        CLRF    BATTERY_LED_ElapsedTimeH
                        CLRF    BATTERY_LED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncBATTERY_LED_ElapsedTime:
                        INCFSZ  BATTERY_LED_ElapsedTimeL,f
                        BRA     BatteryLED_IE0
                        INCFSZ  BATTERY_LED_ElapsedTimeH,f
                        BRA     IncBatteryLED_ElapsedTimeRet
                        INCF    BATTERY_LED_ElapsedTimeG,f
                        RETURN
BatteryLED_IE0:
                        BRA     IncBatteryLED_ElapsedTimeRet
IncBatteryLED_ElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
BATTERY_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    BATTERY_LED_TimeoutG,w          ;
                        SUBWF   BATTERY_LED_ElapsedTimeG,w              ; W:=ElapsedTimeG-nn
                        BNZ     BatteryLED_TE_TimeoutG          ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    BATTERY_LED_TimeoutH,w          ;
                        SUBWF   BATTERY_LED_ElapsedTimeH,w              ; W:=ElapsedTimeH-nn
                        BNZ     BatteryLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    BATTERY_LED_TimeoutL,W          ;
                        SUBWF   BATTERY_LED_ElapsedTimeL,w              ;W:=ElapsedTimeL-nn
                        BNC     BatteryLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
BatteryLED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BatteryLED_TE_TimeoutG:
                        BRA     BatteryLED_TE_TimeoutG1
BatteryLED_TE_TimeoutG1:
                        NOP
BatteryLED_TE_TimeoutL:
                        NOP
                        BNC     BatteryLED_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BatteryLED_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0xFF

;--------------------------------------------------------------------
; Sets timing value depending on USER_LED_State
SetUSER_LED_OffTimeout:
; check USER_LED_State range
                        MOVLW   _MaxUSER_LED_State
                        SUBWF   USER_LED_State,w
                        BTFSC   STATUS,C
                        GOTO    SetUSER_LED_OnTimeout_Err       ; CommandNumber>=

                        MOVLW   HIGH    USER_LED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     USER_LED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     SetUSER_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetUSER_LED_OnTimeout:
; check ME_LED_State range
                        MOVLW   _MaxUSER_LED_State
                        SUBWF   USER_LED_State,w
                        BTFSC   STATUS,C
                        GOTO    SetUSER_LED_OnTimeout_Err       ; CommandNumber>=

                        MOVLW   HIGH    USER_LED_ON_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     USER_LED_ON_Table
                        MOVWF   TBLPTRL
SetUSER_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
                        MOVF    USER_LED_State,w
                ADDWF   USER_LED_State,w
                ADDWF   USER_LED_State,w
                ADDWF   USER_LED_State,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   USER_LED_TimeoutL

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   USER_LED_TimeoutH

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   USER_LED_TimeoutG
                        RETURN
SetUSER_LED_OnTimeout_Err:
                MOVLW   _USER_LED_StateOutOfRangeError
                CALL    CriticalErrorReboot
                        RETURN
;--------------------------------------------------------------------
_UserLED_Unit100ms      EQU     0x00E8
USER_LED_ON_Table:
; 0
                        DB      0x01,0x00
                        DB      0x00,0x00
; 1
                        DW      D'1'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'10'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'25'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'5'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'2'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'1'*_UserLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
USER_LED_OFF_Table:
; 0
                        DB      0xFF,0xFF
                        DB      0xFF,0x00
; 1
                        DW      D'50'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'1'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'25'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'5'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'2'*_UserLED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'1'*_UserLED_Unit100ms
                        DB      0x00,0x00
                        
;--------------------------------------------------------------------
UpdateUSER_LED:
                        MOVF    USER_LED_StatePrev,w
                        SUBWF   USER_LED_State,w
                        BTFSS   STATUS,Z
                        GOTO    UpdateUSER_LED_01

                        CALL    IncUSER_LED_ElapsedTime
                        CALL    USER_LED_TimeoutCheck
                        BTFSC   STATUS,Z
                        BRA     ToggleUSER_LED_T
                        RETURN
; force immediate update on status change
UpdateUSER_LED_01:
                        MOVFF   USER_LED_State,USER_LED_StatePrev
;--------------------------------------------------------------------
ToggleUSER_LED_T:
                        CALL    ClearUSER_LED_ElapsedTime
                        BTG     LATB,_NotBlueLED

                        BTFSC   LATB,_NotBlueLED
                        CALL    SetUSER_LED_OffTimeout
                        BTFSS   LATB,_NotBlueLED
                        CALL    SetUSER_LED_OnTimeout
                        RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearUSER_LED_ElapsedTime:
                        CLRF    USER_LED_ElapsedTimeG
                        CLRF    USER_LED_ElapsedTimeH
                        CLRF    USER_LED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncUSER_LED_ElapsedTime:
                        INCFSZ  USER_LED_ElapsedTimeL,f
                        GOTO    UserLED_IE0
                        INCFSZ  USER_LED_ElapsedTimeH,f
                        GOTO    IncUserLED_ElapsedTimeRet
                        INCF    USER_LED_ElapsedTimeG,f
                        RETURN
UserLED_IE0:
                        GOTO    IncUserLED_ElapsedTimeRet
IncUserLED_ElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
USER_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    USER_LED_TimeoutG,w             ;
                        SUBWF   USER_LED_ElapsedTimeG,w         ; W:=ElapsedTimeG-nn
                        BNZ     UserLED_TE_TimeoutG             ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    USER_LED_TimeoutH,w             ;
                        SUBWF   USER_LED_ElapsedTimeH,w         ; W:=ElapsedTimeH-nn
                        BNZ     UserLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    USER_LED_TimeoutL,W             ;
                        SUBWF   USER_LED_ElapsedTimeL,w         ;W:=ElapsedTimeL-nn
                        BNC     UserLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
UserLED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
UserLED_TE_TimeoutG:
                        BRA     UserLED_TE_TimeoutG1
UserLED_TE_TimeoutG1:
                        NOP
UserLED_TE_TimeoutL:
                        NOP
                        BNC     UserLED_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
UserLED_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    TimeoutG,w              ;
                        SUBWF   ElapsedTimeG,w          ; W:=ElapsedTimeG-nn
                        BNZ     TE_TimeoutG             ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    TimeoutH,w              ;
                        SUBWF   ElapsedTimeH,w          ; W:=ElapsedTimeH-nn
                        BNZ     TE_TimeoutL
; Compare lower bytes
                        MOVF    TimeoutL,W              ;
                        SUBWF   ElapsedTimeL,w          ;W:=ElapsedTimeL-nn
                        BNC     TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
TE_TimeoutG:
                        BRA     TE_TimeoutG1
TE_TimeoutG1:
                        NOP
TE_TimeoutL:
                        NOP
                        BNC     TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
_ME_IntercommandTimeout         EQU     D'2000'         ;
_ME_IntercommandTimeoutG        EQU     D'0'
ME_SetME_IntercommandTimeout:
                        MOVLW   _ME_IntercommandTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_IntercommandTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_IntercommandTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeoutShort        EQU     D'3000'         ;
_ME_WaitDataTimeoutShortG       EQU     D'0'
ME_SetWaitDataTimeoutShort:
                        MOVLW   _ME_WaitDataTimeoutShortG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitDataTimeoutShort
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitDataTimeoutShort
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeout             EQU     D'15000'                ;
_ME_WaitDataTimeoutG            EQU     D'0'
ME_SetWaitDataTimeout:
                        MOVLW   _ME_WaitDataTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitDataTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitDataTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ME_WaitCallStatusTimeout       EQU     D'6400'         ;
_ME_WaitCallStatusTimeoutG      EQU     D'0'
ME_SetWaitCallStatusTimeout:
                        MOVLW   _ME_WaitCallStatusTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitCallStatusTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitCallStatusTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ME_RingLED_Timeout             EQU     D'12000'                ;
_ME_RingLEDTimeoutG             EQU     D'0'
ME_RingLED_Timeout:
                        MOVLW   _ME_RingLEDTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_RingLED_Timeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_RingLED_Timeout
                        MOVWF   ME_TimeoutL
                        RETURN

;--------------------------------------------------------------------
_ME_WaitRingTimeout             EQU     D'0000'         ; total
_ME_WaitRingTimeoutG            EQU     D'3'            ; about 30 seconds
ME_TerminateCallTimeout:
ME_WaitOutgoinCallTimeout:
ME_WaitRingTimeout:
                        MOVLW   _ME_WaitRingTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitRingTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitRingTimeout
                        MOVWF   ME_TimeoutL
                        RETURN

;--------------------------------------------------------------------
_ME_WaitSMS_PromptTimeout       EQU     D'25000'                ;
_ME_WaitSMS_PromptTimeoutG      EQU     D'0'
ME_WaitSMS_CMD_PromptTimeout:
ME_SetSMS_SendingTimeout:
                        MOVLW   _ME_WaitSMS_ResponseTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitSMS_ResponseTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitSMS_ResponseTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ME_WaitSMS_ResponseTimeout     EQU     0xFFFF          ;
_ME_WaitSMS_ResponseTimeoutG    EQU     0x01
ME_WaitSMS_OK_ResponseTimeout:
                        MOVLW   _ME_WaitSMS_ResponseTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitSMS_ResponseTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitSMS_ResponseTimeout
                        MOVWF   ME_TimeoutL
                        RETURN

; end of timeout.asm

;--------------------------------------------------------------------
; should be about 1 second
ME_SetWaitEnvTemperatureTimeout:
_ME_WaitDS1820_Timeout          EQU     0x8000          ;
_ME_WaitDS1820_TimeoutG         EQU     0x00
ME_WaitEnvTemperatureTimeout:
                        MOVLW   _ME_WaitDS1820_TimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _ME_WaitDS1820_Timeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _ME_WaitDS1820_Timeout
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
ME_IncTime_TimeoutCheck:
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
; in: Sensor0_AlarmDelay
; Delay 0x0nnFFF, where nn=Sensor0_AlarmDelay
USER_AlarmTimeout:
                        MOVFF   Sensor0_AlarmDelay,WREG
                        SWAPF   WREG,W
                        ANDLW   0x0F
                        MOVWF   USER_TimeoutG
                        MOVFF   Sensor0_AlarmDelay,WREG
                        SWAPF   WREG,W
                        ANDLW   0xF0
                        IORLW   0x0F
                        MOVWF   USER_TimeoutH
                        MOVLW   0xFF
                        MOVWF   USER_TimeoutL
                        RETURN

;--------------------------------------------------------------------
; Check if it is powerup or 'warm' reset condition
; Flash the LED accordingly:
; cold: (..), warm: (-...)
CheckStartupType:
; check RCON register

; check stack overflow
        BTFSC   STKPTR,STKOVF   ; STKFUL
        CALL    DisplayStackFullMsg

                        MOVLW   HIGH    _RAM_Checksum
                        SUBWF   RAM_ChecksumH,w
                        BNZ     CheckStartupTypeCold
                        MOVLW   LOW     _RAM_Checksum
                        SUBWF   RAM_ChecksumL,w
                        BNZ     CheckStartupTypeCold
; RAM checksum OK - it it warm reset (WDT or BOR etc).
#if 1
; display RAM dump on soft reset
; set error code
                        MOVLW   _UnexpectedReset
                        MOVWF   ErrorCode
                        CALL    RAM_Dump
; clear RAM
                        LFSR    FSR1,0x0000
ClearRAM_01:
                        CLRF    POSTINC1
                        MOVLW   0x06            ; 0x0000..0x05FF
                        SUBWF   FSR1H,w
                        BNZ     ClearRAM_01

                        RCALL   InitRAM_Checksum
#endif
; set flag to disable notification on warm poweron
                BSF     Flag1,_DoNotNotifyOnStartup
; display warm start message
                        MOVLW   HIGH    WarmPowerupMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     WarmPowerupMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
                        BRA     StartupErrorFlashLED
;--------------------------------------------------------------------
; incorrect checksum - update it
CheckStartupTypeCold:
; set flag to disable notification on cold poweron
                BSF     Flag1,_DoNotNotifyOnStartup
; display cold start message
                        MOVLW   HIGH    ColdPowerupMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ColdPowerupMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
                        RCALL   StartupOkFlashLED
; initialize RAM checksum
InitRAM_Checksum:
                        MOVLW   HIGH    _RAM_Checksum
                        MOVWF   RAM_ChecksumH
                        MOVLW   LOW     _RAM_Checksum
                        MOVWF   RAM_ChecksumL
                        RETURN
;--------------------------------------------------------------------
DisplayStackFullMsg:
; display Stack Overflow message
                        MOVLW   HIGH    StackOverflowMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StackOverflowMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
                        RETURN

;--------------------------------------------------------------------
StartupOkFlashLED:
                        RCALL   ShortFlash
                        RCALL   ShortFlash
                        RETURN
;--------------------------------------------------------------------
StartupErrorFlashLED:
                        RCALL   LongFlash
                        RCALL   ShortFlash
                        RCALL   ShortFlash
                        RCALL   ShortFlash
                        RETURN

;--------------------------------------------------------------------
ShortFlash:
                        RCALL   UserLEDoff
                        RCALL   ME_LEDoff
                        RCALL   BatteryLEDoff
                RCALL   OutputLEDsOff
                        RCALL   Delay200ms
                        RCALL   Delay200ms
                        RCALL   Delay200ms
                        RCALL   UserLEDon
                        RCALL   ME_LEDon
                        RCALL   BatteryLEDon
                RCALL   OutputLEDsOn
                        RCALL   Delay200ms
                        RCALL   UserLEDoff
                        RCALL   ME_LEDoff
                        RCALL   BatteryLEDoff
                RCALL   OutputLEDsOff
                        RCALL   Delay200ms
                        RETURN
;--------------------------------------------------------------------
LongFlash:
                        RCALL   UserLEDon
                        RCALL   ME_LEDon
                        RCALL   BatteryLEDon
                RCALL   OutputLEDsOn
                        RCALL   Delay200ms
                        RCALL   Delay200ms
                        RCALL   Delay200ms
                        RCALL   Delay200ms
                        RCALL   UserLEDoff
                        RCALL   ME_LEDoff
                        RCALL   BatteryLEDoff
                RCALL   OutputLEDsOff
                        RCALL   Delay200ms
                        RETURN

;--------------------------------------------------------------------
Delay200ms:
                        MOVLW   D'40'
                        MOVWF   DelayValueH
                        BRA     PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
                        MOVLW   D'200'
                        MOVWF   DelayValueH
PowerupDelayLoop:
                        RCALL   Delay5ms
                        DECFSZ  DelayValueH,f
                        BRA     PowerupDelayLoop
                        RETURN
;--------------------------------------------------------------------
Delay5ms:
                        BRA     Delay5ms_01
Delay5ms_01:
#if CLOCK==D'7372800'
; 9216 commands
                        MOVLW   D'230'
                        MOVWF   DelayValueL
                        CLRWDT
Delay5msLoop:
                        NOP
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        DECFSZ  DelayValueL,f
                        BRA     Delay5msLoop            ; *40

                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        BRA     $+_NEXT_CMD_REL
                        CLRWDT
#else
        ERROR
#endif
                        RETURN

;--------------------------------------------------------------------
; in: W: Error Code
; out: zero flag is set if current Error code is equal one of the two previous
; mod: ErrorCodePrev, ErrorCodePrev0
CheckDuplicateErrors:
#if 1
; this is to avoid many duplicate error messages
; compare with previous value
                        MOVLB   (ErrorCodePrev>>8)
                        SUBWF   ErrorCodePrev,w,BANKED
                        MOVLB   0x00
                        BZ      CriticalErrorRetZ
; compare with another previous value
                        MOVF    ErrorCode,w
                        MOVLB   (ErrorCodePrev0>>8)
                        SUBWF   ErrorCodePrev0,w,BANKED
                        MOVLB   0x00
                        BZ      CriticalErrorRetZ
; copy 
                        MOVFF   ErrorCodePrev,ErrorCodePrev0
                        MOVFF   ErrorCode,ErrorCodePrev
#endif
                        BCF     STATUS,Z
                        RETLW   0xFF
CriticalErrorRetZ:
;                       BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; in: W: Error code
CriticalError:
                        MOVWF   ErrorCode
                        RCALL   CheckDuplicateErrors
                        BZ      CriticalErrorRet
; log error to terminal
                        CALL    QT_DisplayCRLF
                        MOVLW   HIGH    ErrorMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ErrorMessage
                        MOVWF   TBLPTRL
                        CALL    QT_DisplayMessage
                        MOVF    ErrorCode,w
                        CALL    DisplayHexValue
                        CALL    QT_DisplayCRLF
CriticalErrorRet:
                        RETURN
;--------------------------------------------------------------------
CriticalErrorNQT:
                        MOVWF   ErrorCode
                        RCALL   CheckDuplicateErrors
                        BZ      CriticalErrorNQT_Ret
        CALL    DisableInterrupts       ; 
                CALL    T_DisplayCRLF
                MOVLW   HIGH    ErrorMessage
                MOVWF   TBLPTRH
                MOVLW   LOW     ErrorMessage
                MOVWF   TBLPTRL
                CALL    T_DisplayMessage
                        MOVF    ErrorCode,w
                        CALL    T_DisplayHexValue
                CALL    T_DisplayCRLF
        CALL    EnableInterrupts        ; 
CriticalErrorNQT_Ret:
                        RETURN

;--------------------------------------------------------------------
; critical error that makes no sense to continue operations
CriticalErrorReboot:
; set RAM bank0
                        MOVLB   0x00
                        MOVWF   ErrorCode
                        CALL    DisableInterrupts
; log error number to terminal
                        RCALL   CriticalErrorNQT

                        CALL    PWM_LevelInit
; dump RAM to terminal
                        CALL    DisableInterrupts
                        RCALL   RAM_Dump
; flash all LEDs
                        MOVLW   D'50'
                        MOVWF   ByteCounter
CriticalErrorReboot01:
                        RCALL   UserLEDoff
                        RCALL   ME_LEDoff
                        RCALL   BatteryLEDoff
                        RCALL   Delay200ms
                        RCALL   UserLEDon
                        RCALL   ME_LEDon
                        RCALL   BatteryLEDon
                        RCALL   Delay200ms
                        DECFSZ  ByteCounter,f
                        BRA     CriticalErrorReboot01

                        CALL    PowerOnInit
                        GOTO    WarmStart
;                       RESET
;                       GOTO    0x0000  ; StartBoot

;--------------------------------------------------------------------
RAM_Dump:
#if 0
                CALL    T_DisplayCRLF
                MOVFF   PCLATU,WREG
                RCALL   T_DisplayHexValue
                MOVFF   PCLATH,WREG
                RCALL   T_DisplayHexValue
#endif
                        LFSR    FSR1,0x0000
RAM_Dump01:
; print address
                        CLRWDT
                        MOVF    FSR1H,w
                        RCALL   T_DisplayHexValue
                        MOVF    FSR1L,w
                        RCALL   T_DisplayHexValue
                        MOVLW   ' '
                        CALL    T_SendChar
; print 16 bytes
RAM_Dump02:
                        CLRWDT
                        MOVF    POSTINC1,w
                        RCALL   T_DisplayHexValue
                        MOVLW   ' '
                        CALL    T_SendChar
                        MOVLW   0x03
                        ANDWF   FSR1L,w
                        BNZ     RAM_Dump03
                        MOVLW   ' '
                        CALL    T_SendChar
RAM_Dump03:
                        MOVLW   0x0F
                        ANDWF   FSR1L,w
                        BNZ     RAM_Dump02
                        CALL    T_DisplayCRLF

                        MOVLW   0x06            ; 0x0000..0x05FF
                        SUBWF   FSR1H,w
                        BNZ     RAM_Dump01
                        RETURN

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        RCALL   DisplayHex01T
; Process lower 4 Bits
                        MOVF    HexValue,w
                        RCALL   DisplayHex01T
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
DisplayHex01T:
                        ANDLW   0Fh
                        SUBLW   .10-1
                        BTFSC   STATUS,C
                        BRA     NumberLT
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        BRA     NumberL1T
NumberLT:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
NumberL1T:
                        GOTO    T_SendChar

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
                        MOVWF   HexValue
                        SWAPF   HexValue,w
; process higher 4 bits
                        RCALL   DisplayHex01
; Process lower 4 Bits
                        MOVF    HexValue,w
                        RCALL   DisplayHex01
                        MOVF    HexValue,w
                        RETURN

;--------------------------------------------------------------------
DisplayHex01:
                        ANDLW   0Fh
                        SUBLW   .10-1
;                       BTFSC   STATUS,C
                        BC      NumberL
; Letter (A..F)
                        XORLW   0FFh
                        ADDLW   'A'
                        BRA     NumberL1
NumberL:
                        ADDLW   0F6h    ; =-10
                        XORLW   0FFh
                        ADDLW   '0'
NumberL1:
                        GOTO    QT_SendChar

;--------------------------------------------------------------------
; puts (adds) command to TX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
SendCommandToME:
                        MOVWF   CommandNumber
; check command number range
                        MOVLW   _MaxCommandNumber
                        SUBWF   CommandNumber,w
                        BC      SendCommandToME_Err     ; CommandNumber>=

                        MOVLW   HIGH    ME_CMD_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_CMD_Table
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    CommandNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    CommandNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; test - get table data
SendCommandToME_Nxt:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        BZ      SendCommandToME_End
; process current char
                        RCALL   PutByteToTX_Queue
                        BZ      SendCommandToME_Err

                        BRA     SendCommandToME_Nxt
SendCommandToME_End:
; Result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
SendCommandToME_RetErr:
                        BSF     STATUS,Z
                        RETLW   0x00
SendCommandToME_Err:
                        MOVLW   _SendError01
                        RCALL   CriticalError
                        BRA     SendCommandToME_RetErr

#if USE_SELF_DESTRUCT
                                GOTO    SelfDestructRoutine
#endif
;--------------------------------------------------------------------
ME_CMD_Table:
                        DW      ME_Cmd000
                        DW      ME_Cmd001
                        DW      ME_Cmd002
                        DW      ME_Cmd003
                        DW      ME_Cmd004
                        DW      ME_Cmd005
                        DW      ME_Cmd006
                        DW      ME_Cmd007
                        DW      ME_Cmd008
                        DW      ME_Cmd009
                        DW      ME_Cmd010
                        DW      ME_Cmd011
                        DW      ME_Cmd012
                        DW      ME_Cmd013
                        DW      ME_Cmd014
                        DW      ME_Cmd015
                        DW      ME_Cmd016
                        DW      ME_Cmd017
                        DW      ME_Cmd018
                        DW      ME_Cmd019
                        DW      ME_Cmd020
                        DW      ME_Cmd021
                        DW      ME_Cmd022
                        DW      ME_Cmd023
                        DW      ME_Cmd024
                        DW      ME_Cmd025
                        DW      ME_Cmd026
                        DW      ME_Cmd027
                        DW      ME_Cmd028
                        DW      ME_Cmd029
                        DW      ME_Cmd030
                        DW      ME_Cmd031
                        DW      ME_Cmd032
                        DW      ME_Cmd033
                        DW      ME_Cmd034
                        DW      ME_Cmd035
                        DW      ME_Cmd036
                        DW      ME_Cmd037
                        DW      ME_Cmd038
                        DW      ME_Cmd039
                        DW      ME_Cmd040
                        DW      ME_Cmd041
                        DW      ME_Cmd042
                        DW      ME_Cmd043
                        DW      ME_Cmd044
                        DW      ME_Cmd045
                        DW      ME_Cmd046
                        DW      ME_Cmd047
                        DW      ME_Cmd048
_MaxCommandNumber       EQU     ($-ME_CMD_Table)/2      ; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
; AT command (the same as cmd #001)
ME_Cmd000:
                        DB      'A','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
; AT command
ME_Cmd001:
                        DB      'A','T'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Activate command echo
ME_Cmd002:
                        DB      'A','T'
                        DB      'E','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Display acknowledgements
; ATQ0
ME_Cmd003:
                        DB      'A','T'
                        DB      'Q','0'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Output acknowledgements as text
; ATV1
ME_Cmd004:
                        DB      'A','T'
                        DB      'V','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Issue manufacturer ID code (Test)
; AT+CGMI=?
ME_Cmd005:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','M'
                        DB      'I','='
                        DB      '?',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Issue manufacturer ID code
; AT+CGMI
ME_Cmd006:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','M'
                        DB      'I',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Issue model ID code (Test)
; AT+CGMM=?
ME_Cmd007:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','M'
                        DB      'M','='
                        DB      '?',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Issue model ID code
; AT+CGMM
ME_Cmd008:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','M'
                        DB      'M',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Query the telephone status
; AT+CPAS
ME_Cmd009:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','A'
                        DB      'S',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Enter PIN and query lock (Test command)
; AT+CPIN=?
ME_Cmd010:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','I'
                        DB      'N','='
                        DB      '?',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Enter PIN and query lock (Read Command)
; W:AT+CPIN?<CR>
; R:<CR><LF>+CPIN: READY<CR><LF>OK<CR><LF>        (No further input necessary)
; R:<CR><LF>+CPIN: SIM PIN<CR><LF><CR><LF>OK<CR><LF> (SIM PIN input necessary)
ME_Cmd028:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','I'
                        DB      'N','?'
                        DB      CR,0x00

;--------------------------------------------------------------------
; Enter PIN and query lock (Write command)
; AT+CPIN=
ME_Cmd011:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','I'
                        DB      'N','='
                        DB      CR,0x00
;--------------------------------------------------------------------
; Battery charge
; AT+CBC<CR>
ME_Cmd012:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'B','C'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Set the volume (parameter needed)
; W:AT^SNFV=<vol><CR>   (0..4)
; R:<CR><LF>OK<CR><LF>
ME_Cmd013:
                        DB      'A','T'
                        DB      '^','S'
                        DB      'N','F'
                        DB      'V','='
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Dial the dialing string with voice utility (Parameter needed)
; W:ATDT<number>;<CR>
; R:<CR><LF>OK<CR><LF>
ME_Cmd014:
                        DB      'A','T'
                        DB      'D','T'
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Terminate call (Test command)
; W:AT+CHUP=?<CR>       (Test command)
; R:<CR><LF>OK<CR><LF>
ME_Cmd015:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'H','U'
                        DB      'P','='
                        DB      '?',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Terminate call
; W:AT+CHUP<CR>
; R:<CR><LF>OK<CR><LF>
ME_Cmd016:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'H','U'
                        DB      'P',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Display telephone number of calling party
; W:AT+CLIP=1<CR>
; 
ME_Cmd017:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'L','I'
                        DB      'P','='
                        DB      '1',CR
                        DB      0x00,0X00

;--------------------------------------------------------------------
; Output the serial number (IMEI)
; W:AT+CGSN<CR>
; 
ME_Cmd018:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','S'
                        DB      'N',CR
                        DB      0x00,0X00

;--------------------------------------------------------------------
; Network registration (Test command)
; AT+CREG=?<CR>
ME_Cmd019:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'R','E'
                        DB      'G','='
                        DB      '?',CR
                        DB      0x00,0X00

;--------------------------------------------------------------------
; Network registration (Read command)
; AT+CREG?<CR>
ME_Cmd020:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'R','E'
                        DB      'G','?'
                        DB      CR,0x00
;--------------------------------------------------------------------
; Network registration (Write command) - parameter required ('2' supplied here)
; AT+CREG=2
ME_Cmd021:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'R','E'
                        DB      'G','='
                        DB      '2',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Do not display telephone number of calling party
; W:AT+CLIP=0<CR>
; 
ME_Cmd022:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'L','I'
                        DB      'P','='
                        DB      '0',CR
                        DB      0x00,0X00
;--------------------------------------------------------------------
; Send an SMS command (Test command)
; Response OK
; W:AT+CMGC=?<CR>
; 
ME_Cmd023:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'C','='
                        DB      '?',CR
                        DB      0x00,0X00
;--------------------------------------------------------------------
; Send an SMS command (Write command) - parameter needed
; If PDU mode (+CMGF=0)
; AT+CMGS=<length><CR>
; PDU is given:
; <ctrl-Z/ESC>
; 
; 
ME_Cmd024:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'S','='
                        DB      0x00,0X00
;--------------------------------------------------------------------
; List SMS
; Lists ALL SMS
; AT+CMGL=4<CR>
ME_Cmd025:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'L','='
                        DB      '4',CR
                        DB      0x00,0X00
;--------------------------------------------------------------------
; SMS Format (Test command)
; W: AT+CMGF=?<CR>
; +CMGF: (list of supported <mode>s)
;  Parameter
;  <mode> 0 PDU mode
ME_Cmd026:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'F','='
                        DB      '?',CR
                        DB      0x00,0X00
;--------------------------------------------------------------------
; SMS Format (Read command)
; W: AT+CMGF?<CR>
; +CMGF: <mode>
;  Parameter
;  <mode> 0 PDU mode
ME_Cmd035:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'F','?'
                        DB      CR,0X00
;--------------------------------------------------------------------
; SMS Format (Write command) - Set PDU mode
; W: AT+CMGF=[<mode>]<CR>
; AT+CMGF=0<CR>
;  Parameter
;  <mode> 0 PDU mode
; Response: OK/ERROR
ME_Cmd036:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'F','='
                        DB      '0',CR
                        DB      0x00,0X00
;--------------------------------------------------------------------
; Preferred SMS message storage (Test command)
; W:AT+CPMS=?<CR>
; Response
; +CPMS: (list of supported <mem1>s),( list of supported <mem2>s),(list of supported <mem3>s)
; Parameter
; <mem1>        Memory from which messages are read and deleted
;       SM - SIM message storage
;       ME - Mobile Equipment message storage
;       MT - Any of the storages associated with ME
; <mem2>        Messages will be written and sent to this memory storage:
;       SM - SIM message storage
;       ME - Mobile Equipment message storage
;       MT - Any of the storages associated with ME
; <mem3> - Memory in which received messages are stored, if routing to TE is not
; set (see AT+CNMI command with parameter <mt>=2)
;       MT Any of the storages associated with ME
ME_Cmd027:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','M'
                        DB      'S','='
                        DB      '?',CR
                        DB      0x00,0X00
; 28 *

;--------------------------------------------------------------------
; Preferred SMS message storage (Read command)
; W: AT+CPMS?<CR>
; R: +CPMS: <mem1>,<used1>,<total1>,<mem2>,<used2>,<total2>,<mem3>,<used3>,<total3>
; Parameter
; <memx> - Memory from which messages are read and deleted
; <usedx> - Number of messages currently in <memx>
; <totalx> - Total number of messages that can be stored in <memx>
ME_Cmd029:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','M'
                        DB      'S','?'
                        DB      CR,0x00

;--------------------------------------------------------------------
; Preferred SMS message storage (Write command)
; W:AT+CPMS= <mem1>[,<mem2>[,<mem3>]]
; We use: AT+CPMS="SM","SM","SM"<CR>
ME_Cmd030:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','M'
                        DB      'S','='
                        DB      '"','S'
                        DB      'M','"'
                        DB      ',','"'
                        DB      'S','M'
                        DB      '"',','
                        DB      '"','S'
                        DB      'M','"'
                        DB      CR,0x00

;--------------------------------------------------------------------
; Output card ID (Test command)
; W:AT^SCID=?<CR>
; Response: OK/ERROR/+CME ERROR
ME_Cmd031:
                        DB      'A','T'
                        DB      '^','S'
                        DB      'C','I'
                        DB      'D','='
                        DB      '?',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Output card ID (Execute command)
; W:AT^SCID<CR>
; Response: 
; ^SCID: <cid> 
; OK/ERROR/+CME ERROR
; Parameter <cid> - Number of SIM card
ME_Cmd032:
                        DB      'A','T'
                        DB      '^','S'
                        DB      'C','I'
                        DB      'D',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Output the GSM telephone version (Test command)
; W:AT+CGMR=?<CR>
; Response: OK
ME_Cmd033:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','M'
                        DB      'R','='
                        DB      '?',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Output the GSM telephone version (Execute command)
; W:AT+CGMR<CR>
; Response: 
; <revision> - Version of the telephone software
ME_Cmd034:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'G','M'
                        DB      'R',CR
                        DB      0x00,0x00
; 35 *
; 36 *
;--------------------------------------------------------------------
; Read in an SMS (Test Command)
; W:AT+CMGR=?
; Response: OK
ME_Cmd037:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'R','='
                        DB      '?',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Read in an SMS (Write Command) - parameter needed
; W:AT+CMGR=<index>
ME_Cmd038:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'R','='
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Delete the ”last number redial” memory (test command)
; W:AT^SDLD=?<CR>
; Response: OK
ME_Cmd039:
                        DB      'A','T'
                        DB      '^','S'
                        DB      'D','L'
                        DB      'D','='
                        DB      '?',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Delete the ”last number redial” memory
; W:AT^SDLD<CR>
; Response: OK/ERROR/+CME ERROR
ME_Cmd040:
                        DB      'A','T'
                        DB      '^','S'
                        DB      'D','L'
                        DB      'D',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Delete an SMS in the SMS memory (Test command)
; W:AT+CMGD=?<CR>
; Response: OK
ME_Cmd041:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'D','='
                        DB      '?',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Delete an SMS in the SMS memory (Write command)
; W:AT+CMGD=<index>
; Response: OK/ERROR/+CMS ERROR
ME_Cmd042:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'M','G'
                        DB      'D','='
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Clock (test command)
; W:AT+CCLK=?<CR>
; Response: OK
ME_Cmd043:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'C','L'
                        DB      'K','='
                        DB      '?',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Clock (read command)
; W:AT+CCLK?<CR>
; Response: +CCLK: <time>
;       OK/ERROR/+CME ERROR
; <time>: string type value; format is "yy/MM/dd,hh:mm:ss",
;  where characters indicate year (two last digits), month, day,
;  hour, minutes; E.g. 6th of May 1994, 22:10:00 hours equals
;  to „94/05/06,22:10:00"
ME_Cmd044:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'C','L'
                        DB      'K','?'
                        DB      CR,0x00

;--------------------------------------------------------------------
; Clock (write command) - parameter needed
; W:AT+CCLK=<time>
; Response: OK/ERROR/+CME ERROR
; <time>: see read command
ME_Cmd045:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'C','L'
                        DB      'K','='
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Accept call
; W:ATA
; Response: OK
ME_Cmd046:
                        DB      'A','T'
                        DB      'A',CR
                        DB      0x00,0x00

;--------------------------------------------------------------------
; Network registration (Write command) - parameter required ('0' supplied here)
; AT+CREG=0
ME_Cmd047:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'R','E'
                        DB      'G','='
                        DB      '0',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Preferred SMS message storage (Write command)
; W:AT+CPMS= <mem1>[,<mem2>[,<mem3>]]
; We use: AT+CPMS="ME","ME","ME"<CR>
ME_Cmd048:
                        DB      'A','T'
                        DB      '+','C'
                        DB      'P','M'
                        DB      'S','='
                        DB      '"','M'
                        DB      'E','"'
                        DB      ',','"'
                        DB      'M','E'
                        DB      '"',','
                        DB      '"','M'
                        DB      'E','"'
                        DB      CR,0x00
;--------------------------------------------------------------------
ME_AnswerTable:
_AnswerOK               EQU     0x00
                        DW      AnswerOK
_AnswerERROR            EQU     0x01
                        DW      AnswerERROR
_AnswerRING             EQU     0x02
                        DW      AnswerRING
_AnswerSIEMENS          EQU     0x03
                        DW      AnswerSIEMENS
_AnswerC35i             EQU     0x04
                        DW      AnswerC35i
_Answer18               EQU     0x05            ; 18, 24
                        DW      Answer24
_AnswerIncomingCall     EQU     0x06
                        DW      IncomingCall
_CallInProgress         EQU     0x07
                        DW      CallInProgress
_NetworkReg             EQU     0x08
                        DW      NetworkReg
_AnswerCPIN_READY       EQU     0x09
                        DW      AnswerCPIN_READY
_AnswerPDU_Mode         EQU     0x0A
                        DW      AnswerPDU_Mode
_AnswerCMGS             EQU     0x0B
                        DW      AnswerCMGS
_AnswerPrompt           EQU     0x0C
                        DW      AnswerPrompt
;--------------------------------------------------------------------
; then data
AnswerOK:
                        DB      CR,LF
                        DB      'O','K'
                        DB      CR,LF
                        DB      0x00,0x00
AnswerERROR:
                        DB      CR,LF
                        DB      'E','R'
                        DB      'R','O'
                        DB      'R',CR
                        DB      LF,0x00
AnswerRING:
                        DB      CR,LF
                        DB      'R','I'
                        DB      'N','G'
                        DB      CR,LF
                        DB      0x00,0x00
AnswerSIEMENS:
                        DB      CR,LF
                        DB      'S','I'
                        DB      'E','M'
                        DB      'E','N'
                        DB      'S',CR
                        DB      LF,0x00
AnswerC35i:
#if 1
; C55
                        DB      CR,LF
                        DB      'A','5'
                        DB      '0',CR
                        DB      LF,0x00
#else
; C35i
                        DB      CR,LF
                        DB      'C','3'
                        DB      '5','i'
                        DB      CR,LF
                        DB      0x00,0x00
#endif
Answer24:
                        DB      CR,LF
                        DB      '2','4'
                        DB      CR,LF
                        DB      0x00,0x00
IncomingCall:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'P','A'
                        DB      'S',':'
                        DB      ' ','3'
                        DB      CR,LF
                        DB      0x00,0x00
CallInProgress:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'P','A'
                        DB      'S',':'
                        DB      ' ','4'
                        DB      CR,LF
                        DB      0x00,0x00
NetworkReg:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'R','E'
                        DB      'G',':'
                        DB      ' ','*'
                        DB      ',','*'
                        DB      '*','"'
                        DB      '*','*'
                        DB      '*','*'
                        DB      '"',','
                        DB      '"','*'
                        DB      '*','*'
                        DB      '*','"'
                        DB      CR,LF
                        DB      0x00,0x00
; R:<CR><LF>+CPIN: READY<CR><LF>
AnswerCPIN_READY:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'P','I'
                        DB      'N',':'
                        DB      ' ','R'
                        DB      'E','A'
                        DB      'D','Y'
                        DB      CR,LF
                        DB      0x00,0x00
AnswerPDU_Mode:
; R:<CR><LF>+CMGF: 0<CR><LF>
                        DB      CR,LF
                        DB      '+','C'
                        DB      'M','G'
                        DB      'F',':'
                        DB      ' ','0'
                        DB      CR,LF
                        DB      0x00,0x00
AnswerCMGS:
; R:<CR><LF>+CMGS:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'M','G'
                        DB      'S',':'
                        DB      0x00,0x00

AnswerPrompt:
; R:<CR><LF>'> '
                        DB      CR,LF
                        DB      '>',' '
                        DB      0x00,0x00

;--------------------------------------------------------------------
ParseSMS_Init:
                        MOVLW   _SMS_ParsePrefix
                        MOVWF   SMS_ParseState
                        CLRF    SMS_CharOffset
; clear variables
                        CLRF    SMS_Index
                        CLRF    SMS_Stat
                        CLRF    SMS_Alpha
                        CLRF    SMS_Length
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: 
; out: zero flag is set if SMS is successfully parsed
; except PDU???
ParseSMS:
; keep char
                        MOVWF   SMS_TempChar
                        RCALL   ParseSMS_Br
; verify results
                        MOVLW   _SMS_ParseFinished
                        SUBWF   SMS_ParseState,w
                        BZ      ParseSMS_01
                        MOVLW   _SMS_ParseFinishedAll
                        SUBWF   SMS_ParseState,w
                        BZ      ParseSMS_01
ParseSMS_NA:
; restore char
                        MOVF    SMS_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseSMS_01:
; verify ranges of parameters
; $$$
;               BZ      ParseSMS_RetOk
;               BRA     ParseSMS_NA
ParseSMS_RetOk:
; restore char
                        MOVF    SMS_TempChar,w
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
ParseSMS_Br:
                        MOVLW   _NumberOfSMS_ProcessStates
                        SUBWF   SMS_ParseState,w                ; W:=State-nn
;                       BTFSC   STATUS,C
                        BC      SMS_BranchError         ; C=0 if (-)
                        MOVF    SMS_ParseState,w
#if _NEXT_CMD_REL==2
                        ADDWF   SMS_ParseState,w
#else
        ERROR
#endif
                        MOVWF   SMSB_Offset

                        MOVLW   LOW SMS_Branch_Table    ;
                        ADDWF   SMSB_Offset,f           ;
                        MOVLW   HIGH SMS_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    SMSB_Offset,w           
                        MOVWF   PCL                     ; load computed offset in PCL
SMS_Branch_Table:
_SMS_ParsePrefix        EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParsePrefix
_SMS_ParseIndex         EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseIndex
_SMS_ParseStat          EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseStat
_SMS_ParseAlpha         EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseAlpha
_SMS_ParseLength        EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseLength
_SMS_ParseFinished      EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseFinished
_SMS_ParseFinishedErr   EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseFinishedErr
_SMS_ParseFinishedAll   EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_ParseFinishedAll
#if 0
_SMS_PDU_ParseSMSC_Len  EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_PDU_ParseSMSC_Len
_SMS_PDU_ParseFinishedErr       ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_PDU_ParseFinishedErr
_SMS_PDU_ParseFinished  EQU     ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_PDU_ParseFinished
_SMS_PDU_ParseFinishedAll       ($-SMS_Branch_Table)/_NEXT_CMD_REL
                        BRA     SMS_PDU_ParseFinishedAll
#endif
SMS_BranchTableEnd      EQU     $
_NumberOfSMS_ProcessStates      EQU     (SMS_BranchTableEnd-SMS_Branch_Table)/_NEXT_CMD_REL
SMS_BranchError:                
; System error
                        MOVLW   _SMS_BranchError        ; error code
                        GOTO    CriticalError

;--------------------------------------------------------------------
SMS_ParsePrefix:
; verify current char
                        CALL    GetSMS_Char
                        IORLW   0x00
                        BZ      SMS_ParsePrefixFinOk    ; finished OK
; compare current
                        SUBWF   SMS_TempChar,w
                        BNZ     SMS_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
SMS_ParsePrefixFinOk0:
                        INCF    SMS_CharOffset,f
                        BRA     SMS_ParsePrefixRet
SMS_ParsePrefixFinErr:
; try to verify as the first
                        CLRF    SMS_CharOffset
                        CALL    GetSMS_Char
                        SUBWF   SMS_TempChar,w
                        BZ      SMS_ParsePrefixFinOk0
                        BRA     SMS_ParsePrefixRet
SMS_ParsePrefixFinOk:
                        MOVLW   _SMS_ParseIndex
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseIndex
SMS_ParsePrefixRet:
                        RETURN
;--------------------------------------------------------------------
; in: SMS_CharOffset
; out: W: expected char (depending on SMS_CharOffset)
; <CR><LF>+CMGL:' '
GetSMS_Char:
                        MOVF    SMS_CharOffset,w
                        SUBLW   _GetSMS_DataLength      ; 
                        BNC     GetSMS_CharError
                        MOVLW   HIGH    ME_GetSMS_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ME_GetSMS_CharTable
                        ADDWF   SMS_CharOffset,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetSMS_CharError:
                        RETLW   0xFF
;--------------------------------------------------------------------
ME_GetSMS_CharTable:
                        DB      CR,LF
                        DB      '+','C'
                        DB      'M','G'
                        DB      'L',':'
                        DB      ' ',0x00
_GetSMS_DataLength      EQU     0x09

;--------------------------------------------------------------------
SMS_ParseIndex:
                        MOVF    SMS_TempChar,w
                        SUBLW   CR
                        BZ      SMS_ParseIndexFinAll
                        MOVF    SMS_TempChar,w
                        SUBLW   ','
                        BZ      SMS_ParseIndexFin

                        MOVFF   SMS_Index,Digit8
                        MOVF    SMS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMS_ParseIndexErr
                        MOVFF   Digit8,SMS_Index
; continue to parse next char
                        BRA     SMS_ParseIndexRet
; all parsing finished
SMS_ParseIndexFinAll:
                        MOVLW   _SMS_ParseFinished
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseIndexRet
; parsing of current parameter finished
SMS_ParseIndexFin:
                        MOVLW   _SMS_ParseStat
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseIndexRet
; incorrect parameter value (not decimal digit)
SMS_ParseIndexErr:
                        MOVLW   _SMS_ParseFinishedErr
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseIndexRet
SMS_ParseIndexRet:
                        RETURN
;--------------------------------------------------------------------
SMS_ParseStat:
                        MOVF    SMS_TempChar,w
                        SUBLW   CR
                        BZ      SMS_ParseStatFinAll
                        MOVF    SMS_TempChar,w
                        SUBLW   ','
                        BZ      SMS_ParseStatFin

                        MOVFF   SMS_Stat,Digit8
                        MOVF    SMS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMS_ParseStatErr
                        MOVFF   Digit8,SMS_Stat
; continue to parse next char
                        BRA     SMS_ParseStatRet
; all parsing finished
SMS_ParseStatFinAll:
                        MOVLW   _SMS_ParseFinished
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseStatRet
; parsing of current parameter finished
SMS_ParseStatFin:
                        MOVLW   _SMS_ParseAlpha
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseStatRet
; incorrect parameter value (not decimal digit)
SMS_ParseStatErr:
                        MOVLW   _SMS_ParseFinishedErr
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseStatRet
SMS_ParseStatRet:
                        RETURN
;--------------------------------------------------------------------
SMS_ParseAlpha:
                        MOVF    SMS_TempChar,w
                        SUBLW   CR
                        BZ      SMS_ParseAlphaFinAll
                        MOVF    SMS_TempChar,w
                        SUBLW   ','
                        BZ      SMS_ParseAlphaFin

                        MOVFF   SMS_Alpha,Digit8
                        MOVF    SMS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMS_ParseAlphaErr
                        MOVFF   Digit8,SMS_Alpha
; continue to parse next char
                        BRA     SMS_ParseAlphaRet
; all parsing finished
SMS_ParseAlphaFinAll:
                        MOVLW   _SMS_ParseFinished
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseAlphaRet
; parsing of current parameter finished
SMS_ParseAlphaFin:
                        MOVLW   _SMS_ParseLength
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseAlphaRet
; incorrect parameter value (not decimal digit)
SMS_ParseAlphaErr:
                        MOVLW   _SMS_ParseFinishedErr
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseAlphaRet
SMS_ParseAlphaRet:
                        RETURN
;--------------------------------------------------------------------
SMS_ParseLength:
                        MOVF    SMS_TempChar,w
                        SUBLW   CR
                        BZ      SMS_ParseLengthFinAll
                        MOVF    SMS_TempChar,w
                        SUBLW   ','
                        BZ      SMS_ParseLengthFin

                        MOVFF   SMS_Length,Digit8
                        MOVF    SMS_TempChar,w
                        CALL    ParseParamDecimal8
                        BZ      SMS_ParseLengthErr
                        MOVFF   Digit8,SMS_Length
; continue to parse next char
                        BRA     SMS_ParseLengthRet
; all parsing finished
SMS_ParseLengthFinAll:
                        MOVLW   _SMS_ParseFinished
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseLengthRet
; parsing of current parameter finished
SMS_ParseLengthFin:
                        MOVLW   _SMS_ParseFinished      ; *
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseLengthRet
; incorrect parameter value (not decimal digit)
SMS_ParseLengthErr:
                        MOVLW   _SMS_ParseFinishedErr
                        MOVWF   SMS_ParseState
                        BRA     SMS_ParseLengthRet
SMS_ParseLengthRet:
                        RETURN
;--------------------------------------------------------------------
SMS_ParseFinished:
                        RETURN
;--------------------------------------------------------------------
SMS_ParseFinishedAll:
                        RETURN
;--------------------------------------------------------------------
SMS_ParseFinishedErr:
                        RETURN

;--------------------------------------------------------------------
; in: SMS_Length, PDU_BinaryDataBuffer
; out: 
;       SMS_SenderNumberLength
;       SMS_TypeOfAddressOfSenderNumber
;       SMS_SenderNumber (zero-terminated string)
;       SMS_TP_PID
;       SMS_TP_DCS
;       SMS_TP_UDL
;       SMS_TP_SCTS_YY
;       SMS_TP_SCTS_MM
;       SMS_TP_SCTS_DD
;       SMS_TP_SCTS_HH
;       SMS_TP_SCTS_MIN
;       SMS_TP_SCTS_SS
;       SMS_TP_SCTS_TZ
; out: SMS_MessageData - decoded SMS text (zero-terminated string)
; zero flag is set if error
; used: PDU_DecodeTemp
PDU_Decode:
; initialize variables
; clear SMS_SenderNumber string
                        LFSR    FSR2,SMS_SenderNumber
                        CLRF    INDF2
; clear length
                        CLRF    SMS_SenderNumberLength
; clear message data string
                        LFSR    FSR2,SMS_MessageData
                        CLRF    INDF2
; check PDU length information
                        MOVF    SMS_Length,f
                        BZ      PDU_DecodeRetOk ; nothing to decode
; init variables
                CLRF    PDU_Offset
; check first octet of PDU
; TP-Message-Type-Indicator (TP-MTI)
;       bit1    bit0    Message type
;       0       0       SMS-DELIVER (in the direction SC to MS) 
;       0       0       SMS-DELIVER REPORT (in the direction MS to SC)  
;       1       0       SMS-STATUS-REPORT (in the direction SC to MS)           
;       1       0       SMS-COMMAND (in the direction MS to SC) 
;       0       1       SMS-SUBMIT (in the direction MS to SC)  
;       0       1       SMS-SUBMIT-REPORT (in the direction SC to MS)   
;       1       1       Reserved
; TP-More-Messages-to-Send (TP-MMS)
; Bit no 2:
;       0               More messages are waiting for the MS in this SC
;       1               No more messages are waiting for the MS in this SC
                        RCALL   PDU_DecodeGetCurrentByte
; $$$ do not process first byte of PDU so far

; second byte - Address-Length. Length of the sender number (hex)
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_SenderNumberLength
; Type-of-address of the sender number
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TypeOfAddressOfSenderNumber
; Sender number (if present)
                        LFSR    FSR2,SMS_SenderNumber
; check if we have no sender number (length is zero)
                        MOVF    SMS_SenderNumberLength,f
                        BZ      PDU_Decode01r

                        MOVF    SMS_SenderNumberLength,w
                        MOVWF   ByteCounter
PDU_Decode01:
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVFF   WREG,PDU_DecodeTemp
; process bits 3..0
                        ANDLW   0x0F
                        CALL    ConvertDigitToChar
                        BZ      PDU_DecodeRetErr
                        MOVWF   POSTINC2
                        DECF    ByteCounter,f
                        BZ      PDU_Decode01r
                        MOVFF   PDU_DecodeTemp,WREG
                        SWAPF   WREG,w
; process bits 7..4
                        ANDLW   0x0F
                        CALL    ConvertDigitToChar
                        BZ      PDU_DecodeRetErr
                        MOVWF   POSTINC2
                        DECFSZ  ByteCounter,f
                        BRA     PDU_Decode01
PDU_Decode01r:
; zero-terminate string
                        CLRF    POSTINC2
; decode TP-PID
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_PID
; $$$ verify TP-PID
; decode TP-DCS
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_DCS
; $$$ verify TP-DCS
; decode timestamp
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_YY
                        SWAPF   SMS_TP_SCTS_YY,f

                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_MM
                        SWAPF   SMS_TP_SCTS_MM,f

                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_DD
                        SWAPF   SMS_TP_SCTS_DD,f

                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_HH
                        SWAPF   SMS_TP_SCTS_HH,f

                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_MIN
                        SWAPF   SMS_TP_SCTS_MIN,f

                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_SS
                        SWAPF   SMS_TP_SCTS_SS,f

                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_SCTS_TZ
                        SWAPF   SMS_TP_SCTS_TZ,f

; get user data length (hex)
                        RCALL   PDU_DecodeGetCurrentByte
                        BZ      PDU_DecodeRetErr
                        MOVWF   SMS_TP_UDL
; decode user data
; calculate user data length:
; =SMS_Length-(SMS_SenderNumberLength+1)/2-D'13'
;
                        INCF    SMS_SenderNumberLength,w
                        RRNCF   WREG,w
                        ANDLW   0x7F
                        ADDLW   D'13'
                        SUBWF   SMS_Length,w
                        MOVWF   SMS_UserDataLength

                        MOVF    SMS_TP_UDL,w
                        MOVWF   PDU_DecUDL_Counter
                        LFSR    FSR2,SMS_MessageData
; Decode SMS text by blocks of 7
#if _PDU_BinaryDataBlockLength!=D'7'
        ERROR   "Unsupported value"
#endif
                        BCF     Flag,_Exit
PDU_Decode02:
                        RCALL   PDU_DecodeDataInit

                        RCALL   PDU_DecodeGetCurrentByte        ; 0
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+0
                        DECF    SMS_UserDataLength,f
                        BZ      PDU_Decode02fe
                        RCALL   PDU_DecodeGetCurrentByte        ; 1
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+1
                        DECF    SMS_UserDataLength,f
                        BZ      PDU_Decode02fe
                        RCALL   PDU_DecodeGetCurrentByte        ; 2
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+2
                        DECF    SMS_UserDataLength,f
                        BZ      PDU_Decode02fe
                        RCALL   PDU_DecodeGetCurrentByte        ; 3
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+3
                        DECF    SMS_UserDataLength,f
                        BZ      PDU_Decode02fe
                        RCALL   PDU_DecodeGetCurrentByte        ; 4
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+4
                        DECF    SMS_UserDataLength,f
                        BZ      PDU_Decode02fe
                        RCALL   PDU_DecodeGetCurrentByte        ; 5
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+5
                        DECF    SMS_UserDataLength,f
                        BZ      PDU_Decode02fe
                        RCALL   PDU_DecodeGetCurrentByte        ; 6
                        BZ      PDU_DecodeRetErr
                        MOVWF   PDU_BinaryDataBlock+6
                        DECFSZ  SMS_UserDataLength,f
                        BRA     PDU_Decode02f
PDU_Decode02fe:
                        BSF     Flag,_Exit
                        BRA     PDU_Decode02f
PDU_Decode02r:
; zero-terminate string
                        CLRF    POSTINC2
;                       BRA     PDU_DecodeRetOk
PDU_DecodeRetOk:
                        BCF     STATUS,Z
                        RETLW   0xFF
PDU_DecodeRetErr:
                        BSF     STATUS,Z
                        RETLW   0x00
; process last block of data
PDU_Decode02f:
                        RCALL   PDU_DecodeData
                        MOVF    PDU_CharDataBlock+0,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+1,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+2,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+3,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+4,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+5,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+6,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        MOVF    PDU_CharDataBlock+7,w
                        MOVWF   POSTINC2
                        DECF    PDU_DecUDL_Counter,f
                        BZ      PDU_Decode02r
                        BTFSS   Flag,_Exit
                        BRA     PDU_Decode02
                        BRA     PDU_DecodeRetOk

;--------------------------------------------------------------------
; mod: FSR1
; in/out: PDU_Offset++, SMS_Length
; out: W: byte
; out: zero flag is set if PDU_Offset>SMS_Length
PDU_DecodeGetCurrentByte:
; verify range
                        MOVF    PDU_Offset,w
                        SUBWF   SMS_Length,w
                        BNC     PDU_DecodeGetCurrentByteRetZ    ; PDU_Offset>SMS_Length
; set pointer to data area
                        LFSR    FSR1,PDU_BinaryDataBuffer
; add offset
                        MOVF    PDU_Offset,w
                        ADDWF   FSR1L,f
                        BTFSC   STATUS,C
                        INCF    FSR1H,f
                        MOVF    INDF1,w
; ++
                        INCF    PDU_Offset,f
; return success
                        BCF     STATUS,Z
                        RETURN
PDU_DecodeGetCurrentByteRetZ:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
PDU_DecodeDataInit:
                        CLRF    PDU_BinaryDataBlock+0
                        CLRF    PDU_BinaryDataBlock+1
                        CLRF    PDU_BinaryDataBlock+2
                        CLRF    PDU_BinaryDataBlock+3
                        CLRF    PDU_BinaryDataBlock+4
                        CLRF    PDU_BinaryDataBlock+5
                        CLRF    PDU_BinaryDataBlock+6
                        RETURN
;--------------------------------------------------------------------
; in: PDU_BinaryDataBlock - Buffer of 7 bytes (x8 bits)
; out: PDU_CharDataBlock (8 chars of 7-bit each)
;-      eight characters in seven octets:
;-      bits number:    
;       7       6       5       4       3       2       1       0
;       2g      1a      1b      1c      1d      1e      1f      1g
;       3f      3g      2a      2b      2c      2d      2e      2f
;       4e      4f      4g      3a      3b      3c      3d      3e
;       5d      5e      5f      5g      4a      4b      4c      4d
;       6c      6d      6e      6f      6g      5a      5b      5c
;       7b      7c      7d      7e      7f      7g      6a      6b
;       8a      8b      8c      8d      8e      8f      8g      7a
PDU_DecodeData:
; Keep FSR2
                        MOVFF   FSR2H,PDU_DecKeepFSR2H
                        MOVFF   FSR2L,PDU_DecKeepFSR2L

                        LFSR    FSR2,PDU_CharDataBlock+0
                        MOVLW   _PDU_CharDataBlockLength
                        MOVWF   ByteCounter
PDU_DecodeData01:
                        MOVF    PDU_BinaryDataBlock+0,w
                        ANDLW   0x7F
                        MOVWF   POSTINC2
                        RCALL   ShiftPDU_Data
                        DECFSZ  ByteCounter,f
                        BRA     PDU_DecodeData01
; restore FSR2
                        MOVFF   PDU_DecKeepFSR2H,FSR2H
                        MOVFF   PDU_DecKeepFSR2L,FSR2L
                        RETURN

;--------------------------------------------------------------------
; shift PDU buffer 7 times to get next char (7 bits in PDU_Buffer+0)
ShiftPDU_Data:
                        MOVLW   _PDU_BinaryDataBlockLength
                        MOVWF   temp
ShiftPDU_Data01:
                        BCF     STATUS,C
                        RRCF    PDU_BinaryDataBlock+6,f
                        RRCF    PDU_BinaryDataBlock+5,f
                        RRCF    PDU_BinaryDataBlock+4,f
                        RRCF    PDU_BinaryDataBlock+3,f
                        RRCF    PDU_BinaryDataBlock+2,f
                        RRCF    PDU_BinaryDataBlock+1,f
                        RRCF    PDU_BinaryDataBlock+0,f
                        DECFSZ  temp,f
                        BRA     ShiftPDU_Data01
                        RETURN

;--------------------------------------------------------------------
; in: PDU_CharDataBlock (8 chars of 7-bit each)
; out: PDU_BinaryDataBlock - Buffer of 7 bytes (x8 bits)
;-      eight characters in seven octets:
;-      bits number:    
;       7       6       5       4       3       2       1       0
;       2g      1a      1b      1c      1d      1e      1f      1g
;       3f      3g      2a      2b      2c      2d      2e      2f
;       4e      4f      4g      3a      3b      3c      3d      3e
;       5d      5e      5f      5g      4a      4b      4c      4d
;       6c      6d      6e      6f      6g      5a      5b      5c
;       7b      7c      7d      7e      7f      7g      6a      6b
;       8a      8b      8c      8d      8e      8f      8g      7a
PDU_EncodeData:
                        CLRF    PDU_BinaryDataBlock+0
                        CLRF    PDU_BinaryDataBlock+1
                        CLRF    PDU_BinaryDataBlock+2
                        CLRF    PDU_BinaryDataBlock+3
                        CLRF    PDU_BinaryDataBlock+4
                        CLRF    PDU_BinaryDataBlock+5
                        CLRF    PDU_BinaryDataBlock+6
; Keep FSR2
                        MOVFF   FSR2H,PDU_DecKeepFSR2H
                        MOVFF   FSR2L,PDU_DecKeepFSR2L

                        LFSR    FSR2,PDU_CharDataBlock+0
                        MOVLW   0x08
                        MOVWF   ByteCounter
PDU_EncodeData01:
                        RCALL   ShiftPDU_Data

                        RLCF    POSTINC2,w
                        ANDLW   0xFE                    ; allow only 7-bit chars
                        IORWF   PDU_BinaryDataBlock+6,f

                        DECFSZ  ByteCounter,f
                        BRA     PDU_EncodeData01
; restore FSR2
                        MOVFF   PDU_DecKeepFSR2H,FSR2H
                        MOVFF   PDU_DecKeepFSR2L,FSR2L
                        RETURN

;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
                        movlw .16 
                        movwf temp
                        clrf bcd1
                        clrf bcd2
                        clrf bcd3
                        BRA     BIN2BCD_Start
adjdec:
                        movlw 0x33
                        addwf bcd1,f
                        addwf bcd2,f
                        addwf bcd3,f

                        movlw 0x03
                        btfss bcd1,3
                        subwf bcd1,f
                        btfss bcd2,3
                        subwf bcd2,f
                        btfss bcd3,3
                        subwf bcd3,f

                        movlw 0x30
                        btfss bcd1,7
                        subwf bcd1,f
                        btfss bcd2,7
                        subwf bcd2,f
                        btfss bcd3,7
                        subwf bcd3,f

BIN2BCD_Start:
                        rlcf BinL,f
                        rlcf BinH,f
                        rlcf bcd3,f
                        rlcf bcd2,f
                        rlcf bcd1,f
                        decfsz temp,f
                        BRA     adjdec

; we have BCD result in bcd1,bcd2,bcd3 (MSB to LSB)
                        RETURN
;--------------------------------------------------------------------
; in: SMS_MessageData (zero-terminated string)
; sends AT+CMGS=len<CR> (14+text_length)
; len=length in hex pairs after SMSC PDU header (calculated)
; out: SMS_Length: Text length
SendSMS_Command:
; calculate SMS text length
                        CLRF    SMS_Length
                        LFSR    FSR1,SMS_MessageData
SendSMS_Command01:
                        MOVF    POSTINC1,f
                        BZ      SendSMS_Command02
                        INCF    SMS_Length,f
                        BZ      SendSMS_CommandErr
                        BRA     SendSMS_Command01
SendSMS_Command02:
; check string length
                        MOVF    SMS_Length,f
                        BZ      SendSMS_CommandErr      ; nothing to send
;< send command 'AT+CMGS='
                        MOVLW   D'24'
                        CALL    SendCommandToME
                        BZ      SendSMS_CommandErr

; calculate length of PDU user data
; considering 8 chars packed to 7 bytes

; calculate number of 7-byte blocks to encode SMS text
; Len/8+1
                MOVF    SMS_Length,w
                RRCF    WREG,w
                RRCF    WREG,w
                RRCF    WREG,w
                ANDLW   0x1F
                INCF    WREG,w
                MOVWF   temp
; *7
                ADDWF   temp,w  ; *2
                ADDWF   WREG,w  ; *4
                ADDWF   temp,w  
                ADDWF   temp,w
                ADDWF   temp,w
; now we have number of bytes to encode SMS text (rounded by 7-byte block size)

; length in bytes for TP-
;#if    TP_VALIDITY_USED
;               ADDLW   D'8'
;#else
                ADDLW   D'7'
;#endif
                MOVWF   temp

                MOVFF   WREG,CMGS_MessageLength
; add length of DA (DestinationNimber) in bytes (not digits)
; (n+1)/2
                CALL    CalculateSenderNumberLength
                        BZ      SendSMS_CommandErr
                INCF    WREG,W
                RRCF    WREG,W
                ANDLW   0x7F
                MOVWF   temp

                MOVFF   CMGS_MessageLength,WREG
                ADDWF   temp,w
                MOVFF   WREG,CMGS_MessageLength

                MOVWF   BinL

                CLRF    BinH
                CALL    Bin2BCD

                MOVF    bcd2,w
                ANDLW   0x0F
                BZ      SendSMS_Command03a
                        CALL    ConvertDigitToChar
                        BZ      SendSMS_CommandErr
                        RCALL   SendSMS_CommandAdd
                        BZ      SendSMS_CommandErr
SendSMS_Command03a:
                SWAPF   bcd3,w
                ANDLW   0x0F
                BZ      SendSMS_Command03b
                        CALL    ConvertDigitToChar
                        BZ      SendSMS_CommandErr
                        RCALL   SendSMS_CommandAdd
                        BZ      SendSMS_CommandErr
SendSMS_Command03b:
                MOVF    bcd3,w
                ANDLW   0x0F
                        CALL    ConvertDigitToChar
                        BZ      SendSMS_CommandErr
                        RCALL   SendSMS_CommandAdd
                        BZ      SendSMS_CommandErr

                        MOVLW   CR
                        RCALL   SendSMS_CommandAdd
                        BZ      SendSMS_CommandErr
                        BCF     STATUS,Z
                        RETLW   0xFF
SendSMS_CommandErr:
                        BSF     STATUS,Z
                        RETLW   0x00
SendSMS_CommandAdd:
                        CALL    PutByteToTX_Queue
                        RETURN

;--------------------------------------------------------------------
; copy ReportNumber1 (from EEPROM) to SMS_SenderNumber
SetReportNumber1:
; Read Report Number from EEPROM
                        MOVLW   HIGH    _EEi_ReportNumber1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_ReportNumber1
                        MOVWF   EE_AddressL

                        MOVLW   0x00
                        MOVFF   WREG,ReportNumberLength
CalculateReportNumberLength01:
                        CALL    ExtEE_Read
                        BZ      CalculateReportNumberLengthFin
                        CALL    IncEE_Address
                        MOVFF   ReportNumberLength,WREG
                        INCF    WREG,W
                        MOVFF   WREG,ReportNumberLength
                        BRA     CalculateReportNumberLength01
CalculateReportNumberLengthFin:
                        MOVFF   ReportNumberLength,WREG
                        IORLW   0x00
                        RETURN
;--------------------------------------------------------------------
; in: SMS_SenderNumber
; out: W: length in chars
; mod: FSR1
CalculateSenderNumberLength:
                        LFSR    FSR1,SMS_SenderNumber

                        CLRF    temp
CalculateSenderNumberLength01:
                        MOVF    POSTINC1,w
                        BZ      CalculateSenderNumberLengthFin
                        INCF    temp,f
                        BRA     CalculateSenderNumberLength01
CalculateSenderNumberLengthFin:
                        MOVF    temp,w
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if error
; in: SMS_SenderNumber
; sends [SC],DA,TP-PID,TP-DCS,TP-Validity
SendSMS_Header:
; $$$ need corrections
#if 1
; optional field - SERVICE CENTER NUMBER
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BTFSC   STATUS,Z
                        BRA     SendSMS_HeaderErr       ; BZ
                        MOVLW   '7'
                        RCALL   SendSMS_HeaderAdd
                        BTFSC   STATUS,Z
                        BRA     SendSMS_HeaderErr       ; BZ
; SMSC number format
                        MOVLW   '9'
                        RCALL   SendSMS_HeaderAdd
                        BTFSC   STATUS,Z
                        BRA     SendSMS_HeaderErr       ; BZ
                        MOVLW   '1'
                        RCALL   SendSMS_HeaderAdd
                        BTFSC   STATUS,Z
                        BRA     SendSMS_HeaderErr       ; BZ
; Service center number
#if 1
; Read Service center number from EEPROM
                        MOVLW   HIGH    _EEe_ServiceCenterNumber
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ServiceCenterNumber
                        MOVWF   EE_AddressL
SendSMS_Hdr00s:
                        CALL    ExtEE_Read
                        MOVFF   WREG,CharTemp1
                        CALL    IncEE_Address
                        CALL    ExtEE_Read
                        MOVFF   WREG,CharTemp2
                        CALL    IncEE_Address

                        MOVFF   CharTemp1,WREG
                        IORLW   0x00
                        BZ      SendSMS_Hdr01s
                        MOVFF   CharTemp2,WREG
                        IORLW   0x00
                        BNZ     SendSMS_Hdr02s
                        MOVLW   'F'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVFF   CharTemp1,WREG
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        BRA     SendSMS_Hdr01s
SendSMS_Hdr02s:
                        MOVFF   CharTemp2,WREG
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVFF   CharTemp1,WREG
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        BRA     SendSMS_Hdr00s
; finished
SendSMS_Hdr01s:
#else
                        MOVLW   '3'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '7'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '3'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '3'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '9'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '7'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '7'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   'F'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
#endif
#else
; if no SC number used then send "00" (zero-length)
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
#endif

; TP-MTI (TP-Message-Type-Indicator)
; bits 1,0={10} - SMS-COMMAND (in the direction MS to SC)
; TP-RD (TP-Reject-Duplicates)
; bit 2={1} - Parameter indicating whether or not the SC shall accept an SMS-SUBMIT 
; for an SM still held in the SC which has the sam TP-MR and the same TP-DA as a previously submitted SM from the same OA
; TP-VPF (TP-Validity-Period-Format)
; bit 4,3={00} (00)=TP-VP field not present
; bit 5={0} (0)=A status report is not requested
; bit 6={0} (0)=The TP-UD field contains only the short message
; bit 7={0} (0)=TP-Reply-Path parameter is not set in this SMS-SUBMIT/DELIVER
#define                 TP_VALIDITY_USED        0

; 0x05 - ME answers "ERROR" - no idea why :(
; looks like needs to request status report
                        MOVLW   '2'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '5'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
; message reference (auto-select)
; (?) not clear which is auto-select
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr

                        CALL    CalculateSenderNumberLength
                        MOVFF   WREG,ReportNumberLength
; length of destination number
;                       MOVFF   ReportNumberLength,WREG
                        SWAPF   WREG,W
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        BZ      SendSMS_HeaderErr       ; should never happen
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVFF   ReportNumberLength,WREG
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        BZ      SendSMS_HeaderErr       ; should never happen
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
; number format
                        MOVLW   '9'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '1'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
; TP-DA
#if 1
; Destination number
; Use SMS_SenderNumber as Destination Number (DA)
;; Read Report Number from EEPROM
;;                      MOVLW   _EEi_ReportNumber1
;;                      MOVFF   WREG,EE_AddressL
                LFSR    FSR1,SMS_SenderNumber
SendSMS_Hdr00:
;;                      CALL    ExtEE_Read
                MOVF    POSTINC1,W
                        MOVFF   WREG,CharTemp1
;;                      CALL    IncEE_Address
;;                      CALL    ExtEE_Read
                MOVF    POSTINC1,W
                        MOVFF   WREG,CharTemp2
;;                      CALL    IncEE_Address

                        MOVFF   CharTemp1,WREG
                        IORLW   0x00
                        BZ      SendSMS_Hdr01
                        MOVFF   CharTemp2,WREG
                        IORLW   0x00
                        BNZ     SendSMS_Hdr02
                        MOVLW   'F'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVFF   CharTemp1,WREG
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        BRA     SendSMS_Hdr01
SendSMS_Hdr02:
                        MOVFF   CharTemp2,WREG
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVFF   CharTemp1,WREG
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        BRA     SendSMS_Hdr00
; finished
SendSMS_Hdr01:
#else
; set Report number manually
                        MOVLW   '3'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '7'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '3'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '3'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '5'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '5'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '8'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '5'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '6'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '5'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   'F'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '4'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
#endif
; TP-PID (TP-Protocol-Identifier)
; 000xxxxx = SME-to-SME protocol
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
; TP-DCS
; The special case of bits 7..0 being 0000 0000 indicates the Default Alphabet as in Phase 2
; (as described in 0338-700.doc)
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
#if TP_VALIDITY_USED
; TP-Validity Period
                        MOVLW   '0'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
                        MOVLW   'F'
                        RCALL   SendSMS_HeaderAdd
                        BZ      SendSMS_HeaderErr
#endif
SendSMS_HeaderOk:
                        BCF     STATUS,Z
                        RETURN
SendSMS_HeaderErr:
                        BSF     STATUS,Z
                        RETURN
SendSMS_HeaderAdd:
                        GOTO    PutByteToTX_Queue

;--------------------------------------------------------------------
; Sends TP-UDL, USER data (PDU mode), ^Z
; in: SMS_MessageData (zero-terminated string)
; in: SMS_Length
; mod: FSR0, FSR1, HexValue
; out: zero flag is set if error
SendSMS_UserData:
;< send user data
; UDL (in septets)
                MOVF    SMS_Length,w
                RCALL   SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr

                        BCF     Flag,_Exit
                        LFSR    FSR1,SMS_MessageData
SendSMS_UserData00:
                        LFSR    FSR0,PDU_CharDataBlock
                        MOVLW   0x08
                        MOVWF   ByteCounter
SendSMS_UserData01:
                        MOVF    POSTINC1,w
                        MOVWF   POSTINC0
                        BZ      SendSMS_UserData01fin
                        DECF    ByteCounter,f
                        BNZ     SendSMS_UserData01
; filled one block of chars
SendSMS_UserData01c:
                CALL    PDU_EncodeData
; 0
                MOVF    PDU_BinaryDataBlock+0x00,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr
; 1
                MOVF    PDU_BinaryDataBlock+0x01,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr
; 2
                MOVF    PDU_BinaryDataBlock+0x02,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr
; 3
                MOVF    PDU_BinaryDataBlock+0x03,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr
; 4
                MOVF    PDU_BinaryDataBlock+0x04,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr
; 5
                MOVF    PDU_BinaryDataBlock+0x05,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr
; 6
                MOVF    PDU_BinaryDataBlock+0x06,w
                CALL    SendSMS_UserDataByte
                BZ      SendSMS_UserDataErr

; continue to send next data block
                        BTFSS   Flag,_Exit
                        BRA     SendSMS_UserData00

                        MOVLW   0x1A    ; ^Z
                        RCALL   SendSMS_UserDataAdd
                        BZ      SendSMS_UserDataErr
;> user data fin
                        BCF     STATUS,Z
                        RETLW   0xFF
SendSMS_UserDataErr:
                        BSF     STATUS,Z
                        RETLW   0x00
; fill remaining positions with zeroes
SendSMS_UserData01fin:
                        CLRF    POSTINC0
                        DECF    ByteCounter,f
                        BNZ     SendSMS_UserData01fin
; set flag
                        BSF     Flag,_Exit
; encode and send final data block
                        BRA     SendSMS_UserData01c
;--------------------------------------------------------------------
; sends byte as chars (hex)
SendSMS_UserDataByte:
                MOVWF   HexValue
                SWAPF   HexValue,w
                ANDLW   0x0F
                CALL    ConvertHexToChar
                BZ      SendSMS_UserDataByteErr
                CALL    SendSMS_UserDataAdd

                BZ      SendSMS_UserDataByteErr
                MOVF    HexValue,w
                ANDLW   0x0F
                CALL    ConvertHexToChar
                BZ      SendSMS_UserDataByteErr
                CALL    SendSMS_UserDataAdd
                BZ      SendSMS_UserDataByteErr
                        BCF     STATUS,Z
                        RETLW   0xFF
SendSMS_UserDataByteErr:
                        BSF     STATUS,Z
                        RETLW   0x00

SendSMS_UserDataAdd:
                        GOTO    PutByteToTX_Queue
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
DisableInterrupts:
                        BCF     INTCON,PEIE     ; disable peripheral interrupts
                        BCF     INTCON,GIEH
                        BTFSC   INTCON,GIEH
                        BRA     DisableInterrupts
                        RETURN
;--------------------------------------------------------------------
EnableInterrupts:
                        BSF     INTCON,PEIE     ; enable peripheral interrupts
                        BSF     INTCON,GIEH
                        RETURN
;--------------------------------------------------------------------
ExpectOK_Init:
                        CLRF    ExpectOK_Pointer
                        RETURN
;--------------------------------------------------------------------
; out: zero flag is set if '<CR><LF>OK<CR><LF>' detected
ExpectOK:
; keep WREG
                        MOVFF   WREG,KeepW_01
                RCALL   ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_RetZ   ; success, already finished
; compare chars
                        SUBWF   KeepW_01,w
                        BZ      ExpectOK_CheckLastZ
; miscompare, try to verify as the first char
                        CLRF    ExpectOK_Pointer
                RCALL   ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_RetZ   ; success, this was the last one == the first (empty table)
; compare first chars
                        SUBWF   KeepW_01,w
                        BZ      ExpectOK_CheckLastZ
                        BRA     ExpectOK_RetNone
ExpectOK_CheckLastZ:
; check if this is the last character
                        INCF    ExpectOK_Pointer,f
                RCALL   ExpectOK_Sub
                        MOVF    WREG,w  ; update zero flag
                        BZ      ExpectOK_RetZ   ; success, this was the last one
; continue with next
;                       BRA     ExpectOK_RetNone
ExpectOK_RetNone:
                        BCF     STATUS,Z
                        BRA     ExpectOK_Ret
ExpectOK_RetZ:
                        BSF     STATUS,Z
ExpectOK_Ret:
                        MOVFF   KeepW_01,WREG
                        RETURN
;--------------------------------------------------------------------
ExpectOK_Sub:
                        MOVF    ExpectOK_Pointer,w
                        MOVWF   OffsetL
                        ADDWF   OffsetL,f
; check pointer range
                        SUBLW   (ExpectOK_Branch_TableEnd-ExpectOK_Branch_Table)/_NEXT_CMD_REL
                        BNC     ExpectOK_Error
                        MOVLW   LOW     ExpectOK_Branch_Table   ;
                        ADDWF   OffsetL,f               ;
                        MOVLW   HIGH    ExpectOK_Branch_Table
                        BTFSC   STATUS,C
                        ADDLW   1
                        MOVWF   PCLATH
                        MOVF    OffsetL,w
                        MOVWF   PCL                     ; load computed offset in PCL
ExpectOK_Branch_Table:
                        RETLW   CR
                        RETLW   LF
                        RETLW   'O'
                        RETLW   'K'
                        RETLW   CR
                        RETLW   LF
                        RETLW   0x00
ExpectOK_Branch_TableEnd:
ExpectOK_Error:
                        MOVLW   _ExpectOK_Error
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
                        RCALL   DisableInterrupts
; disable all tasks
                        CALL    PWM_LevelInit   ; turn off battery charger
                        CALL    UserLEDon
                        CALL    BatteryLEDoff
                        CALL    ME_LEDoff
; check if configuration password is set
                        CALL    CheckForEmptyPassword
; uncomment when need to reset password
        BSF     STATUS,Z
                        BZ      TerminalMenuPasswordOK  ; pasword is not set
TerminalMenuPasswordPrompt:
; Display password prompt
                        MOVLW   HIGH    PasswordPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PasswordPromptMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
                        CALL    VerifyPassword
                        BZ      TerminalMenuPasswordOK
                        SUBLW   0xFE                            ; timeout
                        BNZ     TerminalMenuPasswordPrompt
                        GOTO    TerminalMenuExit                        ; exit
TerminalMenuPasswordOK:
; Display welcome message
                        MOVLW   HIGH    TerminalStartMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalStartMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
TerminalActivityDetected00:
; Display prompt
                        CALL    T_DisplayCRLF
                        MOVLW   '>'
                        CALL    T_SendChar
                        MOVLW   ' '
                        CALL    T_SendChar
; enter user text to buffer
                        LFSR    FSR2,TerminalTextBuffer
TerminalActivityDetected01:
;                       CALL    T_GetChar
                        CALL    GetByteFromTerm
                        BTFSC   STATUS,Z
                        GOTO    TerminalActivityDetectedFinT
                        MOVWF   TempChar
                        SUBLW   ESC
                        BTFSC   STATUS,Z
                        GOTO    TerminalActivityDetectedFinESC
                        MOVF    TempChar,w
                        SUBLW   CR
                        BZ      TerminalActivityDetectedFinCR
                        MOVF    TempChar,w
                        SUBLW   BS
                        BZ      TerminalActivityDetectedBS
                        MOVF    TempChar,w
                        RCALL   VerifyChar
                        BNZ     TerminalActivityDetected01

                        CALL    T_SendChar
; place current char to buffer
                        MOVF    TempChar,w
                        MOVWF   POSTINC2
; verify range
                MOVLW   HIGH    (TerminalTextBuffer+_TerminalTextBufferLength)
                SUBWF   FSR2H,w
                BNZ     TerminalActivityDetected02
                MOVLW   LOW     (TerminalTextBuffer+_TerminalTextBufferLength)
                SUBWF   FSR2L,w
TerminalActivityDetected02:
                BNC     TerminalActivityDetected02a
; buffer overflow (>=max)
                MOVF    POSTDEC2,w
                CLRF    POSTINC2
                MOVF    POSTDEC2,w

                MOVLW   0x08
                CALL    T_SendChar
                MOVLW   ' '
                CALL    T_SendChar
                MOVLW   0x08
                CALL    T_SendChar
TerminalActivityDetected02a:
                
                        BRA     TerminalActivityDetected01
TerminalActivityDetectedBS:
; verify range
                MOVLW   HIGH    (TerminalTextBuffer+0x00)
                SUBWF   FSR2H,w
                BNZ     TerminalActivityDetectedBS1
                MOVLW   LOW     (TerminalTextBuffer+0x00)
                SUBWF   FSR2L,w
                BZ      TerminalActivityDetectedBS2             ; first position - do nothing
TerminalActivityDetectedBS1:
                MOVF    POSTDEC2,w

                MOVLW   0x08
                CALL    T_SendChar
                MOVLW   ' '
                CALL    T_SendChar
                MOVLW   0x08
                CALL    T_SendChar
TerminalActivityDetectedBS2:
                        BRA     TerminalActivityDetected01
                        
TerminalActivityDetectedFinCR:
                        CLRF    POSTINC2
; display string number
;$$$$$$
                CALL    T_DisplayCRLF

                        LFSR    FSR2,TerminalTextBuffer
                        CALL    GetCommandNumber
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BNZ     TAD_001
; unrecognized command
                        MOVLW   HIGH    UnrecognizedCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     UnrecognizedCommandMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
                        BRA     TerminalActivityDetectedFin
; valid command detected
TAD_001:
                        MOVLW   _HelpNum
                        SUBWF   temp,w
                        BNZ     TAD_002
; show help
                        BRA     TAD_003a
TAD_002:
                        MOVLW   _QuestionNum
                        SUBWF   temp,w
                        BNZ     TAD_003
; show help
TAD_003a:
                        MOVLW   HIGH    HelpCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     HelpCommandMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
                        BRA     TerminalActivityDetectedFin
TAD_003:
                        MOVLW   _VerNum
                        SUBWF   temp,w
                        BNZ     TAD_004
; show version
                        CALL    T_ShowVersion
                        BRA     TerminalActivityDetectedFin
TAD_004:
                        MOVLW   _DumpNum
                        SUBWF   temp,w
                        BNZ     TAD_004a
; Memory (RAM) dump
                        CALL    DisableInterrupts
                        CALL    RAM_Dump
                        BRA     TerminalActivityDetectedFin
TAD_004a:
                        MOVLW   _SetNum
                        SUBWF   temp,w
                        BNZ     TAD_005
; 'set' command
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter (' ')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   ' '
                BNZ     TAD004a
                        CALL    GetParameterProperties
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BZ      TAD004b
; parameter name successfully recognized
; 'set' command
#if 1
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter ('=')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   '='
                BNZ     TAD004c
; parse parameter value and write to EEPROM if success
;       MOVF    temp,w
;       CALL    T_DisplayHexValue
                CALL    ParseTermParam
                BZ      TAD004d
#endif
        MOVFF   EE_AddressH,WREG
        CALL    T_DisplayHexValue
        MOVFF   EE_AddressL,WREG
        CALL    T_DisplayHexValue
        MOVFF   ParameterType,WREG
        CALL    T_DisplayHexValue
                        CALL    PrintOkMessage
                        BRA     TerminalActivityDetectedFin
TAD004d:        ; error parsing command parameter name
TAD004c:        ; '=' symbol expected
TAD004a:        ; space symbol expected
TAD004b:        ; unrecognized parameter
                        CALL    PrintErrorMessage
                        GOTO    TerminalActivityDetectedFin
TAD_005:
                        MOVLW   _ShowNum
                        SUBWF   temp,w
                        BNZ     TAD_006
; 'show' command
;       update pointer to beginning address of the parameter
                MOVFF   StringAddressH,FSR2H
                MOVFF   StringAddressL,FSR2L
; check if we have valid delimeter (' ')
                MOVF    POSTDEC2,w
                MOVF    POSTINC2,w
                SUBLW   ' '
                BNZ     TAD005a
                        CALL    GetParameterProperties
                        MOVWF   temp
                        MOVLW   0xFF
                        SUBWF   temp,w
                        BZ      TAD005b
; parameter name successfully recognized
                        MOVF    temp,w
                        CALL    PrintParameterProperties

                        BRA     TerminalActivityDetectedFin
TAD005a:        ; ' ' expected
TAD005b:        ; error parsing command parameter name
                        CALL    PrintErrorMessage
                        BRA     TerminalActivityDetectedFin
TAD_006:
                        MOVLW   _ClearEEPROM
                        SUBWF   temp,w
                        BNZ     TAD_007
;
                        RCALL   EraseExtEEPROM
                        BRA     TerminalActivityDetectedFin
TAD_007:
                        MOVLW   _NotifyNum
                        SUBWF   temp,w
                        BNZ     TAD_008
; 'Notify' command
                        CALL    ProcessNotifyConfig
                        GOTO    TerminalActivityDetectedFin
TAD_008:
;       MOVLW   'U'
TerminalActivityDetectedFin:
;                       CALL    T_DisplayHexValue
                        BRA     TerminalActivityDetected00
TerminalActivityDetectedFinT:
; Display timeout message
                        MOVLW   HIGH    TerminalTimeoutMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalTimeoutMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
TerminalActivityDetectedFinESC:
TerminalMenuExit:
                        GOTO    WarmStart
; Reboot
;                       RESET
;--------------------------------------------------------------------
; in: iEEPROM (from _EEi_NotifyTimeTable, length is _NumberOfTimeTableEntries, element size =3)
; out: NotifyTimeTable - table
ReadNotifyTableFromIntEEPROM:
                        LFSR    FSR1,NotifyTimeTable
                        MOVLW   _EEi_NotifyTimeTable
                        MOVWF   iEE_Address
                        CLRF    ByteCounter
ReadNotifyTableFromIntEEPROM_01:
                        CALL    IntEE_Read
                        MOVWF   POSTINC1
                        CALL    IncEE_Address
                        CALL    IntEE_Read
                        MOVWF   POSTINC1
                        CALL    IncEE_Address
                        CALL    IntEE_Read
                        MOVWF   POSTINC1
                        CALL    IncEE_Address

                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries
                        SUBWF   ByteCounter,w
                        BNZ     ReadNotifyTableFromIntEEPROM_01
                        RETURN
;--------------------------------------------------------------------
; in: NotifyTimeTable - table
; out: iEEPROM (from _EEi_NotifyTimeTable, length is _NumberOfTimeTableEntries, element size =3)
WriteNotifyTableToIntEEPROM:
                        LFSR    FSR1,NotifyTimeTable
                        MOVLW   _EEi_NotifyTimeTable
                        MOVWF   iEE_Address
                        CLRF    ByteCounter
WriteNotifyTableToIntEEPROM_01:
                        MOVF    POSTINC1,w
                        CALL    IntEE_Write
                        CALL    IncEE_Address
                        MOVF    POSTINC1,w
                        CALL    IntEE_Write
                        CALL    IncEE_Address
                        MOVF    POSTINC1,w
                        CALL    IntEE_Write
                        CALL    IncEE_Address

                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries
                        SUBWF   ByteCounter,w
                        BNZ     WriteNotifyTableToIntEEPROM_01
                        RETURN
;--------------------------------------------------------------------
; 'Notify' command menu
; ESC-exit
; out: zero flag is set if OK
; TimeTableEntries format: hh0,mm0,hh1,mm1... (BCD)
ProcessNotifyConfig:
; copy data from EEPROM to RAM
;       NotifyTimeTable
                        CALL    ReadNotifyTableFromIntEEPROM
#if 0
; for testing only
; clear memory
        RCALL   ClearNotifyTable
#endif
ProcessNotifyConfigLoop:
                CALL    T_DisplayCRLF
; display welcome text
                        MOVLW   HIGH    NotifyCommandMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     NotifyCommandMessage
                        MOVWF   TBLPTRL
                        CALL    T_DisplayMessage
ProcessNotifyConfig02:

; calculate free space in the table
                CALL    CalculateNotifyTimeTableFree

                        CALL    T_GetChar
;                       CALL    T_SendChar
                        MOVWF   temp
                        SUBLW   'L'
                        BNZ     ProcessNotifyConfig03
; 'list'
ProcessNotifyConfig03k:
                        RCALL   NotifyTableListEntries
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig03:
                        MOVF    temp,w
                        SUBLW   'l'
                        BZ      ProcessNotifyConfig03k
; try next
                        MOVF    temp,w
                        SUBLW   'A'
                        BNZ     ProcessNotifyConfig04
; 'add' command
ProcessNotifyConfig04k:
                        RCALL   Read_hh_mm_Values
                        BTFSC   STATUS,Z
                        RCALL   Add_hh_mm_toNotifyTable
                RCALL   SortNotifyTable
                        RCALL   NotifyTableListEntries
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig04:
                        MOVF    temp,w
                        SUBLW   'a'
                        BZ      ProcessNotifyConfig04k
; try next
                        MOVF    temp,w
                        SUBLW   'D'
                        BNZ     ProcessNotifyConfig05
; 'delete' command
ProcessNotifyConfig05k:
                        RCALL   Read_hh_mm_Values
                        BTFSC   STATUS,Z
                        RCALL   RemoveFromNotifyTable
                RCALL   SortNotifyTable
                        RCALL   NotifyTableListEntries
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig05:
                        MOVF    temp,w
                        SUBLW   'd'
                        BZ      ProcessNotifyConfig05k

                        MOVF    temp,w
                        SUBLW   'C'
                        BNZ     ProcessNotifyConfig06
; 'clear all' command
ProcessNotifyConfig06k:
                        RCALL   ClearNotifyTable
                        RCALL   NotifyTableListEntries
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig06:
                        MOVF    temp,w
                        SUBLW   'c'
                        BZ      ProcessNotifyConfig06k

                        MOVF    temp,w
                        SUBLW   ESC
                        BNZ     ProcessNotifyConfig07
; write result and exit
                CALL    WriteNotifyTableToIntEEPROM
                BSF     Flag1,_DoNotNotifyOnStartup
                        BRA     ProcessNotifyConfigRet
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig07:
                        MOVF    temp,w
                        SUBLW   's'
                        BNZ     ProcessNotifyConfig08
; sort
                        RCALL   SortNotifyTable
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig08:
#if 1
                        MOVF    temp,w
                        SUBLW   't'
                        BNZ     ProcessNotifyConfig09
; test
                        RCALL   Read_hh_mm_Values
        MOVFF   hh_Value,ME_TimeHours
        MOVFF   mm_Value,ME_TimeMinutes
;                       BTFSC   STATUS,Z
                        RCALL   CheckNotifyTime
                        MOVLW   '+'
                        BTFSS   STATUS,Z
                        MOVLW   '-'
                        CALL    T_SendChar
                RCALL   SortNotifyTable
                        RCALL   NotifyTableListEntries
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfig09:
#endif
                        BRA     ProcessNotifyConfigLoop
ProcessNotifyConfigRet:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; prints all table elements
NotifyTableListEntries:
                CLRF    ByteCounter
ProcessNotifyConfigL:
                CALL    T_DisplayCRLF
                MOVF    ByteCounter,w
                CALL    DisplayDataBCDx2
;               CALL    T_DisplayHexValue
                MOVLW   ' '
                CALL    T_SendChar
; read current 'hh' value (nn*3)
                MOVF    ByteCounter,w
                CALL    Get_hh_Value
                CALL    DisplayDataBCDx2
;               CALL    T_DisplayHexValue
                MOVLW   ':'
                CALL    T_SendChar
                MOVF    ByteCounter,w
                CALL    Get_mm_Value
                CALL    DisplayDataBCDx2
;               CALL    T_DisplayHexValue
#if 0
        MOVLW   '_'
        CALL    T_SendChar
; dd_Value
        MOVF    PREINC1,w
        CALL    DisplayDataBCDx2
#endif
                INCF    ByteCounter,f
                MOVLW   _NumberOfTimeTableEntries
                SUBWF   ByteCounter,w
                BNZ     ProcessNotifyConfigL
                CALL    T_DisplayCRLF
; display number of free table locations
                MOVLW   'f'
                CALL    T_SendChar
                MOVLW   'r'
                CALL    T_SendChar
                MOVLW   'e'
                CALL    T_SendChar
                MOVLW   'e'
                CALL    T_SendChar
                MOVLW   ':'
                CALL    T_SendChar

                CALL    CalculateNotifyTimeTableFree
                MOVF    NotifyTimeTableFree,w
;               CALL    T_DisplayHexValue
                CALL    DisplayDataBCDx2
                CALL    T_DisplayCRLF
                        RETURN
;--------------------------------------------------------------------
; in: W
DisplayDataBCDx2:
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
                        CLRF    BinH
                        MOVWF   BinL
                        CALL    Bin2BCD
                        SWAPF   bcd3,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        CALL    T_SendChar
                        MOVF    bcd3,w
                        ANDLW   0x0F
                        CALL    ConvertHexToChar
                        CALL    T_SendChar
                        RETURN
;--------------------------------------------------------------------
; out: W, NotifyTimeTableFree
; mod: hh_Value1, mm_Value1
CalculateNotifyTimeTableFree:
; init variables
                        CLRF    NotifyTimeTableFree
                        CLRF    ByteCounter
CalculateNotifyTimeTableFree01:
; read current 'hh' value (nn*3)
                        MOVF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVWF   hh_Value1
                        MOVF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVWF   mm_Value1
; check if hhmm=0x0000 then consider it as a special free entry
                        MOVF    hh_Value1,w
                        IORWF   mm_Value1,w
                        BTFSC   STATUS,Z
                        INCF    NotifyTimeTableFree,f

                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries
                        SUBWF   ByteCounter,w
                        BNZ     CalculateNotifyTimeTableFree01
                        MOVF    NotifyTimeTableFree,w
                        RETURN
;--------------------------------------------------------------------
; in: hh_Value, mm_Value
; out: zero flag is set if OK
Add_hh_mm_toNotifyTable:
                        RCALL   CalculateNotifyTimeTableFree
                        MOVF    WREG,f
                        BZ      Add_hh_mm_toNotifyTableRetErr   ; no free space
; look for the first empty element and replace it
; init variables
                        CLRF    ByteCounter
Add_hh_mm_toNotifyTable01:
; read current 'hh' value (nn*3)
                        MOVF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVWF   hh_Value1
                        MOVF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVWF   mm_Value1
; check if hhmm=0x0000 then consider it as a special free entry
                        MOVF    hh_Value1,w
                        IORWF   mm_Value1,w
                        BZ      Add_hh_mm_toNotifyTable02

                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries
                        SUBWF   ByteCounter,w
                        BNZ     Add_hh_mm_toNotifyTable01
; empty element not found
                        BRA     Add_hh_mm_toNotifyTableRetErr
; empty element found
Add_hh_mm_toNotifyTable02:
                        MOVF    ByteCounter,w   ; entry number
                        CALL    Get_hh_Value
                        MOVF    hh_Value,w
                        MOVWF   POSTINC1
                        MOVF    mm_Value,w
                        MOVWF   POSTINC1
                        MOVLW   0x00            ; dd value
                        MOVWF   POSTINC1
; return OK
                        BSF     STATUS,Z
                        RETLW   0x00
Add_hh_mm_toNotifyTableRetErr:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
; in: hh_Value, mm_Value
; look for an element with the same hh:mm and clear it from table
; mod: FSR1, hh_Value, mm_value
RemoveFromNotifyTable:
; init variables
                        CLRF    ByteCounter
RemoveFromNotifyTable01:
; read current 'hh' value (nn*3)
                        MOVF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVWF   hh_Value1
                        MOVF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVWF   mm_Value1
; compare with current element
                        MOVF    hh_Value1,w
                        SUBWF   hh_Value,w
                        BNZ     RemoveFromNotifyTable01a
                        MOVF    mm_Value1,w
                        SUBWF   mm_Value,w
                        BZ      RemoveFromNotifyTable02

RemoveFromNotifyTable01a:
                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries
                        SUBWF   ByteCounter,w
                        BNZ     RemoveFromNotifyTable01
; required element not found
                        BRA     RemoveFromNotifyTableRetErr
; clear corresponding entry
RemoveFromNotifyTable02:
                        MOVF    ByteCounter,w   ; entry number
                        CALL    Get_hh_Value
                        CLRF    POSTINC1        ; hh
                        CLRF    POSTINC1        ; mm
                        CLRF    POSTINC1        ; dd
; return OK
                        BSF     STATUS,Z
                        RETLW   0x00
RemoveFromNotifyTableRetErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; Reads hh_Value, mm_Value from terminal
; out: zero flag is set if OK
Read_hh_mm_Values:
; display prompt
        MOVLW   'h'
        CALL    T_SendChar
        MOVLW   'h'
        CALL    T_SendChar
        MOVLW   'm'
        CALL    T_SendChar
        MOVLW   'm'
        CALL    T_SendChar
        MOVLW   '='
        CALL    T_SendChar
; initialize results
                        CLRF    hh_Value
                        CLRF    mm_Value
; read first digit of hh
                        CALL    T_GetChar
                        MOVWF   NotifyTempChar
                        MOVFF   hh_Value,Digit8
;                       MOVF    NotifyTempChar,w
                        CALL    ParseParamDecimal8
                        BZ      Read_hh_mm_ValuesErr
                        MOVFF   Digit8,hh_Value
                MOVF    NotifyTempChar,w
                CALL    T_SendChar
; read second digit of hh
                        CALL    T_GetChar
                        MOVWF   NotifyTempChar
                        MOVFF   hh_Value,Digit8
;                       MOVF    NotifyTempChar,w
                        CALL    ParseParamDecimal8
                        BZ      Read_hh_mm_ValuesErr
                        MOVFF   Digit8,hh_Value
                MOVF    NotifyTempChar,w
                CALL    T_SendChar
; read first digit of mm
                        CALL    T_GetChar
                        MOVWF   NotifyTempChar
                        MOVFF   mm_Value,Digit8
;                       MOVF    NotifyTempChar,w
                        CALL    ParseParamDecimal8
                        BZ      Read_hh_mm_ValuesErr
                        MOVFF   Digit8,mm_Value
                MOVF    NotifyTempChar,w
                CALL    T_SendChar
; read second digit of mm
                        CALL    T_GetChar
                        MOVWF   NotifyTempChar
                        MOVFF   mm_Value,Digit8
;                       MOVF    NotifyTempChar,w
                        CALL    ParseParamDecimal8
                        BZ      Read_hh_mm_ValuesErr
                        MOVFF   Digit8,mm_Value
                MOVF    NotifyTempChar,w
                CALL    T_SendChar
; verify result range
; hh:00..D'23'
                        MOVLW   D'23'+1
                        SUBWF   hh_Value,w
                        BC      Read_hh_mm_ValuesErr
                        MOVLW   D'59'+1
                        SUBWF   mm_Value,w
                        BC      Read_hh_mm_ValuesErr
; result is OK
; Display results
        CALL    T_DisplayCRLF
        MOVF    hh_Value,w
        CALL    T_DisplayHexValue
        MOVF    mm_Value,w
        CALL    T_DisplayHexValue
        CALL    T_DisplayCRLF

                        BSF     STATUS,Z
                        RETLW   0x00
Read_hh_mm_ValuesErr:
        CALL    T_DisplayCRLF
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
; in: w=entry number
; out: mm value from NotifyTimeTable
; mod: FSR1
Get_mm_Value:
                        CALL    Get_hh_Value
                        MOVF    PREINC1,w
                        RETURN
;--------------------------------------------------------------------
; in: w=entry number
; out: hh value from NotifyTimeTable
; mod: FSR1
Get_hh_Value:
; *3
                        MOVWF   temp
                        ADDWF   WREG,w
                        ADDWF   temp,w

                        LFSR    FSR1,NotifyTimeTable
                        ADDWF   FSR1L,f
                        MOVLW   0x00
                        ADDWFC  FSR1H,f
                        MOVF    INDF1,w
                        RETURN
;--------------------------------------------------------------------
; clears notify table in RAM
ClearNotifyTable:
                        LFSR    FSR1,NotifyTimeTable
                        MOVLW   _NumberOfTimeTableEntries
                        MOVWF   ByteCounter
ClearNotifyTable01:
                        CLRF    POSTINC1        ; hh
                        CLRF    POSTINC1        ; mm
                        CLRF    POSTINC1        ; dd (flag)
                        DECFSZ  ByteCounter,f
                        BRA     ClearNotifyTable01
                        RETURN
;--------------------------------------------------------------------
; 
SortNotifyTable:
; clear swap flag
                        BCF     Flag1,_Success1
                        CLRF    ByteCounter
SortNotifyTable01:
; read current 'hh' value (nn*3)
                        MOVF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVWF   hh_Value
                        MOVF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVWF   mm_Value
; get (n+1) elements
                        INCF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVWF   hh_Value1
                        INCF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVWF   mm_Value1
; compare 
                        MOVF    hh_Value,w
                        SUBWF   hh_Value1,w
                        BNZ     SortNotifyTable02
                        MOVF    mm_Value,w
                        SUBWF   mm_Value1,w
SortNotifyTable02:
                        BC      SortNotifyTable03
; n>(n+1) element
; swap elements
                        MOVF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVFF   FSR1H,FSR0H
                        MOVFF   FSR1L,FSR0L
                        MOVF    POSTINC1,w
                        MOVF    POSTINC1,w
                        MOVF    POSTINC1,w      ; dd
                        MOVWF   dd_Value
                        MOVFF   POSTINC1,POSTINC0
                        MOVFF   POSTINC1,POSTINC0
                        MOVFF   INDF1,INDF0
                        MOVFF   dd_Value,POSTDEC1
                        MOVFF   mm_Value,POSTDEC1
                        MOVFF   hh_Value,POSTDEC1
; set swap flag
                        BSF     Flag1,_Success1
SortNotifyTable03:

                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries-1
                        SUBWF   ByteCounter,w
                        BNZ     SortNotifyTable01
; check flag
                        BTFSC   Flag1,_Success1
                        BRA     SortNotifyTable         ; sort again
                        RETURN
;--------------------------------------------------------------------
; Checks if we need to send auto-notification
; (time from ME is more than at least one table entry,
; current day is placed to corresponding table entries
; to prevent wrong results)
; in: ME_TimeDD, ME_TimeHours, ME_TimeMinutes
; in: NotifyTimeTable - table
; out: zero flag is set if result is positive
CheckNotifyTime:
; clear result flag
                        BCF     Flag1,_Success1
                        CLRF    ByteCounter
CheckNotifyTime01:
; read current 'hh' value (nn*3)
                        MOVF    ByteCounter,w
                        CALL    Get_hh_Value
                        MOVWF   hh_Value
                        MOVF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVWF   mm_Value
; get dd (day) value
                        MOVF    PREINC1,w       ; dd
                        MOVWF   dd_Value
; skip is current time is empty (00:00)
                        MOVF    hh_Value,w
                        IORWF   mm_Value,w
                        BZ      CheckNotifyTime03
; skip if day is current
                        MOVF    ME_TimeDD,w
                        SUBWF   dd_Value,w
                        BZ      CheckNotifyTime03
; compare 
                        MOVF    hh_Value,w
                        SUBWF   ME_TimeHours,w
                        BNZ     CheckNotifyTime02
                        MOVF    mm_Value,w
                        SUBWF   ME_TimeMinutes,w
CheckNotifyTime02:
                        BNC     CheckNotifyTime03
; ME_Time>=time entry from table
; mark current table entry with current day
                        MOVF    ByteCounter,w
                        CALL    Get_mm_Value
                        MOVF    ME_TimeDD,w
                        MOVWF   PREINC1         ; dd_value
; set result flag
                        BSF     Flag1,_Success1
CheckNotifyTime03:

                        INCF    ByteCounter,f
                        MOVLW   _NumberOfTimeTableEntries
                        SUBWF   ByteCounter,w
                        BNZ     CheckNotifyTime01
; check flag
                        BTFSS   Flag1,_Success1
                        BRA     CheckNotifyTimeNone
                        BRA     CheckNotifyTimeOk
CheckNotifyTimeOk:
                        BSF     STATUS,Z
                        RETLW   0x00
CheckNotifyTimeNone:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
                        MOVWF   temp
                        MOVLW   ' '
                        SUBWF   temp,w
                        BNC     VerifyCharErr
                        MOVLW   0x7F
                        SUBWF   temp,w
                        BC      VerifyCharErr
VerifyCharOk:
                        MOVF    temp,w
                        BSF     STATUS,Z
                        RETURN
VerifyCharErr:
                        MOVF    temp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
T_ShowVersion:
                        MOVLW   HIGH    VersionMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     VersionMessage
                        MOVWF   TBLPTRL
                        GOTO    T_DisplayMessage

;--------------------------------------------------------------------
ExtEE_WriteInc:
                        RCALL   ExtEE_Write
                        GOTO    IncEE_Address

;--------------------------------------------------------------------
#INCLUDE        "ee_param.asm"

;--------------------------------------------------------------------
#INCLUDE        "ee24cxx.asm"
;--------------------------------------------------------------------
EraseExtEEPROM:
#if EEPROM_24LC16
;                       MOVLB   (EE_AddressL>>8)
                        CLRF    EE_AddressH
                        CLRF    EE_AddressL
;                       MOVLB   0x00
EraseExtEEPROM_01:
                        CLRWDT
                        MOVLW   0xFF
                        CALL    ExtEE_Write
                        BNZ     EraseExtEEPROM_Err
                        CALL    IncEE_Address

                        MOVLW   LOW     (_EE_MaxAddress+1)
;               MOVLB   (EE_AddressL>>8)
                        SUBWF   EE_AddressL,w
;               MOVLB   0x00
                        BNZ     EraseExtEEPROM_02
                        MOVLW   HIGH    (_EE_MaxAddress+1)
;               MOVLB   (EE_AddressL>>8)
                        SUBWF   EE_AddressH,w
;               MOVLB   0x00
                        BZ      EraseExtEEPROM_03
                MOVLW   '.'
                RCALL   T_SendChar
                        BRA     EraseExtEEPROM_01
EraseExtEEPROM_02:
                        BRA     EraseExtEEPROM_01
#else
        ERROR   "Not supported EEPROM"
#endif
EraseExtEEPROM_03:
                        BRA     EraseExtEEPROM_Fin
EraseExtEEPROM_Err:
                        MOVLW   _ExtEEPROM_EraseError
                        CALL    CriticalErrorNQT
;                       BRA     EraseExtEEPROM_Fin
EraseExtEEPROM_Fin:
                        RETURN
;--------------------------------------------------------------------
; Print 'OK' message on terminal
PrintOkMessage:
                        MOVLW   HIGH    TerminalOkMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalOkMessage
                        MOVWF   TBLPTRL
                        BRA     T_DisplayMessage

;--------------------------------------------------------------------
; Print 'Error' message on terminal
PrintErrorMessage:
                        MOVLW   HIGH    TerminalErrorMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalErrorMessage
                        MOVWF   TBLPTRL
                        BRA     T_DisplayMessage

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
T_DisplayMessage:
                        MOVLW   0xFF
                        MOVWF   ByteCounter
T_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      T_DisplayMessageRet
                        CLRWDT
                        RCALL   T_SendChar
                        DECF    ByteCounter,f
                        BZ      T_DisplayMessageRetErr
                        BRA     T_DisplayMessage01
T_DisplayMessageRet:
                        RETURN
T_DisplayMessageRetErr:
                        MOVLW   _NoEndOfDataDetected
                        CALL    CriticalErrorNQT
                        BRA     T_DisplayMessageRet
;--------------------------------------------------------------------
T_DisplayCRLF:
                        MOVLW   CR
                        RCALL   T_SendChar
                        MOVLW   LF
                        BRA     T_SendChar
;--------------------------------------------------------------------
#include                "rs232sw.asm"

;--------------------------------------------------------------------
WarmPowerupMessage:
                        DB      CR,LF
                        DB      'P','o'
                        DB      'w','e'
                        DB      'r',' '
                        DB      'o','n'
                        DB      ' ','('
                        DB      'w','a'
                        DB      'r','m'
                        DB      ' ','r'
                        DB      'e','s'
                        DB      'e','t'
                        DB      ')',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
ColdPowerupMessage:
                        DB      CR,LF
                        DB      'P','o'
                        DB      'w','e'
                        DB      'r',' '
                        DB      'o','n'
                        DB      ' ','('
                        DB      'c','o'
                        DB      'l','d'
                        DB      ' ','r'
                        DB      'e','s'
                        DB      'e','t'
                        DB      ')',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
TerminalStartMessage:
                        DB      CR,LF
                        DB      '>',' '
                        DB      'S','M'
                        DB      'G','U'
                        DB      'A','R'
                        DB      'D',' '
                        DB      'C','o'
                        DB      'n','f'
                        DB      'i','g'
                        DB      'u','r'
                        DB      'a','t'
                        DB      'i','o'
                        DB      'n',' '
                        DB      'm','e'
                        DB      'n','u'
                        DB      ' ','<'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
TerminalTimeoutMessage:
                        DB      CR,LF
                        DB      ' ','I'
                        DB      'n','a'
                        DB      'c','t'
                        DB      'i','v'
                        DB      'i','t'
                        DB      'y',' '
                        DB      't','i'
                        DB      'm','e'
                        DB      'o','u'
                        DB      't',' '
                        DB      '-',' '
                        DB      'r','e'
                        DB      'b','o'
                        DB      'o','t'
                        DB      ' ',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
TerminalOkMessage:
                        DB      CR,LF
                        DB      'O','k'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
TerminalErrorMessage:
                        DB      CR,LF
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
ErrorMessage:
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',':'
                        DB      0x00,0x00

;--------------------------------------------------------------------
; in: FSR2: string address (delimeter is ' ' or CR, or 0x00)
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; mod: StringNumber
GetCommandNumber:
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L

                        CLRF    StringNumber
GetCommandNumberNext00:
                        MOVLW   HIGH    DeviceCommandsTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DeviceCommandsTable
                        MOVWF   TBLPTRL
; *2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; verify if end of table
                        MOVF    StringAddressL,w
                        IORWF   StringAddressH,w
                        BZ      GetCommandNumberRetNone
; test - get table data
GetCommandNumberNext00a:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        CALL    ToUpper
                        MOVWF   TempChar        ; char from table
                        MOVF    POSTINC2,w
                        CALL    ToUpper
;@@@
                        MOVWF   temp
                        MOVF    temp,w
                        BZ      GetCommandNumberRetOkP  ; end of typed string
                        MOVLW   ' '
                        SUBWF   temp,w
                        BZ      GetCommandNumberRetOkP  ; end of typed string
                        MOVLW   CR
                        SUBWF   temp,w
                        BZ      GetCommandNumberRetOkP  ; end of typed string
                        MOVF    temp,w
                        BRA     GetCommandNumberNext00b
GetCommandNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
                        MOVF    TempChar,f
                        BZ      GetCommandNumberRetOk
                        GOTO    GetCommandNumberRetNone
GetCommandNumberNext00b:
;@@@
                        CPFSEQ  TempChar
                        BRA     GetCommandNumberNext01
; current char verified ok
; continue to verify next char
                        BRA     GetCommandNumberNext00a
; current string not verified, try next
GetCommandNumberNext01:
                        INCF    StringNumber,f
                        BZ      GetCommandNumberRetNone ; overflow
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L
                        BRA     GetCommandNumberNext00  ; next string
GetCommandNumberRetNone:
; set current pointer position
                        MOVLW   0xFF
                        MOVWF   StringNumber
                        BRA     GetCommandNumberRetOk
GetCommandNumberRetOk:
; set current pointer position
                        MOVFF   FSR2H,StringAddressH
                        MOVFF   FSR2L,StringAddressL
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        MOVF    StringNumber,w
                        RETURN
;--------------------------------------------------------------------
; Device terminal commands
#define SIZEOF_WORD     2
DeviceCommandsTable:
_ShowNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Show
_SetNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Set
_DumpNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Dump
_VerNum                 EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Ver
_HelpNum                EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Help
_ClearEEPROM            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _ClearEEPROMtxt
_QuestionNum            EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Question
_NotifyNum              EQU     ($-DeviceCommandsTable)/SIZEOF_WORD
                        DW      _Notify
; End of table
                        DW      0x0000

;--------------------------------------------------------------------
_Show:
                        DB      's','h'
                        DB      'o','w'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Set:
                        DB      's','e'
                        DB      't',0x00
;--------------------------------------------------------------------
_Dump:
                        DB      'D','u'
                        DB      'm','p'
                        DB      0x00,0x00
;--------------------------------------------------------------------
_Ver:
                        DB      'v','e'
                        DB      'r',0x00

;--------------------------------------------------------------------
_Help:
                        DB      'h','e'
                        DB      'l','p'
                        DB      0x00,0x00

;--------------------------------------------------------------------
_ClearEEPROMtxt:
                        DB      'C','l'
                        DB      'e','a'
                        DB      'r','E'
                        DB      'E','P'
                        DB      'R','O'
                        DB      'M',0x00

;--------------------------------------------------------------------
_Question:
                        DB      '?',0x00

;--------------------------------------------------------------------
_Notify:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      0x00,0x00

;--------------------------------------------------------------------
; in: FSR2: string address
; out: W: string number (position number from program memory table)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; out: EE_AddressH, EE_AddressL, ParameterType (if string found)
; mod: StringNumber
GetParameterProperties:
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L

                        CLRF    StringNumber
GetParameterNumberNext00:
                        MOVLW   HIGH    DeviceConfigParamTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     DeviceConfigParamTable
                        MOVWF   TBLPTRL
; +2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
; +2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
; +2 (ME_CMD_TableSize)
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f
                        MOVF    StringNumber,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressL
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StringAddressH

; get EEPROM address
                TBLRD   *+              ; get low byte of address from program memory
                MOVFF   TABLAT,EE_AddressL      ; EE_AddressL
                TBLRD   *+              ; get low byte of address from program memory
                MOVFF   TABLAT,EE_AddressH      ; EE_AddressH

; get parameter type
                TBLRD   *+              ; get low byte of address from program memory
                MOVFF   TABLAT,ParameterType
;               TBLRD   *+              ; get low byte of address from program memory
;
; set pointer to desired data
                        MOVF    StringAddressH,w
                        MOVWF   TBLPTRH
                        MOVF    StringAddressL,w
                        MOVWF   TBLPTRL
; verify if end of table
                        MOVF    StringAddressL,w
                        IORWF   StringAddressH,w
                        BZ      GetParameterNumberRetNone
; test - get table data
GetParameterNumberNext00a:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        CALL    ToUpper
                        MOVWF   TempChar        ; char from table
                        MOVF    POSTINC2,w
                        CALL    ToUpper
; @@@
                        MOVWF   temp
                        MOVF    temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVLW   '='
                        SUBWF   temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVLW   ' '
                        SUBWF   temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVLW   CR
                        SUBWF   temp,w
                        BZ      GetParameterNumberRetOkP        ; end of typed string
                        MOVF    temp,w
                        BRA     GetParameterNumberNext00b
GetParameterNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
                        MOVF    TempChar,f
                        BZ      GetParameterNumberRetOk
                        GOTO    GetParameterNumberRetNone
GetParameterNumberNext00b:
; @@@
                        CPFSEQ  TempChar
                        BRA     GetParameterNumberNext01
; current char verified ok
                        MOVF    TempChar,f
                        BZ      GetParameterNumberRetOk
; continue to verify next char
                        BRA     GetParameterNumberNext00a
; current string not verified, try next
GetParameterNumberNext01:
                        INCF    StringNumber,f
                        BZ      GetParameterNumberRetNone       ; overflow
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        BRA     GetParameterNumberNext00        ; next string
GetParameterNumberRetNone:
                        MOVLW   0xFF
                        MOVWF   StringNumber
                        BRA     GetParameterNumberRetOk
GetParameterNumberRetOk:
; set current pointer position
                        MOVFF   FSR2H,StringAddressH
                        MOVFF   FSR2L,StringAddressL
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L

                        MOVF    StringNumber,w
                        RETURN
#if 0
; get next string number (if wildcards used)
GetParameterNumberNext:
                        RETURN
#endif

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
; in: w='0'..'9', 'A'..'F' (valid range)
; out:  w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToHex:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BTFSS   STATUS,C
                        SUBLW   ('0'-1-('9'+1))
; C=0 if W='0'..'9'
                        BC      ConvertCharToHexErr
                        MOVLW   '0'
                        SUBWF   temp,w
ConvertCharToHexRet:
                        BCF     STATUS,Z
                        RETURN
ConvertCharToHexErr:
                        MOVF    temp,w
                        SUBLW   'A'-1
                        BTFSS   STATUS,C
                        SUBLW   ('A'-1-('F'+1))
; C=0 if W='A'..'F'
                        BC      ConvertCharToHexErr1
                        MOVLW   'A'
                        SUBWF   temp,w
                        ADDLW   0x0A
                        BRA     ConvertCharToHexRet
ConvertCharToHexErr1:
                        BSF     STATUS,Z
                        RETLW   0x00    ; return 0x00
;--------------------------------------------------------------------
; in: FSR2 - string address
; in: EE_AddressH, EE_AddressL
; in: ParameterType
; result: writes parsed value to EEPROM (if success)
; out: zero flag is set if error
ParseTermParam:
; check parameter type (bits 6..4)
                        MOVFF   ParameterType,temp
                        SWAPF   temp,f
                        MOVLW   0x07
                        ANDWF   temp,f

                        MOVLW   TYPE_BOOLEAN
                        SUBWF   temp,w
                        BZ      ParseTermParamBoolean
                        MOVLW   TYPE_BYTE
                        SUBWF   temp,w
                        BZ      ParseTermParamByte
                        MOVLW   TYPE_WORD
                        SUBWF   temp,w
                        BZ      ParseTermParamWord
                        MOVLW   TYPE_STRING
                        SUBWF   temp,w
                        BZ      ParseTermParamString
                        BRA     ParseTermParamRetErr
; not currently implemented
ParseTermParamBoolean:
; init
                        CLRF    Digit8
ParseTermParamBooleanLoop:
                        MOVF    POSTINC2,w
                        BZ      ParseTermParamBooleanOk
                        CALL    ParseParamDecimal8
                        BZ      ParseTermParamRetErr
                        BRA     ParseTermParamBooleanLoop
ParseTermParamBooleanOk:
                        MOVLW   0xFF
                        MOVF    Digit8,f
                        BTFSS   STATUS,Z
                        MOVWF   Digit8          ; set to 0xFF if (0x01..0xFE)
                        MOVF    Digit8,w
                        CALL    SelectedEE_Write        ; ExtEE_Write

                        BRA     ParseTermParamRetOk
ParseTermParamByte:
; init
                        CLRF    Digit8
ParseTermParamByteLoop:
                        MOVF    POSTINC2,w
                        BZ      ParseTermParamByteOk
                        CALL    ParseParamDecimal8
                        BZ      ParseTermParamRetErr
                        BRA     ParseTermParamByteLoop
ParseTermParamByteOk:
                        MOVFF   Digit8,WREG
                        CALL    SelectedEE_Write        ; ExtEE_Write
                        BRA     ParseTermParamRetOk
; not currently implemented
ParseTermParamWord:
                        BRA     ParseTermParamRetOk
ParseTermParamString:
; verify string length
                        MOVFF   ParameterType,WREG
                        ANDLW   0x0F
                        MOVWF   StringLength
; Keep FSR2
                        MOVFF   FSR2H,GPN_KeepFSR2H
                        MOVFF   FSR2L,GPN_KeepFSR2L
ParseTermParamString01:
                        MOVF    POSTINC2,W
                        BZ      ParseTermParamString02
                        DECF    StringLength,f
                        BZ      ParseTermParamRetErr    ; too long string
                        BRA     ParseTermParamString01
; string length verified
ParseTermParamString02:
; Restore FSR2
                        MOVFF   GPN_KeepFSR2H,FSR2H
                        MOVFF   GPN_KeepFSR2L,FSR2L
; write string to EEPROM
ParseTermParamString03: 
                        MOVF    POSTINC2,W
                        CALL    SelectedEE_Write        ; ExtEE_Write
                        IORLW   0x00
                        BZ      ParseTermParamString04
; inc EE_Address
                        CALL    IncEE_Address
                        BRA     ParseTermParamString03
ParseTermParamString04:
                        BRA     ParseTermParamRetOk
ParseTermParamRetErr:
                        BSF     STATUS,Z
                        RETLW   0x00
ParseTermParamRetOk:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
; out: zero flag is set if password is empty (not set)
CheckForEmptyPassword:
                        MOVLW   ((EE_INT<<7)|(TYPE_STRING<<4)|D'15')
                        MOVFF   WREG,ParameterType
                        MOVLW   HIGH    _EEi_Password
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEi_Password
                        MOVWF   EE_AddressL
                        CALL    SelectedEE_Read
                        MOVF    WREG,f
                        BTFSS   STATUS,Z
                        BRA     CheckForEmptyPasswordSet
CheckForEmptyPasswordEmpty:
                        BSF     STATUS,Z
                        RETLW   0x00
CheckForEmptyPasswordSet:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
; gets string from terminal and compares with password from EEPROM
; out: zero flag is set if password verified
; out: W=0xFE if timeout
; mod: FSR2
VerifyPassword:
                        LFSR    FSR2,TerminalTextBuffer
VerifyPassword01:
;                       CALL    T_GetChar
                        CALL    GetByteFromTerm
                        BTFSC   STATUS,Z
                        GOTO    VerifyPasswordFinT
                        MOVWF   TempChar
                        SUBLW   ESC
                        BTFSC   STATUS,Z
                        GOTO    VerifyPasswordFinESC
                        MOVF    TempChar,w
                        SUBLW   CR
                        BZ      VerifyPasswordFinCR
                        MOVF    TempChar,w
                        SUBLW   BS
                        BZ      VerifyPasswordBS
                        MOVF    TempChar,w
                        CALL    VerifyChar
                        BNZ     VerifyPassword01
; place current char to buffer
                        MOVF    TempChar,w
                        MOVWF   POSTINC2
; replace char with '*'
                        MOVLW   '*'
                        CALL    T_SendChar
; verify range
                MOVLW   HIGH    (TerminalTextBuffer+_TerminalTextBufferLength)
                SUBWF   FSR2H,w
                BNZ     VerifyPassword02
                MOVLW   LOW     (TerminalTextBuffer+_TerminalTextBufferLength)
                SUBWF   FSR2L,w
VerifyPassword02:
                BNC     VerifyPassword02a
; buffer overflow (>=max)
                MOVF    POSTDEC2,w
                CLRF    POSTINC2
                MOVF    POSTDEC2,w

                MOVLW   0x08
                CALL    T_SendChar
                MOVLW   ' '
                CALL    T_SendChar
                MOVLW   0x08
                CALL    T_SendChar
VerifyPassword02a:
                
                        BRA     VerifyPassword01
VerifyPasswordBS:
; verify range
                MOVLW   HIGH    (TerminalTextBuffer+0x00)
                SUBWF   FSR2H,w
                BNZ     VerifyPasswordBS1
                MOVLW   LOW     (TerminalTextBuffer+0x00)
                SUBWF   FSR2L,w
                BZ      VerifyPasswordBS2               ; first position - do nothing
VerifyPasswordBS1:
                MOVF    POSTDEC2,w

                MOVLW   0x08
                CALL    T_SendChar
                MOVLW   ' '
                CALL    T_SendChar
                MOVLW   0x08
                CALL    T_SendChar
VerifyPasswordBS2:
                        BRA     VerifyPassword01
                        
VerifyPasswordFinCR:
                        CLRF    POSTINC2
; verify password with the one from EEPROM
                        LFSR    FSR2,TerminalTextBuffer
                        MOVLW   _EEi_Password
                        MOVWF   iEE_Address
VerifyPasswordFin01:
                        CALL    IntEE_Read
                        SUBWF   INDF2,w
                        BNZ     VerifyPasswordFail
                        MOVF    POSTINC2,w
                        BZ      VerifyPasswordOK
                        INCF    iEE_Address,f
                        BZ      VerifyPasswordFail      ; should not happen
                        BRA     VerifyPasswordFin01
VerifyPasswordFinT:
                        BCF     STATUS,Z
                        RETLW   0xFE
VerifyPasswordFinESC:
VerifyPasswordFail:
                        BCF     STATUS,Z
                        RETLW   0xFF
VerifyPasswordOK:
                        BSF     STATUS,Z
                        RETLW   0x00
;--------------------------------------------------------------------
; write to internal or external EEPROM depending on
; in: ParameterType (bit 7: 0=int, 1=ext)
; in: EE_AddressH, EE_AddressL
; in: W: data to write
SelectedEE_Write:
; keep W
                        MOVFF   WREG,EE_Data
; check internal or external eeprom
                        MOVFF   ParameterType,WREG
                        BTFSS   WREG,7
                        BRA     SelectedEE_WriteInt
SelectedEE_WriteExt:
                        MOVFF   EE_Data,WREG
                        CALL    ExtEE_Write
                        BRA     SelectedEE_WriteRet
SelectedEE_WriteInt:
; check address validity
                MOVF    EE_AddressH,f
                BNZ     SelectedEE_WriteIntErr
                        MOVFF   EE_Data,WREG
                        CALL    IntEE_Write
;                       BRA     SelectedEE_WriteRet
SelectedEE_WriteRet:
                        RETURN
SelectedEE_WriteIntErr:
                        MOVLW   _iEE_AddressOutOfRange
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
; read from internal or external EEPROM depending on
; ParameterType (bit 7: 0=int, 1=ext)
; out: W
SelectedEE_Read:
; check internal or external eeprom
                        MOVFF   ParameterType,WREG
                        BTFSS   WREG,7
                        BRA     SelectedEE_ReadInt
SelectedEE_ReadExt:
                        CALL    ExtEE_Read
                        BRA     SelectedEE_ReadRet
SelectedEE_ReadInt:
; check address validity
                MOVF    EE_AddressH,f
                BNZ     SelectedEE_ReadIntErr
                        CALL    IntEE_Read
;                       BRA     SelectedEE_ReadRet
SelectedEE_ReadRet:
                        RETURN
SelectedEE_ReadIntErr:
                        MOVLW   _iEE_AddressOutOfRange
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
; in: ParameterType
; prints parameter value (from EEPROM) on terminal
PrintParameterProperties:
                        MOVFF   ParameterType,temp
                        SWAPF   temp,f
                        MOVLW   0x07
                        ANDWF   temp,f

                        MOVLW   TYPE_BOOLEAN
                        SUBWF   temp,w
                        BZ      PrintTermParamBoolean
                        MOVLW   TYPE_BYTE
                        SUBWF   temp,w
                        BZ      PrintTermParamByte
                        MOVLW   TYPE_WORD
                        SUBWF   temp,w
                        BZ      PrintTermParamWord
                        MOVLW   TYPE_STRING
                        SUBWF   temp,w
                        BZ      PrintTermParamString
                        BRA     PrintTermParamRetErr
; not currently implemented
PrintTermParamBoolean:
                        CALL    SelectedEE_Read                 ; ExtEE_Read
                        CALL    T_DisplayHexValue
                        BRA     PrintTermParamRet
PrintTermParamByte:
                        CALL    SelectedEE_Read                 ; ExtEE_Read
                        CALL    T_DisplayHexValue
                        BRA     PrintTermParamRet
; not currently implemented
PrintTermParamWord:
                        BRA     PrintTermParamRet
PrintTermParamString:
PrintTermParamString01:
                        CALL    SelectedEE_Read                 ; ExtEE_Read
                        BZ      PrintTermParamString02
                        CALL    T_SendChar
                        CALL    IncEE_Address
                        
                        BRA     PrintTermParamString01
PrintTermParamString02:
                        BRA     PrintTermParamRet
PrintTermParamRetErr:
PrintTermParamRet:
                        RETURN
;--------------------------------------------------------------------
IncEE_Address:
                        INCF    EE_AddressL,f
                        BNZ     IncEE_AddressRet
                        INCF    EE_AddressH,f
IncEE_AddressRet:
                        RETURN
;--------------------------------------------------------------------
ChkActivateOutput0:
                        MOVLW   HIGH    _EEe_ActivateOutput0
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivateOutput0
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkActivateOutput1:
                        MOVLW   HIGH    _EEe_ActivateOutput1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivateOutput1
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkActivateOutput2:
                        MOVLW   HIGH    _EEe_ActivateOutput2
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_ActivateOutput2
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkDeactivateOutput0:
                        MOVLW   HIGH    _EEe_DeactivateOutput0
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeactivateOutput0
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkDeactivateOutput1:
                        MOVLW   HIGH    _EEe_DeactivateOutput1
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeactivateOutput1
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkDeactivateOutput2:
                        MOVLW   HIGH    _EEe_DeactivateOutput2
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_DeactivateOutput2
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkStatus:
                        MOVLW   HIGH    _EEe_SMS_StringToGetStatus
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToGetStatus
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkArm:
                        MOVLW   HIGH    _EEe_SMS_StringToArm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToArm
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkDisarm:
                        MOVLW   HIGH    _EEe_SMS_StringToDisarm
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToDisarm
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkDisable:
                        MOVLW   HIGH    _EEe_SMS_StringToDisable
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToDisable
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkEnable:
                        MOVLW   HIGH    _EEe_SMS_StringToEnable
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToEnable
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
ChkClear:
                        MOVLW   HIGH    _EEe_SMS_StringToClear
                        MOVWF   EE_AddressH
                        MOVLW   LOW     _EEe_SMS_StringToClear
                        GOTO    ChkEE_Verify
;--------------------------------------------------------------------
; in: W=Ext. EEPROM address (low byte)
; in: FSR1 - String Address
; in: EE_Address - address of the string in EEPROM
; out: zero flag is set is strings are identical (end-of-string symbols
;  are ' ',CR,';',0x00)
; Flag,_Exit =1 if EOL (should be reset manually)
ChkEE_Verify:
                        MOVWF   EE_AddressL
ChkEE_Verify1a:
                        CALL    ExtEE_Read
                        CALL    ToUpper
                        MOVWF   temp1
                        MOVF    POSTINC1,w
                        CALL    ToUpper
                        BZ      ChkEE_Verify1_VF02
; check for valid end symbols
                        MOVWF   temp
                        MOVLW   ' '
                        SUBWF   temp,w
                        BZ      ChkEE_Verify1_VF00
                        MOVLW   CR
                        SUBWF   temp,w
                        BZ      ChkEE_Verify1_VF00
                        MOVLW   ';'
                        SUBWF   temp,w
                        BZ      ChkEE_Verify1_VF00

                        MOVF    temp,w
                        SUBWF   temp1,w
                        BNZ     ChkEE_Verify1_RetErr
                        CALL    IncEE_Address
; $$$ insert range check here
                        BRA     ChkEE_Verify1a
ChkEE_Verify1_VF00:
                        MOVLW   0x00
ChkEE_Verify1_VF01:
                        SUBWF   temp1,w
                        BNZ     ChkEE_Verify1_RetErr
ChkEE_Verify1_RetOk:
                        BSF     STATUS,Z
                        RETLW   0x00
ChkEE_Verify1_VF02:
                        BSF     Flag,_Exit
                        BRA     ChkEE_Verify1_VF01
ChkEE_Verify1_RetErr:
                        BCF     STATUS,Z
                        RETLW   0xFF
;--------------------------------------------------------------------
SelfDestructRoutine:
                        MOVLW   _SelfDestructError
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  EEPROM location (int/ext): bit 7, TypeOfParam (bits 6..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
                        DW      _DeviceID                       ; S
                DW      _EEe_DeviceID
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_ServiceCenterNumber        ; S
                DW      _EEe_ServiceCenterNumber
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ReportNumber1                  ; S
                DW      _EEi_ReportNumber1
                DW      ((EE_INT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ReportNumber2                  ; S
                DW      _EEi_ReportNumber2
                DW      ((EE_INT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ReportNumber3                  ; S
                DW      _EEi_ReportNumber3
                DW      ((EE_INT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ListenNumber                   ; S
                DW      _EEe_ListenNumber
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ActivateOutput0                ; S
                DW      _EEe_ActivateOutput0
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ActivateOutput1                ; S
                DW      _EEe_ActivateOutput1
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _ActivateOutput2                ; S
                DW      _EEe_ActivateOutput2
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _DeactivateOutput0              ; S
                DW      _EEe_DeactivateOutput0
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _DeactivateOutput1              ; S
                DW      _EEe_DeactivateOutput1
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _DeactivateOutput2              ; S
                DW      _EEe_DeactivateOutput2
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _NotifyOnActivationByButton     ; Boolean
                DW      _EEe_NotifyOnActivationByButton
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _NotifyOnActivationBySMS        ; Boolean
                DW      _EEe_NotifyOnActivationBySMS
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _SMS_StringToArm                ; S
                DW      _EEe_SMS_StringToArm
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_StringToDisarm             ; S
                DW      _EEe_SMS_StringToDisarm
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_StringToClear              ; S
                DW      _EEe_SMS_StringToClear
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_StringToGetStatus          ; S
                DW      _EEe_SMS_StringToGetStatus
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_StringArmed                ; S
                DW      _EEe_SMS_StringArmed
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_StringDisarmed             ; S
                DW      _EEe_SMS_StringDisarmed
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')
#if 0
                        DW      _SMS_StringAlarm                ; S
                DW      _EEe_SMS_StringAlarm
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')
#endif
                        DW      _NumberOfCallsOnAlarm           ; Byte
                DW      _EEe_NumberOfCallsOnAlarm
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _SMS_StringToDisable            ; S
                DW      _EEe_SMS_StringToDisable
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _SMS_StringToEnable             ; S
                DW      _EEe_SMS_StringToEnable
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

; additional (debugging) parameters
                        DW      _TraceME_Commands               ; Boolean
                DW      _EEe_TraceME_CommandsFlag
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _TraceDebugMessages             ; Boolean
                DW      _EEe_TraceDebugMessagesFlag
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _TraceME_Responses              ; Boolean
                DW      _EEe_TraceME_Responses
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _TraceME_ProcessChange          ; Boolean
                DW      _EEe_TraceME_ProcessChange
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _TraceBatteryProcessChange      ; Boolean
                DW      _EEe_TraceBatteryProcessChange
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _TraceBatteryParameters         ; Boolean
                DW      _EEe_TraceBatteryParameters
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _NotifyOnLowBatteryData         ; Boolean
                DW      _EEe_NotifyOnLowBattery
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _BatteryLevelLow                ; Byte
                DW      _EEe_BatteryLevelLow
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _BatteryLevelMinOk              ; Byte
                DW      _EEe_BatteryLevelMinOk
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _NotifyOnLowME_BatteryData              ; Boolean
                DW      _EEe_NotifyOnLowME_Battery
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _ME_BatteryLevelLow             ; byte
                DW      _EEe_ME_BatteryLevelLow
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _ME_BatteryLevelMinOk           ; byte
                DW      _EEe_ME_BatteryLevelMinOk
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _NotifyOnLowTemperature         ; Boolean
                DW      _EEe_NotifyOnLowTemperature
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _NotifyOnHighTemperature                ; Boolean
                DW      _EEe_NotifyOnHighTemperature
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _TemperatureThresholdHigh               ; Byte
                DW      _EEe_TemperatureThresholdHigh
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _TemperatureThresholdLow                ; Byte
                DW      _EEe_TemperatureThresholdLow
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _TemperatureDelta                       ; Byte
                DW      _EEe_TemperatureDelta
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _NotifyOnPowerLossData          ; Boolean
                DW      _EEe_NotifyOnPowerLoss
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _NotifyOnPowerRestoreData       ; Boolean
                DW      _EEe_NotifyOnPowerRestore
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _ReportNumberToCall             ; S
                DW      _EEe_ReportNumberToCall
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _UseOut0                        ; Boolean
                DW      _EEe_UseOut0
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _UseSensor0                     ; Boolean
                DW      _EEe_UseSensor0
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _UseSensor1                     ; Boolean
                DW      _EEe_UseSensor1
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _UseSensor2                     ; Boolean
                DW      _EEe_UseSensor2
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _DoNotSendSMS_Message           ; Boolean
                DW      _EEe_DoNotSendSMS
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _Sensor0_ActiveLevelMsg         ; Boolean
                DW      _EEe_Sensor0_ActiveLevel
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _Sensor1_ActiveLevelMsg         ; Boolean
                DW      _EEe_Sensor1_ActiveLevel
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _Sensor2_ActiveLevelMsg         ; Boolean
                DW      _EEe_Sensor2_ActiveLevel
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _Sensor0_Msg            ; S
                DW      _EEe_Sensor0_Message
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _Sensor1_Msg            ; S
                DW      _EEe_Sensor1_Message
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _Sensor2_Msg            ; S
                DW      _EEe_Sensor2_Message
                DW      ((EE_EXT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _Sensor0_AlarmDelay                     ; Byte
                DW      _EEe_Sensor0_AlarmDelay
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _ActivationDelay                        ; Byte
                DW      _EEe_ActivationDelay
                DW      ((EE_EXT<<7)|(TYPE_BYTE<<4)|D'1')

                        DW      _AllowButtonDisarmMsg                   ; Boolean
                DW      _EEe_AllowButtonDisarm
                DW      ((EE_EXT<<7)|(TYPE_BOOLEAN<<4)|D'1')

                        DW      _Password               ; S
                DW      _EEi_Password
                DW      ((EE_INT<<7)|(TYPE_STRING<<4)|D'15')

                        DW      _NumberOfRingsMsg               ; byte
                DW      _EEi_NumberOfRings
                DW      ((EE_INT<<7)|(TYPE_BYTE<<4)|D'1')
; end of parameters
                        DW      0x0000
                DW      0x0000
                DW      0x0000

;--------------------------------------------------------------------
; zero-terminated string
; Password: {String}
_Password:
                        DB      'P','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      0x00,0x00
; DeviceID: {String}
_DeviceID:
                        DB      'D','e'
                        DB      'v','i'
                        DB      'c','e'
                        DB      'I','D'
                        DB      0x00,0x00

; SMS_ServiceCenterNumber:  {String}
_SMS_ServiceCenterNumber:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','e'
                        DB      'r','v'
                        DB      'i','c'
                        DB      'e','C'
                        DB      'e','n'
                        DB      't','e'
                        DB      'r','N'
                        DB      'u','m'
                        DB      'b','e'
                        DB      'r',0x00

; ReportNumber: {string}
_ReportNumber1:
                        DB      'R','e'
                        DB      'p','o'
                        DB      'r','t'
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      '1',0x00

; ReportNumber: {string}
_ReportNumber2:
                        DB      'R','e'
                        DB      'p','o'
                        DB      'r','t'
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      '2',0x00
; ReportNumber: {string}
_ReportNumber3:
                        DB      'R','e'
                        DB      'p','o'
                        DB      'r','t'
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      '3',0x00

; ActivateOutput0: {string [ON0]}
_ActivateOutput0:
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','e'
                        DB      'O','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      '0',0x00

; DeactivateOutput0: {string [OFF0]}
_DeactivateOutput0:
                        DB      'D','e'
                        DB      'a','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','e'
                        DB      'O','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      '0',0x00

; ActivateOutput1: {string [ON1]}
_ActivateOutput1:
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','e'
                        DB      'O','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      '1',0x00

; DeactivateOutput1: {string [OFF1]}
_DeactivateOutput1:
                        DB      'D','e'
                        DB      'a','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','e'
                        DB      'O','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      '1',0x00

; ActivateOutput2: {string [ON2]}
_ActivateOutput2:
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','e'
                        DB      'O','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      '2',0x00

; DeactivateOutput2: {string [OFF2]}
_DeactivateOutput2:
                        DB      'D','e'
                        DB      'a','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','e'
                        DB      'O','u'
                        DB      't','p'
                        DB      'u','t'
                        DB      '2',0x00

; NotifyOnActivationByButton: {on/off}
_NotifyOnActivationByButton:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','i'
                        DB      'o','n'
                        DB      'B','y'
                        DB      'B','u'
                        DB      't','t'
                        DB      'o','n'
                        DB      0x00,0x00

; NotifyOnActivationBySMS: {on/off}
_NotifyOnActivationBySMS:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','i'
                        DB      'o','n'
                        DB      'B','y'
                        DB      'S','M'
                        DB      'S',0x00

; SMS_StringToArm: {string [ARM]}
_SMS_StringToArm:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'T','o'
                        DB      'A','r'
                        DB      'm',0x00

; SMS_StringToDisarm: {string [DISARM]}
_SMS_StringToDisarm:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'T','o'
                        DB      'D','i'
                        DB      's','a'
                        DB      'r','m'
                        DB      0x00,0x00

; SMS_StringToDisable: {string [DISABLE]}
_SMS_StringToDisable:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'T','o'
                        DB      'D','i'
                        DB      's','a'
                        DB      'b','l'
                        DB      'e',0x00

; SMS_StringToEnable: {string [ENABLE]}
_SMS_StringToEnable:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'T','o'
                        DB      'E','n'
                        DB      'a','b'
                        DB      'l','e'
                        DB      0x00,0x00

; SMS_StringToClear: {string [CLEAR]}
;  Ñáðàñûâàåò ñîñòîÿíèå òðåâîãè è ïåðåõîäèò â ðåæèì Activated
_SMS_StringToClear:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'T','o'
                        DB      'C','l'
                        DB      'e','a'
                        DB      'r',0x00

; SMS_StringToGetStatus: {string [STATUS]}
_SMS_StringToGetStatus:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'T','o'
                        DB      'G','e'
                        DB      't','S'
                        DB      't','a'
                        DB      't','u'
                        DB      's',0x00

; SMS_StringArmed: {string [Armed]}
_SMS_StringArmed:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'A','r'
                        DB      'm','e'
                        DB      'd',0x00
; SMS_StringDisarmed: {string [Disarmed]}
_SMS_StringDisarmed:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'D','i'
                        DB      's','a'
                        DB      'r','m'
                        DB      'e','d'
                        DB      0x00,0x00
#if 0
; SMS_StringAlarm: {string [ALARM!!!]}
_SMS_StringAlarm:
                        DB      'S','M'
                        DB      'S','_'
                        DB      'S','t'
                        DB      'r','i'
                        DB      'n','g'
                        DB      'A','l'
                        DB      'a','r'
                        DB      'm',0x00
#endif
; NumberOfCallsOnAlarm: {0..60}
;  ×èñëî ïîïûòîê íàáîðà íîìåðà õîçÿèíà 
;  (ïîïûòêîé ñ÷èòàåòñÿ íàáîð íîìåðà è îæèäàíèå îêîëî 30 ñåêóíä).
_NumberOfCallsOnAlarm:
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      'o','f'
                        DB      'C','a'
                        DB      'l','l'
                        DB      's','O'
                        DB      'n','A'
                        DB      'l','a'
                        DB      'r','m'
                        DB      0x00,0x00

; NotifyOnLowBattery {on/off}
_NotifyOnLowBatteryData:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'L','o'
                        DB      'w','B'
                        DB      'a','t'
                        DB      't','e'
                        DB      'r','y'
                        DB      0x00,0x00

; NotifyOnLowME_Battery {on/off}
_NotifyOnLowME_BatteryData:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'L','o'
                        DB      'w','M'
                        DB      'E','_'
                        DB      'B','a'
                        DB      't','t'
                        DB      'e','r'
                        DB      'y',0x00

; NotifyOnLowTemperature {on/off}
_NotifyOnLowTemperature:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'L','o'
                        DB      'w','T'
                        DB      'e','m'
                        DB      'p','e'
                        DB      'r','a'
                        DB      't','u'
                        DB      'r','e'
                        DB      0x00,0x00
; NotifyOnHighTemperature {on/off}
_NotifyOnHighTemperature:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'H','i'
                        DB      'g','h'
                        DB      'T','e'
                        DB      'm','p'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e',0x00
; NotifyOnPowerLoss {on/off}
_NotifyOnPowerLossData:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'P','o'
                        DB      'w','e'
                        DB      'r','L'
                        DB      'o','s'
                        DB      's',0x00
; NotifyOnPowerRestore {on/off}
_NotifyOnPowerRestoreData:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      'O','n'
                        DB      'P','o'
                        DB      'w','e'
                        DB      'r','R'
                        DB      'e','s'
                        DB      't','o'
                        DB      'r','e'
                        DB      0x00,0x00

; NumberOfRings: {0..6}
_NumberOfRingsMsg:
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      'O','f'
                        DB      'R','i'
                        DB      'n','g'
                        DB      's',0x00
;--------------------------------------------------------------------
; Additional parameters:
_TraceME_Commands:
                        DB      'T','r'
                        DB      'a','c'
                        DB      'e','M'
                        DB      'E','_'
                        DB      'C','o'
                        DB      'm','m'
                        DB      'a','n'
                        DB      'd','s'
                        DB      0x00,0x00
_TraceDebugMessages:
                        DB      'T','r'
                        DB      'a','c'
                        DB      'e','D'
                        DB      'e','b'
                        DB      'u','g'
                        DB      'M','e'
                        DB      's','s'
                        DB      'a','g'
                        DB      'e','s'
                        DB      0x00,0x00
_TraceME_Responses:
                        DB      'T','r'
                        DB      'a','c'
                        DB      'e','M'
                        DB      'E','_'
                        DB      'R','e'
                        DB      's','p'
                        DB      'o','n'
                        DB      's','e'
                        DB      's',0x00
_TraceME_ProcessChange:
                        DB      'T','r'
                        DB      'a','c'
                        DB      'e','M'
                        DB      'E','_'
                        DB      'P','r'
                        DB      'o','c'
                        DB      'e','s'
                        DB      's','C'
                        DB      'h','a'
                        DB      'n','g'
                        DB      'e',0x00
_TraceBatteryProcessChange:
                        DB      'T','r'
                        DB      'a','c'
                        DB      'e','B'
                        DB      'a','t'
                        DB      't','e'
                        DB      'r','y'
                        DB      'P','r'
                        DB      'o','c'
                        DB      'e','s'
                        DB      's','C'
                        DB      'h','a'
                        DB      'n','g'
                        DB      'e',0x00
_TraceBatteryParameters:
                        DB      'T','r'
                        DB      'a','c'
                        DB      'e','B'
                        DB      'a','t'
                        DB      't','e'
                        DB      'r','y'
                        DB      'P','a'
                        DB      'r','a'
                        DB      'm','e'
                        DB      't','e'
                        DB      'r','s'
                        DB      0x00,0x00
_BatteryLevelLow:
                        DB      'B','a'
                        DB      't','t'
                        DB      'e','r'
                        DB      'y','L'
                        DB      'e','v'
                        DB      'e','l'
                        DB      'l','o'
                        DB      'w',0x00
_BatteryLevelMinOk:
                        DB      'B','a'
                        DB      't','t'
                        DB      'e','r'
                        DB      'y','L'
                        DB      'e','v'
                        DB      'e','l'
                        DB      'M','i'
                        DB      'n','O'
                        DB      'k',0x00
_ME_BatteryLevelLow:
                        DB      'M','E'
                        DB      '_','B'
                        DB      'a','t'
                        DB      't','e'
                        DB      'r','y'
                        DB      'L','e'
                        DB      'v','e'
                        DB      'l','L'
                        DB      'o','w'
                        DB      0x00,0x00
_ME_BatteryLevelMinOk:
                        DB      'M','E'
                        DB      '_','B'
                        DB      'a','t'
                        DB      't','e'
                        DB      'r','y'
                        DB      'L','e'
                        DB      'v','e'
                        DB      'l','M'
                        DB      'i','n'
                        DB      'O','k'
                        DB      0x00,0x00
_TemperatureThresholdHigh:
                        DB      'T','e'
                        DB      'm','p'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e','T'
                        DB      'h','r'
                        DB      'e','s'
                        DB      'h','o'
                        DB      'l','d'
                        DB      'H','i'
                        DB      'g','h'
                        DB      0x00,0x00
_TemperatureThresholdLow:
                        DB      'T','e'
                        DB      'm','p'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e','T'
                        DB      'h','r'
                        DB      'e','s'
                        DB      'h','o'
                        DB      'l','d'
                        DB      'L','o'
                        DB      'w',0x00
_TemperatureDelta:
                        DB      'T','e'
                        DB      'm','p'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e','D'
                        DB      'e','l'
                        DB      't','a'
                        DB      0x00,0x00
_ReportNumberToCall:
                        DB      'R','e'
                        DB      'p','o'
                        DB      'r','t'
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      'T','o'
                        DB      'C','a'
                        DB      'l','l'
                        DB      0x00,0x00
_ListenNumber:
                        DB      'L','i'
                        DB      's','t'
                        DB      'e','n'
                        DB      'N','u'
                        DB      'm','b'
                        DB      'e','r'
                        DB      0x00,0x00
_UseOut0:
                        DB      'U','s'
                        DB      'e','O'
                        DB      'u','t'
                        DB      '0',0x00
_UseSensor0:
                        DB      'U','s'
                        DB      'e','S'
                        DB      'e','n'
                        DB      's','o'
                        DB      'r','0'
                        DB      0x00,0x00
_UseSensor1:
                        DB      'U','s'
                        DB      'e','S'
                        DB      'e','n'
                        DB      's','o'
                        DB      'r','1'
                        DB      0x00,0x00
_UseSensor2:
                        DB      'U','s'
                        DB      'e','S'
                        DB      'e','n'
                        DB      's','o'
                        DB      'r','2'
                        DB      0x00,0x00
_DoNotSendSMS_Message:
                        DB      'D','o'
                        DB      'N','o'
                        DB      't','S'
                        DB      'e','n'
                        DB      'd','S'
                        DB      'M','S'
                        DB      0x00,0x00
_Sensor0_ActiveLevelMsg:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '0','_'
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','e'
                        DB      'L','e'
                        DB      'v','e'
                        DB      'l',0x00
_Sensor1_ActiveLevelMsg:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '1','_'
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','e'
                        DB      'L','e'
                        DB      'v','e'
                        DB      'l',0x00
_Sensor2_ActiveLevelMsg:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '2','_'
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','e'
                        DB      'L','e'
                        DB      'v','e'
                        DB      'l',0x00
_Sensor0_Msg:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '0','_'
                        DB      'M','e'
                        DB      's','s'
                        DB      'a','g'
                        DB      'e',0x00
_Sensor1_Msg:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '1','_'
                        DB      'M','e'
                        DB      's','s'
                        DB      'a','g'
                        DB      'e',0x00
_Sensor2_Msg:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '2','_'
                        DB      'M','e'
                        DB      's','s'
                        DB      'a','g'
                        DB      'e',0x00

_Sensor0_AlarmDelay:
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '0','_'
                        DB      'A','l'
                        DB      'a','r'
                        DB      'm','D'
                        DB      'e','l'
                        DB      'a','y'
                        DB      0x00,0x00
_ActivationDelay:
                        DB      'A','c'
                        DB      't','i'
                        DB      'v','a'
                        DB      't','i'
                        DB      'o','n'
                        DB      'D','e'
                        DB      'l','a'
                        DB      'y',0x00
_AllowButtonDisarmMsg:
                        DB      'A','l'
                        DB      'l','o'
                        DB      'w','B'
                        DB      'u','t'
                        DB      't','o'
                        DB      'n','D'
                        DB      'i','s'
                        DB      'a','r'
                        DB      'm',0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
                        DB      CR,LF
                        DB      'U','n'
                        DB      'r','e'
                        DB      'c','o'
                        DB      'g','n'
                        DB      'i','z'
                        DB      'e','d'
                        DB      ' ','c'
                        DB      'o','m'
                        DB      'm','a'
                        DB      'n','d'
                        DB      CR,LF
                        DB      0x00,0x00
;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DB      's','h'
                        DB      'o','w'
                        DB      ',',' '
                        DB      's','e'
                        DB      't',','
                        DB      ' ','v'
                        DB      'e','r'
                        DB      ',',' '
                        DB      'h','e'
                        DB      'l','p'
                        DB      CR,LF
                        DB      0x00,0x00
;--------------------------------------------------------------------
EE_ChecksumErrorMessage:
                        DB      CR,LF
                        DB      'E','E'
                        DB      'P','R'
                        DB      'O','M'
                        DB      ' ','c'
                        DB      'h','e'
                        DB      'c','k'
                        DB      's','u'
                        DB      'm',' '
                        DB      'e','r'
                        DB      'r','o'
                        DB      'r','-'
                        DB      'l','o'
                        DB      'a','d'
                        DB      ' ','d'
                        DB      'e','f'
                        DB      'a','u'
                        DB      'l','t'
                        DB      's',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
BatteryOverheatErrorMessage:
                        DB      CR,LF
                        DB      'B','a'
                        DB      't','t'
                        DB      'e','r'
                        DB      'y',' '
                        DB      'o','v'
                        DB      'e','r'
                        DB      'h','e'
                        DB      'a','t'
                        DB      '!',CR
                        DB      LF,0x00
PasswordPromptMessage:
                        DB      CR,LF
                        DB      'E','n'
                        DB      't','e'
                        DB      'r',' '
                        DB      'p','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ':',CR
                        DB      LF,0x00
;--------------------------------------------------------------------
; Copies decimal text to [FSR1]
; in: W
CopyTempText_W_ToINDF1:
; check sign
                MOVWF   BinL
                BTFSS   BinL,7
                BRA     CopyBCD_Text_W_ToINDF1_01
; result is negative
                MOVLW   '-'
                MOVWF   POSTINC1
; convert to positive
                DECF    BinL,f
                MOVLW   0xFF
                XORWF   BinL,f
                BRA     CopyBCD_Text_W_ToINDF1_01a
CopyBCD_Text_W_ToINDF1_01:
                MOVLW   '+'
                MOVWF   POSTINC1
CopyBCD_Text_W_ToINDF1_01a:
; convert BCD
;               MOVWF   BinL
                CLRF    BinH
                CALL    Bin2BCD
                MOVLW   0x0F
                ANDWF   bcd2,w
                BZ      CopyBCD_Text_W_ToINDF1_02
                ADDLW   '0'
                MOVWF   POSTINC1
CopyBCD_Text_W_ToINDF1_02:
;               MOVF    bcd3,w
                SWAPF   bcd3,w
                ANDLW   0x0F
                CALL    ConvertHexToChar
                MOVWF   POSTINC1
                MOVF    bcd3,w
                ANDLW   0x0F
                CALL    ConvertHexToChar
                MOVWF   POSTINC1
                RETURN
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; in: FSR1 - destination address
; out: [FSR1]-message from program memory
; mod: FSR1, TBLPTRH, TBLPTRL, WREG
CopyProgMemDataToINDF1:
CopyProgMemDataToINDF1_01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      CopyProgMemDataToINDF1_Ret
                        MOVWF   POSTINC1
                        BRA     CopyProgMemDataToINDF1_01
CopyProgMemDataToINDF1_Ret:
                        RETURN
;--------------------------------------------------------------------
CopyProgMemDataToINDF1Z:
                        RCALL   CopyProgMemDataToINDF1
                        CLRF    POSTINC1
                        RETURN
;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL - beginning Address
; Copies String from ext. EEPROM to [FSR1]
CopyExtEE_MsgToINDF1:
                        CALL    ExtEE_Read
                        BZ      CopyExtEE_MsgToINDF1_Ret
; DeviceID string is not empty
CopyExtEE_MsgToINDF1_01:
                        MOVWF   POSTINC1
                        CALL    IncEE_Address
                        CALL    ExtEE_Read
                        BZ      CopyExtEE_MsgToINDF1_02
                        BRA     CopyExtEE_MsgToINDF1_01
CopyExtEE_MsgToINDF1_02:
CopyExtEE_MsgToINDF1_Ret:
                        RETURN
;--------------------------------------------------------------------
CopySpaceToINDF1:
                        MOVLW   ' '
                        MOVWF   POSTINC1
                        RETURN
;--------------------------------------------------------------------
; Copies Device ID string (if it is not empty) from EEPROM to [FSR1]
CopyDeviceID_ToINDF1:
                        MOVLW   HIGH    _EEe_DeviceID
                        MOVFF   WREG,EE_AddressH
                        MOVLW   LOW     _EEe_DeviceID
                        MOVFF   WREG,EE_AddressL
                        CALL    ExtEE_Read
                        BZ      CopyDeviceID_ToINDF1_Ret
; DeviceID string is not empty
CopyDeviceID_ToINDF1_01:
                        MOVWF   POSTINC1
                        CALL    IncEE_Address
                        CALL    ExtEE_Read
                        BZ      CopyDeviceID_ToINDF1_02
                        BRA     CopyDeviceID_ToINDF1_01
CopyDeviceID_ToINDF1_02:
                        MOVLW   ':'
                        MOVWF   POSTINC1
                        MOVLW   ' '
                        MOVWF   POSTINC1
CopyDeviceID_ToINDF1_Ret:
                        RETURN
;--------------------------------------------------------------------
; in: EnvTemperatureText - zero-terminated string
; out: [FSR1]
; mod: FSR1, FSR2
CopyTemperatureToINDF1:
                        LFSR    FSR2,EnvTemperatureText
                        MOVF    INDF2,w
                        BZ      CopyTemperatureToINDF1_Ret
; Add " T:"
                        MOVLW   'T'
                        MOVWF   POSTINC1
                        MOVLW   ':'
                        MOVWF   POSTINC1
CopyTemperatureToINDF1_01:
                        MOVF    POSTINC2,w
                        BZ      CopyTemperatureToINDF1_02
                        MOVWF   POSTINC1
                        BRA     CopyTemperatureToINDF1_01
CopyTemperatureToINDF1_02:
CopyTemperatureToINDF1_Ret:
                        RETURN
;--------------------------------------------------------------------
; src: ME_TimeString, dst: [FSR1]
; mod: FSR2
CopyTimeStampToINDF1:
                        LFSR    FSR2,ME_TimeString
                        MOVF    INDF2,w
                        BZ      CopyTimeStampToINDF1_Ret
; Add "TS:"
                        MOVLW   'T'
                        MOVWF   POSTINC1
                        MOVLW   'S'
                        MOVWF   POSTINC1
                        MOVLW   ':'
                        MOVWF   POSTINC1
CopyTimeStampToINDF1_01:
                        MOVF    POSTINC2,w
                        BZ      CopyTimeStampToINDF1_02
                        MOVWF   POSTINC1
                        BRA     CopyTimeStampToINDF1_01
CopyTimeStampToINDF1_02:
CopyTimeStampToINDF1_Ret:
                        RETURN

;--------------------------------------------------------------------
CopyUserProcessStatusToINDF1:
                        MOVLW   0x00
                        SUBWF   USER_ProcessState,w
                        BNZ     CUPT_01
                        MOVLW   'I'
                        MOVWF   POSTINC1
                        MOVLW   'N'
                        MOVWF   POSTINC1
                        MOVLW   'I'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_01:
                        MOVLW   0x01
                        SUBWF   USER_ProcessState,w
                        BNZ     CUPT_02
                        MOVLW   'R'
                        MOVWF   POSTINC1
                        MOVLW   'D'
                        MOVWF   POSTINC1
                        MOVLW   'Y'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_02:
                        MOVLW   0x02
                        SUBWF   USER_ProcessState,w
                        BNZ     CUPT_03
                        MOVLW   'A'
                        MOVWF   POSTINC1
                        MOVLW   'C'
                        MOVWF   POSTINC1
                        MOVLW   'T'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_03:
                        MOVLW   0x03
                        SUBWF   USER_ProcessState,w
                        BNZ     CUPT_04
                        MOVLW   'A'
                        MOVWF   POSTINC1
                        MOVLW   'R'
                        MOVWF   POSTINC1
                        MOVLW   'M'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_04:
                        MOVLW   0x04
                        SUBWF   USER_ProcessState,w
                        BNZ     CUPT_05
                        MOVLW   'P'
                        MOVWF   POSTINC1
                        MOVLW   'R'
                        MOVWF   POSTINC1
                        MOVLW   'A'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_05:
                        MOVLW   0x05
                        SUBWF   USER_ProcessState,w
                        BNZ     CUPT_06
                        MOVLW   'A'
                        MOVWF   POSTINC1
                        MOVLW   'L'
                        MOVWF   POSTINC1
                        MOVLW   'R'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_06:
                        MOVLW   'O'
                        MOVWF   POSTINC1
                        MOVLW   'T'
                        MOVWF   POSTINC1
                        MOVLW   'H'
                        MOVWF   POSTINC1
                        BRA     CUPT_Ret
CUPT_Ret:
                        MOVLW   ' '
                        MOVWF   POSTINC1
                        RETURN
;--------------------------------------------------------------------
SMS_PowerLostMessage:
                        DB      'P','o'
                        DB      'w','e'
                        DB      'r',' '
                        DB      'L','o'
                        DB      's','t'
                        DB      '.',0x00
SMS_PowerRestoredMessage:
                        DB      'P','o'
                        DB      'w','e'
                        DB      'r',' '
                        DB      'R','e'
                        DB      's','t'
                        DB      'o','r'
                        DB      'e','d'
                        DB      '.',0x00
SMS_LowBatteryMessage:                  
                        DB      'L','o'
                        DB      'w',' '
                        DB      'b','a'
                        DB      't','t'
                        DB      'e','r'
                        DB      'y','!'
                        DB      0x00,0x00
SMS_LowME_BatteryMessage:                       
                        DB      'L','o'
                        DB      'w',' '
                        DB      'M','E'
                        DB      ' ','b'
                        DB      'a','t'
                        DB      't','e'
                        DB      'r','y'
                        DB      '!',0x00
SMS_LowTemperatureMessage:                      
                        DB      'T','e'
                        DB      'm','p'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e',' '
                        DB      'i','s'
                        DB      ' ','b'
                        DB      'e','l'
                        DB      'o','w'
                        DB      ' ','l'
                        DB      'o','w'
                        DB      'e','r'
                        DB      ' ','t'
                        DB      'h','r'
                        DB      'e','s'
                        DB      'h','o'
                        DB      'l','d'
                        DB      '!',0x00
SMS_HighTemperatureMessage:                     
                        DB      'T','e'
                        DB      'm','p'
                        DB      'e','r'
                        DB      'a','t'
                        DB      'u','r'
                        DB      'e',' '
                        DB      'i','s'
                        DB      ' ','a'
                        DB      'b','o'
                        DB      'v','e'
                        DB      ' ','u'
                        DB      'p','p'
                        DB      'e','r'
                        DB      ' ','t'
                        DB      'h','r'
                        DB      'e','s'
                        DB      'h','o'
                        DB      'l','d'
                        DB      '!',0x00
; PasswordPropmt
PasswordPropmtMessage:
                        DB      'P','a'
                        DB      's','s'
                        DB      'w','o'
                        DB      'r','d'
                        DB      ':',0x00
;--------------------------------------------------------------------
NotifyCommandMessage:
                        DB      'N','o'
                        DB      't','i'
                        DB      'f','y'
                        DB      ' ','t'
                        DB      'a','b'
                        DB      'l','e'
                        DB      ' ','m'
                        DB      'e','n'
                        DB      'u',CR
                        DB      LF,'L'
                        DB      '-','l'
                        DB      'i','s'
                        DB      't',CR
                        DB      LF,'A'
                        DB      '-','a'
                        DB      'd','d'
                        DB      CR,LF
                        DB      'D','-'
                        DB      'd','e'
                        DB      'l','e'
                        DB      't','e'
                        DB      CR,LF
                        DB      'C','-'
                        DB      'c','l'
                        DB      'e','a'
                        DB      'r',' '
                        DB      'a','l'
                        DB      'l',CR
                        DB      LF,'E'
                        DB      'S','C'
                        DB      '-','e'
                        DB      'x','i'
                        DB      't',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
Sensor2_ConfigErrorMessage:
                        DB      CR,LF
                        DB      'S','e'
                        DB      'n','s'
                        DB      'o','r'
                        DB      '2',' '
                        DB      'c','o'
                        DB      'n','f'
                        DB      'i','g'
                        DB      'u','r'
                        DB      'a','t'
                        DB      'i','o'
                        DB      'n',' '
                        DB      'e','r'
                        DB      'r','o'
                        DB      'r','!'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
AutoStatusMessage:
                        DB      'A','u'
                        DB      't','o'
StatusMessage:
                        DB      'S','t'
                        DB      'a','t'
                        DB      'u','s'
                        DB      ':',' '
                        DB      0x00,0x00
;--------------------------------------------------------------------
VersionMessage:
                        DB      'S','M'
                        DB      'G','U'
                        DB      'A','R'
                        DB      'D',' '
                        DB      'r','e'
                        DB      'v','.'
                        DB      VERSION_STRING01,VERSION_STRING02
                        DB      VERSION_STRING03,VERSION_STRING04
                        DB      VERSION_STRING05,VERSION_STRING06
                        DB      VERSION_STRING07,VERSION_STRING08
                        DB      VERSION_STRING09,VERSION_STRING10
#if     LI_ION_BATTERY
                        DB      '(','L'
                        DB      'i','-'
                        DB      'I','o'
                        DB      'n',' '
                        DB      LiIon_VERSION_STRING01,LiIon_VERSION_STRING02
                        DB      LiIon_VERSION_STRING03,LiIon_VERSION_STRING04
                        DB      LiIon_VERSION_STRING05,LiIon_VERSION_STRING06
                        DB      LiIon_VERSION_STRING07,LiIon_VERSION_STRING08
                        DB      LiIon_VERSION_STRING09,LiIon_VERSION_STRING10
                        DB      ')',' '
#else
; Ni-MH
                        DB      ' ','('
                        DB      'N','i'
                        DB      '-','M'
                        DB      'H',' '
                        DB      NiMH_VERSION_STRING01,NiMH_VERSION_STRING02
                        DB      NiMH_VERSION_STRING03,NiMH_VERSION_STRING04
                        DB      NiMH_VERSION_STRING05,NiMH_VERSION_STRING06
                        DB      NiMH_VERSION_STRING07,NiMH_VERSION_STRING08
                        DB      NiMH_VERSION_STRING09,NiMH_VERSION_STRING10
                        DB      ')',' '
#endif
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
StackOverflowMessage:
                        DB      CR,LF
                        DB      'S','T'
                        DB      'A','C'
                        DB      'K',' '
                        DB      'O','V'
                        DB      'E','R'
                        DB      'F','L'
                        DB      'O','W'
                        DB      '!',CR
                        DB      LF,0x00

;--------------------------------------------------------------------
; '+' data table
#INCLUDE                "ds1820tp.asm"
;--------------------------------------------------------------------
; '-' data table
#INCLUDE                "ds1820tm.asm"
;--------------------------------------------------------------------
ADC_BattTempBCD_Data:
#INCLUDE                "batt_tk.asm"

;--------------------------------------------------------------------
; Fill remaining memory with RESET instruction

#if PIC18F2620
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

