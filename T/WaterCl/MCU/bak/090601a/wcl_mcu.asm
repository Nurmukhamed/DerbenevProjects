; Project T\WaterCL\MCU
; Rev.Date: 2009-0531


;#define CLOCK D'11059200'*d'4'          ; for HSPLL
#define CLOCK D'11059200'	; for HS

#define PIC18F6722 0xA5 ; just a number
#define PIC_TYPE PIC18F6722
#define BOOTLOADER_SIZE 0x2000
#define MDM_TRACE_TO_SERIAL2        0   ; only for testing
#define SELFTEST_MODE   0

; For PIC18 family
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '9'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '5'
#define VERSION_STRING08        '3'
#define VERSION_STRING09        '0'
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
        CONFIG  CP0=OFF, CP1=OFF, CP2=OFF, CP3=OFF, CP4=OFF, CP5=OFF, CP6=OFF, CP7=OFF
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
#include                "const.asm"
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
			CLRF	INTCON
			RETFIE
;--------------------------------------------------------------------
IntHandleLow:
			CLRF	INTCON
			RETFIE
;--------------------------------------------------------------------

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
#include   		        "led7seg.asm"
#include   		        "refresh.asm"
#include   		        "but1p18.asm"
#include			"status_led.asm"
#include			"pcf8583d.asm"

;--------------------------------------------------------------------
StartBoot:
			CALL	PoweronInit

			CALL	EmergencyOff

			CALL	LED_RefreshInit
			CALL	MainProcessInit
			CALL	SetStatusLED_To_Off
			CALL	ProcessStatusLED_Init
MainLoop:
			CLRWDT
			CALL	MainProcess
;		CALL	ManualMode

			CALL	LED_Refresh
			CALL	ProcessStatusLED
			BRA	MainLoop

;--------------------------------------------------------------------
MainProcessInit:
				MOVLW	_MainInitState
				MOVWF	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainProcess:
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
                                MOVLW   LOW MainBranchTable            ;
                                ADDWF   MainProcessOffsetL,f             ;
                                MOVLW   HIGH MainBranchTable
                                ADDWFC  MainProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    MainProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainBranchTable:
_MainInitState                  EQU     ($-MainBranchTable)/_NEXT_CMD  ; 00
                                GOTO    MainInitState
_MainWaitStartState             EQU     ($-MainBranchTable)/_NEXT_CMD  ; 01
                                GOTO    MainWaitStartState
_MainManualState                EQU     ($-MainBranchTable)/_NEXT_CMD  ; 01
                                GOTO    MainManualState
_MainClockTestState             EQU     ($-MainBranchTable)/_NEXT_CMD  ; 01
                                GOTO    MainClockTestState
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
	                        CALL    InitStartButton
	                        CALL    InitStopButton
	                        CALL    InitManualButton
	                        CALL    InitK9_Button
	                        CALL    InitK1_Button
	                        CALL    InitK2_Button
	                        CALL    InitK3_Button
	                        CALL    InitN1_Button
				CLRF	ButtonFlag
;				CALL	ClearScreen
			CALL	SetScreenTo_d01

				CALL	SetStatusLED_To_Ready
; change state
                                MOVLW   _MainWaitStartState
                                CALL    SetMainProcessState
                                RETURN

;--------------------------------------------------------------------
MainWaitStartState:
				CALL	CheckManualButton
; check MANUAL button
				BTFSS	ManualButtonFlags,_ButtonCurrentlyPressed
				BRA	MainWaitStartState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStartButton
				BRA	MainWaitStartState01c
				BSF	ButtonFlag,_NotStartButton

				CALL	SetScreenManualMode
; change state
				CALL	SetStatusLED_To_Alarm

                                MOVLW   _MainManualState
                                CALL    SetMainProcessState
				BRA	MainWaitStartStateRet
MainWaitStartState01:
				BCF	ButtonFlag,_NotStartButton
				BRA	MainWaitStartState01c
MainWaitStartState01c:
;

MainWaitStartStateRet:
				RETURN

;--------------------------------------------------------------------
MainManualState:
				CALL	CheckN1_Button
; check N1 button
				BTFSS	N1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState01
; check flag (first entry)
				BTFSC	ButtonFlag,_NotN1_Button
				BRA	MainManualState01c
				BSF	ButtonFlag,_NotN1_Button
				BTG	REG_DD18,_REG_DD18_N1_Green
				CALL	UpdateREG_DD18
				BRA	MainManualState01c
MainManualState01:
				BCF	ButtonFlag,_NotN1_Button
				BRA	MainManualState01c
MainManualState01c:

				CALL	CheckK3_Button
; check K3 button
				BTFSS	K3_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState02
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK3_Button
				BRA	MainManualState02c
				BSF	ButtonFlag,_NotK3_Button
				BTG	REG_DD18,_REG_DD18_K3_Green
				CALL	UpdateREG_DD18
				BRA	MainManualState02c
MainManualState02:
				BCF	ButtonFlag,_NotK3_Button
				BRA	MainManualState02c
MainManualState02c:
;
				CALL	CheckK2_Button
; check K2 button
				BTFSS	K2_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState03
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK2_Button
				BRA	MainManualState03c
				BSF	ButtonFlag,_NotK2_Button
				BTG	REG_DD18,_REG_DD18_K2_Green
				CALL	UpdateREG_DD18
				BRA	MainManualState03c
MainManualState03:
				BCF	ButtonFlag,_NotK2_Button
				BRA	MainManualState03c
MainManualState03c:
;
				CALL	CheckK1_Button
; check K1 button
				BTFSS	K1_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState04
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK1_Button
				BRA	MainManualState04c
				BSF	ButtonFlag,_NotK1_Button
				BTG	REG_DD18,_REG_DD18_K1_Green
				CALL	UpdateREG_DD18
				BRA	MainManualState04c
MainManualState04:
				BCF	ButtonFlag,_NotK1_Button
				BRA	MainManualState04c
MainManualState04c:

				CALL	CheckK9_Button
; check K9 button
				BTFSS	K9_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState05
; check flag (first entry)
				BTFSC	ButtonFlag,_NotK9_Button
				BRA	MainManualState05c
				BSF	ButtonFlag,_NotK9_Button
				BTG	REG_DD17,_REG_DD17_K9_Green
				CALL	UpdateREG_DD17
				BRA	MainManualState05c
MainManualState05:
				BCF	ButtonFlag,_NotK9_Button
				BRA	MainManualState05c
MainManualState05c:

				CALL	CheckStopButton
; check Stop button
				BTFSS	StopButtonFlags,_ButtonCurrentlyPressed
				BRA	MainManualState06
; check flag (first entry)
				BTFSC	ButtonFlag,_NotStopButton
				BRA	MainManualState06c
				BSF	ButtonFlag,_NotStopButton
				CALL	EmergencyOff
	CALL	AlarmSoundOn
	MOVLW	_MainClockTestState
	CALL	SetMainProcessState
;		MOVLW	0xA5
;		CALL	CriticalErrorHalt
				BRA	MainManualState06c
MainManualState06:
				BCF	ButtonFlag,_NotStopButton
				BRA	MainManualState06c
MainManualState06c:


MainManualStateRet:
				RETURN


;--------------------------------------------------------------------
MainClockTestState:
                                CALL    ReadCurrentTime
                                CALL    DisplayHHMMSS

                                CALL    UpdateDecimalPoint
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
; Set screen to "------"
SetScreenManualMode:
                                CALL    GetSym_Minus
                                MOVWF   LED_Digit5
                                MOVWF   LED_Digit4
                                MOVWF   LED_Digit3
                                MOVWF   LED_Digit2
                                MOVWF   LED_Digit1
                                MOVWF   LED_Digit0
                                RETURN

;--------------------------------------------------------------------
SetStatusLED_To_Off:
				MOVLW	0x00
				MOVWF	StatusLED_State
				RETURN
;--------------------------------------------------------------------
SetStatusLED_To_Ready:
				MOVLW	0x05
				MOVWF	StatusLED_State
				RETURN

;--------------------------------------------------------------------
SetStatusLED_To_Alarm:
				MOVLW	0x06
				MOVWF	StatusLED_State
				RETURN
;--------------------------------------------------------------------
N1_Off:
				BCF	REG_DD18,_REG_DD18_N1_Green
				GOTO	UpdateREG_DD18

;--------------------------------------------------------------------
N1_On:
				BCF	REG_DD18,_REG_DD18_N1_Green
				GOTO	UpdateREG_DD18
;--------------------------------------------------------------------
UpdateREG_DD17:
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
;$$$
CriticalErrorHalt:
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

				CALL	SetStatusLED_To_Alarm
				CALL	EmergencyOff
; enable flash for all screen
				MOVLW	(1<<0)|(1<<1)|(1<<2)|(1<<3)|(1<<4)|(1<<5)|(1<<6)
				MOVWF	LED_EnableFlashFlags
CriticalErrorHaltLoop:
				CALL	LED_Refresh
				CALL	ProcessStatusLED
				GOTO	CriticalErrorHaltLoop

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
			BSF	T2CON,TMR2ON
			RETURN

#if 0
;--------------------------------------------------------------------
ManualMode:
			CALL	CheckStartButton
			CALL	CheckStopButton
			CALL	CheckManualButton
			CALL	CheckK9_Button
			CALL	CheckK1_Button
			CALL	CheckK2_Button
			CALL	CheckK3_Button
			CALL	CheckN1_Button

			BTFSS	StartButtonFlags,_ButtonCurrentlyPressed
			BRA	ManualMode01
; check flag (first entry)
			BTFSC	ButtonFlag,_NotStartButton
			BRA	ManualMode01f
			BSF	ButtonFlag,_NotStartButton
			BTG	LATC,_PC_STATUS_LED
			BRA	ManualMode01f
ManualMode01:
			BCF	ButtonFlag,_NotStartButton
			BRA	ManualMode01f
ManualMode01f:
			

			RETURN
#endif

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

				END

