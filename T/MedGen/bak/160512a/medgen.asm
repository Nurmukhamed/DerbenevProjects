; Date: 2016-0512a 
;----------------------- Project 'T\MedGen' --------------------------
; Status: in progress

#define CODE_SUPPORT	0	; Code and uptime support
#define USER_DEVICE	0	; Code generator is turned OFF if true

#define TEST_MODE	0
#define TEST_MODE1	0	; for timing

;#define ENG	0
;#define RUS	1

#define CLOCK  58982400	; 4*D'14745600'      ; 4*14.7456MHz

; used for I2C communications
_BITRATE		EQU     D'100000'         ; 100KHz I2C speed
_I2CRATE		EQU	0x18;	EQU     ((CLOCK/_BITRATE)/D'4')-1

; I2C Device addresses
DS1307			EQU     0xD0           ; Base I2C address for DS1307
I2C_RD			EQU	1               ; I2C read address bit
I2C_WR			EQU     0               ; I2C write address bit


#define PIC18F46K22   1
#define	_EEi_Size		0x0400

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '1'
#define VERSION_STRING04        '6'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '5'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '2'
#define VERSION_STRING10        'a'


#if PIC18F46K22
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18
#define SIZEOF_WORD     2
#else
        ERROR   "Not supported"
;#define _NEXT_CMD      1       ; length of GOTO instruction for PIC16
#endif
;--------------------------------------------------------------------

;******************************************************************************
;                                                                             *
;    Files required:         P18F46K22.INC                                    *
;                                                                             *
;******************************************************************************

        LIST P=18F46K22           ;directive to define processor
#include <P18F46K22.INC>  ;processor specific variable definitions

;--------------------------------------------------------------------
#include    "pins.asm"
#include    "mg_const.asm"
#include    "ram.asm"

;******************************************************************************
;Configuration bits
;Microchip has changed the format for defining the configuration bits, please 
;see the .inc file for futher details on notation.  Below are a few examples.



;   Oscillator Selection:
	CONFIG	FOSC=HSMP	; HS oscillator (medium power 4-16 MHz)
;	CONFIG	PLLCFG=OFF	; oscillator used directly
	CONFIG	PLLCFG=ON	; 

;        CONFIG  CPB=ON, CPD=ON	; code protection
        CONFIG  CP0=ON, CP1=ON, CP2=ON, CP3=ON

        CONFIG  CPB=ON, CPD=OFF	; code protection off
;        CONFIG  CP0=OFF, CP1=OFF, CP2=OFF, CP3=OFF

	CONFIG  XINST = OFF	;	Instruction set extension and Indexed Addressing mode disabled (Legacy mode)

        CONFIG  WRT0=OFF, WRT1=OFF, WRT2=OFF, WRT3=OFF	; write protection
        CONFIG  WRTB=OFF, WRTD=OFF, WRTC=OFF

        CONFIG  EBTR0=OFF, EBTR1=OFF, EBTR2=OFF, EBTR3=OFF	; table read protection

	CONFIG	MCLRE = EXTMCLR	; MCLR pin enabled, RE3 input pin disabled

	CONFIG	STVREN=ON	; stack overflow will cause RESET
        CONFIG  LVP=OFF
	CONFIG	BOREN = SBORDIS ;     Brown-out Reset enabled in hardware only (SBOREN is disabled)
	CONFIG	BORV=250
	CONFIG	IESO = OFF	; Oscillator Switchover mode disabled

	CONFIG	WDTEN = ON	; WDT is always enabled. SWDTEN bit has no effect
        CONFIG  WDTPS=128
	CONFIG	PBADEN = OFF	; PORTB<5:0> pins are configured as digital I/O on Reset
	CONFIG	DEBUG = OFF	; Disabled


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

                        MOVFF   LATE,Int_KeepLATE
                        MOVFF   LATD,Int_KeepLATD
                        MOVFF   LATC,Int_KeepLATC
                        MOVFF   LATB,Int_KeepLATB
                        MOVFF   TRISB,Int_KeepTRISB
                        MOVFF   TRISC,Int_KeepTRISC
                        MOVFF   TRISD,Int_KeepTRISD
                        MOVFF   TRISE,Int_KeepTRISE
                        MOVFF   TBLPTRH,Int_KeepTBLPTRH
                        MOVFF   TBLPTRL,Int_KeepTBLPTRL
                        MOVFF   TABLAT,Int_KeepTABLAT

                        CLRF    PCLATU

; select RAM bank 0 for handling routines
			BANKSEL	0
			MOVLW	(1<<TMR0IE)|(1<<TMR0IF)
			ANDWF	INTCON,W
			SUBLW	(1<<TMR0IE)|(1<<TMR0IF)
			BZ	TMR0_IntHanle
; unexpected interrupt
		MOVLW	_UnexpectedInt0x18
;		MOVF	INTCON,w
		GOTO	CriticalErrorHalt

TMR0_IntHanleReturn:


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

                        MOVFF   Int_KeepLATB,LATB
                        MOVFF   Int_KeepLATC,LATC
                        MOVFF   Int_KeepLATD,LATD
                        MOVFF   Int_KeepLATE,LATE

                        MOVFF   Int_KeepTRISB,TRISB
                        MOVFF   Int_KeepTRISC,TRISC
                        MOVFF   Int_KeepTRISD,TRISD
                        MOVFF   Int_KeepTRISE,TRISE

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
TMR0_IntHanle:
			CALL	SIN_GetCurrentData
			CLRF	TRISD
			MOVWF	IntTemp
; bits changed due to PCB modifications
			BCF	IntTemp,7
			BTFSC	WREG,4
			BSF	IntTemp,7

			BCF	IntTemp,6
			BTFSC	WREG,5
			BSF	IntTemp,6

			BCF	IntTemp,5
			BTFSC	WREG,6
			BSF	IntTemp,5

			BCF	IntTemp,4
			BTFSC	WREG,7
			BSF	IntTemp,4

			MOVF	IntTemp,w
			MOVWF	LATD

			BSF	LATC,_PC_RG_LE
			BCF	LATC,_PC_RG_LE

			CALL	TMR0_Reload

			BCF	INTCON,TMR0IF	; clear interrupt condition

			GOTO	TMR0_IntHanleReturn
;--------------------------------------------------------------------
UpdateDAC:
			MOVWF	Temp
; bits changed due to PCB modifications
			BCF	Temp,7
			BTFSC	WREG,4
			BSF	Temp,7

			BCF	Temp,6
			BTFSC	WREG,5
			BSF	Temp,6

			BCF	Temp,5
			BTFSC	WREG,6
			BSF	Temp,5

			BCF	Temp,4
			BTFSC	WREG,7
			BSF	Temp,4

			MOVF	Temp,w
			MOVWF	LATD

		CLRF	TRISD

			BSF	LATC,_PC_RG_LE
			BCF	LATC,_PC_RG_LE

			RETURN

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
#include	"lcd_wh2004l.asm"
#include	"timeout.asm"
#include	"bcd_msc.asm"
#include	"bin2bcd.asm"
#include	"bin2bcd1.asm"
#include	"bcd2bin.asm"
#include	"dly_p18.asm"
#include	"encoder.asm"
#include	"sin_table.asm"
                  
;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit
#if 0

	MOVLW	0x02
	MOVWF	CurrentProfileFrequencyH
	MOVLW	0xE1
	MOVWF	CurrentProfileFrequencyL

; in: CurrentProfileFrequencyH, CurrentProfileFrequencyL
				MOVF	CurrentProfileFrequencyH,w
				MOVWF	BinH
				MOVF	CurrentProfileFrequencyL,w
				MOVWF	BinL

; -FREQ_TABLE1_LENGTH
	MOVLW	LOW	FREQ_TABLE_LENGTH
	SUBWF	BinL,f
	MOVLW	HIGH	FREQ_TABLE_LENGTH
	SUBWFB	BinH,f
; /2
		BCF	STATUS,C
		RRCF	BinH,f
		RRCF	BinL,f

				MOVLW	D'76'	;	initial frequency D'76'		;
				ADDWF	BinL,f
				BNC	DisplayCurrentProfileFreqL02s
				MOVLW	0x00
				ADDWFC	BinH,f
DisplayCurrentProfileFreqL02s:
				CALL	BIN2BCD

	MOVLW	0x02
	MOVWF	CurrentProfileFrequencyH
	MOVLW	0xE2
	MOVWF	CurrentProfileFrequencyL

; in: CurrentProfileFrequencyH, CurrentProfileFrequencyL
				MOVF	CurrentProfileFrequencyH,w
				MOVWF	BinH
				MOVF	CurrentProfileFrequencyL,w
				MOVWF	BinL

; -FREQ_TABLE1_LENGTH
	MOVLW	LOW	FREQ_TABLE_LENGTH
	SUBWF	BinL,f
	MOVLW	HIGH	FREQ_TABLE_LENGTH
	SUBWFB	BinH,f
; /2
		BCF	STATUS,C
		RRCF	BinH,f
		RRCF	BinL,f

				MOVLW	D'76'	;	initial frequency D'76'		;
				ADDWF	BinL,f
				BNC	DisplayCurrentProfileFreqL02a
				MOVLW	0x00
				ADDWFC	BinH,f
DisplayCurrentProfileFreqL02a:
				CALL	BIN2BCD
; display Frequency

Loop:
	CLRWDT
	CALL	IncCurrentProfileFrequency
	CALL	IncCurrentProfileFrequency
	CALL	IncCurrentProfileFrequency
	CALL	DecCurrentProfileFrequency
	CALL	DecCurrentProfileFrequency
	CALL	DecCurrentProfileFrequency
	CALL	DecCurrentProfileFrequency
	CALL	DecCurrentProfileFrequency
	BRA	Loop

	CALL	DisplayCurrentProfileFrequency
	BRA	$


			MOVLW	0x01
			MOVWF	t1
			CLRF	t2
			CLRF	t3
			CLRF	t4
			
; clear	MaxUpTime
				CLRF	MaxUpTimeH
				CLRF	MaxUpTimeL

; read entered value [t1 t2 t3 t4] and convert to binary
				CLRF	BCD_H
				CLRF	BCD_L
				SWAPF	t1,w
				ANDLW	0xF0
				IORWF	BCD_H,f
				MOVF	t2,w
				ANDLW	0x0F
				IORWF	BCD_H,f
				SWAPF	t3,w
				ANDLW	0xF0
				IORWF	BCD_L,f
				MOVF	t4,w
				ANDLW	0x0F
				IORWF	BCD_L,f
				CALL	BCD2BIN
; result is BinH, BinL
; MaxUpTime+=[t1 t2 t3 t4]
; ADD: MaxUpTime=MaxUpTime+Bin
			MOVF	BinH,w		; Process the High Byte
		 	ADDWF	MaxUpTimeH,w		;
			MOVWF	MaxUpTimeH		; Store the Result
			MOVF	BinL,w		; Process the Low Byte
			ADDWF	MaxUpTimeL,w		;
			MOVWF	MaxUpTimeL
			BTFSC	STATUS,C	;
			INCF	MaxUpTimeH,f	; Increment the High Byte


			BRA	$
; TEST TEST TEST
START1:
				CLRWDT
	MOVF	A1,W
	CALL	Bin2BCD_B
	INCF	A1,f
	

				BRA	START1

#endif


; set nearest to zero level on startup
				CALL	SIN_GetCurrentDataInit
				CALL	SIN_GetCurrentData
				CALL	UpdateDAC

; turn on Status LED on RESET (Powerup)
				CALL	StatusLED_ON
	                        CALL    IntEE_Init
				CALL 	PowerupDelay

			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

#if 0
; for testing only
LoopAA:
	CALL	IncBCD_Hours
		CLRWDT
		BRA	LoopAA
		

#endif

;MainMenu:
				CALL	AlarmSoundOff
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready
				CALL	ADC_ProcessInit
		                CALL    MainProcessInit

				CALL	DS1307_Init

				CALL	InitEncoder
				CALL	TMR0_Init

				CALL	LCD_Init

				CALL	DisplayPowerupScreen
				CALL	PowerupMessageDelay

				CALL	CheckBatteryVoltageLowInit
				CALL	ClearScreen
				CALL	EnableInterrupts

;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT
	        	        CALL    ProcessStatusLED
				CALL	ADC_Process
	    		        CALL    MainProcess
	                	GOTO    MainLoop

;--------------------------------------------------------------------
TMR0_Init:
				BCF	INTCON,TMR0IF
				BSF	INTCON,TMR0IE

				MOVLW	(1<<T0PS0)	; select INTOSC/4
				MOVWF	T0CON
				BCF	T0CON,TMR0ON	;	turn TMR0 off

				RETURN
;--------------------------------------------------------------------
StopTMR0:
				BCF	T0CON,TMR0ON	;	turn TMR0 off
				RETURN
;--------------------------------------------------------------------
StartTMR0:
				BSF	T0CON,TMR0ON	;	turn TMR0 on
				RETURN

;--------------------------------------------------------------------
TMR0_Reload:
;_Val15				EQU	0xFFFF-D'2215'+D'20'

;				BCF	T0CON,TMR0ON	;	turn TMR0 on
;				MOVLW	HIGH	_Val15
				MOVF	FreqTmrValueH,w
				MOVWF	TMR0H

;				MOVLW	LOW	_Val15
				MOVF	FreqTmrValueL,w
				MOVWF	TMR0L
				RETURN

;--------------------------------------------------------------------
MainProcessInit:
				CALL	AlarmSoundOff

				MOVLW	0x00
;				MOVWF	FreqNumber
				MOVWF	FreqNumberH
				MOVWF	FreqNumberL

				MOVLW	_MainInitState
				GOTO	SetMainProcessState

;--------------------------------------------------------------------
MainProcess:
                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                       ; W:=State-nn
                                BNC	MainProcessL01
                                GOTO    MainProcessBranchError          ; C=0 if (-)
MainProcessL01:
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
_MainMenuJobState               EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainMenuJobState                            
_MainMenuSettingsState          EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainMenuSettingsState                            
#if CODE_SUPPORT
_MainMenuCodeState     	     	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainMenuCodeState                            
_MainMenuCodeCreation 	     	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainMenuCodeCreation
_MainMenuCodeEntry 	     	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainMenuCodeEntry
_MainMenuCodeEntered 	     	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainMenuCodeEntered
#endif
_JobProfileState                EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    JobProfileState
_JobStartState                  EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    JobStartState
_JobExitState                   EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    JobExitState
_SelectProfileNumberState       EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    SelectProfileNumberState
_SelectProfileNumberExitState   EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    SelectProfileNumberExitState
_ProfileSettingsNumberState   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileSettingsNumberState
_ProfileSettingsMinutesState   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileSettingsMinutesState
_ProfileSettingsSecondsState   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileSettingsSecondsState
_ProfileSettingsFreqState   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileSettingsFreqState
_ProfileSettingsAmplState   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileSettingsAmplState
_ProfileSettingsExitState   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileSettingsExitState
_ProcessingState	   	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProcessingState
_ProcessingStoppingState	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProcessingStoppingState
_ProcessingFinishedState  	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProcessingFinishedState
_ProcessingFinishedBeepState  	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProcessingFinishedBeepState
_ProfileModificationState       EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileModificationState
_ProfileModificationExitState   EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    ProfileModificationExitState
_AdjustRTC_State	        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    AdjustRTC_State
_AdjustRTC_HoursState	        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    AdjustRTC_HoursState
_AdjustRTC_MinutesState	        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    AdjustRTC_MinutesState
_AdjustRTC_SecondsState	        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    AdjustRTC_SecondsState
_LanguageSelectionState	        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    LanguageSelectionState
_LanguageCorrectionState        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    LanguageCorrectionState
_MainTestState                  EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    MainTestState                           
_LowBatteryAlarmState           EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 
                                GOTO    LowBatteryAlarmState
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
				CLRF	SignalLevel
				CALL	UpdateLevel
; stop generator
				CALL	StopTMR0

				CLRF	CurrentProfileNumber
				CALL	ReadCurrentProfileValues

	                        CALL    InitEncoderButton
	                        CALL    InitStartStopButton
				CLRF	ButtonFlag
; special check if START button pressed on POWERUP
				CALL	HW_ButtonCheck
				BTFSC	WREG,_StartStopButton
				BRA	MainTestStateInit

				CALL	MainMenuJobStateInit

				RETURN

;--------------------------------------------------------------------
MainTestStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayTestMenuString

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	_MainTestState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainTestState:							; #
				CALL	TestStateDisplayADC
				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainTestState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
;				BRA	MainTestState001f
MainTestState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainTestState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
;				CALL	DisplayMainMenu
MainTestState001n:

;				BRA	MainTestState001f
MainTestState001f:
;MainTestStateM01:
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainTestState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainTestState01c		; next

			CALL	MainProcessInit		; exit from this mode

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainTestState01c
MainTestState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainTestState01c
MainTestState01c:
				RETURN

;--------------------------------------------------------------------
LowBatteryAlarmStateInit:							; #
				CALL	AlarmSoundOn

				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayBatteryLowMessage

				CALL	AlarmSoundOn

				MOVLW	_LowBatteryAlarmState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
LowBatteryAlarmState:							; #
				CALL	CheckBatteryVoltageOK
				BZ	LowBatteryAlarmStateFin
				CALL	LowBatteryDisplayADC
				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	LowBatteryAlarmState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
;				BRA	LowBatteryAlarmState001f
LowBatteryAlarmState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	LowBatteryAlarmState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
;				
LowBatteryAlarmState001n:

;				BRA	LowBatteryAlarmState001f
LowBatteryAlarmState001f:
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	LowBatteryAlarmState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	LowBatteryAlarmState01c		; next

				CALL	MainProcessInit		; exit from this mode

				BSF	ButtonFlag,_NotEncoderButton
				BRA	LowBatteryAlarmState01c
LowBatteryAlarmState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
				BRA	LowBatteryAlarmState01c
LowBatteryAlarmStateFin:
; change state to init (voltage is OK)
			CALL	MainProcessInit		; exit from this mode
LowBatteryAlarmState01c:
				RETURN


;--------------------------------------------------------------------
TestStateDisplayADC:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'A'
				CALL	PutCharToLCD
				MOVLW	'0'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	VoltageH_A,w
				CALL	DisplayHexValue
				MOVF	VoltageL_A,w
				CALL	DisplayHexValue
				MOVLW	' '
				CALL	PutCharToLCD

				CALL	DisplaySignalLevel

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'A'
				CALL	PutCharToLCD
				MOVLW	'1'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	VoltageH_B,w
				CALL	DisplayHexValue
				MOVF	VoltageL_B,w
				CALL	DisplayHexValue
				MOVLW	' '
				CALL	PutCharToLCD

				CALL	DisplayBatteryVoltage

				RETURN
;--------------------------------------------------------------------
LowBatteryDisplayADC:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	DisplayBatteryVoltage

				RETURN
;--------------------------------------------------------------------
; in: VoltageH_B, VoltageL_B
DisplayBatteryVoltage:
				MOVF	VoltageL_B,w
				MOVWF	BinL
				MOVF	VoltageH_B,w
				MOVWF	BinH

				CALL	BIN2BCD
				MOVLW	0x0F
				ANDWF	bcd2,w
				BZ	DisplayBatteryVoltage01	; skip leading zero
				CALL	DisplayHexDigit
DisplayBatteryVoltage01:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'.'			; decimal point
				CALL	PutCharToLCD
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'V'			;
				CALL	PutCharToLCD
				MOVLW	' '			;
				CALL	PutCharToLCD
				RETURN

;--------------------------------------------------------------------
MainMenuJobStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayMainMenuString

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayJobMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplaySettingsMessage

#if CODE_SUPPORT
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayCodeMessage
#endif

				MOVLW	_MainMenuJobState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainMenuJobState:
				CALL	CheckBatteryVoltageLow

				CALL	RTC_Check		; read real time
; verify if seconds changed
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	MainMenuJobStateS01
				BCF	RTC_Flags,_TimeUpdated
; verify if seconds changed
				MOVF	RTC_Seconds,w
				SUBWF	RTC_SecondsPrev,w
				BZ	MainMenuJobStateS01
				MOVF	RTC_Seconds,w
				MOVWF	RTC_SecondsPrev

; 
				CALL	DisplayRealTime

				BRA	MainMenuJobStateS01
MainMenuJobStateS01:
; do not allow START if RTC battery disconnected (invalid time)
;				BTFSC	RTC_Flags,_NoRTC_Battery
;				BRA	MainMenuJobStateNoStart

				CALL	CheckStartStopButton
; check button
				BTFSS	StartStopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuJobStateL02
; check flag (first entry)
				BTFSC	ButtonFlag,_StartStopButton
				BRA	MainMenuJobStateL02c		; next
; 
				CALL	JobStartStateInit

				BSF	ButtonFlag,_StartStopButton
				BRA	MainMenuJobState001f
MainMenuJobStateL02:
; button not pressed
				BCF	ButtonFlag,_StartStopButton
;				BRA	MainMenuJobStateL02c
MainMenuJobStateL02c:

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuJobStateL01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainMenuJobStateL01c		; next
; 
				CALL	JobStartStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainMenuJobState001f
MainMenuJobStateL01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainMenuJobStateL01c
MainMenuJobStateL01c:

MainMenuJobStateNoStart:
				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainMenuJobState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	MainMenuSettingsStateInit
				BRA	MainMenuJobState001f
MainMenuJobState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainMenuJobState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
#if CODE_SUPPORT
				CALL	MainMenuCodeStateInit
#endif ;CODE_SUPPORT
;				BRA	MainMenuJobState001f
MainMenuJobState001f:
				RETURN

;--------------------------------------------------------------------
MainMenuSettingsStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayMainMenuString

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayJobMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplaySettingsMessage

#if CODE_SUPPORT
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayCodeMessage
#endif
;
				MOVLW	_MainMenuSettingsState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainMenuSettingsState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuSettingsState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainMenuSettingsState01c		; next
; 
				CALL	ProfileModificationStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainMenuSettingsState01c
MainMenuSettingsState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainMenuSettingsState01c
MainMenuSettingsState01c:
				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainMenuSettingsState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
#if CODE_SUPPORT
				CALL	MainMenuCodeStateInit
#endif ;CODE_SUPPORT
				BRA	MainMenuSettingsState001f
MainMenuSettingsState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainMenuSettingsState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	MainMenuJobStateInit
				BRA	MainMenuSettingsState001f
MainMenuSettingsState001f:
				RETURN

;--------------------------------------------------------------------
ProfileSettingsNumberStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ProfileModificationMessage

				MOVLW	' '

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD
		CALL	DisplayCurrentProfileNumber
 
				CALL	ProfileSettingsNumberStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	DisplayExitMessage

				MOVLW	_ProfileSettingsNumberState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileSettingsNumberState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileSettingsNumberState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsNumberState01c		; next
; 
				CALL	ProfileSettingsMinutesStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsNumberState001f
ProfileSettingsNumberState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileSettingsNumberState01c
ProfileSettingsNumberState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileSettingsNumberState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncCurrentProfileNumber
				BRA	ProfileSettingsNumberState001d
ProfileSettingsNumberState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileSettingsNumberState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecCurrentProfileNumber
				BRA	ProfileSettingsNumberState001d
ProfileSettingsNumberState001d:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayCurrentProfileNumber
			CALL	ProfileSettingsNumberStateDspl
; Display Profile values
				BRA	ProfileSettingsNumberState001f
ProfileSettingsNumberState001f:

				RETURN
;--------------------------------------------------------------------
ProfileSettingsNumberStateDspl:
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
				MOVLW	D'5'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
				RETURN

;--------------------------------------------------------------------
ProfileSettingsMinutesStateInit:
				CALL	CheckBatteryVoltageLow
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ProfileModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber
; Display values
				CALL	ProfileSettingsMinutesStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

				MOVLW	_ProfileSettingsMinutesState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileSettingsMinutesState:
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileSettingsMinutesState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsSecondsState01c		; next
; 
; Update values and exit
				CALL	WriteCurrentProfileMinutes	
				CALL	ProfileSettingsSecondsStateInit	;

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsMinutesState001f
ProfileSettingsMinutesState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileSettingsMinutesState01c
ProfileSettingsMinutesState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileSettingsMinutesState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncCurrentProfileMinutes
				BRA	ProfileSettingsMinutesState001d
ProfileSettingsMinutesState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileSettingsMinutesState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecCurrentProfileMinutes
				BRA	ProfileSettingsMinutesState001d
ProfileSettingsMinutesState001d:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber

; Display Profile values
				CALL	ProfileSettingsMinutesStateDspl

				BRA	ProfileSettingsMinutesState001f
ProfileSettingsMinutesState001f:

				RETURN
;--------------------------------------------------------------------
ProfileSettingsMinutesStateDspl:
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'>'
				CALL	PutCharToLCD
				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
				MOVLW	D'5'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
				RETURN

;--------------------------------------------------------------------
ProfileSettingsSecondsStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ProfileModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber
; Display values
				CALL	ProfileSettingsSecondsStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

				MOVLW	_ProfileSettingsSecondsState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileSettingsSecondsState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileSettingsSecondsState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsSecondsState01c		; next
; 
; Update values and exit
				CALL	WriteCurrentProfileSeconds	
				CALL	ProfileSettingsFreqStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsSecondsState001f
ProfileSettingsSecondsState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileSettingsSecondsState01c
ProfileSettingsSecondsState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileSettingsSecondsState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncCurrentProfileSeconds
				BRA	ProfileSettingsSecondsState001d
ProfileSettingsSecondsState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileSettingsSecondsState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecCurrentProfileSeconds
				BRA	ProfileSettingsSecondsState001d
ProfileSettingsSecondsState001d:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber

; Display Profile values
				CALL	ProfileSettingsSecondsStateDspl

				BRA	ProfileSettingsSecondsState001f
ProfileSettingsSecondsState001f:

				RETURN
;--------------------------------------------------------------------
ProfileSettingsSecondsStateDspl:
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	'>'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
				MOVLW	D'5'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
				RETURN

;--------------------------------------------------------------------
ProfileSettingsFreqStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ProfileModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber

; Display values
				CALL	ProfileSettingsFreqStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

				MOVLW	_ProfileSettingsFreqState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileSettingsFreqState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileSettingsFreqState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsFreqState01c		; next
; 
; Update values and exit
				CALL	WriteCurrentProfileFrequency
				CALL	ProfileSettingsAmplStateInit	; ###

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsFreqState001f
ProfileSettingsFreqState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileSettingsFreqState01c
ProfileSettingsFreqState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileSettingsFreqState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncCurrentProfileFrequency
				BRA	ProfileSettingsFreqState001d
ProfileSettingsFreqState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileSettingsFreqState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecCurrentProfileFrequency
				BRA	ProfileSettingsFreqState001d
ProfileSettingsFreqState001d:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber

; Display Profile values
				CALL	ProfileSettingsFreqStateDspl

				BRA	ProfileSettingsFreqState001f
ProfileSettingsFreqState001f:

				RETURN
;--------------------------------------------------------------------
ProfileSettingsFreqStateDspl:
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
				MOVLW	D'5'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				MOVLW	'>'
				CALL	PutCharToLCD
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
				RETURN

;--------------------------------------------------------------------
ProfileSettingsAmplStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ProfileModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber

; Display values
				CALL	ProfileSettingsAmplStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

				MOVLW	_ProfileSettingsAmplState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileSettingsAmplState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileSettingsAmplState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsAmplState01c		; next
; 
; Update values and exit
				CALL	WriteCurrentProfileAmplitude
				CALL	ProfileSettingsExitStateInit	;

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsAmplState001f
ProfileSettingsAmplState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileSettingsAmplState01c
ProfileSettingsAmplState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileSettingsAmplState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncCurrentProfileAmplitude
				BRA	ProfileSettingsAmplState001d
ProfileSettingsAmplState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileSettingsAmplState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecCurrentProfileAmplitude
				BRA	ProfileSettingsAmplState001d
ProfileSettingsAmplState001d:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber
; Display Profile values
				CALL	ProfileSettingsAmplStateDspl

				BRA	ProfileSettingsAmplState001f
ProfileSettingsAmplState001f:

				RETURN
;--------------------------------------------------------------------
ProfileSettingsAmplStateDspl:
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
				MOVLW	D'5'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'>'
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
				RETURN

;--------------------------------------------------------------------
ProfileSettingsExitStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ProfileModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayCurrentProfileNumber

; Display values
				CALL	ProfileSettingsExitStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayExitMessage

				MOVLW	_ProfileSettingsExitState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileSettingsExitState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileSettingsExitState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsExitState01c		; next
; 
; exit
				CALL	JobProfileStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileSettingsExitState01c
ProfileSettingsExitState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileSettingsExitState01c
ProfileSettingsExitState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileSettingsExitState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	ProfileSettingsNumberStateInit	;
				BRA	ProfileSettingsExitState001f
ProfileSettingsExitState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileSettingsExitState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	ProfileSettingsNumberStateInit	;
;				BRA	ProfileSettingsExitState001f

				BRA	ProfileSettingsExitState001f
ProfileSettingsExitState001f:

				RETURN
;--------------------------------------------------------------------
ProfileSettingsExitStateDspl:
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
				MOVLW	D'5'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
				RETURN

;--------------------------------------------------------------------
#if CODE_SUPPORT
MainMenuCodeStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen
#if 1
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayMainMenuString

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayJobMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplaySettingsMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayCodeMessage
#endif
;
				MOVLW	_MainMenuCodeState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
InitKey:
				CLRF	cs1
				CLRF	cs2
				CLRF	cs3
				CLRF	cs4
				CLRF	cs5
				CLRF	KeyPointer

				GOTO	InitTKP
;--------------------------------------------------------------------
InitTKP:
				CLRF	t1
				CLRF	t2
				CLRF	t3
				CLRF	t4

				CLRF	k1
				CLRF	k2
				CLRF	k3
				CLRF	k4

				CLRF	p1
				CLRF	p2

				CLRF	TKP_Pointer
				RETURN
;--------------------------------------------------------------------
IncTKP_Value:
				MOVLW	0x00
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value01
				MOVF	t1,w
				CALL	IncTKP_Data
				MOVWF	t1
				RETURN
IncTKP_Value01:
				MOVLW	0x01
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value02
				MOVF	t2,w
				CALL	IncTKP_Data
				MOVWF	t2
				RETURN
IncTKP_Value02:
				MOVLW	0x02
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value03
				MOVF	t3,w
				CALL	IncTKP_Data
				MOVWF	t3
				RETURN
IncTKP_Value03:
				MOVLW	0x03
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value04
				MOVF	t4,w
				CALL	IncTKP_Data
				MOVWF	t4
				RETURN
IncTKP_Value04:
				MOVLW	0x04
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value05
				MOVF	k1,w
				CALL	IncTKP_Data
				MOVWF	k1
				RETURN
IncTKP_Value05:
				MOVLW	0x05
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value06
				MOVF	k2,w
				CALL	IncTKP_Data
				MOVWF	k2
				RETURN
IncTKP_Value06:
				MOVLW	0x06
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value07
				MOVF	k3,w
				CALL	IncTKP_Data
				MOVWF	k3
				RETURN
IncTKP_Value07:
				MOVLW	0x07
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value08
				MOVF	k4,w
				CALL	IncTKP_Data
				MOVWF	k4
				RETURN
IncTKP_Value08:
				MOVLW	0x08
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value09
				MOVF	p1,w
				CALL	IncTKP_Data
				MOVWF	p1
				RETURN
IncTKP_Value09:
				MOVLW	0x09
				SUBWF	TKP_Pointer,w
				BNZ	IncTKP_Value10
				MOVF	p2,w
				CALL	IncTKP_Data
				MOVWF	p2
				RETURN
IncTKP_Value10:
				RETURN

;--------------------------------------------------------------------
; valid range: 0x0..0x9
IncTKP_Data:
				MOVWF	temp
				SUBLW	0x09
				BNZ	IncTKP_Data01
				CLRF	WREG
				RETURN
IncTKP_Data01:
				MOVF	temp,w
				INCF	WREG,w
				RETURN

;--------------------------------------------------------------------
IncKeyValue:
				MOVLW	0x00
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue01
				MOVF	k1,w
				CALL	IncKeyDataDecimal
				MOVWF	k1
				RETURN
IncKeyValue01:
				MOVLW	0x01
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue02
				MOVF	d3,w
				CALL	IncKeyDataHex
				MOVWF	d3
				RETURN
IncKeyValue02:
				MOVLW	0x02
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue03
				MOVF	d1,w
				CALL	IncKeyDataHex
				MOVWF	d1
				RETURN
IncKeyValue03:
				MOVLW	0x03
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue04
				MOVF	p1,w
				CALL	IncKeyDataDecimal
				MOVWF	p1
				RETURN
IncKeyValue04:
				MOVLW	0x04
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue05
				MOVF	k2,w
				CALL	IncKeyDataDecimal
				MOVWF	k2
				RETURN
IncKeyValue05:
				MOVLW	0x05
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue06
				MOVF	cs3,w
				CALL	IncKeyDataHex
				MOVWF	cs3
				RETURN
IncKeyValue06:
				MOVLW	0x06
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue07
				MOVF	d2,w
				CALL	IncKeyDataHex
				MOVWF	d2
				RETURN
IncKeyValue07:
				MOVLW	0x07
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue08
				MOVF	cs4,w
				CALL	IncKeyDataHex
				MOVWF	cs4
				RETURN
IncKeyValue08:
				MOVLW	0x08
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue09
				MOVF	k3,w
				CALL	IncKeyDataDecimal
				MOVWF	k3
				RETURN
IncKeyValue09:
				MOVLW	0x09
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue10
				MOVF	cs2,w
				CALL	IncKeyDataHex
				MOVWF	cs2
				RETURN
IncKeyValue10:
				MOVLW	0x0A
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue11
				MOVF	d4,w
				CALL	IncKeyDataHex
				MOVWF	d4
				RETURN
IncKeyValue11:
				MOVLW	0x0B
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue12
				MOVF	k4,w
				CALL	IncKeyDataDecimal
				MOVWF	k4
				RETURN
IncKeyValue12:
				MOVLW	0x0C
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue13
				MOVF	cs1,w
				CALL	IncKeyDataHex
				MOVWF	cs1
				RETURN
IncKeyValue13:
				MOVLW	0x0D
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue14
				MOVF	p2,w
				CALL	IncKeyDataDecimal
				MOVWF	p2
				RETURN
IncKeyValue14:
				MOVLW	0x0E
				SUBWF	KeyPointer,w
				BNZ	IncKeyValue15
				MOVF	cs5,w
				CALL	IncKeyDataHex
				MOVWF	cs5
				RETURN
IncKeyValue15:
				RETURN

;--------------------------------------------------------------------
; valid range: 0x0..0x9
IncKeyDataDecimal:
				MOVWF	temp
				SUBLW	0x09
				BNZ	IncKeyDataDecimal01
				CLRF	WREG
				RETURN
IncKeyDataDecimal01:
				MOVF	temp,w
				INCF	WREG,w
				RETURN
;--------------------------------------------------------------------
; valid range: 0x0..0xF
IncKeyDataHex:
				MOVWF	temp
				SUBLW	0x0F
				BNZ	IncKeyDataHex01
				CLRF	WREG
				RETURN
IncKeyDataHex01:
				MOVF	temp,w
				INCF	WREG,w
				RETURN

;--------------------------------------------------------------------
CalculateKey:
; d1=t1 xor k1
				MOVF	t1,w
				XORWF	k1,w
				ANDLW	0x0F
				MOVWF	d1
; d2=t2 xor k2
				MOVF	t2,w
				XORWF	k2,w
				ANDLW	0x0F
				MOVWF	d2
; d3=t3 xor k3
				MOVF	t3,w
				XORWF	k3,w
				ANDLW	0x0F
				MOVWF	d3
; d4=t4 xor k4
				MOVF	t4,w
				XORWF	k4,w
				ANDLW	0x0F
				MOVWF	d4
; cs1=k1 xor d3 xor p1 xor k4 xor 0xA
				MOVLW	0x0A
				XORWF	k1,w
				XORWF	d3,w
				XORWF	p1,w
				XORWF	k4,w
				ANDLW	0x0F
				MOVWF	cs1
; cs2=p2 xor d4 xor d2 xor k1 xor 0x6
				MOVLW	0x06
				XORWF	p2,w
				XORWF	d4,w
				XORWF	d2,w
				XORWF	k1,w
				ANDLW	0x0F
				MOVWF	cs2
; cs3=d1 xor cs2 xor 0x5
				MOVLW	0x05
				XORWF	d1,w
				XORWF	cs2,w
				ANDLW	0x0F
				MOVWF	cs3
; cs4=p1 xor k2 xor 0x3
				MOVLW	0x03
				XORWF	p1,w
				XORWF	k2,w
				ANDLW	0x0F
				MOVWF	cs4
; cs5=cs1 xor cs2 xor cs3 xor cs4 xor 0x1
				MOVLW	0x01
				XORWF	cs1,w
				XORWF	cs2,w
				XORWF	cs3,w
				XORWF	cs4,w
				ANDLW	0x0F
				MOVWF	cs5


				RETURN

;--------------------------------------------------------------------
DisplayTKP_Cursor:
				MOVLW	0x00
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor01
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor01:
				MOVLW	0x01
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor02
				MOVLW	0x1
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor02:
				MOVLW	0x02
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor03
				MOVLW	0x2
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor03:
				MOVLW	0x03
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor04
				MOVLW	0x3
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor04:
				MOVLW	0x04
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor05
				MOVLW	0x5
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor05:
				MOVLW	0x05
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor06
				MOVLW	0x6
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor06:
				MOVLW	0x06
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor07
				MOVLW	0x7
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor07:
				MOVLW	0x07
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor08
				MOVLW	0x8
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor08:
				MOVLW	0x08
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor09
				MOVLW	D'10'
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor09:
				MOVLW	0x09
				SUBWF	TKP_Pointer,w
				BNZ	DisplayTKP_Cursor10
				MOVLW	D'11'
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayTKP_Cursor10:
; out of range
				MOVLW	_TKP_PointerOutOfRange
				GOTO	CriticalErrorReboot
DisplayTKP_CursorRet:
				RETURN
;--------------------------------------------------------------------
IncTKP_Pointer:
				INCF	TKP_Pointer,f
				MOVLW	0x0A
				SUBWF	TKP_Pointer,w
				BTFSC	STATUS,Z
				CLRF	TKP_Pointer
				RETURN
;--------------------------------------------------------------------
DecTKP_Pointer:
				DECF	TKP_Pointer,f
				MOVLW	0xFF
				SUBWF	TKP_Pointer,w
				MOVLW	0x09		; max.allowed value
				BTFSC	STATUS,Z
				MOVWF	TKP_Pointer
				RETURN

;--------------------------------------------------------------------
DisplayKeyCursor:
				MOVLW	0x00
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor01
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor01:
				MOVLW	0x01
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor02
				MOVLW	0x1
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor02:
				MOVLW	0x02
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor03
				MOVLW	0x2
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor03:
				MOVLW	0x03
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor04
				MOVLW	0x4
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor04:
				MOVLW	0x04
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor05
				MOVLW	0x5
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor05:
				MOVLW	0x05
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor06
				MOVLW	0x6
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor06:
				MOVLW	0x06
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor07
				MOVLW	0x8
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor07:
				MOVLW	0x07
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor08
				MOVLW	0x9
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor08:
				MOVLW	0x08
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor09
				MOVLW	0x0A
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor09:
				MOVLW	0x09
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor10
				MOVLW	0x0C
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor10:
				MOVLW	0x0A
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor11
				MOVLW	0x0D
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor11:
				MOVLW	0x0B
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor12
				MOVLW	0x0E
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor12:
				MOVLW	0x0C
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor13
				MOVLW	0x10
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor13:
				MOVLW	0x0D
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor14
				MOVLW	0x11
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor14:
				MOVLW	0x0E
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor15
				MOVLW	0x12
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayArrow
				RETURN
DisplayKeyCursor15:
				MOVLW	0x0F
				SUBWF	KeyPointer,w
				BNZ	DisplayKeyCursor16
				MOVLW	0x11
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				MOVLW	'>'
				CALL	PutCharToLCD
				MOVLW	'O'
				CALL	PutCharToLCD
				MOVLW	'K'
				CALL	PutCharToLCD
				RETURN
DisplayKeyCursor16:
; out of range
				MOVLW	_KeyPointerOutOfRange
				GOTO	CriticalErrorReboot
DisplayKeyCursorRet:
				RETURN
;--------------------------------------------------------------------
; out: Z=1 if checksum is OK
DecodeKey:
; verify checksums
;cs1=k1 xor d3 xor p1 xor k4 xor 0xA
;cs2=p2 xor d4 xor d2 xor k1 xor 0x6
;cs3=d1 xor cs2 xor 0x5
;cs4=p1 xor k2 xor 0x3
;cs5=cs1 xor cs2 xor cs3 xor cs4 xor 0x1


; cs1=k1 xor d3 xor p1 xor k4 xor 0xA
				MOVLW	0x0A
				XORWF	k1,w
				XORWF	d3,w
				XORWF	p1,w
				XORWF	k4,w
				ANDLW	0x0F
				SUBWF	cs1,w
				BNZ	DecodeKeyError
; cs2=p2 xor d4 xor d2 xor k1 xor 0x6
				MOVLW	0x06
				XORWF	p2,w
				XORWF	d4,w
				XORWF	d2,w
				XORWF	k1,w
				ANDLW	0x0F
				SUBWF	cs2,w
				BNZ	DecodeKeyError
; cs3=d1 xor cs2 xor 0x5
				MOVLW	0x05
				XORWF	d1,w
				XORWF	cs2,w
				ANDLW	0x0F
				SUBWF	cs3,w
				BNZ	DecodeKeyError
; cs4=p1 xor k2 xor 0x3
				MOVLW	0x03
				XORWF	p1,w
				XORWF	k2,w
				ANDLW	0x0F
				SUBWF	cs4,w
				BNZ	DecodeKeyError
; cs5=cs1 xor cs2 xor cs3 xor cs4 xor 0x1
				MOVLW	0x01
				XORWF	cs1,w
				XORWF	cs2,w
				XORWF	cs3,w
				XORWF	cs4,w
				ANDLW	0x0F
				SUBWF	cs5,w
				BNZ	DecodeKeyError
DecodeKeyOk:
; t1=d1 xor k1
; t2=d2 xor k2
; t3=d3 xor k3
; t4=d4 xor k4
				MOVF	d1,w
				XORWF	k1,w
				ANDLW	0x0F
				MOVWF	t1

				MOVF	d2,w
				XORWF	k2,w
				ANDLW	0x0F
				MOVWF	t2

				MOVF	d3,w
				XORWF	k3,w
				ANDLW	0x0F
				MOVWF	t3

				MOVF	d4,w
				XORWF	k4,w
				ANDLW	0x0F
				MOVWF	t4


				MOVLW	0x00
				BSF	STATUS,Z
				BRA	DecodeKeyRet
DecodeKeyError:
				MOVLW	0xFF
				BCF	STATUS,Z
				BRA	DecodeKeyRet
DecodeKeyRet:
				RETURN

;--------------------------------------------------------------------
IncKeyPointer:
				INCF	KeyPointer,f
				MOVLW	0x0F+1
				SUBWF	KeyPointer,w
				BTFSC	STATUS,Z
				CLRF	KeyPointer
				RETURN
;--------------------------------------------------------------------
DecKeyPointer:
				DECF	KeyPointer,f
				MOVLW	0xFF
				SUBWF	KeyPointer,w
				MOVLW	0x0F		; max.allowed value
				BTFSC	STATUS,Z
				MOVWF	KeyPointer
				RETURN

;--------------------------------------------------------------------
DisplayArrow:
				MOVLW	_LCD_UpArrow
				CALL	PutCharToLCD
				RETURN
;--------------------------------------------------------------------
DisplayTKP:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	t1,w
				CALL	DisplayHexDigit
				MOVF	t2,w
				CALL	DisplayHexDigit
				MOVF	t3,w
				CALL	DisplayHexDigit
				MOVF	t4,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	k1,w
				CALL	DisplayHexDigit
				MOVF	k2,w
				CALL	DisplayHexDigit
				MOVF	k3,w
				CALL	DisplayHexDigit
				MOVF	k4,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	p1,w
				CALL	DisplayHexDigit
				MOVF	p2,w
				CALL	DisplayHexDigit
				RETURN
;--------------------------------------------------------------------
DisplayT:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	t1,w
				CALL	DisplayHexDigit
				MOVF	t2,w
				CALL	DisplayHexDigit
				MOVF	t3,w
				CALL	DisplayHexDigit
				MOVF	t4,w
				CALL	DisplayHexDigit
				RETURN

;--------------------------------------------------------------------
DisplayT_Error:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'E'
				CALL	PutCharToLCD
				MOVLW	'R'
				CALL	PutCharToLCD
				MOVLW	'R'
				CALL	PutCharToLCD
				MOVLW	'O'
				CALL	PutCharToLCD
				MOVLW	'R'
				CALL	PutCharToLCD
				RETURN

;--------------------------------------------------------------------
DisplayKey:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	k1,w
				CALL	DisplayHexDigit
				MOVF	d3,w
				CALL	DisplayHexDigit
				MOVF	d1,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	p1,w
				CALL	DisplayHexDigit
				MOVF	k2,w
				CALL	DisplayHexDigit
				MOVF	cs3,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD


				MOVF	d2,w
				CALL	DisplayHexDigit
				MOVF	cs4,w
				CALL	DisplayHexDigit
				MOVF	k3,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	cs2,w
				CALL	DisplayHexDigit
				MOVF	d4,w
				CALL	DisplayHexDigit
				MOVF	k4,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD

				MOVF	cs1,w
				CALL	DisplayHexDigit
				MOVF	p2,w
				CALL	DisplayHexDigit
				MOVF	cs5,w
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD
				RETURN
#endif	;CODE_SUPPORT

#if CODE_SUPPORT
;--------------------------------------------------------------------
MainMenuCodeCreationInit:

				CALL	InitTKP
				CALL	InitKey
; initial state
				CALL	ClearScreen
				CALL	DisplayTKP
				CALL	DisplayTKP_Cursor
				CALL	DisplayKey

				MOVLW	_MainMenuCodeCreation
				CALL	SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainMenuCodeCreation:
				CALL	CheckBatteryVoltageLow

				CALL	CheckEncoderButton
				BTFSS	EncoderButtonFlags,_ButtonTimeout
				BRA	MainMenuCodeCreation01a
; exit on long press
				CALL	ClearEncoderButtonCounter
				BCF	EncoderButtonFlags,_ButtonTimeout

				CALL	MainMenuJobStateInit
				BRA	MainMenuCodeCreation001f
MainMenuCodeCreation01a:
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuCodeCreation01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeCreation01c		; next
; increment value on short press
				CALL	IncTKP_Value
				CALL	CalculateKey
				CALL	ClearScreen
				CALL	DisplayTKP
				CALL	DisplayTKP_Cursor
				CALL	DisplayKey

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeCreation01c
MainMenuCodeCreation01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainMenuCodeCreation01c
MainMenuCodeCreation01c:


				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainMenuCodeCreation001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncTKP_Pointer
				CALL	CalculateKey
				CALL	ClearScreen
				CALL	DisplayTKP
				CALL	DisplayTKP_Cursor
				CALL	DisplayKey
				
;				CALL	MainMenuJobStateInit
				BRA	MainMenuCodeCreation001f
MainMenuCodeCreation001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainMenuCodeCreation001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecTKP_Pointer
				CALL	CalculateKey
				CALL	ClearScreen
				CALL	DisplayTKP
				CALL	DisplayTKP_Cursor
				CALL	DisplayKey

;				CALL	MainMenuSettingsStateInit
				BRA	MainMenuCodeCreation001f
MainMenuCodeCreation001f:
				RETURN
;--------------------------------------------------------------------
MainMenuCodeEntryInit:
				CALL	ClearCodeData
; read currentKeyNumber
				CALL	ReadCurrentKeyNumber

;				CALL	InitTKP
				CALL	InitKey

				CALL	ClearScreen
				CALL	DisplayEnterCodeMessage
;				CALL	DisplayTKP
;				CALL	DisplayTKP_Cursor

				CALL	DisplayKey
				CALL	DisplayKeyCursor

				MOVLW	_MainMenuCodeEntry
				CALL	SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainMenuCodeEntry:
				CALL	CheckBatteryVoltageLow

				CALL	CheckEncoderButton
				BTFSS	EncoderButtonFlags,_ButtonTimeout
				BRA	MainMenuCodeEntry01a
; exit on long press
				CALL	ClearEncoderButtonCounter
				BCF	EncoderButtonFlags,_ButtonTimeout

				CALL	MainMenuJobStateInit
				BRA	MainMenuCodeEntry001f
MainMenuCodeEntry01a:
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuCodeEntry01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeEntry01c		; next
				BSF	ButtonFlag,_NotEncoderButton

; increment value on short press
;--------------------------------------------------------------------
; special check if ">OK" (code 0x0F)
				MOVLW	0x0F
				SUBWF	KeyPointer,w
				BNZ	MME01		; skip
;	BRA	AAA ; TEST
				CALL	DecodeKey
				BNZ	MME01_Err
; code decoded successfully
; check if T>0
				MOVF	t1,w
				IORWF	t2,w
				IORWF	t3,w
				IORWF	t4,w
				BZ	MME01_Err

; check if CurrentKeyNumber==[p1p2] as BCD
				SWAPF	p1,w
				IORWF	p2,w	; we have entered key in wreg
				
				SUBWF	CurrentKeyNumber,w
				BNZ	MME01_Err
;
				CALL	CheckUpTime
				BNZ	MainMenuCodeEntry90a	;  if UpTime>Limit

; calculate (new)UpTime=MaxUpTime-[UpTime+entered value]
; SUB: MaxUpTime=MaxUpTime-UpTimeHours
				MOVF	UpTimeHoursH,w		; Process the High Byte
			 	SUBWF	MaxUpTimeH,w		;
				MOVWF	MaxUpTimeH		; Store the Result
				MOVF	UpTimeHoursL,w		; Process the Low Byte
				SUBWF	MaxUpTimeL,w		;
				MOVWF	MaxUpTimeL
				BTFSS	STATUS,C	;
				DECF	MaxUpTimeH,f	; Decrement the High Byte
				BRA	MainMenuCodeEntry90b
MainMenuCodeEntry90a:
; clear	MaxUpTime
				CLRF	MaxUpTimeH
				CLRF	MaxUpTimeL
MainMenuCodeEntry90b:
; read entered value [t1 t2 t3 t4] and convert to binary
				CLRF	BCD_H
				CLRF	BCD_L
				SWAPF	t1,w
				ANDLW	0xF0
				IORWF	BCD_H,f
				MOVF	t2,w
				ANDLW	0x0F
				IORWF	BCD_H,f
				SWAPF	t3,w
				ANDLW	0xF0
				IORWF	BCD_L,f
				MOVF	t4,w
				ANDLW	0x0F
				IORWF	BCD_L,f
				CALL	BCD2BIN
; result is BinH, BinL
; MaxUpTime+=[t1 t2 t3 t4]
; ADD: MaxUpTime=MaxUpTime+Bin
			MOVF	BinH,w		; Process the High Byte
		 	ADDWF	MaxUpTimeH,w		;
			MOVWF	MaxUpTimeH		; Store the Result
			MOVF	BinL,w		; Process the Low Byte
			ADDWF	MaxUpTimeL,w		;
			MOVWF	MaxUpTimeL
			BTFSC	STATUS,C	;
			INCF	MaxUpTimeH,f	; Increment the High Byte

				CALL	WriteMaxUpTime

; in: UpTimeHoursH,UpTimeHoursL,UpTimeMinutes,UpTimeSeconds
; init with UpTime=0000
				CLRF	UpTimeHoursH
				CLRF	UpTimeHoursL
				CLRF	UpTimeMinutes
				CLRF	UpTimeSeconds
				CALL	WriteUpTime

				CALL	IncCurrentKeyNumber
;AAA:
				CALL	ClearScreen
				CALL	DisplayCodeEnteredMessage
				CALL	DisplayT
;				CALL	DisplayTKP
;				CALL	DisplayKey
;				CALL	DisplayKeyCursor
				
;				BCF	EncoderButtonFlags,_ButtonCurrentlyPressed
				MOVLW	_MainMenuCodeEntered
				CALL	SetMainProcessState
				BRA	MainMenuCodeEntry001f
;				BRA	MME02
MME01_Err:
; decoding failure
				CALL	ClearScreen
				CALL	DisplayEnterCodeMessage
;				CALL	DisplayT_Error
;				CALL	DisplayTKP
				CALL	DisplayKey
				CALL	DisplayKeyCursor
				BRA	MME01
MME01:
; Decoding ">OK" finished
;--------------------------------------------------------------------
				CALL	IncKeyValue
				CALL	ClearScreen
				CALL	DisplayEnterCodeMessage
;				CALL	DisplayTKP
				CALL	DisplayKey
				CALL	DisplayKeyCursor
MME02:

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeEntry01c
MainMenuCodeEntry01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainMenuCodeEntry01c
MainMenuCodeEntry01c:


				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainMenuCodeEntry001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncKeyPointer
				CALL	ClearScreen
				CALL	DisplayEnterCodeMessage
;				CALL	DisplayTKP
				CALL	DisplayKey
				CALL	DisplayKeyCursor
				
;				CALL	MainMenuJobStateInit
				BRA	MainMenuCodeEntry001f
MainMenuCodeEntry001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainMenuCodeEntry001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecKeyPointer
				CALL	ClearScreen
				CALL	DisplayEnterCodeMessage
;				CALL	DisplayTKP
				CALL	DisplayKey
				CALL	DisplayKeyCursor

;				CALL	MainMenuSettingsStateInit
				BRA	MainMenuCodeEntry001f
MainMenuCodeEntry001f:
				RETURN

;--------------------------------------------------------------------
MainMenuCodeEntered:
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuCodeEntered01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeEntered01c		; next
; 
				CALL	MainMenuJobStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeEntered01c
MainMenuCodeEntered01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainMenuCodeEntered01c
MainMenuCodeEntered01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainMenuCodeEntered001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	MainMenuJobStateInit
				BRA	MainMenuCodeEntered001f
MainMenuCodeEntered001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainMenuCodeEntered001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	MainMenuJobStateInit
;				BRA	MainMenuCodeEntered001f
MainMenuCodeEntered001f:
				RETURN

;--------------------------------------------------------------------
; in:MaxUpTimeH, MaxUpTimeL
WriteMaxUpTime:
	                        MOVLW   HIGH    _EEi_MaxUpTime
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MaxUpTime
	                        MOVWF   iEE_AddressL
				MOVF	MaxUpTimeH,w
	                        CALL    IntEE_Write	; HIGH
				CALL	IncIntEE_Address
				MOVF	MaxUpTimeL,w
	                        CALL    IntEE_Write	; LOW
				RETURN

;--------------------------------------------------------------------
DisplayEnterCodeMessage:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'E'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
; code number
				MOVLW	'#'
				CALL	PutCharToLCD

				MOVF	CurrentKeyNumber,w
				CALL	DisplayHexValue

				RETURN

;--------------------------------------------------------------------
MainMenuCodeState:
				CALL	CheckBatteryVoltageLow

				CALL	CheckStartStopButton
; check button
				BTFSS	StartStopButtonFlags,_ButtonTimeout
				BRA	MainMenuCodeStateL02
; check flag (first entry)
				CALL	ClearStartStopButtonCounter
				BCF	StartStopButtonFlags,_ButtonTimeout

; remove in final release
#if USER_DEVICE

; nothing
#else
				CALL	MainMenuCodeCreationInit
#endif
				BRA	MainMenuCodeState001f
MainMenuCodeStateL02:

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonTimeout
				BRA	MainMenuCodeState01a

				CALL	ClearEncoderButtonCounter
				BCF	EncoderButtonFlags,_ButtonTimeout

				CALL	MainMenuCodeEntryInit
				BRA	MainMenuCodeState001f

MainMenuCodeState01a:
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainMenuCodeState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeState01c		; next
; 
;				CALL	MainMenuCodeCreationInit
;				CALL	SelectProfileNumberStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	MainMenuCodeState01c
MainMenuCodeState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	MainMenuCodeState01c
MainMenuCodeState01c:


				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainMenuCodeState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	MainMenuJobStateInit
				BRA	MainMenuCodeState001f
MainMenuCodeState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainMenuCodeState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	MainMenuSettingsStateInit
;				BRA	MainMenuCodeState001f
MainMenuCodeState001f:
				RETURN

#endif 	;CODE_SUPPORT

;--------------------------------------------------------------------
ProfileParametersDisplay:
				MOVLW	D'15'
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue

				MOVLW	0x9
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	DisplayCurrentProfileNumber
	
				MOVLW	D'9'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	DisplayCurrentProfileFrequency

				MOVLW	D'16'
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayCurrentProfileAmpl

				MOVLW	D'14'
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplaySignalLevel
; 
				CALL	DisplayRealTime
				RETURN

;--------------------------------------------------------------------
JobProfileStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayJobMenuMessage
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

		CALL	DisplayProfileMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayStartMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

			CALL	ProfileParametersDisplay

				MOVLW	_JobProfileState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
JobProfileState:
				CALL	CheckBatteryVoltageLow
				CALL	RTC_Check		; read real time
; verify if seconds changed
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	JobProfileStateS01
				BCF	RTC_Flags,_TimeUpdated
; verify if seconds changed
				MOVF	RTC_Seconds,w
				SUBWF	RTC_SecondsPrev,w
				BZ	JobProfileStateS01
				MOVF	RTC_Seconds,w
				MOVWF	RTC_SecondsPrev

; 
				CALL	DisplayRealTime

				BRA	JobProfileStateS01
JobProfileStateS01:

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	JobProfileState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	JobProfileState01c		; next
; 
				CALL	SelectProfileNumberStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	JobProfileState01c
JobProfileState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	JobProfileState01c
JobProfileState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	JobProfileState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	JobStartStateInit
				BRA	JobProfileState001f
JobProfileState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	JobProfileState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	JobExitStateInit
;				BRA	JobProfileState001f
JobProfileState001f:
				RETURN

;--------------------------------------------------------------------
JobStartStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayJobMenuMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayProfileMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayStartMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

			CALL	ProfileParametersDisplay

				MOVLW	_JobStartState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
JobStartState:
				CALL	CheckBatteryVoltageLow
				CALL	RTC_Check		; read real time
; verify if seconds changed
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	JobStartStateS01
				BCF	RTC_Flags,_TimeUpdated
; verify if seconds changed
				MOVF	RTC_Seconds,w
				SUBWF	RTC_SecondsPrev,w
				BZ	JobStartStateS01
				MOVF	RTC_Seconds,w
				MOVWF	RTC_SecondsPrev

; 
				CALL	DisplayRealTime

				BRA	JobStartStateS01
JobStartStateS01:

				CALL	CheckStartStopButton
; check button
				BTFSS	StartStopButtonFlags,_ButtonCurrentlyPressed
				BRA	JobStartStateL02
; check flag (first entry)
				BTFSC	ButtonFlag,_StartStopButton
				BRA	JobStartStateL02c		; next
; 

				CALL	ProcessingStateInit

				BSF	ButtonFlag,_StartStopButton
				BRA	JobStartState001f
JobStartStateL02:
; button not pressed
				BCF	ButtonFlag,_StartStopButton
;				BRA	JobStartStateL02c
JobStartStateL02c:

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	JobStartStateL01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	JobStartStateL01c		; next
; 

				CALL	ProcessingStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	JobStartState001f
JobStartStateL01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	JobStartStateL01c
JobStartStateL01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	JobStartState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	JobExitStateInit
				BRA	JobStartState001f
JobStartState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	JobStartState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	JobProfileStateInit
;				BRA	JobStartState001f
JobStartState001f:
				RETURN

;--------------------------------------------------------------------
JobExitStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayJobMenuMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayProfileMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayStartMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayExitMessage

				MOVLW	_JobExitState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
JobExitState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	JobExitStateL01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	JobExitStateL01c		; next
; 

				CALL	MainMenuJobStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	JobExitState001f
JobExitStateL01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	JobExitStateL01c
JobExitStateL01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	JobExitState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	JobProfileStateInit
				BRA	JobExitState001f
JobExitState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	JobExitState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	JobStartStateInit
;				BRA	JobExitState001f
JobExitState001f:
				RETURN

;--------------------------------------------------------------------
ProcessingStateInit:
				CALL	SetStatusLED_To_Ready
				BCF	Flag,_ShowUpTime
; prepare variables

				MOVF	CurrentProfileMinutes,w
				MOVWF	MinutesCountdown
				MOVF	CurrentProfileSeconds,w
				MOVWF	SecondsCountdown

				BCF	RTC_Flags,_TimeUpdated
				CALL	RTC_Check		; read real time
				MOVF	RTC_Seconds,w
				MOVWF	RTC_SecondsPrev

				BTFSS	Flag,_ShowUpTime
				CALL	ProcessingStateDisplN
#if CODE_SUPPORT
				BTFSC	Flag,_ShowUpTime
				CALL	ProcessingStateDisplU
#endif ;CODE_SUPPORT

; load frequency values
				MOVF	CurrentProfileFrequencyH,w
				MOVWF	FreqNumberH
				MOVF	CurrentProfileFrequencyL,w
				MOVWF	FreqNumberL
				CALL	GetFreqTmrValue
; update amplitude
				MOVF	CurrentProfileAmplitude,w
				MOVWF	SignalLevel
				CALL	UpdateLevel
; start generator
				CALL	SIN_GetCurrentDataInit
				CALL	StartTMR0
; enable amplifier
				CALL	EnableAmplifier

; 
#if CODE_SUPPORT
				CALL	UpTimeCountInit
#endif ;CODE_SUPPORT
				CALL	ProcessingStateDisplN

				MOVLW	_ProcessingState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ReadRTC_Seconds:
				MOVLW	0x00
				MOVWF	EE_ADDR				; seconds
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w
				MOVWF	RTC_Seconds
				RETURN

;--------------------------------------------------------------------
ProcessingState:
				CALL	CheckBatteryVoltageLow
				MOVF	MinutesCountdown,w
				IORWF	SecondsCountdown,w
				BZ	ProcessingStateFin	; finished (time is out)

				CALL	RTC_Check		; read real time
; verify if seconds changed
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	ProcessingStateS01
				BCF	RTC_Flags,_TimeUpdated
; verify if seconds changed
				MOVF	RTC_Seconds,w
				SUBWF	RTC_SecondsPrev,w
				BZ	ProcessingStateS01
				MOVF	RTC_Seconds,w
				MOVWF	RTC_SecondsPrev

; update countdown value and check
				CALL	DecCountdown


				BTFSS	Flag,_ShowUpTime
				CALL	ProcessingStateDisplN
#if CODE_SUPPORT
				BTFSC	Flag,_ShowUpTime
				CALL	ProcessingStateDisplU
#endif ;CODE_SUPPORT

#if CODE_SUPPORT
; Increment UpTimeCounter(in RAM)
				CALL	CheckUpTime
				BNZ	ProcessingStateFin	; finished if UpTime>Limit
				CALL	IncUpTimeCounter
#endif ;CODE_SUPPORT

				BRA	ProcessingStateS01
ProcessingStateS01:
;--------------------------------------------------------------------

				CALL	CheckStartStopButton
; check button
				BTFSS	StartStopButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessingStateL02
; check flag (first entry)
				BTFSC	ButtonFlag,_StartStopButton
				BRA	ProcessingStateL02c		; next
; 
				BSF	ButtonFlag,_StartStopButton
				BRA	ProcessingStateFin
;				BRA	ProcessingState001f
ProcessingStateL02:
; button not pressed
				BCF	ButtonFlag,_StartStopButton
;				BRA	ProcessingStateL02c
ProcessingStateL02c:
;--------------------------------------------------------------------
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessingState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProcessingState01c		; next
; 
				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProcessingStateFin
;				BRA	ProcessingState01c
ProcessingState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProcessingState01c
ProcessingState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProcessingState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
#if CODE_SUPPORT
				BSF	Flag,_ShowUpTime
				CALL	ProcessingStateDisplU
#endif ;CODE_SUPPORT
				BRA	ProcessingState001d
ProcessingState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProcessingState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				BCF	Flag,_ShowUpTime
				CALL	ProcessingStateDisplN
				BRA	ProcessingState001d
ProcessingStateFin:
				CALL	ProcessingStoppingStateInit	; ProcessingFinishedStateInit
				BRA	ProcessingStateRet

ProcessingState001d:
ProcessingState001f:

ProcessingStateRet:
				RETURN

;--------------------------------------------------------------------
ProcessingStateDisplN:
; upper (first) line
				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayProcessingMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD
;
				MOVLW	D'15'
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
; fourth line
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayStopMessage

				MOVLW	' '
				CALL	PutCharToLCD

				CALL	DisplayRealTime
; second line

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayProfileMessage
	
			MOVLW	' '
				CALL	PutCharToLCD

		CALL	DisplayCurrentProfileNumber

				MOVLW	0x7
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	' '
				CALL	PutCharToLCD
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
;
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	MinutesCountdown,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	SecondsCountdown,w
				CALL	DisplayHexValue

				MOVLW	D'14'
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplaySignalLevel
; 
				RETURN

#if CODE_SUPPORT
;--------------------------------------------------------------------
; Display UpTime
ProcessingStateDisplU:
; upper (first) line
				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayProcessingMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD
;
				MOVLW	D'15'
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	CurrentProfileMinutes,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	CurrentProfileSeconds,w
				CALL	DisplayHexValue
; fourth line
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayStopMessage

				MOVLW	' '
				CALL	PutCharToLCD

				CALL	DisplayRealTime
; second line

			CALL	DisplayUpTime

#if 0
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayProfileMessage
	
			MOVLW	'0'
				CALL	PutCharToLCD

		CALL	DisplayCurrentProfileNumber

				MOVLW	' '
				CALL	PutCharToLCD

				MOVLW	0x7
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	' '
				CALL	PutCharToLCD
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
;
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	MinutesCountdown,w
				CALL	DisplayHexValue
				MOVLW	':'
				CALL	PutCharToLCD
				MOVF	SecondsCountdown,w
				CALL	DisplayHexValue

				MOVLW	D'14'
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplaySignalLevel
#endif
; 
				RETURN
#endif ;CODE_SUPPORT

;--------------------------------------------------------------------
ProcessingStoppingStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen
; stop generator
				CALL	StopTMR0
				CALL	SIN_GetCurrentData
				MOVWF	SignalLevel

; set amplitude to zero from current value

				MOVLW	_ProcessingStoppingState
				CALL	SetMainProcessState

				RETURN

;--------------------------------------------------------------------
ProcessingStoppingState:
; these routines are used as a delay
				CALL	CheckStartStopButton
				CALL	CheckEncoderButton

				MOVF	SignalLevel,w
				BZ	ProcessingStoppingState001q	; finished if zero amplitude

				DECF	SignalLevel,f
				MOVF	SignalLevel,w
				CALL	UpdateDAC

				BRA	ProcessingStoppingState001f
ProcessingStoppingState001f:
				RETURN
ProcessingStoppingState001q:
				CALL	WriteUpTime
				CALL	ProcessingFinishedStateInit
				RETURN

;--------------------------------------------------------------------
DisplayRealTime:

				MOVLW	D'12'
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY
				CALL	DisplayRTC_HHMMSS		; in: RTC_Hours, RTC_Minutes, RTC_Seconds
				RETURN

;--------------------------------------------------------------------
ProcessingFinishedStateInit:
				CALL	CheckBatteryVoltageLow
				CALL	SetStatusLED_To_Ready

; first line
				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	DisplayFinishedMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

#if 0
; second line
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayProfileMessage
				MOVLW	' '
				CALL	PutCharToLCD

		CALL	DisplayCurrentProfileNumber

; third line
				MOVLW	0x7
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	' '
				CALL	PutCharToLCD
				CALL	DisplayCurrentProfileFrequency
				MOVLW	' '
				CALL	PutCharToLCD
				MOVF	CurrentProfileAmplitude,w
				CALL	DisplayCurrentProfileAmpl
#endif
; second and third line
#if CODE_SUPPORT
		CALL	DisplayUpTime
#endif ;CODE_SUPPORT

; fourth line
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayNextMessage

				MOVLW	' '
				CALL	PutCharToLCD


; set amplitude to zero
				CLRF	SignalLevel
				CALL	UpdateLevel
; disable amplifier
				CALL	DisableAmplifier
#if 0
; stop generator
				CALL	StopTMR0
#endif
				MOVLW	_ProcessingFinishedState
				CALL	SetMainProcessState

				RETURN

;--------------------------------------------------------------------
ProcessingFinishedState:
				CALL	CheckBatteryVoltageLow
				CALL	RTC_Check		; read real time
; verify if seconds changed
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	ProcessingFinishedStateS01
				BCF	RTC_Flags,_TimeUpdated
; verify if seconds changed
				MOVF	RTC_Seconds,w
				SUBWF	RTC_SecondsPrev,w
				BZ	ProcessingFinishedStateS01
				MOVF	RTC_Seconds,w
				MOVWF	RTC_SecondsPrev

; 
				CALL	DisplayRealTime

				BRA	ProcessingFinishedStateS01
ProcessingFinishedStateS01:

				CALL	CheckStartStopButton
; check button
				BTFSS	StartStopButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessingFinishedState02
; check flag (first entry)
				BTFSC	ButtonFlag,_StartStopButton
				BRA	ProcessingFinishedState02c		; next
; 
				CALL	ProcessingFinishedBeepStateInit

				BSF	ButtonFlag,_StartStopButton
				BRA	ProcessingFinishedState02c
ProcessingFinishedState02:
; button not pressed
				BCF	ButtonFlag,_StartStopButton
;				BRA	ProcessingFinishedState02c
ProcessingFinishedState02c:

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessingFinishedState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProcessingFinishedState01c		; next
; 
				CALL	ProcessingFinishedBeepStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProcessingFinishedState01c
ProcessingFinishedState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProcessingFinishedState01c
ProcessingFinishedState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProcessingFinishedState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
; do nothing
				BRA	ProcessingFinishedState001f
ProcessingFinishedState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProcessingFinishedState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
; do nothing
				BRA	ProcessingFinishedState001f
ProcessingFinishedState001f:
				RETURN

;--------------------------------------------------------------------
ProcessingFinishedBeepStateInit:
				CALL	AlarmSoundOn
				CALL	SetFinishedBeepTimeout
				CALL	ClearElapsedTime

				MOVLW	_ProcessingFinishedBeepState
				CALL	SetMainProcessState
				
				RETURN
;--------------------------------------------------------------------
ProcessingFinishedBeepState:
				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	ProcessingFinishedBeepStateFin
				CALL	AlarmSoundOff

				CALL	JobStartStateInit
ProcessingFinishedBeepStateFin:
				RETURN

;--------------------------------------------------------------------
SelectProfileNumberStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	SelectProfileMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

; Display profile number
		CALL	DisplayCurrentProfileNumber
; Display profile data
				CALL	ProfileSettingsNumberStateDspl

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

				MOVLW	_SelectProfileNumberState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
SelectProfileNumberState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	SelectProfileNumberState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	SelectProfileNumberState01c		; next
; 
				CALL	SelectProfileNumberExitStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	SelectProfileNumberState01c
SelectProfileNumberState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	SelectProfileNumberState01c
SelectProfileNumberState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	SelectProfileNumberState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncCurrentProfileNumber
				BRA	SelectProfileNumberState001d
SelectProfileNumberState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	SelectProfileNumberState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecCurrentProfileNumber
				BRA	SelectProfileNumberState001d
SelectProfileNumberState001d:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD
; Display profile number
		CALL	DisplayCurrentProfileNumber
; Display profile data

				CALL	ProfileSettingsNumberStateDspl

				BRA	SelectProfileNumberState001f
SelectProfileNumberState001f:

				RETURN

;--------------------------------------------------------------------
SelectProfileNumberExitStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

			CALL	SelectProfileMessage

				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	DisplayCurrentProfileNumber

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD

			CALL	DisplayExitMessage

				MOVLW	_SelectProfileNumberExitState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
SelectProfileNumberExitState:
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	SelectProfileNumberExitState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	SelectProfileNumberExitState01c		; next
; 
				CALL	MainMenuSettingsStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	SelectProfileNumberExitState01c
SelectProfileNumberExitState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	SelectProfileNumberExitState01c
SelectProfileNumberExitState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	SelectProfileNumberExitState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	SelectProfileNumberStateInit
				BRA	SelectProfileNumberExitState001f
SelectProfileNumberExitState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	SelectProfileNumberExitState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	SelectProfileNumberStateInit
				BRA	SelectProfileNumberExitState001f
SelectProfileNumberExitState001f:

				RETURN

;--------------------------------------------------------------------
ProfileModificationStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ParametersModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD  
			CALL	ModifyProfileMessage
; 
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	AdjustRTC_Message

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	LanguageSelectionMessage

				MOVLW	_ProfileModificationState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileModificationState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileModificationState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileModificationState01c		; next
; 
				CALL	ProfileSettingsNumberStateInit 
				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileModificationState001f
ProfileModificationState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileModificationState01c
ProfileModificationState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileModificationState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	AdjustRTC_StateInit
				BRA	ProfileModificationState001f
ProfileModificationState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileModificationState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	ProfileModificationExitStateInit
				BRA	ProfileModificationState001f
ProfileModificationState001f:

				RETURN

;--------------------------------------------------------------------
AdjustRTC_StateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ParametersModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ModifyProfileMessage
 
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD  

			CALL	AdjustRTC_Message

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	LanguageSelectionMessage

				MOVLW	_AdjustRTC_State
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
AdjustRTC_State:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	AdjustRTC_State01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_State01c		; next
; 
				CALL	AdjustRTC_HoursStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_State001f
AdjustRTC_State01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	AdjustRTC_State01c
AdjustRTC_State01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	AdjustRTC_State001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	LanguageSelectionStateInit
				BRA	AdjustRTC_State001f
AdjustRTC_State001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	AdjustRTC_State001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	ProfileModificationStateInit
				BRA	AdjustRTC_State001f
AdjustRTC_State001f:

				RETURN

;--------------------------------------------------------------------
LanguageSelectionStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ParametersModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

;			CALL	ModifyProfileMessage
			CALL	AdjustRTC_Message
 
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD  

			CALL	LanguageSelectionMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayExitMessage

				MOVLW	_LanguageSelectionState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
LanguageSelectionState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	LanguageSelectionState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	LanguageSelectionState01c		; next
; 
				CALL	LanguageCorrectionStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	LanguageSelectionState001f
LanguageSelectionState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	LanguageSelectionState01c
LanguageSelectionState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	LanguageSelectionState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	ProfileModificationExitStateInit
				BRA	LanguageSelectionState001f
LanguageSelectionState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	LanguageSelectionState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	AdjustRTC_StateInit
				BRA	LanguageSelectionState001f
LanguageSelectionState001f:

				RETURN

;--------------------------------------------------------------------
LanguageCorrectionStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	LanguageSelectionMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD  

			CALL	DisplayCurrentLanguage

				MOVLW	_LanguageCorrectionState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
LanguageCorrectionState:
				CALL	CheckBatteryVoltageLow
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	LanguageCorrectionState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	LanguageCorrectionState01c		; next
; 
				CALL	LanguageSelectionStateInit
				BSF	ButtonFlag,_NotEncoderButton
				BRA	LanguageCorrectionState001f
LanguageCorrectionState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	LanguageCorrectionState01c
LanguageCorrectionState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	LanguageCorrectionState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	ChangeLanguage
				CALL	LanguageCorrectionStateInit
				BRA	LanguageCorrectionState001f
LanguageCorrectionState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	LanguageCorrectionState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	ChangeLanguage
				CALL	LanguageCorrectionStateInit
				BRA	LanguageCorrectionState001f
LanguageCorrectionState001f:

				RETURN

;--------------------------------------------------------------------
DisplayCurrentLanguage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BNZ	DisplayCurrentLanguageENG
; RUS
				MOVLW	'R'
				CALL	PutCharToLCD  
				MOVLW	'U'
				CALL	PutCharToLCD  
				MOVLW	'S'
				CALL	PutCharToLCD  
				BRA	DisplayCurrentLanguageRet
DisplayCurrentLanguageENG:
; ENG
				MOVLW	'E'
				CALL	PutCharToLCD  
				MOVLW	'N'
				CALL	PutCharToLCD  
				MOVLW	'G'
				CALL	PutCharToLCD  
				BRA	DisplayCurrentLanguageRet
DisplayCurrentLanguageRet:
				RETURN

;--------------------------------------------------------------------
ChangeLanguage:
				CALL	ReadLanguageFromEE
				XORLW	0xFF
				CALL	WriteLanguageToEE
				RETURN

;--------------------------------------------------------------------
ProfileModificationExitStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	ParametersModificationMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

		CALL	AdjustRTC_Message
; 
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	LanguageSelectionMessage

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD  
				CALL	DisplayExitMessage

				MOVLW	_ProfileModificationExitState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
ProfileModificationExitState:
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	ProfileModificationExitState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	ProfileModificationExitState01c		; next
; 
				CALL	MainMenuSettingsStateInit
				BSF	ButtonFlag,_NotEncoderButton
				BRA	ProfileModificationExitState001f
ProfileModificationExitState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	ProfileModificationExitState01c
ProfileModificationExitState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	ProfileModificationExitState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	ProfileModificationStateInit
				BRA	ProfileModificationExitState001f
ProfileModificationExitState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	ProfileModificationExitState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	LanguageSelectionStateInit
				BRA	ProfileModificationExitState001f
ProfileModificationExitState001f:

				RETURN

;--------------------------------------------------------------------
AdjustRTC_HoursStateInit:
				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	AdjustRTC_Message


				CALL	DisplayRTC_001

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY


			CALL	HHMMSS_Message

				MOVLW	_AdjustRTC_HoursState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
AdjustRTC_HoursState:
				CALL	CheckBatteryVoltageLow
				CALL	DisplayRTC_001

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	AdjustRTC_HoursState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_HoursState01c		; next
; 
				CALL	AdjustRTC_MinutesStateInit

				BSF	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_HoursState001f
AdjustRTC_HoursState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	AdjustRTC_HoursState01c
AdjustRTC_HoursState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	AdjustRTC_HoursState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncRTC_Hours
				BSF	RTC_Flags,_TimeUpdated		; force quick LCD update on value change
				BRA	AdjustRTC_HoursState001f
AdjustRTC_HoursState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	AdjustRTC_HoursState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecRTC_Hours
				BSF	RTC_Flags,_TimeUpdated		; force quick LCD update on value change
				BRA	AdjustRTC_HoursState001f
AdjustRTC_HoursState001f:

				RETURN

;--------------------------------------------------------------------
DisplayRTC_001:
				CALL	RTC_Check
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	DisplayRTC_001_Ret
				BCF	RTC_Flags,_TimeUpdated

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'>'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_HH
				MOVLW	':'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_MM
				MOVLW	':'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_SS
DisplayRTC_001_Ret:
				RETURN

;--------------------------------------------------------------------
AdjustRTC_MinutesStateInit:

				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	AdjustRTC_Message

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayRTC_002

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY


			CALL	HHMMSS_Message

				MOVLW	_AdjustRTC_MinutesState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
AdjustRTC_MinutesState:
				CALL	CheckBatteryVoltageLow
				CALL	DisplayRTC_002

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	AdjustRTC_MinutesState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_MinutesState01c		; next
; 
				CALL	AdjustRTC_SecondsStateInit		;

				BSF	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_MinutesState001f
AdjustRTC_MinutesState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	AdjustRTC_MinutesState01c
AdjustRTC_MinutesState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	AdjustRTC_MinutesState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncRTC_Minutes
				BSF	RTC_Flags,_TimeUpdated		; force quick LCD update on value change
				BRA	AdjustRTC_MinutesState001f
AdjustRTC_MinutesState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	AdjustRTC_MinutesState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecRTC_Minutes
				BSF	RTC_Flags,_TimeUpdated		; force quick LCD update on value change
				BRA	AdjustRTC_MinutesState001f
AdjustRTC_MinutesState001f:

				RETURN

;--------------------------------------------------------------------
DisplayRTC_002:
				CALL	RTC_Check
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	DisplayRTC_002_Ret
				BCF	RTC_Flags,_TimeUpdated

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	DisplayRTC_HH
				MOVLW	':'
				CALL	PutCharToLCD  
				MOVLW	'>'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_MM
				MOVLW	':'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_SS
DisplayRTC_002_Ret:
				RETURN

;--------------------------------------------------------------------
AdjustRTC_SecondsStateInit:

				CALL	SetStatusLED_To_Ready

				CALL	ClearScreen

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	AdjustRTC_Message

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

			CALL	DisplayRTC_003

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY


			CALL	HHMMSS_Message

				MOVLW	_AdjustRTC_SecondsState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
AdjustRTC_SecondsState:
				CALL	CheckBatteryVoltageLow
				CALL	DisplayRTC_003

				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	AdjustRTC_SecondsState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_SecondsState01c		; next
; 
				CALL	AdjustRTC_StateInit		;

				BSF	ButtonFlag,_NotEncoderButton
				BRA	AdjustRTC_SecondsState001f
AdjustRTC_SecondsState01:
; button not pressed
				BCF	ButtonFlag,_NotEncoderButton
;				BRA	AdjustRTC_SecondsState01c
AdjustRTC_SecondsState01c:

				CALL	CheckEncoder

				BTFSS	EncoderRotationFlags,_MovedR
				BRA	AdjustRTC_SecondsState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncRTC_Seconds
				BSF	RTC_Flags,_TimeUpdated		; force quick LCD update on value change
				BRA	AdjustRTC_SecondsState001f
AdjustRTC_SecondsState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	AdjustRTC_SecondsState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
				CALL	DecRTC_Seconds
				BSF	RTC_Flags,_TimeUpdated		; force quick LCD update on value change
				BRA	AdjustRTC_SecondsState001f
AdjustRTC_SecondsState001f:

				RETURN

;--------------------------------------------------------------------
DisplayRTC_003:
				CALL	RTC_Check
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	DisplayRTC_003_Ret
				BCF	RTC_Flags,_TimeUpdated

				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	DisplayRTC_HH
				MOVLW	':'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_MM
				MOVLW	':'
				CALL	PutCharToLCD  
				MOVLW	'>'
				CALL	PutCharToLCD  
				CALL	DisplayRTC_SS
DisplayRTC_003_Ret:
				RETURN

;--------------------------------------------------------------------
; in: CurrentProfileFrequencyH, CurrentProfileFrequencyL
DisplayCurrentProfileFrequency:
; check range (FREQ_TABLE or FREQ_TABLE1)
#if 1
; Verify if number is within first table
; Compare higher bytes
			MOVLW	HIGH FREQ_TABLE_LENGTH
			SUBWF	CurrentProfileFrequencyH,w		;W:=CurrentProfileFrequencyH-nn
			BTFSS	STATUS,Z
			GOTO	DCPF_NZ01
; Compare lower bytes
			MOVLW	LOW FREQ_TABLE_LENGTH
			SUBWF	CurrentProfileFrequencyL,w		;W:=CurrentProfileFrequencyL-nn
DCPF_NZ01:
			BTFSC	STATUS,C		;C=0 of (-) CurrentProfileFrequency<FREQ_TABLE_LENGTH
			BRA	DisplayCurrentProfileFrequency2
; TABLE1
#endif
				MOVF	CurrentProfileFrequencyH,w
				MOVWF	BinH
				MOVF	CurrentProfileFrequencyL,w
				MOVWF	BinL
				MOVLW	D'70'	;	initial frequency D'70'		; 7.0Hz
				ADDWF	BinL,f
				BNC	DisplayCurrentProfileFreqL01
				INCF	BinH,f
DisplayCurrentProfileFreqL01:
				CALL	BIN2BCD
; display Frequency
				MOVF	bcd1,w
				BNZ	DisplayCurrentProfileFreqLE	; out of range
				MOVF	bcd2,w
				ANDLW	0xF0
				BNZ	DisplayCurrentProfileFreqLE	; out of range

				MOVF	bcd2,w
				ANDLW	0x0F
; if first digit is '0' (0n.nnHz), skip leading zero (do not display it)
				BNZ	DisplayCurrentProfileFreqL01A
;				MOVLW	' '
;				CALL	PutCharToLCD				
				BRA	DisplayCurrentProfileFreqL01B

DisplayCurrentProfileFrequency2:
; check for table 2
; Verify if number is within second table
; Compare higher bytes
			MOVLW	HIGH FREQ_TABLE_TOTAL_LENGTH
			SUBWF	CurrentProfileFrequencyH,w		;W:=CurrentProfileFrequencyH-nn
			BTFSS	STATUS,Z
			GOTO	DCPF_NZ02
; Compare lower bytes
			MOVLW	LOW FREQ_TABLE_TOTAL_LENGTH
			SUBWF	CurrentProfileFrequencyL,w		;W:=CurrentProfileFrequencyL-nn
DCPF_NZ02:
			BTFSC	STATUS,C		;C=0 of (-) CurrentProfileFrequency<FREQ_TABLE_TOTAL_LENGTH
			BRA	DisplayCurrentProfileFrequency3
; 
;	MOVLW	0x02
;	MOVWF	CurrentProfileFrequencyH
;	MOVLW	0xB4
;	MOVWF	CurrentProfileFrequencyL

; in: CurrentProfileFrequencyH, CurrentProfileFrequencyL
				MOVF	CurrentProfileFrequencyH,w
				MOVWF	BinH
				MOVF	CurrentProfileFrequencyL,w
				MOVWF	BinL

; -FREQ_TABLE1_LENGTH
	MOVLW	LOW	FREQ_TABLE_LENGTH
	SUBWF	BinL,f
	MOVLW	HIGH	FREQ_TABLE_LENGTH
	SUBWFB	BinH,f
; /2
		BCF	STATUS,C
		RRCF	BinH,f
		RRCF	BinL,f

				MOVLW	D'76'	;	initial frequency D'76'		;
				ADDWF	BinL,f
				BNC	DisplayCurrentProfileFreqL02
				MOVLW	0x00
				ADDWFC	BinH,f
DisplayCurrentProfileFreqL02:
				CALL	BIN2BCD

; display Frequency
				MOVF	bcd1,w
				BNZ	DisplayCurrentProfileFreqLE	; out of range
				MOVF	bcd2,w
				ANDLW	0xF0
				BNZ	DisplayCurrentProfileFreqLE	; out of range

				MOVF	bcd2,w
				ANDLW	0x0F
; if first digit is '0' (0n.nnHz), skip leading zero (do not display it)
				BZ	DisplayCurrentProfileFreqL02Z
				CALL	DisplayHexDigit
DisplayCurrentProfileFreqL02Z:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'.'
				CALL	PutCharToLCD

				MOVLW	'0'
				BTFSC	CurrentProfileFrequencyL,0
				MOVLW	'5'
				CALL	PutCharToLCD

				MOVLW	'H'
				CALL	PutCharToLCD
				MOVLW	'z'
				CALL	PutCharToLCD
#if 0
 movf	CurrentProfileFrequencyH,w
 call DisplayHexValue
 movf	CurrentProfileFrequencyL,w
 call DisplayHexValue
#endif
				BRA	DisplayCurrentProfileFreqRet

DisplayCurrentProfileFrequency3:
; ERROR (out of range)
				MOVLW	'x'
				CALL	PutCharToLCD
				MOVLW	'x'
				CALL	PutCharToLCD
				BRA	DisplayCurrentProfileFreqRet
DisplayCurrentProfileFreqL01A:
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
DisplayCurrentProfileFreqL01B:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
;				MOVLW	' '
;				CALL	PutCharToLCD
				MOVLW	'H'
				CALL	PutCharToLCD
				MOVLW	'z'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
#if 0
 movf	CurrentProfileFrequencyH,w
 call DisplayHexValue
 movf	CurrentProfileFrequencyL,w
 call DisplayHexValue
#endif
DisplayCurrentProfileFreqRet:
				RETURN
DisplayCurrentProfileFreqLE:
				MOVLW	_FreqBCD_Error
				GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
; in: CurrentProfileAmplitude (0x00..0xFF)
DisplayCurrentProfileAmpl:
                                MOVF	CurrentProfileAmplitude,w
; /8 (range D'0'..D'32' to display)
				RRCF	WREG,w
				RRCF	WREG,w
				RRCF	WREG,w
				ANDLW	0x1F

				MOVWF	BinL
				CLRF	BinH

				CALL	BIN2BCD
				MOVLW	0x0F
				ANDWF	bcd2,w
				BZ	DisplayCurrentProfileAmpl01	; skip leading zero
				CALL	DisplayHexDigit
DisplayCurrentProfileAmpl01:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
;				MOVLW	'.'			; decimal point
;				CALL	PutCharToLCD
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
;				MOVLW	'V'			;
;				CALL	PutCharToLCD
				MOVLW	' '			;
				CALL	PutCharToLCD
				RETURN
;--------------------------------------------------------------------
; in: CurrentProfileNumber
DisplayCurrentProfileNumber:
				BCF	Flag,_SpaceRequired

                                MOVF	CurrentProfileNumber,w
				MOVWF	BinL
				CLRF	BinH

				CALL	BIN2BCD
				MOVLW	0x0F
				ANDWF	bcd2,w
				BZ	DisplayCurrentProfileNumber01	; skip leading zero
				CALL	DisplayHexDigit
				BCF	Flag,_SpaceRequired
				BRA	DisplayCurrentProfileNumber02
DisplayCurrentProfileNumber01:
				BSF	Flag,_SpaceRequired
DisplayCurrentProfileNumber02:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit

				BTFSS	Flag,_SpaceRequired
				BRA	DisplayCurrentProfileNumberRet
				MOVLW	' '			;
				CALL	PutCharToLCD
DisplayCurrentProfileNumberRet:
				RETURN

;--------------------------------------------------------------------
#if 0
; in: SignalLevel
DisplayLevelValue:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVF	SignalLevel,w
				CALL	DisplayHexValue
				MOVLW	' '
				CALL	PutCharToLCD
				RETURN
#endif
;--------------------------------------------------------------------
#if 0
; in: SignalLevel
DisplayBar:
				MOVLW	0x3
				MOVWF	LCD_X
				MOVLW	0x3
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				SWAPF	SignalLevel,w
				ANDLW	0x0F
				MOVWF	TempLevel
				SUBLW	0x0F
				MOVWF	ByteCounter

				MOVF	TempLevel,f
				BZ	DisplayBarL02
DisplayBarL01:
				MOVLW	'*'
				CALL	PutCharToLCD
				DECFSZ	TempLevel,f
				BRA	DisplayBarL01

				MOVF	ByteCounter,f
				BZ	DisplayBarL03
DisplayBarL02:
				MOVLW	'.'
				CALL	PutCharToLCD
				DECFSZ	ByteCounter,f
				BRA	DisplayBarL02
DisplayBarL03:
				

				RETURN
#endif

;--------------------------------------------------------------------
; in: MinutesCountdown, SecondsCountdown
; out: Z=1 if 00:00
DecCountdown:
				MOVF	MinutesCountdown,w
				IORWF	SecondsCountdown,w
				BZ	DecCountdownRetZ		; do nothing if 00:00

				MOVF	SecondsCountdown,w
				CALL	DecBCD
				MOVWF	SecondsCountdown
				MOVLW	0x99
				SUBWF	SecondsCountdown,w
				BNZ	DecCountdownRet

				MOVLW	0x59
				MOVWF	SecondsCountdown

				MOVF	MinutesCountdown,w
				CALL	DecBCD
				MOVWF	MinutesCountdown
				MOVLW	0x99
				SUBWF	MinutesCountdown,w
				BNZ	DecCountdownRet
; finished
				CLRF	MinutesCountdown
				CLRF	SecondsCountdown
DecCountdownRetZ:
				BSF	STATUS,Z
				RETLW	0x00
				
DecCountdownRet:
				BCF	STATUS,Z
				RETLW	0xFF

;--------------------------------------------------------------------
DisplayRTC_HHMMSS:
; in: RTC_Hours, RTC_Minutes, RTC_Seconds
				MOVF	RTC_Hours,w
				CALL	DisplayHexValue		; HOUR
				MOVLW	':'
				CALL	PutCharToLCD

				MOVF	RTC_Minutes,w
				CALL	DisplayHexValue		; MINUTES
				MOVLW	':'
				CALL	PutCharToLCD

				MOVF	RTC_Seconds,w
				CALL	DisplayHexValue		; SECONDS
				RETURN

;--------------------------------------------------------------------
DisplayRTC_HH:
; in: RTC_Hours
				MOVF	RTC_Hours,w
				CALL	DisplayHexValue		; HOUR
				RETURN
;--------------------------------------------------------------------
DisplayRTC_MM:
; in: RTC_Minutes
				MOVF	RTC_Minutes,w
				CALL	DisplayHexValue		;
				RETURN
;--------------------------------------------------------------------
DisplayRTC_SS:
; in: RTC_Seconds
				MOVF	RTC_Seconds,w
				CALL	DisplayHexValue
				RETURN

;--------------------------------------------------------------------
; out: RTC_Hours, RTC_Minutes, RTC_Seconds
; out: RTC_Flags,_TimeUpdated
;; out: RTC_Flags,_NoRTC_Battery
RTC_Check:
;				BCF	RTC_Flags,_NoRTC_Battery

				MOVF	PORTB,w
				ANDLW	1<<_PB_SQW
				MOVWF	SQW_CurrentState
				SUBWF	SQW_PrevState,w
				BZ	RTC_CheckL01                                                                                                      
; time is updated
				MOVF	SQW_CurrentState,w
				MOVWF	SQW_PrevState
; read current time
				MOVLW	0x02
				MOVWF	EE_ADDR				; hours
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w
				MOVWF	RTC_Hours

				MOVLW	0x01
				MOVWF	EE_ADDR				; minutes
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w
				MOVWF	RTC_Minutes

				MOVLW	0x00
				MOVWF	EE_ADDR				; seconds
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w
				MOVWF	RTC_Seconds

				BSF	RTC_Flags,_TimeUpdated

; time is not updated (or SQW disabled)
RTC_CheckL01:
#if 0
; special chck if HH:MM:SS=0xFF:0xFF:0xFF (when RTC battery is disconnected) - does not work well
				MOVLW	0xFF
				SUBWF	RTC_Hours,w
				BNZ	RTC_CheckRet
				MOVLW	0xFF
				SUBWF	RTC_Minutes,w
				BNZ	RTC_CheckRet
				MOVLW	0xFF
				SUBWF	RTC_Seconds,w
				BNZ	RTC_CheckRet
				BSF	RTC_Flags,_NoRTC_Battery
RTC_CheckRet:
#endif
				RETURN


;--------------------------------------------------------------------
DisplaySignalLevel:
				MOVF	VoltageH_A,w
				MOVWF	BinH
				MOVF	VoltageL_A,w
				MOVWF	BinL
#if 1
; divide by 2
				BCF  	STATUS,C
				RRCF	BinH,f
				RRCF	BinL,f
#endif
#if 0
; divide by 8
				BCF  	STATUS,C
				RRCF	BinH,f
				RRCF	BinL,f
				BCF  	STATUS,C
				RRCF	BinH,f
				RRCF	BinL,f
				BCF  	STATUS,C
				RRCF	BinH,f
				RRCF	BinL,f
#endif

				CALL	BIN2BCD
				MOVLW	0x0F
				ANDWF	bcd2,w
				BZ	DisplaySignalLevel01	; skip leading zero
				CALL	DisplayHexDigit
DisplaySignalLevel01:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'.'			; decimal point
				CALL	PutCharToLCD
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'V'			;
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

;				CALL	PutCharToLCD
;	                        MOVF    ADC_ProcessState,w
;				CALL	DisplayHexValue

;				MOVLW	':'
;				CALL	PutCharToLCD
;				MOVF	VoltageH_A,w
;				CALL	DisplayHexValue
;				MOVF	VoltageL_A,w
;				CALL	DisplayHexValue

                                RETURN

;--------------------------------------------------------------------
DisplayFrequencyValue:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x0
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'F'
				CALL	PutCharToLCD
				MOVLW	'='
				CALL	PutCharToLCD                                                                                                                                                 	

;				CALL	CursorAtHome
;				MOVF	FreqNumber,w
;				CALL	DisplayHexValue

				MOVF	FreqNumberH,w
				MOVWF	BinH
				MOVF	FreqNumberL,w
				MOVWF	BinL
;				CLRF	BinH
				MOVLW	D'70'		; 7.0Hz		;D'130'		; 13.0Hz
				ADDWF	BinL,f
				BNC	DisplayFrequencyValueL01                                                                                                                         
				INCF	BinH,f
DisplayFrequencyValueL01:
;				MOVFF	BinH,BinH1
;				MOVFF	BinL,BinL1
#if 1
;			MOVLW	'.'
;			CALL	PutCharToLCD

;			MOVF	BinH,w
;			CALL	DisplayHexValue
;			MOVF	BinL,w
;			CALL	DisplayHexValue

;			MOVLW	':'
;			CALL	PutCharToLCD

				CALL	BIN2BCD
; display Frequency
				MOVF	bcd1,w
				BNZ	DisplayFrequencyValueL02	; out of range
				MOVF	bcd2,w
				ANDLW	0xF0
				BNZ	DisplayFrequencyValueL02	; out of range

				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'H'
				CALL	PutCharToLCD
				MOVLW	'z'
				CALL	PutCharToLCD

#endif
#if 0
				MOVF	bcd1,w
				BNZ	DisplayFrequencyValueL02
				MOVLW	0xF0
				ANDWF	bcd2,w
				BNZ	DisplayFrequencyValueL02
				                                                                 
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd3,w
				CALL	DisplayHexValue
#endif
;				MOVF	FreqTmrValueH,w
;				CALL	DisplayHexValue
;				MOVF	FreqTmrValueL,w
;				CALL	DisplayHexValue

				RETURN
DisplayFrequencyValueL02:
				MOVLW	_FreqBCD_Error
				GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
IncCurrentProfileNumber:
				INCF	CurrentProfileNumber,f
				MOVLW	_NumberOfProfiles
				SUBWF	CurrentProfileNumber,w
				BNC	IncCurrentProfileNumberL01
				DECF	CurrentProfileNumber,f
IncCurrentProfileNumberL01:
				CALL	ReadCurrentProfileValues
				RETURN
;--------------------------------------------------------------------
DecCurrentProfileNumber:
				DECF	CurrentProfileNumber,f
				MOVLW	0xFF
				SUBWF	CurrentProfileNumber,w
				BNZ	DecCurrentProfileNumberL01
				INCF	CurrentProfileNumber,f
DecCurrentProfileNumberL01:
				CALL	ReadCurrentProfileValues
				RETURN
;--------------------------------------------------------------------
; in/out: CurrentProfileFrequencyH, CurrentProfileFrequencyL
IncCurrentProfileFrequency:
; FREQ_TABLE_TOTAL_LENGTH
; check for maximum frequency number
_MaxAllowedFreqNumber		EQU	(FREQ_TABLE_TOTAL_LENGTH-1)

; Compare higher bytes
			MOVLW	HIGH _MaxAllowedFreqNumber
			SUBWF	CurrentProfileFrequencyH,w		;W:=CurrentProfileFrequencyH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVLW	LOW _MaxAllowedFreqNumber
			SUBWF	CurrentProfileFrequencyL,w		;W:=CurrentProfileFrequencyL-nn
Cmpr_notz:
			BTFSC	STATUS,C		;C=0 of (-) CurrentProfileFrequency<MaxAllowed
			BRA	IncCurrentProfileFrequencyRet
; inc
				INCF	CurrentProfileFrequencyL,f
				BTFSC	STATUS,Z
				INCF	CurrentProfileFrequencyH,f
IncCurrentProfileFrequencyRet:
				RETURN
;--------------------------------------------------------------------
; in/out: CurrentProfileFrequencyH, CurrentProfileFrequencyL
DecCurrentProfileFrequency:
; check for zero, do not decrement if 0x0000
				MOVF	CurrentProfileFrequencyH,w
				IORWF	CurrentProfileFrequencyL,w
				BZ	DecCurrentProfileFrequencyRet
; decrement
				DECF	CurrentProfileFrequencyL,f
				INCF	CurrentProfileFrequencyL,w
				BTFSC	STATUS,Z
				DECF	CurrentProfileFrequencyH,f
DecCurrentProfileFrequencyRet:
				RETURN
;--------------------------------------------------------------------
IncCurrentProfileAmplitude:
; range d'0'..'d'32' (bits 7..3)
; if maximum (0xFF) then do nothnig
				INCF	CurrentProfileAmplitude,w
				BZ	IncCurrentProfileAmplitudeRet

				MOVF	CurrentProfileAmplitude,w
				RRCF	WREG,w
				RRCF	WREG,w
				RRCF	WREG,w
				INCF	WREG,w
				RLCF	WREG,w
				RLCF	WREG,w
				RLCF	WREG,w
				ANDLW	0xF8
				MOVWF	CurrentProfileAmplitude
				MOVLW	0xF8
				ANDWF	CurrentProfileAmplitude,w
				SUBLW	0xF8
				BNZ	IncCurrentProfileAmplitudeRet
				MOVLW	0x07	; 0xFF as the result
				IORWF	CurrentProfileAmplitude,f
				BRA	IncCurrentProfileAmplitudeRet
IncCurrentProfileAmplitudeRet:
				RETURN
;--------------------------------------------------------------------
DecCurrentProfileAmplitude:
; if minimum (0x00) then do nothnig
				MOVF	CurrentProfileAmplitude,w
				BZ	DecCurrentProfileAmplitudeRet

				MOVF	CurrentProfileAmplitude,w
				RRCF	WREG,w
				RRCF	WREG,w
				RRCF	WREG,w
				DECF	WREG,w
				RLCF	WREG,w
				RLCF	WREG,w
				RLCF	WREG,w
				ANDLW	0xF8
				MOVWF	CurrentProfileAmplitude
DecCurrentProfileAmplitudeRet:
				RETURN
;--------------------------------------------------------------------
; BCD
IncCurrentProfileMinutes:
				MOVF	CurrentProfileMinutes,w
				CALL	IncBCD
				MOVWF	CurrentProfileMinutes
				MOVLW	0x98				; max. 98 min
				SUBWF	CurrentProfileMinutes,w
				BNC	IncCurrentProfileMinutesL01
				MOVF	CurrentProfileMinutes,w
				CALL	DecBCD
				MOVWF	CurrentProfileMinutes
IncCurrentProfileMinutesL01:
				RETURN
;--------------------------------------------------------------------
DecCurrentProfileMinutes:
				MOVF	CurrentProfileMinutes,w
				CALL	DecBCD
				MOVWF	CurrentProfileMinutes
				MOVLW	0x99
				SUBWF	CurrentProfileMinutes,w
				BNZ	DecCurrentProfileMinutesL01
				MOVF	CurrentProfileMinutes,w
				CALL	IncBCD
				MOVWF	CurrentProfileMinutes
DecCurrentProfileMinutesL01:
				RETURN

;--------------------------------------------------------------------
; BCD
IncCurrentProfileSeconds:
				MOVF	CurrentProfileSeconds,w
				CALL	IncBCD
				MOVWF	CurrentProfileSeconds
				MOVLW	0x60				; 0x59+1 as BCD
				SUBWF	CurrentProfileSeconds,w
				BNC	IncCurrentProfileSecondsL01
				MOVF	CurrentProfileSeconds,w
				CALL	DecBCD
				MOVWF	CurrentProfileSeconds
IncCurrentProfileSecondsL01:
				RETURN
;--------------------------------------------------------------------
DecCurrentProfileSeconds:
				MOVF	CurrentProfileSeconds,w
				CALL	DecBCD
				MOVWF	CurrentProfileSeconds
				MOVLW	0x99
				SUBWF	CurrentProfileSeconds,w
				BNZ	DecCurrentProfileSecondsL01
				MOVF	CurrentProfileSeconds,w
				CALL	IncBCD
				MOVWF	CurrentProfileSeconds
DecCurrentProfileSecondsL01:
				RETURN

;--------------------------------------------------------------------
ReadCurrentProfileValues:
				CALL	CalculateEE_Address
; Read values
				CALL	IntEE_Read
				MOVWF	CurrentProfileMinutes
				CALL	IncIntEE_Address
				CALL	IntEE_Read
				MOVWF	CurrentProfileSeconds
				CALL	IncIntEE_Address
				CALL	IntEE_Read
				MOVWF	CurrentProfileAmplitude
				CALL	IncIntEE_Address
				CALL	IntEE_Read
				MOVWF	CurrentProfileFrequencyH
				CALL	IncIntEE_Address
				CALL	IntEE_Read
				MOVWF	CurrentProfileFrequencyL
				CALL	IncIntEE_Address
				RETURN

;--------------------------------------------------------------------
; in: CurrentProfileNumber, CurrentProfileMinutes
WriteCurrentProfileMinutes:
; calculate address
				CALL	CalculateEE_Address

; Read values
				CALL	IntEE_Read
				MOVWF	temp
; verify
				SUBWF	CurrentProfileMinutes,w
				BZ	WriteCurrentProfileMinutesRet
; write modified value
				MOVF	CurrentProfileMinutes,w
				CALL	IntEE_Write
WriteCurrentProfileMinutesRet:
				RETURN

;--------------------------------------------------------------------
; in: CurrentProfileNumber, CurrentProfileSeconds
WriteCurrentProfileSeconds:
; calculate address
				CALL	CalculateEE_Address

				CALL	IncIntEE_Address	; read seconds
				CALL	IntEE_Read
				MOVWF	temp
; verify
				SUBWF	CurrentProfileSeconds,w
				BZ	WriteCurrentProfileSecondsRet
; write modified value
				MOVF	CurrentProfileSeconds,w
				CALL	IntEE_Write
WriteCurrentProfileSecondsRet:
				RETURN
;--------------------------------------------------------------------
; in: CurrentProfileNumber, CurrentProfileFrequencyH, CurrentProfileFrequencyL
WriteCurrentProfileFrequency:
; calculate address
				CALL	CalculateEE_Address
; Read values
				CALL	IncIntEE_Address	;
				CALL	IncIntEE_Address	;
				CALL	IncIntEE_Address	; read frequency
				CALL	IntEE_Read
				MOVWF	TempH
				CALL	IncIntEE_Address	; read frequency
				CALL	IntEE_Read
				MOVWF	TempL
; verify
				MOVF	TempH,w
				SUBWF	CurrentProfileFrequencyH,w
				BNZ	WCPF_WR
				MOVF	TempL,w
				SUBWF	CurrentProfileFrequencyL,w
				BNZ	WCPF_WR
; do not write to EEPROM if the same value
				BRA	WriteCurrentProfileFrequencyRet
; write modified value
WCPF_WR:
				CALL	CalculateEE_Address
; Read values
				CALL	IncIntEE_Address	;
				CALL	IncIntEE_Address	;
				CALL	IncIntEE_Address	; frequency

				MOVF	CurrentProfileFrequencyH,w
				CALL	IntEE_Write
				CALL	IncIntEE_Address	;
				MOVF	CurrentProfileFrequencyL,w
				CALL	IntEE_Write
WriteCurrentProfileFrequencyRet:
				RETURN

;--------------------------------------------------------------------
; in: CurrentProfileNumber, CurrentProfileAmplitude
WriteCurrentProfileAmplitude:
; calculate address
				CALL	CalculateEE_Address
; Read values
				CALL	IncIntEE_Address	;
				CALL	IncIntEE_Address	; read amplitude
				CALL	IntEE_Read
				MOVWF	temp
; verify
				SUBWF	CurrentProfileAmplitude,w
				BZ	WriteCurrentProfileAmplitudeRet
; write modified value
				MOVF	CurrentProfileAmplitude,w
				CALL	IntEE_Write
WriteCurrentProfileAmplitudeRet:
				RETURN
;--------------------------------------------------------------------
IncRTC_Hours:
				MOVLW	0x02
				MOVWF	EE_ADDR				; hours
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w

				CALL	IncBCD_Hours
				MOVWF	EE_DATA
				CALL	DSTIME_SAVE_BYTE

				RETURN
;--------------------------------------------------------------------
DecRTC_Hours:
				MOVLW	0x02
				MOVWF	EE_ADDR				; hours
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w

				CALL	DecBCD_Hours
				MOVWF	EE_DATA
				CALL	DSTIME_SAVE_BYTE

				RETURN
;--------------------------------------------------------------------
IncRTC_Minutes:
				MOVLW	0x01
				MOVWF	EE_ADDR				; minutes
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w

				CALL	IncBCD_Minutes
				MOVWF	EE_DATA
				CALL	DSTIME_SAVE_BYTE

				RETURN
;--------------------------------------------------------------------
DecRTC_Minutes:
				MOVLW	0x01
				MOVWF	EE_ADDR				; minutes
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w

				CALL	DecBCD_Minutes
				MOVWF	EE_DATA
				CALL	DSTIME_SAVE_BYTE

				RETURN

;--------------------------------------------------------------------
IncRTC_Seconds:
				MOVLW	0x00
				MOVWF	EE_ADDR				; seconds
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w

				CALL	IncBCD_Seconds
				MOVWF	EE_DATA
				CALL	DSTIME_SAVE_BYTE

				RETURN
;--------------------------------------------------------------------
DecRTC_Seconds:
				MOVLW	0x00
				MOVWF	EE_ADDR				; seconds
				CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w

				CALL	DecBCD_Seconds
				MOVWF	EE_DATA
				CALL	DSTIME_SAVE_BYTE

				RETURN

#if 0
;--------------------------------------------------------------------
IncFreq:
				INCF	FreqNumber,w
				SUBLW	D'251'		; was D'170'	max.allowed number
				BNC	IncFreqRet
				INCF	FreqNumber,f
				CALL	GetFreqTmrValue
IncFreqRet:
				RETURN

;--------------------------------------------------------------------
DecFreq:
				MOVF	FreqNumber,w
				BZ	DecFreqRet
				DECF	FreqNumber,f
				CALL	GetFreqTmrValue
DecFreqRet:
				RETURN
#endif

;--------------------------------------------------------------------
; in: CurrentProfileNumber
; out: iEE_AddressH, iEE_AddressL
; mod: temp
CalculateEE_Address:
				MOVF	CurrentProfileNumber,w
				ADDWF	WREG,w		; *2
				ADDWF	WREG,w		; *2
				ADDWF	CurrentProfileNumber,w
				MOVWF	temp

				MOVLW	LOW	_EEi_DataAreaBegin
				ADDWF	temp,w
				MOVWF	iEE_AddressL

				MOVLW	HIGH	_EEi_DataAreaBegin
				MOVWF	iEE_AddressH
				BTFSC	STATUS,C
				INCF	iEE_AddressH,f
				RETURN

;--------------------------------------------------------------------
CriticalErrorReboot:
CriticalErrorHalt:

				MOVWF	ErrorCode
				CALL	ClearScreen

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
				CALL	InitStartStopButton

_AlarmTiming			EQU	0x07FF
				MOVLW	HIGH _AlarmTiming
				MOVWF	ADC_CounterH
				MOVLW	LOW _AlarmTiming
				MOVWF	ADC_CounterL

				CLRF	TempCounter
				BCF	ClockFlag,_Alarm
CriticalErrorHaltLoop:
				CALL	ProcessStatusLED

				CALL	CheckEncoderButton
; check Stop button
				BTFSC	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop
				BTFSC	StartStopButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop
; check flag (first entry)
				DECF	ADC_CounterL,f
				MOVLW	0xFF
				SUBWF	ADC_CounterL,w
				BNZ	CriticalErrorHaltL01
				DECF	ADC_CounterH,f
CriticalErrorHaltL01:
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
				CALL	ProcessStatusLED
				CALL	CheckEncoderButton
; check Stop button
				BTFSC	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01
				BTFSC	StartStopButtonFlags,_ButtonCurrentlyPressed
				BRA	CriticalErrorHaltLoopStop01

				RESET

;--------------------------------------------------------------------
; in: ErrorCode
DisplayErrorCode:
				CALL	CursorAtHome
				MOVLW	'E'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD

				MOVF	ErrorCode,w
				CALL	DisplayHexValue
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
                        BCF     INTCON,GIE
                        BTFSC   INTCON,GIE
                        BRA     DisableInterrupts
; clear flag
                        BCF     Flag,_InterruptsEnabled
                        RETURN

;--------------------------------------------------------------------
EnableInterrupts:
                        BSF     INTCON,PEIE     ; enable peripheral interrupts
                        BSF     INTCON,GIE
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
SetDefaultsHard:
;	                        CALL    IntEE_Init

; write valid EEPROM signature
;	                        CALL    IntEE_Init

; write default EEPROM parameters
				CALL	InitWithDefaults
; init UpTime area
				CALL	UT_InitWithDefaults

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
PowerupDelay:
				CALL	Delay100ms
				CALL	Delay100ms
				CALL	Delay100ms
;				CALL	Delay100ms
;				CALL	Delay100ms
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



#if CODE_SUPPORT
;--------------------------------------------------------------------
DisplayCodeEnteredMessage:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayCodeEnteredMessageRUS
				INCF	WREG,w
				BZ	DisplayCodeEnteredMessageENG
; go there anyway
				BRA	DisplayCodeEnteredMessageENG
DisplayCodeEnteredMessageRUS:
	                        MOVLW   HIGH    CodeEnteredMessageRUS
        	                MOVWF   TBLPTRH
	                        MOVLW   LOW     CodeEnteredMessageRUS
	                        MOVWF   TBLPTRL
				CALL	LCD_DisplayMessage
				BRA	DisplayCodeEnteredMessageNxt
DisplayCodeEnteredMessageENG:
	                        MOVLW   HIGH    CodeEnteredMessageENG
        	                MOVWF   TBLPTRH
	                        MOVLW   LOW     CodeEnteredMessageENG
	                        MOVWF   TBLPTRL
				CALL	LCD_DisplayMessage
;				BRA	DisplayCodeEnteredMessageNxt
DisplayCodeEnteredMessageNxt:
				RETURN
#endif ;CODE_SUPPORT

;--------------------------------------------------------------------
DisplayPowerupScreen:
				CALL	ClearScreen

				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayPowerupScreenRUS
				INCF	WREG,w
				BZ	DisplayPowerupScreenENG
; go there anyway
				BRA	DisplayPowerupScreenENG
DisplayPowerupScreenRUS:
	                        MOVLW   HIGH    PowerupMessage01_RUS
        	                MOVWF   TBLPTRH
	                        MOVLW   LOW     PowerupMessage01_RUS
	                        MOVWF   TBLPTRL
				CALL	LCD_DisplayMessage
				BRA	DisplayPowerupScreenNxt
DisplayPowerupScreenENG:
	                        MOVLW   HIGH    PowerupMessage01_ENG
        	                MOVWF   TBLPTRH
	                        MOVLW   LOW     PowerupMessage01_ENG
	                        MOVWF   TBLPTRL
				CALL	LCD_DisplayMessage
;				BRA	DisplayPowerupScreenNxt
DisplayPowerupScreenNxt:
				MOVLW	0x00
				MOVWF	LCD_X
				MOVLW	0x01
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

	                        MOVLW   HIGH    PowerupMessage02
        	                MOVWF   TBLPTRH
	                        MOVLW   LOW     PowerupMessage02
	                        MOVWF   TBLPTRL
				CALL	LCD_DisplayMessage

				RETURN

;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
LCD_DisplayMessage:
;                        MOVLW   0xFF
;                        MOVWF   ByteCounter
LCD_DisplayMessage01:
                        TBLRD   *+
                        MOVF    TABLAT,w
                        BZ      LCD_DisplayMessageRet
                        CLRWDT
                        CALL    PutCharToLCD
                        BRA     LCD_DisplayMessage01
LCD_DisplayMessageRet:
                        RETURN
LCD_DisplayMessageRetErr:
;                        MOVLW   _NoEndOfDataDetected
;                        CALL    CriticalErrorReboot
                        BRA     LCD_DisplayMessageRet

;--------------------------------------------------------------------
PowerupMessageDelay:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms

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
		CALL	PutCharToLCD
		BRA	LowerBits
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutCharToLCD
LowerBits:
		MOVF	HexValue,w
DisplayHexDigit:
		ANDLW	0Fh
		SUBLW	D'10'-1
		BTFSC	STATUS,C
		BRA	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutCharToLCD
		BRA	LowerBitsL
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutCharToLCD
LowerBitsL:
		RETURN

;--------------------------------------------------------------------
PowerupMessage01_ENG:
			DB	'S','i'
			DB	'g','n'
			DB	'a','l'
			DB	' ','G'
			DB	'e','n'
			DB	'e','r'
			DB	'a','t'
			DB	'o','r'
			DB	' ',0x00

#if CODE_SUPPORT
;--------------------------------------------------------------------
CodeEnteredMessageENG:
			DB	'C','o'
			DB	'd','e'
			DB	' ','e'
			DB	'n','t'
			DB	'e','r'
			DB	'e','d'
			DB	'.',0x00

;--------------------------------------------------------------------
CodeEnteredMessageRUS:				; Koä ïðèíÿò
			DB	'K','o'
			DB	0xE3,' '	; 'ä'
			DB	0xBE,'p'	; 'ï'
			DB	0xB8,0xBD	; "èí"
			DB	0xC7,0xBF	; "ÿò"
			DB	'.',0x00	;

#endif 	;CODE_SUPPORT

;--------------------------------------------------------------------
PowerupMessage01_RUS:
			DB	0xA1,'e'	; 'ƒ'
			DB	0xBD,'e'	; '­'
			DB	'p','a'
			DB	0xBF,'o'	; 'â'
			DB	'p',' '
			DB	' ',0x00

;--------------------------------------------------------------------
PowerupMessage02:
			DB	'v','.'
			DB	VERSION_STRING01,VERSION_STRING02
			DB	VERSION_STRING03,VERSION_STRING04
			DB	VERSION_STRING05,VERSION_STRING06
			DB	VERSION_STRING07,VERSION_STRING08
			DB	VERSION_STRING09,VERSION_STRING10
			DB	0x00,0x00

;--------------------------------------------------------------------
_LevelADJ		EQU	0x10
IncLevel:
				MOVLW	_LevelADJ
				ADDWF	SignalLevel,f

				MOVLW	_LevelADJ
				BTFSC	STATUS,C
				SUBWF	SignalLevel,f
				RETURN
;--------------------------------------------------------------------
DecLevel:
				MOVLW	_LevelADJ
				SUBWF	SignalLevel,f

				MOVLW	_LevelADJ
				BTFSS	STATUS,C
				ADDWF	SignalLevel,f
				RETURN
;--------------------------------------------------------------------
; in: SignalLevel
UpdateLevel:
				CALL	SetMCP_SCL
				CALL	SetMCP_CS

				CALL	SetMCP_SDA
				CALL	ResetMCP_CS

; write command byte 0x11 ("write data to P0")
				MOVLW	0x08
				MOVWF	ByteCounter	; bit counter

				MOVLW	0x11	; command byte
				MOVWF	TempLevel
UpdateLevelL01:
				BTFSS	TempLevel,7
				CALL	ResetMCP_SDA
				BTFSC	TempLevel,7
				CALL	SetMCP_SDA
				RLCF	TempLevel,f
; latch current bit

				CALL	ResetMCP_SCL
				CALL	SetMCP_SCL
				DECFSZ	ByteCounter,f
				BRA	UpdateLevelL01
; write data byte
				MOVLW	0x08
				MOVWF	ByteCounter	; bit counter
				MOVF	SignalLevel,w
				MOVWF	TempLevel
UpdateLevelL02:
				BTFSS	TempLevel,7
				CALL	ResetMCP_SDA
				BTFSC	TempLevel,7
				CALL	SetMCP_SDA
				RLCF	TempLevel,f
; latch current bit

				CALL	ResetMCP_SCL
				CALL	SetMCP_SCL
				DECFSZ	ByteCounter,f
				BRA	UpdateLevelL02

				CALL	SetMCP_CS

				RETURN

;--------------------------------------------------------------------
ResetMCP_SDA:
				BCF	LATC,_PC_DS_SDA
				RETURN
;--------------------------------------------------------------------
SetMCP_SDA:
				BSF	LATC,_PC_DS_SDA
				RETURN

;--------------------------------------------------------------------
ResetMCP_SCL:
				BCF	LATB,_PB_MCP_SCL
				RETURN
;--------------------------------------------------------------------
SetMCP_SCL:
				BSF	LATB,_PB_MCP_SCL
				RETURN
;--------------------------------------------------------------------
ResetMCP_CS:
				BCF	LATC,_PC_MCP_CS
				RETURN
;--------------------------------------------------------------------
SetMCP_CS:
				BSF	LATC,_PC_MCP_CS
				RETURN

;--------------------------------------------------------------------
ADC_ProcessInit:
				MOVLW	_ADC_InitState
				GOTO	SetADC_ProcessState

;--------------------------------------------------------------------
_ADC_Timeout			EQU	0xFFFF
;--------------------------------------------------------------------

ADC_Process:
	                        MOVF    ADC_ProcessState,w

                                MOVLW   _NumberOfADC_ProcessStates
                                SUBWF   ADC_ProcessState,w                     ; W:=State-nn
                                BC    	ADC_BranchError                ; C=0 if (-)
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
			CLRF	LATA
			MOVLW	_Init_A
			MOVWF	TRISA

; select acquisition time and conversion clock
; used VREF- on AN2, VREF+ on AN3
;			MOVLW	(1<<ADFM)|(1<<ACQT1)|(1<<ADCS2)|(1<<ADCS0)	; Fosc/16
			MOVLW	(1<<ADFM)|(1<<ACQT1)|(1<<ADCS2)|(1<<ADCS1)	; Fosc/64
			MOVWF	ADCON2

; 
			MOVLW	(1<<PVCFG1)	; select FVR BUF2 as voltage reference; negative voltage reference to Vss
			MOVWF	ADCON1


; turn ADC on, and connect ADC to AN0
			MOVLW	(1<<ADON)
			MOVWF	ADCON0

; clear result
	            	MOVLW   0x00
	            	MOVWF   ADC_MaxH_A
	            	MOVWF   ADC_MaxL_A

			CLRF	VoltageH_A
			CLRF	VoltageL_A
;ADC_Restart:
			MOVLW	_ADC_ConnectA_State
			CALL	SetADC_ProcessState
				RETURN

;--------------------------------------------------------------------
ADC_ConnectA_State:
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
			BRA	ADC_TimeoutErrorA
			BRA	ADC_WaitA_Ret
ADC_WaitA_Fin:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			MOVF	ADRESL,w
			MOVWF	ADC_DataL
; find maximun
			MOVF	ADC_MaxH_A,w
			SUBWF	ADC_DataH,w
			BNZ	ADC_WaitA_Fin_NZ
			MOVF	ADC_MaxL_A,w
			SUBWF	ADC_DataL,w
ADC_WaitA_Fin_NZ:
			BNC	ADC_WaitA_Fin1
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

;--------------------------------------------------------------------
ADC_DoneA_State:
			DECF	ADC_IntervalCounterL,f
			MOVLW	0xFF
			SUBWF	ADC_IntervalCounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_IntervalCounterH,f
			MOVF	ADC_IntervalCounterL,w
			IORWF	ADC_IntervalCounterH,w
			BTFSS	STATUS,Z
			BRA	ADC_DoneA_Fin
; interval completed - start new measuring interval
; result is in ADC_MaxH, ADC_MaxL
;;			BSF	LED_Flags,_ADC_ResultUpdated
			MOVF	ADC_MaxH_A,w
			MOVWF	VoltageH_A
			MOVF	ADC_MaxL_A,w
			MOVWF	VoltageL_A
#if 0
; divide by 2 (result is D'0'..D'511'
			BCF	STATUS,C
			RRCF	VoltageH_A,f
			RRCF	VoltageL_A,f
#endif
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
; find maximun
			MOVF	ADC_MaxH_B,w
			SUBWF	ADC_DataH,w
			BNZ	ADC_WaitB_Fin_NZ
			MOVF	ADC_MaxL_B,w
			SUBWF	ADC_DataL,w
ADC_WaitB_Fin_NZ:
			BNC	ADC_WaitB_Fin1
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
#if 1
; divide by 2 (result is D'0'..D'511'
			BCF	STATUS,C
			RRCF	VoltageH_B,f
			RRCF	VoltageL_B,f
#endif
; got result
			MOVLW	_ADC_ConnectA_State
			CALL	SetADC_ProcessState
			BRA	ADC_DoneB_StateRet
ADC_DoneB_Fin:
; continue measuring
			MOVLW	_ADC_StartB_State
			CALL	SetADC_ProcessState
			BRA	ADC_DoneB_StateRet
;ResultRangeError:
;			MOVLW	_BCD_ResultRangeError
;			GOTO	CriticalError
ADC_DoneB_StateRet:
			RETURN

;--------------------------------------------------------------------
EnableAmplifier:
				BSF	LATA,_PA_AMP_On
				RETURN
DisableAmplifier:
				BCF	LATA,_PA_AMP_On
				RETURN
;--------------------------------------------------------------------
DisplayTestMenuString:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayTestMenuStringRUS
				INCF	WREG,w
				BZ	DisplayTestMenuStringENG
DisplayTestMenuStringENG:
				MOVLW	'T'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	DisplayTestMenuStringNxt
DisplayTestMenuStringRUS:
				MOVLW	'T'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				BRA	DisplayTestMenuStringNxt
DisplayTestMenuStringNxt:
				RETURN

;--------------------------------------------------------------------
DisplayMainMenuString:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayMainMenuStringRUS
				INCF	WREG,w
				BZ	DisplayMainMenuStringENG
DisplayMainMenuStringENG:
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	'u'
				CALL	PutCharToLCD
				BRA	DisplayMainMenuStringNxt
DisplayMainMenuStringRUS:
				MOVLW	0xA1		; 'ƒ'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xB3		; '¢'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	0xC6		; 'î'
				CALL	PutCharToLCD        
				BRA	DisplayMainMenuStringNxt
DisplayMainMenuStringNxt:
				RETURN

;--------------------------------------------------------------------
DisplayFinishedMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayFinishedMessageRUS
				INCF	WREG,w
				BZ	DisplayFinishedMessageENG
DisplayFinishedMessageENG:
				MOVLW	'F'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	'h'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				BRA	DisplayFinishedMessageNxt
DisplayFinishedMessageRUS:
				MOVLW	B'10100100'	;'‡'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	B'10110011'	; '¢'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	B'11000001'	; 'è'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	B'10111101'	; '­'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
;				BRA	DisplayFinishedMessageNxt
DisplayFinishedMessageNxt:
				RETURN

;--------------------------------------------------------------------
ProfileModificationMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	ProfileModificationMessageRUS
				INCF	WREG,w
				BZ	ProfileModificationMessageENG
ProfileModificationMessageENG:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				BRA	ProfileModificationMessageNxt
ProfileModificationMessageRUS:
				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	0xA5		; 'ˆ'
				CALL	PutCharToLCD
				MOVLW	0xB7		; '§'
				CALL	PutCharToLCD
				MOVLW	0xBC		; '¬'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE4		; 'ä'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ï'
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD
				BRA	ProfileModificationMessageNxt
ProfileModificationMessageNxt:
				RETURN
;--------------------------------------------------------------------
ProfileModificationMessage1:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	ProfileModificationMessage1RUS
				INCF	WREG,w
				BZ	ProfileModificationMessage1ENG
ProfileModificationMessage1ENG:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				BRA	ProfileModificationMessage1Nxt
ProfileModificationMessage1RUS:
				MOVLW	0xA5		; 'ˆ'
				CALL	PutCharToLCD
				MOVLW	0xB7		; '§'
				CALL	PutCharToLCD
				MOVLW	0xBC		; '¬'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE4		; 'ä'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ï'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	ProfileModificationMessage1Nxt
ProfileModificationMessage1Nxt:
				RETURN

;--------------------------------------------------------------------
DisplayExitMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayExitMessageRUS
				INCF	WREG,w
				BZ	DisplayExitMessageENG
DisplayExitMessageENG:
				MOVLW	'E'
				CALL	PutCharToLCD
				MOVLW	'x'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				BRA	DisplayExitMessageNxt
DisplayExitMessageRUS:
				MOVLW	'B'
				CALL	PutCharToLCD
				MOVLW	0xC3		; 'ë'
				CALL	PutCharToLCD
				MOVLW	'x'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE3		; '¤'
				CALL	PutCharToLCD
;				BRA	DisplayExitMessageNxt
DisplayExitMessageNxt:
				RETURN
;--------------------------------------------------------------------
DisplayStartMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayStartMessageRUS
				INCF	WREG,w
				BZ	DisplayStartMessageENG
DisplayStartMessageENG:
				MOVLW	'S'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				BRA	DisplayStartMessageNxt
DisplayStartMessageRUS:
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'y'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				BRA	DisplayStartMessageNxt
DisplayStartMessageNxt:
				RETURN
;--------------------------------------------------------------------
DisplayStopMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayStopMessageRUS
				INCF	WREG,w
				BZ	DisplayStopMessageENG
DisplayStopMessageENG:
				MOVLW	'S'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				BRA	DisplayStopMessageNxt
DisplayStopMessageRUS:
				MOVLW	'C'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xBE		; '¯'
				CALL	PutCharToLCD
				BRA	DisplayStopMessageNxt
DisplayStopMessageNxt:
				RETURN

;--------------------------------------------------------------------
DisplayProcessingMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayProcessingMessageRUS
				INCF	WREG,w
				BZ	DisplayProcessingMessageENG
DisplayProcessingMessageENG:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	'g'
				CALL	PutCharToLCD
				BRA	DisplayProcessingMessageNxt
DisplayProcessingMessageRUS:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xB2		; '¡'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xC6		; 'î'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
;				BRA	DisplayProcessingMessageNxt
DisplayProcessingMessageNxt:
				RETURN
;--------------------------------------------------------------------
DisplayProfileMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayProfileMessageRUS
				INCF	WREG,w
				BZ	DisplayProfileMessageENG
DisplayProfileMessageENG:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				BRA	DisplayProfileMessageNxt
DisplayProfileMessageRUS:
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE4		; 'ä'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	0xC4		;
				CALL	PutCharToLCD
				BRA	DisplayProfileMessageNxt
DisplayProfileMessageNxt:
				RETURN

;--------------------------------------------------------------------
DisplaySettingsMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplaySettingsMessageRUS
				INCF	WREG,w
				BZ	DisplaySettingsMessageENG
DisplaySettingsMessageENG:
				MOVLW	'S'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	'g'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				BRA	DisplaySettingsMessageNxt
DisplaySettingsMessageRUS:
				MOVLW	0xA9		; '“'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xB3		; '¢'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
;				BRA	DisplaySettingsMessageNxt
DisplaySettingsMessageNxt:
				RETURN

;--------------------------------------------------------------------
DisplayJobMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayJobMessageRUS
				INCF	WREG,w
				BZ	DisplayJobMessageENG
DisplayJobMessageENG:
				MOVLW	'J'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'b'
				CALL	PutCharToLCD
				BRA	DisplayJobMessageNxt
DisplayJobMessageRUS:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xB2		; '¡'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
;				BRA	DisplayJobMessageNxt
DisplayJobMessageNxt:
				RETURN

;--------------------------------------------------------------------
DisplayNextMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayNextMessageRUS
				INCF	WREG,w
				BZ	DisplayNextMessageENG
DisplayNextMessageENG:
				MOVLW	'N'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'x'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				BRA	DisplayNextMessageNxt
DisplayNextMessageRUS:
				MOVLW	0xE0		; '„'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
;				BRA	DisplayNextMessageNxt
DisplayNextMessageNxt:
				RETURN

;--------------------------------------------------------------------
DisplayJobMenuMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayJobMenuMessageRUS
				INCF	WREG,w
				BZ	DisplayJobMenuMessageENG
DisplayJobMenuMessageENG:
				MOVLW	'J'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'b'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	'u'
				CALL	PutCharToLCD
				BRA	DisplayJobMenuMessageNxt
DisplayJobMenuMessageRUS:
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xB2		; '¡'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xB6		; '¦'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	0xBC		; '¬'
				CALL	PutCharToLCD
;				BRA	DisplayJobMenuMessageNxt
DisplayJobMenuMessageNxt:
				RETURN
#if CODE_SUPPORT
;--------------------------------------------------------------------
DisplayCodeMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayCodeMessageRUS
				INCF	WREG,w
				BZ	DisplayCodeMessageENG
DisplayCodeMessageENG:
				MOVLW	'C'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	DisplayOffMessageNxt
DisplayCodeMessageRUS:
				MOVLW	'K'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE3		; 'ä'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
;				BRA	DisplayOffMessageNxt
DisplayCodeMessageNxt:
				RETURN
#endif 	;CODE_SUPPORT
;--------------------------------------------------------------------
DisplayOffMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayOffMessageRUS
				INCF	WREG,w
				BZ	DisplayOffMessageENG
DisplayOffMessageENG:
				MOVLW	'O'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	DisplayOffMessageNxt
DisplayOffMessageRUS:
				MOVLW	'B'
				CALL	PutCharToLCD
				MOVLW	0xC3		; 'ë'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '<'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
;				BRA	DisplayOffMessageNxt
DisplayOffMessageNxt:
				RETURN

;--------------------------------------------------------------------
SelectProfileMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	SelectProfileMessageRUS
				INCF	WREG,w
				BZ	SelectProfileMessageENG
SelectProfileMessageENG:
				MOVLW	'S'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				BRA	SelectProfileMessageNxt
SelectProfileMessageRUS:
				MOVLW	'B'
				CALL	PutCharToLCD
				MOVLW	0xC3		; 'ë'
				CALL	PutCharToLCD
				MOVLW	0xB2		; '¡'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE4		; 'ä'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ì'
				CALL	PutCharToLCD
;				BRA	SelectProfileMessageNxt
SelectProfileMessageNxt:
				RETURN
;--------------------------------------------------------------------
ParametersModificationMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	ParametersModificationMessageRUS
				INCF	WREG,w
				BZ	ParametersModificationMessageENG
ParametersModificationMessageENG:
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'y'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'm'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	ParametersModificationMessageNxt
ParametersModificationMessageRUS:
				MOVLW	'H'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xB9		; '©'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xBC		; '¬'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xB3		; '¢'
				CALL	PutCharToLCD
ParametersModificationMessageNxt:
				RETURN

;--------------------------------------------------------------------
ModifyProfileMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	ModifyProfileMessageRUS
				INCF	WREG,w
				BZ	ModifyProfileMessageENG
ModifyProfileMessageENG:
				MOVLW	'M'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'y'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'f'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	ModifyProfileMessageNxt
ModifyProfileMessageRUS:
				MOVLW	0xA5		; 'ˆ'
				CALL	PutCharToLCD
				MOVLW	0xB7		; '§'
				CALL	PutCharToLCD
				MOVLW	0xBC		; '¬'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xA8		; ''
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xE4		; 'ä'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	0xBB		; '«'
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ï'
				CALL	PutCharToLCD
				BRA	ModifyProfileMessageNxt
ModifyProfileMessageNxt:
				RETURN

;--------------------------------------------------------------------
AdjustRTC_Message:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	AdjustRTC_MessageRUS
				INCF	WREG,w
				BZ	AdjustRTC_MessageENG
AdjustRTC_MessageENG:
				MOVLW	'A'
				CALL	PutCharToLCD
				MOVLW	'd'
				CALL	PutCharToLCD
				MOVLW	'j'
				CALL	PutCharToLCD
				MOVLW	'u'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'C'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'k'
				CALL	PutCharToLCD
				BRA	AdjustRTC_MessageNxt
AdjustRTC_MessageRUS:
				MOVLW	'K'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	0xB8		; '¨'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xB3		; '¢'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xC0		; 'ç'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	0xB3		; '¢'
				CALL	PutCharToLCD
				BRA	AdjustRTC_MessageNxt
AdjustRTC_MessageNxt:
				RETURN

;--------------------------------------------------------------------
LanguageSelectionMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	LanguageSelectionRUS
				INCF	WREG,w
				BZ	LanguageSelectionENG
LanguageSelectionENG:
				MOVLW	'L'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				MOVLW	'g'
				CALL	PutCharToLCD
				MOVLW	'u'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'g'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'S'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'l'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'n'
				CALL	PutCharToLCD
				BRA	LanguageSelectionNxt
LanguageSelectionRUS:
				MOVLW	'B'
				CALL	PutCharToLCD
				MOVLW	0xC3		; 'ë'
				CALL	PutCharToLCD
				MOVLW	0xB2		; '¡'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ï'
				CALL	PutCharToLCD
				MOVLW	0xB7		; '§'
				CALL	PutCharToLCD
				MOVLW	0xC3		; 'ë'
				CALL	PutCharToLCD
				MOVLW	0xBA		; 'ª'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				BRA	LanguageSelectionNxt
LanguageSelectionNxt:
				RETURN

;--------------------------------------------------------------------
DisplayBatteryLowMessage:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	DisplayBatteryLowMessageRUS
				INCF	WREG,w
				BZ	DisplayBatteryLowMessageENG
DisplayBatteryLowMessageENG:
				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'B'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	'r'
				CALL	PutCharToLCD
				MOVLW	'y'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'L'
				CALL	PutCharToLCD
				MOVLW	'o'
				CALL	PutCharToLCD
				MOVLW	'w'
				CALL	PutCharToLCD
				MOVLW	'!'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD
				BRA	DisplayBatteryLowMessageNxt
DisplayBatteryLowMessageRUS:
				MOVLW	'*'
				CALL	PutCharToLCD
				MOVLW	0xA0		; ''
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xBF		; 'â'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ï'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	'P'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	0xB7		; 'í'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	0xC7		; 'ï'
				CALL	PutCharToLCD
				MOVLW	0xB6		; '¦'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	0xBD		; '­'
				CALL	PutCharToLCD
				MOVLW	'a'
				CALL	PutCharToLCD
				MOVLW	'!'
				CALL	PutCharToLCD
				MOVLW	'*'
				CALL	PutCharToLCD
				BRA	DisplayBatteryLowMessageNxt
DisplayBatteryLowMessageNxt:
				RETURN

;--------------------------------------------------------------------
HHMMSS_Message:
				CALL	ReadLanguageFromEE
				IORLW	0x00
				BZ	HHMMSS_MessageRUS
				INCF	WREG,w
				BZ	HHMMSS_MessageENG
HHMMSS_MessageENG:
				MOVLW	'h'
				CALL	PutCharToLCD
				MOVLW	'h'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	'm'
				CALL	PutCharToLCD
				MOVLW	'm'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				MOVLW	's'
				CALL	PutCharToLCD
				BRA	HHMMSS_MessageNxt
HHMMSS_MessageRUS:
				MOVLW	0xC0		; 'ç'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	0xBC		; '¬'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	'c'
				CALL	PutCharToLCD
				MOVLW	'.'
				CALL	PutCharToLCD
				BRA	HHMMSS_MessageNxt
HHMMSS_MessageNxt:
				RETURN

;--------------------------------------------------------------------
; out: W=0xFF - ENGL
; out: W=0x00 - RUS
ReadLanguageFromEE:
	                        MOVLW   HIGH    _EEi_Language
	                        MOVWF	iEE_AddressH
	                        MOVLW   LOW     _EEi_Language
	                        MOVWF	iEE_AddressL
	                        CALL    IntEE_Read
; verify
				MOVWF	temp
				IORLW	0x00
				BZ	ReadLanguageFromEE_Ret		; OK
				SUBLW	0xFF
				BZ	ReadLanguageFromEE_Ret		; OK
; set to ENGLISH
				MOVLW	0xFF
				MOVWF	EE_DATA
ReadLanguageFromEE_Ret:
				MOVF	EE_DATA,w	;
				RETURN

;--------------------------------------------------------------------
WriteLanguageToEE:
				MOVWF	EE_DATA
				IORLW	0x00
				BZ	WriteLanguageToEE_OK
				SUBLW	0xFF
				BZ	WriteLanguageToEE_OK
; set to ENGLISH
				MOVLW	0xFF
				MOVWF	EE_DATA
WriteLanguageToEE_OK:

	                        MOVLW   HIGH    _EEi_Language
	                        MOVWF	iEE_AddressH
	                        MOVLW   LOW     _EEi_Language
	                        MOVWF	iEE_AddressL
				MOVF	EE_DATA,w
	                        CALL    IntEE_Write
				RETURN

;--------------------------------------------------------------------
CheckBatteryVoltageLowInit:
				MOVLW	0xFF
				MOVWF	BatteryLowCounter
				RETURN

;--------------------------------------------------------------------
; in: VoltageH_B, VoltageL_B		; range: 0..D'511', which is 0..51.1V
_MinimumBatteryVoltage		EQU	D'201'
CheckBatteryVoltageLow:
				MOVLW	HIGH	_MinimumBatteryVoltage
				MOVWF	MinimumBatteryVoltageH
				MOVLW	LOW	_MinimumBatteryVoltage
				MOVWF	MinimumBatteryVoltageL
; Compare higher bytes
				MOVF	MinimumBatteryVoltageH,W		;
				SUBWF	VoltageH_B,w		; W:=ElapsedTimeH-nn
				BTFSS	STATUS,Z
				GOTO	CheckBatteryVoltageLowNZ
; Compare lower bytes
				MOVF	MinimumBatteryVoltageL,W		;
				SUBWF	VoltageL_B,w		; W:=ElapsedTimeL-nn
CheckBatteryVoltageLowNZ:
				BTFSC	STATUS,C		; C=0 of (-) Voltage<MinimumBatteryVoltage
				BRA	CheckBatteryVoltageLow01
; to prevent false alarms
				DECF	BatteryLowCounter,f
				BNZ	CheckBatteryVoltageLowRet
; change process status to LowBatteryAlarm
				CALL	LowBatteryAlarmStateInit
				BRA	CheckBatteryVoltageLowRet
CheckBatteryVoltageLow01:
				CALL	CheckBatteryVoltageLowInit
;				BRA	CheckBatteryVoltageLowRet
CheckBatteryVoltageLowRet:
				RETURN

;--------------------------------------------------------------------
; in: VoltageH_B, VoltageL_B		; range: 0..D'511', which is 0..51.1V
; out: Z=1 if voltage is OK
_MinimumBatteryVoltageOK	EQU	D'210'
CheckBatteryVoltageOK:
				MOVLW	HIGH	_MinimumBatteryVoltageOK
				MOVWF	MinimumBatteryVoltageH
				MOVLW	LOW	_MinimumBatteryVoltageOK
				MOVWF	MinimumBatteryVoltageL
; Compare higher bytes
				MOVF	MinimumBatteryVoltageH,W		;
				SUBWF	VoltageH_B,w		; W:=ElapsedTimeH-nn
				BTFSS	STATUS,Z
				GOTO	Cmpr_notz02
; Compare lower bytes
				MOVF	MinimumBatteryVoltageL,W		;
				SUBWF	VoltageL_B,w		; W:=ElapsedTimeL-nn
Cmpr_notz02:
				BTFSC	STATUS,C		; C=0 of (-) Voltage<MinimumBatteryVoltage
				BRA	CheckBatteryVoltageOK_01
; too low battery voltage

				BCF	STATUS,Z
				MOVLW	0xFF
				BRA	CheckBatteryVoltageOK_Ret
CheckBatteryVoltageOK_01:
				BSF	STATUS,Z
				MOVLW	0x00
				BRA	CheckBatteryVoltageOK_Ret
CheckBatteryVoltageOK_Ret:
				RETURN

#if CODE_SUPPORT
;--------------------------------------------------------------------
UpTimeCountInit:
				CALL	ReadUpTime
;				CLRF	UpTimeHoursL
;				CLRF	UpTimeHoursL
;				CLRF	UpTimeMinutes
;				CLRF	UpTimeSeconds
				RETURN
;--------------------------------------------------------------------
; + 1 second
; in/out: UpTimeMinutes, UpTimeSeconds,UpTimeHoursL, UpTimeHoursH
IncUpTimeCounter:
#if 0
; TESTING ONLY

				INCF	UpTimeHoursL,f
				BTFSC	STATUS,Z
				INCF	UpTimeHoursH,f

#endif
				INCF	UpTimeSeconds,f
				MOVLW	D'60'
				SUBWF	UpTimeSeconds,w
				BNC	UpTimeCountRet
				CLRF	UpTimeSeconds
				INCF	UpTimeMinutes,f

				INCF	UpTimeMinutes,f
				MOVLW	D'60'
				SUBWF	UpTimeMinutes,w
				BNC	UpTimeCountRet
				CLRF	UpTimeMinutes
				INCF	UpTimeHoursL,f
				BNZ	UpTimeCountRet
				INCF	UpTimeHoursH,f
UpTimeCountRet:
				RETURN

;--------------------------------------------------------------------
ClearCodeData:
				CLRF	t1
				CLRF	t2
				CLRF	t3
				CLRF	t4

				CLRF	k1
				CLRF	k2
				CLRF	k3
				CLRF	k4

				CLRF	p1
				CLRF	p2

				CLRF	d1
				CLRF	d2
				CLRF	d3
				CLRF	d4

				CLRF	cs1
				CLRF	cs2
				CLRF	cs3
				CLRF	cs4
				CLRF	cs5
				RETURN

;--------------------------------------------------------------------
DisplayUpTime:
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x1
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'U'
				CALL	PutCharToLCD
				MOVLW	'p'
				CALL	PutCharToLCD
				MOVLW	'T'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'm'
				CALL	PutCharToLCD
				MOVLW	'e'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

#if 0
; display as HEX
				MOVF	UpTimeHoursH,w
				CALL	DisplayHexValue
				MOVF	UpTimeHoursL,w
				CALL	DisplayHexValue
#else
; display as BCD
				MOVF	UpTimeHoursH,w
				MOVWF	BinH
				MOVF	UpTimeHoursL,w
				MOVWF	BinL
				CALL	BIN2BCD
; display Frequency
				MOVF	bcd1,w
				ANDLW	0xF0
				BNZ	DisplayUpTimeOutOfRange	; out of range

				MOVF	bcd1,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				SWAPF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
#endif
				MOVLW	':'
				CALL	PutCharToLCD
#if 0
; display minutes as hex
				MOVF	UpTimeMinutes,w
				CALL	DisplayHexValue
#else
				MOVF	UpTimeMinutes,w
				CALL	Bin2BCD_B
				CALL	DisplayHexValue
#endif
				MOVLW	':'
				CALL	PutCharToLCD

; $$$ convert to BCD
#if 0
; display seconds as HEX
				MOVF	UpTimeSeconds,w
				CALL	DisplayHexValue
#else
				MOVF	UpTimeSeconds,w
				CALL	Bin2BCD_B
				CALL	DisplayHexValue
#endif

; MaxUpTime
				MOVLW	0x0
				MOVWF	LCD_X
				MOVLW	0x2
				MOVWF	LCD_Y
				CALL	LCD_GotoXY

				MOVLW	'L'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	'm'
				CALL	PutCharToLCD
				MOVLW	'i'
				CALL	PutCharToLCD
				MOVLW	't'
				CALL	PutCharToLCD
				MOVLW	':'
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD
				MOVLW	' '
				CALL	PutCharToLCD

;
	                        MOVLW   HIGH    _EEi_MaxUpTime
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_MaxUpTime
	                        MOVWF   iEE_AddressL
	                        CALL    IntEE_Read	; HIGH
				MOVWF	MaxUpTimeH
				CALL	IncIntEE_Address
	                        CALL    IntEE_Read	; LOW
				MOVWF	MaxUpTimeL

#if 0
; display as HEX
				MOVF	MaxUpTimeH,w
				CALL	DisplayHexValue
				MOVF	MaxUpTimeL,w
				CALL	DisplayHexValue
#else
; display as BCD
				MOVF	MaxUpTimeH,w
				MOVWF	BinH
				MOVF	MaxUpTimeL,w
				MOVWF	BinL
				CALL	BIN2BCD
; display Frequency
				MOVF	bcd1,w
				ANDLW	0xF0
				BNZ	DisplayMaxTimeOutOfRange	; out of range

				MOVF	bcd1,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				SWAPF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd2,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	DisplayHexDigit
#endif

				RETURN
DisplayUpTimeOutOfRange:
				MOVLW	_UpTimeOutOfRangeError
				GOTO	CriticalErrorHalt
DisplayMaxTimeOutOfRange:
				MOVLW	_MaxTimeOutOfRangeError
				GOTO	CriticalErrorHalt
#endif ;CODE_SUPPORT

#if CODE_SUPPORT
;--------------------------------------------------------------------
ReadCurrentKeyNumber:
; read currentKeyNumber
	                        MOVLW   HIGH    _EEi_CurrentKeyNumber
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_CurrentKeyNumber
	                        MOVWF   iEE_AddressL

				CALL	IntEE_Read
				MOVWF	CurrentKeyNumber
				RETURN
;--------------------------------------------------------------------
IncCurrentKeyNumber:
; read currentKeyNumber
	                        MOVLW   HIGH    _EEi_CurrentKeyNumber
	                        MOVWF   iEE_AddressH
	                        MOVLW   LOW     _EEi_CurrentKeyNumber
	                        MOVWF   iEE_AddressL

				CALL	IntEE_Read
				MOVWF	CurrentKeyNumber
				CALL	IncBCD
				CALL	IntEE_Write
				RETURN
#endif ;CODE_SUPPORT

;--------------------------------------------------------------------
PoweronInit:
; initialize ports
; disable PWMs
				BANKSEL	CCP1CON
				CLRF	CCP1CON,1
				BANKSEL	CCP2CON
				CLRF	CCP2CON,1

; Disable unneeded peripheral functions
				BANKSEL	PMD0
				CLRF	PMD0,1        

;				MOVLW	(1<<MSSP2MD)|(1<<CCP5MD)|(1<<CCP4MD)|(1<<CCP3MD)|(1<<CCP2MD)|(1<<CCP1MD)	; |(1<<MSSP1MD)

				MOVLW	0x00
				BANKSEL	PMD1
				MOVWF	PMD1,1

;				MOVLW	(1<<CTMUMD)|(1<<CMP2MD)|(1<<CMP1MD)|(1<<ADCMD)
				MOVLW	0x00
				BANKSEL	PMD2
				MOVWF	PMD2,1
; configure PORTA

				BANKSEL	ANSELA
				MOVLW	(1<<_PA_RA0)|(1<<_PA_RA1)	; AN0 and AN1 for ADC in
				MOVWF	ANSELA
; PORTA
				BANKSEL	0

		                CLRF    LATA
		                MOVLW   _Init_A
		                MOVWF   TRISA
; PORTB                         
; set PORTB as digital I/O
				BANKSEL	ANSELB
				MOVLW	0x00
				MOVWF	ANSELB,1

				BANKSEL	0

				CLRF	LATB
		                MOVLW   _Init_B
		                MOVWF   TRISB
; PORTC
; set PORTC as digital I/O
				BANKSEL	ANSELC
				MOVLW	0x00
				MOVWF	ANSELC

				BANKSEL	0
				CLRF	LATC
;				MOVLW	(1<<_PC_DS_SDA)|(1<<_PC_DS_SCL) ; SCL and SDA both must be inputs for HW I2C
				MOVLW	_Init_C	; software SCL and DSA control
		                MOVWF	TRISC
; PORTD
; set PORTD as digital I/O
				BANKSEL	ANSELD
				MOVLW	0x00
				MOVWF	ANSELD

				BANKSEL	0

		                CLRF    LATD,
		                MOVLW   _Init_D
				BANKSEL	TRISD
		                MOVWF   TRISD,
; PORTE
		                CLRF    LATE
		                MOVLW   _Init_E
		                MOVWF   TRISE

; enable priority interrupts
				BANKSEL	0
				BSF	RCON,IPEN

; evable Fixed Voltage Revefence
				MOVLW	(1<<FVREN)|(1<<FVRS1)|(1<<FVRS0)	; enable 2.048V Vref
				BANKSEL	VREFCON0
				MOVWF	VREFCON0
				BANKSEL	0
; initialize variables
				MOVLW	0x00
				MOVWF	SignalLevel

#if 0
;--------------------------------------------------------------------
; addition for PIC18F46K22 (not sure if it works or not)
		MOVLW	0x00
		MOVWF	SSP1CON3

                movlw   b'00000000'     ; And clear any status flags
;                banksel SSPSTAT
                movwf   SSP1STAT
		BSF	SSPSTAT,SMP         ; Disable slew rate control
                movlw   _I2CRATE         ; Set the bus speed
;                banksel SSPADD
                movwf   SSP1ADD
; Configure the MSSP as an I2C master controller

                movlw   (1<<SSPEN)|(1<<SSPM3)	;b'00101000'     ; Select I2C master mode - looks lite there's an error here
;                banksel SSPCON
                movwf   SSP1CON1
; good practice
		CLRF	SSP1CON2

		    bcf     PIR1,SSP1IF          ; Clear SSP interrupt flag
		    bcf     PIR2,BCL1IF          ; Clear Bit Collision flag

		CLRF	EE_ADDR				; Ž‚…ˆŒ ‹ŽŸ‹œŽ‘’œ  ŽŠ€‡€ˆ‰ —€‘Ž‚  …‘‹ˆ ‚›Š‹ž—…›(
		CALL	DSTIME_READ_BYTE
#endif

#if 0
                call    I2CStop         ; Ensure the bus is free

; Perform a consistency check on the state of the DS1307 RTC
                call    I2CStart        ; Take control of the I2C bus

                movlw   DS1307|I2C_WR
                call    I2CWrite        ; Send the RTC write command
                movlw   h'00'
                call    I2CWrite        ; And the register index 
                call    I2CRestart      ; Then restart the I2C bus        
                movlw   DS1307|I2C_RD
                call    I2CWrite        ; Send the RTC read command
                call    I2CRead         ; Read the store the seconds
;                banksel SECONDS 
                movwf   SECONDS
                call    I2CAck
                call    I2CRead         ; Read and store the minutes
;                banksel MINUTES
                movwf   MINUTES
                call    I2CAck          
                call    I2CRead         ; Read and store the hours
;                banksel HOURS
                movwf   HOURS
                call    I2CAck
                call    I2CRead         ; Read and ignore the day
                call    I2CAck
                call    I2CRead         ; Read and ignore the date
                call    I2CAck
                call    I2CRead         ; Read and ignore the month
                call    I2CAck
                call    I2CRead         ; Read and ignore the year
                call    I2CAck
                call    I2CRead         ; Read the control flags
;                banksel SCRATCH
                movwf   SCRATCH
                call    I2CNak          ; Tell RTC that transfer is over
                call    I2CStop         ; And release I2C bus

; Check the seconds value is decimal and less than 60

;                banksel SECONDS

CheckSeconds:
                movf    SECONDS,W       ; Test if lo nybble is A-F
                addlw   .6
                btfsc   STATUS,DC
                goto    ResetSeconds    ; Yes, addition caused carry
                movf    SECONDS,W
                addlw   -h'60'          ; Compare with limiting value
                btfss   STATUS,C
                goto    CheckMinutes    ; No carry must be smaller
ResetSeconds:
                clrf    SECONDS         ; Clear the seconds
                bsf     SECONDS,7       ; And mark as modified

; Check the minutes value is decimal and less than 60

CheckMinutes:
                movf    MINUTES,W       ; Test if lo nybble is A-F
                addlw   .6
                btfsc   STATUS,DC
                goto    ResetMinutes    ; Yes, addition caused carry
                movf    MINUTES,W
                addlw   -h'60'          ; Compare with limiting value
                btfss   STATUS,C
                goto    CheckHours      ; No carry must be smaller
ResetMinutes:
                clrf    MINUTES         ; Clear the minutes
                bsf     SECONDS,7       ; And mark as modified

; Check the hours value is decimal and less than 24

CheckHours:
                movf    HOURS,W         ; Test if lo nybble is A-F
                addlw   .6
                btfsc   STATUS,DC
                goto    ResetHours      ; Yes, addition caused carry
                movf    HOURS,W
                addlw   -h'24'          ; Compare with limiting value
                btfss   STATUS,C
                goto    CheckEnabled    ; No carry must be smaller
ResetHours:
                clrf    HOURS           ; Clear the hours
                bsf     SECONDS,7       ; And mark as modified

; Check if the clock is enabled (or has been modified)

CheckEnabled:
;                banksel SECONDS
                btfss   SECONDS,7       ; If the clock is disabled then ...
                goto    CheckHertz
                bcf     SECONDS,7       ; Clear the disable flag

                call    I2CStart        ; Take control of the I2C bus
                movlw   DS1307|I2C_WR
                call    I2CWrite        ; Send the RTC write command
                movlw   h'00'
                call    I2CWrite        ; And the control register index
;                banksel SECONDS
                movf    SECONDS,W
                call    I2CWrite        ; Write back the seconds and enable
;                banksel MINUTES
                movf    MINUTES,W
                call    I2CWrite        ; Write back minutes
;                banksel HOURS
                movf    HOURS,W
                call    I2CWrite        ; Write back hours
                call    I2CStop         ; And release the I2C bus

; Check that the 1Hz signal is enabled

CheckHertz:
;                banksel SCRATCH
                movf    SCRATCH,W       ; Ensure 1Hz square wave is enabled
                andlw   h'10'
                btfss   STATUS,Z
                goto    InterruptsOn

                call    I2CStart        ; Take control of the I2C bus
                movlw   DS1307|I2C_WR
                call    I2CWrite        ; Send the RTC write command
                movlw   h'07'
                call    I2CWrite        ; And the control register index
                movlw   h'10'
                call    I2CWrite        ; Write back the control settings
                call    I2CStop         ; And release the I2C bus

; Configure interrupts to allow wake up on INT and RB change
InterruptsOn:
;                movlw   MSK(GIE)|MSK(INTE)|MSK(RBIE)|MSK(TMR0IE)
;                movwf   INTCON

#endif

; SW init
				MOVLW	0x00
				MOVWF	FreqNumberH
				MOVWF	FreqNumberL

				CALL	GetFreqTmrValue

		                RETURN

		                END
