; Date: 2010-0119a
;----------------------- Project 'T\WaterCL-CU' --------------------------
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
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '1'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '9'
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
#include    "cu_const.asm"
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
#include        "hw_ports.asm"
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
_MainGettingSolToSaltState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 2
				GOTO	MainGettingSolToSaltState
_MainGettingSolK4_OpenState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 3
				GOTO	MainGettingSolK4_OpenState
_MainGettingSolK4_ClosedT_State	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 4
				GOTO	MainGettingSolK4_ClosedT_State		; 	closed on timeout
_MainGettingSolK4_ClosedState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 5
				GOTO	MainGettingSolK4_ClosedState
_MainAddWaterToFullState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 6
				GOTO	MainAddWaterToFullState
_MainAddWaterCompletedState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 7
				GOTO	MainAddWaterCompletedState
_MainE_ProcessingState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 8
				GOTO	MainE_ProcessingState
_MainProductReadyState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 9
				GOTO	MainProductReadyState
_MainProductFlowOutState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 10
				GOTO	MainProductFlowOutState
_MainManualState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 11
				GOTO	MainManualState
_MainAlarmState			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 12
				GOTO	MainAlarmState
_MainOFF_State			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 13
				GOTO	MainOFF_State
_MainCorrectionE_HHMM_State	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 14
				GOTO	MainCorrectionE_HHMM_State
_MainE_ManualProcessingState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 15
				GOTO	MainE_ManualProcessingState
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

	                        CALL    InitStartButton
	                        CALL    InitStopButton
	                        CALL    InitManualButton
	                        CALL    InitK6_Button
	                        CALL    InitK5_Button
	                        CALL    InitK4_Button
				CLRF	ButtonFlag

; read process status from EEPROM an go to the specified state
				CALL	ReadEE_ProcessNumber
				MOVWF	ProcessNumberTemp
;--------------------------------------------------------------------
				MOVLW	_MainInitState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState001
; _MainInitState
				CALL	MainReadyStateInit
				BRA	MainInitStateRet
MainInitState001:
;--------------------------------------------------------------------
				MOVLW	_MainReadyState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState002
; _MainReadyState
				CALL	MainReadyStateInit
				BRA	MainInitStateRet
MainInitState002:
;--------------------------------------------------------------------
				MOVLW	_MainGettingSolToSaltState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState003
; _MainGettingSolToSaltState
				CALL	MainGettingSolToSaltStateInit
				BRA	MainInitStateRet
MainInitState003:
;--------------------------------------------------------------------
				MOVLW	_MainGettingSolK4_OpenState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState004
; _MainGettingSolK4_OpenState
				CALL	MainGettingSolK4_OpenStateInit
				BRA	MainInitStateRet
MainInitState004:
;--------------------------------------------------------------------
				MOVLW	_MainGettingSolK4_ClosedT_State
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState005
; _MainGettingSolK4_ClosedT_State
				CALL	MainGettingSolK4_ClosedT_StateI
				BRA	MainInitStateRet
MainInitState005:
;--------------------------------------------------------------------
				MOVLW	_MainGettingSolK4_ClosedState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState007
; _MainGettingSolK4_ClosedState
				CALL	MainGettingSolK4_ClosedStateI
				BRA	MainInitStateRet
MainInitState007:
;--------------------------------------------------------------------
				MOVLW	_MainAddWaterToFullState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState008
; _MainAddWaterToFullState
				CALL	MainAddWaterToFullStateInit
				BRA	MainInitStateRet
MainInitState008:
;--------------------------------------------------------------------
				MOVLW	_MainAddWaterCompletedState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState009
; _MainAddWaterCompletedState
				CALL	MainAddWaterCompletedStateInit
				BRA	MainInitStateRet
MainInitState009:
;--------------------------------------------------------------------
				MOVLW	_MainE_ProcessingState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState010
; _MainE_ProcessingState
				CALL	MainE_ProcessingStateInitC
				BRA	MainInitStateRet
MainInitState010:
;--------------------------------------------------------------------
				MOVLW	_MainProductReadyState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState011
; _MainProductReadyState
				CALL	MainProductReadyStateInit
				BRA	MainInitStateRet
MainInitState011:
;--------------------------------------------------------------------
				MOVLW	_MainProductFlowOutState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState012
; _MainProductFlowOutState
				CALL	MainProductFlowOutStateInit
				BRA	MainInitStateRet
MainInitState012:
;--------------------------------------------------------------------
				MOVLW	_MainManualState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState013
; _MainManualState
				CALL	MainManualStateInit
				BRA	MainInitStateRet
MainInitState013:
;--------------------------------------------------------------------
				MOVLW	_MainAlarmState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState014
; _MainAlarmState
				CALL	MainReadyStateInit	; !!!
				BRA	MainInitStateRet
MainInitState014:
;--------------------------------------------------------------------
				MOVLW	_MainOFF_State
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState015
; _MainOFF_State
				CALL	MainOFF_StateInit
				BRA	MainInitStateRet
MainInitState015:
;--------------------------------------------------------------------
				MOVLW	_MainCorrectionE_HHMM_State
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState016
; _MainCorrectionE_HHMM_State
				CALL	MainReadyStateInit	; !!!
				BRA	MainInitStateRet
MainInitState016:
;--------------------------------------------------------------------
				MOVLW	_MainE_ManualProcessingState
				SUBWF	ProcessNumberTemp,w
				BNZ	MainInitState017
; _MainE_ManualProcessingState
				CALL	MainE_ManualProcessingStateInitC
				BRA	MainInitStateRet
MainInitState017:
; unexpected condition
				MOVLW	_MainInitState
				CALL	WriteEE_ProcessNumber

#if 0
; $$$ delete later
	MOVLW	0x00
	MOVWF	iEE_AddressH
	MOVLW	0x05
	MOVWF	iEE_AddressL
	MOVF	ProcessNumberTemp,w
	CALL	IntEE_Write
#endif
				MOVLW	_EE_ProcessNumberOutOfRange
				GOTO	CriticalErrorHalt
MainInitStateRet:
				RETURN

;--------------------------------------------------------------------
MainReadyStateInit:
				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

; check
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainReadyStateInit01
; <=D'1'
; E tank is empty
				BSF	Flag,_E_EnableStart

				CALL	CheckCasTime
				BZ	MainReadyStateInit01r
				MOVLW	_CU_E_CAS_TIME_Reached
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainReadyStateInitRet
MainReadyStateInit01r:
				CALL	SetStatusLED_To_Ready

				MOVLW	_MainReadyState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

;				CALL	SetScreenStateNumber
				CALL	SetScreenAutoMode
				BRA	MainReadyStateInitRet
MainReadyStateInit01:
; E tank is NOT empty
				BSF	Flag,_E_EnableStart	; $$$ modify this !!!
				CALL	MainManualStateInit
				BRA	MainReadyStateInitRet

MainReadyStateInitRet:
				RETURN
;--------------------------------------------------------------------
MainReadyState:							; #1
				CALL	CheckE_ReservoirOverflow
				BNZ	MainReadyState00c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainReadyStateRet
MainReadytState00c:

;				CALL	VerifyE_Sensors
;				BNZ	MainReadyState00S
;				MOVLW	_E_LevelSensorError
;				MOVWF	ErrorCode
;				CALL	MainAlarmStateInit
;				BRA	MainReadyStateRet
;MainReadyState00S:

				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainReadyState00
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainReadyState00c
				BSF	ButtonFlag,_NotStartButton
; $$$
				BRA	MainReadyState00c
;				BRA	MainReadyStateRet
MainReadyState00:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainReadyState00c
MainReadyState00c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainReadyState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainReadyState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainReadyStateRet
MainReadyState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainReadyState01c
MainReadyState01c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check STOP button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainReadyState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainReadyState02c		; next
				BSF	ButtonFlag,_NotStopButton

				CALL	MainOFF_StateInit
				BRA	MainReadyStateRet
MainReadyState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainReadyState02c
MainReadyState02c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x02_CMD
				BZ	MainReadyStateRet
				CALL	MainCheck_0x0D_CMD
				BZ	MainReadyStateRet
MainReadyStateRet:
				RETURN

;--------------------------------------------------------------------
MainGettingSolToSaltStateInit:
				MOVLW	(1<<5)|(1<<4)|(1<<3)
				MOVWF	LED_EnableFlashFlags

				CALL	K5_Off
				CALL	K6_Off
				CALL	K4_On

				CALL	SetWaitSaltLevelTimeout
				CALL	ClearElapsedTime

				MOVLW	_MainGettingSolToSaltState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainGettingSolToSaltState:					; #2
				CALL	CheckE_ReservoirOverflow
				BNZ	MainGettingSolToSaltState0c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainGettingSolToSaltStateRet
MainGettingSolToSaltState0c:

;				CALL	VerifyE_Sensors
;				BNZ	MainGettingSolToSaltState00S
;				MOVLW	_E_LevelSensorError
;				MOVWF	ErrorCode
;				CALL	MainAlarmStateInit
;				BRA	MainGettingSolToSaltStateRet
;MainGettingSolToSaltState00S:
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolToSaltState00
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainGettingSolToSaltState00c
				BSF	ButtonFlag,_NotStartButton
; $$$
#if 0
; for testing only
	MOVLW	_GettingSolToSaltTimeoutError
	MOVWF	ErrorCode
	CALL	MainAlarmStateInit
	BRA	MainGettingSolToSaltStateRet
#endif

				BRA	MainGettingSolToSaltState00c
;				BRA	MainGettingSolToSaltStateRet
MainGettingSolToSaltState00:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainGettingSolToSaltState00c
MainGettingSolToSaltState00c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolToSaltState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainGettingSolToSaltState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainGettingSolToSaltStateRet
MainGettingSolToSaltState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainGettingSolToSaltState01c
MainGettingSolToSaltState01c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check STOP button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolToSaltState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainGettingSolToSaltState02c		; next
				BSF	ButtonFlag,_NotStopButton

				CALL	MainOFF_StateInit
				BRA	MainGettingSolToSaltStateRet
MainGettingSolToSaltState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainGettingSolToSaltState02c
MainGettingSolToSaltState02c:
;--------------------------------------------------------------------
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'25'
				SUBWF	temp,w
				BNC	MainGettingSolToSaltState03
; >=D'25
; signal detected, change state
				CALL	MainGettingSolK4_OpenStateInit
				BRA	MainGettingSolToSaltStateRet
MainGettingSolToSaltState03:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainGettingSolToSaltState04
; timeout
				MOVLW	_GettingSolToSaltTimeoutError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainGettingSolToSaltStateRet
MainGettingSolToSaltState04:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0D_CMD
				BZ	MainGettingSolToSaltStateRet

;--------------------------------------------------------------------
MainGettingSolToSaltStateRet:
				RETURN
;--------------------------------------------------------------------
MainGettingSolK4_OpenStateInit:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetWaitMCU_ToStopWaterTimeout1s
				CALL	ClearElapsedTime
				MOVLW	D'60'
				MOVWF	SecondsCountdown

				MOVLW	_MainGettingSolK4_OpenState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainGettingSolK4_OpenState:					; #3
				CALL	CheckE_ReservoirOverflow
				BNZ	MainGettingSolK4_OpenState00c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainGettingSolK4_OpenStateRet
MainGettingSolK4_OpenState00c:

;				CALL	VerifyE_Sensors
;				BNZ	MainGettingSolK4_OpenState00S
;				MOVLW	_E_LevelSensorError
;				MOVWF	ErrorCode
;				CALL	MainAlarmStateInit
;				BRA	MainReadyStateRet
;MainGettingSolK4_OpenState00S:

; waiting here 1 min for MCU to finish process correctly (change process to MainGettingSolK4_Closed_State)
				CALL	MainCheck_0x05_CMD
				BZ	MainGettingSolK4_OpenState01
; check timeout, alarm condition if so
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainGettingSolK4_OpenState01	; continue waiting
; alarm condition
				CALL	ClearElapsedTime
				DECF	SecondsCountdown,f
				BNZ	MainGettingSolK4_OpenState01

				CALL	K4_Off
				CALL	MainGettingSolK4_ClosedT_StateI
				BRA	MainGettingSolK4_OpenStateRet
MainGettingSolK4_OpenState01:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolK4_OpenState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainGettingSolK4_OpenState02c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainGettingSolK4_OpenStateRet
MainGettingSolK4_OpenState02:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainGettingSolK4_OpenState02c
MainGettingSolK4_OpenState02c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolK4_OpenState03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainGettingSolK4_OpenState03c		; next
				BSF	ButtonFlag,_NotStopButton
; change state
				CALL	MainOFF_StateInit
				BRA	MainGettingSolK4_OpenStateRet
MainGettingSolK4_OpenState03:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainGettingSolK4_OpenState03c
MainGettingSolK4_OpenState03c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0D_CMD
				BZ	MainGettingSolK4_OpenStateRet
; $$$
MainGettingSolK4_OpenStateRet:
				RETURN

;--------------------------------------------------------------------
MainGettingSolK4_ClosedT_StateI:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				MOVLW	_MainGettingSolK4_ClosedT_State
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainGettingSolK4_ClosedT_State:					; #4
				CALL	CheckE_ReservoirOverflow
				BNZ	MainGettingSolK4_ClosedT_S0c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainGettingSolK4_ClosedT_StateR
MainGettingSolK4_ClosedT_S0c:

				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolK4_ClosedT_S01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainGettingSolK4_ClosedT_S01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainGettingSolK4_ClosedT_StateR
MainGettingSolK4_ClosedT_S01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainGettingSolK4_ClosedT_S01c
MainGettingSolK4_ClosedT_S01c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x05_CMD
				BZ	MainGettingSolK4_ClosedT_StateR
				CALL	MainCheck_0x0D_CMD
				BZ	MainGettingSolK4_ClosedT_StateR
MainGettingSolK4_ClosedT_StateR:
				RETURN

;--------------------------------------------------------------------
MainGettingSolK4_ClosedStateI:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	K4_Off
				MOVLW	_MainGettingSolK4_ClosedState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainGettingSolK4_ClosedState:					; #5
				CALL	CheckE_ReservoirOverflow
				BNZ	MainGettingSolK4_ClosedState00c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainGettingSolK4_ClosedStateRet
MainGettingSolK4_ClosedState00c:

				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolK4_ClosedState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainGettingSolK4_ClosedState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainGettingSolK4_ClosedStateRet
MainGettingSolK4_ClosedState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainGettingSolK4_ClosedState01c
MainGettingSolK4_ClosedState01c:
;--------------------------------------------------------------------

				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainGettingSolK4_ClosedState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainGettingSolK4_ClosedState02c		; next
				BSF	ButtonFlag,_NotStopButton
; change state
				CALL	MainOFF_StateInit
				BRA	MainGettingSolK4_ClosedStateRet
MainGettingSolK4_ClosedState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainGettingSolK4_ClosedState02c
MainGettingSolK4_ClosedState02c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x06_CMD
				BZ	MainGettingSolK4_ClosedStateRet
				CALL	MainCheck_0x0D_CMD
				BZ	MainGettingSolK4_ClosedStateRet
MainGettingSolK4_ClosedStateRet:
				RETURN

;--------------------------------------------------------------------
MainAddWaterToFullStateInit:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetAddWaterToFullTimeout1m
				CALL	ClearElapsedTime
				MOVLW	D'30'
				MOVWF	MinutesCountdown

				CALL	K4_Off
				CALL	K5_On
				CALL	K6_Off

				MOVLW	_MainAddWaterToFullState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainAddWaterToFullState:					; #6
				CALL	CheckE_ReservoirOverflow
				BNZ	MainAddWaterToFullState0c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainAddWaterToFullStateRet
MainAddWaterToFullState0c:

;				CALL	VerifyE_Sensors
;				BNZ	MainAddWaterToFullState00S
;				MOVLW	_E_LevelSensorError
;				MOVWF	ErrorCode
;				CALL	MainAlarmStateInit
;				BRA	MainAddWaterToFullStateRet
;MainAddWaterToFullState00S:
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterToFullState00
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainAddWaterToFullState00c
				BSF	ButtonFlag,_NotStartButton
#if 0
; for testing purposes only
	MOVLW	_CU_AddWaterToFullTimeoutError
	MOVWF	ErrorCode
	CALL	MainAlarmStateInit
	BRA	MainAddWaterToFullStateRet
#endif

				BRA	MainAddWaterToFullState00c
;				BRA	MainAddWaterToFullStateRet
MainAddWaterToFullState00:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainAddWaterToFullState00c
MainAddWaterToFullState00c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterToFullState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAddWaterToFullState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainAddWaterToFullStateRet
MainAddWaterToFullState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAddWaterToFullState01c
MainAddWaterToFullState01c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check STOP button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterToFullState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAddWaterToFullState02c		; next
				BSF	ButtonFlag,_NotStopButton

				CALL	MainOFF_StateInit
				BRA	MainAddWaterToFullStateRet
MainAddWaterToFullState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAddWaterToFullState02c
MainAddWaterToFullState02c:
;--------------------------------------------------------------------
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainAddWaterToFullState03
; >=D'100'
; tank full
				CALL	MainAddWaterCompletedStateInit
				BRA	MainAddWaterToFullStateRet
MainAddWaterToFullState03:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainAddWaterToFullState04
; timeout
				CALL	ClearElapsedTime
				DECF	MinutesCountdown,f
				BNZ	MainAddWaterToFullState04
				
				MOVLW	_CU_AddWaterToFullTimeoutError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainAddWaterToFullStateRet
MainAddWaterToFullState04:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0D_CMD
				BZ	MainAddWaterToFullStateRet
; $$$
MainAddWaterToFullStateRet:
				RETURN
;--------------------------------------------------------------------
MainAddWaterCompletedStateInit:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

				MOVLW	_MainAddWaterCompletedState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainAddWaterCompletedState:					; #7
				CALL	CheckE_ReservoirOverflow
				BNZ	MainAddWaterCompletedState00c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainAddWaterCompletedStateRet
MainAddWaterCompletedState00c:
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterCompletedState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAddWaterCompletedState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainAddWaterCompletedStateRet
MainAddWaterCompletedState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAddWaterCompletedState01c
MainAddWaterCompletedState01c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterCompletedState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAddWaterCompletedState02c		; next
				BSF	ButtonFlag,_NotStopButton
; change state
				CALL	MainOFF_StateInit
				BRA	MainAddWaterCompletedStateRet
MainAddWaterCompletedState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAddWaterCompletedState02c
MainAddWaterCompletedState02c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x08_CMD
				BZ	MainAddWaterCompletedStateRet
				CALL	MainCheck_0x0D_CMD
				BZ	MainAddWaterCompletedStateRet
MainAddWaterCompletedStateRet:
				RETURN

;--------------------------------------------------------------------
MainE_ProcessingStateInitC:
; Read Hours, Minutes from EEPROM
; read Hours
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Hours
; read Minutes
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Minutes
				CALL	CalculateE_Time
				BRA	MainE_ProcessingStateInitE
;--------------------------------------------------------------------
MainE_ProcessingStateInit:
; read Hours
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Hours
; read Minutes
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Minutes

				CALL	ClearE_Timing
;				BRA	MainE_ProcessingStateInitE
MainE_ProcessingStateInitE:

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

				CALL	E_Rly_Start

				CALL	SetE_Timeout1m
				CALL	ClearElapsedTime

				MOVLW	_MainE_ProcessingState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber
; Read Hours, Minutes from EEPROM
				MOVLW	_E_TimingUnit
				MOVWF	TimingCounterTemp
				CLRF	MinutesCounterTemp

				CALL	LED_DisplayE_TimeHHMM
;				CALL	SetScreenStateNumber
				RETURN

;--------------------------------------------------------------------
MainE_ProcessingState:						; #8
				CALL	CheckE_ReservoirOverflow
				BNZ	MainE_ProcessingState00c
; 
				CALL	E_Rly_Stop
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainE_ProcessingStateRet
MainE_ProcessingState00c:

				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainE_ProcessingState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainE_ProcessingState01c
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				CALL	SetScreenStateNumber

				BRA	MainE_ProcessingState01c
MainE_ProcessingState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainE_ProcessingState01c
MainE_ProcessingState01c:
;--------------------------------------------------------------------
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	MainE_ProcessingState02c
; <D'100'
; not Upper level, leak detected
				CALL	E_Rly_Stop
				MOVLW	_CU_E_LeakError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainE_ProcessingStateRet
MainE_ProcessingState02c:
;--------------------------------------------------------------------
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainE_ProcessingState04
; timeout
				CALL	ClearElapsedTime
#if 0
; checkfor HHMM==0000
				MOVF	Hours,w
				IORWF	Minutes,w
				BZ	MainE_ProcessingState04fin
#endif
; dec HHMM
				DECF	TimingCounterTemp,f
				BNZ	MainE_ProcessingState02c1

				MOVLW	_E_TimingUnit
				ADDWF	MinutesCounterTemp,f
				MOVLW	D'60'		; minutes in an hour
				SUBWF	MinutesCounterTemp,w
				BNC	MainE_ProcessingState02c0

				MOVLW	-D'60'
				ADDWF	MinutesCounterTemp,f
; 60 minutes elapsed, update EEPROM
				CALL	IncCasTime
MainE_ProcessingState02c0:
				CALL	IncE_Timing	; every _E_TimingUnit==15min
				MOVLW	_E_TimingUnit
				MOVWF	TimingCounterTemp
MainE_ProcessingState02c1:

				MOVF	Minutes,w
				BNZ	SkipH
				MOVF	Hours,w
				BZ	MainE_ProcessingState04fin
				CALL	DecBCD_Hours
				MOVWF   Hours
SkipH:
				MOVF	Minutes,w
				CALL	DecBCD_Minutes
				MOVWF   Minutes

				CALL	LED_DisplayE_TimeHHMM
			
				BRA	MainE_ProcessingStateRet
MainE_ProcessingState04fin:
; finished on time
				CALL	E_Rly_Stop
				BCF	Flag,_E_EnableStart		; disable E_Start
				CALL	MainProductReadyStateInit
				BRA	MainE_ProcessingStateRet
MainE_ProcessingState04:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainE_ProcessingState05
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainE_ProcessingState05c
				BSF	ButtonFlag,_NotStopButton
;				CALL	E_Rly_Stop
;				BRA	MainE_ProcessingState05c
; stop E process
				CALL	E_Rly_Stop
; change state
				CALL	MainOFF_StateInit
;				CALL	SetScreenStateNumber
				BRA	MainE_ProcessingStateRet
MainE_ProcessingState05:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainE_ProcessingState05c
MainE_ProcessingState05c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Stop button
				BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainE_ProcessingState06

; check flag (first entry)
				BTFSS	ButtonFlag,_NotStartButton
				BRA	MainE_ProcessingState06c
				BCF	ButtonFlag,_NotStartButton
; on release
				CALL	LED_DisplayE_ManualTimeHHMM

				BRA	MainE_ProcessingState06c
; *
;				BRA	MainE_ProcessingStateRet
MainE_ProcessingState06:
				CALL	LED_DisplayCasTime
				BSF	ButtonFlag,_NotStartButton
				BRA	MainE_ProcessingState06c
MainE_ProcessingState06c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0D_CMD
				BZ	MainE_ProcessingStateRet
;$$$
;--------------------------------------------------------------------
MainE_ProcessingStateRet:
				RETURN

;--------------------------------------------------------------------
MainE_ManualProcessingStateInitC:
; Read Hours, Minutes from EEPROM
; read Hours
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Hours
; read Minutes
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Minutes
				CALL	CalculateE_Time
				BRA	MainE_ManualProcessingStateInitE

;--------------------------------------------------------------------
MainE_ManualProcessingStateInit:
; Read Hours, Minutes from EEPROM
; read Hours
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Hours
; read Minutes
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Minutes
				CALL	ClearE_Timing
;				BRA	MainE_ManualProcessingStateInitE
MainE_ManualProcessingStateInitE:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	ManualModeLED_On

				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

				CALL	E_Rly_Start

				CALL	SetE_Timeout1m
				CALL	ClearElapsedTime

				MOVLW	_MainE_ManualProcessingState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber
				MOVLW	_E_TimingUnit
				MOVWF	TimingCounterTemp
				CLRF	MinutesCounterTemp

				CALL	LED_DisplayE_ManualTimeHHMM
;				CALL	SetScreenStateNumber
				RETURN

;--------------------------------------------------------------------
MainE_ManualProcessingState:						; #8
				CALL	CheckE_ReservoirOverflow
				BNZ	MainE_ManualProcessingState00c
; 
				CALL	E_Rly_Stop
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainE_ManualProcessingStateRet
MainE_ManualProcessingState00c:

				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainE_ManualProcessingState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainE_ManualProcessingState01c
				BSF	ButtonFlag,_NotManualButton

; stop E process
				CALL	E_Rly_Stop
; change state
				CALL	MainManualStateInit
;				CALL	SetScreenStateNumber
				BRA	MainE_ManualProcessingStateRet
;				BRA	MainE_ManualProcessingState01c
MainE_ManualProcessingState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainE_ManualProcessingState01c
MainE_ManualProcessingState01c:
;--------------------------------------------------------------------
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	MainE_ManualProcessingState02c
; <D'100'
; not Upper level, leak detected
				CALL	E_Rly_Stop
				MOVLW	_CU_E_LeakError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainE_ManualProcessingStateRet
MainE_ManualProcessingState02c:
;--------------------------------------------------------------------
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainE_ManualProcessingState04
; timeout
				CALL	ClearElapsedTime
#if 0
; checkfor HHMM==0000
				MOVF	Hours,w
				IORWF	Minutes,w
				BZ	MainE_ManualProcessingState04fin
#endif
; dec HHMM
				DECF	TimingCounterTemp,f
				BNZ	MainE_MProcessingState02c1

				MOVLW	_E_TimingUnit
				ADDWF	MinutesCounterTemp,f
				MOVLW	D'60'		; minutes in an hour
				SUBWF	MinutesCounterTemp,w
				BNC	MainE_MProcessingState02c0

				MOVLW	-D'60'
				ADDWF	MinutesCounterTemp,f
; 60 minutes elapsed, update EEPROM
				CALL	IncCasTime
MainE_MProcessingState02c0:				
				CALL	IncE_Timing	; every _E_TimingUnit==15min
				MOVLW	_E_TimingUnit
				MOVWF	TimingCounterTemp
MainE_MProcessingState02c1:

				MOVF	Minutes,w
				BNZ	ManualSkipH
				MOVF	Hours,w
				BZ	MainE_ManualProcessingState04fin
				CALL	DecBCD_Hours
				MOVWF   Hours
ManualSkipH:
				MOVF	Minutes,w
				CALL	DecBCD_Minutes
				MOVWF   Minutes

				CALL	LED_DisplayE_ManualTimeHHMM
			
				BRA	MainE_ManualProcessingStateRet
MainE_ManualProcessingState04fin:
				CALL	E_Rly_Stop
				BCF	Flag,_E_EnableStart
				CALL	MainProductReadyStateInit
				BRA	MainE_ManualProcessingStateRet
MainE_ManualProcessingState04:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainE_ManualProcessingState05
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainE_ManualProcessingState05c
				BSF	ButtonFlag,_NotStopButton
				CALL	E_Rly_Stop
;				BRA	MainE_ManualProcessingState05c
; stop E process
				CALL	E_Rly_Stop
; change state
				CALL	MainManualStateInit
;				CALL	SetScreenStateNumber
				BRA	MainE_ManualProcessingStateRet
MainE_ManualProcessingState05:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainE_ManualProcessingState05c
MainE_ManualProcessingState05c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainE_ManualProcessingState06

; check flag (first entry)
				BTFSS	ButtonFlag,_NotStartButton
				BRA	MainE_ManualProcessingState06c
				BCF	ButtonFlag,_NotStartButton
; on release
				CALL	LED_DisplayE_ManualTimeHHMM

				BRA	MainE_ManualProcessingState06c
; *
;				BRA	MainE_ManualProcessingStateRet
MainE_ManualProcessingState06:
				CALL	LED_DisplayCasTime
				BSF	ButtonFlag,_NotStartButton
				BRA	MainE_ManualProcessingState06c
MainE_ManualProcessingState06c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0D_CMD
				BZ	MainE_ManualProcessingStateRet
;$$$
;--------------------------------------------------------------------
MainE_ManualProcessingStateRet:
				RETURN
;--------------------------------------------------------------------
MainProductReadyStateInit:
; stop E process
				CALL	E_Rly_Stop

				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenE_Fin0000

				MOVLW	_MainProductReadyState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

;				CALL	SetScreenStateNumber

				RETURN 
;--------------------------------------------------------------------
MainProductReadyState:						; #9
				CALL	CheckE_ReservoirOverflow
				BNZ	MainProductReadyState00c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainProductReadyStateRet
MainProductReadyState00c:

				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	MainProductReadyState00d
; <D'100'
; not Upper level, leak detected
				MOVLW	_CU_E_LeakError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainE_ProcessingStateRet
MainProductReadyState00d:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainProductReadyState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainProductReadyState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainProductReadyStateRet
MainProductReadyState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainProductReadyState01c
MainProductReadyState01c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0A_CMD
				BZ	MainProductReadyStateRet
				CALL	MainCheck_0x0D_CMD
				BZ	MainProductReadyStateRet
; continue
MainProductReadyStateRet:
				RETURN

;--------------------------------------------------------------------
MainProductFlowOutStateInit:
				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_On

				MOVLW	(1<<5)|(1<<4)|(1<<3)
				MOVWF	LED_EnableFlashFlags

				MOVLW	_MainProductFlowOutState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenStateNumber

				RETURN
;--------------------------------------------------------------------
MainProductFlowOutState:					; #10==0x0A
				CALL	CheckE_ReservoirOverflow
				BNZ	MainProductFlowOutState00c
; 
				MOVLW	_CU_OverflowError
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainProductFlowOutStateRet
MainProductFlowOutState00c:

;				CALL	VerifyE_Sensors
;				BNZ	MainProductFlowOutState00S
;				MOVLW	_E_LevelSensorError
;				MOVWF	ErrorCode
;				CALL	MainAlarmStateInit
;				BRA	MainReadyStateRet
;MainProductFlowOutState00S:
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainProductFlowOutState01
; <=D'1' (Min. Level)
; E reservoir is empty, change state
				BSF	Flag,_E_EnableStart

				CALL	CheckCasTime
				BZ	MainFO_State01r
				MOVLW	_CU_E_CAS_TIME_Reached
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainProductFlowOutStateRet
MainFO_State01r:

				CALL	MainReadyStateInit
				BRA	MainProductFlowOutStateRet
MainProductFlowOutState01:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainProductFlowOutState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainProductFlowOutState02c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	K6_Off
				CALL	MainManualStateInit
				BRA	MainProductFlowOutStateRet
MainProductFlowOutState02:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainProductFlowOutState02c
MainProductFlowOutState02c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x09_CMD
				BZ	MainProductFlowOutStateRet
				CALL	MainCheck_0x0D_CMD
				BZ	MainProductFlowOutStateRet
; continue
MainProductFlowOutStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualStateInit:
				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off
				CALL	ManualModeLED_On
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
#if 1
; turn off K4 and K5 if E_tank full
				CALL	GetE_ReservoirLevel	; out: E_Level
				MOVWF	temp
				MOVLW	0xFF	; overflow code
				SUBWF	temp,w
				BNC	MainManualState00b
; overflow
				CALL	K4_Off
				CALL	K5_Off
MainManualState00b:
				MOVLW	D'25'
				SUBWF	E_Level,w
				BNC	MainManualState00c
; at least 25%
				CALL	K4_Off
MainManualState00c:
				MOVLW	D'100'
				SUBWF	E_Level,w
				BNC	MainManualState00d
; at least 100%
				CALL	K5_Off
MainManualState00d:
#endif
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainManualState01c
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainManualState01c
; <=D'1' (Min. Level)
				BSF	Flag,_E_EnableStart

				CALL	CheckCasTime
				BZ	MainManualState01r
				MOVLW	_CU_E_CAS_TIME_Reached
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainManualStateRet
MainManualState01r:
				CALL	MainReadyStateInit
				CALL	ManualModeLED_Off
;				CALL	SetScreenStateNumber

				BRA	MainManualStateRet
MainManualState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainManualState01c
MainManualState01c:
;--------------------------------------------------------------------
				CALL	CheckK4_Button
; check K4 button
				BTFSS	K4_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState02
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK4_Button
				BRA	MainManualState02c
				BSF	ButtonFlag,_NotK4_Button
#if 1
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'25'
				SUBWF	temp,w
				BNC	MainManualState02b
; at least 25%
				CALL	K4_Off
				BRA	MainManualState02b1
MainManualState02b:
				CALL	ToggleK4
MainManualState02b1:
#endif
				BRA	MainManualState02c
MainManualState02:
				BCF	ButtonFlag,_NotK4_Button
				BRA	MainManualState02c
MainManualState02c:
;--------------------------------------------------------------------
				CALL	CheckK5_Button
; check K5 button
				BTFSS	K5_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState03
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK5_Button
				BRA	MainManualState03c
				BSF	ButtonFlag,_NotK5_Button
#if 1
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainManualState03b
; at least 100%
				CALL	K5_Off
				BRA	MainManualState03b1
MainManualState03b:
				CALL	ToggleK5
MainManualState03b1:
#endif
				BRA	MainManualState03c
MainManualState03:
				BCF	ButtonFlag,_NotK5_Button
				BRA	MainManualState03c
MainManualState03c:
;--------------------------------------------------------------------
				CALL	CheckK6_Button
; check K6 button
				BTFSS	K6_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState04
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK6_Button
				BRA	MainManualState04c
				BSF	ButtonFlag,_NotK6_Button
				CALL	ToggleK6

				CALL	GetE_ReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainManualState04a
; <=D'1' (Min. Level)
				BSF	Flag,_E_EnableStart
				CALL	CheckCasTime
				BZ	MainManualState04a
				MOVLW	_CU_E_CAS_TIME_Reached
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainManualStateRet
MainManualState04a:
				CALL	ClearE_Timing
				BRA	MainManualState04c
MainManualState04:
				BCF	ButtonFlag,_NotK6_Button
				BRA	MainManualState04c
MainManualState04c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState05
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainManualState05c
				BSF	ButtonFlag,_NotStartButton

				CALL	GetE_ReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainManualState05b	; <full
; >=D'100'
; signal detected, change state

				BTFSC	Flag,_E_EnableStart
				CALL	MainE_ManualProcessingStateInitC

				BRA	MainManualStateRet
MainManualState05b:
				BRA	MainManualState05c
MainManualState05:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainManualState05c
MainManualState05c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState06
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainManualState06c
				BSF	ButtonFlag,_NotStopButton
				CALL	E_Rly_Stop
;				BRA	MainManualState06c

				CALL	MainOFF_StateInit
				BRA	MainManualStateRet
MainManualState06:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainManualState06c
MainManualState06c:
;--------------------------------------------------------------------
				CALL	MainCheck_0x0D_CMD
				BZ	MainManualStateRet
; $$$
;--------------------------------------------------------------------

MainManualStateRet:
				RETURN

;--------------------------------------------------------------------
MainAlarmStateInit:
				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off

				MOVLW	(1<<5)|(1<<4)|(1<<3)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_To_Alarm
				CALL	ManualModeLED_Off

				MOVLW	_MainAlarmState
                                CALL    SetMainProcessState

				MOVLW	_MainInitState		; prepare for the next power-on
				CALL	WriteEE_ProcessNumber

				CALL	SetAlarmScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainAlarmState:
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAlarmState00
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainAlarmState00c
				BSF	ButtonFlag,_NotStartButton
; $$$
				BRA	MainAlarmState00c
;				BRA	MainAlarmStateRet
MainAlarmState00:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainAlarmState00c
MainAlarmState00c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAlarmState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAlarmState01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainAlarmStateRet
MainAlarmState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAlarmState01c
MainAlarmState01c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check STOP button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAlarmState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAlarmState02c		; next
				BSF	ButtonFlag,_NotStopButton

				CALL	MainOFF_StateInit
				BRA	MainAlarmStateRet
MainAlarmState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAlarmState02c
MainAlarmState02c:
;--------------------------------------------------------------------
;				CALL	MainCheck_0x0D_CMD
;				BZ	MainAlarmStateRet
;--------------------------------------------------------------------

MainAlarmStateRet:
				RETURN

;--------------------------------------------------------------------
MainOFF_StateInit:
				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenToOFF
				CALL	ManualModeLED_Off

		                CALL    SetStatusLED_To_Off

                                MOVLW   _MainOFF_State
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber
				RETURN

;--------------------------------------------------------------------
MainOFF_State:
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOFF_State01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainOFF_State01c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
				CALL	MainManualStateInit
				BRA	MainOFF_StateRet
MainOFF_State01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainOFF_State01c
MainOFF_State01c:
;--------------------------------------------------------------------
				CALL	CheckK6_Button
; check Start button
				BTFSS	K6_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOFF_State02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK6_Button
				BRA	MainOFF_State02c
				BSF	ButtonFlag,_NotK6_Button
;
				CALL	MainCorrectionE_HHMM_StateInit
				BRA	MainOFF_StateRet
MainOFF_State02:
				BCF	ButtonFlag,_NotK6_Button
				BRA	MainOFF_State02c
MainOFF_State02c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOFF_State03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainOFF_State03c
				BSF	ButtonFlag,_NotStopButton
; $$$
				BRA	MainOFF_StateRet
MainOFF_State03:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainOFF_State03c
MainOFF_State03c:
;--------------------------------------------------------------------
				CALL	GetE_ReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainOFF_State04c
; <=D'1' (Min. Level)
; E reservoir is empty, change state to 0x01 if needed
				CALL	CheckCasTime
				BZ	MainOFF_State04r
				MOVLW	_CU_E_CAS_TIME_Reached
				MOVWF	ErrorCode
				CALL	MainAlarmStateInit
				BRA	MainOFF_StateRet
MainOFF_State04r:

				CALL	MainCheck_0x01_CMD
				BRA	MainOFF_StateRet
MainOFF_State04c:

MainOFF_StateRet:
				RETURN

;--------------------------------------------------------------------
MainCorrectionE_HHMM_StateInit:
                                BSF     CorrectionFlag,_FirstEntryC
                                BCF     CorrectionFlag,_Direction

				MOVLW	_MainCorrectionE_HHMM_State
                                CALL    SetMainProcessState

; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags
; read Hours
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Hours
; read Minutes
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	Minutes

				CALL	LED_DisplayE_TimeHHMM

				CALL	SetE_TimeCorrectionTimeout
				CALL	ClearElapsedTime

				RETURN

;--------------------------------------------------------------------
MainCorrectionE_HHMM_State:
				CALL	FlushSerial
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainCorrectionHHMM_StateFin

				CALL	CheckK6_Button
; check K6 button
				BTFSS	K6_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCorrectionHHMM_State01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK6_Button
				BRA	MainCorrectionHHMM_State01c		; next
				BSF	ButtonFlag,_NotK6_Button
MainCorrectionHHMM_StateFin:
; change state - back
#if 1
; write Hours to EEPROM (if changed)
; read Hours
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        SUBWF	Hours,w
				BZ	SkipWriteHours

;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeHours
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeHours
	                        MOVWF   iEE_AddressL
	
        	                MOVF    Hours,w
	                        CALL    IntEE_Write
SkipWriteHours:
; write Minutes to EEPROM (if changed)
; read Minutes
;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        SUBWF	Minutes,w
				BZ	SkipWriteMinutes

;	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_TimeMinutes
	                        MOVWF   iEE_AddressL
	
        	                MOVF    Minutes,w
	                        CALL    IntEE_Write
SkipWriteMinutes:

; go back to OFF state
				CALL	MainOFF_StateInit
				BRA	MainCorrectionHHMM_StateRet

#endif
;				CALL	MainWaitStartStateInit		; and switch to MainWaitStartState
				BRA	MainCorrectionHHMM_StateRet
MainCorrectionHHMM_State01:
				BCF	ButtonFlag,_NotK6_Button
				BRA	MainCorrectionHHMM_State01c
MainCorrectionHHMM_State01c:
;--------------------------------------------------------------------
				CALL	CheckK4_Button
                                BTFSS   K4_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     HoursCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     HoursCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
HoursCorrectionState01b:
                                BTFSS   K4_ButtonFlags,_ButtonTimeout
                                BRA     HoursCorrectionState01		; next
; update Hours
                                CALL    ClearK4_ButtonCounter
                                BCF     K4_ButtonFlags,_ButtonTimeout
; 
                                CALL    ModifyHours
                                MOVF    Hours,w
;                                CALL    SetPCF_Hours
; set screen 
; display HHMM
;				CALL	ReadCurrentTime
				CALL	LED_DisplayE_TimeHHMM

                                BRA     HoursCorrectionState01
HoursCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     HoursCorrectionState01
HoursCorrectionState01:
;--------------------------------------------------------------------
				CALL	CheckK5_Button
                                BTFSS   K5_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     MinutesCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     MinutesCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
MinutesCorrectionState01b:
                                BTFSS   K5_ButtonFlags,_ButtonTimeout
                                BRA     MinutesCorrectionState01		; next
; update Minutes
                                CALL    ClearK5_ButtonCounter
                                BCF     K5_ButtonFlags,_ButtonTimeout
; update

                                CALL    ModifyMinutes
                                MOVF    Minutes,w
;                                CALL    SetPCF_Minutes
; set screen 
; display HHMM
;				CALL	ReadCurrentTime
				CALL	LED_DisplayE_TimeHHMM

                                BRA     MinutesCorrectionState01
MinutesCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     MinutesCorrectionState01
MinutesCorrectionState01:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCorrectionE_HHMM_State02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainCorrectionE_HHMM_State02c		; next
				BSF	ButtonFlag,_NotStopButton
; change state
				CALL	MainOFF_StateInit
				BRA	MainAddWaterCompletedStateRet
MainCorrectionE_HHMM_State02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainCorrectionE_HHMM_State02c
MainCorrectionE_HHMM_State02c:
;--------------------------------------------------------------------
MainCorrectionHHMM_StateRet:
				RETURN

;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x01_CMD:
				MOVLW	0x01
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x01_CMD_Ret
                                CALL 	MainReadyStateInit
				CLRF	NewStatus
				BSF	STATUS,Z
MainCheck_0x01_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x02_CMD:
				MOVLW	0x02
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x02_CMD_Ret
                                CALL 	MainGettingSolToSaltStateInit
				CLRF	NewStatus
				BSF	STATUS,Z
MainCheck_0x02_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x05_CMD:
				MOVLW	0x05
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x05_CMD_Ret
                                CALL 	MainGettingSolK4_ClosedStateI
				CLRF	NewStatus
MainCheck_0x05_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x06_CMD:
				MOVLW	0x06
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x06_CMD_Ret
                                CALL 	MainAddWaterToFullStateInit
				CLRF	NewStatus
MainCheck_0x06_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x08_CMD:
				MOVLW	0x08
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x08_CMD_Ret
                                CALL 	MainE_ProcessingStateInit
				CLRF	NewStatus
MainCheck_0x08_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x09_CMD:
				MOVLW	0x09
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x09_CMD_Ret
                                CALL 	MainProductReadyStateInit
				CLRF	NewStatus
MainCheck_0x09_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x0A_CMD:
				MOVLW	0x0A
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x0A_CMD_Ret
                                CALL 	MainProductFlowOutStateInit
				CLRF	NewStatus
MainCheck_0x0A_CMD_Ret:
				RETURN
;--------------------------------------------------------------------
; in: NewStatus
; out: zero flag is set if MainProcessState changed
MainCheck_0x0D_CMD:
				MOVLW	0x0D
				SUBWF	NewStatus,w
				BNZ	MainCheck_0x0D_CMD_Ret
                                CALL 	MainOFF_StateInit
				CLRF	NewStatus
MainCheck_0x0D_CMD_Ret:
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
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
SetPowerupScreen:
                                CALL    GetSym_Minus
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "   P“"
SetScreenManualMode:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
				CALL	GetSym_P
                                MOVWF   LED_Digit1
				CALL	GetSym_y
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "   A“"
SetScreenAutoMode:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				CALL	GetSym_y
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; in: Hours, Minutes
LED_DisplayE_TimeHHMM:
				MOVLW	0x0E
				CALL	GetLED_Digit
				MOVWF	LED_Digit5
                                CALL    GetSym_Space
                                MOVWF   LED_Digit4

				SWAPF	Hours,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3
				MOVF	Hours,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
                                MOVWF   LED_Digit2

				SWAPF	Minutes,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVF	Minutes,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
LED_DisplayCasTime:
				CALL	ReadCasTime
				MOVF	H_temp,w
				MOVWF	BinH
				MOVF	L_temp,w
				MOVWF	BinL
				CALL	BIN2BCD	; bcd1, bcd2, bcd3 (from high to low)
				MOVF	bcd1,w

				SWAPF	bcd1,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit5
				MOVF	bcd1,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit4


				SWAPF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2

				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
				RETURN

;--------------------------------------------------------------------
; in: Hours, Minutes
LED_DisplayE_ManualTimeHHMM:
                                CALL    GetSym_P
                                MOVWF   LED_Digit5
				MOVLW	0x0E
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit4

				SWAPF	Hours,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3
				MOVF	Hours,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
                                MOVWF   LED_Digit2

				SWAPF	Minutes,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVF	Minutes,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "ƒ 00.00"
SetScreenE_Fin0000:
                                CALL    GetSym_G_Rus
                                MOVWF   LED_Digit5
				CALL	GetSym_Space
                                MOVWF   LED_Digit4
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3
				CALL	ActivateSegmentH
                                MOVWF   LED_Digit2
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to " rEAdy"
SetScreenReadyMode:
				CALL	GetSym_Space
                                MOVWF   LED_Digit5
                                CALL    GetSym_r
                                MOVWF   LED_Digit4
				MOVLW	0x0E
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x0D
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				CALL	GetSym_y
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "   OFF"
SetScreenToOFF:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "    E-"
SetScreenE_Minus:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
				MOVLW	0x0E
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				CALL	GetSym_Minus
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "    nA"
SetScreenToNA:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
				CALL	GetSym_n
                                MOVWF   LED_Digit1
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "Enn   "
SetScreenStateNumber:
				MOVLW	0x0E
				CALL	GetLED_Digit
                                MOVWF   LED_Digit5
                                SWAPF	MainProcessState,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit4
				MOVF	MainProcessState,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3
				CALL	GetSym_Space
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to "Enn mm", whre nn=MainProcessState, mm=ErrorCode
SetAlarmScreenStateNumber:
				MOVLW	0x0E
				CALL	GetLED_Digit
                                MOVWF   LED_Digit5
                                SWAPF	MainProcessState,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit4
				MOVF	MainProcessState,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3

				CALL	GetSym_Space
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
ReadREG_DD7:
				MOVLW	0xFF
				MOVWF	TRISD	; for IN
				BCF	LATA,_PA_SEL0
				BCF	LATA,_PA_SEL1
				BSF	LATA,_PA_SEL_EN
				NOP
                        	MOVF    PORTD,w
;				CALL	RestoreDD8_OutputMode
				RETURN

;--------------------------------------------------------------------
ReadREG_DD8:
				MOVLW	0xFF
				MOVWF	TRISD	; for IN
				BSF	LATA,_PA_SEL0
				BCF	LATA,_PA_SEL1
				BSF	LATA,_PA_SEL_EN
				NOP
                        	MOVF    PORTD,w
; restore DD8 output mode
;				CALL	RestoreDD8_OutputMode
				RETURN
#if 0
;--------------------------------------------------------------------
RestoreDD8_OutputMode:
				BSF	LATA,_PA_SEL0
				BCF	LATA,_PA_SEL1
				BSF	LATA,_PA_SEL_EN
				RETURN
#endif

;--------------------------------------------------------------------
WriteREG_DD6:
				MOVWF	temp

				BCF	LATA,_PA_SEL_EN

				CLRF	TRISD	; for OUT
				
				MOVF	temp,w
				MOVWF	LATD
; activate latch				
				BSF	LATB,_PB_RG_OUT1
; activate (enable) output
				BCF	LATC,_PC_NotRG_OUT_EN
; deactivate latch				
				BCF	LATB,_PB_RG_OUT1

				MOVLW	0xFF
				MOVWF	TRISD	; for IN
; restore WREG
				MOVF	temp,w
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckVentilationSensor:
			CALL	ReadREG_DD8
			BSF	STATUS,Z
#if TEST_MODE
			BTFSS	WREG,_DD8_0_VentilationStatus
#else
			BTFSC	WREG,_DD8_0_VentilationStatus
#endif
			BCF	STATUS,Z

			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if overflow condition
CheckE_ReservoirOverflow:
				CALL	ReadREG_DD8
				MOVWF	temp
				BSF	STATUS,Z
				BTFSC	temp,_DD8_6_E_Overflow
				BCF	STATUS,Z
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if overflow condition
CheckDstReservoirOverflow:
				CALL	ReadREG_DD8
				MOVWF	temp
				BSF	STATUS,Z
				BTFSC	temp,_DD8_1_DstReservoirOverflow
				BCF	STATUS,Z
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
; in: Hours (BCD)
; in: CorrectionFlag,_Direction
ModifyHours:
                                BTFSS   CorrectionFlag,_Direction
                                BRA     ModifyHoursDec
ModifyHoursInc:
                                MOVF    Hours,w
                                CALL    IncBCD
                                MOVWF   Hours
                                MOVLW   0x24    ; D'23'+1
                                SUBWF   Hours,w
                                MOVLW   0x00
                                BTFSC   STATUS,Z
                                MOVWF   Hours           ; set Hours to "00" on increment from "23"
                                BRA     ModifyHoursRet
ModifyHoursDec:
                                MOVF    Hours,w
                                CALL    DecBCD
                                MOVWF   Hours
                                MOVLW   0x99
                                SUBWF   Hours,w
                                MOVLW   0x23            ; set Hours to "23" on decrement from "00"
                                BTFSC   STATUS,Z
                                MOVWF   Hours
                                BRA     ModifyHoursRet
ModifyHoursRet:
                                RETURN

;--------------------------------------------------------------------
; in: Hours (BCD)
; in: CorrectionFlag,_Direction
ModifyMinutes:
                                BTFSS   CorrectionFlag,_Direction
                                BRA     ModifyMinutesDec
;ModifyMinutesInc:
                                MOVF    Minutes,w
                                CALL    IncBCD
                                MOVWF   Minutes
                                MOVLW   0x60    ; D'59'+1
                                SUBWF   Minutes,w
                                MOVLW   0x00
                                BTFSC   STATUS,Z
                                MOVWF   Minutes         ; set Minutes to "00" on increment from "59"
                                BRA     ModifyMinutesRet
ModifyMinutesDec:
                                MOVF    Minutes,w
                                CALL    DecBCD
                                MOVWF   Minutes
                                MOVLW   0x99
                                SUBWF   Minutes,w
                                MOVLW   0x59            ; set Minutes to "59" on decrement from "00"
                                BTFSC   STATUS,Z
                                MOVWF   Minutes
                                BRA     ModifyMinutesRet
ModifyMinutesRet:
                                RETURN

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
                        CALL    ConvertCharToDigit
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
				CALL	K4_Off
				CALL	K5_Off
				CALL	K6_Off
				CALL	E_Rly_Stop
;				CLRF	REG_DD6
;				CALL	UpdateREG_DD6
				RETURN
;--------------------------------------------------------------------
E_Rly_Start:
				BSF	LATE,_PE_RLY_Start
				CLRF	Rly_Delay
E_Rly_StartLoop:
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				DECFSZ	Rly_Delay,f
				BRA	E_Rly_StartLoop

				BCF	LATE,_PE_RLY_Start
				RETURN

;--------------------------------------------------------------------
E_Rly_Stop:
				BSF	LATE,_PE_RLY_Stop
				CLRF	Rly_Delay
E_Rly_StopLoop:
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				CALL	RX_TX
				CALL	LED_Refresh
				DECFSZ	Rly_Delay,f
				BRA	E_Rly_StopLoop

				BCF	LATE,_PE_RLY_Stop
				RETURN

;--------------------------------------------------------------------
UpdateREG_DD6:
				MOVF	REG_DD6,w
				MOVWF	LATD
				CLRF	TRISD	; for OUT
				BSF	LATB,_PB_RG_OUT1	;
				BCF	LATB,_PB_RG_OUT1	;
				
				RETURN
;--------------------------------------------------------------------
K4_On:
				BSF	REG_DD6,_DD6_0_K4_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
K4_Off:
				BCF	REG_DD6,_DD6_0_K4_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
K5_On:
				BSF	REG_DD6,_DD6_1_K5_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
K5_Off:
				BCF	REG_DD6,_DD6_1_K5_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
K6_On:
				BSF	REG_DD6,_DD6_2_K6_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
K6_Off:
				BCF	REG_DD6,_DD6_2_K6_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
ToggleK4:
				BTG	REG_DD6,_DD6_0_K4_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
ToggleK5:
				BTG	REG_DD6,_DD6_1_K5_Green
				BRA	UpdateREG_DD6
;--------------------------------------------------------------------
ToggleK6:
				BTG	REG_DD6,_DD6_2_K6_Green
				BRA	UpdateREG_DD6

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if Error
; tested OK!
VerifyE_Sensors:
				BCF	ClockFlag,_Alarm

				CALL	CheckE_OverflowSensor
				BTFSC	STATUS,Z
				BSF	ClockFlag,_Alarm
				BTFSC	STATUS,Z
				BRA	VerifyE_Sensors01
				BTFSC	ClockFlag,_Alarm
				BRA	VerifyE_SensorsErr
VerifyE_Sensors01:
				CALL	CheckE_UpperSensor
				BTFSC	STATUS,Z
				BSF	ClockFlag,_Alarm
				BTFSC	STATUS,Z
				BRA	VerifyE_Sensors02
				BTFSC	ClockFlag,_Alarm
				BRA	VerifyE_SensorsErr
VerifyE_Sensors02:
				CALL	CheckE_SaltSensor
				BTFSC	STATUS,Z
				BSF	ClockFlag,_Alarm
				BTFSC	STATUS,Z
				BRA	VerifyE_Sensors03
				BTFSC	ClockFlag,_Alarm
				BRA	VerifyE_SensorsErr
VerifyE_Sensors03:
				CALL	CheckE_LowerSensor
				BTFSC	STATUS,Z
				BSF	ClockFlag,_Alarm
				BTFSC	STATUS,Z
				BRA	VerifyE_Sensors04
				BTFSC	ClockFlag,_Alarm
				BRA	VerifyE_SensorsErr
VerifyE_Sensors04:
;VerifyE_SensorsOk:
				BCF	STATUS,Z	; OK
				RETLW	0xFF
VerifyE_SensorsErr:
				BSF	STATUS,Z	; Error
				RETLW	0x00
#endif

#if 0
;--------------------------------------------------------------------
; out: zero flag is set if Sensor=CLOSED to GND (Active level)
CheckE_OverflowSensor:
#if TEST_MODE
				CALL	ReadREG_DD8
				BCF	STATUS,Z	; inactive sensor level
				RETURN		
#endif
				CALL	ReadREG_DD8
				BCF	STATUS,Z
				BTFSS	WREG,_DD8_6_E_Overflow
				BSF	STATUS,Z
				RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Sensor=CLOSED to GND (Active level)
CheckE_UpperSensor:
#if TEST_MODE
				CALL	ReadREG_DD8
				BCF	STATUS,Z	; inactive sensor level
				RETURN		
#endif
				CALL	ReadREG_DD8
				BCF	STATUS,Z
				BTFSS	WREG,_DD8_5_E_UpperLevel
				BSF	STATUS,Z
				RETURN
;--------------------------------------------------------------------
; out: zero flag is set if Sensor=CLOSED to GND (Active level)
CheckE_SaltSensor:
#if TEST_MODE
				CALL	ReadREG_DD8
				BCF	STATUS,Z	; inactive sensor level
				RETURN		
#endif
				CALL	ReadREG_DD8
				BCF	STATUS,Z
				BTFSS	WREG,_DD8_4_E_SaltLevel
				BSF	STATUS,Z
				RETURN

;--------------------------------------------------------------------
; out: zero flag is set if Sensor=CLOSED to GND (Active level)
CheckE_LowerSensor:
#if TEST_MODE
				CALL	ReadREG_DD8
				BCF	STATUS,Z	; inactive sensor level
				RETURN		
#endif
				CALL	ReadREG_DD8
				BCF	STATUS,Z
				BTFSS	WREG,_DD8_3_E_LowerLevel
				BSF	STATUS,Z
				RETURN
#endif

;--------------------------------------------------------------------
; out: WREG:
;; 0x00 - empty/not defined
; 0x01 - Min. level
; D'25'- at least 25% (salt level)
; D'100'- at least 100% (full)
; 0xFF - overflow
; in/out: NVRAM location _NVRAM_DestReservoirLevel
GetE_ReservoirLevel:
; read sensors
				CALL	ReadREG_DD8
				MOVWF	temp
;
				BTFSC	temp,_DD8_6_E_Overflow
				BRA	GetE_ReservoirLevel01
; overflow sensor (highest priority)
				RETLW	0xFF
GetE_ReservoirLevel01:
;				CALL	ReadREG_DD8
;				MOVWF	temp

				BTFSC	temp,_DD8_5_E_UpperLevel
				BRA	GetE_ReservoirLevel02

				MOVLW	D'100'
				CALL	WriteE_LevelToNVRAM
				RETURN
GetE_ReservoirLevel02:
				BTFSC	temp,_DD8_4_E_SaltLevel
				BRA	GetE_ReservoirLevel04

				MOVLW	D'25'
				CALL	WriteE_LevelToNVRAM
				RETURN
GetE_ReservoirLevel04:
				BTFSC	WREG,_DD8_3_E_LowerLevel
				BRA	GetE_ReservoirLevel09

				MOVLW	D'01'
				CALL	WriteE_LevelToNVRAM
				RETURN
GetE_ReservoirLevel09:
; no sensors activated, read NVRAM value
				CALL	ReadE_LevelFromNVRAM
				RETURN
;--------------------------------------------------------------------
; out: E_Level
ReadE_LevelFromNVRAM:
	                        MOVLW   HIGH    _EEi_E_Level
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_Level
	                        MOVWF   iEE_AddressL

	                        CALL    IntEE_Read

				MOVWF	E_Level
				RETURN
;--------------------------------------------------------------------
WriteE_LevelToNVRAM:
				MOVWF	E_Level
; write to EEPROM only on change
	                        MOVLW   HIGH    _EEi_E_Level
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_Level
	                        MOVWF   iEE_AddressL

	                        CALL    IntEE_Read
				MOVWF	temp
				SUBWF	E_Level,w
				BZ	WriteE_LevelToNVRAM_Ret
; write updated value
	                        MOVLW   HIGH    _EEi_E_Level
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_E_Level
	                        MOVWF   iEE_AddressL

				MOVF	E_Level,w
	                        CALL    IntEE_Write
;				BRA	WriteE_LevelToNVRAM_Ret
WriteE_LevelToNVRAM_Ret:
				MOVF	E_Level,w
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
TerminalShowCasTimeCommand:
				CALL	CMD_DisplayCRLF
				CALL	ReadCasTime
				MOVF	H_temp,w
				MOVWF	BinH
				MOVF	L_temp,w
				MOVWF	BinL
				CALL	BIN2BCD	; bcd1, bcd2, bcd3 (from high to low)
				MOVF	bcd1,w
				CALL	CMD_DisplayHexValue
				MOVF	bcd2,w
				CALL	CMD_DisplayHexValue
				MOVF	bcd3,w
				CALL	CMD_DisplayHexValue
				CALL	CMD_DisplayCRLF
				RETURN

;--------------------------------------------------------------------
TerminalResetCasTimeCommand:
				CALL	ResetCasTime
				CALL	CMD_DisplayCRLF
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
; in: Hours (BCD), Minutes(BCD), EEPROM (E_Timing)
; mod: H_temp, L_temp
CalculateE_Time:
				CALL	ReadE_Timing
				MOVWF	ByteCounter
				MOVF	ByteCounter,f
				BZ	CalculateE_TimeRet
; convert Hours, Minutes to binary
				MOVF	Hours,w
				MOVWF	BCD_L
				CLRF	BCD_H
				CALL	BCD2BIN
				MOVF	BinL,w
				MOVWF	H_temp

				MOVF	Minutes,w
				MOVWF	BCD_L
				CLRF	BCD_H
				CALL	BCD2BIN
				MOVF	BinL,w
				MOVWF	L_temp
CalculateE_TimeLoop:
; now we have hours, minutes in binary
				MOVLW	_E_TimingUnit
				SUBWF	L_temp,f
				BC	CalculateE_pm	; if positive
				MOVF	H_temp,f
				BZ	CalculateE_TimeErr
				DECF	H_temp,f

				MOVF	L_temp,w
				ADDLW	D'60'
				MOVWF	L_temp
CalculateE_pm:
				DECF	ByteCounter,f
				BNZ	CalculateE_TimeLoop
; convert result back to BCD
				MOVF	H_temp,w
				MOVWF	BinL
				CLRF	BinH
				CALL	BIN2BCD
				MOVF	bcd1,f
				BNZ	CalculateE_TimeErr
				MOVF	bcd2,f
				BNZ	CalculateE_TimeErr
				MOVF	bcd3,w	; low
				MOVWF	Hours

				MOVF	L_temp,w
				MOVWF	BinL
				CLRF	BinH
				CALL	BIN2BCD
				MOVF	bcd1,f
				BNZ	CalculateE_TimeErr
				MOVF	bcd2,f
				BNZ	CalculateE_TimeErr
				MOVF	bcd3,w	; low
				MOVWF	Minutes

				BRA	CalculateE_TimeRet
CalculateE_TimeErr:
				CLRF	Hours
				CLRF	Minutes
;				MOVLW	_E_TimeCalculationError
;				GOTO	CriticalErrorHalt
CalculateE_TimeRet:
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
