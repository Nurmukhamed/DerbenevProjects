; Date: 2010-0618a
;----------------------- Project 'T\MEDEO' --------------------------
; Status: in progress

#define TEST_MODE	0
#define TEST_MODE1	0	; for timing

#define CLOCK   D'11059200'      ; 11.0592MHz
#define PIC18F452   1
#define	_EEi_Size		0x0100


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
#include    "m_const.asm"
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

#if 0
; check if we have RX interrupts enabled
                        BTFSC   PIE1,RCIE
                        GOTO    RX_IntHandle
#endif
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
;#include        "serial.asm"
#include        "status_led.asm"
#include	"led7seg.asm"
#include	"eei452.asm"
#include	"eei_map.asm"
;#include	"eei_proc.asm"
#include	"refresh.asm"
#include	"but1p18.asm"
;#include        "cmd_rdr.asm"
;#include        "cmd_parser.asm"
;#include        "cmd_pout.asm"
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

;		                CALL    InitSerial_9600
;				CALL	TerminalProcessInit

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

;				CALL	ReadSensorsUpdateLEDs
	        	        CALL    ProcessStatusLED
				CALL	LED_Refresh
;				CALL	TerminalProcess
;	    		        CALL    MainProcess
	                	GOTO    MainLoop


#if 0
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

#endif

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
				CALL	SetStatusLED_To_Ready

				MOVLW	_MainReadyState
                                CALL    SetMainProcessState
				CALL	WriteEE_ProcessNumber

				CALL	SetScreenAutoMode
				BRA	MainReadyStateInitRet

MainReadyStateInitRet:
				RETURN
;--------------------------------------------------------------------
MainReadyState:							; #1
MainReadyStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualStateInit:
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
MainManualStateRet:
				RETURN

;--------------------------------------------------------------------
MainAlarmStateInit:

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

MainOFF_StateRet:
				RETURN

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
DisableInterrupts:
                        BCF     INTCON,PEIE     ; disable peripheral interrupts
                        BCF     INTCON,GIEH
                        BTFSC   INTCON,GIEH
                        BRA     DisableInterrupts
; clear flag
                        BCF     Flag,_InterruptsEnabled
                        RETURN

;--------------------------------------------------------------------
EnableInterrupts:
                        BSF     INTCON,PEIE     ; enable peripheral interrupts
                        BSF     INTCON,GIEH
; set flag
                        BSF     Flag,_InterruptsEnabled
                        RETURN

;--------------------------------------------------------------------
EmergencyOff:
; $$$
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
HeaterOn:
			BSF	LATA,_PA_Heater
			RETURN

;--------------------------------------------------------------------
HeaterOff:
			BCF	LATA,_PA_Heater
			RETURN

;--------------------------------------------------------------------
SetDefaultsHard:
;	                        CALL    IntEE_Init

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
