; Date: 2012-0308a
;----------------------- Project 'T\WaterMin' --------------------------
; Status: in progress

#define TEST_MODE	0
#define TEST_MODE1	0	; for timing

#define CLOCK   D'7372800'      ; 7.3728MHz
#define PIC18F452   1
#define	_EEi_Size		0x0100

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '1'
#define VERSION_STRING04        '1'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '1'
#define VERSION_STRING07        '0'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '6'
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
#include    "wm_const.asm"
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
;;                        BTFSC   PIE1,RCIE
;;                        GOTO    RX_IntHandle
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
#include        "status_led.asm"
#include	"eei452.asm"
#include	"eei_map.asm"
#include	"eei_proc.asm"
#include	"but1p18.asm"
#include	"ds1307.asm"
#include	"lcd_wh1602.asm"
#include	"timeout.asm"
#include	"bcd_msc.asm"
#include	"bin2bcd1.asm"
#include	"bcd2bin.asm"
#include	"dly_p18.asm"
#include	"encoder.asm"
                  
;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit
	                        CALL    IntEE_Init
				CALL 	PowerupDelay

			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

;MainMenu:
				CALL	AlarmSoundOff
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready
		                CALL    MainProcessInit

				CALL	DS1307_Init

				CALL	LCD_Init
				CALL	InitEncoder

;;				CALL	SetPowerupScreen
;;				CALL	DisplayPowerupScreen

;				CALL	EnableInterrupts

;	CALL	AlarmSoundOn
;	CALL	SetScreenAutoMode

;				CALL	ClearScreen

;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT
				CALL	CheckVentilationSensor
				BNZ	VentilationFailure

				CALL	ReadSensorsUpdateLCD
	        	        CALL    ProcessStatusLED
	    		        CALL    MainProcess
	                	GOTO    MainLoop

;--------------------------------------------------------------------
VentilationFailure:
				CALL	EmergencyOff
				MOVLW	_VentilationFailureError
				MOVWF	ErrorCode
				CALL	DisplayErrorCode

				CALL	SetStatusLED_To_Alarm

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
				CALL	ProcessStatusLED

				GOTO	VentilationFailureLoop
VentilationFailureRet:
				CALL	AlarmSoundOff

; need system restart after this failure!!!
				RESET
;		CLRF	INTCON
;		GOTO	0x0000
;				RETURN

;--------------------------------------------------------------------
ReadSensorsUpdateLCD:
; $$$ to be done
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
	                        CALL    InitEncoderButton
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
; unexpected condition
				MOVLW	_MainInitState
				CALL	WriteEE_ProcessNumber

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

				BRA	MainReadyStateInitRet
MainReadyStateInitRet:
				RETURN
;--------------------------------------------------------------------
MainReadyState:							; #1
#if 1
				CALL	CheckEncoder
				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainReadyState001
; Right rotation
				CALL	CursorRight
;	MOVLW	_TrapError01
;	GOTO	CriticalErrorHalt
;				MOVLW	'R'
;				CALL	PutChar2LCD
				BCF	EncoderRotationFlags,_MovedR
				BRA	MainReadyState001f
MainReadyState001:
				BTFSS	EncoderFlags,_MovedL
				BRA	MainReadyState001f
; Left rotation
				CALL	CursorLeft
;	MOVLW	_TrapError02
;	GOTO	CriticalErrorHalt
;				MOVLW	'L'
;				CALL	PutChar2LCD
				BCF	EncoderFlags,_MovedL
;				BRA	MainReadyState001f
MainReadyState001f:
#endif
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainReadyState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainReadyState01c		; next
;
				CALL	CursorAtHome
#if 1
				MOVLW	'A'
				CALL	PutChar2LCD
				MOVLW	'B'
				CALL	PutChar2LCD
				MOVLW	'C'
				CALL	PutChar2LCD
#endif

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainReadyState01c
MainReadyState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainReadyState01c
MainReadyState01c:

MainReadyStateRet:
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


				CALL	InitEncoderButton

_AlarmTiming			EQU	0x03FF
				MOVLW	HIGH _AlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _AlarmTiming
				MOVWF	ADC_CounterL

				CLRF	TempCounter
				BCF	ClockFlag,_Alarm
CriticalErrorHaltLoop:
				CALL	ReadSensorsUpdateLCD
				CALL	ProcessStatusLED

				CALL	CheckEncoderButton
; check Stop button
				BTFSC	EncoderButtonFlags,_ButtonCurrentlyPressed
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
CriticalErrorHaltLoopStop01:
				CALL	ReadSensorsUpdateLCD
				CALL	ProcessStatusLED
				CALL	CheckEncoderButton
; check Stop button
				BTFSC	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01

				RESET

;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCode:
				CALL	CursorAtHome
				MOVLW	'E'
				CALL	PutChar2LCD
				MOVLW	'r'
				CALL	PutChar2LCD
				MOVLW	'r'
				CALL	PutChar2LCD
				MOVLW	'o'
				CALL	PutChar2LCD
				MOVLW	'r'
				CALL	PutChar2LCD
				MOVLW	':'
				CALL	PutChar2LCD

				MOVF	ErrorCode,w
				CALL	DisplayHexValue
				RETURN

;--------------------------------------------------------------------
_PowerupDelayTiming		EQU	0xFFFF
DisplayPowerupScreen:
				MOVLW	HIGH _PowerupDelayTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW  _PowerupDelayTiming
				MOVWF	ADC_CounterL

DisplayPowerupScreenLoop:
; $$$

				DECF	ADC_CounterL,f
				MOVLW	0xFF
				SUBWF	ADC_CounterL,w
				BTFSC	STATUS,Z
				DECF	ADC_CounterH,f
				MOVF	ADC_CounterL,w
				IORWF	ADC_CounterH,w
				BNZ	DisplayPowerupScreenLoop
;				CALL	ClearScreen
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
; out: zero flag is set if OK
CheckVentilationSensor:
; $$$
			BSF	STATUS,Z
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
; $$$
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
				CALL	Delay10ms
				CALL	Delay10ms
				CALL	Delay10ms
				CALL	Delay10ms
				CALL	Delay10ms
#if 0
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
#endif
				RETURN

;--------------------------------------------------------------------
LCD_Test1:

		MOVLW	0x00
		CALL	SetLCD_CGRAM_Address

		MOVLW	0x30
		CALL	LCD_WriteByteToDDRAM

		MOVLW	0x01
		CALL	SetLCD_CGRAM_Address

		MOVLW	0x31
		CALL	LCD_WriteByteToDDRAM
		RETURN

;------------------ Display Hexadecimal Value (Byte) -------------------
DisplayHexValue:
		MOVWF	HexValue
		SWAPF	HexValue,w
		ANDLW	0Fh
		SUBLW	D'10'-1
		BTFSC	STATUS,C
		BRA	Number
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutChar2LCD
		BRA	LowerBits
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutChar2LCD
LowerBits:
		MOVF	HexValue,w
		ANDLW	0Fh
		SUBLW	D'10'-1
		BTFSC	STATUS,C
		BRA	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutChar2LCD
		BRA	LowerBitsL
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutChar2LCD
LowerBitsL:
		RETURN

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
