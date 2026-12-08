; Date: 2010-1203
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
#define VERSION_STRING04        '1'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '1'
#define VERSION_STRING08        '2'
#define VERSION_STRING09        '8'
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
        CONFIG  BOR=ON, BORV=27		;42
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
                        MOVFF   Int_KeepLATB,LATB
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
				CALL	EmergencyOff
	                        CALL    IntEE_Init
				CALL 	PowerupDelay

			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

;MainMenu:
				CALL	AlarmSoundOff
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_ToReady
		                CALL    MainProcessInit

				CALL	LED_RefreshInit
				CALL	SetPowerupScreen
				CALL	DisplayPowerupScreen

				CALL	ADC_ProcessInit

		                CALL    InitSerial_9600
				CALL	TerminalProcessInit

				CALL	EnableInterrupts

; test
#if 0
			BCF	Flag,_DeltaA_Done

			CLRF	ADC_PhaseA_Counter
			CLRF	ADC_PhaseB_Counter
			CLRF	ADC_PhaseC_Counter

			CLRF	ADC_PhaseA_DeltaSumG
			CLRF	ADC_PhaseA_DeltaSumH
			CLRF	ADC_PhaseA_DeltaSumL

_Value1		EQU	D'220'
_Value2		EQU	D'230'

			MOVLW	HIGH	_Value1
			MOVWF	VoltageH_A
			MOVLW	LOW	_Value1
			MOVWF	VoltageL_A

			MOVLW	HIGH	_Value2
			MOVWF	VoltageH_A_Prev
			MOVLW	LOW	_Value2
			MOVWF	VoltageL_A_Prev
; compare 
; compare current and previous value
			MOVF	VoltageH_A,w
			SUBWF	VoltageH_A_Prev,w
			BNZ	ADC_DoneA_Cmp0_
			MOVF	VoltageL_A,w
			SUBWF	VoltageL_A_Prev,w
ADC_DoneA_Cmp0_:
			BC	ADC_DoneA_Cmp1_
			MOVF	VoltageL_A_Prev,w
			SUBWF	VoltageL_A,w
			MOVWF	ADC_PhaseA_DeltaSumL
			MOVF	VoltageH_A_Prev,w
			SUBWFB	VoltageH_A,w
			MOVWF	ADC_PhaseA_DeltaSumH
			BTFSS	STATUS,C
			DECF	ADC_PhaseA_DeltaSumG
ADC_DoneA_Cmp1_:
			MOVF	VoltageL_A,w
			SUBWF	VoltageL_A_Prev,w
			MOVWF	ADC_PhaseA_DeltaSumL
			MOVF	VoltageH_A,w
			SUBWFB	VoltageH_A_Prev,w
			MOVWF	ADC_PhaseA_DeltaSumH
			BTFSS	STATUS,C
			DECF	ADC_PhaseA_DeltaSumG
;			BRA	ADC_DoneA_S01_
ADC_DoneA_S01_:
			DECF	ADC_PhaseA_Counter,f
			BNZ	ADC_DoneA_S0_
; calculate final result
			MOVF	ADC_PhaseA_DeltaSumG,w
			MOVWF	ADC_PhaseA_DeltaValueH
			MOVF	ADC_PhaseA_DeltaSumH,w
			MOVWF	ADC_PhaseA_DeltaValueL
			BSF	Flag,_DeltaA_Done
			CLRF	ADC_PhaseA_DeltaSumG
			CLRF	ADC_PhaseA_DeltaSumH
			CLRF	ADC_PhaseA_DeltaSumL
;			BRA	ADC_DoneA_S0_
ADC_DoneA_S0_:
			MOVF	VoltageH_A,w
			MOVWF	VoltageH_A_Prev
			MOVF	VoltageL_A,A
			MOVWF	VoltageL_A_Prev
			BRA	ADC_DoneA_S1_
ADC_DoneA_S1_:
			GOTO	$

                        MOVLW   _UnexpectedInt0x18
                        GOTO    CriticalErrorHalt
#endif

;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT

				CALL	ADC_Process
	        	        CALL    ProcessStatusLED
				CALL	LED_Refresh
				CALL	TerminalProcess
	    		        CALL    MainProcess
;				CALL	ControlProcess
	                	GOTO    MainLoop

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
_MainStartupDelayState          EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 0
                                GOTO    MainStartupDelayState                            
_MainCheckPhaseA_StateInit      EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckPhaseA_StateInit
_MainCheckPhaseA_State          EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckPhaseA_State
_MainCheckPhaseB_StateInit      EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckPhaseB_StateInit
_MainCheckPhaseB_State          EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckPhaseB_State
_MainCheckPhaseC_StateInit      EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckPhaseC_StateInit
_MainCheckPhaseC_State          EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckPhaseC_State
_MainSelectedPhaseA_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedPhaseA_StateInit
_MainSelectedPhaseA_State	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedPhaseA_State
_MainSelectedPhaseB_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedPhaseB_StateInit
_MainSelectedPhaseB_State	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedPhaseB_State
_MainSelectedPhaseC_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedPhaseC_StateInit
_MainSelectedPhaseC_State	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedPhaseC_State
_MainSelectedDieselStateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedDieselStateInit
_MainSelectedDieselState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedDieselState
_MainSelectedAutoModeStateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedAutoModeStateInit
_MainSelectedAutoModeState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedAutoModeState
_MainSelectedOFF_ModeStateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedOFF_ModeStateInit
_MainSelectedOFF_ModeState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainSelectedOFF_ModeState
_MainManualPhaseA_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualPhaseA_StateInit
_MainManualPhaseA_State		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualPhaseA_State
_MainManualPhaseB_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualPhaseB_StateInit
_MainManualPhaseB_State		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualPhaseB_State
_MainManualPhaseC_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualPhaseC_StateInit
_MainManualPhaseC_State		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualPhaseC_State
_MainManualDieselStateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualDieselStateInit
_MainManualDieselState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualDieselState
_MainManualOFF_ModeStateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualOFF_ModeStateInit
_MainManualOFF_ModeState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualOFF_ModeState
_MainShowPhaseA_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainShowPhaseA_StateInit
_MainShowPhaseA_State		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainShowPhaseA_State
_MainShowPhaseB_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainShowPhaseB_StateInit
_MainShowPhaseB_State		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainShowPhaseB_State
_MainShowPhaseC_StateInit	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainShowPhaseC_StateInit
_MainShowPhaseC_State		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainShowPhaseC_State
_MainManualState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualState
_MainAlarmState			EQU	($-MainProcessBranchTable)/_NEXT_CMD	;
				GOTO	MainAlarmState
_MainOFF_State			EQU	($-MainProcessBranchTable)/_NEXT_CMD	;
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
				BCF	PowerFlags,_ManualMode
				BCF	PowerFlags,_PhaseA_Selected
				BCF	PowerFlags,_PhaseB_Selected
				BCF	PowerFlags,_PhaseC_Selected
				BCF	PowerFlags,_DieselActive

	                        CALL    InitManualButton
				CLRF	ButtonFlag
                                BCF     Flag,_FirstEntry

				CALL	K1_Off
				CALL	K2_Off
				CALL	K3_Off
				CALL	K4_Off
				CALL	K5_Off

				CALL	D2_Off
				CALL	D3_Off

				BCF	Flag,_FirstEntry

; disable flash for all screen
				MOVLW	0x00	; ((1<<0)|(1<<1)|(1<<2))^0xFF
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	ClearElapsedTime
				CALL	SetMainStartupTimeout
				MOVLW	_MainStartupDelayState
				CALL	SetMainProcessState
;MainInitStateRet:
				RETURN

;--------------------------------------------------------------------
MainStartupDelayState:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainStartupDelayStateRet
; timeout
				MOVLW	_MainCheckPhaseA_StateInit
				CALL	SetMainProcessState
MainStartupDelayStateRet:
				RETURN

;--------------------------------------------------------------------
MainCheckPhaseA_StateInit:
				CALL	GenLED_Off
				CALL	InverterLED_Off

				CALL	LineA_LED_On
				CALL	LineB_LED_Off
				CALL	LineC_LED_Off

; disable flash for all screen
				MOVLW	0x00	; ((1<<0)|(1<<1)|(1<<2))^0xFF
				MOVWF	LED_EnableFlashFlags

				BSF	PowerFlags,_PhaseA_Selected
				BCF	PowerFlags,_PhaseB_Selected
				BCF	PowerFlags,_PhaseC_Selected

		                CALL    SetStatusLED_ToReady

				CALL	CopyVoltageA_ToLED
				MOVLW	_MainCheckPhaseA_State
				CALL	SetMainProcessState
				CALL	SetDisplayVoltageTimeTimeout
				CALL	ClearElapsedTime
;MainCheckPhaseA_StateInitRet:
				RETURN
;--------------------------------------------------------------------
MainCheckPhaseA_State:
				CALL	CheckManualButton
; check Manual button
                                BTFSS   ManualButtonFlags,_ButtonCurrentlyPressed
                                GOTO    MainCheckPhaseA_State01
; button pressed
; change state
                                BSF     Flag,_FirstEntry
                                CALL    MainSelectedPhaseA_StateInit
                                MOVLW   _MainSelectedPhaseA_State
                                CALL    SetMainProcessState
                                GOTO    MainCheckPhaseA_StateRet
MainCheckPhaseA_State01:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainCheckPhaseA_StateRet
; timeout
				MOVLW	_MainCheckPhaseB_StateInit	;_MainCheckPhaseA_StateInit
				CALL	SetMainProcessState
				BRA	MainCheckPhaseA_StateRet
MainCheckPhaseA_StateRet:
				RETURN

;--------------------------------------------------------------------
MainCheckPhaseB_StateInit:
				CALL	GenLED_Off
				CALL	InverterLED_Off

				CALL	LineA_LED_Off
				CALL	LineB_LED_On
				CALL	LineC_LED_Off

; disable flash for all screen
				MOVLW	0x00	; ((1<<0)|(1<<1)|(1<<2))^0xFF
				MOVWF	LED_EnableFlashFlags

				BCF	PowerFlags,_PhaseA_Selected
				BSF	PowerFlags,_PhaseB_Selected
				BCF	PowerFlags,_PhaseC_Selected

		                CALL    SetStatusLED_ToReady

				CALL	CopyVoltageB_ToLED
				MOVLW	_MainCheckPhaseB_State
				CALL	SetMainProcessState
				CALL	SetDisplayVoltageTimeTimeout
				CALL	ClearElapsedTime
;MainCheckPhaseB_StateInitRet:
				RETURN
;--------------------------------------------------------------------
MainCheckPhaseB_State:
				CALL	CheckManualButton
; check Manual button
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainCheckPhaseB_StateRet
; timeout
				MOVLW	_MainCheckPhaseC_StateInit
				CALL	SetMainProcessState
				BRA	MainCheckPhaseB_StateRet
MainCheckPhaseB_StateRet:
				RETURN

;--------------------------------------------------------------------
MainCheckPhaseC_StateInit:
				CALL	GenLED_Off
				CALL	InverterLED_Off

				CALL	LineA_LED_Off
				CALL	LineB_LED_Off
				CALL	LineC_LED_On

; disable flash for all screen
				MOVLW	0x00	; ((1<<0)|(1<<1)|(1<<2))^0xFF
				MOVWF	LED_EnableFlashFlags

				BCF	PowerFlags,_PhaseA_Selected
				BCF	PowerFlags,_PhaseB_Selected
				BSF	PowerFlags,_PhaseC_Selected

		                CALL    SetStatusLED_ToReady

				CALL	CopyVoltageC_ToLED
				MOVLW	_MainCheckPhaseC_State
				CALL	SetMainProcessState
				CALL	SetDisplayVoltageTimeTimeout
				CALL	ClearElapsedTime
;MainCheckPhaseC_StateInitRet:
				RETURN
;--------------------------------------------------------------------
MainCheckPhaseC_State:
				CALL	CheckManualButton
; check Manual button
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainCheckPhaseC_StateRet
; timeout
				MOVLW	_MainCheckPhaseA_StateInit
				CALL	SetMainProcessState
				BRA	MainCheckPhaseC_StateRet
MainCheckPhaseC_StateRet:
				RETURN

;--------------------------------------------------------------------
MainSelectedPhaseA_StateInit:
				CALL	LineA_LED_On
				CALL	LineB_LED_Off
				CALL	LineC_LED_Off

; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	SetScreenA
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainSelectedPhaseA_State
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainSelectedPhaseA_State:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainSelectedPhaseA_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainSelectedPhaseA_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainSelectedPhaseA_StateRet
MainSelectedPhaseA_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainSelectedPhaseA_State03
; timeout
; change state
                                CALL    MainManualStateInit
                                BRA     MainSelectedPhaseA_StateRet
MainSelectedPhaseA_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainSelectedPhaseA_State01a
; change state
				BSF	Flag,_FirstEntry
				CALL	MainSelectedPhaseB_StateInit
;				MOVLW	_MainSelectedPhaseB_State
;                                CALL    SetMainProcessState
                                BRA     MainSelectedPhaseA_StateRet
MainSelectedPhaseA_State01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainSelectedPhaseA_State02
; change state
                                CALL    MainManualPhaseA_StateInit
                                MOVLW   _MainManualPhaseA_State
                                CALL    SetMainProcessState
				BRA	MainSelectedPhaseA_StateRet
MainSelectedPhaseA_State02:
; button pressed, but not long enough
MainSelectedPhaseA_State03:

MainSelectedPhaseA_StateRet:
				RETURN

;--------------------------------------------------------------------
MainSelectedPhaseB_StateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_On
				CALL	LineC_LED_Off

; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	SetScreenB
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainSelectedPhaseB_State
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainSelectedPhaseB_State:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainSelectedPhaseB_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainSelectedPhaseB_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainSelectedPhaseB_StateRet
MainSelectedPhaseB_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainSelectedPhaseB_State03
; timeout
; change state
                                CALL    MainManualStateInit
                                BRA     MainSelectedPhaseB_StateRet
MainSelectedPhaseB_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainSelectedPhaseB_State01a
; change state
				BSF	Flag,_FirstEntry
				MOVLW	_MainSelectedPhaseC_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainSelectedPhaseB_StateRet
MainSelectedPhaseB_State01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainSelectedPhaseB_State02
; change state
                                CALL    MainManualPhaseB_StateInit
;                                MOVLW   _MainManualPhaseB_State
;                                CALL    SetMainProcessState
				BRA	MainSelectedPhaseB_StateRet
MainSelectedPhaseB_State02:
; button pressed, but not long enough
MainSelectedPhaseB_State03:

MainSelectedPhaseB_StateRet:
				RETURN

;--------------------------------------------------------------------
MainSelectedPhaseC_StateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_Off
				CALL	LineC_LED_On
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	SetScreenC
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainSelectedPhaseC_State
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainSelectedPhaseC_State:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainSelectedPhaseC_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainSelectedPhaseC_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainSelectedPhaseC_StateRet
MainSelectedPhaseC_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainSelectedPhaseC_State03
; timeout
; change state
                                CALL    MainManualStateInit
                                BRA     MainSelectedPhaseC_StateRet
MainSelectedPhaseC_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainSelectedPhaseC_State01a
; change state
				BSF	Flag,_FirstEntry
				MOVLW	_MainSelectedDieselStateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainSelectedPhaseC_StateRet
MainSelectedPhaseC_State01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainSelectedPhaseC_State02
; change state
                                CALL    MainManualPhaseC_StateInit
;                                MOVLW   _MainManualPhaseC_State
;                                CALL    SetMainProcessState
				BRA	MainSelectedPhaseC_StateRet
MainSelectedPhaseC_State02:
; button pressed, but not long enough
MainSelectedPhaseC_State03:

MainSelectedPhaseC_StateRet:
				RETURN

;--------------------------------------------------------------------
MainSelectedDieselStateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_Off
				CALL	LineC_LED_Off
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	SetScreenD
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainSelectedDieselState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainSelectedDieselState:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainSelectedDieselState01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainSelectedDieselState01b
                                BCF     Flag,_FirstEntry
				BRA	MainSelectedDieselStateRet
MainSelectedDieselState01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainSelectedDieselState03
; timeout
; change state
                                CALL    MainManualStateInit
                                BRA     MainSelectedDieselStateRet
MainSelectedDieselState01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainSelectedDieselState01a
; change state
				BSF	Flag,_FirstEntry
				MOVLW	_MainSelectedAutoModeStateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainSelectedDieselStateRet
MainSelectedDieselState01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainSelectedDieselState02
; change state
                                CALL    MainManualDieselStateInit
				BRA	MainSelectedDieselStateRet
MainSelectedDieselState02:
; button pressed, but not long enough
MainSelectedDieselState03:

MainSelectedDieselStateRet:
				RETURN
;--------------------------------------------------------------------
MainSelectedAutoModeStateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_Off
				CALL	LineC_LED_Off
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	SetScreenAutoMode
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainSelectedAutoModeState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainSelectedAutoModeState:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainSelectedAutoModeState01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainSelectedAutoModeState01b
                                BCF     Flag,_FirstEntry
				BRA	MainSelectedAutoModeStateRet
MainSelectedAutoModeState01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainSelectedAutoModeState03
; timeout
; change state
                                CALL    MainManualStateInit
                                BRA     MainSelectedAutoModeStateRet
MainSelectedAutoModeState01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainSelectedAutoModeState01a
; change state
				BSF	Flag,_FirstEntry
				MOVLW	_MainSelectedOFF_ModeStateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainSelectedAutoModeStateRet
MainSelectedAutoModeState01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainSelectedAutoModeState02
; change state
				BCF	PowerFlags,_ManualMode
                                CALL    MainCheckPhaseA_StateInit
				BRA	MainSelectedAutoModeStateRet
MainSelectedAutoModeState02:
; button pressed, but not long enough
MainSelectedAutoModeState03:

MainSelectedAutoModeStateRet:
				RETURN

;--------------------------------------------------------------------
MainSelectedOFF_ModeStateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_Off
				CALL	LineC_LED_Off
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	SetScreenOFF
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainSelectedOFF_ModeState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainSelectedOFF_ModeState:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainSelectedOFF_ModeState01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainSelectedOFF_ModeState01b
                                BCF     Flag,_FirstEntry
				BRA	MainSelectedOFF_ModeStateRet
MainSelectedOFF_ModeState01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainSelectedOFF_ModeState03
; timeout
; change state
                                CALL    MainManualStateInit
                                BRA     MainSelectedOFF_ModeStateRet
MainSelectedOFF_ModeState01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainSelectedOFF_ModeState01a
; change state
				BSF	Flag,_FirstEntry
				MOVLW	_MainSelectedPhaseA_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainSelectedOFF_ModeStateRet
MainSelectedOFF_ModeState01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainSelectedOFF_ModeState02
; change state
				BSF	PowerFlags,_ManualMode
                                CALL    MainManualOFF_ModeStateInit
				BRA	MainSelectedOFF_ModeStateRet
MainSelectedOFF_ModeState02:
; button pressed, but not long enough
MainSelectedOFF_ModeState03:

MainSelectedOFF_ModeStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualPhaseA_StateInit:
				CALL	SetScreenA
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_ToManual

; connect phase A to output
				CALL	K1_Off	; K1 = connect diesel
				CALL	K2_Off	; C
				CALL	K3_Off	; B
				CALL	K4_On	; A
				CALL	K5_On	; AC source

				BSF	PowerFlags,_ManualMode
				MOVLW	_MainManualPhaseA_State
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainManualPhaseA_State:
; check button
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainManualPhaseA_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainManualPhaseA_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainManualPhaseA_StateRet
MainManualPhaseA_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualPhaseA_State02
; timeout
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	CopyVoltageA_ToLED
; change state
;                                CALL    MainManualStateInit
                                BRA     MainManualPhaseA_StateRet
MainManualPhaseA_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainManualPhaseA_State01a
; change state
				BSF	Flag,_FirstEntry

				BCF	PowerFlags,_ManualMode

				CALL	EverythingOff
				MOVLW	_MainSelectedPhaseA_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainManualPhaseA_StateRet
MainManualPhaseA_State01a:
;                                BTFSS   ManualButtonFlags,_ButtonTimeout
;                                BRA     MainManualPhaseA_State02
; change state
;                                CALL    MainManualPhaseA_StateInit
;                                MOVLW   _MainManualPhaseC_State
;                                CALL    SetMainProcessState
				BRA	MainManualPhaseA_StateRet
MainManualPhaseA_State02:
MainManualPhaseA_StateRet:
				RETURN

;--------------------------------------------------------------------
MainManualPhaseB_StateInit:
				CALL	SetScreenB
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_ToManual

; connect phase B to output
				CALL	K1_Off	; K1 = connect diesel
				CALL	K2_Off	; C
				CALL	K3_On	; B
				CALL	K4_Off	; A
				CALL	K5_On	; AC source

				BSF	PowerFlags,_ManualMode
				MOVLW	_MainManualPhaseB_State
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainManualPhaseB_State:
; check button
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainManualPhaseB_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainManualPhaseB_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainManualPhaseB_StateRet
MainManualPhaseB_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualPhaseB_State02
; timeout
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	CopyVoltageB_ToLED
; change state
;                                CALL    MainManualStateInit
                                BRA     MainManualPhaseB_StateRet
MainManualPhaseB_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainManualPhaseB_State01a
; change state
				BSF	Flag,_FirstEntry

				BCF	PowerFlags,_ManualMode

				CALL	EverythingOff

				MOVLW	_MainSelectedPhaseA_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainManualPhaseB_StateRet
MainManualPhaseB_State01a:
;                                BTFSS   ManualButtonFlags,_ButtonTimeout
;                                BRA     MainManualPhaseB_State02
; change state
;                                CALL    MainManualPhaseB_StateInit
;                                MOVLW   _MainManualPhaseC_State
;                                CALL    SetMainProcessState
				BRA	MainManualPhaseB_StateRet
MainManualPhaseB_State02:
MainManualPhaseB_StateRet:
				RETURN

;--------------------------------------------------------------------
MainManualPhaseC_StateInit:
				CALL	SetScreenC
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_ToManual

; connect phase C to output
				CALL	K1_Off	; K1 = connect diesel
				CALL	K2_On	; C
				CALL	K3_Off	; B
				CALL	K4_Off	; A
				CALL	K5_On	; AC source

				BSF	PowerFlags,_ManualMode
				MOVLW	_MainManualPhaseB_State
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainManualPhaseC_State:
; check button
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainManualPhaseC_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainManualPhaseC_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainManualPhaseC_StateRet
MainManualPhaseC_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualPhaseC_State02
; timeout
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	CopyVoltageC_ToLED
; change state
;                                CALL    MainManualStateInit
                                BRA     MainManualPhaseC_StateRet
MainManualPhaseC_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainManualPhaseC_State01a
; change state
				BSF	Flag,_FirstEntry

				BCF	PowerFlags,_ManualMode

				CALL	EverythingOff

				MOVLW	_MainSelectedPhaseA_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainManualPhaseC_StateRet
MainManualPhaseC_State01a:
;                                BTFSS   ManualButtonFlags,_ButtonTimeout
;                                BRA     MainManualPhaseC_State02
; change state
;                                CALL    MainManualPhaseC_StateInit
;                                MOVLW   _MainManualPhaseC_State
;                                CALL    SetMainProcessState
				BRA	MainManualPhaseC_StateRet
MainManualPhaseC_State02:
MainManualPhaseC_StateRet:
				RETURN

;--------------------------------------------------------------------
MainManualDieselStateInit:
				CALL	SetScreenD
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_ToManual

; 
				CALL	K1_Off	; K1 = connect diesel
				CALL	K2_Off	; C
				CALL	K3_Off	; B
				CALL	K4_Off	; A
				CALL	K5_Off	; AC source

				BSF	PowerFlags,_ManualMode
				MOVLW	_MainManualDieselState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainManualDieselState:
; check button
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainManualDieselState01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainManualDieselState01b
                                BCF     Flag,_FirstEntry
				BRA	MainManualDieselStateRet
MainManualDieselState01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualDieselState02
; timeout
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenD	; CopyVoltageC_ToLED
; change state
;                                CALL    MainManualStateInit
                                BRA     MainManualDieselStateRet
MainManualDieselState01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainManualDieselState01a
; change state
				BSF	Flag,_FirstEntry

				BCF	PowerFlags,_ManualMode

				CALL	EverythingOff

				MOVLW	_MainSelectedPhaseA_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainManualDieselStateRet
MainManualDieselState01a:
;                                BTFSS   ManualButtonFlags,_ButtonTimeout
;                                BRA     MainManualDieselState02
; change state
;                                CALL    MainManualPhaseC_StateInit
;                                MOVLW   _MainManualPhaseC_State
;                                CALL    SetMainProcessState
				BRA	MainManualDieselStateRet
MainManualDieselState02:
MainManualDieselStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualOFF_ModeStateInit:
				CALL	SetScreenOFF
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_ToOff

; 
				CALL	K1_Off	; K1 = connect diesel
				CALL	K2_Off	; C
				CALL	K3_Off	; B
				CALL	K4_Off	; A
				CALL	K5_Off	; AC source

				BSF	PowerFlags,_ManualMode
				MOVLW	_MainManualOFF_ModeState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainManualOFF_ModeState:
; check button
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainManualOFF_ModeState01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainManualOFF_ModeState01b
                                BCF     Flag,_FirstEntry
				BRA	MainManualOFF_ModeStateRet
MainManualOFF_ModeState01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualOFF_ModeState02
; timeout
; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenOFF	;
; change state
;                                CALL    MainManualStateInit
                                BRA     MainManualOFF_ModeStateRet
MainManualOFF_ModeState01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainManualOFF_ModeState01a
; change state
				BSF	Flag,_FirstEntry

				BCF	PowerFlags,_ManualMode

				CALL	EverythingOff

				MOVLW	_MainSelectedPhaseA_StateInit	; next
                                CALL    SetMainProcessState
                                BRA     MainManualOFF_ModeStateRet
MainManualOFF_ModeState01a:
;                                BTFSS   ManualButtonFlags,_ButtonTimeout
;                                BRA     MainManualOFF_ModeState02
; change state
;                                CALL    MainManualPhaseC_StateInit
;                                MOVLW   _MainManualPhaseC_State
;                                CALL    SetMainProcessState
				BRA	MainManualOFF_ModeStateRet
MainManualOFF_ModeState02:
MainManualOFF_ModeStateRet:
				RETURN

;--------------------------------------------------------------------
MainShowPhaseA_StateInit:
				CALL	LineA_LED_On
				CALL	LineB_LED_Off
				CALL	LineC_LED_Off

; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	CopyVoltageA_ToLED
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainShowPhaseA_State
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainShowPhaseA_State:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowPhaseA_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainShowPhaseA_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainShowPhaseA_StateRet
MainShowPhaseA_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainShowPhaseA_State03
; timeout
; change state
                                CALL    MainShowPhaseB_StateInit
                                MOVLW   _MainShowPhaseB_State
                                CALL    SetMainProcessState
                                BRA     MainShowPhaseA_StateRet
MainShowPhaseA_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainShowPhaseA_State01a
; change state
				BSF	Flag,_FirstEntry
				CALL	MainShowPhaseB_StateInit
                                BRA     MainShowPhaseA_StateRet
MainShowPhaseA_State01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainShowPhaseA_State02
; change state
                                CALL    MainSelectedPhaseA_StateInit
				BRA	MainShowPhaseA_StateRet
MainShowPhaseA_State02:
; button pressed, but not long enough
MainShowPhaseA_State03:

MainShowPhaseA_StateRet:
				RETURN

;--------------------------------------------------------------------
MainShowPhaseB_StateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_On
				CALL	LineC_LED_Off

; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	CopyVoltageB_ToLED
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainShowPhaseB_State
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainShowPhaseB_State:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowPhaseB_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainShowPhaseB_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainShowPhaseB_StateRet
MainShowPhaseB_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainShowPhaseB_State03
; timeout
; change state
                                CALL    MainShowPhaseC_StateInit
                                MOVLW   _MainShowPhaseC_State
                                CALL    SetMainProcessState
                                BRA     MainShowPhaseB_StateRet
MainShowPhaseB_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainShowPhaseB_State01a
; change state
				BSF	Flag,_FirstEntry
				CALL	MainShowPhaseC_StateInit
                                BRA     MainShowPhaseB_StateRet
MainShowPhaseB_State01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainShowPhaseA_State02
; change state
                                CALL    MainSelectedPhaseB_StateInit
				BRA	MainShowPhaseB_StateRet
MainShowPhaseB_State02:
; button pressed, but not long enough
MainShowPhaseB_State03:

MainShowPhaseB_StateRet:
				RETURN

;--------------------------------------------------------------------
MainShowPhaseC_StateInit:
				CALL	LineA_LED_Off
				CALL	LineB_LED_Off
				CALL	LineC_LED_On

; disable flash for all screen
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

		                CALL    SetStatusLED_ToReady

				CALL	CopyVoltageC_ToLED
				CALL	SetIdleTimeout
				CALL	ClearElapsedTime
				MOVLW	_MainShowPhaseB_State
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainShowPhaseC_State:
; check buttons
				CALL	CheckManualButton
; wait for the button to be released
                                BTFSC   ManualButtonFlags,_ButtonCurrentlyPressed
                                BRA     MainShowPhaseC_State01
; button not pressed
; check first entry
				BTFSS	Flag,_FirstEntry
				BRA	MainShowPhaseC_State01b
                                BCF     Flag,_FirstEntry
				BRA	MainShowPhaseC_StateRet
MainShowPhaseC_State01b:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainShowPhaseC_State03
; timeout
; change state
MainShowPhaseC_Exit:
; $$$
                                CALL    MainCheckPhaseA_StateInit
                                BRA     MainShowPhaseC_StateRet
MainShowPhaseC_State01:
; button pressed
; check if first entry
                                BTFSC   Flag,_FirstEntry
				BRA	MainShowPhaseC_State01a
; change state
				BSF	Flag,_FirstEntry
                                BRA     MainShowPhaseC_Exit
MainShowPhaseC_State01a:
                                BTFSS   ManualButtonFlags,_ButtonTimeout
                                BRA     MainShowPhaseC_State02
; change state
                                CALL    MainSelectedPhaseB_StateInit
				BRA	MainShowPhaseC_StateRet
MainShowPhaseC_State02:
; button pressed, but not long enough
MainShowPhaseC_State03:

MainShowPhaseC_StateRet:
				RETURN

;--------------------------------------------------------------------
MainManualStateInit:
				CALL	SetStatusLED_ToAlarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

                                MOVLW   _MainManualState
                                CALL    SetMainProcessState

;				CALL	SetScreenStateNumber
				CALL	SetScreenManualMode
				CALL	ManualModeLED_On
				RETURN
;--------------------------------------------------------------------
MainManualState:						;
				CALL	SetScreenManualMode
MainManualStateRet:
				RETURN

;--------------------------------------------------------------------
MainAlarmStateInit:

				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	ManualModeLED_Off

				MOVLW	_MainAlarmState
                                CALL    SetMainProcessState

				CALL	SetAlarmScreenStateNumber
				RETURN
;--------------------------------------------------------------------
MainAlarmState:
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAlarmState00
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAlarmState00c
				BSF	ButtonFlag,_NotManualButton
; $$$
				BRA	MainAlarmState00c
;				BRA	MainAlarmStateRet
MainAlarmState00:
;				BCF	ButtonFlag,_NotStartButton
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
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenToOFF
				CALL	ManualModeLED_Off

		                CALL    SetStatusLED_ToOff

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
CriticalErrorReboot:
CriticalErrorHalt:
				MOVWF	ErrorCode
;				MOVF	ErrorCode,w
				CALL	DisplayErrorCode

				CALL	SetStatusLED_ToAlarm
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
				MOVLW	(1<<0)|(1<<1)|(1<<2)
				MOVWF	LED_EnableFlashFlags

				CALL	InitManualButton

_AlarmTiming			EQU	0x03FF
				MOVLW	HIGH _AlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _AlarmTiming
				MOVWF	ADC_CounterL

				CLRF	TempCounter
				BCF	ClockFlag,_Alarm
CriticalErrorHaltLoop:
				CLRWDT
				CALL	LED_Refresh
				CALL	ProcessStatusLED

				CALL	CheckManualButton
; check Stop button
				BTFSC	ManualButtonFlags,_ButtonCurrentlyPressed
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
				CALL	LED_Refresh
				CALL	ProcessStatusLED
				CALL	CheckManualButton
; check Manual button
				BTFSC	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01

				RESET

;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCode:
				MOVWF	ErrorCode
; display error code
				MOVLW	0x0E
				CALL	GetLED_Digit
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
                        DB      'P','W'
                        DB      'R','C'
                        DB      ' ','d'
                        DB      'e','v'
                        DB      'i','c'
                        DB      'e',' '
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
; "<CR><LF>PWRC> "
LocalPromptMessage:
                        DB      CR,LF
                        DB      'P','W'
                        DB      'R','C'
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
                        DATA    "SHOW_VOLTAGE     - displays power voltages A, B, C "
                        DB      CR,LF
                        DATA    "STATUS           - displays system state  "
                        DB      CR,LF
                        DATA    "AUTO             - automatic mode (autoselect A, B, C) "
                        DB      CR,LF
                        DATA    "MANUAL_A         - select phase A as a source power "
                        DB      CR,LF
                        DATA    "MANUAL_B         - select phase B as a source power "
                        DB      CR,LF
                        DATA    "MANUAL_C         - select phase C as a source power "
                        DB      CR,LF
                        DATA    "TEST_MODE        - debugging (show all source voltages), press ESC to exit "
                        DB      CR,LF
                        DATA    "REBOOT           - restarts the system  "
                        DB      CR,LF
                        DATA    "Parameters: "
                        DB      CR,LF
                        DATA    "Threshold - parameter to detect voltage fluctuations [normally about 35]"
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

;--------------------------------------------------------------------
TerminalTestCommand:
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
EverythingOff:
EmergencyOff:
				CALL	K1_Off
				CALL	K2_Off
				CALL	K3_Off
				CALL	K4_Off
				CALL	K5_Off
				RETURN

;--------------------------------------------------------------------
TerminalShowSensorsCommand:
				CALL	CMD_DisplayCRLF
				MOVLW	'0'
				CALL	CMD_ReaderSendChar
				MOVLW	'x'
				CALL	CMD_ReaderSendChar
;				CALL	ReadREG_DD7
;				CALL	CMD_DisplayHexValue
;				CALL	ReadREG_DD8
;				CALL	CMD_DisplayHexValue
;				MOVF	REG_DD6,w
;				CALL	CMD_DisplayHexValue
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
				BSF	LATB,_PB_ManualLED
				RETURN
;--------------------------------------------------------------------
ManualModeLED_Off:
				BCF	LATB,_PB_ManualLED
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

; write valid EEPROM signature
;	                        CALL    IntEE_Init

; write default EEPROM parameters
;				CALL	InitWithDefaults

	                        MOVLW   HIGH    _EEi_Checksum
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_Checksum
	                        MOVWF   iEE_AddressL

	                        MOVLW   HIGH    _EEi_ChecksumValue
	                        CALL    IntEE_Write
	                        CALL    IncIntEE_Address
	                        MOVLW   LOW     _EEi_ChecksumValue
	                        CALL    IntEE_Write

;	                       CALL    IncIntEE_Address
				RETURN

;--------------------------------------------------------------------
ADC_ProcessInit:
;$$$
; read max. voltage from EEPROM
				MOVLW	_ADC_InitState
				GOTO	SetADC_ProcessState

;--------------------------------------------------------------------
_ADC_Timeout			EQU	0xFFFF
;--------------------------------------------------------------------

ADC_Process:
	                        MOVF    ADC_ProcessState,w

                                MOVLW   _NumberOfADC_ProcessStates
                                SUBWF   ADC_ProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    ADC_BranchError                ; C=0 if (-)
                                MOVF    ADC_ProcessState,w
                                MOVWF   ADC_ProcessOffsetL
                                CLRF    ADC_ProcessOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    ADC_ProcessOffsetL,f
                                RLCF    ADC_ProcessOffsetH,f
                                RLCF    ADC_ProcessOffsetL,f
                                RLCF    ADC_ProcessOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW ADC_BranchTable             ;
                                ADDWF   ADC_ProcessOffsetL,f            ;
                                MOVLW   HIGH ADC_BranchTable		;
                                ADDWFC  ADC_ProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    ADC_ProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
ADC_BranchTable:
_ADC_InitState                  EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 00
                                GOTO    ADC_InitState
_ADC_ConnectA_State             EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_ConnectA_State
_ADC_StartA_State               EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_StartA_State
_ADC_WaitA_State                EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_WaitA_State
_ADC_DoneA_State                EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_DoneA_State
_ADC_ConnectB_State             EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_ConnectB_State
_ADC_StartB_State               EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_StartB_State
_ADC_WaitB_State                EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_WaitB_State
_ADC_DoneB_State                EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_DoneB_State
_ADC_ConnectC_State             EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_ConnectC_State
_ADC_StartC_State               EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_StartC_State
_ADC_WaitC_State                EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_WaitC_State
_ADC_DoneC_State                EQU     ($-ADC_BranchTable)/_NEXT_CMD  ; 01
                                GOTO    ADC_DoneC_State
ADC_BranchTableEnd             	EQU     $
_NumberOfADC_ProcessStates      EQU     (ADC_BranchTableEnd-ADC_BranchTable)/_NEXT_CMD
ADC_BranchError:               
; System error
                                MOVLW   _ADC_BranchError       ; error code
                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetADC_ProcessState:
                                MOVWF   ADC_ProcessState
                                RETURN

;--------------------------------------------------------------------
ADC_InitState:
			BCF	Flag,_DeltaA_Done
			BCF	Flag,_DeltaB_Done
			BCF	Flag,_DeltaC_Done

_DeltaCounter		EQU	D'32'			; D'8', D'16', D'32' supported
			MOVLW	_DeltaCounter
			MOVWF	ADC_PhaseA_Counter
			MOVWF	ADC_PhaseB_Counter
			MOVWF	ADC_PhaseC_Counter

			CLRF	ADC_PhaseA_DeltaSumG
			CLRF	ADC_PhaseA_DeltaSumH
			CLRF	ADC_PhaseA_DeltaSumL


			CLRF	ADC_PhaseB_DeltaSumG
			CLRF	ADC_PhaseB_DeltaSumH
			CLRF	ADC_PhaseB_DeltaSumL


			CLRF	ADC_PhaseC_DeltaSumG
			CLRF	ADC_PhaseC_DeltaSumH
			CLRF	ADC_PhaseC_DeltaSumL

			BCF	Flag,_HighVoltageShutoff

			CLRF	LATA
			MOVLW	_Init_A
			MOVWF	TRISA

; AN7=D,AN6=D,AN5=D,AN4=A,AN3=VR+,AN2=VR-,AN1=A,AN0=A == PCFG3:0=1100
; select acquisition time and conversion clock
; used VREF- on AN2, VREF+ on AN3
			MOVLW	(1<<ADCS2)|(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)
			MOVWF	ADCON1

; select acquisition time and conversion clock
; set A/D oscillator to Fosc/16, channel 0 (AN0)
; ADCS2:0 == 101
			MOVLW	(1<<ADCS0)
			MOVWF	ADCON0			; CHS2:0 == 000 (AN0)

; turn ADC on
			BSF	ADCON0,ADON
			BCF	ADCON0,GO	; stop (for a while)

; clear result
	            	MOVLW   0x00
	            	MOVWF   ADC_MaxH_A
	            	MOVWF   ADC_MaxL_A
	            	MOVWF   ADC_MaxH_B
	            	MOVWF   ADC_MaxL_B
	            	MOVWF   ADC_MaxH_C
	            	MOVWF   ADC_MaxL_C

			CLRF	VoltageH_A
			CLRF	VoltageL_A
			CLRF	VoltageH_B
			CLRF	VoltageL_B
			CLRF	VoltageH_C
			CLRF	VoltageL_C
;ADC_Restart:
;
			MOVLW	_ADC_ConnectA_State
			CALL	SetADC_ProcessState
#if 0
; Read MaxVoltage from EEPROM
			MOVLW	EE_MaxVoltageH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxVoltageH
			MOVLW	EE_MaxVoltageL
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxVoltageL
#endif
				RETURN

;--------------------------------------------------------------------
ADC_ConnectA_State:
			BCF	Flag,_HighVoltageShutoff

;	CALL	SetScreenTo_d00
			MOVLW	(1<<ADCS0)|(1<<ADON)		; Select AN0 channel
			MOVWF	ADCON0

	            	MOVLW   0x00
	            	MOVWF   ADC_MaxH_A
	            	MOVWF   ADC_MaxL_A

_ADC_Interval		EQU	D'350'
			MOVLW	HIGH	_ADC_Interval
			MOVWF	ADC_IntervalCounterH
			MOVLW	LOW	_ADC_Interval
			MOVWF	ADC_IntervalCounterL

			MOVLW	_ADC_StartA_State
			CALL	SetADC_ProcessState

			RETURN

;--------------------------------------------------------------------
ADC_StartA_State:
; start ADC
			BSF	ADCON0,GO

			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL

			MOVLW	_ADC_WaitA_State
			CALL	SetADC_ProcessState
				RETURN

;--------------------------------------------------------------------
ADC_WaitA_State:
;	CALL	SetScreenTo_d01
			BTFSS	ADCON0,NOT_DONE
			GOTO	ADC_WaitA_Fin
;	can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterH,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutErrorA
			GOTO	ADC_WaitA_Ret
ADC_WaitA_Fin:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			MOVF	ADRESL,w
			MOVWF	ADC_DataL
; special check if higher than maximum
#if 1
			MOVF	ADC_DataH,w
			MOVWF	TempH
			MOVF	ADC_DataL,w
			MOVWF	TempL
; divide by 2
			BCF	STATUS,C
			RRCF	TempH,f
			RRCF	TempL,f
; check if > max. voltage
			MOVF	TempH,w
			SUBWF	MaxVoltageH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitA_001
			MOVF	TempL,w
			SUBWF	MaxVoltageL,w
ADC_WaitA_001:
			BTFSC	STATUS,C
			GOTO	ADC_WaitA_002
; no further processing, need urgent shutoff
			BSF	Flag,_HighVoltageShutoff
;			MOVLW	_ADC_Start
;			MOVWF	ADC_State
; prepare result
;;			MOVF	TempH,w
;;			MOVWF	VoltageH
;;			MOVF	TempL,w
;;			MOVWF	VoltageL
;			BSF	LED_Flags,_ADC_ResultUpdated
;			GOTO	ADC_WaitFin1
;			GOTO	ADC_WaitRet
ADC_WaitA_002:
#endif
; find maximun
			MOVF	ADC_MaxH_A,w
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitA_Fin_NZ
			MOVF	ADC_MaxL_A,w
			SUBWF	ADC_DataL,w
ADC_WaitA_Fin_NZ:
			BTFSS	STATUS,C
			GOTO	ADC_WaitA_Fin1
; keep maximum value
			MOVF	ADC_DataH,w
			MOVWF	ADC_MaxH_A
			MOVF	ADC_DataL,w
			MOVWF	ADC_MaxL_A
ADC_WaitA_Fin1:

			MOVLW	_ADC_DoneA_State
			CALL	SetADC_ProcessState
ADC_WaitA_Ret:
			RETURN

ADC_TimeoutErrorA:
;  
	            MOVLW   _ADC_TimeoutError
	    	    GOTO	CriticalErrorReboot

				RETURN
;--------------------------------------------------------------------
ADC_DoneA_State:
;	CALL	SetScreenTo_d02
			DECF	ADC_IntervalCounterL,f
			MOVLW	0xFF
			SUBWF	ADC_IntervalCounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_IntervalCounterH,f
			MOVF	ADC_IntervalCounterL,w
			IORWF	ADC_IntervalCounterH,w
			BTFSS	STATUS,Z
			GOTO	ADC_DoneA_Fin
; interval completed - start new measuring interval
; result is in ADC_MaxH, ADC_MaxL
;;			BSF	LED_Flags,_ADC_ResultUpdated
			MOVF	ADC_MaxH_A,w
			MOVWF	VoltageH_A
			MOVF	ADC_MaxL_A,w
			MOVWF	VoltageL_A
; divide by 2 (result is D'0'..D'511'
			BCF	STATUS,C
			RRCF	VoltageH_A,f
			RRCF	VoltageL_A,f
; got result
#if 1
; addition to check voltage fluctuations
			MOVLW	_DeltaCounter
			SUBWF	ADC_PhaseA_Counter,w
			BZ	ADC_DoneA_S01	; skip first entry
; calculate delta voltage
; compare current and previous value
			MOVF	VoltageH_A,w
			SUBWF	VoltageH_A_Prev,w
			BNZ	ADC_DoneA_Cmp0
			MOVF	VoltageL_A,w
			SUBWF	VoltageL_A_Prev,w
ADC_DoneA_Cmp0:
			BC	ADC_DoneA_Cmp1
			MOVF	VoltageL_A_Prev,w
			SUBWF	VoltageL_A,w
			MOVWF	ADC_PhaseA_DeltaSumL
			MOVF	VoltageH_A_Prev,w
			SUBWFB	VoltageH_A,w
			MOVWF	ADC_PhaseA_DeltaSumH
			BRA	ADC_DoneA_S01
ADC_DoneA_Cmp1:
			MOVF	VoltageL_A,w
			SUBWF	VoltageL_A_Prev,w
			MOVWF	ADC_PhaseA_DeltaSumL
			MOVF	VoltageH_A,w
			SUBWFB	VoltageH_A_Prev,w
			MOVWF	ADC_PhaseA_DeltaSumH
;			BRA	ADC_DoneA_S01
ADC_DoneA_S01:
			DECF	ADC_PhaseA_Counter,f
			BNZ	ADC_DoneA_S0
; calculate final result
			MOVLW	_DeltaCounter
			MOVWF	ADC_PhaseA_Counter
#if _DeltaCounter==D'256'
			MOVLW	0x00
			MOVWF	ADC_PhaseA_DeltaValueH
			MOVF	ADC_PhaseA_DeltaSumH,w
			MOVWF	ADC_PhaseA_DeltaValueL
#else
#if _DeltaCounter==D'32'
			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			MOVF	ADC_PhaseA_DeltaSumH,w
			ANDLW	0x07
			MOVWF	ADC_PhaseA_DeltaValueH
			MOVF	ADC_PhaseA_DeltaSumL,w
			MOVWF	ADC_PhaseA_DeltaValueL
#else
#if _DeltaCounter==D'16'
			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			MOVF	ADC_PhaseA_DeltaSumH,w
			ANDLW	0x0F
			MOVWF	ADC_PhaseA_DeltaValueH
			MOVF	ADC_PhaseA_DeltaSumL,w
			MOVWF	ADC_PhaseA_DeltaValueL
#else
#if _DeltaCounter==D'8'
			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			RRCF	ADC_PhaseA_DeltaSumH,w
			RRCF	ADC_PhaseA_DeltaSumL,w

			MOVF	ADC_PhaseA_DeltaSumH,w
			ANDLW	0x1F
			MOVWF	ADC_PhaseA_DeltaValueH
			MOVF	ADC_PhaseA_DeltaSumL,w
			MOVWF	ADC_PhaseA_DeltaValueL
#else
	ERROR
#endif
#endif
#endif
#endif
			BSF	Flag,_DeltaA_Done
			CLRF	ADC_PhaseA_DeltaSumG
			CLRF	ADC_PhaseA_DeltaSumH
			CLRF	ADC_PhaseA_DeltaSumL
;			BRA	ADC_DoneA_S0
ADC_DoneA_S0:
			MOVF	VoltageH_A,w
			MOVWF	VoltageH_A_Prev
			MOVF	VoltageL_A,A
			MOVWF	VoltageL_A_Prev
			BRA	ADC_DoneA_S1
ADC_DoneA_S1:
#endif
			MOVLW	_ADC_ConnectB_State
			CALL	SetADC_ProcessState
			BRA	ADC_DoneA_StateRet
ADC_DoneA_Fin:
; continue measuring
			MOVLW	_ADC_StartA_State
			CALL	SetADC_ProcessState
			BRA	ADC_DoneA_StateRet
;ResultRangeError:
;			MOVLW	_BCD_ResultRangeError
;			GOTO	CriticalError
ADC_DoneA_StateRet:
			RETURN

;--------------------------------------------------------------------
ADC_ConnectB_State:
;	CALL	SetScreenTo_d00
			MOVLW	(1<<ADCS0)|(1<<ADON)|(1<<CHS0)		; Select AN1 channel
			MOVWF	ADCON0

	            	MOVLW   0x00
	            	MOVWF   ADC_MaxH_B
	            	MOVWF   ADC_MaxL_B

;_ADC_Interval		EQU	D'350'
			MOVLW	HIGH	_ADC_Interval
			MOVWF	ADC_IntervalCounterH
			MOVLW	LOW	_ADC_Interval
			MOVWF	ADC_IntervalCounterL

			MOVLW	_ADC_StartB_State
			CALL	SetADC_ProcessState

			RETURN

;--------------------------------------------------------------------
ADC_StartB_State:
; start ADC
			BSF	ADCON0,GO

			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL

			MOVLW	_ADC_WaitB_State
			CALL	SetADC_ProcessState
				RETURN

;--------------------------------------------------------------------
ADC_WaitB_State:
;	CALL	SetScreenTo_d01
			BTFSS	ADCON0,NOT_DONE
			GOTO	ADC_WaitB_Fin
;	can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterH,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutErrorB
			GOTO	ADC_WaitB_Ret
ADC_WaitB_Fin:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			MOVF	ADRESL,w
			MOVWF	ADC_DataL
; special check if higher than maximum
#if 1
			MOVF	ADC_DataH,w
			MOVWF	TempH
			MOVF	ADC_DataL,w
			MOVWF	TempL
; divide by 2
			BCF	STATUS,C
			RRCF	TempH,f
			RRCF	TempL,f
; check if > max. voltage
			MOVF	TempH,w
			SUBWF	MaxVoltageH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitB_001
			MOVF	TempL,w
			SUBWF	MaxVoltageL,w
ADC_WaitB_001:
			BTFSC	STATUS,C
			GOTO	ADC_WaitB_002
; no further processing, need urgent shutoff
			BSF	Flag,_HighVoltageShutoff
;			MOVLW	_ADC_Start
;			MOVWF	ADC_State
; prepare result
;;			MOVF	TempH,w
;;			MOVWF	VoltageH
;;			MOVF	TempL,w
;;			MOVWF	VoltageL
;			BSF	LED_Flags,_ADC_ResultUpdated
;			GOTO	ADC_WaitB_Fin1
;			GOTO	ADC_WaitB_Ret
ADC_WaitB_002:
#endif
; find maximun
			MOVF	ADC_MaxH_B,w
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitB_Fin_NZ
			MOVF	ADC_MaxL_B,w
			SUBWF	ADC_DataL,w
ADC_WaitB_Fin_NZ:
			BTFSS	STATUS,C
			GOTO	ADC_WaitB_Fin1
; keep maximum value
			MOVF	ADC_DataH,w
			MOVWF	ADC_MaxH_B
			MOVF	ADC_DataL,w
			MOVWF	ADC_MaxL_B
ADC_WaitB_Fin1:

			MOVLW	_ADC_DoneB_State
			CALL	SetADC_ProcessState
ADC_WaitB_Ret:
			RETURN

ADC_TimeoutErrorB:
;  
	            MOVLW   _ADC_TimeoutError
	    	    GOTO	CriticalErrorReboot

				RETURN
;--------------------------------------------------------------------
ADC_DoneB_State:
;	CALL	SetScreenTo_d02
			DECF	ADC_IntervalCounterL,f
			MOVLW	0xFF
			SUBWF	ADC_IntervalCounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_IntervalCounterH,f
			MOVF	ADC_IntervalCounterL,w
			IORWF	ADC_IntervalCounterH,w
			BTFSS	STATUS,Z
			GOTO	ADC_DoneB_Fin
; interval completed - start new measuring interval
; result is in ADC_MaxH, ADC_MaxL
;;			BSF	LED_Flags,_ADC_ResultUpdated
			MOVF	ADC_MaxH_B,w
			MOVWF	VoltageH_B
			MOVF	ADC_MaxL_B,w
			MOVWF	VoltageL_B
; divide by 2 (result is D'0'..D'511'
			BCF	STATUS,C
			RRCF	VoltageH_B,f
			RRCF	VoltageL_B,f
; got result, switch to next channel
			MOVLW	_ADC_ConnectC_State
			CALL	SetADC_ProcessState
			BRA	ADC_DoneB_StateRet
ADC_DoneB_Fin:
; continue measuring channel B
			MOVLW	_ADC_StartB_State
			CALL	SetADC_ProcessState
			RETURN
;ResultRangeError:
;			MOVLW	_BCD_ResultRangeError
;			GOTO	CriticalError
ADC_DoneB_StateRet:
			RETURN

;--------------------------------------------------------------------
ADC_ConnectC_State:
;	CALL	SetScreenTo_d00
			MOVLW	(1<<ADCS0)|(1<<ADON)|(1<<CHS2)		; Select PA5/AN4 channel
			MOVWF	ADCON0

	            	MOVLW   0x00
	            	MOVWF   ADC_MaxH_C
	            	MOVWF   ADC_MaxL_C

;_ADC_Interval		EQU	D'350'
			MOVLW	HIGH	_ADC_Interval
			MOVWF	ADC_IntervalCounterH
			MOVLW	LOW	_ADC_Interval
			MOVWF	ADC_IntervalCounterL

			MOVLW	_ADC_StartC_State
			CALL	SetADC_ProcessState

			RETURN

;--------------------------------------------------------------------
ADC_StartC_State:
; start ADC
			BSF	ADCON0,GO

			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL

			MOVLW	_ADC_WaitC_State
			CALL	SetADC_ProcessState
				RETURN

;--------------------------------------------------------------------
ADC_WaitC_State:
;	CALL	SetScreenTo_d01
			BTFSS	ADCON0,NOT_DONE
			GOTO	ADC_WaitC_Fin
;	can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterH,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutErrorC
			GOTO	ADC_WaitC_Ret
ADC_WaitC_Fin:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			MOVF	ADRESL,w
			MOVWF	ADC_DataL
; special check if higher than maximum
#if 1
			MOVF	ADC_DataH,w
			MOVWF	TempH
			MOVF	ADC_DataL,w
			MOVWF	TempL
; divide by 2
			BCF	STATUS,C
			RRCF	TempH,f
			RRCF	TempL,f
; check if > max. voltage
			MOVF	TempH,w
			SUBWF	MaxVoltageH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitC_001
			MOVF	TempL,w
			SUBWF	MaxVoltageL,w
ADC_WaitC_001:
			BTFSC	STATUS,C
			GOTO	ADC_WaitC_002
; no further processing, need urgent shutoff
			BSF	Flag,_HighVoltageShutoff
;			MOVLW	_ADC_Start
;			MOVWF	ADC_State
; prepare result
;;			MOVF	TempH,w
;;			MOVWF	VoltageH
;;			MOVF	TempL,w
;;			MOVWF	VoltageL
;			BSF	LED_Flags,_ADC_ResultUpdated
;			GOTO	ADC_WaitC_Fin1
;			GOTO	ADC_WaitC_Ret
ADC_WaitC_002:
#endif
; find maximun
			MOVF	ADC_MaxH_C,w
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	ADC_WaitC_Fin_NZ
			MOVF	ADC_MaxL_C,w
			SUBWF	ADC_DataL,w
ADC_WaitC_Fin_NZ:
			BTFSS	STATUS,C
			GOTO	ADC_WaitC_Fin1
; keep maximum value
			MOVF	ADC_DataH,w
			MOVWF	ADC_MaxH_C
			MOVF	ADC_DataL,w
			MOVWF	ADC_MaxL_C
ADC_WaitC_Fin1:

			MOVLW	_ADC_DoneC_State
			CALL	SetADC_ProcessState
ADC_WaitC_Ret:
			RETURN

ADC_TimeoutErrorC:
;  
	            MOVLW   _ADC_TimeoutError
	    	    GOTO	CriticalErrorReboot

				RETURN
;--------------------------------------------------------------------
ADC_DoneC_State:
;	CALL	SetScreenTo_d02
			DECF	ADC_IntervalCounterL,f
			MOVLW	0xFF
			SUBWF	ADC_IntervalCounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_IntervalCounterH,f
			MOVF	ADC_IntervalCounterL,w
			IORWF	ADC_IntervalCounterH,w
			BTFSS	STATUS,Z
			GOTO	ADC_DoneC_Fin
; interval completed - start new measuring interval
; result is in ADC_MaxH, ADC_MaxL
;;			BSF	LED_Flags,_ADC_ResultUpdated
			MOVF	ADC_MaxH_C,w
			MOVWF	VoltageH_C
			MOVF	ADC_MaxL_C,w
			MOVWF	VoltageL_C
; divide by 2 (result is D'0'..D'511'
			BCF	STATUS,C
			RRCF	VoltageH_C,f
			RRCF	VoltageL_C,f
; got result, switch to next channel
			MOVLW	_ADC_ConnectA_State
			CALL	SetADC_ProcessState
			BRA	ADC_DoneC_StateRet
ADC_DoneC_Fin:
; continue measuring channel C
			MOVLW	_ADC_StartC_State
			CALL	SetADC_ProcessState
			RETURN
;ResultRangeError:
;			MOVLW	_BCD_ResultRangeError
;			GOTO	CriticalError
ADC_DoneC_StateRet:
			RETURN

;--------------------------------------------------------------------
TerminalShowVoltageCommand:
			CALL	CMD_DisplayCRLF
; channel A
			MOVLW	'A'
			CALL	CMD_ReaderSendChar
			MOVLW	':'
			CALL	CMD_ReaderSendChar

				MOVF	VoltageH_A,w
				MOVWF	BinH
				MOVF	VoltageL_A,w
				MOVWF	BinL

				CALL	BIN2BCD

                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    TerminalShowEventsRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    TerminalShowEventsRangeError


				MOVF	bcd2,w
				CALL	CMD_DisplayHex01T	; first digit
				MOVF	bcd3,w
				CALL	CMD_DisplayHexValue	; second and third digit
			MOVLW	'V'
			CALL	CMD_ReaderSendChar
			MOVLW	' '
			CALL	CMD_ReaderSendChar
; show delta voltage (if available)
			BTFSS	Flag,_DeltaA_Done
			BRA	TSVC_Skip01
			MOVLW	'd'
			CALL	CMD_ReaderSendChar
			MOVLW	':'
			CALL	CMD_ReaderSendChar
			MOVLW	'0'
			CALL	CMD_ReaderSendChar
			MOVLW	'x'
			CALL	CMD_ReaderSendChar
			MOVF	ADC_PhaseA_DeltaValueH,w
			CALL	CMD_DisplayHexValue
			MOVF	ADC_PhaseA_DeltaValueL,w
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar
			MOVLW	' '
			CALL	CMD_ReaderSendChar
TSVC_Skip01:
; channel B
			MOVLW	'B'
			CALL	CMD_ReaderSendChar
			MOVLW	':'
			CALL	CMD_ReaderSendChar

				MOVF	VoltageH_B,w
				MOVWF	BinH
				MOVF	VoltageL_B,w
				MOVWF	BinL

				CALL	BIN2BCD

                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    TerminalShowEventsRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    TerminalShowEventsRangeError


				MOVF	bcd2,w
				CALL	CMD_DisplayHex01T	; first digit
				MOVF	bcd3,w
				CALL	CMD_DisplayHexValue	; second and third digit
			MOVLW	'V'
			CALL	CMD_ReaderSendChar
			MOVLW	' '
			CALL	CMD_ReaderSendChar
; channel C
			MOVLW	'C'
			CALL	CMD_ReaderSendChar
			MOVLW	':'
			CALL	CMD_ReaderSendChar

				MOVF	VoltageH_C,w
				MOVWF	BinH
				MOVF	VoltageL_C,w
				MOVWF	BinL

				CALL	BIN2BCD

                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    TerminalShowEventsRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    TerminalShowEventsRangeError


				MOVF	bcd2,w
				CALL	CMD_DisplayHex01T	; first digit
				MOVF	bcd3,w
				CALL	CMD_DisplayHexValue	; second and third digit
			MOVLW	'V'
			CALL	CMD_ReaderSendChar

			CALL	CMD_DisplayCRLF
			
				RETURN

TerminalShowEventsRangeError:
			MOVLW	_BCD_RangeError
			GOTO	CriticalErrorReboot


;--------------------------------------------------------------------
K1_Off:
				BCF	LATE,_PE_K1
				RETURN
;--------------------------------------------------------------------
K1_On:
				BSF	LATE,_PE_K1
				RETURN
;--------------------------------------------------------------------
ToggleK1:
				BTG	LATE,_PE_K1
				RETURN
;--------------------------------------------------------------------
K2_Off:
				BCF	LATC,_PC_K2
				RETURN
;--------------------------------------------------------------------
K2_On:
				BSF	LATC,_PC_K2
				RETURN
;--------------------------------------------------------------------
ToggleK2:
				BTG	LATC,_PC_K2
				RETURN
;--------------------------------------------------------------------
K3_Off:
				BCF	LATC,_PC_K3
				RETURN
;--------------------------------------------------------------------
K3_On:
				BSF	LATC,_PC_K3
				RETURN
;--------------------------------------------------------------------
ToggleK3:
				BTG	LATC,_PC_K3
				RETURN
;--------------------------------------------------------------------
K4_Off:
				BCF	LATC,_PC_K4
				RETURN
;--------------------------------------------------------------------
K4_On:
				BSF	LATC,_PC_K4
				RETURN
;--------------------------------------------------------------------
ToggleK4:
				BTG	LATC,_PC_K4
				RETURN
;--------------------------------------------------------------------
K5_Off:
				BCF	LATE,_PE_K5
				RETURN
;--------------------------------------------------------------------
K5_On:
				BSF	LATE,_PE_K5
				RETURN
;--------------------------------------------------------------------
ToggleK5:
				BTG	LATE,_PE_K5
				RETURN

;--------------------------------------------------------------------
D2_On:
				BSF	LATE,_PB_D2
				RETURN
;--------------------------------------------------------------------
D2_Off:
				BCF	LATE,_PB_D2
				RETURN
;--------------------------------------------------------------------
D3_On:
				BSF	LATE,_PB_D3
				RETURN
;--------------------------------------------------------------------
D3_Off:
				BCF	LATE,_PB_D3
				RETURN

;--------------------------------------------------------------------
; write ActualVoltage value (ActualVoltageH, ActualVoltageL to LED area in decimal)
CopyVoltageA_ToLED:
                                MOVF    VoltageH_A,w
                                MOVWF   BinH
                                MOVF    VoltageL_A,w
                                MOVWF   BinL
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
; write ActualVoltage value (ActualVoltageH, ActualVoltageL to LED area in decimal)
CopyVoltageB_ToLED:
                                MOVF    VoltageH_B,w
                                MOVWF   BinH
                                MOVF    VoltageL_B,w
                                MOVWF   BinL
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
; write ActualVoltage value (ActualVoltageH, ActualVoltageL to LED area in decimal)
CopyVoltageC_ToLED:
                                MOVF    VoltageH_C,w
                                MOVWF   BinH
                                MOVF    VoltageL_C,w
                                MOVWF   BinL
                                GOTO    CopyBinToLED

;--------------------------------------------------------------------
CopyBinToLED:
                                CALL    BIN2BCD
                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    ResultRangeError
                                MOVF    bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0
                                SWAPF   bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    bcd2,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
                                RETURN

;--------------------------------------------------------------------
ResultRangeError:
				MOVLW	_BCD_ResultRangeError
				GOTO	CriticalErrorHalt

;--------------------------------------------------------------------
LineA_LED_On:
				BSF	LATC,_PC_LED_LineA
				RETURN
;--------------------------------------------------------------------
LineB_LED_On:
				BSF	LATC,_PC_LED_LineB
				RETURN
;--------------------------------------------------------------------
LineC_LED_On:
				BSF	LATC,_PC_LED_LineC
				RETURN

;--------------------------------------------------------------------
LineA_LED_Off:
				BCF	LATC,_PC_LED_LineA
				RETURN
;--------------------------------------------------------------------
LineB_LED_Off:
				BCF	LATC,_PC_LED_LineB
				RETURN
;--------------------------------------------------------------------
LineC_LED_Off:
				BCF	LATC,_PC_LED_LineC
				RETURN

;--------------------------------------------------------------------
InverterLED_On:
				BSF	LATB,_PB_InverterLED
				RETURN
;--------------------------------------------------------------------
InverterLED_Off:
				BCF	LATB,_PB_InverterLED
				RETURN

;--------------------------------------------------------------------
GenLED_On:
				BSF	LATB,_PB_GenLED
				RETURN
;--------------------------------------------------------------------
GenLED_Off:
				BCF	LATB,_PB_GenLED
				RETURN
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
; Set screen to " A“"
SetScreenAutoMode:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				CALL	GetSym_y
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to " P“"
SetScreenManualMode:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
				CALL	GetSym_P
                                MOVWF   LED_Digit1
				CALL	GetSym_y
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to "OFF"
SetScreenOFF:
				MOVLW	0x00
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to "  A"
SetScreenA:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to "  B"
SetScreenB:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				MOVLW	0x0B
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to "  C"
SetScreenC:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				MOVLW	0x0C
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
; Set screen to "  d"
SetScreenD:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				MOVLW	0x0D
				CALL	GetLED_Digit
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

#if 0
;--------------------------------------------------------------------
ManualLED_On:
				BSF	LATG,_PB_ManualLED
				RETURN
;--------------------------------------------------------------------
ManualLED_Off:
				BSF	LATG,_PB_ManualLED
				RETURN
#else
; used here as STATUS LED
#endif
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
				MOVLW	(1<<ADCS2)|(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)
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
