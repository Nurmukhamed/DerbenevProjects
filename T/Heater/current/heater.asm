; Date: 2011-0211a
;----------------------- Project 'T\Heater' --------------------------
; Status: initial

#define TEST_MODE	0
#define TEST_MODE1	0	; for timing

#define CLOCK   D'7372800'      ; 7.3728MHz
#define PIC18F452   1
#define	_EEi_Size		0x0100

#if 0
#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '1'
#define VERSION_STRING04        '1'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '2'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '1'
#define VERSION_STRING10        'a'
#endif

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
        CONFIG  CPB=ON, CPD=OFF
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
IntHandle:
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.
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

_TMR0_PreloadValue		SET	0xFFFF-D'18432'+1-D'36'
				MOVLW	HIGH	_TMR0_PreloadValue
				MOVWF	TMR0H
				MOVLW	LOW	_TMR0_PreloadValue
				MOVWF	TMR0L


			BTFSS	INTCON,TMR0IE
			BRA	IntHandle002f
			BTFSS	INTCON,TMR0IF
			BRA	IntHandle002f
; 1/10 seconds
			BSF	Flag,_Tenth
			INCF	iRT_Seconds100,f
			MOVF	iRT_Seconds100,w
			SUBLW	D'99'
			BC	IntHandle002
			MOVLW	D'1'
			MOVWF	iRT_Seconds100

			MOVF	iRT_Seconds,w
			CALL	iIncBCD
			MOVWF	iRT_Seconds
			SUBLW	0x59
			BC	IntHandle002
			CLRF	iRT_Seconds
; inc. minutes
			MOVF	iRT_Minutes,w
			CALL	iIncBCD
			MOVWF	iRT_Minutes
			SUBLW	0x59
			BC	IntHandle002
			CLRF	iRT_Seconds
IntHandle002:
			BCF	INTCON,TMR0IF	; clear flags
IntHandle002f:

#if 0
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
;#include        "hw_ports.asm"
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
;#include	"bcd2bin.asm"
                  
;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit
;	                        CALL    IntEE_Init
				CALL 	PowerupDelay


			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

;MainMenu:
				CALL	PWM_Off
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready
				CALL	LED_RefreshInit
		                CALL    MainProcessInit

;				CALL	EnableInterrupts
#if 1
				MOVLW	0x06
				CALL	GetLED_Digit
                                MOVWF   LED_Digit6

				MOVLW	0x05
				CALL	GetLED_Digit
                                MOVWF   LED_Digit5

				MOVLW	0x04
				CALL	GetLED_Digit
                                MOVWF   LED_Digit4

				MOVLW	0x03
				CALL	GetLED_Digit
                                MOVWF   LED_Digit3

				MOVLW	0x02
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2


				MOVLW	0x01
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1


				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
#endif

#if 0
_Duty1	EQU	D'1'
				MOVLW	HIGH	_Duty1
				MOVWF	PWM_DutyCycleH
				MOVLW	LOW	_Duty1
				MOVWF	PWM_DutyCycleL
				CALL	PWM_On
			CLRF	iRT_Seconds
				CALL	PrepareForInterrupts

			CLRF	iRT_Seconds
TestLoop:
		MOVF	iRT_Seconds,w
		MOVWF	HexValue
		SWAPF	HexValue,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_Digit6
		MOVF	HexValue,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_Digit5

				CALL	Refresh0
				CLRWDT
				CALL	Refresh1
				NOP
				CALL	Refresh2
				NOP
				CALL	Refresh3
				NOP
				CALL	Refresh4
				NOP
				CALL	Refresh5
				NOP
				CALL	Refresh6
				BRA	TestLoop
#endif


;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT

	        	        CALL    ProcessStatusLED
				CALL	LED_Refresh
	    		        CALL    MainProcess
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
_MainBeginState                 EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainBeginState
_MainReadyState                 EQU     ($-MainProcessBranchTable)/_NEXT_CMD	;
                                GOTO    MainReadyState                           
_MainSetIntervalNumberState     EQU     ($-MainProcessBranchTable)/_NEXT_CMD	;
                                GOTO    MainSetIntervalNumberState
_MainSetIntervalValueState      EQU     ($-MainProcessBranchTable)/_NEXT_CMD	;
                                GOTO    MainSetIntervalValueState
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
	                        CALL    InitStartButton
	                        CALL    InitPlusButton
	                        CALL    InitMinusButton
	                        CALL    InitTempButton

				CLRF	PWM_DutyCycleH
				CLRF	PWM_DutyCycleL

				CLRF	LED_EnableFlashFlags

				CALL	MainBeginStateInit
				RETURN

;--------------------------------------------------------------------
MainBeginStateInit:
				CALL	SetPowerupScreen

				CALL	SetPowerupTimeTimeout
				CALL	ClearElapsedTime

				MOVLW	_MainBeginState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainBeginState:
; check Start button
				CALL	CheckStartButton
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainBeginState01
				
				CALL	MainSetIntervalNumberStateInit
				BRA	MainBeginStateRet
MainBeginState01:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainBeginState02
; timeout
				BCF	Flag,_Tenth
				MOVLW	0x02
				MOVWF	CurrentIntervalNumber

				BSF	Flag,_IntervalNumberModified
				CALL	Bin2BCD_All

				CALL	MainReadyStateInit
				BRA	MainBeginStateRet
MainBeginState02:
MainBeginStateRet:
				RETURN

;--------------------------------------------------------------------
MainReadyStateInit:
				MOVLW	_MainReadyState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainReadyState:							; #1
MainReadyStateRet:
				RETURN

;--------------------------------------------------------------------
MainSetIntervalNumberStateInit:
				BCF	Flag,_Tenth
				MOVLW	0x01
				MOVWF	CurrentIntervalNumber

				BSF	Flag,_IntervalNumberModified
				CALL	Bin2BCD_All

				BSF	LED_EnableFlashFlags,3
				BSF	LED_EnableFlashFlags,2

				MOVLW	_MainSetIntervalNumberState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainSetIntervalNumberState:
				RETURN

;--------------------------------------------------------------------
MainSetIntervalValueState:
				RETURN

;--------------------------------------------------------------------
; in:  CurrentIntervalNumber
; out: CurrentIntervalTime
ReadIntervalTime:
; calculate memory location for time setting of current state
				MOVLW	_EEi_TimingArea
				ADDWF	CurrentIntervalNumber,w
				MOVWF	iEE_AddressL
				CALL	IntEE_Read
				MOVWF	CurrentIntervalTime
				RETURN

;--------------------------------------------------------------------
Bin2BCD_All:
				BTFSS	Flag,_IntervalNumberModified
				BRA	Bin2BCD_All01

				CALL	ReadIntervalTime

				BCF	Flag,_IntervalNumberModified
Bin2BCD_All01:
; show interval number
				MOVF	CurrentIntervalNumber,w
				MOVWF	BinL
				CLRF	BinH
				CALL	BIN2BCD
				MOVF	bcd3,w
				MOVWF	BCD_Value

				MOVF	BCD_Value,w
				ANDLW	0Fh
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit2
				SWAPF	BCD_Value,w
				ANDLW	0Fh
				CALL	GetLED_Digit
				MOVWF	LED_Digit3

				MOVF	CurrentIntervalTime,w
				ANDLW	0Fh
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit0
				SWAPF	CurrentIntervalTime,w
				ANDLW	0Fh
				CALL	GetLED_Digit
				MOVWF	LED_Digit1
; show PWM setting (decimal)
				MOVF	PWM_DutyCycleH,w
				MOVWF	BinH
				MOVF	PWM_DutyCycleL,w
				MOVWF	BinL
				CALL	BIN2BCD
				SWAPF	bcd2,w
				ANDLW	0x0F
				BNZ	PWM_RangeError
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit6
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit5
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit4
				RETURN
PWM_RangeError:
				MOVLW	0x00	; $$$
				GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; Set screen to "    "
ClearScreen:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit6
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
                                MOVWF   LED_Digit6
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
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

;;				CALL	InitStopButton

_AlarmTiming			EQU	0x03FF
				MOVLW	HIGH _AlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _AlarmTiming
				MOVWF	ADC_CounterL

				CLRF	TempCounter
				BCF	ClockFlag,_Alarm
CriticalErrorHaltLoop:
				CALL	LED_Refresh
				CALL	ProcessStatusLED

;;				CALL	CheckStartButton
; check Stop button
;;				BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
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
;				CALL	AlarmSoundOn
				BTFSC	ClockFlag,_Alarm
				CALL	PWM_Off
CriticalErrorHaltLoop01:
				GOTO	CriticalErrorHaltLoop
; STOP button pressed, waiting for its release
CriticalErrorHaltLoopStop:
; disable LED flashing
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags
CriticalErrorHaltLoopStop01:
				CALL	LED_Refresh
				CALL	ProcessStatusLED
;;				CALL	CheckStopButton
; check Stop button
				BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01

				RESET

;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCode:
;				MOVWF	ErrorCode
; display error code
				MOVLW	0x0E
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit6
				CALL	GetSym_r
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
				CALL	GetSym_Space
                                MOVWF   LED_Digit3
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

#if 0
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
#endif
;--------------------------------------------------------------------
; in: PWM_DutyCycleH, PWM_DutyCycleL : 0..D'1023'
; frequency is about 450Hz, resoultion is about 2us
PWM_On:
; initialize HW PWM
				MOVLW	(1<<T2CKPS1)|(1<<T2CKPS0) ; prescaler is D'16'
				MOVWF	T2CON

; set PWM duty cycle
				CLRF	CCP2CON
				MOVF	PWM_DutyCycleH,w
				ANDLW	0xFC
				BNZ	PWM_On_Err
				
				MOVLW	(1<<CCP1M3)|(1<<CCP1M2)
; DC2B1 and DC2B0 == PWM lower bits
				BTFSC	PWM_DutyCycleL,1
				IORLW	(1<<DC2B1)
				BTFSC	PWM_DutyCycleL,0
				IORLW	(1<<DC2B0)
				MOVWF	CCP2CON

; set duty cycle (CCP2X and CCP2Y bits of CCP2CON are used to form 10-bit value)
				MOVF	PWM_DutyCycleL,w
				MOVWF	temp
				BCF	STATUS,C
				RRCF	temp,f
				BCF	STATUS,C
				RRCF	temp,f
				BTFSC	PWM_DutyCycleH,0
				BSF	temp,6
				BTFSC	PWM_DutyCycleH,1
				BSF	temp,7
				MOVF	temp,w
				MOVWF	CCPR2L
; set period

				MOVLW	0xFF
				MOVWF	PR2

; enable TMR2 for PWM
				BSF	T2CON,TMR2ON
				RETURN
PWM_On_Err:
				MOVLW	0x00
				GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
PWM_Off:
				CLRF	CCP2CON
				BCF	T2CON,TMR2ON
				RETURN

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
SetDefaultsHard:
;	                        CALL    IntEE_Init

				MOVLW	_EE_TimingAreaSize
				MOVWF	ByteCounter

	                        MOVLW   HIGH    _EEi_TimingArea
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_TimingArea
	                        MOVWF   iEE_AddressL
SetDefaultsHard01:
				CLRWDT

				MOVLW	0x00			; default value
	                        CALL    IntEE_Write
	                        CALL    IncIntEE_Address

				DECFSZ	ByteCounter,f
				BRA	SetDefaultsHard01

; write valid EEPROM signature
;	                        CALL    IntEE_Init

	                        MOVLW   HIGH    _EEi_Checksum
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_Checksum
	                        MOVWF   iEE_AddressL

	                        MOVLW   HIGH    _EEi_ChecksumValue
	                        CALL    IntEE_Write
	                        CALL    IncIntEE_Address
	                        MOVLW   LOW     _EEi_ChecksumValue
	                        CALL    IntEE_Write

				RETURN

;--------------------------------------------------------------------
PrepareForInterrupts:
; preload TMR0
; TMR0 prescaler not assigned
				MOVLW	(1<<PSA)
				MOVWF	T0CON
; preload TMR0
_TMR0_PreloadValue		SET	0xFFFF-D'18432'+1
				MOVLW	HIGH	_TMR0_PreloadValue
				MOVWF	TMR0H
				MOVLW	LOW	_TMR0_PreloadValue
				MOVWF	TMR0L
				BCF	INTCON,TMR0IF	; clear flags
				BSF	INTCON,TMR0IE	; enable TMR0 interrupt
; enable interrupts
				BSF	INTCON,GIE
; start TMR0
				BSF	T0CON,TMR0ON
				RETURN

;--------------------------------------------------------------------
EmergencyOff:
				CLRF	PWM_DutyCycleH
				CLRF	PWM_DutyCycleL
				CALL	PWM_On
				RETURN

;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
iIncBCD:
                                MOVWF   i_temp
; check range
; L
                                MOVLW   0x0F
                                ANDWF   i_temp,w
                                SUBLW   0x09
                                BTFSS   STATUS,C
                                GOTO    iBCD_RangeError
; check H
                                SWAPF   i_temp,w
                                ANDLW   0x0F
                                SUBLW   0x09
                                BTFSS   STATUS,C
                                GOTO    iBCD_RangeError
; valid range (0..9)
                                INCF    i_temp,f
                                MOVLW   0x0F
                                ANDWF   i_temp,w
                                SUBLW   0x0A
                                BTFSS   STATUS,Z
                                GOTO    iIncBCD_01
; overflow
                                MOVLW   0xF0
                                ANDWF   i_temp,f
                                MOVLW   0x10
                                ADDWF   i_temp,f
; check
                                SWAPF   i_temp,w
                                ANDLW   0x0F
                                SUBLW   0x0A
                                BTFSS   STATUS,Z
                                GOTO    iIncBCD_02
; overflow
                                MOVLW   0x0F
                                ANDWF   i_temp,f
                                GOTO    iIncBCD_03
iIncBCD_01:
                                NOP
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    $+_NEXT_CMD_REL
                                GOTO    iIncBCD_Ret
iIncBCD_02:
                                NOP
                                GOTO    $+_NEXT_CMD_REL
iIncBCD_03:
                                NOP
iIncBCD_Ret:
                                MOVF    i_temp,w
				BCF	STATUS,Z
                                RETURN

;--------------------------------------------------------------------
iBCD_RangeError:
                                MOVLW   _iBCD_RangeError
                                GOTO    CriticalErrorHalt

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
