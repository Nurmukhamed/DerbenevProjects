; Date: 2012-0308a
;----------------------- Project 'T\WaterMin' --------------------------
; Status: in progress

#define TEST_MODE	0
#define TEST_MODE1	0	; for timing

#define CLOCK   D'7372800'      ; 7.3728MHz

; used for I2C communications
_BITRATE		EQU     D'100000'         ; 100KHz I2C speed
_I2CRATE		EQU	0x18;	EQU     ((CLOCK/_BITRATE)/D'4')-1

; I2C Device addresses
DS1307			EQU     0xD0           ; Base I2C address for DS1307
I2C_RD			EQU	1               ; I2C read address bit
I2C_WR			EQU     0               ; I2C write address bit


#define PIC18F452   1
#define	_EEi_Size		0x0100

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '1'
#define VERSION_STRING04        '2'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '5'
#define VERSION_STRING08        '2'
#define VERSION_STRING09        '5'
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
;        CONFIG  CP0=ON, CP1=ON, CP2=ON, CP3=ON

        CONFIG  CPB=OFF, CPD=OFF	; code protection off
        CONFIG  CP0=OFF, CP1=OFF, CP2=OFF, CP3=OFF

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
			MOVWF	LATD

			BSF	LATC,_PC_RG_LE
			BCF	LATC,_PC_RG_LE

			CALL	TMR0_Reload

			BCF	INTCON,TMR0IF	; clear interrupt condition

			GOTO	TMR0_IntHanleReturn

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
#include	"bin2bcd1.asm"
;#include	"bcd2bin.asm"
#include	"dly_p18.asm"
#include	"encoder.asm"
#include	"sin_table.asm"
                  
;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit
				CALL	SIN_GetCurrentDataInit
; turn on Status LED on RESET (Powerup)
				CALL	StatusLED_ON
	                        CALL    IntEE_Init
				CALL 	PowerupDelay

			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

#if 0
	MOVLW	D'1'
	MOVWF	FreqNumber
	CALL	DisplayFrequencyValue

	MOVLW	D'0'
	MOVWF	FreqNumber
	CALL	GetFreqTmrValue
	MOVLW	D'1'
	MOVWF	FreqNumber
	CALL	GetFreqTmrValue
	MOVLW	D'2'
	MOVWF	FreqNumber
	CALL	GetFreqTmrValue
	BRA	$

			MOVLW	HIGH	FREQ_TABLE
			MOVWF	TBLPTRH
			MOVLW	LOW	FREQ_TABLE
			MOVWF	TBLPTRL

                        TBLRD   *+
                        MOVF    TABLAT,w
                        TBLRD   *+
                        MOVF    TABLAT,w

		BRA	$


	
; for testing only
LoopAA:
	CALL	SIN_GetCurrentData
	CLRF	LATD
	MOVWF	PORTD
	BSF	LATC,_PC_RG_LE
	BCF	LATC,_PC_RG_LE
		CLRWDT
		BRA	LoopAA
		

#endif

;MainMenu:
				CALL	AlarmSoundOff
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready
		                CALL    MainProcessInit

				CALL	DS1307_Init

				CALL	InitEncoder
				CALL	TMR0_Init

				CALL	LCD_Init

				CALL	DisplayPowerupScreen
				CALL	PowerupMessageDelay

				CALL	ClearScreen
				CALL	EnableInterrupts

;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT
	        	        CALL    ProcessStatusLED
	    		        CALL    MainProcess
	                	GOTO    MainLoop

;--------------------------------------------------------------------
TMR0_Init:
				BCF	INTCON,TMR0IF
				BSF	INTCON,TMR0IE

				MOVLW	(1<<T0PS0)	; select INTOSC/4
				MOVWF	T0CON
				BSF	T0CON,TMR0ON	;	turn TMR0 on

				RETURN
;--------------------------------------------------------------------
TMR0_Reload:
_Val15				EQU	0xFFFF-D'2215'+D'20'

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
				MOVLW	0x00
				MOVWF	FreqNumber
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
				CALL	RTC_Check
				BTFSS	RTC_Flags,_TimeUpdated
				BRA	MainReadyStateL01
				BCF	RTC_Flags,_TimeUpdated
				CALL	DisplayRTC_Time
MainReadyStateL01:
#if 1
				CALL	CheckEncoder
				BTFSS	EncoderRotationFlags,_MovedR
				BRA	MainReadyState001
				BCF	EncoderRotationFlags,_MovedR
; Right rotation
				CALL	IncFreq
				BRA	MainReadyState001n
;				BRA	MainReadyState001f
MainReadyState001:
				BTFSS	EncoderRotationFlags,_MovedL
				BRA	MainReadyState001f
				BCF	EncoderRotationFlags,_MovedL
; Left rotation
;				CALL	CursorLeft
;	MOVLW	_TrapError02
;	GOTO	CriticalErrorHalt
;				MOVLW	'L'
;				CALL	PutCharToLCD

				CALL	DecFreq
MainReadyState001n:
				MOVLW	0x0
				MOVWF	LCD_Y
				MOVLW	0x02
				MOVWF	LCD_X
				CALL	LCD_GotoXY

				CALL	DisplayFrequencyValue

;				BRA	MainReadyState001f
MainReadyState001f:
#endif
				CALL	CheckEncoderButton
; check button
				BTFSS	EncoderButtonFlags,_ButtonCurrentlyPressed
				BRA	MainReadyState01
; $$$ TEST ONLY
;	CALL	CriticalErrorHalt
; check flag (first entry)
				BTFSC	ButtonFlag,_NotEncoderButton
				BRA	MainReadyState01c		; next

#if 1
		MOVLW	0x00
		MOVWF	EE_ADDR				; Ž‚…ˆŒ ‹ŽŸ‹œŽ‘’œ  ŽŠ€‡€ˆ‰ —€‘Ž‚  …‘‹ˆ ‚›Š‹ž—…›(
		CALL	DSTIME_READ_BYTE
		BTFSC	EE_DATA,7
		CALL 	INIT_TIMER				;‘…‹€ €’€…Ÿ ?  Žˆˆ–ˆ€‹ˆ‡Œ“…Œ
#endif

;				CALL	CursorAtHome

				MOVLW	0x1
				MOVWF	LCD_Y
				MOVLW	0x0
				MOVWF	LCD_X
				CALL	LCD_GotoXY

#if 1
		MOVLW	0x02
		MOVWF	EE_ADDR				;
		CALL	DSTIME_READ_BYTE
				MOVF	EE_DATA,w
;		MOVLW	0x5A
				CALL	DisplayHexValue		; HOUR
				MOVLW	':'
				CALL	PutCharToLCD

		MOVLW	0x01
		MOVWF	EE_ADDR				;
		CALL	DSTIME_READ_BYTE
		MOVF	EE_DATA,w
				CALL	DisplayHexValue		; MINUTES

				MOVLW	':'
				CALL	PutCharToLCD
#endif
		MOVLW	0x00
		MOVWF	EE_ADDR				;
		CALL	DSTIME_READ_BYTE
		MOVF	EE_DATA,w
				CALL	DisplayHexValue		; SECONDS

				MOVLW	' '
				CALL	PutCharToLCD

;				MOVLW	'B'
;				CALL	PutCharToLCD
;				MOVLW	'C'
;				CALL	PutCharToLCD
;				MOVF	ANSELD,w
;				MOVF	EE_DATA,w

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
; in: RTC_Hours, RTC_Minutes, RTC_Seconds
DisplayRTC_Time:
				MOVLW	0x1
				MOVWF	LCD_Y
				MOVLW	0x0
				MOVWF	LCD_X
				CALL	LCD_GotoXY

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
				MOVLW	' '
				CALL	PutCharToLCD
				RETURN

;--------------------------------------------------------------------
; out: RTC_Hours, RTC_Minutes, RTC_Seconds
; out: RTC_Flags,_TimeUpdated
RTC_Check:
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
				RETURN


;--------------------------------------------------------------------
DisplayFrequencyValue:
;				CALL	CursorAtHome
;				MOVF	FreqNumber,w
;				CALL	DisplayHexValue

				MOVF	FreqNumber,w
				MOVWF	BinL
				CLRF	BinH
				MOVLW	D'130'		; 13.0Hz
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
IncFreq:
				INCF	FreqNumber,w
				SUBLW	D'170'		; max.allowed number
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

;--------------------------------------------------------------------
FreqNumberRangeCheck:
				MOVF	FreqNumber,w
				SUBLW	D'170'	; max.allowed number
				BC	FreqNumberRangeCheckRet
; Error
				MOVLW	_FreqNumberIsOutOfRange
				GOTO	CriticalErrorReboot
FreqNumberRangeCheckRet:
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
				CALL	ProcessStatusLED

				CALL	CheckEncoderButton
; check Stop button
				BTFSC	EncoderButtonFlags,_ButtonCurrentlyPressed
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
                        BCF     INTCON,GIE
                        BTFSC   INTCON,GIE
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
				CALL	Delay100ms
				CALL	Delay100ms
				CALL	Delay100ms
				CALL	Delay100ms
				CALL	Delay100ms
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
DisplayPowerupScreen:
	                        MOVLW   HIGH    PowerupMessage
        	                MOVWF   TBLPTRH
	                        MOVLW   LOW     PowerupMessage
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
PowerupMessage:
			DB	'P','u'
			DB	'l','s'
			DB	'e',' '
			DB	'G','e'
			DB	'n','e'
			DB	'r','a'
			DB	't','o'
			DB	'r',' '
			DB	'v','.'
			DB	VERSION_STRING01,VERSION_STRING02
			DB	VERSION_STRING03,VERSION_STRING04
			DB	VERSION_STRING05,VERSION_STRING06
			DB	VERSION_STRING07,VERSION_STRING08
			DB	VERSION_STRING09,VERSION_STRING10
			DB	0x00,0x00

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
				MOVLW	0x00
				MOVWF	ANSELA,1
; PORTA
				BANKSEL	LATA
		                CLRF    LATA,1
		                MOVLW   _Init_A
		                MOVWF   TRISA,1
; PORTB                         
; set PORTB as digital I/O
				BANKSEL	ANSELB
				MOVLW	0x00
				MOVWF	ANSELB,1

				BANKSEL	LATB
				CLRF	LATB,1
		                MOVLW   _Init_B
		                MOVWF   TRISB,1
; PORTC
; set PORTC as digital I/O
				BANKSEL	ANSELC
				MOVLW	0x00
				MOVWF	ANSELC,1

				BANKSEL	LATC
				CLRF	LATC,1
;				MOVLW	(1<<_PC_DS_SDA)|(1<<_PC_DS_SCL) ; SCL and SDA both must be inputs for HW I2C
				MOVLW	0x00	; software SCL and DSA control
		                MOVWF	TRISC,1
; PORTD
; set PORTD as digital I/O
				BANKSEL	ANSELD
				MOVLW	0x00
				MOVWF	ANSELD,1

				BANKSEL	LATD
		                CLRF    LATD,1
		                MOVLW   _Init_D
				BANKSEL	TRISD
		                MOVWF   TRISD,1
; PORTE
				BANKSEL	LATE
		                CLRF    LATE,1
		                MOVLW   _Init_E
				BANKSEL	TRISE
		                MOVWF   TRISE,1

				BANKSEL	0
; enable priority interrupts
				BSF	RCON,IPEN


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
				MOVWF	FreqNumber

				CALL	GetFreqTmrValue

		                RETURN

		                END
