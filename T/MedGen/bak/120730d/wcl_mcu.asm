; Project T\WaterCL\MCU
; Rev.Date: 2009-1004a

; for testing ONLY
#define TESTING_ONLY	0

;#define CLOCK D'11059200'*d'4'          ; for HSPLL
#define CLOCK D'11059200'	; for HS

#define PIC18F6722 0xA5 ; just a number
#define PIC_TYPE PIC18F6722
;#define SELFTEST_MODE   0
#define SIZEOF_WORD     2

; For PIC18 family
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '9'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '1'
#define VERSION_STRING07        '0'
#define VERSION_STRING08        '0'
#define VERSION_STRING09        '4'
#define VERSION_STRING10        'a'

;******************************************************************************
;                                                                             *
;    Files required:         P18F6722.INC                                     *
;                                                                             *
;******************************************************************************

        LIST P=18F6722, F=INHX32 ;directive to define processor and file format
#include <P18F6722.INC>  ;processor specific variable definitions

;******************************************************************************
;Configuration bits
; The __CONFIG directive defines configuration data within the .ASM file.
; The labels following the directive are defined in the P18F6722.INC file.
; The PIC18FX627/X722 Data Sheet explains the functions of the
; configuration bits.

;       __CONFIG _CONFIG1H, _OSC_HS_1H & _FCMEN_OFF_1H & _IESO_OFF_1H 
#if CLOCK ==D'11059200'
        CONFIG  OSC=HS
#else
#if CLOCK ==D'11059200'*D'4'
        CONFIG  OSC=HSPLL
#else
        ERROR   "Unsupported clock value"
#endif
#endif
        CONFIG  FCMEN=OFF
        CONFIG  IESO=OFF
;       __CONFIG _CONFIG2L, _PWRT_OFF_2L & _BOREN_OFF_2L & _BORV_46_2L
        CONFIG  PWRT=OFF
        CONFIG  BOREN=OFF

; 0=max, 3=min
        CONFIG  BORV=0
;       __CONFIG _CONFIG2H, _WDT_OFF_2H & _WDTPS_1_2H 
        CONFIG  WDT=OFF
        CONFIG  WDTPS=32768
#if PIC_TYPE==PIC18F6722
; _CONFIG3L is not implemented on PIC18F6722
;       __CONFIG _CONFIG3L, _MODE_MC_3L & _ADDRBW_ADDR8BIT_3L & _DATABW_DATA8BIT_3L & _WAIT_OFF_3L
#else
        __CONFIG _CONFIG3L, _MODE_MC_3L & _ADDRBW_ADDR8BIT_3L & _DATABW_DATA8BIT_3L & _WAIT_OFF_3L
#endif
#if PIC_TYPE==PIC18F6722
;       __CONFIG _CONFIG3H, _MCLRE_ON_3H & _LPT1OSC_OFF_3H
        CONFIG  MCLRE=ON
        CONFIG  LPT1OSC=OFF
; not implemented on PIC18F6722 & _ECCPMX_PORTH_3H & _CCP2MX_PORTBE_3H
#else
        __CONFIG _CONFIG3H, _MCLRE_ON_3H & _LPT1OSC_OFF_3H & _ECCPMX_PORTH_3H & _CCP2MX_PORTBE_3H
#endif
;       __CONFIG _CONFIG4L, _DEBUG_OFF_4L & _LVP_OFF_4L & _STVREN_OFF_4L & _BBSIZ_BB2K_4L & _XINST_OFF_4L
        CONFIG  DEBUG=OFF
        CONFIG  LVP=OFF
        CONFIG  STVREN=OFF
        CONFIG  BBSIZ=BB2K
        CONFIG  XINST=OFF
;       __CONFIG _CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L & _CP4_OFF_5L & _CP5_OFF_5L & _CP6_OFF_5L & _CP7_OFF_5L
        CONFIG  CP0=ON, CP1=ON, CP2=ON, CP3=ON, CP4=ON, CP5=ON, CP6=ON, CP7=ON
;       __CONFIG _CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
        CONFIG  CPB=ON, CPD=OFF
;       __CONFIG _CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L & _WRT4_OFF_6L & _WRT5_OFF_6L & _WRT6_OFF_6L & _WRT7_OFF_6L
        CONFIG  WRT0=OFF, WRT1=OFF, WRT2=OFF, WRT3=OFF, WRT4=OFF, WRT5=OFF, WRT6=OFF, WRT7=OFF
;       __CONFIG _CONFIG6H, _WRTB_OFF_6H & _WRTC_OFF_6H & _WRTD_OFF_6H
        CONFIG  WRTB=OFF, WRTC=OFF, WRTD=OFF
;       __CONFIG _CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L & _EBTR4_OFF_7L & _EBTR5_OFF_7L & _EBTR6_OFF_7L & _EBTR7_OFF_7L
        CONFIG  EBTR0=OFF, EBTR1=OFF, EBTR2=OFF, EBTR3=OFF, EBTR4=OFF, EBTR5=OFF, EBTR6=OFF, EBTR7=OFF
;       __CONFIG _CONFIG7H, _EBTRB_OFF_7H & _DEVID1 & _IDLOC0
        CONFIG  EBTRB=ON

;--------------------------------------------------------------------
;Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

#if 0
                CBLOCK  0x060
                WREG_TEMP       ;variable used for context saving 
                STATUS_TEMP     ;variable used for context saving
                BSR_TEMP        ;variable used for context saving
                ENDC

                CBLOCK  0x000
                EXAMPLE         ;example of a variable in access RAM
                ENDC
#endif
;--------------------------------------------------------------------
; Reset vector
; This code will start executing when a reset occurs.

                ORG     0x0000

                goto    StartBoot       ;MainStart               ;go to start of main code

;--------------------------------------------------------------------
#include                "mcu_const.asm"
#include                "ram.asm"
#include                "pins.asm"

;--------------------------------------------------------------------
;High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

                ORG     0x0008

                GOTO    IntHandle       ; HighInt               ;go to high priority interrupt routine

;--------------------------------------------------------------------
;Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

                        ORG     0x0018
                        GOTO    IntHandleLow    ; not used - should never occur
                
;--------------------------------------------------------------------
                        ORG     0x0100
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

; check if we have RX2 interrupts enabled
                        BTFSC   PIE3,RC2IE
                        GOTO    RX2_IntHandle
IntHandle02C:

; check if we have RX1 interrupts enabled
                        BTFSC   PIE1,RC1IE
                        GOTO    RX1_IntHandle
IntHandle01C:
#if 0
; check if we have TX interrupts enabled
                        BTFSC   PIE1,TX1IE
                        GOTO    TX1_IntHandle
IntHandle01D:
#endif
;IntHandle02:

;                       GOTO    TX2_IntHandle
;IntHandle02C:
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

;--------------------------------------------------------------------
IntHandleLow:
                        MOVLW   _UnexpectedInt0x18
                        GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
#include   		        "led7seg.asm"
#include   		        "refresh.asm"
#include   		        "but1p18.asm"
#include			"status_led.asm"
#include			"pcf8583d.asm"
#include			"serial_1.asm"
#include			"serial_2.asm"
#include			"eei_map.asm"
#include			"eei_p18.asm"
#include			"cmd_pout.asm"
#include			"cmd_parser.asm"
#include			"cmd_rdr.asm"
#include			"hw_ports.asm"
#include			"bin2bcd1.asm"
#include			"bcd2bin1.asm"
#include			"timing.asm"
#include			"bcd_msc.asm"
#include			"hw_ports.asm"

;--------------------------------------------------------------------
StartBoot:

#if 0
				MOVLW	D'20'
				MOVFF	WREG,BCD_L
				MOVLW	0x00
				MOVFF	WREG,BCD_H
				CALL	BCD2BIN
				MOVF	BinH,w
;				BNZ	MixTimeRangeError
				MOVF	BinL,w
				MOVWF	HexValue
				HALT

			CLRF	Digit16H
			CLRF	Digit16L

			MOVLW	'2'
			CALL	ParseParamDecimal16
			MOVLW	'5'
			CALL	ParseParamDecimal16
			MOVLW	'8'
			CALL	ParseParamDecimal16
#define	_MaxVoltage	D'250'
#define _MaxVoltageH	(HIGH _MaxVoltage)
#define _MaxVoltageL	(LOW _MaxVoltage)
#define _CurrentVoltage	D'250'
			BCF	PowerFlags,_HighVoltageShutoff

			MOVLW	HIGH	_CurrentVoltage
			MOVWF	VoltageH_A
			MOVLW	LOW	_CurrentVoltage
			MOVWF	VoltageL_A

; check if >= max. voltage
			MOVLW	_MaxVoltageH
			SUBWF	VoltageH_A,w
			BTFSS	STATUS,Z
			GOTO	ADC_Wait001
			MOVLW	_MaxVoltageL
			SUBWF	VoltageL_A,w
ADC_Wait001:
			BTFSS	STATUS,C
			GOTO	ADC_Wait002
; no further processing, need urgent shutoff
			BSF	PowerFlags,_HighVoltageShutoff
ADC_Wait002:
			HALT
#endif

			CALL	PoweronInit

			CALL	EmergencyOff

			CALL	InitSerial1_9600
			CALL	InitSerial2_9600
			CALL	DisableInterrupts

			CALL	LED_RefreshInit

			CALL	SetPowerupScreen
			CALL	DisplayPowerupScreen

		        CALL    VerifyIntEE_Checksum
		        BTFSS	STATUS,Z
		        CALL    SetDefaultsHard

			CALL	EnableInterrupts

			CALL	VentilationOn

			CALL	MainProcessInit
			CALL	TerminalProcessInit
			CALL	ADC_ProcessInit
			CALL	SetStatusLED_To_Off
			CALL	ProcessStatusLED_Init
			CALL	K7_Off
				CALL	K9_On

;		CALL	MainCheckE_StatusState01_Init
#if 0
	MOVLW	_TrapError01
	GOTO	CriticalErrorHalt

#endif

;--------------------------------------------------------------------
MainLoop:
				CLRWDT
				CALL	CheckVentilationSensor
				BNZ	VentilationFailure

				CALL	ReadSensorsUpdateLEDs

				CALL	ADC_Process

				CALL	MainProcess
				CALL	TerminalProcess

				CALL	LED_Refresh
				CALL	ProcessStatusLED
				BRA	MainLoop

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
VentilationFailure:
				CALL	EmergencyOff
				CALL	VentilationOn
				MOVLW	_VentilationFailureError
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
MainProcessInit:
				MOVLW	_MainInitState
				GOTO	SetMainProcessState

;--------------------------------------------------------------------
MainProcess:
#if 0
; special condition check
				BTFSS	Flag,_HighVoltageShutoff
				BRA	MainProcessNxt
; read POWER_MONITORING parameter
	                        MOVLW   HIGH    _EEi_Power_Monitoring
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_Power_Monitoring
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
				IORLW	0x00
				BZ	MainProcessNxt

				CALL	MainEmergencyOff01_Init
MainProcessNxt:
; end of special condition check
#endif
	                        MOVF    MainProcessState,w

                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                     ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainBranchError                ; C=0 if (-)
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
                                MOVLW   LOW MainBranchTable             ;
                                ADDWF   MainProcessOffsetL,f            ;
                                MOVLW   HIGH MainBranchTable		;
                                ADDWFC  MainProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    MainProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainBranchTable:
_MainInitState                  EQU     ($-MainBranchTable)/_NEXT_CMD  ; 00
                                GOTO    MainInitState
_MainWaitStartState             EQU     ($-MainBranchTable)/_NEXT_CMD  ; 01
                                GOTO    MainWaitStartState
_MainManualState                EQU     ($-MainBranchTable)/_NEXT_CMD  ; 2
                                GOTO    MainManualState
_MainAddWaterState              EQU     ($-MainBranchTable)/_NEXT_CMD  ; 3
                                GOTO    MainAddWaterState
_MainAddWaterMixState           EQU     ($-MainBranchTable)/_NEXT_CMD  ; 4
                                GOTO    MainAddWaterMixState
_MainCheckE_StatusState01       EQU     ($-MainBranchTable)/_NEXT_CMD  ; 5
                                GOTO    MainCheckE_StatusState01
_MainCheckE_StatusState01_Fin   EQU     ($-MainBranchTable)/_NEXT_CMD  ; 6
                                GOTO    MainCheckE_StatusState01_Fin
_MainPutSolutionToCU01          EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainPutSolutionToCU01
_MainPutSolutionToCU02_Init     EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainPutSolutionToCU02_Init
_MainPutSolutionToCU02		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU02
_MainPutSolutionToCU02_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU02_Fin
_MainPutSolutionToCU03_Init	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU03_Init
_MainPutSolutionToCU03		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU03
_MainPutSolutionToCU03_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU03_Fin
_MainPutSolutionToCU03R_Init	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU03R_Init
_MainPutSolutionToCU03R		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU03R
_MainPutSolutionToCU03R_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU03R_Fin
_MainPutSolutionToCU04_Init	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU04_Init
_MainPutSolutionToCU04		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU04
_MainPutSolutionToCU04_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainPutSolutionToCU04_Fin
_MainAddWaterToCU01          	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainAddWaterToCU01
_MainAddWaterToCU02_Init     	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainAddWaterToCU02_Init
_MainAddWaterToCU02		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainAddWaterToCU02
_MainAddWaterToCU02_Fin		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainAddWaterToCU02_Fin
_MainStartE_ProcessInCU01      	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainStartE_ProcessInCU01
_MainStartE_ProcessInCU02_Init 	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainStartE_ProcessInCU02_Init
_MainStartE_ProcessInCU02	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainStartE_ProcessInCU02
_MainStartE_ProcessInCU02_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainStartE_ProcessInCU02_Fin
_MainStartFlowOutInCU01      	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainStartFlowOutInCU01
_MainStartFlowOutInCU02_Init 	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainStartFlowOutInCU02_Init
_MainStartFlowOutInCU02		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainStartFlowOutInCU02
_MainStartFlowOutInCU02_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainStartFlowOutInCU02_Fin
_MainStopFlowOutInCU01      	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainStopFlowOutInCU01
_MainStopFlowOutInCU02_Init 	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainStopFlowOutInCU02_Init
_MainStopFlowOutInCU02		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainStopFlowOutInCU02
_MainStopFlowOutInCU02_Fin	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainStopFlowOutInCU02_Fin
_MainReadCU_Err01	        EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainReadCU_Err01
_MainReadCU_Err01_Fin           EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainReadCU_Err01_Fin
_MainPauseState01       	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainPauseState01
_MainPauseState02       	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainPauseState02
_MainClockTestState             EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainClockTestState
_MainCorrectionYYMMDD_State	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainCorrectionYYMMDD_State
_MainCorrectionHHMM_State	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainCorrectionHHMM_State
_MainCorrectionMixTimeState	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
				GOTO	MainCorrectionMixTimeState
_MainShowVoltageA_State		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainShowVoltageA_State
_MainShowVoltageB_State		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainShowVoltageB_State
_MainShowVoltageC_State		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainShowVoltageC_State
_MainPause2_State01       	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainPause2_State01
_MainPause2_State02       	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainPause2_State02
_MainEmergencyOff01		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainEmergencyOff01
_MainEmergencyOff01_Fin		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainEmergencyOff01_Fin
_MainOperatorPauseState		EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainOperatorPauseState
_MainOperatorPauseStateA	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainOperatorPauseStateA
_MainOperatorPauseStateB	EQU     ($-MainBranchTable)/_NEXT_CMD  ;
                                GOTO    MainOperatorPauseStateB
_MainManualStateW               EQU     ($-MainBranchTable)/_NEXT_CMD  ; 2
                                GOTO    MainManualStateW
MainBranchTableEnd             	EQU     $
_NumberOfMainProcessStates      EQU     (MainBranchTableEnd-MainBranchTable)/_NEXT_CMD
MainBranchError:               
; System error
                                MOVLW   _MainBranchError       ; error code
                                GOTO    CriticalErrorHalt

;--------------------------------------------------------------------
SetMainProcessState:
                                MOVWF   MainProcessState
                                RETURN

;--------------------------------------------------------------------
MainInitState:
				CLRF	E_Number

	                        CALL    InitStartButton
	                        CALL    InitStopButton
	                        CALL    InitManualButton
	                        CALL    InitK9_Button
	                        CALL    InitK1_Button
	                        CALL    InitK2_Button
	                        CALL    InitK3_Button
	                        CALL    InitN1_Button
				CLRF	ButtonFlag

				CALL	FlushSerial1
; check process status from NVRAM and go to required process after power failure

				CALL	ReadMainProcessStateFromNVRAM

                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                     ; W:=State-nn
                                BTFSS   STATUS,C
                                BRA     MainInitStateOK                ; C=0 if (-)

; initialize 
				MOVLW	_MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM
				CALL	ReadMainProcessStateFromNVRAM
MainInitStateOK:
; check for MainInitState
				MOVLW	_MainInitState
				SUBWF	PCF_Data,w
				BNZ	MainInitState01

; change state
				MOVLW	_MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM
				CALL	MainWaitStartStateInit
;	MOVLW	_TrapError01
;	GOTO	CriticalErrorHalt
				BRA	MainInitStateRet
MainInitState01:

; check for MainWaitStartState
				MOVLW	_MainWaitStartState
				SUBWF	PCF_Data,w
				BNZ	MainInitState02

                                MOVLW   _MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM
				CALL	MainWaitStartStateInit
;	MOVLW	_TrapError02
;	GOTO	CriticalErrorHalt
				BRA	MainInitStateRet
MainInitState02:
; check for MainManualState
				MOVLW	_MainManualState
				SUBWF	PCF_Data,w
				BNZ	MainInitState03

                                MOVLW   _MainManualState
				CALL	WriteMainProcessStateToNVRAM
				CALL	MainManualStateInit
;	MOVLW	_TrapError03
;	GOTO	CriticalErrorHalt
				BRA	MainInitStateRet
MainInitState03:
; switch to MainWaitStartState anyway
                                MOVLW   _MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM
				CALL	MainManualStateInit
;	MOVLW	_TrapError04
;	GOTO	CriticalErrorHalt
MainInitStateRet:
                                RETURN

;--------------------------------------------------------------------
MainWaitStartStateInit:
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off
				CALL	K1_Off
;				CALL	K9_Off

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_To_Ready
				CALL	SetScreenWaitStartMode
                                MOVLW   _MainWaitStartState
                                CALL    SetMainProcessState
				CALL	WriteMainProcessStateToNVRAM

				CLRF	SkipCounter
				
				RETURN

;--------------------------------------------------------------------
MainWaitStartState:
;				CALL	CheckDstReservoir;Overflow
;				BNZ	MainWaitStartState0c
;				MOVLW	_OutputTankOverflowError
;				GOTO	CriticalErrorHalt
;MainWaitStartState0c:
;--------------------------------------------------------------------
				CALL	FlushSerial1
				CALL	UpdateRTC_Point0	; flash segment H @ Digit0
;--------------------------------------------------------------------
; update screen according Source reservoir level
				DECF	SkipCounter,f
				BNZ	MainWaitStartStateS2

				CALL	GetSourceReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainWaitStartStateS1
; <='1'
				CALL	SetScreenWaitStartModeC
				BRA	MainWaitStartStateS2
MainWaitStartStateS1:
				CALL	SetScreenWaitStartMode
;				BRA	MainWaitStartStateS2
MainWaitStartStateS2:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainWaitStartState01c		; next
				BSF	ButtonFlag,_NotManualButton

				CALL	SetScreenManualMode
; change state
				CALL	SetStatusLED_To_Alarm
				CALL	ManualModeLED_On

                                MOVLW   _MainManualState
				CALL	WriteMainProcessStateToNVRAM
				CALL	MainManualStateInit
				BRA	MainWaitStartStateRet
MainWaitStartState01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainWaitStartState01c
MainWaitStartState01c:
;--------------------------------------------------------------------
				CALL	CheckK3_Button
; check K3 button
				BTFSS	K3_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK3_Button
				BRA	MainWaitStartState02c		; next
				BSF	ButtonFlag,_NotK3_Button
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags
;
				CALL	SetCorrectionTimeout
				CALL	ClearElapsedTime
; set screen 
; display YYMMDD
				CALL	ReadCurrentDate
				CALL	LED_DisplayDate

                                BSF     CorrectionFlag,_FirstEntryC
                                BCF     CorrectionFlag,_Direction

                                MOVLW   _MainCorrectionYYMMDD_State
                                CALL    SetMainProcessState
				BRA	MainWaitStartStateRet
MainWaitStartState02:
				BCF	ButtonFlag,_NotK3_Button
				BRA	MainWaitStartState02c
MainWaitStartState02c:
;--------------------------------------------------------------------
				CALL	CheckK2_Button
; check K2 button
				BTFSS	K2_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK2_Button
				BRA	MainWaitStartState03c		; next
				BSF	ButtonFlag,_NotK2_Button
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags
;
				CALL	SetCorrectionTimeout
				CALL	ClearElapsedTime
; set screen 
; display time
				CALL	ReadCurrentTime
				CALL	LED_DisplayTimeHHMM

                                BSF     CorrectionFlag,_FirstEntryC
                                BCF     CorrectionFlag,_Direction

                                MOVLW   _MainCorrectionHHMM_State
                                CALL    SetMainProcessState
				BRA	MainWaitStartStateRet
MainWaitStartState03:
				BCF	ButtonFlag,_NotK2_Button
				BRA	MainWaitStartState03c
MainWaitStartState03c:
;--------------------------------------------------------------------
				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState04
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainWaitStartState04c		; next
				BSF	ButtonFlag,_NotN1_Button
;
				CALL	SetCorrectionTimeout
				CALL	ClearElapsedTime

                                BSF     CorrectionFlag,_FirstEntryC
;                                BCF     CorrectionFlag,_Direction

; $$$ change 5
;	MOVLW	D'1'
;	MOVWF	E_Number
;	CALL	MainCheckE_StatusState01_Init
                                MOVLW   _MainShowVoltageA_State
                                CALL    SetMainProcessState
				BRA	MainWaitStartStateRet
MainWaitStartState04:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainWaitStartState04c
MainWaitStartState04c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState05
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainWaitStartState05c		; next
				BSF	ButtonFlag,_NotStartButton
; ignore Start button if Source is not empty (>=25%)
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainWaitStartState05
; source reservoir empty (<=Min. Level)
				CALL	MainAddWaterStateInit
				BRA	MainWaitStartStateRet
MainWaitStartState05:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainWaitStartState05c
MainWaitStartState05c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState06
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainWaitStartState06c		; next
				BSF	ButtonFlag,_NotStopButton
; do nothing here for STOP button

MainWaitStartState06:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainWaitStartState06c
MainWaitStartState06c:
;--------------------------------------------------------------------
				CALL	CheckK1_Button
; check K1 button
				BTFSS	K1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState07
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK1_Button
				BRA	MainWaitStartState07c		; next
				BSF	ButtonFlag,_NotK1_Button
;
				CALL	SetCorrectionTimeout
				CALL	ClearElapsedTime

                                BSF     CorrectionFlag,_FirstEntryC

                                CALL    MainCorrectionMixTimeStateInit
				BRA	MainWaitStartStateRet
MainWaitStartState07:
				BCF	ButtonFlag,_NotK1_Button
				BRA	MainWaitStartState07c
MainWaitStartState07c:
;--------------------------------------------------------------------
				CALL	CheckK9_Button
; check K9 button
				BTFSS	K9_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState08
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK9_Button
				BRA	MainWaitStartState08c		; next
				BSF	ButtonFlag,_NotK9_Button
;
				CALL	SetCorrectionTimeout
				CALL	ClearElapsedTime

                                BSF     CorrectionFlag,_FirstEntryC

                                MOVLW   _MainClockTestState
                                CALL    SetMainProcessState
				BRA	MainWaitStartStateRet
MainWaitStartState08:
				BCF	ButtonFlag,_NotK9_Button
				BRA	MainWaitStartState08c
MainWaitStartState08c:
;--------------------------------------------------------------------
;

MainWaitStartStateRet:
				RETURN

;--------------------------------------------------------------------
MainAddWaterStateInit:
				CALL	K9_On

				MOVLW	0x00
				MOVWF	MinutesCounter

MainAddWaterStateInitNxt:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off

                                BSF     CorrectionFlag,_FirstEntryC

				CALL	K1_On

#if TESTING_ONLY
				CALL	GetPCF_Seconds
				ADDLW	0x01
				MOVWF	SecondsPrev
				MOVLW	0x01
				MOVWF	SkipCounter
#else
				CALL	GetPCF_Minutes
				ADDLW	0x01
				MOVWF	MinutesPrev
				MOVLW	0x01
				MOVWF	SkipCounter
#endif

                                MOVLW   _MainAddWaterState
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
; Add water to 25% tank capacity
MainAddWaterState:
				CALL	CheckDstReservoirOverflow
				BNZ	MainAddWaterState0c
				MOVLW	_OutputTankOverflowError
				GOTO	CriticalErrorHalt
MainAddWaterState0c:
;--------------------------------------------------------------------

				CALL	GetSourceReservoirLevel
				MOVWF	temp
				MOVLW	D'25'
				SUBWF	temp,w
				BNC	MainAddWaterState00
; finished (filled to 25%)
				CALL	MainAddWaterMixStateInit
				BRA	MainAddWaterStateRet
MainAddWaterState00:
				CALL	UpdateRTC_Point0	; flash segment H @ Digit0
; update countup timer
				DECF	SkipCounter,f
				BNZ	MainAddWaterState01f
; read minutes only once in a while
				CALL	GetPCF_Minutes
				MOVF	MinutesPrev,w
				SUBWF	Minutes,w

				BZ	MainAddWaterState01f
; minutes changed, update counter
				MOVF	Minutes,w
				MOVWF	MinutesPrev
				INCF	MinutesCounter,f
; check counter for timeout
				MOVLW	D'30'	; maximum allowed time
				SUBWF	MinutesCounter,w
				BC	MainAddWaterStateError
;MainAddWaterState01:
; display mode and countup timer
#if 1
				CALL	GetSym_P
				MOVWF	LED_Digit5
				MOVLW	0x0C
				CALL	GetLED_Digit
				MOVWF	LED_Digit4
				CALL	GetSym_Space
				MOVWF	LED_Digit3
				MOVWF	LED_Digit2

				MOVLW	0x00
				MOVWF	BinH
				MOVF	MinutesCounter,w
				MOVWF	BinL

				CALL	BIN2BCD

                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    MainAddWaterState01Err
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    MainAddWaterState01Err


				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; first digit
				MOVWF	LED_Digit2
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; second digit
				MOVWF	LED_Digit1
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; third digit
				MOVWF	LED_Digit0
				BRA	MainAddWaterState01f
MainAddWaterState01Err:
				CALL	GetSym_Minus
				MOVWF	LED_Digit2
				MOVWF	LED_Digit1
				MOVWF	LED_Digit0
#endif
MainAddWaterState01f:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAddWaterState02c		; next
				BSF	ButtonFlag,_NotStopButton
;

                                BSF     CorrectionFlag,_FirstEntryC

				CALL	N1_Off
				CALL	N2_Off
				CALL	K1_Off
				CALL	K2_Off
				CALL	K3_Off

				CALL	MainOperatorPauseStateA_Init
				BRA	MainAddWaterStateRet
MainAddWaterState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAddWaterState02c
MainAddWaterState02c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterState03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAddWaterState03c		; next
				BSF	ButtonFlag,_NotManualButton
; change state
                                MOVLW   _MainManualState
				CALL	WriteMainProcessStateToNVRAM
                                CALL    MainManualStateInit
				BRA	MainAddWaterStateRet
MainAddWaterState03:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAddWaterState03c
MainAddWaterState03c:
;--------------------------------------------------------------------
				

MainAddWaterStateRet:
				RETURN
MainAddWaterStateError:
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off

				CALL	K1_Off
				CALL	K9_Off
				MOVLW	_AddWaterStateErrNoWater
				GOTO	CriticalErrorHalt

;--------------------------------------------------------------------
MainAddWaterMixStateInit:
				CALL	K9_On
; Read Mix_Time parameter
	                        MOVLW   HIGH    _EEi_MIX_TIME
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MIX_TIME
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
				MOVWF	MinutesCounter
MainAddWaterMixStateInitNxt:
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	N2_Off
				CALL	K3_Off

                                BSF     CorrectionFlag,_FirstEntryC

				CALL	K2_On
				CALL	N1_On

#if TESTING_ONLY
				CALL	GetPCF_Seconds
				ADDLW	0x01
				MOVWF	SecondsPrev
				MOVLW	0x01
				MOVWF	SkipCounter
#else
				CALL	GetPCF_Minutes
				ADDLW	0x01
				MOVWF	MinutesPrev
				MOVLW	0x01
				MOVWF	SkipCounter
#endif

                                MOVLW   _MainAddWaterMixState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainAddWaterMixState:
				CALL	CheckDstReservoirOverflow
				BNZ	MainAddWaterMixState0c
				MOVLW	_OutputTankOverflowError
				GOTO	CriticalErrorHalt
MainAddWaterMixState0c:
;--------------------------------------------------------------------

				CALL	GetSourceReservoirLevel
				MOVWF	temp
				MOVLW	D'25'
				SUBWF	temp,w
				BC	MainAddWaterMixState0c1
; <25%
; unexpected condition
				MOVLW	_LeakDuringMixState
				GOTO	CriticalErrorReboot
				
;				CALL	GetSourceReservoirLevel
;				MOVWF	temp
MainAddWaterMixState0c1:
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainAddWaterMixState00
; >=D'100 
; Finished (filled to 100%)
				CALL	K1_Off
MainAddWaterMixState00:
				CALL	UpdateRTC_Point0	; flash segment H @ Digit0
; update countup timer
				DECF	SkipCounter,f
				BNZ	MainAddWaterMixState01f
; read minutes only once in a while
				CALL	GetPCF_Minutes
				MOVF	MinutesPrev,w
				SUBWF	Minutes,w
				BZ	MainAddWaterMixState01f
; minutes changed, update counter
				MOVF	Minutes,w
				MOVWF	MinutesPrev
				DECF	MinutesCounter,f
; check counter for timeout
				MOVF	MinutesCounter,w
				IORLW	0x00
				BZ	MainAddWaterMixStateNxt
;MainAddWaterMixState01:
; display mode and countdown timer
				CALL	GetSym_P
				MOVWF	LED_Digit5
				MOVLW	0x0C
				CALL	GetLED_Digit
				CALL	ActivateSegmentH	; "."
				MOVWF	LED_Digit4
				CALL	GetSym_Space
				MOVWF	LED_Digit3
				MOVWF	LED_Digit2

				MOVLW	0x00
				MOVWF	BinH
				MOVF	MinutesCounter,w
				MOVWF	BinL

				CALL	BIN2BCD

                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    MainAddWaterMixState01Err
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    MainAddWaterMixState01Err


				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; first digit
				MOVWF	LED_Digit2
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; second digit
				MOVWF	LED_Digit1
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; third digit
				MOVWF	LED_Digit0
				BRA	MainAddWaterMixState01f
MainAddWaterMixState01Err:
				CALL	GetSym_Minus
				MOVWF	LED_Digit2
				MOVWF	LED_Digit1
				MOVWF	LED_Digit0
MainAddWaterMixState01f:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterMixState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAddWaterMixState02c		; next
				BSF	ButtonFlag,_NotStopButton

                                BSF     CorrectionFlag,_FirstEntryC
                                BCF     CorrectionFlag,_Direction

				CALL	K1_Off
;				CALL	K9_Off
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off

				CALL	MainOperatorPauseStateB_Init
				BRA	MainAddWaterMixStateRet
MainAddWaterMixStateNxt:
; check if not filled copletely
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	MainAddWaterMixStateNxt00
; <100%
; unexpected condition
				MOVLW	_AddWaterStateMixErrNoWater
				GOTO	CriticalErrorReboot
MainAddWaterMixStateNxt00:
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off

				MOVLW	D'1'
				MOVWF	E_Number


				CALL	MainCheckE_StatusState01_Init
				BRA	MainAddWaterMixStateRet
MainAddWaterMixState02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAddWaterMixState02c
MainAddWaterMixState02c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterMixState03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAddWaterMixState03c		; next
				BSF	ButtonFlag,_NotManualButton

; change state
                                MOVLW   _MainManualState
				CALL	WriteMainProcessStateToNVRAM
                                CALL    MainManualStateInit
				BRA	MainAddWaterMixStateRet
MainAddWaterMixState03:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAddWaterMixState03c
MainAddWaterMixState03c:
;--------------------------------------------------------------------

MainAddWaterMixStateRet:
				RETURN

;--------------------------------------------------------------------
MainCheckE_StatusStateR:
	                        MOVLW   HIGH   _EEi_E_Number
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_E_Number
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
				MOVWF	temp

; check if E_Number>5 then assume E_Number=5
				MOVF	temp,w
				SUBLW	D'5'	; max. allowed value
				MOVLW	D'5'
				BC	MainCheckE_StatusStateR00
				MOVWF	temp
MainCheckE_StatusStateR00:
				INCF	E_Number,f
				MOVF	E_Number,w
				SUBWF	temp,w	; max. allowed value
				MOVLW	D'1'
				BC	MainCheckE_StatusStateR01
				MOVWF	E_Number
MainCheckE_StatusStateR01:
				BRA	MainCheckE_StatusState01_Init
;--------------------------------------------------------------------
MainCheckE_StatusState01_Init:
				MOVF	E_Number,w
				CALL	SelectChannel

;				CALL	ClearScreen
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainCheckE_StatusState01
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainCheckE_StatusState01:
				CALL	CheckDstReservoirOverflow
				BNZ	MainCheckE_StatusState01c
				MOVLW	_OutputTankOverflowError
				GOTO	CriticalErrorHalt
MainCheckE_StatusState01c:
;--------------------------------------------------------------------

				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCheckE_StatusState01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainCheckE_StatusState01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainOperatorPauseStateInit
;				CALL	MainWaitStartStateInit
				BRA	MainCheckE_StatusState01_Ret
;MainCheckE_StatusState01Nxt:
;				CALL	MainCheckE_StatusState01_Init
;				BRA	MainCheckE_StatusState01_Ret
MainCheckE_StatusState01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainCheckE_StatusState01_02c
MainCheckE_StatusState01_02c:
;--------------------------------------------------------------------

				CALL	CheckManualButton
; check Stop button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCheckE_StatusState01_03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainCheckE_StatusState01_03c		; next
				BSF	ButtonFlag,_NotManualButton
;
				CALL	MainManualStateW_Init
				BRA	MainCheckE_StatusState01_Ret
MainCheckE_StatusState01_03:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainCheckE_StatusState01_03c
MainCheckE_StatusState01_03c:
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainCheckE_StatusState01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainCheckE_StatusState01_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainCheckE_StatusState01_OK

				CALL	ClearElapsedTime
				BRA	MainCheckE_StatusState01t
MainCheckE_StatusState01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainCheckE_StatusState01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainCheckE_StatusState01_Nothing
MainCheckE_StatusState01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainCheckE_StatusState01_Fin
				CALL	MainPauseStateInit
				GOTO	MainCheckE_StatusState01_Ret
MainCheckE_StatusState01_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainCheckE_StatusState01_Ret
MainCheckE_StatusState01_Ret:
				RETURN

;--------------------------------------------------------------------
MainCheckE_StatusState01_Fin:
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainCheckE_StatusState01_Fin0c
; source reservoir empty (<=Min. Level)
				GOTO	MainWaitStartStateInit
MainCheckE_StatusState01_Fin0c:
				MOVLW	0x01
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin01
; check if we have at least 25% source capacity
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				MOVLW	D'25'
				SUBWF	temp,w
				BNC	MainCheckE_StatusState01_Fin00
; >=D'25'
; we have required amount, continue
				CALL	MainPutSolutionToCU01_Init
				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin00:
				GOTO	MainWaitStartStateInit
MainCheckE_StatusState01_Fin01:
				MOVLW	0x02
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin02

				GOTO	MainPutSolutionToCU03_Init
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin02:
				MOVLW	0x03
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin03

				GOTO	MainPutSolutionToCU04_Init
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin03:
				MOVLW	0x04
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin04

				GOTO	MainPutSolutionToCU04_Init
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin04:
				MOVLW	0x05
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin05

				GOTO	MainAddWaterToCU01_Init
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin05:
				MOVLW	0x06
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin06

				GOTO	MainCheckE_StatusStateR
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin06:
				MOVLW	0x07
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin07

				GOTO	MainStartE_ProcessInCU01_Init
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin07:
				MOVLW	0x08
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin08

				GOTO	MainCheckE_StatusStateR
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin08:
				MOVLW	0x09
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin09

				GOTO	MainStartFlowOutInCU01_Entry
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin09:
				MOVLW	0x0A
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin10

				GOTO	MainStartFlowOutInCU01_Entry
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin10:
				MOVLW	0x0B
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin11

				GOTO	MainCheckE_StatusStateR
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin11:
				MOVLW	0x0C
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin12
; $$$
				GOTO	MainCheckE_StatusStateR
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin12:
				MOVLW	0x0D
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin13

				GOTO	MainCheckE_StatusStateR
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin13:
				MOVLW	0x14
				SUBWF	CU_Status,w
				BNZ	MainCheckE_StatusState01_Fin14

				GOTO	MainCheckE_StatusStateR
;				BRA	MainCheckE_StatusState01_FinRet
MainCheckE_StatusState01_Fin14:
				GOTO	MainCheckE_StatusStateR
MainCheckE_StatusState01_FinRet:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU01_Init:
; sending command to CU to state 0x02
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

				MOVLW	0x02	; 0x0D for testing, 0x02 needed
	                        CALL    SendCommandToCU

				MOVLW	_MainPutSolutionToCU01
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainPutSolutionToCU01:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainPutSolutionToCU01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainPutSolutionToCU01_Ret
MainPutSolutionToCU01Nxt:

				CALL	MainPutSolutionToCU01_Init
				BRA	MainPutSolutionToCU01_Ret
MainPutSolutionToCU01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU01_02c
MainPutSolutionToCU01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPutSolutionToCU01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
	                        CALL    ExpectOK
	                        BZ      MainPutSolutionToCU01_OK
;				CALL	ParseCU_Status
;				MOVLW	_ParseCU_FinishedAll
;				SUBWF	ParseCU_State,w
;				BZ	MainPutSolutionToCU01_OK

				CALL	ClearElapsedTime
				BRA	MainPutSolutionToCU01t
MainPutSolutionToCU01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPutSolutionToCU01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainPutSolutionToCU01_Nothing
MainPutSolutionToCU01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainPutSolutionToCU02_Init
				CALL	MainPauseStateInit
				GOTO	MainPutSolutionToCU01_Ret
MainPutSolutionToCU01_Nothing:
;				CALL	ClearScreen
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU01_Ret
MainPutSolutionToCU01_Ret:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU02_Init:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainPutSolutionToCU02
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU02:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainPutSolutionToCU02_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU02_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainPutSolutionToCU02_Ret
;MainPutSolutionToCU02Nxt:

;				CALL	MainCheckE_StatusState01_Init
;				BRA	MainPutSolutionToCU02_Ret
MainPutSolutionToCU02_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU02_02c
MainPutSolutionToCU02_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPutSolutionToCU02t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainPutSolutionToCU02_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainPutSolutionToCU02_OK

				CALL	ClearElapsedTime
				BRA	MainPutSolutionToCU02t
MainPutSolutionToCU02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPutSolutionToCU02_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainPutSolutionToCU02_Nothing
MainPutSolutionToCU02_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainPutSolutionToCU02_Fin
				CALL	MainPauseStateInit
				GOTO	MainPutSolutionToCU02_Ret
MainPutSolutionToCU02_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU02_Ret
MainPutSolutionToCU02_Ret:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU02_Fin:
				MOVLW	0x02
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU02_01

				MOVLW	_MainPutSolutionToCU03_Init
				CALL	SetMainProcessState
				BRA	MainPutSolutionToCU02_FinRet
MainPutSolutionToCU02_01:
; other CU states
				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU02_FinRet
MainPutSolutionToCU02_FinRet:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU03_Init:
				CALL	N2_Off
				CALL	K2_Off
				CALL	K1_Off
				CALL	K3_On
				CALL	N1_On

;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainPutSolutionToCU03
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU03:
				CALL	CheckDstReservoirOverflow
				BNZ	MainPutSolutionToCU03c
				MOVLW	_OutputTankOverflowError
				GOTO	CriticalErrorHalt
MainPutSolutionToCU03c:
;--------------------------------------------------------------------
; check Source Level, if empty
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainPutSolutionToCU03a
; <='1'
				MOVLW	_NoSolutionAvailableError
				GOTO	CriticalErrorHalt

MainPutSolutionToCU03a:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainPutSolutionToCU03_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU03_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainPutSolutionToCU03_Ret
;MainPutSolutionToCU03Nxt:

;				CALL	MainCheckE_StatusState01_Init
;				BRA	MainPutSolutionToCU03_Ret
MainPutSolutionToCU03_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU03_02c
MainPutSolutionToCU03_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPutSolutionToCU03t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainPutSolutionToCU03_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainPutSolutionToCU03_OK

				CALL	ClearElapsedTime
				BRA	MainPutSolutionToCU03t
MainPutSolutionToCU03t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPutSolutionToCU03_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainPutSolutionToCU03_Nothing
MainPutSolutionToCU03_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_StatusF

				MOVLW	_MainPutSolutionToCU03_Fin
				CALL	MainPauseStateInit
				GOTO	MainPutSolutionToCU03_Ret
MainPutSolutionToCU03_Nothing:
; lost communication with CU
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU03_Ret
MainPutSolutionToCU03_Ret:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU03_Fin:
				MOVLW	0x02
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU03_Fin02

				CALL	MainPutSolutionToCU03_Init
				BRA	MainPutSolutionToCU03_FinRet
MainPutSolutionToCU03_Fin02:
				MOVLW	0x03
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU03_Fin03
				BRA	MainPutSolutionToCU03_Fin03a
;				BRA	MainPutSolutionToCU03_FinRet
MainPutSolutionToCU03_Fin03:
				MOVLW	0x04
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU03_Fin04
MainPutSolutionToCU03_Fin03a:
				CALL	MainPutSolutionToCU04_Init
				BRA	MainPutSolutionToCU03_FinRet
MainPutSolutionToCU03_Fin04:
				CALL	MainPutSolutionToCU03R_Init
#if 0
; other states
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off

				CALL	MainCheckE_StatusStateR
#endif
				BRA	MainPutSolutionToCU03_FinRet
MainPutSolutionToCU03_FinRet:
	                        RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU03R_Init:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainPutSolutionToCU03R
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU03R:
				CALL	CheckDstReservoirOverflow
				BNZ	MainPutSolutionToCU03Rc
				MOVLW	_OutputTankOverflowError
				GOTO	CriticalErrorHalt
MainPutSolutionToCU03Rc:
;--------------------------------------------------------------------
; check Source Level, if empty
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				SUBLW	D'1'
				BNC	MainPutSolutionToCU03Ra
; <='1'
				MOVLW	_NoSolutionAvailableError
				GOTO	CriticalErrorHalt

MainPutSolutionToCU03Ra:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainPutSolutionToCU03R_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU03R_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainPutSolutionToCU03R_Ret
;MainPutSolutionToCU03RNxt:

;				CALL	MainCheckE_StatusState01_Init
;				BRA	MainPutSolutionToCU03R_Ret
MainPutSolutionToCU03R_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU03R_02c
MainPutSolutionToCU03R_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPutSolutionToCU03Rt              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainPutSolutionToCU03R_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainPutSolutionToCU03R_OK

				CALL	ClearElapsedTime
				BRA	MainPutSolutionToCU03Rt
MainPutSolutionToCU03Rt:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPutSolutionToCU03R_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainPutSolutionToCU03R_Nothing
MainPutSolutionToCU03R_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_StatusF

				MOVLW	_MainPutSolutionToCU03R_Fin
				CALL	MainPauseStateInit
				GOTO	MainPutSolutionToCU03R_Ret
MainPutSolutionToCU03R_Nothing:
; lost communication with CU
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU03R_Ret
MainPutSolutionToCU03R_Ret:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU03R_Fin:
				MOVLW	0x02
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU03R_Fin02

				CALL	MainPutSolutionToCU03_Init		; back
				BRA	MainPutSolutionToCU03R_FinRet
MainPutSolutionToCU03R_Fin02:
				MOVLW	0x03
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU03R_Fin03
				BRA	MainPutSolutionToCU03R_Fin03a
;				BRA	MainPutSolutionToCU03R_FinRet
MainPutSolutionToCU03R_Fin03:
				MOVLW	0x04
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU03R_Fin04
MainPutSolutionToCU03R_Fin03a:
				CALL	MainPutSolutionToCU04_Init
				BRA	MainPutSolutionToCU03R_FinRet
MainPutSolutionToCU03R_Fin04:
; other states
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off

				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU03R_FinRet
MainPutSolutionToCU03R_FinRet:
	                        RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU04_Init:
				CALL	N1_Off
				CALL	N2_Off
				CALL	K2_Off
				CALL	K3_Off
; sending command to CU to state 0x02
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

				MOVLW	0x05
	                        CALL    SendCommandToCU

				MOVLW	_MainPutSolutionToCU04
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainPutSolutionToCU04:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainPutSolutionToCU04_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU04_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainPutSolutionToCU04_Ret
MainPutSolutionToCU04Nxt:

				CALL	MainPutSolutionToCU04_Init
				BRA	MainPutSolutionToCU04_Ret
MainPutSolutionToCU04_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainPutSolutionToCU04_02c
MainPutSolutionToCU04_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPutSolutionToCU04t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
	                        CALL    ExpectOK
	                        BZ      MainPutSolutionToCU04_OK
;				CALL	ParseCU_Status
;				MOVLW	_ParseCU_FinishedAll
;				SUBWF	ParseCU_State,w
;				BZ	MainPutSolutionToCU04_OK

				CALL	ClearElapsedTime
				BRA	MainPutSolutionToCU04t
MainPutSolutionToCU04t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPutSolutionToCU04_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainPutSolutionToCU04_Nothing
MainPutSolutionToCU04_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainPutSolutionToCU04_Fin
				CALL	MainPauseStateInit
				GOTO	MainPutSolutionToCU04_Ret
MainPutSolutionToCU04_Nothing:
;				CALL	ClearScreen
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
                                CALL    MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU04_Ret
MainPutSolutionToCU04_Ret:
				RETURN

;--------------------------------------------------------------------
MainPutSolutionToCU04_Fin:
				MOVLW	0x05
				SUBWF	CU_Status,w
				BNZ	MainPutSolutionToCU04_Fin05

				CALL	MainAddWaterToCU01_Init
				BRA	MainPutSolutionToCU04_FinRet
MainPutSolutionToCU04_Fin05:
; other states
				CALL	MainCheckE_StatusStateR
				BRA	MainPutSolutionToCU04_FinRet
MainPutSolutionToCU04_FinRet:
	                        RETURN

;--------------------------------------------------------------------
MainAddWaterToCU01_Init:
				CALL	K9_On
; sending command to CU to state 0x02
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

				MOVLW	0x06	;
	                        CALL    SendCommandToCU

				MOVLW	_MainAddWaterToCU01
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainAddWaterToCU01:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterToCU01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAddWaterToCU01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainAddWaterToCU01_Ret
MainAddWaterToCU01Nxt:

				CALL	MainAddWaterToCU01_Init
				BRA	MainAddWaterToCU01_Ret
MainAddWaterToCU01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAddWaterToCU01_02c
MainAddWaterToCU01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainAddWaterToCU01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
	                        CALL    ExpectOK
	                        BZ      MainAddWaterToCU01_OK
;				CALL	ParseCU_Status
;				MOVLW	_ParseCU_FinishedAll
;				SUBWF	ParseCU_State,w
;				BZ	MainAddWaterToCU01_OK

				CALL	ClearElapsedTime
				BRA	MainAddWaterToCU01t
MainAddWaterToCU01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainAddWaterToCU01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainAddWaterToCU01_Nothing
MainAddWaterToCU01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainAddWaterToCU02_Init
				CALL	MainPauseStateInit
				GOTO	MainAddWaterToCU01_Ret
MainAddWaterToCU01_Nothing:
;				CALL	ClearScreen
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainAddWaterToCU01_Ret
MainAddWaterToCU01_Ret:
				RETURN

;--------------------------------------------------------------------
MainAddWaterToCU02_Init:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainAddWaterToCU02
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainAddWaterToCU02:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAddWaterToCU02_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainAddWaterToCU02_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainAddWaterToCU02_Ret
;MainAddWaterToCU02Nxt:

;				CALL	MainCheckE_StatusState01_Init
;				BRA	MainAddWaterToCU02_Ret
MainAddWaterToCU02_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainAddWaterToCU02_02c
MainAddWaterToCU02_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainAddWaterToCU02t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainAddWaterToCU02_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainAddWaterToCU02_OK

				CALL	ClearElapsedTime
				BRA	MainAddWaterToCU02t
MainAddWaterToCU02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainAddWaterToCU02_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainAddWaterToCU02_Nothing
MainAddWaterToCU02_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainAddWaterToCU02_Fin
				CALL	MainPauseStateInit
				GOTO	MainAddWaterToCU02_Ret
MainAddWaterToCU02_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainAddWaterToCU02_Ret
MainAddWaterToCU02_Ret:
				RETURN

;--------------------------------------------------------------------
MainAddWaterToCU02_Fin:
				MOVLW	0x06
				SUBWF	CU_Status,w
				BNZ	MainAddWaterToCU02_01

				CALL	MainCheckE_StatusStateR
				BRA	MainAddWaterToCU02_FinRet
MainAddWaterToCU02_01:
; other CU states
				CALL	MainCheckE_StatusStateR
				BRA	MainAddWaterToCU02_FinRet
MainAddWaterToCU02_FinRet:
				RETURN

;--------------------------------------------------------------------
MainStartE_ProcessInCU01_Init:
; sending command to CU to state 0x02
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

				MOVLW	0x08	;
	                        CALL    SendCommandToCU

				MOVLW	_MainStartE_ProcessInCU01
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainStartE_ProcessInCU01:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainStartE_ProcessInCU01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainStartE_ProcessInCU01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainStartE_ProcessInCU01_Ret
MainStartE_ProcessInCU01Nxt:

				CALL	MainStartE_ProcessInCU01_Init
				BRA	MainStartE_ProcessInCU01_Ret
MainStartE_ProcessInCU01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainStartE_ProcessInCU01_02c
MainStartE_ProcessInCU01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainStartE_ProcessInCU01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
	                        CALL    ExpectOK
	                        BZ      MainStartE_ProcessInCU01_OK
;				CALL	ParseCU_Status
;				MOVLW	_ParseCU_FinishedAll
;				SUBWF	ParseCU_State,w
;				BZ	MainStartE_ProcessInCU01_OK

				CALL	ClearElapsedTime
				BRA	MainStartE_ProcessInCU01t
MainStartE_ProcessInCU01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainStartE_ProcessInCU01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainStartE_ProcessInCU01_Nothing
MainStartE_ProcessInCU01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainStartE_ProcessInCU02_Init
				CALL	MainPauseStateInit
				GOTO	MainStartE_ProcessInCU01_Ret
MainStartE_ProcessInCU01_Nothing:
;				CALL	ClearScreen
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainStartE_ProcessInCU01_Ret
MainStartE_ProcessInCU01_Ret:
				RETURN

;--------------------------------------------------------------------
MainStartE_ProcessInCU02_Init:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainStartE_ProcessInCU02
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainStartE_ProcessInCU02:
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainStartE_ProcessInCU02_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainStartE_ProcessInCU02_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
;				CALL	MainOperatorPauseStateC_Init
;				CALL	MainWaitStartStateInit
				BRA	MainStartE_ProcessInCU02_Ret
;MainStartE_ProcessInCU02Nxt:

;				CALL	MainCheckE_StatusStateR
;				BRA	MainStartE_ProcessInCU02_Ret
MainStartE_ProcessInCU02_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainStartE_ProcessInCU02_02c
MainStartE_ProcessInCU02_02c:
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainStartE_ProcessInCU02t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainStartE_ProcessInCU02_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainStartE_ProcessInCU02_OK

				CALL	ClearElapsedTime
				BRA	MainStartE_ProcessInCU02t
MainStartE_ProcessInCU02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainStartE_ProcessInCU02_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainStartE_ProcessInCU02_Nothing
MainStartE_ProcessInCU02_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainStartE_ProcessInCU02_Fin
				CALL	MainPauseStateInit
				GOTO	MainStartE_ProcessInCU02_Ret
MainStartE_ProcessInCU02_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
				CALL	MainCheckE_StatusStateR
				BRA	MainStartE_ProcessInCU02_Ret
MainStartE_ProcessInCU02_Ret:
				RETURN

;--------------------------------------------------------------------
MainStartE_ProcessInCU02_Fin:
				MOVLW	0x08
				SUBWF	CU_Status,w
				BNZ	MainStartE_ProcessInCU02_01

				CALL	MainCheckE_StatusStateR
				BRA	MainStartE_ProcessInCU02_FinRet
MainStartE_ProcessInCU02_01:
; other CU states
				CALL	MainCheckE_StatusStateR
				BRA	MainStartE_ProcessInCU02_FinRet
MainStartE_ProcessInCU02_FinRet:
				RETURN

;--------------------------------------------------------------------
MainStartFlowOutInCU01_Entry:
				CALL	GetDestReservoirLevel
				MOVWF	temp
				MOVLW	D'88'	; 7/8 capacity
				SUBWF	temp,w
				BC	MainStartFlowOutInCU01_EntryOvf
; if <d'88'
				CALL	K8_On
				CALL	K7_Off
				MOVLW	0x0A
				SUBWF	CU_Status,w
				BNZ	MainStartFlowOutInCU01_Entry01
				GOTO	MainStartFlowOutInCU02_Init
MainStartFlowOutInCU01_Entry01:
				GOTO	MainStartFlowOutInCU01_Init
; overflow
MainStartFlowOutInCU01_EntryOvf:
				MOVLW	0x09
				SUBWF	CU_Status,w
				BNZ	MainStartFlowOutInCU01_Entry02

				CALL	K8_Off
				GOTO	MainCheckE_StatusStateR
MainStartFlowOutInCU01_Entry02:
				GOTO	MainStopFlowOutInCU01_Init
				
				BRA	MainStartFlowOutInCU01_Init
;--------------------------------------------------------------------
MainStartFlowOutInCU01_Init:
; sending command to CU to state 0x02
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

				MOVLW	0x0A	;
	                        CALL    SendCommandToCU

				MOVLW	_MainStartFlowOutInCU01
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainStartFlowOutInCU01:
				CALL	CheckDstReservoirOverflow
				BNZ	MainStartFlowOutInCU01c
				MOVLW	_OutputTankOverflowError
				GOTO	CriticalErrorHalt
MainStartFlowOutInCU01c:
;--------------------------------------------------------------------
#if 1
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainStartFlowOutInCU01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainStartFlowOutInCU01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainStopFlowOutInCU01_Init
;				CALL	MainWaitStartStateInit
				BRA	MainStartFlowOutInCU01_Ret
MainStartFlowOutInCU01Nxt:

				CALL	MainStartFlowOutInCU01_Init
				BRA	MainStartFlowOutInCU01_Ret
MainStartFlowOutInCU01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainStartFlowOutInCU01_02c
MainStartFlowOutInCU01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainStartFlowOutInCU01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
	                        CALL    ExpectOK
	                        BZ      MainStartFlowOutInCU01_OK
;				CALL	ParseCU_Status
;				MOVLW	_ParseCU_FinishedAll
;				SUBWF	ParseCU_State,w
;				BZ	MainStartFlowOutInCU01_OK

				CALL	ClearElapsedTime
				BRA	MainStartFlowOutInCU01t
MainStartFlowOutInCU01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainStartFlowOutInCU01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainStartFlowOutInCU01_Nothing
MainStartFlowOutInCU01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_StatusF

				MOVLW	_MainStartFlowOutInCU02_Init
				CALL	MainPauseStateInit
				GOTO	MainStartFlowOutInCU01_Ret
MainStartFlowOutInCU01_Nothing:
;				CALL	ClearScreen
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status

				CALL	MainCheckE_StatusStateR
				BRA	MainStartFlowOutInCU01_Ret
MainStartFlowOutInCU01_Ret:
				RETURN

;--------------------------------------------------------------------
MainStartFlowOutInCU02_Init:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainStartFlowOutInCU02
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainStartFlowOutInCU02:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainStartFlowOutInCU02_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainStartFlowOutInCU02_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainStartFlowOutInCU02_Ret
;MainStartFlowOutInCU02Nxt:

;				CALL	MainCheckE_StatusStateR
;				BRA	MainStartFlowOutInCU02_Ret
MainStartFlowOutInCU02_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainStartFlowOutInCU02_02c
MainStartFlowOutInCU02_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainStartFlowOutInCU02t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainStartFlowOutInCU02_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainStartFlowOutInCU02_OK

				CALL	ClearElapsedTime
				BRA	MainStartFlowOutInCU02t
MainStartFlowOutInCU02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainStartFlowOutInCU02_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainStartFlowOutInCU02_Nothing
MainStartFlowOutInCU02_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_StatusF

				MOVLW	_MainStartFlowOutInCU02_Fin
				CALL	MainPauseStateInit
				GOTO	MainStartFlowOutInCU02_Ret
MainStartFlowOutInCU02_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
				CALL	MainCheckE_StatusStateR
				BRA	MainStartFlowOutInCU02_Ret
MainStartFlowOutInCU02_Ret:
				RETURN

;--------------------------------------------------------------------
MainStartFlowOutInCU02_Fin:
				MOVLW	0x01
				SUBWF	CU_Status,w
				BNZ	MainStartFlowOutInCU02_01

				CALL	K8_Off
				GOTO	MainCheckE_StatusStateR
;				BRA	MainStartFlowOutInCU02_FinRet
MainStartFlowOutInCU02_01:
				MOVLW	0x0A
				SUBWF	CU_Status,w
				BNZ	MainStartFlowOutInCU02_0A

				CALL	MainStartFlowOutInCU01_Entry
				BRA	MainStartFlowOutInCU02_FinRet
MainStartFlowOutInCU02_0A:
; other CU states
				CALL	K8_Off
				GOTO	MainCheckE_StatusStateR
				BRA	MainStartFlowOutInCU02_FinRet
MainStartFlowOutInCU02_FinRet:
				RETURN

;--------------------------------------------------------------------
MainStopFlowOutInCU01_Init:
; sending command to CU to state 0x02
	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

				MOVLW	0x09	;
	                        CALL    SendCommandToCU

				MOVLW	_MainStopFlowOutInCU01
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainStopFlowOutInCU01:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainStopFlowOutInCU01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainStopFlowOutInCU01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
;				CALL	MainOperatorPauseStateInit
				BRA	MainStopFlowOutInCU01_Ret
MainStopFlowOutInCU01Nxt:

				CALL	MainStopFlowOutInCU01_Init
				BRA	MainStopFlowOutInCU01_Ret
MainStopFlowOutInCU01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainStopFlowOutInCU01_02c
MainStopFlowOutInCU01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainStopFlowOutInCU01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
	                        CALL    ExpectOK
	                        BZ      MainStopFlowOutInCU01_OK
;				CALL	ParseCU_Status
;				MOVLW	_ParseCU_FinishedAll
;				SUBWF	ParseCU_State,w
;				BZ	MainStopFlowOutInCU01_OK

				CALL	ClearElapsedTime
				BRA	MainStopFlowOutInCU01t
MainStopFlowOutInCU01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainStopFlowOutInCU01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainStopFlowOutInCU01_Nothing
MainStopFlowOutInCU01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainStopFlowOutInCU02_Init
				CALL	MainPauseStateInit
				GOTO	MainStopFlowOutInCU01_Ret
MainStopFlowOutInCU01_Nothing:
;				CALL	ClearScreen
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status

				CALL	MainCheckE_StatusStateR
				BRA	MainStopFlowOutInCU01_Ret
MainStopFlowOutInCU01_Ret:
				RETURN

;--------------------------------------------------------------------
MainStopFlowOutInCU02_Init:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendStatusCommandToCU

				MOVLW	_MainStopFlowOutInCU02
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainStopFlowOutInCU02:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainStopFlowOutInCU02_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainStopFlowOutInCU02_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainStopFlowOutInCU02_Ret
;MainStopFlowOutInCU02Nxt:

;				CALL	MainCheckE_StatusStateR
;				BRA	MainStopFlowOutInCU02_Ret
MainStopFlowOutInCU02_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainStopFlowOutInCU02_02c
MainStopFlowOutInCU02_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainStopFlowOutInCU02t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainStopFlowOutInCU02_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainStopFlowOutInCU02_OK

				CALL	ClearElapsedTime
				BRA	MainStopFlowOutInCU02t
MainStopFlowOutInCU02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainStopFlowOutInCU02_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainStopFlowOutInCU02_Nothing
MainStopFlowOutInCU02_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainStopFlowOutInCU02_Fin
				CALL	MainPauseStateInit
				GOTO	MainStopFlowOutInCU02_Ret
MainStopFlowOutInCU02_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
				CALL	MainCheckE_StatusStateR
				BRA	MainStopFlowOutInCU02_Ret
MainStopFlowOutInCU02_Ret:
				RETURN

;--------------------------------------------------------------------
MainStopFlowOutInCU02_Fin:
				MOVLW	0x01
				SUBWF	CU_Status,w
				BNZ	MainStopFlowOutInCU02_01
				BRA	MainStopFlowOutInCU02_0A1
;				BRA	MainStopFlowOutInCU02_FinRet
MainStopFlowOutInCU02_01:
				MOVLW	0x09
				SUBWF	CU_Status,w
				BNZ	MainStopFlowOutInCU02_09
				BRA	MainStopFlowOutInCU02_0A1
;				BRA	MainStopFlowOutInCU02_FinRet
MainStopFlowOutInCU02_09:
				MOVLW	0x0A
				SUBWF	CU_Status,w
				BNZ	MainStopFlowOutInCU02_0A
				BRA	MainStopFlowOutInCU02_0A1
;				BRA	MainStopFlowOutInCU02_FinRet
MainStopFlowOutInCU02_0A:
; other CU states
MainStopFlowOutInCU02_0A1:
				CALL	K8_Off
				CALL	MainCheckE_StatusStateR
				BRA	MainStopFlowOutInCU02_FinRet
MainStopFlowOutInCU02_FinRet:
				RETURN

;--------------------------------------------------------------------
MainReadCU_Err01_Init:
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendErrCommandToCU

				MOVLW	_MainReadCU_Err01
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainReadCU_Err01:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainReadCU_Err01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainReadCU_Err01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
;				CALL	MainWaitStartStateInit
				BRA	MainReadCU_Err01_Ret

;				CALL	MainCheckE_StatusState01_Init
;				BRA	MainReadCU_Err01_Ret
MainReadCU_Err01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainReadCU_Err01_02c
MainReadCU_Err01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainReadCU_Err01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainReadCU_Err01_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainReadCU_Err01_OK

				CALL	ClearElapsedTime
				BRA	MainReadCU_Err01t
MainReadCU_Err01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainReadCU_Err01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainReadCU_Err01_Nothing
MainReadCU_Err01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status

				MOVLW	_MainReadCU_Err01_Fin
				CALL	MainPauseStateInit
				GOTO	MainReadCU_Err01_Ret
MainReadCU_Err01_Nothing:
			MOVLW	0xFF
			MOVWF	CU_Status
			CALL	DisplayCU_Status
;                                CALL    MainCheckE_StatusState01_Init
				CALL	MainCheckE_StatusStateR
				BRA	MainReadCU_Err01_Ret
MainReadCU_Err01_Ret:
				RETURN
;--------------------------------------------------------------------
MainReadCU_Err01_Fin:
; $$$ check CU error codes here
				MOVLW	_CU_OverflowError
				SUBWF	CU_Status,w
				BNZ	MainReadCU_Err01_Fin01
; overflow - halt
				CALL	K9_Off
	                        MOVLW   _CU_OverflowError
	                        GOTO    CriticalErrorHalt
MainReadCU_Err01_Fin01:
; initialize CU_Status since it was used as ErrorCode here
				MOVLW	0xFF
				MOVWF	CU_Status

				CALL	MainCheckE_StatusStateR
				RETURN

;--------------------------------------------------------------------
; in: W: MainProcessState to go after "pause" (idle loops)
;--------------------------------------------------------------------
MainPauseStateInit:
	                        MOVWF   MainPauseStateToKeep
	                        MOVLW   _MainPauseState01
	                        CALL    SetMainProcessState
	                        RETURN
;--------------------------------------------------------------------
MainPauseState01:
	                        CALL    SetCU_IntercommandTimeout
	                        CALL    ClearElapsedTime

	                        MOVLW   _MainPauseState02
	                        CALL    SetMainProcessState
	                        RETURN
;--------------------------------------------------------------------
MainPauseState02:
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPauseState02t                ; empty queue
; we have data received
	                        CALL    GetByteFromRX1_Queue
MainPauseState02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPauseState02_Ret     ; continue to wait
; timeout
; change to the next state
	                        MOVF    MainPauseStateToKeep,w
	                        CALL    SetMainProcessState
				BRA	MainPauseState02_Ret
MainPauseState02f:
				CALL	MainCheckE_StatusState01_Init
				BRA	MainPauseState02_Ret
MainPauseState02_Ret:
                        	RETURN

;--------------------------------------------------------------------
; in: W: MainProcessState to go after "pause" (idle loops)
;--------------------------------------------------------------------
MainPause2_StateInit:
	                        MOVWF   MainPauseStateToKeep
	                        MOVLW   _MainPause2_State01
	                        CALL    SetMainProcessState
	                        RETURN
;--------------------------------------------------------------------
MainPause2_State01:
	                        CALL    SetCU_IntercommandShortTimeout
	                        CALL    ClearElapsedTime

	                        MOVLW   _MainPause2_State02
	                        CALL    SetMainProcessState
	                        RETURN
;--------------------------------------------------------------------
MainPause2_State02:
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainPause2_State02t                ; empty queue
; we have data received
	                        CALL    GetByteFromRX1_Queue
MainPause2_State02t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainPause2_State02_Ret     ; continue to wait
; timeout
; change to the next state
	                        MOVF    MainPauseStateToKeep,w
	                        CALL    SetMainProcessState
				BRA	MainPause2_State02_Ret
MainPause2_State02f:
				CALL	MainCheckE_StatusState01_Init
				BRA	MainPause2_State02_Ret
MainPause2_State02_Ret:
                        	RETURN

;--------------------------------------------------------------------
MainShowVoltageA_State:
				CALL	FlushSerial1

				CALL	SetScreenToVoltageA
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainShowVoltageA_StateNxt

				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainShowVoltageA_State01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainShowVoltageA_State01c		; next
				BSF	ButtonFlag,_NotN1_Button
MainShowVoltageA_StateNxt:
; change state
				MOVLW	_MainShowVoltageB_State
                                CALL    SetMainProcessState
				BRA	MainShowVoltageA_StateRet
MainShowVoltageA_State01:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainShowVoltageA_State01c
MainShowVoltageA_State01c:

MainShowVoltageA_StateRet:
				RETURN

;--------------------------------------------------------------------
MainShowVoltageB_State:
				CALL	FlushSerial1

				CALL	SetScreenToVoltageB
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainShowVoltageB_StateNxt

				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainShowVoltageB_State01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainShowVoltageB_State01c		; next
				BSF	ButtonFlag,_NotN1_Button
MainShowVoltageB_StateNxt:
; change state
				MOVLW	_MainShowVoltageC_State
                                CALL    SetMainProcessState
				BRA	MainShowVoltageB_StateRet
MainShowVoltageB_State01:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainShowVoltageB_State01c
MainShowVoltageB_State01c:

MainShowVoltageB_StateRet:
				RETURN

;--------------------------------------------------------------------
MainShowVoltageC_State:
				CALL	FlushSerial1

				CALL	SetScreenToVoltageC
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainShowVoltageC_StateNxt

				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainShowVoltageC_State01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainShowVoltageC_State01c		; next
				BSF	ButtonFlag,_NotN1_Button
MainShowVoltageC_StateNxt:
; change state - back
				CALL	SetScreenWaitStartMode

				MOVLW	_MainWaitStartState
                                CALL    SetMainProcessState
				BRA	MainShowVoltageC_StateRet
MainShowVoltageC_State01:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainShowVoltageC_State01c
MainShowVoltageC_State01c:

MainShowVoltageC_StateRet:
				RETURN

;--------------------------------------------------------------------
MainCorrectionYYMMDD_State:
				CALL	FlushSerial1
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainCorrectionYYMMDD_StateFin

;--------------------------------------------------------------------
				CALL	CheckK3_Button
; check K3 button
				BTFSS	K3_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCorrectionYYMMDD_State01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK3_Button
				BRA	MainCorrectionYYMMDD_State01c		; next
				BSF	ButtonFlag,_NotK3_Button
MainCorrectionYYMMDD_StateFin:
; change state - back

				MOVLW	_MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM

				CALL	MainWaitStartStateInit		; and switch to MainWaitStartState
				BRA	MainCorrectionYYMMDD_StateRet
MainCorrectionYYMMDD_State01:
				BCF	ButtonFlag,_NotK3_Button
				BRA	MainCorrectionYYMMDD_State01c
MainCorrectionYYMMDD_State01c:
;--------------------------------------------------------------------
				CALL	CheckK2_Button

                                BTFSS   K2_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     YearsCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     YearsCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
YearsCorrectionState01b:
                                BTFSS   K2_ButtonFlags,_ButtonTimeout
                                BRA     YearsCorrectionState01		; next
; update Years
                                CALL    ClearK2_ButtonCounter
                                BCF     K2_ButtonFlags,_ButtonTimeout
; update Years on RTC chip
                                CALL    ModifyYears
                                MOVF    Years,w
                                CALL    SetPCF_Years
; set screen 
; display YYMMDD
				CALL	ReadCurrentDate
				CALL	LED_DisplayDate

                                BRA     YearsCorrectionState01
YearsCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     YearsCorrectionState01
YearsCorrectionState01:
;--------------------------------------------------------------------
				CALL	CheckK1_Button

                                BTFSS   K1_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     MonthsCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     MonthsCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
MonthsCorrectionState01b:
                                BTFSS   K1_ButtonFlags,_ButtonTimeout
                                BRA     MonthsCorrectionState01		; next
; update Months
                                CALL    ClearK1_ButtonCounter
                                BCF     K1_ButtonFlags,_ButtonTimeout
; update Months on RTC chip
                                CALL    ModifyMonths
                                MOVF    Months,w
                                CALL    SetPCF_Months
; set screen 
; display YYMMDD
				CALL	ReadCurrentDate
				CALL	LED_DisplayDate

                                BRA     MonthsCorrectionState01
MonthsCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     MonthsCorrectionState01
MonthsCorrectionState01:
;--------------------------------------------------------------------
				CALL	CheckK9_Button
                                BTFSS   K9_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     DaysCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     DaysCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
DaysCorrectionState01b:
                                BTFSS   K9_ButtonFlags,_ButtonTimeout
                                BRA     DaysCorrectionState01		; next
; update Days
                                CALL    ClearK9_ButtonCounter
                                BCF     K9_ButtonFlags,_ButtonTimeout
; update Days on RTC chip
                                CALL    ModifyDays
                                MOVF    Days,w
                                CALL    SetPCF_Days
; set screen 
; display YYMMDD
				CALL	ReadCurrentDate
				CALL	LED_DisplayDate

                                BRA     DaysCorrectionState01
DaysCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     DaysCorrectionState01
DaysCorrectionState01:

MainCorrectionYYMMDD_StateRet:
				RETURN

;--------------------------------------------------------------------
MainCorrectionHHMM_State:
				CALL	FlushSerial1
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainCorrectionHHMM_StateFin

				CALL	CheckK3_Button
				CALL	CheckK2_Button
				CALL	CheckK1_Button
				CALL	CheckK9_Button
; check K2 button
				BTFSS	K2_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCorrectionHHMM_State01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK2_Button
				BRA	MainCorrectionHHMM_State01c		; next
				BSF	ButtonFlag,_NotK2_Button
MainCorrectionHHMM_StateFin:
; change state - back
#if 1
; disable flashing
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenWaitStartMode

				MOVLW	_MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM

                                MOVLW   _MainWaitStartState
                                CALL    SetMainProcessState
#endif
;				CALL	MainWaitStartStateInit		; and switch to MainWaitStartState
				BRA	MainCorrectionHHMM_StateRet
MainCorrectionHHMM_State01:
				BCF	ButtonFlag,_NotK2_Button
				BRA	MainCorrectionHHMM_State01c
MainCorrectionHHMM_State01c:
;--------------------------------------------------------------------
                                BTFSS   K1_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     HoursCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     HoursCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
HoursCorrectionState01b:
                                BTFSS   K1_ButtonFlags,_ButtonTimeout
                                BRA     HoursCorrectionState01		; next
; update Hours
                                CALL    ClearK1_ButtonCounter
                                BCF     K1_ButtonFlags,_ButtonTimeout
; update Hours on RTC chip
                                CALL    ModifyHours
                                MOVF    Hours,w
                                CALL    SetPCF_Hours
; set screen 
; display HHMM
				CALL	ReadCurrentTime
				CALL	LED_DisplayTimeHHMM

                                BRA     HoursCorrectionState01
HoursCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     HoursCorrectionState01
HoursCorrectionState01:
;--------------------------------------------------------------------
                                BTFSS   K9_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     MinutesCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     MinutesCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
MinutesCorrectionState01b:
                                BTFSS   K9_ButtonFlags,_ButtonTimeout
                                BRA     MinutesCorrectionState01		; next
; update Minutes
                                CALL    ClearK9_ButtonCounter
                                BCF     K9_ButtonFlags,_ButtonTimeout
; update Minutes on RTC chip
; clear seconds
				MOVLW	0x00
                                CALL    SetPCF_Seconds

                                CALL    ModifyMinutes
                                MOVF    Minutes,w
                                CALL    SetPCF_Minutes
; set screen 
; display HHMM
				CALL	ReadCurrentTime
				CALL	LED_DisplayTimeHHMM

                                BRA     MinutesCorrectionState01
MinutesCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     MinutesCorrectionState01
MinutesCorrectionState01:
MainCorrectionHHMM_StateRet:
				RETURN

;--------------------------------------------------------------------
MainCorrectionMixTimeStateInit:
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	LED_DisplayMixTime
				MOVLW	_MainCorrectionMixTimeState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainCorrectionMixTimeState:
				CALL	FlushSerial1
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainCorrectionMixTimeStateFin

				CALL	CheckK2_Button
				CALL	CheckK3_Button
;--------------------------------------------------------------------
; check K1 button
				CALL	CheckK1_Button

				BTFSS	K1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainCorrectionMixTimeState01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK1_Button
				BRA	MainCorrectionMixTimeState01c		; next
				BSF	ButtonFlag,_NotK1_Button
MainCorrectionMixTimeStateFin:
; change state - back
				MOVLW	_MainWaitStartState
				CALL	WriteMainProcessStateToNVRAM

				CALL	MainWaitStartStateInit		; and switch to MainWaitStartState
				BRA	MainCorrectionMixTimeStateRet
MainCorrectionMixTimeState01:
				BCF	ButtonFlag,_NotK1_Button
				BRA	MainCorrectionMixTimeState01c
MainCorrectionMixTimeState01c:
;--------------------------------------------------------------------
; check K9 button
				CALL	CheckK9_Button

                                BTFSS   K9_ButtonFlags,_ButtonCurrentlyPressed
                                BRA     MixTimeCorrectionState01a

				CALL	ClearElapsedTime
                                BTFSS   CorrectionFlag,_FirstEntryC
                                BRA     MixTimeCorrectionState01b
; change direction on each press
                                BTG     CorrectionFlag,_Direction
                                BCF     CorrectionFlag,_FirstEntryC
MixTimeCorrectionState01b:
                                BTFSS   K9_ButtonFlags,_ButtonTimeout
                                BRA     MixTimeCorrectionState01		; next
; update MixTime
                                CALL    ClearK9_ButtonCounter
                                BCF     K9_ButtonFlags,_ButtonTimeout
; update value
                                CALL    ModifyMixTime
; set screen 
				CALL	LED_DisplayMixTime

                                BRA     MixTimeCorrectionState01
MixTimeCorrectionState01a:
                                BSF     CorrectionFlag,_FirstEntryC
                                BRA     MixTimeCorrectionState01
MixTimeCorrectionState01:
;--------------------------------------------------------------------
MainCorrectionMixTimeStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualStateInit:
				CALL	N1_Off
				CALL	N2_Off

				CALL	K2_Off

				CALL	K1_Off
				CALL	K3_Off
				CALL	K7_Off
				CALL	K9_Off

				CALL	SetScreenManualMode
; change state
				CALL	SetStatusLED_To_Alarm
				CALL	ManualModeLED_On

                                MOVLW   _MainManualState
                                CALL    SetMainProcessState

                                MOVLW   _MainManualState
				CALL	WriteMainProcessStateToNVRAM
				RETURN

;--------------------------------------------------------------------
MainManualState:
				CALL	FlushSerial1
; turn off K1 if Source tank full
				CALL	GetSourceReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainManualState00a
; finished (filled to 100%)
				CALL	K1_Off
MainManualState00a:
; turn off K8 if Destination tank full
				CALL	GetDestReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainManualState00b
; finished (filled to 100%)
				CALL	K8_Off

MainManualState00b:

				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainManualState01c
				BSF	ButtonFlag,_NotN1_Button

				CALL	ToggleN1
				BRA	MainManualState01c
MainManualState01:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainManualState01c
MainManualState01c:
;--------------------------------------------------------------------
				CALL	CheckK3_Button
; check K3 button
				BTFSS	K3_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState02
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK3_Button
				BRA	MainManualState02c
				BSF	ButtonFlag,_NotK3_Button
				CALL	ToggleK3
				BRA	MainManualState02c
MainManualState02:
				BCF	ButtonFlag,_NotK3_Button
				BRA	MainManualState02c
MainManualState02c:
;--------------------------------------------------------------------
				CALL	CheckK2_Button
; check K2 button
				BTFSS	K2_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState03
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK2_Button
				BRA	MainManualState03c
				BSF	ButtonFlag,_NotK2_Button
				CALL	ToggleK2
				BRA	MainManualState03c
MainManualState03:
				BCF	ButtonFlag,_NotK2_Button
				BRA	MainManualState03c
MainManualState03c:
;--------------------------------------------------------------------
				CALL	CheckK1_Button
; check K1 button
				BTFSS	K1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState04
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK1_Button
				BRA	MainManualState04c
				BSF	ButtonFlag,_NotK1_Button

				CALL	GetSourceReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainManualState04a
; finished (filled to 100%)
				CALL	K1_Off
				BRA	MainManualState04c
MainManualState04a:
				CALL	ToggleK1
				BRA	MainManualState04c
MainManualState04:
				BCF	ButtonFlag,_NotK1_Button
				BRA	MainManualState04c
MainManualState04c:
;--------------------------------------------------------------------
				CALL	CheckK9_Button
; check K9 button
				BTFSS	K9_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState05
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK9_Button
				BRA	MainManualState05c
				BSF	ButtonFlag,_NotK9_Button
				CALL	ToggleK9
				BRA	MainManualState05c
MainManualState05:
				BCF	ButtonFlag,_NotK9_Button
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

				CALL	ToggleK7
;				CALL	N1_Off
;				CALL	K3_Off
;				CALL	K2_Off
;				CALL	K1_Off
;;				CALL	K9_Off

				BRA	MainManualStateRet
MainManualState06:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainManualState06c
MainManualState06c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState07
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainManualState07c
				BSF	ButtonFlag,_NotManualButton
; 
				CALL	N1_Off
				CALL	K3_Off
				CALL	K2_Off
				CALL	K1_Off
;				CALL	K9_Off

; change state
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_To_Ready

				CALL	SetScreenWaitStartMode

				CALL	ManualModeLED_Off

                                MOVLW   _MainWaitStartState
                                CALL    SetMainProcessState
				CALL	WriteMainProcessStateToNVRAM
				BRA	MainManualState07c
MainManualState07:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainManualState07c
MainManualState07c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState08
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainManualState08c
				BSF	ButtonFlag,_NotStartButton

				CALL	GetDestReservoirLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	MainManualState08a
; finished (filled to 100%)
				CALL	K8_Off
				BRA	MainManualState08c
MainManualState08a:
				CALL	ToggleK8
				BRA	MainManualStateRet
MainManualState08:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainManualState08c
MainManualState08c:

MainManualStateRet:
				RETURN

;--------------------------------------------------------------------
MainClockTestState:
				CALL	FlushSerial1

                                CALL    ReadCurrentTime
                                CALL    DisplayHHMMSS

                                CALL    UpdateDecimalPoint

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BZ	MainClockTestStateNxt
;--------------------------------------------------------------------
; check K9 button
				CALL	CheckK9_Button
				BTFSS	K9_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainClockTestState01
				CALL	ClearElapsedTime
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK9_Button
				BRA	MainClockTestState01c		; next
				BSF	ButtonFlag,_NotK9_Button
MainClockTestStateNxt:
; change state - back
				CALL	MainWaitStartStateInit
				BRA	MainClockTestStateRet
MainClockTestState01:
				BCF	ButtonFlag,_NotK9_Button
				BRA	MainClockTestState01c
MainClockTestState01c:
;--------------------------------------------------------------------

MainClockTestStateRet:
				RETURN

;--------------------------------------------------------------------
MainEmergencyOff01_Init:
				MOVLW	D'1'
				MOVWF	E_Number
MainEmergencyOff01_Init01:
;	                        CALL    ExpectOK_Init
				CALL	ParseCU_StatusInit
	                        BCF     CU_Flags,_CU_FlagsResponseReceived
	                        BCF     Flag,_Passed

				CALL	SetCU_AnswerTimeout
				CALL	ClearElapsedTime

	                        CALL    SendOffCommandToCU

				MOVLW	_MainEmergencyOff01
                                CALL    SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainEmergencyOff01:
#if 0
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainEmergencyOff01_02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainEmergencyOff01_02c		; next
				BSF	ButtonFlag,_NotStopButton
;
				CALL	MainWaitStartStateInit
				BRA	MainEmergencyOff01_Ret
MainEmergencyOff01_02:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainEmergencyOff01_02c
MainEmergencyOff01_02c:
#endif
;--------------------------------------------------------------------

; Wait for the command to complete
; send/receive
	                        CALL    RX_TX1
	                        CALL    RX1_QueueStatusEmpty
	                        BZ      MainEmergencyOff01t              ; empty queue
; we have data received
	                        BSF     CU_Flags,_CU_FlagsResponseReceived
	                        CALL    GetByteFromRX1_Queue
;	                        CALL    ExpectOK
;	                        BZ      MainEmergencyOff01_OK
				CALL	ParseCU_Status
				MOVLW	_ParseCU_FinishedAll
				SUBWF	ParseCU_State,w
				BZ	MainEmergencyOff01_OK

				CALL	ClearElapsedTime
				BRA	MainEmergencyOff01t
MainEmergencyOff01t:
	                        CALL    IncElapsedTime
				CALL	TimeoutCheck
	                        BNZ     MainEmergencyOff01_Ret   ; continue to wait
; timeout
; check if we have received something
	                        BTFSS   CU_Flags,_CU_FlagsResponseReceived
	                        BRA     MainEmergencyOff01_Nothing
MainEmergencyOff01_OK:
; OK received
	                        CALL    SetCU_AnswerTimeout
	                        CALL    ClearElapsedTime
; change state
				CALL	DisplayCU_Status
MainEmergencyOff01_Nothing:
				MOVLW	_MainEmergencyOff01_Fin
				CALL	MainPause2_StateInit
				GOTO	MainEmergencyOff01_Ret
				BRA	MainEmergencyOff01_Ret
MainEmergencyOff01_Ret:
				RETURN

;--------------------------------------------------------------------
MainEmergencyOff01_Fin:
				INCF	E_Number,f
				MOVF	E_Number,w
				SUBLW	D'5'	; max. allowed value
				BC	MainEmergencyOff01_Fin01
; finished
				CALL	MainCheckAC_VoltagesStateInit
				BRA	MainEmergencyOff01_Fin01_Ret
MainEmergencyOff01_Fin01:
				CALL	MainEmergencyOff01_Init01	; continue other destinations
				BRA	MainEmergencyOff01_Fin01_Ret
MainEmergencyOff01_Fin01_Ret:
				RETURN

;--------------------------------------------------------------------
MainCheckAC_VoltagesStateInit:
;$$$
				CALL	MainProcessInit
				RETURN

;--------------------------------------------------------------------
MainCheckAC_VoltagesState:
; read MAX_VOLTAGE parameter
	                        MOVLW   HIGH   _EEi_Max_Voltage
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_Max_Voltage
	                        MOVWF   iEE_AddressL
				MOVLW	HIGH	D'250'
	                        CALL    IntEE_Read
				MOVWF	MaxVoltageH
	                        CALL    IncIntEE_Address
	                        CALL    IntEE_Read
				MOVWF	MaxVoltageL
; check if >= max. voltage
				MOVF	MaxVoltageH,w
				SUBWF	VoltageH_A,w
				BNZ	MainCheckAC_Voltages001
				MOVF	MaxVoltageL,w
				SUBWF	VoltageL_A,w
MainCheckAC_Voltages001:
				BNC	MainCheckAC_Voltages002
; no further processing, need urgent shutoff
			CALL	EmergencyOff
; diaplay "AC.A.nnn"
; $$$
MainCheckAC_Voltages002:
				RETURN

;--------------------------------------------------------------------
MainManualStateW_Init:

				CALL	SetScreenManualMode
; change state
				CALL	SetStatusLED_To_Alarm
				CALL	ManualModeLED_On
				MOVLW	_MainManualStateW
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainManualStateW:
				CALL	FlushSerial1

				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainManualStateW01c
				BSF	ButtonFlag,_NotN1_Button
				CALL	ToggleN1
				BRA	MainManualStateW01c
MainManualStateW01:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainManualStateW01c
MainManualStateW01c:
;--------------------------------------------------------------------
				CALL	CheckK3_Button
; check K3 button
				BTFSS	K3_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK3_Button
				BRA	MainManualStateW02c
				BSF	ButtonFlag,_NotK3_Button
				CALL	ToggleK3
				BRA	MainManualStateW02c
MainManualStateW02:
				BCF	ButtonFlag,_NotK3_Button
				BRA	MainManualStateW02c
MainManualStateW02c:
;--------------------------------------------------------------------
				CALL	CheckK2_Button
; check K2 button
				BTFSS	K2_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK2_Button
				BRA	MainManualStateW03c
				BSF	ButtonFlag,_NotK2_Button
				CALL	ToggleK2
				BRA	MainManualStateW03c
MainManualStateW03:
				BCF	ButtonFlag,_NotK2_Button
				BRA	MainManualStateW03c
MainManualStateW03c:
;--------------------------------------------------------------------
				CALL	CheckK1_Button
; check K1 button
				BTFSS	K1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW04
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK1_Button
				BRA	MainManualStateW04c
				BSF	ButtonFlag,_NotK1_Button
				CALL	ToggleK1
				BRA	MainManualStateW04c
MainManualStateW04:
				BCF	ButtonFlag,_NotK1_Button
				BRA	MainManualStateW04c
MainManualStateW04c:
;--------------------------------------------------------------------
				CALL	CheckK9_Button
; check K9 button
				BTFSS	K9_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW05
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK9_Button
				BRA	MainManualStateW05c
				BSF	ButtonFlag,_NotK9_Button
				CALL	ToggleK9
				BRA	MainManualStateW05c
MainManualStateW05:
				BCF	ButtonFlag,_NotK9_Button
				BRA	MainManualStateW05c
MainManualStateW05c:
;--------------------------------------------------------------------
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW06
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainManualStateW06c
				BSF	ButtonFlag,_NotStopButton

				CALL	ToggleK7
;				CALL	N1_Off
;				CALL	K3_Off
;				CALL	K2_Off
;				CALL	K1_Off
;;				CALL	K9_Off

				BRA	MainManualStateW_Ret
MainManualStateW06:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainManualStateW06c
MainManualStateW06c:
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW07
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainManualStateW07c
				BSF	ButtonFlag,_NotManualButton
; 
				CALL	N1_Off
				CALL	K3_Off
				CALL	K2_Off
				CALL	K1_Off
;				CALL	K9_Off

; change state
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	ManualModeLED_Off

				CALL	ClearScreen
                                CALL    MainCheckE_StatusStateR
				BRA	MainManualStateW07c
MainManualStateW07:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainManualStateW07c
MainManualStateW07c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Stop button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualStateW08
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainManualStateW08c
				BSF	ButtonFlag,_NotStartButton

				CALL	ToggleK8
				BRA	MainManualStateW_Ret
MainManualStateW08:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainManualStateW08c
MainManualStateW08c:

MainManualStateW_Ret:
				RETURN

;--------------------------------------------------------------------
MainOperatorPauseStateInit:
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	N1_Off
				CALL	N2_Off

				CALL	K1_Off
				CALL	K2_Off
				CALL	K3_Off
				CALL	K7_Off
				CALL	K8_Off

				CALL	SetScreenToPause
                                MOVLW   _MainOperatorPauseState
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainOperatorPauseState:
; do nothing while pressed
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOperatorPauseState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainOperatorPauseState01c		; next
				BSF	ButtonFlag,_NotStopButton
; continue
;				CALL	SetScreenToPause
;				CALL	MainCheckE_StatusStateR
				BRA	MainOperatorPauseStateRet
MainOperatorPauseState01:
; button not pressed, return to normal operations
				BCF	ButtonFlag,_NotStopButton
				BRA	MainOperatorPauseState01c
MainOperatorPauseState01c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOperatorPauseState02a
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainOperatorPauseState02c		; next
				BSF	ButtonFlag,_NotStartButton
; continue
				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags
				CALL	ClearScreen
				CALL	MainCheckE_StatusStateR
				BRA	MainOperatorPauseState02c
MainOperatorPauseState02a:
; button not pressed, return to normal operations
				BCF	ButtonFlag,_NotStartButton
				BRA	MainOperatorPauseStateRet
MainOperatorPauseState02c:
;--------------------------------------------------------------------

MainOperatorPauseStateRet:
				RETURN

;--------------------------------------------------------------------
MainOperatorPauseStateA_Init:
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenToPause
                                MOVLW   _MainOperatorPauseStateA
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainOperatorPauseStateA:
; do nothing while pressed
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOperatorPauseStateA01a
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainOperatorPauseStateA01c		; next
				BSF	ButtonFlag,_NotStopButton
; continue
;				CALL	ClearScreen
;				CALL	MainManualStateInit
				BRA	MainOperatorPauseStateA01c
MainOperatorPauseStateA01a:
; button not pressed, return to normal operations
				BCF	ButtonFlag,_NotStopButton
				BRA	MainOperatorPauseStateA01c
MainOperatorPauseStateA01c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOperatorPauseStateA02a
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainOperatorPauseStateA02c		; next
				BSF	ButtonFlag,_NotStartButton
; continue
				CALL	ClearScreen
				CALL	MainAddWaterStateInitNxt
				BRA	MainOperatorPauseStateA02c
MainOperatorPauseStateA02a:
; button not pressed, return to normal operations
				BCF	ButtonFlag,_NotStartButton
				BRA	MainOperatorPauseStateA_Ret
MainOperatorPauseStateA02c:

MainOperatorPauseStateA_Ret:
				RETURN

;--------------------------------------------------------------------
MainOperatorPauseStateB_Init:
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags

				CALL	SetScreenToPause
                                MOVLW   _MainOperatorPauseStateB
                                CALL    SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainOperatorPauseStateB:
; do nothing while pressed
				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOperatorPauseStateB01a
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainOperatorPauseStateB01c		; next
				BSF	ButtonFlag,_NotStopButton
; continue
;				CALL	ClearScreen
;				CALL	MainManualStateInit
				BRA	MainOperatorPauseStateB01c
MainOperatorPauseStateB01a:
; button not pressed, return to normal operations
				BCF	ButtonFlag,_NotStopButton
				BRA	MainOperatorPauseStateB01c
MainOperatorPauseStateB01c:
;--------------------------------------------------------------------
				CALL	CheckStartButton
; check Start button
				BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
				BRA	MainOperatorPauseStateB02a
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainOperatorPauseStateB02c		; next
				BSF	ButtonFlag,_NotStartButton
; continue
				CALL	ClearScreen
				CALL	MainAddWaterMixStateInitNxt
				BRA	MainOperatorPauseStateB02c
MainOperatorPauseStateB02a:
; button not pressed, return to normal operations
				BCF	ButtonFlag,_NotStartButton
				BRA	MainOperatorPauseStateB_Ret
MainOperatorPauseStateB02c:

MainOperatorPauseStateB_Ret:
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
			BCF	Flag,_HighVoltageShutoff

			CLRF	LATA
			MOVLW	_Init_A
			MOVWF	TRISA

; set A/D oscillator to Fosc/16, channel 0 (AN0)
			MOVLW	(1<<VCFG1)|(1<<VCFG0)|(1<<PCFG3)|(1<<PCFG1)
			MOVWF	ADCON1


; select acquisition time and conversion clock
; used VREF- on AN2, VREF+ on AN3
			MOVLW	(1<<ADFM)|(1<<ACQT0)|(1<<ADCS2)|(1<<ADCS0)
			MOVWF	ADCON2
; turn ADC on
			MOVLW	(1<<ADON)
			MOVWF	ADCON0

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
			MOVLW	(1<<ADON)		; Select AN0 channel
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
			MOVLW	(1<<ADON)|(1<<CHS0)		; Select AN1 channel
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
			MOVLW	(1<<ADON)|(1<<CHS2)		; Select AN4 channel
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
; in: Hours, Minutes (BCD)
DisplayHHMMSS:
DisplayTime:
                                SWAPF   Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit5
                                MOVF    Hours,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit4
;
                                SWAPF   Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit3
                                MOVF    Minutes,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
				CALL	ActivateSegmentH
                                MOVWF   LED_Digit2

                                SWAPF   Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit1
                                MOVF    Seconds,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   LED_Digit0

				RETURN

;--------------------------------------------------------------------
TerminalProcessInit:
				CALL	FlushSerial2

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
	                CALL    RX_TX2

                        CALL    RX2_QueueStatusEmpty
                        BZ      TerminalGetCommandState01t       ; empty queue
; we have data received
                        CALL    GetByteFromRX2_Queue
;	CALL	SetScreenToHex
                CALL    CMD_ReaderProc
                BZ      TerminalGetCommandState01n
                        BRA     TerminalGetCommandState_Ret
; <CR> detected, new prompt
TerminalGetCommandState01n:
			CALL	SendTerminalPromptToSerial2
                        BRA     TerminalGetCommandState_Ret
TerminalGetCommandState01t:
                        BRA     TerminalGetCommandState_Ret

TerminalGetCommandState_Ret:
			RETURN

;--------------------------------------------------------------------
SendTerminalPromptToSerial2:
                        MOVLW   HIGH    LocalPromptMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     LocalPromptMessage
                        MOVWF   TBLPTRL
                        GOTO    CMD_DisplayMessage

;--------------------------------------------------------------------
; Update Decimal point according to PCF_INT
UpdateDecimalPoint:
                                BCF     LED_Digit4,7    ; segment H
                                BTFSC   PORTB,_PB_PCF_INT
                                BSF     LED_Digit4,7    ; segment H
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
SetScreenTo_d00:
                                CALL    GetSym_Space
;	SWAPF	VoltageL_A,w
;	ANDLW	0x0F	
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit5
;	MOVF	VoltageL_A,w
;	ANDLW	0x0F	
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit4
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				MOVLW	0x0D
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenTo_d01:
                                CALL    GetSym_Space
;	SWAPF	VoltageL_A,w
;	ANDLW	0x0F	
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit5
;	MOVF	VoltageL_A,w
;	ANDLW	0x0F	
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit4

	
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				MOVLW	0x0D
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVLW	0x01
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN
;--------------------------------------------------------------------
SetScreenTo_d02:
                                CALL    GetSym_Space
;	SWAPF	VoltageL_A,w
;	ANDLW	0x0F	
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit5
;	MOVF	VoltageL_A,w
;	ANDLW	0x0F	
;	CALL	GetLED_Digit
;	MOVWF	LED_Digit4
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				MOVLW	0x0D
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x00
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVLW	0x02
				CALL	GetLED_Digit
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
; Set screen to "    o"
SetScreenWaitStartMode:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				CALL	GetSym_o
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
; Set screen to "    C"
SetScreenWaitStartModeC:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				CALL	GetSym_C
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
SetScreenToPause:
#if 0
; PAUSE
                                CALL    GetSym_P
                                MOVWF   LED_Digit5
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit4
				CALL	GetSym_U
                                MOVWF   LED_Digit3
				MOVLW	0x05
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x0E
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				CALL	GetSym_Space
                                MOVWF   LED_Digit0
#else
                                CALL    GetSym_P_RU
                                MOVWF   LED_Digit5
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit4
				CALL	GetSym_y
                                MOVWF   LED_Digit3
				MOVLW	0x03
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2
				MOVLW	0x0A
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				CALL	GetSym_Space
                                MOVWF   LED_Digit0
#endif
                                RETURN

;--------------------------------------------------------------------
SetScreenToHex:
			MOVWF	HexValue
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				MOVLW	0x0D
				CALL	GetLED_Digit
                                MOVWF   LED_Digit2

			SWAPF	HexValue,w
			ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
			MOVF	HexValue,w
			ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
			MOVF	HexValue,w
                                RETURN

;--------------------------------------------------------------------
ReadREG_DD13:
;				MOVLW	0xFF
;				MOVWF	TRISF

				BCF	PORTG,_PG_DC_A0
				BCF	PORTG,_PG_DC_A1
				NOP

				MOVF	PORTF,w
				RETURN

;--------------------------------------------------------------------
ReadREG_DD14:
;				MOVLW	0xFF
;				MOVWF	TRISF

				BSF	PORTG,_PG_DC_A0
				BCF	PORTG,_PG_DC_A1
				NOP

				MOVF	PORTF,w
				RETURN

;--------------------------------------------------------------------
ReadREG_DD15:
;				MOVLW	0xFF
;				MOVWF	TRISF

				BCF	PORTG,_PG_DC_A0
				BSF	PORTG,_PG_DC_A1
				NOP

				MOVF	PORTF,w
				RETURN

;--------------------------------------------------------------------
ReadREG_DD16:
;				MOVLW	0xFF
;				MOVWF	TRISF

				BSF	PORTG,_PG_DC_A0
				BSF	PORTG,_PG_DC_A1
				NOP

				MOVF	PORTF,w
				RETURN

;--------------------------------------------------------------------
UpdateREG_DD17:
				BCF	PORTD,_PD_LED_SEL_EN

				BCF	PORTD,_PD_MSEL_EN
				MOVF	REG_DD17,W
				MOVWF	PORTE
				BCF	PORTD,_PD_MSEL0
				BCF	PORTD,_PD_MSEL1
				BSF	PORTD,_PD_MSEL_EN
				BCF	PORTD,_PD_MSEL_EN
				RETURN

;--------------------------------------------------------------------
UpdateREG_DD18:
				BCF	PORTD,_PD_LED_SEL_EN

				BCF	PORTD,_PD_MSEL_EN
				MOVF	REG_DD18,W
				MOVWF	PORTE
				BSF	PORTD,_PD_MSEL0
				BCF	PORTD,_PD_MSEL1
				BSF	PORTD,_PD_MSEL_EN
				BCF	PORTD,_PD_MSEL_EN
				RETURN

;--------------------------------------------------------------------
UpdateREG_DD19:
				BCF	PORTD,_PD_LED_SEL_EN

				BCF	PORTD,_PD_MSEL_EN
				MOVF	REG_DD19,W
				MOVWF	PORTE
				BCF	PORTD,_PD_MSEL0
				BSF	PORTD,_PD_MSEL1
				BSF	PORTD,_PD_MSEL_EN
				BCF	PORTD,_PD_MSEL_EN
				RETURN

;--------------------------------------------------------------------
UpdateREG_DD20:
				BCF	PORTD,_PD_LED_SEL_EN

				BCF	PORTD,_PD_MSEL_EN
				MOVF	REG_DD20,W
				MOVWF	PORTE
				BSF	PORTD,_PD_MSEL0
				BSF	PORTD,_PD_MSEL1
				BSF	PORTD,_PD_MSEL_EN
				BCF	PORTD,_PD_MSEL_EN
				RETURN

;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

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
VentilationOn:
				BSF	REG_DD17,_DD17_4_VentilationOn
				CALL	UpdateREG_DD17
				RETURN

;--------------------------------------------------------------------
VentilationOff:
				BCF	REG_DD17,_DD17_4_VentilationOn
				CALL	UpdateREG_DD17
				RETURN

;--------------------------------------------------------------------
EmergencyOff:
				CLRF	REG_DD17
				CLRF	REG_DD18
				CLRF	REG_DD19
				CLRF	REG_DD20
				CALL	UpdateREG_DD17
				CALL	UpdateREG_DD18
				CALL	UpdateREG_DD19
				CALL	UpdateREG_DD20
				RETURN


;--------------------------------------------------------------------
SetDefaultsCommand:

				CALL	SetDefaultsHard
				RETURN

;--------------------------------------------------------------------
;InputsTestCommand:
				RETURN

InputsTest:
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

#if 0
;--------------------------------------------------------------------
StatusLED_Off:
				BCF	LATC,_PC_STATUS_LED
				RETURN
;--------------------------------------------------------------------
StatusLED_On:
				BSF	LATC,_PC_STATUS_LED
				RETURN

#endif

;--------------------------------------------------------------------
ManualModeInit:
				CLRF	ButtonFlag
				RETURN

;--------------------------------------------------------------------
AlarmSoundOn:
; initialize HW PWM
; set duty cycle to 50%
			MOVLW	(1<<T2CKPS1)
			MOVWF	T2CON

; set period
			CLRF	CCP1CON
			MOVLW	(1<<CCP1Y)|(1<<CCP1M3)|(1<<CCP1M2)
			MOVWF	CCP1CON

			MOVLW	0x7F
			MOVWF	PR2

; set period
			MOVLW	0x3F
			MOVWF	CCPR1L

			BSF	T2CON,TMR2ON
			RETURN

;--------------------------------------------------------------------
AlarmSoundOff:
			CLRF	CCP1CON
			BCF	T2CON,TMR2ON
			RETURN

#if 0
;--------------------------------------------------------------------
LED_TEST:
			BSF	LED_EnableFlashFlags,0

			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	LED_Digit0
			MOVLW	0x01
			CALL	GetLED_Digit
			MOVWF	LED_Digit1
			MOVLW	0x02
			CALL	GetLED_Digit
			MOVWF	LED_Digit2
			MOVLW	0x03
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
			MOVLW	0x04
			CALL	GetLED_Digit
			MOVWF	LED_Digit4
			MOVLW	0x05
			CALL	GetLED_Digit
			MOVWF	LED_Digit5
			RETURN
#endif

;--------------------------------------------------------------------
TerminalStartMessage:
                        DB      CR,LF
                        DB      '>',' '
                        DB      'M','D'
                        DB      '2',' '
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
                        DB      'M','a'
                        DB      'i','n'
                        DB      ' ','C'
                        DB      'o','n'
                        DB      't','r'
                        DB      'o','l'
                        DB      ' ','U'
                        DB      'n','i'
                        DB      't',' '
                        DB      '(','M'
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
TerminalErrorMessage:
                        DB      CR,LF
                        DB      'E','r'
                        DB      'r','o'
                        DB      'r',CR
                        DB      LF,0x00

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
                        MOVLW   _ParseParamDecimal8_Overflow
                        GOTO    CriticalErrorReboot
; clear result on error
                        CLRF    Digit8
                        BRA     PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
                        BSF     STATUS,Z
                        RETLW   0x00

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit16H, Digit16L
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
; Param*=D'10'
			MOVF	Digit16L,w
			MOVWF	HexValue

                        MOVF    Digit16L,w
                        ADDWF   Digit16L,f
			MOVLW	0x00
			ADDWFC	Digit16H,f

                        MOVF    Digit16L,w
                        ADDWF   Digit16L,f
			MOVLW	0x00
			ADDWFC	Digit16H,f
;
			MOVF	HexValue,w
                        ADDWF   Digit16L,f
			MOVLW	0x00
			ADDWFC	Digit16H,f

                        MOVF    Digit16L,w
                        ADDWF   Digit16L,f
			MOVLW	0x00
			ADDWFC	Digit16H,f
; + detected digit
                        ADDWF   temp,w
                        ADDWF   Digit16L,f
			MOVLW	0x00
			ADDWFC	Digit16H,f
; overflow check
                        BC      ParseParamDecimal16_Overflow
; OK
                        BCF     STATUS,Z
                        RETLW   0x00
ParseParamDecimal16_Overflow:
                        MOVLW   _ParseParamDecimal16_Overflow
                        GOTO    CriticalErrorReboot
; clear result on error
                        CLRF    Digit16L
                        CLRF    Digit16H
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
CheckVentilationSensor:
			CALL	ReadREG_DD13
			BSF	STATUS,Z
#if 0 ; 1 for DEBUG without sensor
			BTFSS	WREG,_DD13_7_Ventilation
#else
			BTFSC	WREG,_DD13_7_Ventilation
#endif
			BCF	STATUS,Z

			RETURN

;--------------------------------------------------------------------
PoweronInit:
; disable CCP
	                CLRF    CCP1CON
	                CLRF    CCP2CON

; initialize PORTA
	                CLRF    LATA

; configure ADC operations for AN0..AN4 and using external VREF+ and VREF-
			MOVLW	(1<<VCFG1)|(1<<VCFG0)|(1<<PCFG3)|(1<<PCFG1)
			MOVWF	ADCON1

	                MOVLW   _Init_A
	                MOVWF   TRISA

; initialize PORTB
	                CLRF    LATB
	                MOVLW   _Init_B
	                MOVWF   TRISB

; initialize PORTC
	                CLRF    LATC
	                MOVLW   _Init_C
	                MOVWF   TRISC

; initialize PORTD
	                CLRF    LATD
	                MOVLW   _Init_D
	                MOVWF   TRISD

	                CLRF    LATE
	                MOVLW   _Init_E
	                MOVWF   TRISE
; 
	                CLRF    LATF
	                MOVLW   _Init_F
	                MOVWF   TRISF
; 
; initialize PORTG
	                CLRF    LATG
	                MOVLW   _Init_G
	                MOVWF   TRISG
;
	                BCF     TRISG,_PG_TX2

	                RETURN

;--------------------------------------------------------------------
ShowSensors:
			CALL	CMD_DisplayCRLF
			CALL	ReadREG_DD13
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar
			CALL	ReadREG_DD14
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar
			CALL	ReadREG_DD15
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar
			CALL	ReadREG_DD16
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar

			RETURN

;--------------------------------------------------------------------
TerminalDisplayTime:
			CALL	CMD_DisplayCRLF
			CALL	ReadCurrentTime
			MOVF	Hours,w
			CALL	CMD_DisplayHexValue
			MOVLW	':'
			CALL	CMD_ReaderSendChar
			MOVF	Minutes,w
			CALL	CMD_DisplayHexValue
			MOVLW	'.'
			CALL	CMD_ReaderSendChar
			MOVF	Seconds,w
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar

			RETURN

;--------------------------------------------------------------------
TerminalDisplayDate:
			CALL	CMD_DisplayCRLF
			CALL	ReadCurrentDate
			MOVF	Years,w
			CALL	CMD_DisplayHexValue
			MOVLW	'.'
			CALL	CMD_ReaderSendChar
			MOVF	Months,w
			CALL	CMD_DisplayHexValue
			MOVLW	'.'
			CALL	CMD_ReaderSendChar
			MOVF	Days,w
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar
			RETURN

;--------------------------------------------------------------------
TerminalStatusCommand:
			CALL	CMD_DisplayCRLF
			MOVLW	'M'
			CALL	CMD_ReaderSendChar
			MOVLW	'P'
			CALL	CMD_ReaderSendChar
			MOVLW	':'
			CALL	CMD_ReaderSendChar
			MOVF	MainProcessState,w
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar

			MOVLW	'N'
			CALL	CMD_ReaderSendChar
			MOVLW	'V'
			CALL	CMD_ReaderSendChar
			MOVLW	':'
			CALL	CMD_ReaderSendChar
			CALL	ReadMainProcessStateFromNVRAM
			MOVF	PCF_Data,w
			CALL	CMD_DisplayHexValue
			MOVLW	' '
			CALL	CMD_ReaderSendChar
			CALL	CMD_DisplayCRLF
			RETURN

;--------------------------------------------------------------------
TerminalShowPower:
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
SetScreenToVoltageB:
				MOVLW	0x0A
				CALL	GetLED_Digit
				MOVWF	LED_Digit5
				MOVLW	0x0C
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit4
				MOVLW	0x0B
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit3

				MOVF	VoltageH_B,w
				MOVWF	BinH
				MOVF	VoltageL_B,w
				MOVWF	BinL

				GOTO	SetScreenToVoltageNxt

;--------------------------------------------------------------------
SetScreenToVoltageC:
				MOVLW	0x0A
				CALL	GetLED_Digit
				MOVWF	LED_Digit5
				MOVLW	0x0C
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit4
				MOVLW	0x0C
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit3

				MOVF	VoltageH_C,w
				MOVWF	BinH
				MOVF	VoltageL_C,w
				MOVWF	BinL

				GOTO	SetScreenToVoltageNxt

;--------------------------------------------------------------------
SetScreenToVoltageA:
				MOVLW	0x0A
				CALL	GetLED_Digit
				MOVWF	LED_Digit5
				MOVLW	0x0C
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit4
				MOVLW	0x0A
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit3

				MOVF	VoltageH_A,w
				MOVWF	BinH
				MOVF	VoltageL_A,w
				MOVWF	BinL

SetScreenToVoltageNxt:
				CALL	BIN2BCD

                                MOVF    bcd1,f
                                BTFSS   STATUS,Z
                                GOTO    SetScreenToVoltageA_Err
                                SWAPF   bcd2,w
                                ANDLW   0x0F
                                BTFSS   STATUS,Z
                                GOTO    SetScreenToVoltageA_Err


				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; first digit
				MOVWF	LED_Digit2
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; second digit
				MOVWF	LED_Digit1
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit	; third digit
				MOVWF	LED_Digit0
				RETURN
SetScreenToVoltageA_Err:
				CALL	GetSym_Minus
				MOVWF	LED_Digit2
				MOVWF	LED_Digit1
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
TerminalShowEvents:
				RETURN
;--------------------------------------------------------------------
TerminalClearEvents:
				RETURN

;--------------------------------------------------------------------
; in: Years (BCD)
; in: CorrectionFlag,_Direction
ModifyYears:
                                BTFSS   CorrectionFlag,_Direction
                                BRA     ModifyYearsDec
;ModifyYearsInc:
                                MOVF    Years,w
                                CALL    IncBCD
                                MOVWF   Years
;                                MOVLW   0x60    ; D'59'+1
;                                SUBWF   Years,w
;                                MOVLW   0x00
;                                BTFSC   STATUS,Z
;                                MOVWF   Years         ; set Years to "00" on increment from "59"
                                BRA     ModifyYearsRet
ModifyYearsDec:
                                MOVF    Years,w
                                CALL    DecBCD
                                MOVWF   Years
;                                MOVLW   0x99
;                                SUBWF   Years,w
;                                MOVLW   0x59            ; set Years to "59" on decrement from "00"
;                                BTFSC   STATUS,Z
;                                MOVWF   Years
                                BRA     ModifyYearsRet
ModifyYearsRet:
                                RETURN

;--------------------------------------------------------------------
; in: Mix_Time (in EEPROM)
; in: CorrectionFlag,_Direction
ModifyMixTime:
                                BTFSS   CorrectionFlag,_Direction
                                BRA     ModifyMixTimeDec
; inc
	                        MOVLW   HIGH    _EEi_MIX_TIME
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MIX_TIME
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
				ADDLW	0x01
				MOVWF	temp
				MOVLW	D'99'
				SUBWF	temp,w
				BC	ModifyMixTimeIncSkip
				MOVF	temp,w
				CALL	IntEE_Write
ModifyMixTimeIncSkip:
                                BRA     ModifyMixTimeRet
ModifyMixTimeDec:
	                        MOVLW   HIGH    _EEi_MIX_TIME
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MIX_TIME
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
				DECF	WREG,w
				BZ	ModifyMixTimeDecSkip
				CALL	IntEE_Write
ModifyMixTimeDecSkip:
                                BRA     ModifyMixTimeRet
ModifyMixTimeRet:
                                RETURN

;--------------------------------------------------------------------
; in: Months (BCD)
; in: CorrectionFlag,_Direction
ModifyMonths:
                                BTFSS   CorrectionFlag,_Direction
                                BRA     ModifyMonthsDec
;ModifyMonthsInc:
                                MOVF    Months,w
                                CALL    IncBCD
                                MOVWF   Months
                                MOVLW   0x13    ; D'12'+1
                                SUBWF   Months,w
                                MOVLW   0x01
                                BTFSC   STATUS,Z
                                MOVWF   Months         ; set Months to "01" on increment from "12"
                                BRA     ModifyMonthsRet
ModifyMonthsDec:
                                MOVF    Months,w
                                CALL    DecBCD
                                MOVWF   Months
                                MOVLW   0x00
                                SUBWF   Months,w
                                MOVLW   0x12            ; set Months to "12" on decrement from "01"
                                BTFSC   STATUS,Z
                                MOVWF   Months
                                BRA     ModifyMonthsRet
ModifyMonthsRet:
                                RETURN

;--------------------------------------------------------------------
; in: Days (BCD)
; in: CorrectionFlag,_Direction
ModifyDays:
                                BTFSS   CorrectionFlag,_Direction
                                BRA     ModifyDaysDec
;ModifyDaysInc:
                                MOVF    Days,w
                                CALL    IncBCD
                                MOVWF   Days
                                MOVLW   0x32    ; D'31'+1
                                SUBWF   Days,w
                                MOVLW   0x01
                                BTFSC   STATUS,Z
                                MOVWF   Days         ; set Days to "01" on increment from "31"
                                BRA     ModifyDaysRet
ModifyDaysDec:
                                MOVF    Days,w
                                CALL    DecBCD
                                MOVWF   Days
                                MOVLW   0x00
                                SUBWF   Days,w
                                MOVLW   0x31            ; set Days to "31" on decrement from "01"
                                BTFSC   STATUS,Z
                                MOVWF   Days
                                BRA     ModifyDaysRet
ModifyDaysRet:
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
LED_DisplayDate:
				SWAPF	Years,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit5
				MOVF	Years,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit4

				SWAPF	Months,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3
				MOVF	Months,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit2

				SWAPF	Days,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1
				MOVF	Days,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit0

				RETURN
;--------------------------------------------------------------------
LED_DisplayTimeHHMM:
				CALL	GetSym_Space
				MOVWF	LED_Digit5
				MOVWF	LED_Digit4

				SWAPF	Hours,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3
				MOVF	Hours,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit2

				SWAPF	Minutes,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1
				MOVF	Minutes,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0

				RETURN

;--------------------------------------------------------------------
LED_DisplayMixTime:
	                        MOVLW   HIGH    _EEi_MIX_TIME
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MIX_TIME
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read

				MOVWF	BinL
				CLRF	BinH

				CALL	BIN2BCD
				MOVF	bcd1,f		; high
				BNZ	MixTimeRangeError
				MOVF	bcd2,f		; mid
				BNZ	MixTimeRangeError
				MOVF	bcd3,w		; low
				MOVWF	HexValue

				CALL	GetSym_Space
				MOVWF	LED_Digit5
				MOVWF	LED_Digit4
				MOVWF	LED_Digit3
				MOVWF	LED_Digit2

				SWAPF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1

				MOVF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0
				RETURN
MixTimeRangeError:
				CALL	GetSym_Minus
				MOVWF	LED_Digit5
				MOVWF	LED_Digit4
				MOVWF	LED_Digit3
				MOVWF	LED_Digit2
				MOVWF	LED_Digit1
				RETURN
	

;--------------------------------------------------------------------
; in: E_Number, CU_Status
DisplayCU_StatusF:
				MOVLW	(1<<2)|(1<<1)|(1<<0)
				MOVWF	LED_EnableFlashFlags
				BRA	DisplayCU_Status0
;--------------------------------------------------------------------
; in: E_Number, CU_Status
DisplayCU_Status:
				CLRF	LED_EnableFlashFlags
DisplayCU_Status0:
				CALL	GetSym_Space
				MOVWF	LED_Digit5

				CALL	GetSym_n
				MOVWF	LED_Digit4

				MOVF	E_Number,w
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
				MOVWF	LED_Digit3

				CALL	GetSym_Minus
				MOVWF	LED_Digit2

				SWAPF	CU_Status,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1
				MOVF	CU_Status,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
UpdateRTC_Point0:
				MOVF	LED_Digit0,w
				BTFSS	PORTB,_PB_PCF_INT
				CALL	ActivateSegmentH
				BTFSC	PORTB,_PB_PCF_INT
				CALL	DeactivateSegmentH
				MOVWF	LED_Digit0
				RETURN

#if 0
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
                                MOVWF   Digit0
                                SWAPF   bcd3,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit1
                                MOVF    bcd2,w
                                ANDLW   0x0F
                                CALL    GetLED_Digit
                                MOVWF   Digit2
                                RETURN
#endif

;--------------------------------------------------------------------
; out: WREG:
; 0x00 - not sure (not defined)
; 0x01 - Min. level
; D'25'- at least 25%
; D'50'- at least 50%
; D'75'- at least 75%
; D'100'- at least 100%
; 0xFF- overflow

; in/out: NVRAM location _NVRAM_SourceReservoirLevel
GetSourceReservoirLevel:
; read sensors
				CALL	ReadREG_DD14
				MOVWF	temp
;
				BTFSC	temp,_DD14_6_SourceResLevelOverflow
				BRA	GetSourceReservoirLevel01
; overflow sensor (highest priority)
				RETLW	0xFF
GetSourceReservoirLevel01:
				BTFSC	temp,_DD14_1_SourceResLevel100p
				BRA	GetSourceReservoirLevel02

				MOVLW	D'100'
				CALL	WriteSourceResLevelToNVRAM
				RETURN
GetSourceReservoirLevel02:
				BTFSC	temp,_DD14_2_SourceResLevel75p
				BRA	GetSourceReservoirLevel03

				MOVLW	D'75'
				CALL	WriteSourceResLevelToNVRAM
				RETURN
GetSourceReservoirLevel03:
				BTFSC	temp,_DD14_3_SourceResLevel50p
				BRA	GetSourceReservoirLevel04

				MOVLW	D'50'
				CALL	WriteSourceResLevelToNVRAM
				RETURN
GetSourceReservoirLevel04:
				BTFSC	temp,_DD14_4_SourceResLevel25p
				BRA	GetSourceReservoirLevel05

				MOVLW	D'25'
				CALL	WriteSourceResLevelToNVRAM
				RETURN
GetSourceReservoirLevel05:
				BTFSC	temp,_DD14_5_SourceResLevelMin
				BRA	GetSourceReservoirLevel06

				MOVLW	D'1'
				CALL	WriteSourceResLevelToNVRAM
				RETURN
GetSourceReservoirLevel06:
; no sensors activated, read NVRAM value
				CALL	ReadSourceResLevelFromNVRAM
				RETURN


;--------------------------------------------------------------------
ReadSourceResLevelFromNVRAM:
				MOVLW	_NVRAM_SourceReservoirLevel
				MOVWF	PCF_Address
				CALL	ReadByteFromPCF
				MOVF	PCF_Data,w
				RETURN
;--------------------------------------------------------------------
WriteSourceResLevelToNVRAM:
				MOVWF	PCF_Data
				MOVLW	_NVRAM_SourceReservoirLevel
				MOVWF	PCF_Address
				CALL	WriteByteToPCF
				MOVF	PCF_Data,w
				RETURN
#if 0
;--------------------------------------------------------------------
; out: WREG:
; 0x00 - empty
; 0x01 - Min. level
; D'25'- at least 25%
; D'50'- at least 50%
; D'75'- at least 75%
; D'100'- at least 100%
; 0xFF- overflow
GetSourceReservoirLevel:
#if 0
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

				CALL	ReadREG_DD14
				MOVWF	temp
; check signals validity
				BCF	ClockFlag,_Alarm

				BTFSS	temp,_DD14_5_SourceResLevelMin
				BSF	ClockFlag,_Alarm

				BTFSS	temp,_DD14_5_SourceResLevelMin
				BRA	GetSourceReservoirLevel01
				BTFSC	ClockFlag,_Alarm
				BRA	GetSourceReservoirLevelErr
GetSourceReservoirLevel01:
				BTFSS	temp,_DD14_4_SourceResLevel25p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD14_4_SourceResLevel25p
				BRA	GetSourceReservoirLevel02
				BTFSC	ClockFlag,_Alarm
				BRA	GetSourceReservoirLevelErr
GetSourceReservoirLevel02:
				BTFSS	temp,_DD14_3_SourceResLevel50p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD14_3_SourceResLevel50p
				BRA	GetSourceReservoirLevel03
				BTFSC	ClockFlag,_Alarm
				BRA	GetSourceReservoirLevelErr
GetSourceReservoirLevel03:
				BTFSS	temp,_DD14_2_SourceResLevel75p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD14_2_SourceResLevel75p
				BRA	GetSourceReservoirLevel04
				BTFSC	ClockFlag,_Alarm
				BRA	GetSourceReservoirLevelErr
GetSourceReservoirLevel04:
				BTFSS	temp,_DD14_1_SourceResLevel100p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD14_1_SourceResLevel100p
				BRA	GetSourceReservoirLevel05
				BTFSC	ClockFlag,_Alarm
				BRA	GetSourceReservoirLevelErr
GetSourceReservoirLevel05:
				BTFSS	temp,_DD14_6_SourceResLevelOverflow
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD14_6_SourceResLevelOverflow
				BRA	GetSourceReservoirLevel06
				BTFSC	ClockFlag,_Alarm
				BRA	GetSourceReservoirLevelErr
GetSourceReservoirLevel06:



				MOVLW	0x00		; initialize result
; check Minimum level
				BTFSC	temp,_DD14_5_SourceResLevelMin
				MOVLW	0x01
; check 1/4
				BTFSC	temp,_DD14_4_SourceResLevel25p
				MOVLW	D'25'
; check 1/2
				BTFSC	temp,_DD14_3_SourceResLevel50p
				MOVLW	D'50'
; check 3/4
				BTFSC	temp,_DD14_2_SourceResLevel75p
				MOVLW	D'75'
; check Max
				BTFSC	temp,_DD14_1_SourceResLevel100p
				MOVLW	D'100'
; check Overflow
				BTFSC	temp,_DD14_6_SourceResLevelOverflow
				MOVLW	0xFF
				RETURN
GetSourceReservoirLevelErr:
				MOVLW	_SourceReservoirLevelSensorErr
				GOTO	CriticalErrorHalt
#endif


;--------------------------------------------------------------------
; out: WREG:
; 0x00 - empty/not defined
; 0x01 - Min. level
; D'13'- at least 13%
; D'25'- at least 25%
; D'38'- at least 38%
; D'50'- at least 50%
; D'63'- at least 63%
; D'75'- at least 75%
; D'88'- at least 88%
; D'100'- at least 100%
; 0xFF - overflow

; in/out: NVRAM location _NVRAM_DestReservoirLevel
GetDestReservoirLevel:
; read sensors
				CALL	ReadREG_DD13
				MOVWF	temp
;
				BTFSC	temp,_DD13_6_DestResLevelOverflow
				BRA	GetDestReservoirLevel01
; overflow sensor (highest priority)
				RETLW	0xFF
GetDestReservoirLevel01:
				CALL	ReadREG_DD15
				MOVWF	temp

				BTFSC	temp,_DD15_7_DestResLevel100p
				BRA	GetDestReservoirLevel02

				MOVLW	D'100'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel02:
				BTFSC	temp,_DD15_6_DestResLevel88p
				BRA	GetDestReservoirLevel03

				MOVLW	D'88'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel03:
				BTFSC	temp,_DD15_5_DestResLevel75p
				BRA	GetDestReservoirLevel04

				MOVLW	D'75'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel04:
				BTFSC	temp,_DD15_4_DestResLevel63p
				BRA	GetDestReservoirLevel05

				MOVLW	D'63'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel05:
				BTFSC	temp,_DD15_3_DestResLevel50p
				BRA	GetDestReservoirLevel06

				MOVLW	D'50'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel06:
				BTFSC	temp,_DD15_2_DestResLevel38p
				BRA	GetDestReservoirLevel07

				MOVLW	D'38'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel07:
				BTFSC	temp,_DD15_1_DestResLevel25p
				BRA	GetDestReservoirLevel08

				MOVLW	D'25'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel08:
				BTFSC	temp,_DD15_0_DestResLevel13p
				BRA	GetDestReservoirLevel09

				MOVLW	D'13'
				CALL	WriteDestResLevelToNVRAM
				RETURN
GetDestReservoirLevel09:
; no sensors activated, read NVRAM value
				CALL	ReadDestResLevelFromNVRAM
				RETURN

;--------------------------------------------------------------------
ReadDestResLevelFromNVRAM:
				MOVLW	_NVRAM_DestReservoirLevel
				MOVWF	PCF_Address
				CALL	ReadByteFromPCF
				MOVF	PCF_Data,w
				RETURN
;--------------------------------------------------------------------
WriteDestResLevelToNVRAM:
				MOVWF	PCF_Data
				MOVLW	_NVRAM_DestReservoirLevel
				MOVWF	PCF_Address
				CALL	WriteByteToPCF
				MOVF	PCF_Data,w
				RETURN

#if 0
;--------------------------------------------------------------------
; out: WREG:
; 0x00 - empty
; 0x01 - Min. level
; D'13'- at least 13%
; D'25'- at least 25%
; D'38'- at least 38%
; D'50'- at least 50%
; D'63'- at least 63%
; D'75'- at least 75%
; D'88'- at least 88%
; D'100'- at least 100%
; 0xFF - overflow
GetDestReservoirLevel:
				CALL	ReadREG_DD15
				MOVWF	temp
; check signals validity
				BCF	ClockFlag,_Alarm

				BTFSS	temp,_DD15_0_DestResLevel13p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_0_DestResLevel13p
				BRA	GetDestReservoirLevel01
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel01:
				BTFSS	temp,_DD15_1_DestResLevel25p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_1_DestResLevel25p
				BRA	GetDestReservoirLevel02
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel02:
				BTFSS	temp,_DD15_2_DestResLevel38p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_2_DestResLevel38p
				BRA	GetDestReservoirLevel03
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel03:
				BTFSS	temp,_DD15_3_DestResLevel50p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_3_DestResLevel50p
				BRA	GetDestReservoirLevel04
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel04:
				BTFSS	temp,_DD15_4_DestResLevel63p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_4_DestResLevel63p
				BRA	GetDestReservoirLevel05
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel05:
				BTFSS	temp,_DD15_5_DestResLevel75p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_5_DestResLevel75p
				BRA	GetDestReservoirLevel06
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel06:
				BTFSS	temp,_DD15_6_DestResLevel88p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_6_DestResLevel88p
				BRA	GetDestReservoirLevel07
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel07:
				BTFSS	temp,_DD15_7_DestResLevel100p
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD15_7_DestResLevel100p
				BRA	GetDestReservoirLevel08
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel08:
				CALL	ReadREG_DD13
				MOVWF	temp
				BTFSS	temp,_DD13_6_DestResLevelOverflow
				BSF	ClockFlag,_Alarm
				BTFSS	temp,_DD13_6_DestResLevelOverflow
				BRA	GetDestReservoirLevel09
				BTFSC	ClockFlag,_Alarm
				BRA	GetDestReservoirLevelErr
GetDestReservoirLevel09:

				CALL	ReadREG_DD15
				MOVWF	temp
				CALL	ReadREG_DD13
				MOVWF	temp1



				MOVLW	0x00		; initialize result
; check
				BTFSC	temp,_DD15_0_DestResLevel13p
				MOVLW	D'13'
; check
				BTFSC	temp,_DD15_1_DestResLevel25p
				MOVLW	D'25'
; check
				BTFSC	temp,_DD15_2_DestResLevel38p
				MOVLW	D'38'
; check
				BTFSC	temp,_DD15_3_DestResLevel50p
				MOVLW	D'50'
; check
				BTFSC	temp,_DD15_4_DestResLevel63p
				MOVLW	D'63'
;
				BTFSC	temp,_DD15_5_DestResLevel75p
				MOVLW	D'75'
;
				BTFSC	temp,_DD15_6_DestResLevel88p
				MOVLW	D'88'
;
				BTFSC	temp,_DD15_7_DestResLevel100p
				MOVLW	D'100'
; check Overflow
				BTFSC	temp1,_DD13_6_DestResLevelOverflow
				MOVLW	0xFF
				RETURN
GetDestReservoirLevelErr:
				MOVLW	_DestReservoirLevelSensorErr
				GOTO	CriticalErrorHalt
#endif

;--------------------------------------------------------------------
ToggleN1:
				BTG	REG_DD18,_DD18_N1_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
N1_On:
				BSF	REG_DD18,_DD18_N1_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
N1_Off:
				BCF	REG_DD18,_DD18_N1_Green
				GOTO	UpdateREG_DD18

;--------------------------------------------------------------------
N2_On:
				BSF	REG_DD17,_DD17_3_N2_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
N2_Off:
				BCF	REG_DD17,_DD17_3_N2_Green
				GOTO	UpdateREG_DD17

;--------------------------------------------------------------------
ToggleK3:
				BTG	REG_DD18,_DD18_K3_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
K3_On:
				BSF	REG_DD18,_DD18_K3_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
K3_Off:
				BCF	REG_DD18,_DD18_K3_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
ToggleK2:
				BTG	REG_DD18,_DD18_K2_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
K2_On:
				BSF	REG_DD18,_DD18_K2_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
K2_Off:
				BCF	REG_DD18,_DD18_K2_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
ToggleK1:
				BTG	REG_DD18,_DD18_K1_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
K1_On:
				BSF	REG_DD18,_DD18_K1_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
K1_Off:
				BCF	REG_DD18,_DD18_K1_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
ToggleK7:
				BTG	REG_DD17,_DD17_5_K7_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
K7_On:
				BSF	REG_DD17,_DD17_5_K7_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
K7_Off:
				BCF	REG_DD17,_DD17_5_K7_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
ToggleK8:
				BTG	REG_DD17,_DD17_6_K8_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
K8_On:
				BSF	REG_DD17,_DD17_6_K8_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
K8_Off:
				BCF	REG_DD17,_DD17_6_K8_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
ToggleK9:
				BTG	REG_DD17,_DD17_1_K9_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
K9_On:
				BSF	REG_DD17,_DD17_1_K9_Green
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
K9_Off:
				BCF	REG_DD17,_DD17_1_K9_Green
				GOTO	UpdateREG_DD17

;--------------------------------------------------------------------
ManualModeLED_Off:
				BCF	REG_DD17,_DD17_7_LED_ManualMode
				GOTO	UpdateREG_DD17
;--------------------------------------------------------------------
ManualModeLED_On:
				BSF	REG_DD17,_DD17_7_LED_ManualMode
				GOTO	UpdateREG_DD17

;--------------------------------------------------------------------
ActivateSegmentH_at0:
				MOVF	LED_Digit0,w
				CALL	ActivateSegmentH
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
ReadMainProcessStateFromNVRAM:
				MOVLW	_NVRAM_MainProcessState
				MOVWF	PCF_Address
				CALL	ReadByteFromPCF
				MOVF	PCF_Data,w
				RETURN
;--------------------------------------------------------------------
WriteMainProcessStateToNVRAM:
				MOVWF	PCF_Data
				MOVLW	_NVRAM_MainProcessState
				MOVWF	PCF_Address
				CALL	WriteByteToPCF
				MOVF	PCF_Data,w
				RETURN


;--------------------------------------------------------------------
; out: zero flag is set if overflow condition (Sensor shorted)
CheckDstReservoirOverflow:
				CALL	ReadREG_DD13
				MOVWF	temp
				BSF	STATUS,Z
				BTFSC	temp,_DD13_6_DestResLevelOverflow
				BCF	STATUS,Z
				RETURN

#if 0
;--------------------------------------------------------------------
; out: zero flag
ReadPumpSelectionFromNVRAM:
				MOVLW	_NVRAM_PumpSelection
				MOVWF	PCF_Address
				CALL	ReadByteFromPCF
				INCF	PCF_Data,f
				MOVF	PCF_Data,w
				CALL	WriteByteToPCF
				BCF	STATUS,Z
				BTFSS	PCF_Data,0
				BSF	STATUS,Z
				RETURN
;--------------------------------------------------------------------
; turn on N1 or N2 according to NVRAM state
PumpOn:
				CALL	ReadPumpSelectionFromNVRAM
				BZ	PumpOnN1
				CALL	N2_On
				CALL	N1_Off
				BRA	PumpOnRet
PumpOnN1:
				CALL	N1_On
				CALL	N2_Off
;				BRA	PumpOnRet
PumpOnRet:
				RETURN
;--------------------------------------------------------------------
PumpOff:
				CALL	N1_Off
				CALL	N2_Off
				RETURN
#endif

;--------------------------------------------------------------------
TerminalTransparentCmd:
	                        CALL    IntEE_Init
	                        MOVLW   HIGH   _EEi_Destination_Number
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_Destination_Number
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read
	                        MOVWF	DestinationNumber

				MOVF	DestinationNumber,w
				CALL	SelectChannel

				CALL	ClearScreen

; COM2 Transparent mode
TransparentCOM2_01:
                        	CALL    SetTransparentModeTimeout
	                       	CALL    ClearElapsedTime   ; used modem routines

	                        CALL    ExpectET_Init

;--------------------------------------------------------------------
TransparentCOM2_02:
	               	 	CALL    RX_TX2

; check data from SERIAL2
                        	CALL    RX2_QueueStatusEmpty
                        	BZ      TransparentCOM2_02b           	; empty queue
; we have data received
                        	CALL    GetByteFromRX2_Queue
                        	CALL    ExpectET
                        	BZ      TransparentCOM2_02_Ret      	; exit
                        	CALL    PutByteToTX1_Queue
                        	CALL    ClearElapsedTime
TransparentCOM2_02b:

; Wait for the command to complete
; send/receive
                        	CALL    RX_TX1
                        	CALL    RX1_QueueStatusEmpty
                        	BZ      TransparentCOM2_02t           	; empty queue
; we have data from SERIAL1 - reset time
; send char from the SERIAL1 to SERIAL2
                        	CALL    GetByteFromRX1_Queue
                        	CALL    PutByteToTX2_Queue
                        	BRA     TransparentCOM2_02t
; exit from transparent mode
TransparentCOM2_02t:
                        	CALL    IncElapsedTime
				CALL	TimeoutCheck
                        	BNZ     TransparentCOM2_02  		; continue to loop
; timeout
TransparentCOM2_02_Ret:
                        	RETURN

;--------------------------------------------------------------------
ExpectET_Init:
                        	CLRF    ExpectET_Status
                        	RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: zero flag is set if string detected
ExpectET:
                        MOVWF   ExpectET_Temp
; verify Status
                        MOVLW   _ET_DataLength
                        SUBWF   ExpectET_Status,w
                        BC      ExpectET_Ok    ; ExpectET_Status>=_ET_DataLength

                        RCALL   GetET_Char
                        SUBWF   ExpectET_Temp,w
                        BNZ     ExpectET_NoneC
; 
ExpectET_01:
                        INCF    ExpectET_Status,f
; check if we have verified all buffer
                        MOVLW   _ET_DataLength
                        SUBWF   ExpectET_Status,w
                        BC      ExpectET_Ok

                        BRA     ExpectET_None
ExpectET_Ok:
; ring detected
                        MOVF    ExpectET_Temp,w
                        BSF     STATUS,Z
                        RETURN
ExpectET_NoneC:
                        CLRF    ExpectET_Status
; try to verify as the first char
                        RCALL   GetET_Char
                        SUBWF   ExpectET_Temp,w
                        BC      ExpectET_01
                        CLRF    ExpectET_Status
ExpectET_None:
                        MOVF    ExpectET_Temp,w
                        BCF     STATUS,Z
                        RETURN

;--------------------------------------------------------------------
; in: ExpectET_Status - current offset
; out: W: expected char
GetET_Char:
                        MOVF    ExpectET_Status,w
                        SUBLW   _ET_DataLength-1
                        BNC     GetET_CharError
                        MOVLW   HIGH    GetET_CharTable
                        MOVWF   TBLPTRH
                        MOVLW   LOW     GetET_CharTable
                        ADDWF   ExpectET_Status,w
                        MOVWF   TBLPTRL
                        BTFSC   STATUS,C
                        INCF    TBLPTRH
                        TBLRD   *
                        MOVF    TABLAT,w
                        RETURN
GetET_CharError:
                        RETLW   0xFF
GetET_CharTable:
                        DB      '+','+'
                        DB      '+',0x00
;--------------------------------------------------------------------
_ET_DataLength          EQU     D'3'

#if 0
;--------------------------------------------------------------------
LocalTransparentModeTimeout:
_LocalTransparentModeTimeout    EQU     D'16400'                ; about 30 seconds
_LocalTransparentModeTimeoutG   EQU     D'200'    ; 
                        MOVLW   _LocalTransparentModeTimeoutG
                        MOVWF   ModemTimeoutG
                        MOVLW   HIGH    _LocalTransparentModeTimeout
                        MOVWF   ModemTimeoutH
                        MOVLW   LOW     _LocalTransparentModeTimeout
                        MOVWF   ModemTimeoutL
                        RETURN
#endif

;--------------------------------------------------------------------
; Flush SERIAL1 buffers
FlushSerial1:
	                CALL    RX_TX1
	                CALL    RX1_QueueStatusEmpty
	                BZ      FlushSerial1f ; still no data from SERIAL1
	                CALL    GetByteFromRX1_Queue
			BRA	FlushSerial1
FlushSerial1f:
	                RETURN

;--------------------------------------------------------------------
; Flush SERIAL2 buffers
FlushSerial2:
	                CALL    RX_TX2
	                CALL    RX2_QueueStatusEmpty
	                BZ      FlushSerial2f ; still no data from SERIAL1
	                CALL    GetByteFromRX2_Queue
			BRA	FlushSerial2
FlushSerial2f:
	                RETURN

;--------------------------------------------------------------------
; in: W=channelNumber [1..5], otherwise error
SelectChannel:
			MOVWF	temp
			SUBLW	D'5'
			BNC	SelectChannelErr
			MOVLW	D'1'
			SUBWF	temp,w
			BNC	SelectChannelErr
; valid range
			DECF	temp,f

			BTFSS	temp,0
			BCF	LATC,_PC_CSEL0
			BTFSC	temp,0
			BSF	LATC,_PC_CSEL0

			BTFSS	temp,1
			BCF	LATB,_PB_CSEL1
			BTFSC	temp,1
			BSF	LATB,_PB_CSEL1

			BTFSS	temp,2
			BCF	LATB,_PB_CSEL2
			BTFSC	temp,2
			BSF	LATB,_PB_CSEL2
			RETURN
SelectChannelErr:
			MOVLW	_ChannelOutOfRangeError
			GOTO	CriticalErrorHalt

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
ParseCU_StatusInit:
                        MOVLW   0x00
                        MOVWF   CU_Status

                        MOVLW   _ParseCU_Prefix
                        MOVWF   ParseCU_State
                        CLRF    ParseCU_CharOffset
                        CLRF    FirstParam
                        RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: CU_Status
; out: zero flag is set if a correct answer from CU received
ParseCU_Status:
; keep char
                        MOVWF   ParseCU_TempChar
                        RCALL   ParseCU_StatusBr
; verify result
                        MOVLW   _ParseCU_Finished
                        SUBWF   ParseCU_State,w
                        BZ      ParseCU_Status01
ParseCU_StatusNA:
; restore char
                        MOVF    ParseCU_TempChar,w
                        BCF     STATUS,Z
                        RETURN
ParseCU_Status01:
                        MOVF    ParseCU_TempChar,w
                        BSF     STATUS,Z
                        RETURN
;--------------------------------------------------------------------
ParseCU_StatusBr:
                        	MOVLW   _NumberOfParseCU_ProcessStates
                        	SUBWF   ParseCU_State,w                     ; W:=State-nn
                        	BC      ParseCU_BranchError         ; C=0 if (-)
                        	MOVF    ParseCU_State,w
#if _NEXT_CMD_REL==2
                        	ADDWF   ParseCU_State,w
#else
        ERROR
#endif
                        	MOVWF   Offset

                        	MOVLW   LOW ParseCU_Branch_Table    ;
                        	ADDWF   Offset,f            ;
                        	MOVLW   HIGH ParseCU_Branch_Table
                        	BTFSC   STATUS,C
                        	ADDLW   1
                        	MOVWF   PCLATH
                        	MOVF    Offset,w            
                        	MOVWF   PCL                     ; load computed offset in PCL
ParseCU_Branch_Table:
_ParseCU_Prefix       		EQU     ($-ParseCU_Branch_Table)/_NEXT_CMD_REL
                        	BRA     ParseCU_Prefix
_ParseCU_FirstParam    		EQU     ($-ParseCU_Branch_Table)/_NEXT_CMD_REL
                        	BRA     ParseCU_FirstParam
_ParseCU_FinishedErr   		EQU     ($-ParseCU_Branch_Table)/_NEXT_CMD_REL
                        	BRA     ParseCU_FinishedErr
_ParseCU_Finished      		EQU     ($-ParseCU_Branch_Table)/_NEXT_CMD_REL
                        	BRA     ParseCU_Finished
_ParseCU_FinishedAll   		EQU     ($-ParseCU_Branch_Table)/_NEXT_CMD_REL
                        	BRA     ParseCU_FinishedAll
ParseCU_BranchTableEnd      	EQU     $
_NumberOfParseCU_ProcessStates  EQU     (ParseCU_BranchTableEnd-ParseCU_Branch_Table)/_NEXT_CMD_REL
ParseCU_BranchError:                
; System error
                        	MOVLW   _ParseCU_BranchError        ; error code
                        	GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
ParseCU_Prefix:
; verify current char
                        RCALL   GetParseCU_Char
                        IORLW   0x00
                        BZ      ParseCU_PrefixFinOk    ; finished OK
; compare current
                        SUBWF   ParseCU_TempChar,w
                        BNZ     ParseCU_PrefixFinErr
; current char verified OK, prepare to verify next one
ParseCU_PrefixFinOk_0:
                        INCF    ParseCU_CharOffset,f
                        BRA     ParseCU_PrefixRet
ParseCU_PrefixFinErr:
; try to verify as the first
                        CLRF    ParseCU_CharOffset
                        CALL    GetParseCU_Char
                        SUBWF   ParseCU_TempChar,w
                        BZ      ParseCU_PrefixFinOk_0
                        BRA     ParseCU_PrefixRet
ParseCU_PrefixFinOk:
                        MOVLW   _ParseCU_FirstParam
                        MOVWF   ParseCU_State
                        BRA     ParseCU_FirstParam
ParseCU_PrefixRet:
                        RETURN

;--------------------------------------------------------------------
; in: ParseCU_CharOffset
; out: W: expected char (depending on ParseCU_CharOffset)
; "<CR><LF>0x"
GetParseCU_Char:
	                        MOVF    ParseCU_CharOffset,w
	                        SUBLW   _GetParseCU_DataLength      ; 
	                        BNC     GetParseCU_CharError
	                        MOVLW   HIGH    GetParseCU_CharTable
	                        MOVWF   TBLPTRH
	                        MOVLW   LOW     GetParseCU_CharTable
	                        ADDWF   ParseCU_CharOffset,w
	                        MOVWF   TBLPTRL
	                        BTFSC   STATUS,C
	                        INCF    TBLPTRH
	                        TBLRD   *
	                        MOVF    TABLAT,w
	                        RETURN
GetParseCU_CharError:
	                        RETLW   0xFF
;--------------------------------------------------------------------
GetParseCU_CharTable:
                        	DB      CR,LF
                        	DB      '0','x'
                        	DB      0x00,0x00
_GetParseCU_DataLength		EQU     0x04

;--------------------------------------------------------------------
ParseCU_FirstParam:
	                        MOVF    ParseCU_TempChar,w
	                        SUBLW   CR
	                        BZ      ParseCU_FirstParamFinAll
;	                        MOVF    ParseCU_TempChar,w
;	                        SUBLW   ','
;	                        BZ      ParseCU_FirstParamFin

	                        MOVFF   CU_Status,Hex8
	                        MOVF    ParseCU_TempChar,w
	                        CALL    ParseParamHex8
	                        BZ      ParseCU_FirstParamErr
	                        MOVFF   Hex8,CU_Status
; continue to parse next char
	                        BRA     ParseCU_FirstParamRet
; all parsing finished
ParseCU_FirstParamFinAll:
	                        MOVLW   _ParseCU_FinishedAll
	                        MOVWF   ParseCU_State
	                        BRA     ParseCU_FirstParamRet
; parsing of current parameter finished
ParseCU_FirstParamFin:
	                        MOVLW   _ParseCU_Finished
	                        MOVWF   ParseCU_State
	                        BRA     ParseCU_FirstParamRet
; incorrect parameter value (not decimal digit)
ParseCU_FirstParamErr:
	                        MOVLW   _ParseCU_FinishedErr
	                        MOVWF   ParseCU_State
	                        BRA     ParseCU_FirstParamRet
ParseCU_FirstParamRet:
	                        RETURN

;--------------------------------------------------------------------
; in: current char ('0'..'9', 'A','F' expected)
; out: zero flag is set if error
; in/out: Hex8
ParseParamHex8:
	                        CALL    ConvertCharToHex
	                        BZ      ParseParamHex8_Err
	                        MOVWF   temp
; check range
ParseParamHex8_Nxt:
; overflow check
	                        MOVLW   0xF0
	                        ANDWF   Hex8,w
	                        BNZ     ParseParamHex8_Overflow
; Param*=D'16'
				BCF	STATUS,C
				RLCF	Hex8,f
				RLCF	Hex8,f
				RLCF	Hex8,f
				RLCF	Hex8,f
; + detected digit
				BCF	STATUS,C
	                        MOVF    temp,w
	                        ADDWF   Hex8,f
; OK
	                        BCF     STATUS,Z
	                        RETLW   0xFF
ParseParamHex8_Overflow:
	                        MOVLW   _ParseParamHex8_Overflow
	                        CALL    CriticalErrorReboot
	                        BRA     ParseParamHex8_Err
; incorrect parameter value (not hex digit)
ParseParamHex8_Err:
	                        BSF     STATUS,Z
	                        RETLW   0x00

;--------------------------------------------------------------------
ParseCU_Finished:
				RETURN

;--------------------------------------------------------------------
ParseCU_FinishedAll:
				RETURN

;--------------------------------------------------------------------
ParseCU_FinishedErr:
				RETURN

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
SendStatusCommandToCU:
				MOVLW	D'14'
				CALL	SendCommandToCU
				RETURN
;--------------------------------------------------------------------
SendErrCommandToCU:
				MOVLW	D'15'
				CALL	SendCommandToCU
				RETURN
;--------------------------------------------------------------------
SendOffCommandToCU:
				MOVLW	D'16'
				CALL	SendCommandToCU
				RETURN

;--------------------------------------------------------------------
; puts (adds) command to TX1 queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
SendCommandToCU:
                        MOVWF   CommandNumber
; check command number range
                        MOVLW   _MaxCommandNumber
                        SUBWF   CommandNumber,w
                        BC      SendCommandToCU_Err     ; CommandNumber>=

                        MOVLW   HIGH    CU_CMD_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     CU_CMD_Table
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
SendCommandToCU_Nxt:
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        BZ      SendCommandToCU_End
; process current char
                        CALL    PutByteToTX1_Queue
                        BZ      SendCommandToCU_Err

                        BRA     SendCommandToCU_Nxt
SendCommandToCU_End:
; Result is OK
                        BCF     STATUS,Z
                        RETLW   0x01
SendCommandToCU_RetErr:
                        BSF     STATUS,Z
                        RETLW   0x00
SendCommandToCU_Err:
                        MOVLW   _SendError01
                        GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
; out: zero flag is set if checksum is OK
VerifyIntEE_Checksum:
                        CALL    IntEE_Init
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
	                        CALL    IntEE_Init

	                        MOVLW   HIGH    _EEi_MIX_TIME
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MIX_TIME
	                        MOVWF   iEE_AddressL
				MOVLW	D'20'			; default
	                        CALL    IntEE_Write

	                        MOVLW   HIGH    _EEi_UseDensitySensor
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_UseDensitySensor
	                        MOVWF   iEE_AddressL
				MOVLW	D'0'			; default
	                        CALL    IntEE_Write

	                        MOVLW   HIGH   _EEi_Destination_Number
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_Destination_Number
	                        MOVWF   iEE_AddressL
				MOVLW	D'1'
	                        CALL    IntEE_Write

	                        MOVLW   HIGH   _EEi_Power_Monitoring
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_Power_Monitoring
	                        MOVWF   iEE_AddressL
				MOVLW	0x00				; OFF
	                        CALL    IntEE_Write

	                        MOVLW   HIGH   _EEi_Min_Voltage
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_Min_Voltage
	                        MOVWF   iEE_AddressL
				MOVLW	HIGH	D'170'
	                        CALL    IntEE_Write
	                        CALL    IncIntEE_Address
				MOVLW	LOW	D'170'
	                        CALL    IntEE_Write

	                        MOVLW   HIGH   _EEi_Max_Voltage
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_Max_Voltage
	                        MOVWF   iEE_AddressL
				MOVLW	HIGH	D'250'
	                        CALL    IntEE_Write
	                        CALL    IncIntEE_Address
				MOVLW	LOW	D'250'
	                        CALL    IntEE_Write

	                        MOVLW   HIGH   _EEi_E_Number
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW    _EEi_E_Number
	                        MOVWF   iEE_AddressL
				MOVLW	D'5'
	                        CALL    IntEE_Write
; write valid EEPROM signature

	                        CALL    IntEE_Init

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
ReadSensorsUpdateLEDs:
				DECFSZ	MP_SkipCounter,f
				RETURN

; K7
				BCF	REG_DD19,_DD19_0_LED_K7_Red
				BTFSS	REG_DD17,_DD17_5_K7_Green
				BSF	REG_DD19,_DD19_0_LED_K7_Red
; K8
				BCF	REG_DD19,_DD19_1_LED_K8_Red
				BTFSS	REG_DD17,_DD17_6_K8_Green
				BSF	REG_DD19,_DD19_1_LED_K8_Red
;
				CALL	ReadREG_DD14
				MOVWF	temp
				BCF	REG_DD17,_DD17_0_LED_SourceResOverflow
				BTFSS	temp,_DD14_6_SourceResLevelOverflow
				BSF	REG_DD17,_DD17_0_LED_SourceResOverflow
				CALL	UpdateREG_DD17
;
				CALL	ReadREG_DD13
				MOVWF	temp
				BSF	REG_DD18,_DD18_6_DestResLevelOverflow
				BTFSC	temp,_DD13_6_DestResLevelOverflow
				BCF	REG_DD18,_DD18_6_DestResLevelOverflow

;				CALL	UpdateRegDD18
#if 1
; update sensors according to memory
				CALL	GetSourceReservoirLevel
				MOVWF	temp

				MOVLW	D'1'
				SUBWF	temp,w
				BCF	REG_DD19,_DD19_2_LED_SourceResLevelMin
				BTFSC	STATUS,C
				BSF	REG_DD19,_DD19_2_LED_SourceResLevelMin


				MOVLW	D'25'
				SUBWF	temp,w
				BCF	REG_DD19,_DD19_3_LED_SourceResLevel25p
				BTFSC	STATUS,C
				BSF	REG_DD19,_DD19_3_LED_SourceResLevel25p

				MOVLW	D'50'
				SUBWF	temp,w
				BCF	REG_DD19,_DD19_4_LED_SourceResLevel50p
				BTFSC	STATUS,C
				BSF	REG_DD19,_DD19_4_LED_SourceResLevel50p

				MOVLW	D'75'
				SUBWF	temp,w
				BCF	REG_DD19,_DD19_5_LED_SourceResLevel75p
				BTFSC	STATUS,C
				BSF	REG_DD19,_DD19_5_LED_SourceResLevel75p

				MOVLW	D'100'
				SUBWF	temp,w
				BCF	REG_DD19,_DD19_6_LED_SourceResLevel100p
				BTFSC	STATUS,C
				BSF	REG_DD19,_DD19_6_LED_SourceResLevel100p

				CALL	UpdateREG_DD19
#else
; update LEDs according to real sensor states
; read source reservoir levels
				CALL	ReadREG_DD14
				MOVWF	temp
				

				BSF	REG_DD19,_DD19_2_LED_SourceResLevelMin
				BTFSC	temp,_DD14_5_SourceResLevelMin
				BCF	REG_DD19,_DD19_2_LED_SourceResLevelMin

				BSF	REG_DD19,_DD19_3_LED_SourceResLevel25p
				BTFSC	temp,_DD14_4_SourceResLevel25p
				BCF	REG_DD19,_DD19_3_LED_SourceResLevel25p

				BSF	REG_DD19,_DD19_4_LED_SourceResLevel50p
				BTFSC	temp,_DD14_3_SourceResLevel50p
				BCF	REG_DD19,_DD19_4_LED_SourceResLevel50p

				BSF	REG_DD19,_DD19_5_LED_SourceResLevel75p
				BTFSC	temp,_DD14_2_SourceResLevel75p
				BCF	REG_DD19,_DD19_5_LED_SourceResLevel75p

				BSF	REG_DD19,_DD19_6_LED_SourceResLevel100p
				BTFSC	temp,_DD14_1_SourceResLevel100p
				BCF	REG_DD19,_DD19_6_LED_SourceResLevel100p
; update LEDs
				CALL	UpdateREG_DD19
#endif

#if 1
				CALL	GetDestReservoirLevel
				MOVWF	temp

				MOVLW	D'13'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_0_DestResLevel13p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_0_DestResLevel13p

				MOVLW	D'25'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_1_DestResLevel25p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_1_DestResLevel25p

				MOVLW	D'38'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_2_DestResLevel38p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_2_DestResLevel38p


				MOVLW	D'50'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_3_DestResLevel50p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_3_DestResLevel50p

				MOVLW	D'63'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_4_DestResLevel63p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_4_DestResLevel63p

				MOVLW	D'75'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_5_DestResLevel75p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_5_DestResLevel75p

				MOVLW	D'88'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_6_DestResLevel88p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_6_DestResLevel88p

				MOVLW	D'100'
				SUBWF	temp,w
				BCF	REG_DD20,_DD20_7_DestResLevel100p
				BTFSC	STATUS,C
				BSF	REG_DD20,_DD20_7_DestResLevel100p

				MOVLW	0xFF
				SUBWF	temp,w
				BCF	REG_DD18,_DD18_6_DestResLevelOverflow
				BTFSC	STATUS,Z
				BSF	REG_DD18,_DD18_6_DestResLevelOverflow

				CALL	UpdateREG_DD20
				CALL	UpdateREG_DD18
#else
; read output reservoir levels
				CALL	ReadREG_DD15
; update output reservoir LEDs
				XORLW	0xFF
				MOVWF	REG_DD20
				CALL	UpdateREG_DD20
#endif				CALL	UpdateREG_DD18
; N1
				BCF	REG_DD18,_DD18_N1_LED_Red
				BTFSS	REG_DD18,_DD18_N1_Green
				BSF	REG_DD18,_DD18_N1_LED_Red
; K2
				BCF	REG_DD18,_DD18_K2_LED_Red
				BTFSS	REG_DD18,_DD18_K2_Green
				BSF	REG_DD18,_DD18_K2_LED_Red
; K3
				BCF	REG_DD18,_DD18_K3_LED_Red
				BTFSS	REG_DD18,_DD18_K3_Green
				BSF	REG_DD18,_DD18_K3_LED_Red


				RETURN
;--------------------------------------------------------------------
CU_CMD_Table:
                        DW      CU_Cmd000
                        DW      CU_Cmd001
                        DW      CU_Cmd002
                        DW      CU_Cmd003
                        DW      CU_Cmd004
                        DW      CU_Cmd005
                        DW      CU_Cmd006
                        DW      CU_Cmd007
                        DW      CU_Cmd008
                        DW      CU_Cmd009
                        DW      CU_Cmd010
                        DW      CU_Cmd011
                        DW      CU_Cmd012
                        DW      CU_Cmd013
                        DW      CU_Cmd014
                        DW      CU_Cmd015
_MaxCommandNumber       EQU     ($-CU_CMD_Table)/2      ; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
CU_Cmd000:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','0'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd001:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','1'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd002:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','2'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd003:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','3'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd004:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','4'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd005:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','5'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd006:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','6'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd007:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','7'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd008:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','8'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd009:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','9'
                        DB      CR,0x00
;--------------------------------------------------------------------
CU_Cmd010:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','1'
                        DB      '0',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
CU_Cmd011:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','1'
                        DB      '1',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
CU_Cmd012:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','1'
                        DB      '2',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
CU_Cmd013:
                        DB      'S','E'
                        DB      'T',' '
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      '=','1'
                        DB      '3',CR
                        DB      0x00,0x00
;--------------------------------------------------------------------
; simple STATUS command
CU_Cmd014:
                        DB      'S','T'
                        DB      'A','T'
                        DB      'U','S'
                        DB      0x0D,0x00
;--------------------------------------------------------------------
; Err command
CU_Cmd015:
                        DB      'E','R'
                        DB      'R',0x0D
                        DB      0x00,0x00
;--------------------------------------------------------------------
; Off command
CU_Cmd016:
                        DB      'O','F'
                        DB      'F',0x0D
                        DB      0x00,0x00


;--------------------------------------------------------------------
; "<CR><LF>MCU> "
LocalPromptMessage:
                        DB      CR,LF
                        DB      'M','C'
                        DB      'U','>'
                        DB      ' ',0x00

;--------------------------------------------------------------------
HelpCommandMessage:
                        DB      CR,LF
                        DATA    "MCU Device command list:  "
                        DB      CR,LF
                        DATA    "VER              - version information  "
                        DB      CR,LF
                        DATA    "SET {parameter}={value} - assign the value to the specified parameter "
                        DB      CR,LF
                        DATA    "SHOW {parameter} - shows value of the specified parameter "
                        DB      CR,LF
                        DATA    "DATE             - reads current date "
                        DB      CR,LF
                        DATA    "TIME             - shows current time "
                        DB      CR,LF
                        DATA    "SHOW_EVENTS      - displays system log file "
                        DB      CR,LF
                        DATA    "CLEAR_EVENTS     - clears system log file "
                        DB      CR,LF
                        DATA    "SHOW_SENSORS     - displays sensors "
                        DB      CR,LF
                        DATA    "SHOW_POWER       - displays A, B, C voltages  "
                        DB      CR,LF
                        DATA    "STATUS           - displays system state  "
                        DB      CR,LF
                        DATA    "REBOOT           - restarts the system  "
                        DB      CR,LF
                        DATA    "SET_DEFAULTS     - restore default values for all parameters"
                        DB      CR,LF
                        DB      CR,LF
                        DATA    "Parameters: "
                        DB      CR,LF
                        DATA    "UseDensitySensor [0/1] - 1 if hardware salt density sensor used "
                        DB      CR,LF
                        DATA    "Mix_Time [30]    - time for NaCl dissolving process,  "
                        DB      CR,LF
                        DATA    "used when UseDensitySensor=0  "
                        DB      CR,LF
                        DATA    "For testing purposes: "
			DB	CR,LF
                        DATA    "DESTINATION_NUMBER - number [1..5]  "
			DB	CR,LF
                        DATA    "TRANSPARENT - command to establish direct serial connection with selected "
			DB	CR,LF
			DATA	"channel, which is defined by DESTINATION_NUMBER variable. "
			DB	CR,LF
			DATA	"'+++' string for exiting from this mode.  "
			DB	CR,LF
                        DB      0x00,0x00

;--------------------------------------------------------------------
			END
