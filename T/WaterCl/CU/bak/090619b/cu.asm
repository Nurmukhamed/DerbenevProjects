; Date: 2009-0616a
;----------------------- Project 'T\WaterCL-CU' --------------------------
; Status: initial

#define CLOCK   D'11059200'      ; 11.0592MHz
#define PIC18F452   1

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '9'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '6'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '6'
#define VERSION_STRING10        'a'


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
        CONFIG  BOR=OFF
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
#include        "hw_ports.asm"
#include        "serial.asm"
#include        "status_led.asm"
#include	"led7seg.asm"
#include	"eei452.asm"
#include	"eei_map.asm"
#include	"refresh.asm"
#include	"but1p18.asm"
;#include        "cmd_rdr.asm"
;#include        "cmd_parser.asm"
;#include        "cmd_rl.asm"
;#include        "messages.asm"
;#include        "eei452.asm"
;#include        "eei_map.asm"

;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit

;		                CALL    InitSerial_9600
MainMenu:
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready
		                CALL    MainProcessInit

				CALL	LED_RefreshInit
				CALL	SetPowerupScreen
				CALL	DisplayPowerupScreen
#if 1
	MOVLW	_TrapError01
	GOTO	CriticalErrorHalt
LoopAA:
;	MOVLW	0xFF
;	MOVWF	LATD

;	INCF	LATA,f

	MOVLW	0xFF
	MOVWF	LED_Digit0

	CALL	Refresh0

	MOVLW	0x00

	MOVWF	LED_Digit1

	CALL	Refresh1

;	INCF	LATB,f

;	INCF	LATC,f

	BRA	LoopAA
#endif
	CALL	AlarmSoundOn
	CALL	SetScreenAutoMode

;				CALL	ClearScreen
;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT
	        	        CALL    ProcessStatusLED
				CALL	LED_Refresh
;       		         CALL    MainProcess
	                	GOTO    MainLoop

;--------------------------------------------------------------------
MainProcessInit:
				MOVLW	_CU_InitState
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
                                MOVLW   LOW MainProcessBranchTable              ;
                                ADDWF   MainProcessOffsetL,f             ;
                                MOVLW   HIGH MainProcessBranchTable
                                ADDWFC  MainProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    MainProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessBranchTable:
_CU_InitState                   EQU     ($-MainProcessBranchTable)/_NEXT_CMD
                                GOTO    CU_InitState                            ;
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
CU_InitState:
; change state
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
CriticalErrorReboot:
CriticalErrorHalt:
				MOVWF	ErrorCode
				MOVF	ErrorCode,w
				CALL	DisplayErrorCode
				CALL	SetStatusLED_To_Alarm
				CALL	EmergencyOff

; read current error code
	                        CALL    IntEE_Init
	                        MOVLW   HIGH    _EEi_LAST_ERROR
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_LAST_ERROR
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        SUBWF   ErrorCode,w
	                        BZ      CriticalErrorHalt01     ; do not write if that error code is already written
; write ErrorCode to EEPROM
	                        CALL    IntEE_Init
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
				CALL	LED_Refresh
				CALL	ProcessStatusLED
				CALL	CheckStopButton
; check Stop button
				BTFSC	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01

				RESET

;--------------------------------------------------------------------
DisplayErrorCode:
				MOVWF	ErrorCode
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
				RETURN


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
EmergencyOff:
; $$$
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
