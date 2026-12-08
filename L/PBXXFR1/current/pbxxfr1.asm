; Date: 2006-0110
;----------------------- Project 'PBXXFR1' --------------------------
; Status: initial

#define CLOCK   D'7372800'      ; 7.3728MHz
#define PIC18F452   1

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '6'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '4'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '0'
#define VERSION_STRING10        'a'

#define _MaxVoltage     D'200'

#if PIC18F452
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#else
        ERROR   "Not supported"
;#define _NEXT_CMD      1       ; length of GOTO instruction for PIC16
#endif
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
#include        "ser452.asm"
#include        "cmd_rdr.asm"
#include        "actled.asm"
#include        "cmd_parser.asm"
#include        "cmd_rl.asm"
#include        "messages.asm"
#include        "eei452.asm"
#include        "eei_map.asm"
#include        "adc_m18.asm"
#include        "adc.asm"
#include        "isd2560.asm"
#include        "dly_p18.asm"
#include        "dtmfgenh.asm"
#include        "dtmf_det.asm"

;--------------------------------------------------------------------
ResetVector:
                CLRF    INTCON
                CALL    PoweronInit

                CALL    InitISD2560
                CALL    InitSerial
                CALL    DetectTerminalActivity
                BTFSC   STATUS,Z
MainMenu:
                CALL    TerminalMenu

                CALL    ProcessActLED_Init
                CALL    SetActLED_Ready
                CALL    MainProcessInit
;--------------------------------------------------------------------
MainLoop:
                CLRWDT
                CALL    ProcessActLED
                BTFSC   PIR1,RCIF  ; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
                BRA     MainMenu

                CALL    MainProcess
                GOTO    MainLoop

;--------------------------------------------------------------------
MainProcessInit:
                RETURN
;--------------------------------------------------------------------
MainProcess:
                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                       ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainProcessBranchError          ; C=0 if (-)
                                MOVF    MainProcessState,w
                                MOVWF   MainProcessOffsetL
                                CLRF    MainProcessOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    MainProcessOffsetL,f
                                RLCF    MainProcessOffsetH,f
                                RLCF    MainProcessOffsetL,f
                                RLCF    MainProcessOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW MainProcessBranchTable              ;
                                ADDWF   MainProcessOffsetL,f             ;
                                MOVLW   HIGH MainProcessBranchTable
                                ADDWFC  MainProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    MainProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessBranchTable:
_MP_InitState                   EQU     ($-MainProcessBranchTable)/_NEXT_CMD
                                GOTO    MP_InitState                            ;
_MP_HW_Test                     EQU     ($-MainProcessBranchTable)/_NEXT_CMD
                                GOTO    MP_HW_Test                              ;
_MP_PreFlightCheck              EQU     ($-MainProcessBranchTable)/_NEXT_CMD
                                GOTO    MP_PreFlightCheck
_MP_CheckLineVoltageInit        EQU     ($-MainProcessBranchTable)/_NEXT_CMD
                                GOTO    MP_CheckLineVoltageInit
_MP_CheckIfAvail01              EQU     ($-MainProcessBranchTable)/_NEXT_CMD
                                GOTO    MP_CheckIfAvail01                       ;
MainProcessBranchTableEnd      EQU     $
_NumberOfMainProcessStates      EQU     (MainProcessBranchTableEnd-MainProcessBranchTable)/_NEXT_CMD
MainProcessBranchError:         
; System error
                        MOVLW   _MainProcessBranchError ; error code
                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
SetMainProcessState:
                        MOVWF   MainProcessState
                        RETURN

;--------------------------------------------------------------------
MP_InitState:
; change state
                        MOVLW   _MP_HW_Test
                        GOTO    SetMainProcessState
;--------------------------------------------------------------------
MP_HW_Test:
; Check absense of RING signal
                        CALL    ReadRingDetectBit
                        BZ      MP_HW_TestFailed
                        CALL    CheckDTMF_Presense
                        BZ      MP_HW_TestFailed
                        CALL    CheckBUSY_Det
                        BZ      MP_HW_TestFailed
; change state
                        MOVLW   _MP_PreFlightCheck
                        GOTO    SetMainProcessState
MP_HW_TestFailed:
                        RETURN

;--------------------------------------------------------------------
MP_PreFlightCheck:
                        CALL    MP_CheckLineVoltageInit
                        BRA     MP_PreFlightCheckRet
MP_PreFlightCheckRet:
                        RETURN

;--------------------------------------------------------------------
MP_CheckLineVoltageInit:
                        CALL    ReadADC_DataInit
                        RETURN
;--------------------------------------------------------------------
MP_CheckIfAvail01:
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if RING bit is set
ReadRingDetectBit:
                        BCF     STATUS,Z
                        BTFSS   PORTA,_RingDet
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone is present
CheckDTMF_Presense:
                        BCF     STATUS,Z
                        BTFSC   PORTA,_DTMF_Est
                        BSF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; out: zero flag is set if BUSY signal detected
CheckBUSY_Det:
                        BCF     STATUS,Z
                        BTFSC   PORTB,_BUSY_Det
                        BSF     STATUS,Z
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
                MOVF    RCREG,W        ;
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
; flash leds
; $$$
                    RESET

;--------------------------------------------------------------------
Test:
TestLoopPrompt:
                        MOVLW   HIGH    TestMenuMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TestMenuMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    FlushBuffersLocalMode
TestLoop:
                        CALL    RX_TX
                        CALL    RX_QueueStatusEmpty
                        BZ      TestLoop01e      ; still no data from SERIAL
                        CALL    GetByteFromRX_Queue
                        MOVWF   temp
; check for ESC
                        MOVLW   ESC
                        SUBWF   temp,w
                        BZ      TestLoopExit
; check for 'L'
                        MOVLW   'L'
                        SUBWF   temp,w
                        BNZ     TestLoop01a
                        CALL    ToggleActLED_T
                        BRA     TestLoop01nxt
TestLoop01a:
; check for 'A'
                        MOVLW   'A'
                        SUBWF   temp,w
                        BNZ     TestLoop01b
                        CALL    ADC_Test
                        BRA     TestLoopPrompt
TestLoop01b:
; check for 'H'
                        MOVLW   'H'
                        SUBWF   temp,w
                        BNZ     TestLoop01c
                        CALL    ToggleOH
                        BRA     TestLoop01nxt
TestLoop01c:
; '0'..'9' - DTMF Gen
                        MOVF    temp,w
                        CALL    ConvertDialCharToDigit
                        BZ      TestLoop01d
; valid digit
                MOVF    temp,w
;                CALL    T_SendCharW
                        CALL    ConvertDialCharToDigit
                        BZ      TestLoop01c1
                        CALL    TestDTMF_Gen

                        GOTO    TestLoop01nxt
TestLoop01c1:
; '*' - DTMF Gen
                        MOVF    temp,w
                        SUBLW   '*'
                        BNZ     TestLoop01d
; '*'
                        CALL    ConvertDialCharToDigit
                        BZ      TestLoop01d
                        CALL    TestDTMF_Gen
                        GOTO    TestLoop01nxt
; valid digit
TestLoop01d:
; check for 'H'
                        MOVLW   'D'
                        SUBWF   temp,w
                        BNZ     TestLoop01e
#if 1
; Check and display DTMF digits if detected
T_TestLoop03a:
                CLRWDT
; exit on any key pressed
                CALL    RX_QueueStatusEmpty
                BNZ     T_TestLoop03_Fin

                CALL    CheckDTMF_Presense
                BTFSS   STATUS,Z
                GOTO    T_TestLoop03a
                CALL    GetDTMF_w
                CALL    ConvertDialDigitToChar
;                CALL    T_SendCharW
                CALL    PutByteToTX_Queue
T_TestLoop03a_w:
                CLRWDT
                CALL    TX_QueueStatusEmpty
                BNZ     T_TestLoop03a_w
                        GOTO    T_TestLoop03a
T_TestLoop03_Fin:
#endif
                        BRA     TestLoop01nxt
TestLoop01e:
TestLoop01nxt:
                        GOTO    TestLoop
TestLoopExit:
                        CALL    FlushBuffersLocalMode
                        RETURN

;--------------------------------------------------------------------
ToggleOH:
                        BTG     PORTB,_OH_Out
                        BTFSS   PORTB,_OH_Out
                        CALL    ActLED_Off
                        BTFSC   PORTB,_OH_Out
                        CALL    ActLED_On
                        RETURN

;--------------------------------------------------------------------
ADC_Test:
ADC_TestLoop:
                        CALL    CMD_SendCRLF
                        CALL    GetADC_DataTest
                        MOVF    ADC_ResultH,w
                        CALL    CMD_DisplayHexValue
                        MOVF    ADC_ResultL,w
                        CALL    CMD_DisplayHexValue
; 
                        MOVLW   ' '
                        CALL    CMD_SendChar
; calculate
                        MOVF    ADC_ResultH,w
                        MOVWF   ADC_DataS+1
                        MOVF    ADC_ResultL,w
                        MOVWF   ADC_DataS+0
                        CALL    CalculateVoltage
                        MOVF    ResultS+1,w       ; HIGH integer voltage, should be 0x00
                        CALL    CMD_DisplayHexValue
                        MOVF    ResultS+0,w       ; LOW integer voltage
                        CALL    CMD_DisplayHexValue

                        CALL    RX_TX
                        CALL    RX_QueueStatusEmpty
                        BZ      ADC_TestLoop01e      ; still no data from SERIAL
                        CALL    GetByteFromRX_Queue
                        MOVWF   temp
                        SUBLW   ESC
                        BZ      ADC_TestExit
ADC_TestLoop01e:
                        CALL    FlushBuffersLocalMode
                        BRA     ADC_TestLoop
ADC_TestExit:
                        RETURN

;--------------------------------------------------------------------
RecordCommand:
                        MOVLW   HIGH    StartRecordMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StartRecordMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
; wait for response
                        CALL    FlushRX_BufferLocalMode
RecordCommand01:
                        CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      RecordCommand01         ; still no data from SERIAL1
                CALL    GetByteFromRX_Queue
                SUBLW   CR
                BNZ     RecordCommandExit

                CALL    StartRecord                                
                        MOVLW   HIGH    RecordingMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     RecordingMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
;                        CALL    FlushRX_BufferLocalMode
RecordCommand03:
                        CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      RecordCommand03         ; still no data from SERIAL1
                CALL    GetByteFromRX_Queue
                BRA     RecordCommand04         ; any key pressed
; stop recording
RecordCommand04:
                CALL    StopRecord                                
RecordCommandExit:
                        RETURN

;--------------------------------------------------------------------
PlayCommand:
                        CALL    StartPlay
; wait EOM
PlayCommandLoop:
                        CLRWDT
                        CALL    CheckEOM
                        BNZ     PlayCommandLoop
                        CALL    StopPlay
                        RETURN

;--------------------------------------------------------------------
; Flush SERIAL buffer
FlushBuffersLocalMode:
                        CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      FlushBuffersLocalMode01 ; still no data from SERIAL1
                CALL    GetByteFromRX_Queue
FlushBuffersLocalMode01:
                CALL    TX_QueueStatusEmpty
                BNZ     FlushBuffersLocalMode             ; still data to be sent
                RETURN

;--------------------------------------------------------------------
; Flush SERIAL buffer
FlushRX_BufferLocalMode:
                        CALL    RX_TX
                CALL    RX_QueueStatusEmpty
                BZ      FlushRX_BufferLocalMode01 ; no data from SERIAL1
                CALL    GetByteFromRX_Queue
                BRA     FlushRX_BufferLocalMode
FlushRX_BufferLocalMode01:
                RETURN

;--------------------------------------------------------------------
ActLED_On:
                    BSF LATB,_ActLED
                    RETURN

;--------------------------------------------------------------------
ActLED_Off:
                    BCF LATB,_ActLED
                    RETURN

;--------------------------------------------------------------------
Delay50ms:
                        CALL    Delay10ms
                        CALL    Delay10ms
                        CALL    Delay10ms
                        CALL    Delay10ms
                        GOTO    Delay10ms

;--------------------------------------------------------------------
CriticalError:
                        MOVWF   ErrorCode
CriticalErrorLoop:
                        CALL    ActLED_On
                        CALL    Delay50ms
                        CALL    ActLED_Off
                        CALL    Delay50ms
                        BRA     CriticalErrorLoop

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range)
; out:  w=0x0A (if in: '0'), 0x01.. 0x09
;       w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; OK
ConvertDialCharToDigit:
                        MOVWF   temp
                        SUBLW   '0'-1
                        BTFSC   STATUS,C
                        GOTO    ConvertDialCharToDigitErr

                        MOVF    temp,w
                        SUBLW   '9'
                        BTFSS   STATUS,C
                        GOTO    ConvertDialCharToDigitErr

                        MOVLW   '0'
                        SUBWF   temp,w
                        BTFSC   STATUS,Z
                        MOVLW   D'10'
                        BCF     STATUS,Z
                        RETURN
ConvertDialCharToDigitErr:
                        BSF     STATUS,Z
                        RETLW   0x00            ; return 0x00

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

;--------------------------------------------------------------------
                END
