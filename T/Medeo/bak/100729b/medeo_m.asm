; Date: 2010-0729a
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
        CONFIG  BOR=ON, BORV=25	; 25, 27, 42, 45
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

#if 1
; check if we have TMR3 interrupt enabled
			BTFSS	PIE2,TMR3IE
                        BRA     IntHandle00	; skip
			BTFSS	PIR2,TMR3IF
                        BRA     IntHandle00	; skip
; TMR3 overflow handler
; stop TIMER3
				BCF	T3CON,TMR3ON

				DECF	iLoopCounter,f
				
				MOVLW	0xFF
				SUBWF	iLoopCounter,w
				BZ	IntHandleT3_Do

				MOVLW	0x00
				SUBWF	iLoopCounter,w
				BZ	IntHandleT3_01	; special case
				BRA	IntHandleT3_02
IntHandleT3_01:
; reload TIMER3
				MOVLW	HIGH	_T3_InitValue1
				MOVWF	TMR3H
				MOVLW	LOW	_T3_InitValue1
				MOVWF	TMR3L
				BRA	IntHandleT3_Nxt	; continue
IntHandleT3_02:
; reload TIMER3
				MOVLW	HIGH	_T3_InitValue0
				MOVWF	TMR3H
				MOVLW	LOW	_T3_InitValue0
				MOVWF	TMR3L
				BRA	IntHandleT3_Nxt	; continue
IntHandleT3_Do:
				MOVLW	D'5'
				MOVWF	iLoopCounter

; copy result to memory
				MOVF	TMR0L,w
				MOVWF	iFreqCounterL
				MOVF	TMR0H,w
				MOVWF	iFreqCounterH

; clear TIMER0 (used for frequency counter)
;				CLRF	TMR0L
				CLRF	TMR0H
				CLRF	TMR0L
;		BTG	LATC,_PC_Test		; for testing (should be 1Hz frequency)
				BSF	iFlag,_MeasureCompleted
IntHandleT3_Nxt:
; start TIMER3
				BSF	T3CON,TMR3ON
				BCF	PIR2,TMR3IF	; clear flag
IntHandle00:
#endif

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
#include	"div16.asm"
                  
;--------------------------------------------------------------------
ResetVector:
		                CLRF    INTCON
		                CALL    PoweronInit
	                        CALL    IntEE_Init
#if 0
		MOVLW	-D'25'
		MOVWF	Temperature
				CALL	DisplayTemperature
	GOTO	$
; TESTING $$$
_Data1	EQU	0x0E92
_Data2	EQU	0x000A

		MOVLW	HIGH	_Data1
		MOVWF	Dividend+1
		MOVLW	LOW		_Data1
		MOVWF	Dividend+0

		MOVLW	HIGH	_Data2
		MOVWF	Divisor+1
		MOVLW	LOW		_Data2
		MOVWF	Divisor+0

		CALL	DIVIDE16

		MOVF	Quotient+0,w	; result (low)
		MOVF	Quotient+1,w	; result (hi)

loop:
		BRA	loop
#endif
#if 0
			MOVLW	HIGH	D'3730'
			MOVWF	FreqCounterH
			MOVLW	LOW	D'3730'
			MOVWF	FreqCounterL
;--------------------------------------------------------------------
; check for MIN
; Compare higher bytes
			MOVLW	HIGH	_RawDataMinValue
			SUBWF	FreqCounterH,w		;
			BNZ	aGetTemperatureDataNZ1
; Compare lower bytes
			MOVLW	LOW	_RawDataMinValue
			SUBWF	FreqCounterL,w		;
aGetTemperatureDataNZ1:
			BNC	aGetTEmperatureDateOutOfRange	; if <min
;--------------------------------------------------------------------
; check for MAX
; Compare higher bytes
			MOVF	FreqCounterH,w
			SUBLW	HIGH	_RawDataMaxValue		;
			BNZ	aGetTemperatureDataNZ2
; Compare lower bytes
			MOVF	FreqCounterL,w
			SUBLW	LOW	_RawDataMaxValue
aGetTemperatureDataNZ2:
			BNC	aGetTEmperatureDateOutOfRange	; if >max
; raw data valid, calculate temperature

			MOVF	FreqCounterH,w
			MOVWF	Dividend+1
			MOVF	FreqCounterL,w
			MOVWF	Dividend+0

			MOVLW	HIGH	D'10'
			MOVWF	Divisor+1
			MOVLW	LOW	D'10'
			MOVWF	Divisor+0

;;			CALL	FXD1608U

			MOVF	Dividend+0,w	; result (low)
			MOVF	Dividend+1,w	; result (low)
; -D'248'
			MOVLW	LOW	D'65536'-D'248'
			ADDWF	Quotient+0,f
			MOVLW	HIGH	(D'65536'-D'248')
			ADDWFC	Quotient+1,f

			MOVF	Quotient+1,f
			BNZ	aGetTEmperatureDateOutOfRange	;TempOutOfRangeError
			MOVF	Quotient+0,w
			ADDLW	-D'25'
; now we have 
				MOVWF	Temperature
aGetTEmperatureDateOutOfRange:
			GOTO	$

#endif
				CALL 	PowerupDelay

				CLRF	REG_DD8

			        CALL    VerifyIntEE_Checksum
			        BZ      PFC01
			        CALL    SetDefaultsHard
PFC01:

				CALL	AlarmSoundOff
		                CALL    ProcessStatusLED_Init
		                CALL    SetStatusLED_To_Ready

				CALL	LED_RefreshInit
				CALL	SetPowerupScreen
				CALL	DisplayPowerupScreen

;		                CALL    InitSerial_9600
;				CALL	TerminalProcessInit

;				CALL	EnableInterrupts

;				CALL	ClearScreen
;				CALL	RestoreDD8_OutputMode

		                CALL    MainProcessInit
				GOTO	MainLoop

				
;--------------------------------------------------------------------
MainLoop:
	                	CLRWDT

				CALL	ReadSensorsUpdateLEDs
	        	        CALL    ProcessStatusLED
				CALL	LED_Refresh
;				CALL	TerminalProcess
	    		        CALL    MainProcess
	                	BRA     MainLoop


;--------------------------------------------------------------------
PrepareForInterrupts:
#if 0
;----- T0CON Bits ---------------------------------------------------------
TMR0ON          EQU  H'0007'
T08BIT          EQU  H'0006'
T0CS            EQU  H'0005'
T0SE            EQU  H'0004'
PSA             EQU  H'0003'
T0PS2           EQU  H'0002'
T0PS1           EQU  H'0001'
T0PS0           EQU  H'0000'
#endif

; initialize TIMER0
				MOVLW	(1<<T0CS)|(1<<PSA)
				MOVWF	T0CON
; clear TIMER0 (used for frequency counter)
;				CLRF	TMR0L
				CLRF	TMR0H
				CLRF	TMR0L
; clear result
				BCF	iFlag,_MeasureCompleted
				CLRF	iFreqCounterH
				CLRF	iFreqCounterL
; turn on TIMER0
				BSF	T0CON,TMR0ON

; initialize TIMER3
#if 0
;----- T3CON Bits ---------------------------------------------------------
RD16            EQU  H'0007'
T3CCP2          EQU  H'0006'
T3CKPS1         EQU  H'0005'
T3CKPS0         EQU  H'0004'
T3CCP1          EQU  H'0003'
NOT_T3SYNC      EQU  H'0002'
T3SYNC          EQU  H'0002'
T3INSYNC        EQU  H'0002'      ; For backward compatibility
TMR3CS          EQU  H'0001'
TMR3ON          EQU  H'0000'
#endif
; clear counters
				MOVLW	D'5'
				MOVWF	iLoopCounter
; initialize TIMER3
				MOVLW	(1<<RD16)|(1<<T3CKPS1)|(1<<T3CKPS0)|(1<<NOT_T3SYNC)
				MOVWF	T3CON
; turn off TIMER3
;				BCF	T3CON,TMR3ON
; set initial value for TIMER3
_T3_InitValue0			EQU	0x0000	; ==D'65536'
_T3_InitValue1			EQU	D'65536'-D'17920'	; 11059200/4/8=345600 ==5*65536+17920

				MOVLW	HIGH	_T3_InitValue0
				MOVWF	TMR3H
				MOVLW	LOW	_T3_InitValue0
				MOVWF	TMR3L
; clear interrupt flag
				BCF	PIR2,TMR3IF
; enable TIMER3 interrupts
				BSF	PIE2,TMR3IE
; turn on TIMER3
				BSF	T3CON,TMR3ON
; set HIGH priority interrupts for TIMER3
				BSF	IPR2,TMR3IP

				BSF	INTCON,PEIE	; enable peripheral interrupts

				BSF	INTCON,GIE	; enable interrupts
				RETURN

#if 0
;--------------------------------------------------------------------
; for testing purposes
ShowFreq:
				CALL	GetTemperatureData

;				MOVF	TMR0L,w
;				MOVWF	FreqCounterL
;				MOVF	TMR0H,w
;				MOVWF	FreqCounterH

				SWAPF	FreqCounterH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit5

				MOVF	FreqCounterH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit4

				SWAPF	FreqCounterL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3

				MOVF	FreqCounterL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit2

				RETURN
#endif

;--------------------------------------------------------------------
; in: iFreqCounterH, iFreqCounterH, 
; in: iFlag,_MeasureCompleted
; out: zero flag is set if OK (in range)
; out: Temperature (-25..+110)
; out: Flag,_ValidResult
GetTemperatureData:
				BTFSS	iFlag,_MeasureCompleted
				BRA	GetTEmperatureDateOutOfRange

				BCF	INTCON,GIE		; disable interrupts
				MOVF	iFreqCounterH,w
				MOVWF	FreqCounterH
				MOVF	iFreqCounterL,w
				MOVWF	FreqCounterL
				BSF	INTCON,GIE		; enable interrupts
; now we have raw data (FreqCounterH,FreqCounterL)
; 2480==-25C
; 2730==  0C
; 2740==  1C
; 3730==100C
; 3830==110C
;Temp(oC)=raw_data/10-273

; range check
_RawDataMinValue	EQU	D'2480'
_RawDataMaxValue	EQU	D'3830'

;--------------------------------------------------------------------
; check for MIN
; Compare higher bytes
			MOVLW	HIGH	_RawDataMinValue
			SUBWF	FreqCounterH,w		;
			BNZ	GetTemperatureDataNZ1
; Compare lower bytes
			MOVLW	LOW	_RawDataMinValue
			SUBWF	FreqCounterL,w		;
GetTemperatureDataNZ1:
			BNC	GetTEmperatureDateOutOfRange	; if <min
;--------------------------------------------------------------------
; check for MAX
; Compare higher bytes
			MOVF	FreqCounterH,w
			SUBLW	HIGH	_RawDataMaxValue		;
			BNZ	GetTemperatureDataNZ2
; Compare lower bytes
			MOVF	FreqCounterL,w
			SUBLW	LOW	_RawDataMaxValue
GetTemperatureDataNZ2:
			BNC	GetTEmperatureDateOutOfRange	; if >max
; raw data valid, calculate temperature

			MOVF	FreqCounterH,w
			MOVWF	Dividend+1
			MOVF	FreqCounterL,w
			MOVWF	Dividend+0

			MOVLW	HIGH	D'10'
			MOVWF	Divisor+1
			MOVLW	LOW	D'10'
			MOVWF	Divisor+0

			CALL	DIVIDE16

; -D'248'
			MOVLW	LOW	(D'65536'-D'248')
			ADDWF	Quotient+0,f
			MOVLW	HIGH	(D'65536'-D'248')
			ADDWFC	Quotient+1,f

			MOVF	Quotient+1,f
			BNZ	GetTEmperatureDateOutOfRange	;TempOutOfRangeError
			MOVF	Quotient+0,w
			ADDLW	-D'25'
; now we have 
				MOVWF	Temperature
				BRA	GetTemperatureDataOk
GetTemperatureDataOk:
				BSF	Flag,_ValidResult
				BSF	STATUS,Z
				RETLW	0xFF
GetTEmperatureDateOutOfRange:
				BCF	Flag,_ValidResult
				CLRF	Temperature
				BCF	STATUS,Z
				RETLW	0x00

;--------------------------------------------------------------------
ReadSensorsUpdateLEDsInit:
				MOVLW	D'1'
				MOVWF	SkipCounter
				MOVLW	_SkipLevelCounterValue
				MOVWF	SkipLevelCounter
				RETURN

;--------------------------------------------------------------------
_SkipLevelCounterValue		EQU	D'20'

ReadSensorsUpdateLEDs:
				DECFSZ	SkipCounter,f
				RETURN

				DECF	SkipLevelCounter,f
				BNZ	ReadSensorsUpdateLEDs0
ReadSensorsUpdateLEDs0:
; update sensors according to real sensor contacts
				CALL	ReadREG_DD9
				MOVWF	RegTemp
;--------------------------------------------------------------------
; tank 1
				MOVLW	D'8'
				SUBWF	SkipLevelCounter,w
				BNZ	ReadSensorsUpdateLEDs1

				CALL	GetTank1_Level
				SUBLW	D'50'
				BNZ	ReadSensorsUpdateLEDs1

				BSF	REG_DD8,_DD8_7_Tank1_LED_LevelMin
				BSF	REG_DD8,_DD8_6_Tank1_LED_LevelFull
				BRA	ReadSensorsUpdateLEDs1a
ReadSensorsUpdateLEDs1:
				BCF	REG_DD8,_DD8_7_Tank1_LED_LevelMin
				BTFSS	RegTemp,_DD9_0_Tank1_LevelMin
				BSF	REG_DD8,_DD8_7_Tank1_LED_LevelMin

				BCF	REG_DD8,_DD8_6_Tank1_LED_LevelFull
				BTFSS	RegTemp,_DD9_1_Tank1_LevelFull
				BSF	REG_DD8,_DD8_6_Tank1_LED_LevelFull
ReadSensorsUpdateLEDs1a:
				BTFSC	RegTemp,_DD9_2_Tank1_Overflow
				BCF	LATA,_PA3_Tank1_LED_LevelOverflow
				BTFSS	RegTemp,_DD9_2_Tank1_Overflow
				BSF	LATA,_PA3_Tank1_LED_LevelOverflow
;--------------------------------------------------------------------
; tank 2
				MOVLW	D'4'
				SUBWF	SkipLevelCounter,w
				BNZ	ReadSensorsUpdateLEDs2

				CALL	GetTank2_Level
				SUBLW	D'50'
				BNZ	ReadSensorsUpdateLEDs2

				BSF	LATE,_PE_LED_T2_LevelMin
				BSF	LATE,_PE_LED_T2_LevelFull
				BRA	ReadSensorsUpdateLEDs2a
ReadSensorsUpdateLEDs2:
				BTFSC	RegTemp,_DD9_3_Tank2_LevelMin
				BCF	LATE,_PE_LED_T2_LevelMin
				BTFSS	RegTemp,_DD9_3_Tank2_LevelMin
				BSF	LATE,_PE_LED_T2_LevelMin

				BTFSC	RegTemp,_DD9_4_Tank2_LevelFull
				BCF	LATE,_PE_LED_T2_LevelFull
				BTFSS	RegTemp,_DD9_4_Tank2_LevelFull
				BSF	LATE,_PE_LED_T2_LevelFull
ReadSensorsUpdateLEDs2a:

				BTFSC	RegTemp,_DD9_5_Tank2_Overflow
				BCF	LATA,_PA5_Tank2_LED_Overflow
				BTFSS	RegTemp,_DD9_5_Tank2_Overflow
				BSF	LATA,_PA5_Tank2_LED_Overflow
;--------------------------------------------------------------------
; source tank
				MOVF	SkipLevelCounter,f
				BNZ	ReadSensorsUpdateLEDs3

				CALL	GetSrcLevel
				SUBLW	D'50'
				BNZ	ReadSensorsUpdateLEDs3

				BSF	REG_DD8,_DD8_5_SRC_LED_LevelMin
				BSF	REG_DD8,_DD8_4_SRC_LED_LevelFull
				BRA	ReadSensorsUpdateLEDs3a
ReadSensorsUpdateLEDs3:

				BCF	REG_DD8,_DD8_5_SRC_LED_LevelMin
				BTFSS	RegTemp,_DD9_6_SourceLevelMin
				BSF	REG_DD8,_DD8_5_SRC_LED_LevelMin

				BCF	REG_DD8,_DD8_4_SRC_LED_LevelFull
				BTFSS	RegTemp,_DD9_7_SourceLevelFull
				BSF	REG_DD8,_DD8_4_SRC_LED_LevelFull
ReadSensorsUpdateLEDs3a:
				CALL	ReadREG_DD6
				MOVWF	RegTemp

				BCF	REG_DD8,_DD8_3_SRC_LED_LevelOverflow
				BTFSS	RegTemp,_DD6_6_SRC_Overflow
				BSF	REG_DD8,_DD8_3_SRC_LED_LevelOverflow
;--------------------------------------------------------------------
				MOVF	SkipLevelCounter,f
				BNZ	ReadSensorsUpdateLEDsF
				MOVLW	_SkipLevelCounterValue
				MOVWF	SkipLevelCounter
ReadSensorsUpdateLEDsF:

				CALL	UpdateREG_DD8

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
_MainManualState1		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualState1
_MainManualState2		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualState2
_MainManualState3		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainManualState3
_MainAutoState1			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainAutoState1
_MainAutoState2			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainAutoState2
_MainAutoState3			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainAutoState3
_MainAlarmState			EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 
				GOTO	MainAlarmState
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
MainInitState:							; #0
				CALL	Z1_Off
				CALL	Z2_Off
				CALL	HeaterOff
				CALL	HWP_Off

	                        CALL    InitStartButton
	                        CALL    InitManualButton
	                        CALL    InitHWP_Button
	                        CALL    InitZ1_Button
	                        CALL    InitZ2_Button
	                        CALL    InitHeaterButton
				CLRF	ButtonFlag

				CALL	SourceReservoirControlProcInit
				CALL	DstReservoirControlProcInit
				CLRF	MaxTemperature

				CALL	MainManualStateInit
				RETURN

;--------------------------------------------------------------------
MainManualStateInit:
MainManualState1_Init:
;				CALL	ManualModeLED_On
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SelectTempSensor0
				CALL	PrepareForInterrupts

				CALL	SetManualModeTimeout
				CALL	ClearElapsedTime

                                MOVLW   _MainManualState1
                                CALL    SetMainProcessState

				CALL	SetScreenManualMode
				RETURN
;--------------------------------------------------------------------
MainManualState1:						;
				CALL	DeactivateSegmentH_at0	; visual confirmation
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState1_01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainManualState1_01c
				BSF	ButtonFlag,_NotManualButton
; switch to AutoMode
				CALL	MainAutoState1_Init
				BRA	MainManualState1_01c
MainManualState1_01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainManualState1_01c
MainManualState1_01c:
				CALL	ManualProcessButtons

;--------------------------------------------------------------------
				CALL	AutoOffRoutine

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualState1_Ret
; timeout
				BTFSS	iFlag,_MeasureCompleted
				GOTO	MeasureTemperatureTimeoutError
				CALL	MainManualState2_Init
				BRA	MainManualState1_Ret
MainManualState1_Ret:
				RETURN
;--------------------------------------------------------------------
MainManualState2_Init:
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	GetTemperatureData
				MOVF	Temperature,w
				MOVWF	MaxTemperature
				BTFSS	Flag,_ValidResult
				CLRF	MaxTemperature

				CALL	DisplayTemperature1

				CALL	SelectTempSensor1
				CALL	PrepareForInterrupts

				CALL	SetManualMeasureT_Timeout
				CALL	ClearElapsedTime

                                MOVLW   _MainManualState2
                                CALL    SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainManualState2:						;
				CALL	DeactivateSegmentH_at0	; visual confirmation
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState2_01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainManualState2_01c
				BSF	ButtonFlag,_NotManualButton
; switch to AutoMode
				CALL	MainAutoState1_Init
				BRA	MainManualState2_01c
MainManualState2_01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainManualState2_01c
MainManualState2_01c:
				CALL	ManualProcessButtons
;--------------------------------------------------------------------
				CALL	AutoOffRoutine

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualState2_Ret
; timeout
				BTFSS	iFlag,_MeasureCompleted
				GOTO	MeasureTemperatureTimeoutError
				CALL	MainManualState3_Init
				BRA	MainManualState2_Ret

MainManualState2_Ret:
				RETURN
;--------------------------------------------------------------------
MainManualState3_Init:
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	GetTemperatureData
				CALL	DisplayTemperature2

				MOVF	Temperature,w
				SUBWF	MaxTemperature,w
				BC	MainManualState3_InitS
				MOVF	Temperature,w
				MOVWF	MaxTemperature
MainManualState3_InitS:

				CALL	HeaterOffProc

				CALL	SelectTempSensor0
				CALL	PrepareForInterrupts

				CALL	SetManualMeasureT_Timeout
				CALL	ClearElapsedTime

                                MOVLW   _MainManualState3
                                CALL    SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainManualState3:						;
				CALL	DeactivateSegmentH_at0	; visual confirmation
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState3_01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainManualState3_01c
				BSF	ButtonFlag,_NotManualButton
; switch to AutoMode
				CALL	MainAutoState1_Init
				BRA	MainManualState3_01c
MainManualState3_01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainManualState3_01c
MainManualState3_01c:
				CALL	ManualProcessButtons
;--------------------------------------------------------------------
				CALL	AutoOffRoutine

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainManualState3_Ret
; timeout
				BTFSS	iFlag,_MeasureCompleted
				GOTO	MeasureTemperatureTimeoutError
				CALL	MainManualState1_Init
				BRA	MainManualState3_Ret

MainManualState3_Ret:
				RETURN

;--------------------------------------------------------------------
MainAutoStateInit:
MainAutoState1_Init:
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	SelectTempSensor0
				CALL	PrepareForInterrupts

				CALL	SetAutoModeTimeout
				CALL	ClearElapsedTime

                                MOVLW   _MainAutoState1
                                CALL    SetMainProcessState

				CALL	SetScreenAutoMode
				RETURN
;--------------------------------------------------------------------
MainAutoState1:						;
				CALL	DeactivateSegmentH_at0	; visual confirmation
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAutoState1_01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAutoState1_01c
				BSF	ButtonFlag,_NotManualButton
; switch to ManualMode
				CALL	MainManualState1_Init
				BRA	MainAutoState1_01c
MainAutoState1_01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAutoState1_01c
MainAutoState1_01c:
;;				CALL	ManualProcessButtons
				CALL	SourceReservoirControlProc
				CALL	DstReservoirControlProc
;--------------------------------------------------------------------
				CALL	AutoOffRoutine
				CALL	AutoProcessButtons

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainAutoState1_Ret
; timeout
				BTFSS	iFlag,_MeasureCompleted
				GOTO	MeasureTemperatureTimeoutError
				CALL	MainAutoState2_Init
				BRA	MainAutoState1_Ret
MainAutoState1_Ret:
				RETURN

;--------------------------------------------------------------------
MainAutoState2_Init:
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	GetTemperatureData
				MOVF	Temperature,w
				MOVWF	MaxTemperature
				BTFSS	Flag,_ValidResult
				CLRF	MaxTemperature

				CALL	DisplayTemperature1

				CALL	SelectTempSensor1
				CALL	PrepareForInterrupts

				CALL	SetAutoMeasureT_Timeout
				CALL	ClearElapsedTime

                                MOVLW   _MainAutoState2
                                CALL    SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainAutoState2:						;
				CALL	DeactivateSegmentH_at0	; visual confirmation
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAutoState2_01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAutoState2_01c
				BSF	ButtonFlag,_NotManualButton
; switch to ManualMode
				CALL	MainManualState1_Init
				BRA	MainAutoState2_01c
MainAutoState2_01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAutoState2_01c
MainAutoState2_01c:
;;				CALL	ManualProcessButtons
				CALL	SourceReservoirControlProc
				CALL	DstReservoirControlProc
;--------------------------------------------------------------------
				CALL	AutoOffRoutine
				CALL	AutoProcessButtons

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainAutoState2_Ret
; timeout
				BTFSS	iFlag,_MeasureCompleted
				GOTO	MeasureTemperatureTimeoutError
				CALL	MainAutoState3_Init
				BRA	MainAutoState2_Ret

MainAutoState2_Ret:
				RETURN
;--------------------------------------------------------------------
MainAutoState3_Init:
				CALL	SetStatusLED_To_Alarm

				MOVLW	0x00
				MOVWF	LED_EnableFlashFlags

				CALL	GetTemperatureData
				MOVF	Temperature,w
				SUBWF	MaxTemperature,w
				BC	MainAutoState3_InitS
				MOVF	Temperature,w
				MOVWF	MaxTemperature
MainAutoState3_InitS:
				CALL	DisplayTemperature2

				CALL	TemperatureControlProc

				CALL	SelectTempSensor0
				CALL	PrepareForInterrupts

				CALL	SetAutoMeasureT_Timeout
				CALL	ClearElapsedTime

                                MOVLW   _MainAutoState3
                                CALL    SetMainProcessState

				RETURN
;--------------------------------------------------------------------
MainAutoState3:						;
				CALL	DeactivateSegmentH_at0	; visual confirmation
;--------------------------------------------------------------------
				CALL	CheckManualButton
; check Manual button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainAutoState3_01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotManualButton
				BRA	MainAutoState3_01c
				BSF	ButtonFlag,_NotManualButton
; switch to ManualMode
				CALL	MainManualState1_Init
				BRA	MainAutoState3_01c
MainAutoState3_01:
				BCF	ButtonFlag,_NotManualButton
				BRA	MainAutoState3_01c
MainAutoState3_01c:
;;				CALL	ManualProcessButtons
				CALL	SourceReservoirControlProc
				CALL	DstReservoirControlProc
;--------------------------------------------------------------------
				CALL	AutoOffRoutine
				CALL	AutoProcessButtons

				CALL	IncElapsedTime
				CALL	TimeoutCheck
				BNZ	MainAutoState3_Ret
; timeout
				BTFSS	iFlag,_MeasureCompleted
				GOTO	MeasureTemperatureTimeoutError
				CALL	MainAutoState1_Init
				BRA	MainAutoState3_Ret

MainAutoState3_Ret:
				RETURN

;--------------------------------------------------------------------
AutoOffRoutine:
				DECFSZ	SkipAutoOffCounter,f
				RETURN

				CALL	GetSrcLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	AutoOffRoutine1	; <100%
; if source tank full
				CALL	Z1_Off

AutoOffRoutine1:
#if 1
				CALL	GetTank1_Level
				MOVWF	temp
				SUBLW	D'25'
				BNC	AutoOffRoutine2
; <=25% in the first tank, check second one

				CALL	GetTank2_Level
				MOVWF	temp
				SUBLW	D'25'
				BNC	AutoOffRoutine2
; <=25% in the second tank
; if both tanks MIN, turn off HWP
				CALL	HWP_Off
AutoOffRoutine2:
#endif

; if full one of the tanks, turn off Z2
				CALL	GetTank1_Level
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	AutoOffRoutine02b0	; >=100%
; <100% in the first tank, check second one

				CALL	GetTank2_Level
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	AutoOffRoutine02b0	; >=100%
; <100% in the second tank
				BRA	AutoOffRoutine02b1	; continue
AutoOffRoutine02b0:
				CALL	Z2_Off
AutoOffRoutine02b1:
				RETURN

;--------------------------------------------------------------------
AutoProcessButtons:
				CALL	CheckHWP_Button
; check HWP button
				BTFSS	HWP_ButtonFlags,_ButtonCurrentlyPressed
				BRA	AutoProcessButtons03
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotHWP_Button
				BRA	AutoProcessButtons03c
				BSF	ButtonFlag,_NotHWP_Button
#if 1
				CALL	GetTank1_Level
				MOVWF	temp
				SUBLW	D'25'
				BNC	AutoProcessButtons03b
; <=25% in the first tank, check second one

				CALL	GetTank2_Level
				MOVWF	temp
				SUBLW	D'25'
				BNC	AutoProcessButtons03b
; <=25% in the second tank

				CALL	HWP_Off
				BRA	AutoProcessButtons03c
AutoProcessButtons03b:
				CALL	ToggleHWP
#endif
				BRA	AutoProcessButtons03c
AutoProcessButtons03:
				BCF	ButtonFlag,_NotHWP_Button
				BRA	AutoProcessButtons03c
AutoProcessButtons03c:
				RETURN
;--------------------------------------------------------------------
ManualProcessButtons:
				CALL	CheckZ1_Button
; check Z1 button
				BTFSS	Z1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessButtons01
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotZ1_Button
				BRA	ProcessButtons01c
				BSF	ButtonFlag,_NotZ1_Button

				CALL	GetSrcLevel
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	ProcessButtons01b	; <100%
; if source tank full
				CALL	Z1_Off
				BRA	ProcessButtons01b1
ProcessButtons01b:
				CALL	ToggleZ1
ProcessButtons01b1:
				BRA	ProcessButtons01c
ProcessButtons01:
				BCF	ButtonFlag,_NotZ1_Button
				BRA	ProcessButtons01c
ProcessButtons01c:
;--------------------------------------------------------------------
				CALL	CheckZ2_Button
; check Z2 button
				BTFSS	Z2_ButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessButtons02
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotZ2_Button
				BRA	ProcessButtons02c
				BSF	ButtonFlag,_NotZ2_Button
; if full one of the tanks, turn off Z2
				CALL	GetTank1_Level
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	ProcessButtons02b0	; >=100%
; <100% in the first tank, check second one

				CALL	GetTank2_Level
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	ProcessButtons02b0	; >=100%
; <100% in the second tank
				BRA	ProcessButtons02b1	; continue
ProcessButtons02b0:
				CALL	Z2_Off
				BRA	ProcessButtons02c
ProcessButtons02b1:
				CALL	ToggleZ2
				BRA	ProcessButtons02c
ProcessButtons02:
				BCF	ButtonFlag,_NotZ2_Button
				BRA	ProcessButtons02c
ProcessButtons02c:
;--------------------------------------------------------------------
				CALL	CheckHWP_Button
; check HWP button
				BTFSS	HWP_ButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessButtons03
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotHWP_Button
				BRA	ProcessButtons03c
				BSF	ButtonFlag,_NotHWP_Button
#if 1
				CALL	GetTank1_Level
				MOVWF	temp
				SUBLW	D'25'
				BNC	ProcessButtons03b
; <=25% in the first tank, check second one

				CALL	GetTank2_Level
				MOVWF	temp
				SUBLW	D'25'
				BNC	ProcessButtons03b
; <=25% in the second tank

				CALL	HWP_Off
				BRA	ProcessButtons03c
ProcessButtons03b:
				CALL	ToggleHWP
#endif
				BRA	ProcessButtons03c
ProcessButtons03:
				BCF	ButtonFlag,_NotHWP_Button
				BRA	ProcessButtons03c
ProcessButtons03c:
;--------------------------------------------------------------------
				CALL	CheckHeaterButton
; check Heater button
				BTFSS	HeaterButtonFlags,_ButtonCurrentlyPressed
				BRA	ProcessButtons04
				CALL	ActivateSegmentH_at0	; visual confirmation
; check flag (first entry)
				BTFSC	ButtonFlag,_NotHeaterButton
				BRA	ProcessButtons04c
				BSF	ButtonFlag,_NotHeaterButton
; check temperature $$$
				CALL	ToggleHeater
				BRA	ProcessButtons04c
ProcessButtons04:
				BCF	ButtonFlag,_NotHeaterButton
				BRA	ProcessButtons04c
ProcessButtons04c:
				RETURN

;--------------------------------------------------------------------
MainAlarmStateInit:

				MOVLW	(1<<5)|(1<<4)|(1<<3)
				MOVWF	LED_EnableFlashFlags

				CALL	SetStatusLED_To_Alarm

				MOVLW	_MainAlarmState
                                CALL    SetMainProcessState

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

MainAlarmStateRet:
				RETURN

;--------------------------------------------------------------------
SourceReservoirControlProcInit:
				CALL	ClearSrcTimer
				RETURN
;--------------------------------------------------------------------
SourceReservoirControlProc:
				CALL	GetSrcLevel
				MOVWF	temp
				INCF	WREG,w
				BNZ	SourceReservoirControlProc0
; overflow
				CALL	Z1_Off
				CALL	SetSrcTimer
				BRA	SourceReservoirControlProcRet
SourceReservoirControlProc0:
				MOVLW	D'100'
				SUBWF	temp,w
				BNC	SourceReservoirControlProc1	; <100%
; if source tank full
				CALL	Z1_Off
				CALL	SetSrcTimer
				BRA	SourceReservoirControlProcRet
SourceReservoirControlProc1:
				CALL	DecSrcTimer
				BNZ	SourceReservoirControlProcRet
				CALL	Z1_On
SourceReservoirControlProcRet:
				RETURN

;--------------------------------------------------------------------
_Temperature			EQU	D'75'
; in: MaxTemperature
TemperatureControlProc:
				CALL	GetTank1_Level
				SUBLW	D'25'
				BNC	TemperatureControlProcC	; >25% in the first tank

				CALL	GetTank2_Level
				SUBLW	D'25'
				BNC	TemperatureControlProcC	; >25% in the first tank
; both <=min
TemperatureControlProcOff:
				CALL	HeaterOff
				BRA	TemperatureControlProcRet
TemperatureControlProcOn:
				CALL	HeaterOn
				BRA	TemperatureControlProcRet
TemperatureControlProcC:
; check required temperature
				MOVLW	_Temperature
				SUBWF	MaxTemperature,w
				BC	TemperatureControlProcOff	; >=75
; check min temp.
				
				MOVLW	(_Temperature-D'2')
				SUBWF	MaxTemperature,w
				BNC	TemperatureControlProcOn
TemperatureControlProcRet:
				RETURN

;--------------------------------------------------------------------
; if MaxTemperature>75 then turn off heater
HeaterOffProc:
; check required temperature
				MOVLW	_Temperature
				SUBWF	MaxTemperature,w
				BC	HeaterOffProcOff	; >=75
				BRA	HeaterOffProcRet
HeaterOffProcOff:
				CALL	HeaterOff
HeaterOffProcRet:
				RETURN

;--------------------------------------------------------------------
DstReservoirControlProcInit:
				CALL	ClearDstTimer
				RETURN
;--------------------------------------------------------------------
DstReservoirControlProc:
				CALL	GetSrcLevel
				SUBLW	D'25'
				BC	DstReservoirControlProcOff1	; <=25%(min) in the Src

				CALL	GetTank1_Level
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	DstReservoirControlProcOff	; >=100% in the first tank

				CALL	GetTank2_Level
				MOVWF	temp
				MOVLW	D'100'
				SUBWF	temp,w
				BC	DstReservoirControlProcOff	; >=100% in the first tank
; both <100%
				CALL	DecDstTimer
				BNZ	DstReservoirControlProcRet

				CALL	Z2_On
				BRA	DstReservoirControlProcRet
DstReservoirControlProcOff:
				CALL	SetDstTimer
DstReservoirControlProcOff1:
				CALL	Z2_Off
DstReservoirControlProcRet:
				RETURN
;--------------------------------------------------------------------
SetSrcTimer:
				MOVLW	0x02
				MOVWF	SrcTimerG
				MOVLW	0xFF
				MOVWF	SrcTimerH
				MOVLW	0xFE
				MOVWF	SrcTimerL
				RETURN
;--------------------------------------------------------------------
ClearSrcTimer:
				MOVLW	0xFF
				MOVWF	SrcTimerG
				MOVWF	SrcTimerH
				MOVWF	SrcTimerL
				RETURN
;--------------------------------------------------------------------
DecSrcTimer:
; if 0xFFFFFF, do nothing
				INCF	SrcTimerL,w
				BNZ	DecSrcTimer0
				INCF	SrcTimerH,w
				BNZ	DecSrcTimer0
				INCF	SrcTimerG,w
				BNZ	DecSrcTimer0
				BRA	DecSrcTimerRetZ
DecSrcTimer0:
				DECF	SrcTimerL,f
				INCF	SrcTimerL,w
				BNZ	DecSrcTimerRetNZ
				DECF	SrcTimerH,f
				INCF	SrcTimerH,w
				BNZ	DecSrcTimerRetNZ
				DECF	SrcTimerG,f
				INCF	SrcTimerG,w
				BNZ	DecSrcTimerRetNZ

DecSrcTimerRetNZ:
				BCF	STATUS,Z
				RETLW	0xFF
DecSrcTimerRetZ:
				BSF	STATUS,Z
				RETLW	0x00

;--------------------------------------------------------------------
SetDstTimer:
				MOVLW	0x02
				MOVWF	DstTimerG
				MOVLW	0xFF
				MOVWF	DstTimerH
				MOVLW	0xFE
				MOVWF	DstTimerL
				RETURN
;--------------------------------------------------------------------
ClearDstTimer:
				MOVLW	0xFF
				MOVWF	DstTimerG
				MOVWF	DstTimerH
				MOVWF	DstTimerL
				RETURN
;--------------------------------------------------------------------
DecDstTimer:
; if 0xFFFFFF, do nothing
				INCF	DstTimerL,w
				BNZ	DecDstTimer0
				INCF	DstTimerH,w
				BNZ	DecDstTimer0
				INCF	DstTimerG,w
				BNZ	DecDstTimer0
				BRA	DecDstTimerRetZ
DecDstTimer0:
				DECF	DstTimerL,f
				INCF	DstTimerL,w
				BNZ	DecDstTimerRetNZ
				DECF	DstTimerH,f
				INCF	DstTimerH,w
				BNZ	DecDstTimerRetNZ
				DECF	DstTimerG,f
				INCF	DstTimerG,w
				BNZ	DecDstTimerRetNZ

DecDstTimerRetNZ:
				BCF	STATUS,Z
				RETLW	0xFF
DecDstTimerRetZ:
				BSF	STATUS,Z
				RETLW	0x00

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
#if 0
;--------------------------------------------------------------------
; Set screen to "  P“1"
SetScreenManualMode1:
                                CALL    GetSym_Space
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
				CALL	GetSym_P
                                MOVWF   LED_Digit2
				CALL	GetSym_y
                                MOVWF   LED_Digit1
				MOVLW	0x01
				CALL	GetLED_Digit
				MOVWF	LED_Digit0
                                RETURN
#endif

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
DisplayTank1:
				CALL	GetSym_Minus
				MOVWF	LED_Digit5
				MOVWF	LED_Digit4
				MOVWF	LED_Digit3
				MOVWF	LED_Digit2

				CALL	GetTank1_Level
				MOVWF	Temperature

				SWAPF	Temperature,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit1
				MOVF	Temperature,w
				ANDLW	0x0F
				CALL	GetLED_Digit
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
DisplayTemperature1:
				MOVLW	0x01
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
                                MOVWF   LED_Digit4
				BRA	DisplayTemperature_
;--------------------------------------------------------------------
DisplayTemperature2:
				MOVLW	0x02
				CALL	GetLED_Digit
				CALL	ActivateSegmentH
                                MOVWF   LED_Digit4
				BRA	DisplayTemperature_

;--------------------------------------------------------------------
DisplayTemperature_:
                                CALL    GetSym_P
                                MOVWF   LED_Digit5

				CALL	GetSym_Space
                                MOVWF   LED_Digit3

				BTFSS	Flag,_ValidResult
				BRA	DisplayTemperatureNA

; check sign
				MOVF	Temperature,w
				BN	DisplayTemperatureMinus
;+

				MOVF	Temperature,w
				MOVWF	BinL
				CLRF	BinH
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (from High to Low)
				CALL	BIN2BCD
				MOVF	bcd1,f
				BNZ	DisplayTemperatureErr
				MOVF	bcd2,w
				ANDLW	0xFE
				BNZ	DisplayTemperatureErr

				MOVLW	0x01
				CALL	GetLED_Digit
				BTFSS	bcd2,0
				CALL	GetSym_Space
                                MOVWF   LED_Digit3
DisplayTemperatureNxt:
				SWAPF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
	                        MOVWF   LED_Digit2

				MOVF	bcd3,w
				ANDLW	0x0F
				CALL	GetLED_Digit
	                        MOVWF   LED_Digit1

DisplayTemperatureNxt1:
				CALL	GetSym_o
                                MOVWF   LED_Digit0
				BRA	DisplayTemperatureRet
DisplayTemperatureMinus:
				DECF	Temperature,w
				XORLW	0xFF

				MOVWF	BinL
				CLRF	BinH
				CALL	BIN2BCD
				MOVF	bcd1,f
				BNZ	DisplayTemperatureErr
				MOVF	bcd2,w
				BNZ	DisplayTemperatureErr

				CALL	GetSym_Minus
                                MOVWF   LED_Digit3
				BRA	DisplayTemperatureNxt
DisplayTemperatureNA:
				BRA	DisplayTemperatureErr
DisplayTemperatureErr:
				CALL	GetSym_Minus
	                        MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
				BRA	DisplayTemperatureNxt1
DisplayTemperatureRet:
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

				CALL	InitStartButton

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

				CALL	CheckStartButton
; check Stop button
				BTFSC	StartButtonFlags,_ButtonCurrentlyPressed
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
				CALL	CheckStartButton
; check Start button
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
ReadREG_DD6:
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
ReadREG_DD9:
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
WriteREG_DD8:
				MOVWF	temp

				BCF	LATA,_PA_SEL_EN

				CLRF	TRISD	; for OUT
				
				MOVF	temp,w
				MOVWF	LATD
; activate latch				
				BSF	LATB,_PB_RG_OUT1
; deactivate latch				
				BCF	LATB,_PB_RG_OUT1

; activate (enable) output
				BCF	LATC,_PC_NotRG_OUT_EN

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
UpdateREG_DD8:
				MOVF	REG_DD8,w
				MOVWF	LATD
				CLRF	TRISD	; for OUT
				BSF	LATB,_PB_RG_OUT1	;
				BCF	LATB,_PB_RG_OUT1	;
				
				RETURN
;--------------------------------------------------------------------
Z1_On:
				BSF	REG_DD8,_DD8_0_Z1
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
Z1_Off:
				BCF	REG_DD8,_DD8_0_Z1
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
ToggleZ1:
				BTG	REG_DD8,_DD8_0_Z1
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
Z2_On:
				BSF	REG_DD8,_DD8_1_Z2
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
Z2_Off:
				BCF	REG_DD8,_DD8_1_Z2
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
ToggleZ2:
				BTG	REG_DD8,_DD8_1_Z2
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
HWP_On:
				BSF	REG_DD8,_DD8_2_HWP
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
HWP_Off:
				BCF	REG_DD8,_DD8_2_HWP
				BRA	UpdateREG_DD8
;--------------------------------------------------------------------
ToggleHWP:
				BTG	REG_DD8,_DD8_2_HWP
				BRA	UpdateREG_DD8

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
ActivateSegmentH_at0:
				MOVF	LED_Digit0,w
				CALL	ActivateSegmentH
				MOVWF	LED_Digit0
				RETURN
;--------------------------------------------------------------------
DeactivateSegmentH_at0:
				MOVF	LED_Digit0,w
				CALL	DeactivateSegmentH
				MOVWF	LED_Digit0
				RETURN

;--------------------------------------------------------------------
HeaterOn:
				BSF	LATE,_PE_Heater
				RETURN

;--------------------------------------------------------------------
HeaterOff:
				BCF	LATE,_PE_Heater
				RETURN
;--------------------------------------------------------------------
ToggleHeater:
				BTG	LATE,_PE_Heater
				RETURN

;--------------------------------------------------------------------
SetDefaultsHard:
;	                        CALL    IntEE_Init

; write valid EEPROM signature
;	                        CALL    IntEE_Init

; write default EEPROM parameters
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
SelectTempSensor0:
				BSF	LATC,_PC_SW_FR
				RETURN
;--------------------------------------------------------------------
SelectTempSensor1:
				BCF	LATC,_PC_SW_FR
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
; out: WREG:
; D'50' - somewhere between min and full
; D'25'- 25% or less (min level)
; D'100'- at least 100% (full)
; 0xFF - overflow
GetSrcLevel:
; read sensors
				CALL	ReadREG_DD6
				MOVWF	temp
;
				BTFSC	temp,_DD6_6_SRC_Overflow
				BRA	GetSrcLevel01
; overflow sensor (highest priority)
				RETLW	0xFF
GetSrcLevel01:
				CALL	ReadREG_DD9
				MOVWF	temp

				BTFSC	temp,_DD9_7_SourceLevelFull
				BRA	GetSrcLevel02

				MOVLW	D'100'
				RETURN
GetSrcLevel02:
				BTFSC	temp,_DD9_6_SourceLevelMin
				BRA	GetSrcLevel09

				MOVLW	D'25'
				RETURN
GetSrcLevel09:
; no sensors activated
				MOVLW	D'50'				; somewhere between 25% and 100%
				RETURN
;--------------------------------------------------------------------
; out: WREG:
; D'50' - somewhere between min and full
; D'25'- 25% or less (min level)
; D'100'- at least 100% (full)
; 0xFF - overflow
GetTank1_Level:
; read sensors
				CALL	ReadREG_DD9
				MOVWF	temp
;
				BTFSC	temp,_DD9_2_Tank1_Overflow
				BRA	GetTank1_Level01
; overflow sensor (highest priority)
				RETLW	0xFF
GetTank1_Level01:
				BTFSC	temp,_DD9_1_Tank1_LevelFull
				BRA	GetTank1_Level02

				MOVLW	D'100'
				RETURN
GetTank1_Level02:
				BTFSC	temp,_DD9_0_Tank1_LevelMin
				BRA	GetTank1_Level09

				MOVLW	D'25'
				RETURN
GetTank1_Level09:
; no sensors activated
				MOVLW	D'50'				; somewhere between 25% and 100%
				RETURN

;--------------------------------------------------------------------
; out: WREG:
; D'50' - somewhere between min and full
; D'25'- 25% or less (min level)
; D'100'- at least 100% (full)
; 0xFF - overflow
GetTank2_Level:
; read sensors
				CALL	ReadREG_DD9
				MOVWF	temp
;
				BTFSC	temp,_DD9_5_Tank2_Overflow
				BRA	GetTank2_Level01
; overflow sensor (highest priority)
				RETLW	0xFF
GetTank2_Level01:
				BTFSC	temp,_DD9_4_Tank2_LevelFull
				BRA	GetTank2_Level02

				MOVLW	D'100'
				RETURN
GetTank2_Level02:
				BTFSC	temp,_DD9_3_Tank2_LevelMin
				BRA	GetTank2_Level09

				MOVLW	D'25'
				RETURN
GetTank2_Level09:
; no sensors activated
				MOVLW	D'50'				; somewhere between 25% and 100%
				RETURN

;--------------------------------------------------------------------
MeasureTemperatureTimeoutError:
				MOVLW	_MeasureTemperatureTimeoutError
				GOTO	CriticalErrorReboot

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
