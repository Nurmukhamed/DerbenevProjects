; Date: 2010-0726a
;----------------------- Project 'SHD Project' --------------------------
; Status: in progress

#define TEST_MODE	0
#define TEST_MODE1	0	; for timing

#define CLOCK   D'11059200'      ; 11.0592MHz
#define PIC18F452   1
#define	_EEi_Size		0x0100

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '1'
#define VERSION_STRING04        '0'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '1'
#define VERSION_STRING07        '2'
#define VERSION_STRING08        '0'
#define VERSION_STRING09        '3'
#define VERSION_STRING10        'a'


#if PIC18F452
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#define SIZEOF_WORD     2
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
        CONFIG  CCP2MUX=ON	; enable (RC1)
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

                BRA	IntHandle         ;go to high priority interrupt routine

;******************************************************************************
;Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                ORG     0x0018

		BRA	IntHandleLow

;******************************************************************************
;High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

IntHandle:

; the following three lines needed when used priority interrupts
                        MOVFF   STATUS,Int_KeepSTATUS   ; save STATUS register
                        MOVFF   WREG,Int_KeepWREG       ; save working register
                        MOVFF   BSR,Int_KeepBSR         ; save BSR register

                        MOVFF   PCLATU,Int_KeepPCLATU
                        MOVFF   PCLATH,Int_KeepPCLATH

                        MOVFF   FSR2H,Int_KeepFSR2H     ; save FSR2
                        MOVFF   FSR2L,Int_KeepFSR2L     ;

                        MOVFF   LATC,Int_KeepLATC
                        MOVFF   LATE,Int_KeepLATE
                        MOVFF   LATB,Int_KeepLATB
                        MOVFF   TRISB,Int_KeepTRISB
                        MOVFF   TRISC,Int_KeepTRISC
                        MOVFF   TRISE,Int_KeepTRISE
                        MOVFF   TBLPTRH,Int_KeepTBLPTRH
                        MOVFF   TBLPTRL,Int_KeepTBLPTRL
                        MOVFF   TABLAT,Int_KeepTABLAT

                        CLRF    PCLATU

; select RAM bank 0 for handling routines
                        MOVLB   0x00

; check if we have RX interrupts enabled
                        BTFSC   PIE1,RCIE
                        GOTO    RX_IntHandle
IntHandle01C:
#if 0
; check if we have TX interrupts enabled
                        BTFSC   PIE1,TXIE
                        GOTO    TX_IntHandle
IntHandle01D:
#endif
; Restore registers
                        MOVFF   Int_KeepTABLAT,TABLAT
                        MOVFF   Int_KeepTBLPTRL,TBLPTRL
                        MOVFF   Int_KeepTBLPTRH,TBLPTRH

                        MOVFF   Int_KeepTRISE,TRISE
                        MOVFF   Int_KeepTRISC,TRISC
                        MOVFF   Int_KeepTRISB,TRISB
                        MOVFF   Int_KeepLATE,LATB
                        MOVFF   Int_KeepLATE,LATE
                        MOVFF   Int_KeepLATC,LATC

                        MOVFF   Int_KeepFSR2L,FSR2L     ; restore FSR
                        MOVFF   Int_KeepFSR2H,FSR2H

                        MOVFF   Int_KeepPCLATH,PCLATH
                        MOVFF   Int_KeepPCLATU,PCLATU

                        MOVFF   Int_KeepBSR,BSR         ; restore BSR register
                        MOVFF   Int_KeepWREG,WREG       ; restore working register
                        MOVFF   Int_KeepSTATUS,STATUS   ; restore STATUS register
                        RETFIE

;       *** high priority interrupt code goes here ***


	                retfie  FAST

;--------------------------------------------------------------------
IntHandleLow:
                        MOVLW   _UnexpectedInt0x18
                        GOTO    CriticalErrorHalt


;--------------------------------------------------------------------
#include        "serial.asm"
#include        "status_led.asm"
#include	"led7seg.asm"
#include	"eei452.asm"
#include	"eei_map.asm"
#include	"eei_proc.asm"
#include	"refresh.asm"
#include	"but1p18.asm"
#include        "cmd_rdr.asm"
#include        "cmd_parser.asm"
#include        "cmd_pout.asm"
#include	"timeout.asm"
#include	"bcd_msc.asm"
#include	"bin2bcd1.asm"
#include	"bcd2bin.asm"
                  
;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit
	                        CALL    IntEE_Init
				CALL 	PowerupDelay

				CLRF	REG_DD6

			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

;MainMenu:
				CALL	AlarmSoundOff
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready
		                CALL    MainProcessInit

				CALL	LED_RefreshInit
				CALL	SetPowerupScreen
				CALL	DisplayPowerupScreen

		                CALL    InitSerial_9600
				CALL	TerminalProcessInit

				CALL	EnableInterrupts

#if 0
;	CALL	InitWithDefaults

	CALL	ClearE_Timing

	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing

	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing

	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing

	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing

	CALL	IncE_Timing

	MOVLW	0x04
	MOVWF	Hours
	MOVLW	0x10
	MOVWF	Minutes

	CALL	CalculateE_Time
Loop111:
	CALL	IncCasTime

	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	ClearE_Timing
	MOVLW	0x01
	CALL	WriteEE_ProcessNumber
	MOVLW	0x0A
	CALL	WriteEE_ProcessNumber
	MOVLW	0x02
	CALL	WriteEE_ProcessNumber
	BRA	Loop111

	MOVLW	0x00
	CALL	WriteEE_ProcessNumber
	CALL	ReadEE_ProcessNumber

	CALL	IncCasTime

	MOVLW	0x0A
	CALL	WriteEE_ProcessNumber
	MOVLW	0x0A
	CALL	WriteEE_ProcessNumber
	CALL	ReadEE_ProcessNumber

	MOVLW	0x01
	CALL	WriteEE_ProcessNumber
	CALL	ReadEE_ProcessNumber

	MOVLW	0x0B
	CALL	WriteEE_ProcessNumber
	CALL	ReadEE_ProcessNumber

	MOVLW	0x02
	CALL	WriteEE_ProcessNumber
	CALL	ReadEE_ProcessNumber
	BRA	Loop111
;	CALL	ClearE_Timing
Loop0:
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing

	CALL	ClearE_Timing

	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing
	CALL	IncE_Timing

	BRA	Loop0
#endif

;	CALL	AlarmSoundOn
;	CALL	SetScreenAutoMode

;				CALL	ClearScreen
;				CALL	RestoreDD8_OutputMode

;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT
				CALL	CheckVentilationSensor
				BNZ	VentilationFailure

				CALL	ReadSensorsUpdateLEDs
	        	        CALL    ProcessStatusLED
				CALL	LED_Refresh
				CALL	TerminalProcess
	    		        CALL    MainProcess
	                	GOTO    MainLoop

;--------------------------------------------------------------------
VentilationFailure:
				CALL	EmergencyOff
				MOVLW	_VentilationFailureError
				MOVWF	ErrorCode
				CALL	DisplayErrorCode

				CALL	SetStatusLED_To_Alarm
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

_VentilationAlarmTiming		EQU	0x01FF
				MOVLW	HIGH _VentilationAlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _VentilationAlarmTiming
				MOVWF	ADC_CounterL

VentilationFailureLoop:
				CALL	CheckVentilationSensor
				BZ	VentilationFailureRet


				DECF	ADC_CounterL,f
				MOVLW	0xFF
				SUBWF	ADC_CounterL,w
				BTFSC	STATUS,Z
				DECF	ADC_CounterH,f
				MOVF	ADC_CounterL,w
				IORWF	ADC_CounterH,w
				BNZ	VentilationFailureLoop01

				MOVLW	HIGH _VentilationAlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _VentilationAlarmTiming
				MOVWF	ADC_CounterL

				BTG	ClockFlag,_Alarm
				BTFSS	ClockFlag,_Alarm
				CALL	AlarmSoundOn
				BTFSC	ClockFlag,_Alarm
				CALL	AlarmSoundOff
VentilationFailureLoop01:


				CALL	LED_Refresh
				CALL	ProcessStatusLED

				GOTO	VentilationFailureLoop
VentilationFailureRet:
				CALL	AlarmSoundOff
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

; need system restart after this failure!!!
				RESET
;		CLRF	INTCON
;		GOTO	0x0000
;				RETURN

;--------------------------------------------------------------------
ReadSensorsUpdateLEDs:
				DECFSZ	SkipCounter,f
				RETURN
;
;;				CALL	ReadREG_DD8
;;				MOVWF	temp
; sensor "LOW level" (min) - not displayed

#if 1
; update sensors according to memory
				CALL	GetE_ReservoirLevel
				MOVWF	temp

				MOVLW	D'25'
				SUBWF	temp,w
				BCF	REG_DD6,_DD6_3_LED_LevelMin	; SALT level
				BTFSC	STATUS,C
				BSF	REG_DD6,_DD6_3_LED_LevelMin

				MOVLW	D'100'
				SUBWF	temp,w
				BCF	REG_DD6,_DD6_4_LED_LevelSalt	; UPPER level (100%)
				BTFSC	STATUS,C
				BSF	REG_DD6,_DD6_4_LED_LevelSalt

				MOVLW	0xFF
				SUBWF	temp,w
				BCF	REG_DD6,_DD6_5_LED_LevelMax	; MAX level (Overflow)
				BTFSC	STATUS,Z
				BSF	REG_DD6,_DD6_5_LED_LevelMax
				CALL	UpdateREG_DD6
#else
; update sensors according to real sensor contacts
; sensor "SALT level"
				BSF	REG_DD6,_DD6_3_LED_LevelMin
				BTFSC	temp,_DD8_4_E_SaltLevel
;				BTFSC	temp,_DD8_3_E_LowerLevel
				BCF	REG_DD6,_DD6_3_LED_LevelMin

; sensor "Upper level"
				BSF	REG_DD6,_DD6_4_LED_LevelSalt
				BTFSC	temp,_DD8_5_E_UpperLevel
				BCF	REG_DD6,_DD6_4_LED_LevelSalt
				
; sensor "Max" (overflow)
				BSF	REG_DD6,_DD6_5_LED_LevelMax
				BTFSC	temp,_DD8_6_E_Overflow
				BCF	REG_DD6,_DD6_5_LED_LevelMax
				CALL	UpdateREG_DD6
#endif
				

				RETURN

;--------------------------------------------------------------------
MainProcessInit:
				MOVLW	_MainInitState
				GOTO	SetMainProcessState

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
                                MOVLW   LOW MainProcessBranchTable		;
                                ADDWF   MainProcessOffsetL,f       		;
                                MOVLW   HIGH MainProcessBranchTable
                                ADDWFC  MainProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    MainProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessBranchTable:
_MainInitState                  EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 0
                                GOTO    MainInitState                            
_MainReadyState                 EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainReadyState                           
_MainManualState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 11
				GOTO	MainManualState
_MainAlarmState			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 12
				GOTO	MainAlarmState
_MainOFF_State			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 13
				GOTO	MainOFF_State
MainProcessBranchTableEnd       EQU     $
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
MainInitState:
; initialize 'new' status
				CLRF	NewStatus

				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

	                        CALL    InitModeButton
				CLRF	ButtonFlag

; read process status from EEPROM an go to the specified state
				CALL	ReadEE_ProcessNumber
				MOVWF	ProcessNumberTemp
;--------------------------------------------------------------------
				CALL	MainReadyStateInit
				BRA	MainInitStateRet
MainInitStateRet:
				RETURN

;--------------------------------------------------------------------
MainReadyStateInit:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

MainReadyStateInitRet:
				RETURN
;--------------------------------------------------------------------
MainReadyState:							; #1
MainReadyStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualStateInit:
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

                                MOVLW   _MainManualState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

;				CALL	SetScreenStateNumber
				CALL	SetScreenManualMode
				CALL	ManualModeLED_On
				RETURN
;--------------------------------------------------------------------
MainManualState:						; #11==0x0B
				CALL	SetScreenManualMode
MainManualStateRet:
				RETURN

;--------------------------------------------------------------------
MainAlarmStateInit:

				MOVLW	(1<<5)|(1<<4)|(1<<3)
				MOVWF	LED_EnableFlashFlags

				CALL	ManualModeLED_Off

				MOVLW	_MainAlarmState
                                CALL    SetMainProcessState

				CALL	SetAlarmScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainAlarmState:
				CALL	CheckModeButton
; check Start button
				BTFSS	ModeButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAlarmState00
; check flag (first entry)
				BTFSC	ButtonFlag,_NotModeButton
				BRA	MainAlarmState00c
				BSF	ButtonFlag,_NotModeButton
; $$$
				BRA	MainAlarmState00c
;				BRA	MainAlarmStateRet
MainAlarmState00:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainAlarmState00c
MainAlarmState00c:
;--------------------------------------------------------------------
;				CALL	MainCheck_0x0D_CMD
;				BZ	MainAlarmStateRet
;--------------------------------------------------------------------

MainAlarmStateRet:
				RETURN

;--------------------------------------------------------------------
MainOFF_StateInit:
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenToOFF
				CALL	ManualModeLED_Off

		                CALL    SetStatusLED_To_Off

                                MOVLW   _MainOFF_State
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainOFF_State:
MainOFF_StateRet:
				RETURN

;--------------------------------------------------------------------
TerminalProcessInit:
				CALL	FlushSerial

				MOVLW	_TerminalInitState
				GOTO	SetTerminalProcessState

;--------------------------------------------------------------------
TerminalProcess:
	                        MOVF    TerminalProcessState,w

                                MOVLW   _NumberOfTerminalProcessStates
                                SUBWF   TerminalProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    TerminalBranchError                ; C=0 if (-)
                                MOVF    TerminalProcessState,w
                                MOVWF   TerminalProcessOffsetL
                                CLRF    TerminalProcessOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    TerminalProcessOffsetL,f
                                RLCF    TerminalProcessOffsetH,f
                                RLCF    TerminalProcessOffsetL,f
                                RLCF    TerminalProcessOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW TerminalBranchTable            ;
                                ADDWF   TerminalProcessOffsetL,f             ;
                                MOVLW   HIGH TerminalBranchTable
                                ADDWFC  TerminalProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    TerminalProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
TerminalBranchTable:
_TerminalInitState              EQU     ($-TerminalBranchTable)/_NEXT_CMD  ; 00
                                GOTO    TerminalInitState
_TerminalGetCommandState        EQU     ($-TerminalBranchTable)/_NEXT_CMD  ; 01
                                GOTO    TerminalGetCommandState
TerminalBranchTableEnd         	EQU     $
_NumberOfTerminalProcessStates  EQU     (TerminalBranchTableEnd-TerminalBranchTable)/_NEXT_CMD
TerminalBranchError:               
; System error
                                MOVLW   _TerminalBranchError       ; error code
                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetTerminalProcessState:
                                MOVWF   TerminalProcessState
                                RETURN

;--------------------------------------------------------------------
TerminalInitState:
				CALL	CMD_ReaderInit
		   		MOVLW	_TerminalGetCommandState
				GOTO	SetTerminalProcessState
				
;--------------------------------------------------------------------
TerminalGetCommandState:
                		CALL    RX_TX

                        	CALL    RX_QueueStatusEmpty
                        	BZ      TerminalGetCommandState01t       ; empty queue
; we have data received
                        	CALL    GetByteFromRX_Queue
;		CALL	SetScreenToHex
                		CALL    CMD_ReaderProc
                		BZ      TerminalGetCommandState01n
                        	BRA     TerminalGetCommandState_Ret
; <CR> detected, new prompt
TerminalGetCommandState01n:
				CALL	SendTerminalPromptToSerial
                        	BRA     TerminalGetCommandState_Ret
TerminalGetCommandState01t:
                        	BRA     TerminalGetCommandState_Ret

TerminalGetCommandState_Ret:
				RETURN

;--------------------------------------------------------------------
SendTerminalPromptToSerial:
                        	MOVLW   HIGH    LocalPromptMessage
                        	MOVWF   TBLPTRH
                        	MOVLW   LOW     LocalPromptMessage
                        	MOVWF   TBLPTRL
                        	GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
; Set screen to "    "
ClearScreen:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
SetPowerupScreen:
                                CALL    GetSym_Minus
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "OFF"
SetScreenToOFF:
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "Emm", whre nn=MainProcessState, mm=ErrorCode
SetAlarmScreenStateNumber:
				MOVLW	0x0E
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
; show ErrorCode
				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1

				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
CriticalErrorReboot:
CriticalErrorHalt:
				MOVWF	ErrorCode
;				MOVF	ErrorCode,w
				CALL	DisplayErrorCode

				CALL	SetStatusLED_To_Alarm
				CALL	EmergencyOff

; read current error code
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_LAST_ERROR
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_LAST_ERROR
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        SUBWF   ErrorCode,w
	                        BZ      CriticalErrorHalt01     ; do not write if that error code is already written
; write ErrorCode to EEPROM
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_LAST_ERROR
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_LAST_ERROR
	                        MOVWF   iEE_AddressL
	
        	                MOVF    ErrorCode,w
	                        CALL    IntEE_Write
CriticalErrorHalt01:


; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	InitStopButton

_AlarmTiming			EQU	0x03FF
				MOVLW	HIGH _AlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _AlarmTiming
				MOVWF	ADC_CounterL

				CLRF	TempCounter
				BCF	ClockFlag,_Alarm
CriticalErrorHaltLoop:
				CALL	ReadSensorsUpdateLEDs
				CALL	LED_Refresh
				CALL	ProcessStatusLED

				CALL	CheckStopButton
; check Stop button
				BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop
; check flag (first entry)


				DECF	ADC_CounterL,f
				MOVLW	0xFF
				SUBWF	ADC_CounterL,w
				BTFSC	STATUS,Z
				DECF	ADC_CounterH,f
				MOVF	ADC_CounterL,w
				IORWF	ADC_CounterH,w
				BNZ	CriticalErrorHaltLoop01

				MOVLW	HIGH _AlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _AlarmTiming
				MOVWF	ADC_CounterL

				BTG	ClockFlag,_Alarm
				BTFSS	ClockFlag,_Alarm
				CALL	AlarmSoundOn
				BTFSC	ClockFlag,_Alarm
				CALL	AlarmSoundOff
CriticalErrorHaltLoop01:
				GOTO	CriticalErrorHaltLoop
; STOP button pressed, waiting for its release
CriticalErrorHaltLoopStop:
				CALL	AlarmSoundOff
; disable LED flashing
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags
CriticalErrorHaltLoopStop01:
				CALL	ReadSensorsUpdateLEDs
				CALL	LED_Refresh
				CALL	ProcessStatusLED
				CALL	CheckStopButton
; check Stop button
				BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01

				RESET

;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCode:
;				MOVWF	ErrorCode
; display error code
				MOVLW	0x0E
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit5
				CALL	GetSym_r
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				CALL	GetSym_Space
                                MOVWF   LED_Digit2

				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
				RETURN

;--------------------------------------------------------------------
_PowerupDelayTiming		EQU	0xFFFF
DisplayPowerupScreen:
				MOVLW	HIGH _PowerupDelayTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW  _PowerupDelayTiming
				MOVWF	ADC_CounterL

DisplayPowerupScreenLoop:
				CALL	LED_Refresh

				DECF	ADC_CounterL,f
				MOVLW	0xFF
				SUBWF	ADC_CounterL,w
				BTFSC	STATUS,Z
				DECF	ADC_CounterH,f
				MOVF	ADC_CounterL,w
				IORWF	ADC_CounterH,w
				BNZ	DisplayPowerupScreenLoop
				CALL	ClearScreen
				RETURN

;--------------------------------------------------------------------
AlarmSoundOn:
; initialize HW PWM
; set duty cycle to 50%
				MOVLW	(1<<T2CKPS1)
				MOVWF	T2CON

; set period
				CLRF	CCP2CON
				MOVLW	(1<<CCP1M3)|(1<<CCP1M2)
				MOVWF	CCP2CON

				MOVLW	0x7F
				MOVWF	PR2

; set period
				MOVLW	0x3F
				MOVWF	CCPR2L
; enable TMR2 for PWM
				BSF	T2CON,TMR2ON
				RETURN

;--------------------------------------------------------------------
AlarmSoundOff:
				CLRF	CCP2CON
				BCF	T2CON,TMR2ON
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

                        BZ      ParseParamDecimal8_Err
                        MOVWF   temp
; check range
                        MOVLW   D'9'+1
                        SUBWF   temp,w
                        BNC     ParseParamDecimal8_Nxt      ; temp<10 (0..9)
; range error
                        BRA     ParseParamDecimal8_Err
ParseParamDecimal8_Nxt:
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
                        BC      ParseParamDecimal8_Overflow
; OK
                        BCF     STATUS,Z
                        RETLW   0x00
ParseParamDecimal8_Overflow:
                        MOVLW   _ParseParamDecimal8_Overflow
                        GOTO    CriticalErrorReboot
; clear result on error
                        CLRF    Digit8
                        BRA     ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
ParseParamDecimal8_Err:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit16H, Digit16L
; mod: H_temp, L_temp
ParseParamDecimal16:
                        CALL    ConvertCharToDigit
                        BZ      ParseParamDecimal16_Err
                        MOVWF   temp
; check range
                        MOVLW   D'9'+1
                        SUBWF   temp,w
                        BNC     ParseParamDecimal16_Nxt      ; temp<10 (0..9)
; range error
                        BRA     ParseParamDecimal16_Err
ParseParamDecimal16_Nxt:
			MOVF	Digit16H,w
			MOVWF	H_temp
			MOVF	Digit16L,w
			MOVWF	L_temp
; Param*=D'10' (*8+2)
			BCF	STATUS,C	; *2
			RLCF	Digit16L,f
			RLCF	Digit16H,f
			BC	ParseParamDecimal16_Overflow
			BCF	STATUS,C	; *2
			RLCF	Digit16L,f
			RLCF	Digit16H,f
			BC	ParseParamDecimal16_Overflow
			BCF	STATUS,C	; *2
			RLCF	Digit16L,f
			RLCF	Digit16H,f
			BC	ParseParamDecimal16_Overflow
; +[2]
                        MOVF    L_temp,w
			ADDWF	Digit16L,f
			MOVF	H_temp,w
                        ADDWFC  Digit16H,f

                        MOVF    L_temp,w
			ADDWF	Digit16L,f
			MOVF	H_temp,w
                        ADDWFC  Digit16H,f
; + digit
                        MOVF    temp,w
			ADDWF	Digit16L,f
			MOVLW	0x00
                        ADDWFC  Digit16H,f
; overflow check
                        BC      ParseParamDecimal16_Overflow
; OK
                        BCF     STATUS,Z
                        RETLW   0x00
ParseParamDecimal16_Overflow:
                        MOVLW   _ParseParamDecimal16_Overflow
                        GOTO    CriticalErrorReboot
; clear result on error
                        CLRF    Digit16H
			CLRF	Digit16L
                        BRA     ParseParamDecimal16_Err
; incorrect parameter value (not decimal digit)
ParseParamDecimal16_Err:
                        BSF     STATUS,Z
                        RETLW   0x00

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
VersionMessage:
                        DB      CR,LF
                        DB      'C','o'
                        DB      'n','t'
                        DB      'r','o'
                        DB      'l',' '
                        DB      'U','n'
                        DB      'i','t'
                        DB      ' ','('
                        DB      'C','U'
                        DB      ')',' '
                        DB      'V','e'
                        DB      'r','.'
                        DB      VERSION_STRING01,VERSION_STRING02
                        DB      VERSION_STRING03,VERSION_STRING04
                        DB      VERSION_STRING05,VERSION_STRING06
                        DB      VERSION_STRING07,VERSION_STRING08
                        DB      VERSION_STRING09,VERSION_STRING10
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
TerminalOkMessage:
                        DB      CR,LF
                        DB      'O','k'
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
;TerminalErrorMessage:
;                        DB      CR,LF
;                        DB      'E','r'
;                        DB      'r','o'
;                        DB      'r',CR
;                        DB      LF,0x00
;
;--------------------------------------------------------------------
; "<CR><LF>CU> "
LocalPromptMessage:
                        DB      CR,LF
                        DB      'C','U'
                        DB      '>',' '
                        DB      0x00,0x00

;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DATA    "CU Device command list: "
                        DB      CR,LF
                        DATA    "VER              - version information  "
                        DB      CR,LF
                        DATA    "SET {parameter}={value} - assign the value to the specified parameter "
                        DB      CR,LF
                        DATA    "SHOW {parameter} - shows value of the specified parameter "
                        DB      CR,LF
                        DATA    "SHOW_SENSORS     - displays sensors "
                        DB      CR,LF
                        DATA    "STATUS           - displays system state  "
                        DB      CR,LF
                        DATA    "ERR              - displays ErrorCode (if STATUS=0x0C)"
                        DB      CR,LF
                        DATA    "REBOOT           - restarts the system  "
                        DB      CR,LF
                        DATA    "Parameters: "
                        DB      CR,LF
                        DATA    "Status - new state (to change to) [WRITE ONLY]"
                        DB      CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
DisableInterrupts:
                        BCF     INTCON,PEIE     ; disable peripheral interrupts
                        BCF     INTCON,GIEH
                        BTFSC   INTCON,GIEH
                        BRA     DisableInterrupts
; clear flag
                        BCF     Flag,_InterruptsEnabled
                        RETURN

#if 0
;--------------------------------------------------------------------
; disable interrupts if Flag,_InterruptsEnabled is cleared
TDisableInterrupts:
                        BTFSS   Flag,_InterruptsEnabled
                        BCF     INTCON,GIEH
                        RETURN
#endif

;--------------------------------------------------------------------
EnableInterrupts:
                        BSF     INTCON,PEIE     ; enable peripheral interrupts
                        BSF     INTCON,GIEH
; set flag
                        BSF     Flag,_InterruptsEnabled
                        RETURN

;--------------------------------------------------------------------
EmergencyOff:
				RETURN

;--------------------------------------------------------------------
TerminalShowSensorsCommand:
				CALL	CMD_DisplayCRLF
				MOVLW	'0'
				CALL	CMD_ReaderSendChar
				MOVLW	'x'
				CALL	CMD_ReaderSendChar
				CALL	ReadREG_DD7
				CALL	CMD_DisplayHexValue
				CALL	ReadREG_DD8
				CALL	CMD_DisplayHexValue
				MOVF	REG_DD6,w
				CALL	CMD_DisplayHexValue
				RETURN
;--------------------------------------------------------------------
TerminalShowErrCodeCommand:
				CALL	CMD_DisplayCRLF
				MOVLW	'0'
				CALL	CMD_ReaderSendChar
				MOVLW	'x'
				CALL	CMD_ReaderSendChar
				MOVF	ErrorCode,w
				CALL	CMD_DisplayHexValue
				RETURN
;--------------------------------------------------------------------
TerminalStatusCommand:
				CALL	CMD_DisplayCRLF
				MOVLW	'0'
				CALL	CMD_ReaderSendChar
				MOVLW	'x'
				CALL	CMD_ReaderSendChar
;				MOVF	NewStatus,w
				MOVF	MainProcessState,w
				CALL	CMD_DisplayHexValue
				RETURN

;--------------------------------------------------------------------
TerminalShowEEPROM_Command:
				MOVLW	0x00
	                        MOVWF   iEE_AddressL
TerminalShowEEPROM_Command00:
				MOVF	iEE_AddressL,w
				ANDLW	0x0F
				BNZ	TerminalShowEEPROM_Command01
				CALL	CMD_DisplayCRLF
				MOVF	iEE_AddressL,w
				CALL	CMD_DisplayHexValue
				MOVLW	':'
				CALL	CMD_ReaderSendChar
				MOVLW	' '
				CALL	CMD_ReaderSendChar
				CALL	CMD_FlushOut
TerminalShowEEPROM_Command01:
	                        CALL    IntEE_Read
				MOVF	EE_Data,w
				CALL	CMD_DisplayHexValue
				MOVLW	' '
				CALL	CMD_ReaderSendChar
				CALL	CMD_FlushOut

	                        CALL    IncIntEE_Address
				MOVF	iEE_AddressL,w
				BNZ	TerminalShowEEPROM_Command00

				RETURN

;--------------------------------------------------------------------
; Flush SERIAL buffers
FlushSerial:
	                CALL    RX_TX
	                CALL    RX_QueueStatusEmpty
	                BZ      FlushSerial_f ; still no data from SERIAL
	                CALL    GetByteFromRX_Queue
			BRA	FlushSerial
FlushSerial_f:
	                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
VerifyIntEE_Checksum:
;                        CALL    IntEE_Init
                        MOVLW   HIGH    _EEi_Checksum
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_Checksum
                        MOVWF   iEE_AddressL

                        CALL    IntEE_Read
                        SUBLW   HIGH    _EEi_ChecksumValue
                        BNZ     VerifyIntEE_ChecksumErr

                        CALL    IncIntEE_Address

                        CALL    IntEE_Read
                        SUBLW   LOW     _EEi_ChecksumValue
                        BNZ     VerifyIntEE_ChecksumErr
;VerifyEE_ChecksumOk:
                        BSF     STATUS,Z
                        RETLW   0x00
VerifyIntEE_ChecksumErr:
                        BCF     STATUS,Z
                        RETLW   0xFF

;--------------------------------------------------------------------
ManualModeLED_On:
				BSF	LATE,_PE_LED_ManualMode
				RETURN
;--------------------------------------------------------------------
ManualModeLED_Off:
				BCF	LATE,_PE_LED_ManualMode
				RETURN

;--------------------------------------------------------------------
ActivateSegmentH_at0:
				MOVF	LED_Digit0,w
				CALL	ActivateSegmentH
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
SetDefaultsHard:
;	                        CALL    IntEE_Init

	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
				MOVLW	D'4'			; default
	                        CALL    IntEE_Write

	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
				MOVLW	D'0'			; default
	                        CALL    IntEE_Write

	                        MOVLW   HIGH    _EEi_MAX_CAS_TIME
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MAX_CAS_TIME
	                        MOVWF   iEE_AddressL
				MOVLW	HIGH _Default_MaxCasTime ; default
	                        CALL    IntEE_Write
                                CALL    IncIntEE_Address
				MOVLW	LOW _Default_MaxCasTime ; default
	                        CALL    IntEE_Write

; write valid EEPROM signature
;	                        CALL    IntEE_Init

; write default EEPROM parameters
				CALL	InitWithDefaults

	                        MOVLW   HIGH    _EEi_Checksum
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_Checksum
	                        MOVWF   iEE_AddressL

	                        MOVLW   HIGH    _EEi_ChecksumValue
	                        CALL    IntEE_Write
	                        CALL    IncIntEE_Address
	                        MOVLW   LOW     _EEi_ChecksumValue
	                        CALL    IntEE_Write
; set default process state
				MOVLW	_MainInitState
				CALL	WriteEE_ProcessNumber

;	                       CALL    IncIntEE_Address
				RETURN

;--------------------------------------------------------------------
PowerupDelay:
				MOVLW	0xFF
PowerupDelayLoop:
				NOP
				NOP
				NOP
				NOP
				NOP
				DECF	WREG,W
				BTFSS	STATUS,Z
				BRA	PowerupDelayLoop

;--------------------------------------------------------------------
PoweronInit:
; initialize ports
; disable PWMs
				CLRF	CCP1CON
				CLRF	CCP2CON

; configure PORTA as digital pins
				MOVLW   (1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
		                MOVWF   ADCON1

; PORTA
		                CLRF    LATA
		                MOVLW   _Init_A
		                MOVWF   TRISA
; PORTB                         
  	                        CLRF    LATB
		                MOVLW   _Init_B
		                MOVWF   TRISB
; PORTC
		                CLRF    LATC
		                MOVLW   _Init_C
		                MOVWF   TRISC
; PORTD
		                CLRF    LATD
		                MOVLW   _Init_D
		                MOVWF   TRISD
; PORTE
		                CLRF    LATE
		                MOVLW   _Init_E
		                MOVWF   TRISE
		                RETURN

;--------------------------------------------------------------------
		                END
