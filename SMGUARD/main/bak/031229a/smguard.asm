; Date: 2003-1220a
;------- Project 'SMGUARD main part' -------
; Status: in progress
; Schema: 2003-1125

#define VERSION_STRING01	'0'
#define VERSION_STRING02	'3'
#define VERSION_STRING03	'1'
#define VERSION_STRING04	'2'
#define VERSION_STRING05	'2'
#define VERSION_STRING06	'0'
#define VERSION_STRING07	'a'

#define CLOCK	D'7372800'
#define	PIC18F252	1

#define HW_RX_INTERRUPT	1
#define HW_TX_INTERRUPT	0

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0
#define USE_PLL	0

;#define	PROGRAM_MEMORY_BLOCK_0	0x200
;#define	PROGRAM_MEMORY_BLOCK_1	0x2000

			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H

#if USE_PLL
	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HSPLL_OSC_1H
#else
	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H
#endif

;__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_27_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
;	__CONFIG	_CONFIG2H, _WDT_OFF_2H & _WDTPS_128_2H
; enable PWM on RB3
	__CONFIG	_CONFIG3H, _CCP2MX_OFF_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
;	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;	__CONFIG	_CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

	__CONFIG	_CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H
	__CONFIG	_CONFIG7H, _EBTRB_ON_7H
; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

;--------------------------------------------------------------------

			ORG	0000h
			GOTO	StartBoot

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

			ORG	0x0008

			GOTO	Start_0x0500+_NEXT_CMD
;			bra	HighInt		; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

			ORG	0x0018
			GOTO	Start_0x0500+_NEXT_CMD*2
;--------------------------------------------------------------------
#if 0
IntHandleLow:
; Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.
		CBLOCK	0x080
		WREG_TEMP	;variable used for context saving 
		STATUS_TEMP	;variable used for context saving
		BSR_TEMP	;variable used for context saving
		ENDC

		CBLOCK	0x000
		EXAMPLE		;example of a variable in access RAM
		ENDC
#endif

;--------------------------------------------------------------------
PowerOnInit:
				MOVLB	0x00
; reset control register
				BCF	RCON,IPEN	; Disable priority levels on interrupts (16CXXX Compatibility mode)
;				BSF	RCON,IPEN	; Enable priority levels on interrupts (16CXXX Compatibility mode)

; initialize PORTA
				MOVLW	(1<<_NotBlueLED)
				MOVWF	LATB
; select AN0 as analogue input
; CHS2=0, CHS1=0, CHS0=0
; Fosc/32
; ADCS2=0,ADCS1=1,ADCS0=0
; Enable ADC
; ADON=1
				MOVLW	(1<<ADON)|(1<<ADCS1)
				MOVWF	ADCON0
; right justified result
; ADFM=1
; AN0, AN1 - analogue inputs, AN3=Vref+, AN2=Vref-
; PCFG3=1,PCFG2=1,PCFG1=0,PCFG0=1
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
				MOVWF	ADCON1
				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				MOVLW	_Init_B
				MOVWF	TRISB
; initialize PORTC
				MOVLW	_Init_C
				MOVWF	TRISC
; 
				CLRF	INTCON
; Disable Timer0 interrupt
;				BCF	INTCON,T0IE
; stop timer0
				BCF	T0CON,TMR0ON

; set low priority for INT1, INT2
				BCF	INTCON3,INT1IP
				BCF	INTCON3,INT2IP

#if 0
; interrupt on rising edge (for INT0)
				BSF	INTCON2,INTEDG0
; interrupt on rising edge (for INT1)
				BSF	INTCON2,INTEDG1
; interrupt on rising edge (for INT2)
				BSF	INTCON2,INTEDG2
#endif
				RETURN
;--------------------------------------------------------------------
StartBoot:
#include		"bootldr.asm"
			GOTO	Start_0x0500
;--------------------------------------------------------------------
; Bootloader:
			ORG	0x0500
Start_0x0500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	Start		; IntHandleLow
;--------------------------------------------------------------------
IntHandle:
			MOVFF	STATUS,Int_KeepSTATUS	; save STATUS register
			MOVFF	WREG,Int_KeepWREG	; save working register
			MOVFF	BSR,Int_KeepBSR		; save BSR register

			MOVFF	FSR2H,Int_KeepFSR2H	; save FSR2
			MOVFF	FSR2L,Int_KeepFSR2L	;
			MOVFF	PCLATH,Int_KeepPCLATH
			MOVFF	PCLATU,Int_KeepPCLATU

; check if have TMR0 overflow interrupt
			BTFSS	INTCON,T0IF
			BRA	IntHandle01
; TMR0 overflow
; disable TMR0 and clear event
		RCALL	DS1820_ProcessHandler
		BCF	INTCON,T0IF
IntHandle01:
			CALL	RX_TX_IntHandle

; check INT0 event
		MOVLB	(AlarmSensorFlags>>8)
	 		BTFSS	INTCON,INT0IF
			BRA	IntHandle02a
;		MOVLB	(AlarmSensorFlags>>8)
			BSF	AlarmSensorFlags,_Sensor0_Event
;		MOVLB	0x00
			BCF	INTCON,INT0IF
IntHandle02a:
; check INT1 event
	 		BTFSS	INTCON3,INT1IF
			BRA	IntHandle02b
;		MOVLB	(AlarmSensorFlags>>8)
			BSF	AlarmSensorFlags,_Sensor1_Event
;		MOVLB	0x00
			BCF	INTCON3,INT1IF
IntHandle02b:
; check INT2 event
	 		BTFSS	INTCON3,INT2IF
			BRA	IntHandle02c
;		MOVLB	(AlarmSensorFlags>>8)
			BSF	AlarmSensorFlags,_Sensor2_Event
;		MOVLB	0x00
			BCF	INTCON,INT0IF
IntHandle02c:
		MOVLB	0x00

			MOVFF	Int_KeepPCLATU,PCLATU
			MOVFF	Int_KeepPCLATH,PCLATH
			MOVFF	Int_KeepFSR2L,FSR2L	; restore FSR
			MOVFF	Int_KeepFSR2H,FSR2H

			MOVFF	Int_KeepBSR,BSR		; restore BSR register
			MOVFF	Int_KeepWREG,WREG	; restore working register
			MOVFF	Int_KeepSTATUS,STATUS	; restore STATUS register
			RETFIE	;	FAST

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***

		GOTO	Start
;		RETFIE	FAST

;--------------------------------------------------------------------
; Main program
Start:
			MOVLB	0x00
			CLRWDT
			CALL	PowerOnInit
			CALL	IntEE_Init

			BCF	AlarmFlags,_BusyOnDS1820
			CALL	InitHW_SerialTX_RX

			CALL	InitSerial
#if !DEBUG
			CALL	PowerupDelay
; check start type (power-on, WDT reset, stack error etc)
; and show result by flashing LED
			CALL	CheckStartupType
#endif

;--------------------------------------------------------------------
			CALL	VerifyEE_Config

			CALL	ProcessME_Init
			CALL	ProcessME_LED_Init
			CALL	ProcessUser_Init
			CALL	ProcessUserLED_Init
			CALL	ProcessBatteryInit
			CALL	ProcessBATTERY_LED_Init
			CALL	ME_SourcePowerMonitorInit
			CALL	ME_BatteryPowerMonitorInit
			CALL	DetectTerminalActivityInit
; EnableInterrupts
			BSF	INTCON,GIEH

;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
			CLRWDT
			CALL	ProcessME

; sends current char to terminal from TTX_Buffer
			CALL	TTX_SendProcess

			CALL	ProcessME
			CALL	ProcessME_LED
			CLRWDT

			CALL	ProcessUser
			CALL	ProcessUserLED
			CLRWDT

			CALL	ProcessBattery

			CALL	ProcessBatteryLED
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			GOTO	TerminalMenu
			BRA	MainLoop

;--------------------------------------------------------------------
#INCLUDE		"eeprom.asm"
;--------------------------------------------------------------------
; also adds result text to display on terminal
; in: DSSIGN, DSMAG
; in: FSR1-string address
; out: [FSR1] - zero-terminated string
;  or 'NA' if error
ConvertTemperatureToText:
; keep FSR1
			MOVFF	FSR1H,EnvKeepFSR1H
			MOVFF	FSR1L,EnvKeepFSR1L
; verify tempareture data range
			MOVLW	0xFF
			SUBWF	DSSIGN,w
			BNZ	ConvertTemperatureToTextVP
; '-' sign
; verify [0x92..0xFF]
			MOVLW	0x92
			SUBWF	DSMAG,w
			BNC	ConvertTemperatureToTextError
; valid '-' range
			MOVLW	'-'
			MOVWF	POSTINC1
; get result from table
			MOVLW	HIGH	DS1820_TableMinus
			MOVWF	TBLPTRH
			MOVLW	LOW	DS1820_TableMinus
			MOVWF	TBLPTRL
			BRA	ConvertTemperatureNxt
ConvertTemperatureToTextVP:
; verify valid '+' range [0x00..0xFA]
			MOVLW	0xFA+1
			SUBWF	DSMAG,w
			BC	ConvertTemperatureToTextError
; valid '+' range
			MOVLW	'+'
			MOVWF	POSTINC1
; get result from table
			MOVLW	HIGH	DS1820_TablePlus
			MOVWF	TBLPTRH
			MOVLW	LOW	DS1820_TablePlus
			MOVWF	TBLPTRL
ConvertTemperatureNxt:
; *2 (element size)
			MOVF	DSMAG,w
			ADDWF	TBLPTRL,f
			MOVLW	0x00
			ADDWFC	TBLPTRH,f

			MOVF	DSMAG,w
			ADDWF	TBLPTRL,f
			MOVLW	0x00
			ADDWFC	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVFF	WREG,EnvTemperatureD

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVFF	WREG,EnvTemperatureI
; we have valid result

; show temperature (exlude leading zeroes)
			MOVFF	EnvTemperatureI,WREG
			SWAPF	WREG,w
			ANDLW	0x0F
			BZ	ConvertTemperatureToTextVP1
			CALL	ConvertHexToChar
			MOVWF	POSTINC1
ConvertTemperatureToTextVP1:
			MOVFF	EnvTemperatureI,WREG
			ANDLW	0x0F
			BZ	ConvertTemperatureToTextVP2
			CALL	ConvertHexToChar
			MOVWF	POSTINC1
ConvertTemperatureToTextVP2:
			MOVFF	EnvTemperatureD,WREG
			SWAPF	WREG,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	POSTINC1
			MOVLW	'.'
			MOVWF	POSTINC1
			MOVFF	EnvTemperatureD,WREG
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	POSTINC1
			BRA	ConvertTemperatureToTextTZ
ConvertTemperatureToTextError:
			MOVLW	'N'
			MOVWF	POSTINC1
			MOVLW	'A'
			MOVWF	POSTINC1
ConvertTemperatureToTextTZ:
			MOVLW	0x00
			MOVWF	POSTINC1
			BRA	ConvertTemperatureToTextRet
ConvertTemperatureToTextRet:
; restore FSR
			MOVFF	EnvKeepFSR1L,FSR1L
			MOVFF	EnvKeepFSR1H,FSR1H
			CALL	QT_DisplayMessage
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
; restore FSR again
			MOVFF	EnvKeepFSR1L,FSR1L
			MOVFF	EnvKeepFSR1H,FSR1H
			RETURN
;--------------------------------------------------------------------
; Adds message to display on the terminal
; in: [FSR1] - zero -terminated message
QT_DisplayMessage:

QT_DisplayMessage01:
				MOVF	POSTINC1,w
				BZ	QT_DisplayMessageRet
				CALL	QT_SendChar
				BRA	QT_DisplayMessage01
QT_DisplayMessageRet:
				RETURN

;--------------------------------------------------------------------
DS1820_ProcessHandler:
				MOVLW	_NumberOfDS1820_ProcStates
				SUBWF	DS1820_ProcessState,w			; W:=State-nn
				BC	DS1820_BranchError		; C=0 if (-)
				MOVF	DS1820_ProcessState,w
#if _NEXT_CMD_REL==2
				ADDWF	DS1820_ProcessState,w
#else
		ERROR
#endif
				MOVWF	InterruptDS1820_Temp

				MOVLW	LOW DS1820_Branch_Table	;
				ADDWF	InterruptDS1820_Temp,f		;
				MOVLW	HIGH DS1820_Branch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	InterruptDS1820_Temp,w		
				MOVWF	PCL			; load computed offset in PCL
; aling to the nn00 address
;			ORG	(($>>8)+1)*D'256'
DS1820_Branch_Table:
_DS1820_Init			EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_Init
_DS1820_StartReset		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartReset
_DS1820_StopReset		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StopReset
_DS1820_ReadPresense01		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_ReadPresense01
_DS1820_ReadPresense02		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_ReadPresense02
_DS1820_StartCmd01		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmd01
_DS1820_StartCmd02		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmd02
_DS1820_Wait			EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_Wait
_DS1820_StartCmdRead00		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmdRead00
_DS1820_StartCmdRead01		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmdRead01
_DS1820_StartCmdRead02		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmdRead02
_DS1820_StartReset02		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartReset02
_DS1820_StopReset02		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StopReset02
_DS1820_StartCmd03		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmd03
_DS1820_StartCmd04		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_StartCmd04
_DS1820_FinishedOk		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_FinishedOk
_DS1820_FinishedError		EQU	($-DS1820_Branch_Table)/_NEXT_CMD_REL
				BRA	DS1820_FinishedError
DS1820_BranchTable_End		EQU	$
_NumberOfDS1820_ProcStates	EQU	(DS1820_BranchTable_End-DS1820_Branch_Table)/_NEXT_CMD_REL
DS1820_BranchError:		
				RETURN

;--------------------------------------------------------------------
DS1820_Init:
				BCF	Flag,_DS1820_TemperatureValid

				BSF	AlarmFlags,_BusyOnDS1820
				RCALL	DS1820_StartReset
; Set high priority to TMR0 interrupt
;				BSF	INTCON2,TMR0IP
; Set low priority to TMR0 interrupt
				BCF	INTCON2,TMR0IP
; Enable Timer0 interrupt
				BSF	INTCON,T0IE
				RETURN
;--------------------------------------------------------------------
DS1820_StartReset:
				CLRF	DSMAG
				CLRF	DSSIGN
; set MASTER LOW
				BCF	DSTRIS,_DS1820
				BCF	DSPORT,_DS1820
; change state
				MOVLW	_DS1820_StopReset
				MOVWF	DS1820_ProcessState
				RCALL	PreloadTMR0_500us
				RETURN
;--------------------------------------------------------------------
DS1820_StopReset:
; set MASTER HIZ
				BSF	DSTRIS,_DS1820
; change state
				MOVLW	_DS1820_ReadPresense01
				MOVWF	DS1820_ProcessState
				RCALL	PreloadTMR0_60us
				RETURN
;--------------------------------------------------------------------
DS1820_ReadPresense01:
; read data (should be LOW)
				BTFSC	DSPORT,_DS1820
				BRA	DS1820_ReadPresense01_Err
; change state
				MOVLW	_DS1820_ReadPresense02
				MOVWF	DS1820_ProcessState
;				RCALL	PreloadTMR0_500us
				RCALL	PreloadTMR0_720us
				BRA	DS1820_ReadPresense01_Ret
; no presense pulse detected
DS1820_ReadPresense01_Err:
;		CALL	BatteryLEDoff
#if 0
				RCALL	PreloadTMR0_NextTry
; start over
				MOVLW	_DS1820_StartReset
				MOVWF	DS1820_ProcessState
#else
; set MASTER HIZ
				BSF	DSTRIS,_DS1820
; change state
				MOVLW	_DS1820_FinishedError
				MOVWF	DS1820_ProcessState
#endif
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_ReadPresense01_Ret
DS1820_ReadPresense01_Ret:
				RETURN
;--------------------------------------------------------------------
DS1820_ReadPresense02:
; read data (should be HIGH)
				BTFSS	DSPORT,_DS1820
				BRA	DS1820_ReadPresense02_Err
;
; change state
;		CALL	BatteryLEDon
				MOVLW	_DS1820_StartCmd01
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0xCC			; Skip PROM command
				MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_ReadPresense02_Ret
; no presense pulse detected
DS1820_ReadPresense02_Err:
#if 0
;		CALL	BatteryLEDoff
				RCALL	PreloadTMR0_NextTry
; start over
				MOVLW	_DS1820_StartReset
				MOVWF	DS1820_ProcessState
#else
; set MASTER HIZ
				BSF	DSTRIS,_DS1820
; change state
				MOVLW	_DS1820_FinishedError
				MOVWF	DS1820_ProcessState
#endif
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_ReadPresense02_Ret
DS1820_ReadPresense02_Ret:
				RETURN
;--------------------------------------------------------------------
DS1820_StartCmd01:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
				RCALL	DS_SendCurrentBit
				BZ	DS1820_StartCmd01_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd01_Ret
DS1820_StartCmd01_Fin:
; change state
				MOVLW	_DS1820_StartCmd02
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0x44			; START CONVERT command
				MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter

				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd01_Ret
DS1820_StartCmd01_Ret:
				RETURN

;--------------------------------------------------------------------
DS1820_StartCmd02:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
				RCALL	DS_SendCurrentBit
				BZ	DS1820_StartCmd02_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd02_Ret
DS1820_StartCmd02_Fin:
; change state
				MOVLW	_DS1820_Wait
				MOVWF	DS1820_ProcessState
; init parameters
				RCALL	PreloadTMR0_1s
				BRA	DS1820_StartCmd02_Ret
DS1820_StartCmd02_Ret:
				RETURN

;--------------------------------------------------------------------
DS1820_Wait:
; change state
				MOVLW	_DS1820_StartCmdRead00
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0x00
				MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter

				RCALL	PreloadTMR0_1000us
				RETURN
;--------------------------------------------------------------------
DS1820_StartCmdRead00:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
				RCALL	DS_ReadCurrentBit
				BZ	DS1820_StartCmdRead00_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_Fin:
; got STATUS result
				MOVFF	DS1820_ReadData,WREG
				SUBLW	0xFF
				BNZ	DS1820_StartCmdRead00_NotReady
; DS1820 is READY
; change state
				MOVLW	_DS1820_StartReset02
				MOVWF	DS1820_ProcessState

				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_NotReady:
; set MASTER HIZ
				BSF	DSTRIS,_DS1820
; change state
				MOVLW	_DS1820_FinishedError
				MOVWF	DS1820_ProcessState

				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmdRead00_Ret
DS1820_StartCmdRead00_Ret:
				RETURN

;--------------------------------------------------------------------
DS1820_StartReset02:
; set MASTER LOW
				BCF	DSTRIS,_DS1820
				BCF	DSPORT,_DS1820
; change state
				MOVLW	_DS1820_StopReset02
				MOVWF	DS1820_ProcessState
				RCALL	PreloadTMR0_500us
				RETURN
;--------------------------------------------------------------------
DS1820_StopReset02:
; set MASTER HIZ
				BSF	DSTRIS,_DS1820
; change state
				MOVLW	_DS1820_StartCmd03
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0xCC			; Skip PROM command
				MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
;				RCALL	PreloadTMR0_500us
				RCALL	PreloadTMR0_720us
				RETURN
;--------------------------------------------------------------------
DS1820_StartCmd03:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
				RCALL	DS_SendCurrentBit
				BZ	DS1820_StartCmd03_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd03_Ret
DS1820_StartCmd03_Fin:
; change state
				MOVLW	_DS1820_StartCmd04
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0xBE			; READ SCRATCHPAD command
				MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter

				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd03_Ret
DS1820_StartCmd03_Ret:
				RETURN

;--------------------------------------------------------------------
DS1820_StartCmd04:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
				RCALL	DS_SendCurrentBit
				BZ	DS1820_StartCmd04_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd04_Ret
DS1820_StartCmd04_Fin:
; change state
				MOVLW	_DS1820_StartCmdRead01
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0x00
				MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter

				RCALL	PreloadTMR0_1000us
;				BRA	DS1820_StartCmd04_Ret
DS1820_StartCmd04_Ret:
				RETURN

;--------------------------------------------------------------------
DS1820_StartCmdRead01:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
		CALL	DS_ReadCurrentBit
				BZ	DS1820_StartCmdRead01_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd01_Ret
DS1820_StartCmdRead01_Fin:
; got MAGNITUDE result
				MOVFF	DS1820_ReadData,WREG
				MOVWF	DSMAG
; change state
				MOVLW	_DS1820_StartCmdRead02
				MOVWF	DS1820_ProcessState
; init parameters
				MOVLW	0x00
				MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter

				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmdRead01_Ret
DS1820_StartCmdRead01_Ret:
				RETURN
;--------------------------------------------------------------------
DS1820_StartCmdRead02:
; set data LOW
				BCF	DSPORT,_DS1820
				BCF	DSTRIS,_DS1820
				RCALL	DS_ReadCurrentBit
				BZ	DS1820_StartCmdRead02_Fin
; continue to process next bits
				MOVFF	WREG,DS1820_BitCounter
;
				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmd02_Ret
DS1820_StartCmdRead02_Fin:
; got DSSIGN result
				MOVFF	DS1820_ReadData,WREG
				MOVWF	DSSIGN
; set MASTER HIZ
				BSF	DSTRIS,_DS1820
; change state
				MOVLW	_DS1820_FinishedOk
				MOVWF	DS1820_ProcessState

				RCALL	PreloadTMR0_1000us
				BRA	DS1820_StartCmdRead02_Ret
DS1820_StartCmdRead02_Ret:
				RETURN

;--------------------------------------------------------------------
DS1820_FinishedOk:
; stop timer0
				BCF	T0CON,TMR0ON
; Disable Timer0 interrupt
;				BCF	INTCON,T0IE
				BCF	AlarmFlags,_BusyOnDS1820

				BSF	Flag,_DS1820_TemperatureValid
; do nothing
				RETURN
;--------------------------------------------------------------------
DS1820_FinishedError:
; stop timer 0
				BCF	T0CON,TMR0ON
; Disable Timer0 interrupt
;				BCF	INTCON,T0IE
				BCF	Flag,_DS1820_TemperatureValid
; set free flag
				BCF	AlarmFlags,_BusyOnDS1820
; do nothing
				RETURN

;--------------------------------------------------------------------
PreloadTMR0_NextTry:
; set TIMER0 to 16-bit mode (int. clock)
#if USE_PLL
			MOVLW	(1<<T0PS0)
#else
			MOVLW	(1<<PSA)
#endif
			MOVWF	T0CON
; Preload Timer0 to 5000us  @ 7.3728MHz 
_TMR0_5000us		EQU	(D'65536'-D'5000'*D'1000'/D'543')
			MOVLW	HIGH	_TMR0_5000us
			MOVWF	TMR0H
			MOVLW	LOW	_TMR0_5000us
			MOVWF	TMR0L
; start timer 0
			BSF	T0CON,TMR0ON
			RETURN

;--------------------------------------------------------------------
PreloadTMR0_60us:
; set TIMER0 to 16-bit mode (int. clock)
#if USE_PLL
		MOVLW	(1<<T0PS0)
#else
		MOVLW	(1<<PSA)
#endif
		MOVWF	T0CON
; Preload Timer0 to 60us @ 7.3728MHz
_TMR0_60us	EQU	(D'65536'-D'60'*D'1000'/D'543')
		MOVLW	HIGH	_TMR0_60us
		MOVWF	TMR0H
		MOVLW	LOW	_TMR0_60us
		MOVWF	TMR0L
; start timer0
		BSF	T0CON,TMR0ON
		RETURN

;--------------------------------------------------------------------
PreloadTMR0_500us:
; set TIMER0 to 16-bit mode (int. clock)
#if USE_PLL
		MOVLW	(1<<T0PS0)
#else
		MOVLW	(1<<PSA)
#endif
		MOVWF	T0CON
; Preload Timer0 to 500us @ 7.3728MHz
_TMR0_500us	EQU	(D'65536'-D'500'*D'1000'/D'543')
		MOVLW	HIGH	_TMR0_500us
		MOVWF	TMR0H
		MOVLW	LOW	_TMR0_500us
		MOVWF	TMR0L
; Start timer0
		BSF	T0CON,TMR0ON
		RETURN
;--------------------------------------------------------------------
PreloadTMR0_720us:
; set TIMER0 to 16-bit mode (int. clock)
#if USE_PLL
		MOVLW	(1<<T0PS0)
#else
		MOVLW	(1<<PSA)
#endif
		MOVWF	T0CON
; Preload Timer0 to 720us @ 7.3728MHz
_TMR0_720us	EQU	(D'65536'-D'720'*D'1000'/D'543')
		MOVLW	HIGH	_TMR0_720us
		MOVWF	TMR0H
		MOVLW	LOW	_TMR0_720us
		MOVWF	TMR0L
; start timer 0
		BSF	T0CON,TMR0ON
		RETURN
;--------------------------------------------------------------------
PreloadTMR0_1000us:
; set TIMER0 to 16-bit mode (int. clock)
#if USE_PLL
		MOVLW	(1<<T0PS0)
#else
		MOVLW	(1<<PSA)
#endif
		MOVWF	T0CON
; Preload Timer0 to 100us @ 7.3728MHz
_TMR0_1000us	EQU	(D'65536'-D'1000'*D'1000'/D'543')
		MOVLW	HIGH	_TMR0_1000us
		MOVWF	TMR0H
		MOVLW	LOW	_TMR0_1000us
		MOVWF	TMR0L
; start timer 0
		BSF	T0CON,TMR0ON
		RETURN
;--------------------------------------------------------------------
PreloadTMR0_1s:
; set TIMER0 to 16-bit mode (int. clock)
		MOVLW	(1<<T0PS2)|(1<<T0PS1)|(1<<T0PS0)	; (1<<PSA)
		MOVWF	T0CON
; Preload Timer0 to 1s @ 7.3728MHz
#if USE_PLL
_TMR0_1sX256	EQU	(D'65536'-D'28800'*D'1000'/D'543')
#else
_TMR0_1sX256	EQU	(D'65536'-D'7200'*D'1000'/D'543')
#endif
		MOVLW	HIGH	_TMR0_1sX256
		MOVWF	TMR0H
		MOVLW	LOW	_TMR0_1sX256
		MOVWF	TMR0L
; start timer 0
		BSF	T0CON,TMR0ON
		RETURN

;--------------------------------------------------------------------
; in/out: DS1820_Command
; mod: DS1820_DelayValue
DS_SendCurrentBit:
; delay 1us min
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; check if data=1 then set HIGH
				MOVFF	DS1820_Command,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_Command
				BTFSC	STATUS,C
				BSF	DSPORT,_DS1820
#if USE_PLL
; Delay 60us min (222 cmd @ 7.3728MHz)
				MOVLW	D'22'*4
#else
; Delay 60us min (111 cmd @ 7.3728MHz)
				MOVLW	D'22'
#endif
				MOVWF	DS1820_DelayValue
DS1820_StartCmd01_Dly:
;				NOP
				CLRWDT
				NOP
				DECFSZ	DS1820_DelayValue,f
				BRA	DS1820_StartCmd01_Dly	; *5
; set data HIGHZ
				BSF	DSTRIS,_DS1820
; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				RETURN
;--------------------------------------------------------------------
; in/out: DS1820_ReadData
; mod: DS1820_BitCounter
; mod: DS1820_DelayValue
DS_ReadCurrentBit:
; delay 1us min
#if USE_PLL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
#endif
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; set HighZ
				BSF	DSTRIS,_DS1820
; delay 1us min
#if USE_PLL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
#endif
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; Read data
				BCF	STATUS,C
				BTFSC	DSPORT,_DS1820
				BSF	STATUS,C

				MOVFF	DS1820_ReadData,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_ReadData

#if USE_PLL
				MOVLW	D'22'*4
#else
; Delay 60us min (111 cmd @ 7.3728MHz)
				MOVLW	D'22'
#endif
				MOVWF	DS1820_DelayValue
DS1820_StartCmdRead01_Dly:
				CLRWDT
				NOP
				DECFSZ	DS1820_DelayValue,f
				BRA	DS1820_StartCmdRead01_Dly	; *5

; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				RETURN

;--------------------------------------------------------------------
; checks validity of EEPROM configuration and set default config if needed
VerifyEE_Config:
; verify EEPROM checksum
			MOVLW	HIGH	_EEe_ChecksumH
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ChecksumH
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			SUBLW	HIGH	_EEe_ChecksumValue
			BTFSS	STATUS,Z
			GOTO	VerifyEE_ConfigChecksumError
			MOVLW	LOW _EEe_ChecksumL
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			SUBLW	LOW	_EEe_ChecksumValue
			BTFSS	STATUS,Z
			GOTO	VerifyEE_ConfigChecksumError
VerifyEE_ConfigRead:
; checksum verified ok
; Read EEPROM parameters
; read "TraceME_Commands"
			MOVLW	HIGH	_EEe_TraceME_CommandsFlag
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW _EEe_TraceME_CommandsFlag
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	TraceToTerminalFlag,_TraceME_CommandsFlag
			BTFSS	STATUS,Z
			BSF	TraceToTerminalFlag,_TraceME_CommandsFlag
; read "TraceDebugMessages"
			MOVLW	HIGH	_EEe_TraceDebugMessagesFlag
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceDebugMessagesFlag
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BTFSS	STATUS,Z
			BSF	TraceToTerminalFlag,_TraceDebugMessagesFlag
; read "TraceME_Responses"
			MOVLW	HIGH	_EEe_TraceME_Responses
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceME_Responses
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	TraceToTerminalFlag,_TraceME_ResponsesFlag
			BTFSS	STATUS,Z
			BSF	TraceToTerminalFlag,_TraceME_ResponsesFlag
; read "TraceME_ProcessChange"
			MOVLW	HIGH	_EEe_TraceME_ProcessChange
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceME_ProcessChange
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	TraceToTerminalFlag,_TraceME_ProcessChangeFlag
			BTFSS	STATUS,Z
			BSF	TraceToTerminalFlag,_TraceME_ProcessChangeFlag
; read "TraceBatteryProcessChange"
			MOVLW	HIGH	_EEe_TraceBatteryProcessChange
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceBatteryProcessChange
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	TraceToTerminalFlag,_TraceBatteryProcessChangeFlag
			BTFSS	STATUS,Z
			BSF	TraceToTerminalFlag,_TraceBatteryProcessChangeFlag
; read "TraceBatteryParameters"
			MOVLW	HIGH	_EEe_TraceBatteryParameters
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceBatteryParameters
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BTFSS	STATUS,Z
			BSF	TraceToTerminalFlag,_TraceBatteryParametersFlag
; read "NotifyonLowBattery"
			MOVLW	HIGH	_EEe_NotifyOnLowBattery
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnLowBattery
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00

			MOVLB	0x01
			BCF	BatteryPowerMonitorFlag,_NotifyOnLowBattery,BANKED
			BTFSS	STATUS,Z
			BSF	BatteryPowerMonitorFlag,_NotifyOnLowBattery,BANKED
			MOVLB	0x00
; read "BatteryLevelLow"
			MOVLW	HIGH	_EEe_BatteryLevelLow
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_BatteryLevelLow
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	(BatteryLevelLow>>8)
			MOVWF	BatteryLevelLow,BANKED
			MOVLB	0x00
; read "BatteryLevelMinOk"
			MOVLW	HIGH	_EEe_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	(BatteryLevelMinOk>>8)
			MOVWF	BatteryLevelMinOk,BANKED
			MOVLB	0x00
; read "NotifyOnPowerLoss"
			MOVLW	HIGH	_EEe_NotifyOnPowerLoss
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnPowerLoss
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00

			MOVLB	PowerMonitorFlag>>8
			BCF	PowerMonitorFlag,_NotifyOnPowerLoss,BANKED
			BTFSS	STATUS,Z
			BSF	PowerMonitorFlag,_NotifyOnPowerLoss,BANKED
			MOVLB	0x00
; read "NotifyOnPowerRestore"
			MOVLW	HIGH	_EEe_NotifyOnPowerRestore
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnPowerRestore
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00

			MOVLB	PowerMonitorFlag>>8
			BCF	PowerMonitorFlag,_NotifyOnPowerRestore,BANKED
			BTFSS	STATUS,Z
			BSF	PowerMonitorFlag,_NotifyOnPowerRestore,BANKED
			MOVLB	0x00
; read "PowerLossCountdown"
			MOVLW	HIGH	_EEe_PowerLossCountdown
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_PowerLossCountdown
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	PowerLossCountdown>>8
			MOVWF	PowerLossCountdown,BANKED
			MOVLB	0x00
; read "PowerRestoreCountdown"
			MOVLW	HIGH	_EEe_PowerRestoreCountdown
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_PowerRestoreCountdown
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	PowerRestoreCountdown>>8
			MOVWF	PowerRestoreCountdown,BANKED
			MOVLB	0x00
; read "NotifyOnLowME_Battery"
			MOVLW	HIGH	_EEe_NotifyOnLowME_Battery
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnLowME_Battery
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00

			MOVLB	ME_BatteryMonitorFlag>>8
			BCF	ME_BatteryMonitorFlag,_NotifyOnLowME_Battery,BANKED
			BTFSS	STATUS,Z
			BSF	ME_BatteryMonitorFlag,_NotifyOnLowME_Battery,BANKED
			MOVLB	0x00
; read "ME_BatteryLevelLow"
			MOVLW	HIGH	_EEe_ME_BatteryLevelLow
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ME_BatteryLevelLow
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	(ME_BatteryLevelLow>>8)
			MOVWF	ME_BatteryLevelLow,BANKED
			MOVLB	0x00
; read "ME_BatteryLevelMinOk"
			MOVLW	HIGH	_EEe_ME_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ME_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	(ME_BatteryLevelMinOk>>8)
			MOVWF	ME_BatteryLevelMinOk,BANKED
			MOVLB	0x00
; read "NotifyOnHighTemperature"
			MOVLW	HIGH	_EEe_NotifyOnHighTemperature
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnHighTemperature
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00

			MOVLB	EnvTemperatureMonitorFlag>>8
			BCF	EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperature,BANKED
			BTFSS	STATUS,Z
			BSF	EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperature,BANKED
			MOVLB	0x00
; read "NotifyOnLowTemperature"
			MOVLW	HIGH	_EEe_NotifyOnLowTemperature
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnLowTemperature
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00

			MOVLB	EnvTemperatureMonitorFlag>>8
			BCF	EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperature,BANKED
			BTFSS	STATUS,Z
			BSF	EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperature,BANKED
			MOVLB	0x00
; read "TemperatureThresholdHigh"
			MOVLW	HIGH	_EEe_TemperatureThresholdHigh
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TemperatureThresholdHigh
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	TemperatureThresholdHigh>>8
			MOVWF	TemperatureThresholdHigh,BANKED
			MOVLB	0x00
; read "TemperatureThresholdLow"
			MOVLW	HIGH	_EEe_TemperatureThresholdLow
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TemperatureThresholdLow
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	TemperatureThresholdLow>>8
			MOVWF	TemperatureThresholdLow,BANKED
			MOVLB	0x00
; read "TemperatureDelta"
			MOVLW	HIGH	_EEe_TemperatureDelta
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TemperatureDelta
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVLB	TemperatureDelta>>8
			MOVWF	TemperatureDelta,BANKED
			MOVLB	0x00
; read "UseOut0"
			MOVLW	HIGH	_EEe_UseOut0
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_UseOut0
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BTFSC	STATUS,Z
			BSF	TRIS_SENSOR2
			BTFSS	STATUS,Z
			BCF	TRIS_SENSOR2
; read "UseSensor0"
			MOVLW	HIGH	_EEe_UseSensor0
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_UseSensor0
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
		MOVLB	(AlarmSensorFlags>>8)
			BCF	AlarmSensorFlags,_Sensor0_Enabled,BANKED
			BTFSS	STATUS,Z
			BSF	AlarmSensorFlags,_Sensor0_Enabled,BANKED
		MOVLB	0x00
; read "UseSensor1"
			MOVLW	HIGH	_EEe_UseSensor1
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_UseSensor1
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
		MOVLB	(AlarmSensorFlags>>8)
			BCF	AlarmSensorFlags,_Sensor1_Enabled,BANKED
			BTFSS	STATUS,Z
			BSF	AlarmSensorFlags,_Sensor1_Enabled,BANKED
		MOVLB	0x00
; read "UseSensor2"
			MOVLW	HIGH	_EEe_UseSensor2
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_UseSensor2
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
		MOVLB	(AlarmSensorFlags>>8)
			BCF	AlarmSensorFlags,_Sensor2_Enabled,BANKED
			BTFSS	STATUS,Z
			BSF	AlarmSensorFlags,_Sensor2_Enabled,BANKED
		MOVLB	0x00
; check if UseSensor2=1, then should be (UseOut0=0, which is TRIS_SENSOR2=1) as prerequisite
		MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor2_Enabled)
			ANDWF	AlarmSensorFlags,w
		MOVLB	0x00
			BZ	V_EE_R01	; UseSensor2=0, nothing to check
; check prerequisite
			BTFSC	TRIS_SENSOR2
			BRA	V_EE_R01	; prerequisite is ok
; going to use Sensor2, however port configured for output, which is obviously wrong
; display warning message
			MOVLW	HIGH	Sensor2_ConfigErrorMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	Sensor2_ConfigErrorMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
V_EE_R01:
; read "DoNotSendSMS"
			MOVLW	HIGH	_EEe_DoNotSendSMS
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DoNotSendSMS
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BCF	ME_Flags,_DoNotSendSMS
			BTFSS	STATUS,Z
			BSF	ME_Flags,_DoNotSendSMS
; read "Sensor0_ActiveLevel"
			MOVLW	HIGH	_EEe_Sensor0_ActiveLevel
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor0_ActiveLevel
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
		MOVLB	(AlarmSensorFlags1>>8)
			BCF	AlarmSensorFlags1,_Sensor0_ActiveLevel
			BTFSS	STATUS,Z
			BSF	AlarmSensorFlags1,_Sensor0_ActiveLevel
		MOVLB	0x00
; read "Sensor1_ActiveLevel"
			MOVLW	HIGH	_EEe_Sensor1_ActiveLevel
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor1_ActiveLevel
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
		MOVLB	(AlarmSensorFlags1>>8)
			BCF	AlarmSensorFlags1,_Sensor1_ActiveLevel
			BTFSS	STATUS,Z
			BSF	AlarmSensorFlags1,_Sensor1_ActiveLevel
		MOVLB	0x00
; read "Sensor2_ActiveLevel"
			MOVLW	HIGH	_EEe_Sensor2_ActiveLevel
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor2_ActiveLevel
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
		MOVLB	(AlarmSensorFlags1>>8)
			BCF	AlarmSensorFlags1,_Sensor2_ActiveLevel
			BTFSS	STATUS,Z
			BSF	AlarmSensorFlags1,_Sensor2_ActiveLevel
		MOVLB	0x00
; read "Sensor0_AlarmDelay"
			MOVLW	HIGH	_EEe_Sensor0_AlarmDelay
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor0_AlarmDelay
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVFF	WREG,Sensor0_AlarmDelay
; read "ActivationDelay"
			MOVLW	HIGH	_EEe_ActivationDelay
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivationDelay
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			MOVFF	WREG,ActivationDelay
; all parameters are read
			BRA	VerifyEE_ConfigRet
ExtEE_WriteError:
			MOVLW	_ExtEE_ChecksumError
			GOTO	CriticalErrorReboot	; if miscompare

VerifyEE_ConfigChecksumError:
; display message on terminal
			MOVLW	HIGH	EE_ChecksumErrorMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	EE_ChecksumErrorMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
; initializing checksum
			MOVLW	HIGH _EEe_ChecksumH
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW _EEe_ChecksumH
			MOVFF	WREG,EE_AddressL
			MOVLW	HIGH	_EEe_ChecksumValue
			CALL	ExtEE_Write
			BNZ	ExtEE_WriteError

			MOVLW	HIGH	_EEe_ChecksumL
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ChecksumL
			MOVFF	WREG,EE_AddressL
			MOVLW	LOW	_EEe_ChecksumValue
			CALL	ExtEE_Write
			BNZ	ExtEE_WriteError
; set default parameters
; set empty device ID
			MOVLW	HIGH	_EEe_DeviceID
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeviceID
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set empty Service center number
			MOVLW	HIGH	_EEe_ServiceCenterNumber
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ServiceCenterNumber
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set empty Report Number
			MOVLW	_EEe_ReportNumber
			MOVFF	WREG,EE_AddressL
#if 1
		MOVLW	'0'
		CALL	ExtEE_Write
		CALL	IncEE_Address
#endif		
			MOVLW	0x00
			CALL	ExtEE_Write
; set "ActivateOutput0" to "ON0"
			MOVLW	HIGH	_EEe_ActivateOutput0
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivateOutput0
			MOVFF	WREG,EE_AddressL
			MOVLW	'O'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'N'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'0'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "ActivateOutput1" to "ON1"
			MOVLW	HIGH	_EEe_ActivateOutput1
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivateOutput1
			MOVFF	WREG,EE_AddressL
			MOVLW	'O'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'N'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'1'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "ActivateOutput2" to "ON2"
			MOVLW	HIGH	_EEe_ActivateOutput2
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivateOutput2
			MOVFF	WREG,EE_AddressL
			MOVLW	'O'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'N'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'2'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "DeactivateOutput0" to "OFF0"
			MOVLW	HIGH	_EEe_DeactivateOutput0
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeactivateOutput0
			MOVFF	WREG,EE_AddressL
			MOVLW	'O'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'F'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'F'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'0'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "Deactivate output1" to "OFF1"
			MOVLW	HIGH	_EEe_DeactivateOutput1
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeactivateOutput1
			MOVFF	WREG,EE_AddressL
			MOVLW	'O'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'F'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'F'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'1'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "DeactivateOutput2" to "OFF2"
			MOVLW	HIGH	_EEe_DeactivateOutput2
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeactivateOutput2
			MOVFF	WREG,EE_AddressL
			MOVLW	'O'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'F'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'F'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'2'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "NotifyOnActivationByButton" to 0x00
			MOVLW	HIGH	_EEe_NotifyOnActivationByButton
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnActivationByButton
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "NotifyOnActivationBySMS" to 0x00
			MOVLW	HIGH	_EEe_NotifyOnActivationBySMS
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnActivationBySMS
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "SMS_StringToArm" to "ARM"
			MOVLW	HIGH	_EEe_SMS_StringToArm
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToArm
			MOVFF	WREG,EE_AddressL
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'R'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'M'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "SMS_StringToDisarm" to "DISARM"
			MOVLW	HIGH	_EEe_SMS_StringToDisarm
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToDisarm
			MOVFF	WREG,EE_AddressL
			MOVLW	'D'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'I'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'R'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'M'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "SMS_StringToClear" to "CLEAR"
			MOVLW	HIGH	_EEe_SMS_StringToClear
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToClear
			MOVFF	WREG,EE_AddressL
			MOVLW	'C'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'L'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'E'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'R'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "SMS_StringToGetStatus" to "STATUS"
			MOVLW	HIGH	_EEe_SMS_StringToGetStatus
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToGetStatus
			MOVFF	WREG,EE_AddressL
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'T'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'T'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'U'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "SMS_StringArmed" to "ARMED"
			MOVLW	HIGH	_EEe_SMS_StringArmed
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringArmed
			MOVFF	WREG,EE_AddressL
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'R'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'M'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'E'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'D'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "SMS_StringDisarmed" to "DISARMED"
			MOVLW	HIGH	_EEe_SMS_StringDisarmed
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringDisarmed
			MOVFF	WREG,EE_AddressL
			MOVLW	'D'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'I'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'R'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'M'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'E'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'D'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "SMS_StringAlarm" to "ALARM"
			MOVLW	HIGH	_EEe_SMS_StringAlarm
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringAlarm
			MOVFF	WREG,EE_AddressL
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'L'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'A'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'R'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'M'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set "NumberOfCallsOnAlarm" to 0x00
			MOVLW	HIGH	_EEe_NumberOfCallsOnAlarm
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NumberOfCallsOnAlarm
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; additional parameters
; set "TraceME_Commands" to 0x00 (off)
			MOVLW	HIGH	_EEe_TraceME_CommandsFlag
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceME_CommandsFlag
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "TraceDebugMessages" to 0x00 (off)
			MOVLW	HIGH	_EEe_TraceDebugMessagesFlag
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceDebugMessagesFlag
			MOVFF	WREG,EE_AddressL
;			MOVLW	0x00
		MOVLW	0xFF
			CALL	ExtEE_Write
; set "TraceME_Responses" to 0x00 (off)
			MOVLW	HIGH	_EEe_TraceME_Responses
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceME_Responses
			MOVFF	WREG,EE_AddressL
;		MOVLW	0x00
		MOVLW	0xFF
			CALL	ExtEE_Write
; set "TraceME_ProcessChange" to 0x00 (off)
			MOVLW	HIGH	_EEe_TraceME_ProcessChange
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceME_ProcessChange
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "TraceBatteryProcessChange" to 0x00 (off)
			MOVLW	HIGH	_EEe_TraceBatteryProcessChange
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceBatteryProcessChange
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "TraceBatteryParameters" to 0x00 (off)
			MOVLW	HIGH	_EEe_TraceBatteryParameters
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TraceBatteryParameters
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "NotifyOnLowBattery" to 0x00 (off)
			MOVLW	HIGH	_EEe_NotifyOnLowBattery
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnLowBattery
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "BatteryLevelLow" to D'30'
			MOVLW	HIGH	_EEe_BatteryLevelLow
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_BatteryLevelLow
			MOVFF	WREG,EE_AddressL
			MOVLW	D'30'
			CALL	ExtEE_Write
; set "BatteryLevelMinOk" to D'30'
			MOVLW	HIGH	_EEe_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressL
			MOVLW	D'50'
			CALL	ExtEE_Write
; set "NotifyOnLowME_Battery" to 0x00 (off)
			MOVLW	HIGH	_EEe_NotifyOnLowME_Battery
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnLowME_Battery
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "ME_BatteryLevelLow" to D'30'
			MOVLW	HIGH	_EEe_ME_BatteryLevelLow
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ME_BatteryLevelLow
			MOVFF	WREG,EE_AddressL
			MOVLW	D'30'
			CALL	ExtEE_Write
; set "ME_BatteryLevelMinOk" to D'60'
			MOVLW	HIGH	_EEe_ME_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ME_BatteryLevelMinOk
			MOVFF	WREG,EE_AddressL
			MOVLW	D'60'
			CALL	ExtEE_Write
; set "NotifyOnLowTemperature" to 0x00 (off)
			MOVLW	HIGH	_EEe_NotifyOnLowTemperature
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnLowTemperature
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "NotifyOnHighTemperature" to 0x00 (off)
			MOVLW	HIGH	_EEe_NotifyOnHighTemperature
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnHighTemperature
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "TemperatureThresholdHigh" to D'50'
			MOVLW	HIGH	_EEe_TemperatureThresholdHigh
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TemperatureThresholdHigh
			MOVFF	WREG,EE_AddressL
			MOVLW	D'50'
			CALL	ExtEE_Write
; set "TemperatureThresholdLow" to D'0'
			MOVLW	HIGH	_EEe_TemperatureThresholdLow
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TemperatureThresholdLow
			MOVFF	WREG,EE_AddressL
			MOVLW	D'0'
			CALL	ExtEE_Write
; set "TemperatureDelta" to D'2'
			MOVLW	HIGH	_EEe_TemperatureDelta
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_TemperatureDelta
			MOVFF	WREG,EE_AddressL
			MOVLW	D'2'
			CALL	ExtEE_Write
; set "NotifyOnPowerLoss" to 0x00 (off)
			MOVLW	HIGH	_EEe_NotifyOnPowerLoss
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnPowerLoss
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "NotifyOnPowerRestore" to 0x00 (off)
			MOVLW	HIGH	_EEe_NotifyOnPowerRestore
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_NotifyOnPowerRestore
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write
; set "PowerLossCountdown" to D'1'
			MOVLW	HIGH	_EEe_PowerLossCountdown
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_PowerLossCountdown
			MOVFF	WREG,EE_AddressL
			MOVLW	D'1'
			CALL	ExtEE_Write
; set "PowerRestoreCountdown" to D'1'
			MOVLW	HIGH	_EEe_PowerRestoreCountdown
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_PowerRestoreCountdown
			MOVFF	WREG,EE_AddressL
			MOVLW	D'1'
			CALL	ExtEE_Write
; set empty ReportNumberToCall
			MOVLW	HIGH	_EEe_ReportNumberToCall
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ReportNumberToCall
			MOVFF	WREG,EE_AddressL
			MOVLW	0x00
			CALL	ExtEE_Write

; reset flag _DoNotSendSMS
			MOVLW	HIGH	_EEe_DoNotSendSMS
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DoNotSendSMS
			MOVFF	WREG,EE_AddressL
			CLRW
			CALL	ExtEE_Write
; Set Sensor0_ActiveLevel to 1
			MOVLW	HIGH	_EEe_Sensor0_ActiveLevel
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor0_ActiveLevel
			MOVFF	WREG,EE_AddressL
			MOVLW	0xFF
			CALL	ExtEE_Write
; Set Sensor1_ActiveLevel to 1
			MOVLW	HIGH	_EEe_Sensor1_ActiveLevel
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor1_ActiveLevel
			MOVFF	WREG,EE_AddressL
			MOVLW	0xFF
			CALL	ExtEE_Write
; Set Sensor2_ActiveLevel to 1
			MOVLW	HIGH	_EEe_Sensor2_ActiveLevel
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor2_ActiveLevel
			MOVFF	WREG,EE_AddressL
			MOVLW	0xFF
			CALL	ExtEE_Write
; set Sensor0_Message to "S0"
			MOVLW	HIGH	_EEe_Sensor0_Message
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor0_Message
			MOVFF	WREG,EE_AddressL
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'0'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set Sensor1_Message to "S1"
			MOVLW	HIGH	_EEe_Sensor1_Message
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor1_Message
			MOVFF	WREG,EE_AddressL
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'1'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set Sensor2_Message to "S2"
			MOVLW	HIGH	_EEe_Sensor2_Message
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor2_Message
			MOVFF	WREG,EE_AddressL
			MOVLW	'S'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	'2'
			CALL	ExtEE_Write
			CALL	IncEE_Address
			MOVLW	0x00		; zero-termination
			CALL	ExtEE_Write
; set Sensor0_AlarmDelay to 0x01
			MOVLW	HIGH	_EEe_Sensor0_AlarmDelay
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor0_AlarmDelay
			MOVFF	WREG,EE_AddressL
			MOVLW	0x01
			CALL	ExtEE_Write
; set ActivationDelay to D'10'
			MOVLW	HIGH	_EEe_ActivationDelay
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivationDelay
			MOVFF	WREG,EE_AddressL
			MOVLW	D'10'
			CALL	ExtEE_Write

; read all necessary parameters from EEPROM
			GOTO	VerifyEE_ConfigRead
VerifyEE_ConfigRet:
			RETURN
;--------------------------------------------------------------------
; Select desired Bank of the external EEPROM
; in: W=bank number (00..7F) for 24LC16B
;EEe_SelectBank:
;			MOVFF	WREG,EE_AddressH
;			RETURN
;--------------------------------------------------------------------
; Select Bank 00 of the external EEPROM
;EEe_SelectBank00:
;			MOVLW	0x00
;			MOVFF	WREG,EE_AddressH
;			RETURN
;--------------------------------------------------------------------
; Select Bank 01 of the external EEPROM
;EEe_SelectBank01:
;			MOVLW	0x01
;			MOVFF	WREG,EE_AddressH
;			RETURN
;--------------------------------------------------------------------
; update flag according to current port state
DetectTerminalActivityInit:
			BCF	TraceToTerminalFlag,_TRX_PortStatePrev
			BTFSC	PORTC,_TRX
			BSF	TraceToTerminalFlag,_TRX_PortStatePrev
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data on serial port detected
DetectTerminalActivity:
; get current port state
			BCF	Flag,_Success
			BTFSC	PORTC,_TRX
			BSF	Flag,_Success
; compare with previous state
			MOVLW	0x00
			BTFSC	Flag,_Success
			XORLW	0xFF
			BTFSC	TraceToTerminalFlag,_TRX_PortStatePrev
			XORLW	0xFF
			BTFSS	STATUS,Z
			GOTO	TerminalActivityDetected
			BCF	STATUS,Z
			RETLW	0xFF
TerminalActivityDetected:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; Fixed Timing:
; USER process
ProcessBattery:
				MOVLW	_NumberOfBatteryProcessStates
				SUBWF	BATTERY_ProcessState,w			; W:=State-nn
				BC	BATTERY_BranchError		; C=0 if (-)
				MOVF	BATTERY_ProcessState,w
#if _NEXT_CMD_REL==2
				ADDWF	BATTERY_ProcessState,w
#else
		ERROR
#endif
				MOVWF	OffsetL

				MOVLW	LOW BATTERY_Branch_Table	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH BATTERY_Branch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
BATTERY_Branch_Table:
_BATTERY_InitState		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_InitState		; 0
_BATTERY_DisconnectInput01	EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_DisconnectInput01
_BATTERY_DisconnectInput02	EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_DisconnectInput02
_BATTERY_ConnectAN0		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_ConnectAN0
_BATTERY_StartAN0		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_StartAN0
_BATTERY_GetAN0			EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_GetAN0
_BATTERY_ConnectAN1		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_ConnectAN1
_BATTERY_StartAN1		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_StartAN1
_BATTERY_GetAN1			EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_GetAN1
_BATTERY_ConnectAN2		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_ConnectAN2
_BATTERY_StartAN2		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_StartAN2
_BATTERY_GetAN2			EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_GetAN2
_BATTERY_ConnectAN4		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_ConnectAN4
_BATTERY_StartAN4		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_StartAN4
_BATTERY_GetAN4			EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_GetAN4
_BATTERY_CalculateData		EQU	($-BATTERY_Branch_Table)/_NEXT_CMD_REL
				BRA	BATTERY_CalculateData
BATTERY_BranchTable_End		EQU	$
_NumberOfBatteryProcessStates	EQU	(BATTERY_BranchTable_End-BATTERY_Branch_Table)/_NEXT_CMD_REL
BATTERY_BranchError:		
; System error
				MOVLW	_BATTERY_BranchError	; error code
				GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
ProcessBatteryInit:
				MOVLW	_BATTERY_InitState
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BATTERY_InitState:
; hardware PWM init and set to OFF
; ??? clear timer2
			CLRF	TMR2
; set PWM period
;			MOVLW	0xFF	; 0xFF - T is about 140mks @ 7.3728MHz
;			MOVLW	0x3F	; 0x3F - T is about 40mks
			MOVLW	0x9F	; 0x9F - T is about 80mks
			MOVWF	PR2
			BCF	T2CON,T2CKPS1
;			BSF	T2CON,T2CKPS1	; 1x -Prescaler is 16
#if USE_PLL
; Set prescaler 1:4
			BSF	T2CON,T2CKPS0	; 01 - Prescaler is 4
#else
; set prescaler 1:1
			BCF	T2CON,T2CKPS0
#endif
			BCF	T2CON,TOUTPS0
			BCF	T2CON,TOUTPS1
			BCF	T2CON,TOUTPS2
			BCF	T2CON,TOUTPS3
; enable PWM mode
			MOVLW	(1<<CCP2M3)|(1<<CCP2M2)
; reset DC2B1, DC2B2
			MOVWF	CCP2CON
; enable timer2
			BSF	T2CON,TMR2ON
;
; set duty cycle
			CALL	PWM_LevelInit

; init variables
			MOVLW	0x00	; D'256'
			MOVWF	ADC_SampleCounter

			CLRF	V_SourceADC_H
			CLRF	V_SourceADC_L

			CLRF	V_Batt_In_ADC_H
			CLRF	V_Batt_In_ADC_L

			CLRF	V_Batt_ADC_H
			CLRF	V_Batt_ADC_L

			CALL	ClearBatteryDataSum
; change state
				MOVLW	_BATTERY_DisconnectInput01
				MOVWF	BATTERY_ProcessState
; init subprocess
			CALL	ProcessBatteryMainInit
			CALL	ResetBatteryCapacity
			RETURN

;--------------------------------------------------------------------
ClearBatteryDataSum:
			CLRF	SumV_Batt_In_ADC_G
			CLRF	SumV_Batt_In_ADC_H
			CLRF	SumV_Batt_In_ADC_L

			CLRF	SumV_Batt_ADC_G
			CLRF	SumV_Batt_ADC_H
			CLRF	SumV_Batt_ADC_L

			CLRF	SumV_SourceADC_G
			CLRF	SumV_SourceADC_H
			CLRF	SumV_SourceADC_L

			CLRF	SumT_Batt_ADC_G
			CLRF	SumT_Batt_ADC_H
			CLRF	SumT_Batt_ADC_L
			RETURN
;--------------------------------------------------------------------
BATTERY_DisconnectInput01:
			CALL	PWM_LevelInit
; change state
			MOVLW	_BATTERY_DisconnectInput02
			MOVWF	BATTERY_ProcessState
			RETURN

;--------------------------------------------------------------------
BATTERY_DisconnectInput02:
; change state
			MOVLW	_BATTERY_ConnectAN0
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN0:
; initialize ADC
; set operating mode for PORTA - analog operations
; AN0, AN1, AN2, Vref+ (on AN3), AN4
; result is right-justified
			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG1)
			MOVWF	ADCON1

			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32
			MOVWF	ADCON0
; Enable current detect sensors (connect GND)
			BCF	LATA,_NotEnableCurrentDet

; change state
			MOVLW	_BATTERY_StartAN0
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_StartAN0:
			RCALL	ADC_Start
; change state
			MOVLW	_BATTERY_GetAN0
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_GetAN0:
			BTFSS	ADCON0,NOT_DONE
			BRA	BATTERY_GetAN0_02
;
			BRA	BATTERY_GetAN0_Ret
BATTERY_GetAN0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_SourceADC_H
			MOVF	ADRESL,w
			MOVWF	V_SourceADC_L
; check result range
			MOVLW	HIGH	D'1023'+1
			SUBWF	V_SourceADC_H,w
			BC	ADC_ResultOutOfRange
; result is OK

; get result from table
			MOVLW	HIGH	ADC_VoltageBCD_Data16
			MOVWF	TBLPTRH
			MOVLW	LOW	ADC_VoltageBCD_Data16
			MOVWF	TBLPTRL
; *2 (element size)
			MOVF	V_SourceADC_L,w
			ADDWF	TBLPTRL,f
			MOVF	V_SourceADC_H,w
			ADDWFC	TBLPTRH,f

			MOVF	V_SourceADC_L,w
			ADDWF	TBLPTRL,f
			MOVF	V_SourceADC_H,w
			ADDWFC	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	InputVoltageD

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	InputVoltageI
; we have valid result
; change state
			MOVLW	_BATTERY_ConnectAN1
			MOVWF	BATTERY_ProcessState

			BRA	BATTERY_GetAN0_Ret
ADC_ResultOutOfRange:
			MOVLW	_ADC_ResultOutOfRange
			CALL	CriticalError
			BRA	BATTERY_GetAN0_Ret
BATTERY_GetAN0_Ret:
			RETURN
;--------------------------------------------------------------------
BATTERY_ConnectAN1:
; initialize ADC
; set operating mode for PORTA - analog operations
; AN0, AN1, AN2, Vref+ (on AN3), AN4
; result is right-justified
			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG1)
			MOVWF	ADCON1
; connect AN1
			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<CHS0)	; OSC/32
			MOVWF	ADCON0
; remaining init is the same
; change state
			MOVLW	_BATTERY_StartAN1
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_StartAN1:
			RCALL	ADC_Start
; change state
			MOVLW	_BATTERY_GetAN1
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_GetAN1:
			BTFSS	ADCON0,NOT_DONE
			BRA	BATTERY_GetAN1_02
;
			BRA	BATTERY_GetAN1_Ret
BATTERY_GetAN1_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_Batt_In_ADC_H
			MOVF	ADRESL,w
			MOVWF	V_Batt_In_ADC_L
; check result range
			MOVLW	HIGH	(D'1023'+1)
			SUBWF	V_Batt_In_ADC_H,w
			BC	ADC_ResultOutOfRange
; result is OK
; we have valid result
; change state
			MOVLW	_BATTERY_ConnectAN2
			MOVWF	BATTERY_ProcessState

			BRA	BATTERY_GetAN1_Ret
BATTERY_GetAN1_Ret:
			RETURN

;--------------------------------------------------------------------
BATTERY_ConnectAN2:
; initialize ADC
; set operating mode for PORTA - analog operations
; AN0, AN1, AN2, Vref+ (on AN3), AN4
; result is right-justified
			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG1)
			MOVWF	ADCON1
; connect AN2
			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<CHS1)	; OSC/32
			MOVWF	ADCON0

			MOVLW	_BATTERY_StartAN2
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_StartAN2:
			RCALL	ADC_Start
; change state
			MOVLW	_BATTERY_GetAN2
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_GetAN2:
			BTFSS	ADCON0,NOT_DONE
			BRA	BATTERY_GetAN2_02
;
			BRA	BATTERY_GetAN2_Ret
BATTERY_GetAN2_02:
; get result
			MOVF	ADRESH,w
			MOVWF	V_Batt_ADC_H
			MOVF	ADRESL,w
			MOVWF	V_Batt_ADC_L
; check result range
			MOVLW	HIGH	(D'1023'+1)
			SUBWF	V_Batt_ADC_H,w
			BC	ADC_ResultOutOfRange
; result is OK
; we have valid result
; change state
			MOVLW	_BATTERY_ConnectAN4
			MOVWF	BATTERY_ProcessState

			BRA	BATTERY_GetAN2_Ret
BATTERY_GetAN2_Ret:
			RETURN

;--------------------------------------------------------------------
BATTERY_ConnectAN4:
; initialize ADC
; set operating mode for PORTA - analog operations
; AN0, AN1, AN2, Vref+ (on AN3), AN4
; result is right-justified
			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG1)
			MOVWF	ADCON1
; connect AN4
			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<CHS2)	; OSC/32
			MOVWF	ADCON0

			MOVLW	_BATTERY_StartAN4
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_StartAN4:
			RCALL	ADC_Start
; change state
			MOVLW	_BATTERY_GetAN4
			MOVWF	BATTERY_ProcessState
			RETURN
;--------------------------------------------------------------------
BATTERY_GetAN4:
			BTFSS	ADCON0,NOT_DONE
			BRA	BATTERY_GetAN4_02
;
			BRA	BATTERY_GetAN4_Ret
BATTERY_GetAN4_02:
; get result
			MOVF	ADRESH,w
			MOVWF	T_Batt_ADC_H
			MOVF	ADRESL,w
			MOVWF	T_Batt_ADC_L
; check result range
			MOVLW	HIGH	(D'1023'+1)
			SUBWF	T_Batt_ADC_H,w
			BC	ADC_ResultOutOfRange
; result is OK
; we have valid result
; change state
			MOVLW	_BATTERY_CalculateData
			MOVWF	BATTERY_ProcessState

			BRA	BATTERY_GetAN4_Ret
BATTERY_GetAN4_Ret:
			RETURN

;--------------------------------------------------------------------
ADC_Start:
; start ADC operations
			BSF	ADCON0,GO
			RETURN
;--------------------------------------------------------------------
BATTERY_CalculateData:
; add current voltage values to the sum
; source voltage
			MOVF	V_SourceADC_L,w
			ADDWF	SumV_SourceADC_L,f
			MOVF	V_SourceADC_H,w
			ADDWFC	SumV_SourceADC_H,f
			MOVLW	0x00
			ADDWFC	SumV_SourceADC_G,f
; Voltage on battery (before current detect sensor)
			MOVF	V_Batt_In_ADC_L,w
			ADDWF	SumV_Batt_In_ADC_L,f
			MOVF	V_Batt_In_ADC_H,w
			ADDWFC	SumV_Batt_In_ADC_H,f
			MOVLW	0x00
			ADDWFC	SumV_Batt_In_ADC_G,f
; Battery Voltage
			MOVF	V_Batt_ADC_L,w
			ADDWF	SumV_Batt_ADC_L,f
			MOVF	V_Batt_ADC_H,w
			ADDWFC	SumV_Batt_ADC_H,f
			MOVLW	0x00
			ADDWFC	SumV_Batt_ADC_G,f
; Battery temperature
			MOVF	T_Batt_ADC_L,w
			ADDWF	SumT_Batt_ADC_L,f
			MOVF	T_Batt_ADC_H,w
			ADDWFC	SumT_Batt_ADC_H,f
			MOVLW	0x00
			ADDWFC	SumT_Batt_ADC_G,f
;
			DECF	ADC_SampleCounter,f
			BTFSS	STATUS,Z		;
			GOTO	BATTERY_CalculateData01
; print result
; get result from table
			MOVLW	HIGH	ADC_VoltageBCD_Data16
			MOVWF	TBLPTRH
			MOVLW	LOW	ADC_VoltageBCD_Data16
			MOVWF	TBLPTRL
; *2 (element size)
			MOVF	SumV_SourceADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumV_SourceADC_G,w
			ADDWFC	TBLPTRH,f

			MOVF	SumV_SourceADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumV_SourceADC_G,w
			ADDWFC	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	SourceVoltageD

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	SourceVoltageI
; we have valid result
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	BATTERY_CalculateDataA
#if 1
; display input voltage
		MOVLW	'I'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar

		MOVF	SourceVoltageI,w
		CALL	DisplayHexValue
		MOVLW	'.'
		CALL	QT_SendChar
		MOVF	SourceVoltageD,w
		CALL	DisplayHexValue
#endif
BATTERY_CalculateDataA:
; Calculate Battery Input Voltage (before current sensor)
; get result from table
			MOVLW	HIGH	ADC_VoltageBCD_Data05
			MOVWF	TBLPTRH
			MOVLW	LOW	ADC_VoltageBCD_Data05
			MOVWF	TBLPTRL
; *2 (element size)
			MOVF	SumV_Batt_In_ADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumV_Batt_In_ADC_G,w
			ADDWFC	TBLPTRH,f

			MOVF	SumV_Batt_In_ADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumV_Batt_In_ADC_G,w
			ADDWFC	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BatteryInVoltageD

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BatteryInVoltageI
; we have valid result
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	BATTERY_CalculateDataB
#if 1
		MOVLW	' '
		CALL	QT_SendChar
		MOVLW	'A'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar
		MOVF	BatteryInVoltageI,w
		CALL	DisplayHexValue
		MOVLW	'.'
		CALL	QT_SendChar
		MOVF	BatteryInVoltageD,w
		CALL	DisplayHexValue

		MOVLW	' '
		CALL	QT_SendChar
#endif
BATTERY_CalculateDataB:
; Calculate Battery Voltage
; get result from table
			MOVLW	HIGH	ADC_VoltageBCD_Data05
			MOVWF	TBLPTRH
			MOVLW	LOW	ADC_VoltageBCD_Data05
			MOVWF	TBLPTRL
; *2 (element size)
			MOVF	SumV_Batt_ADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumV_Batt_ADC_G,w
			ADDWFC	TBLPTRH,f

			MOVF	SumV_Batt_ADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumV_Batt_ADC_G,w
			ADDWFC	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BatteryVoltageD

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BatteryVoltageI
; we have valid result
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	BATTERY_CalculateDataC
#if 1
		MOVLW	' '
		CALL	QT_SendChar
		MOVLW	'B'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar
		MOVF	BatteryVoltageI,w
		CALL	DisplayHexValue
		MOVLW	'.'
		CALL	QT_SendChar
		MOVF	BatteryVoltageD,w
		CALL	DisplayHexValue

		MOVLW	' '
		CALL	QT_SendChar
#endif
BATTERY_CalculateDataC:
; %%%%%%%%%%%%
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	BATTERY_CalculateDataD
; Calculate Battery Temperature
; check ADC range validity
_ADC_BatteryTempMin		EQU	D'381'-1
				MOVLW	HIGH	_ADC_BatteryTempMin
				SUBWF	SumT_Batt_ADC_G,w
				BNZ	BATTERY_CalculateDataC01
				MOVLW	LOW	_ADC_BatteryTempMin
				SUBWF	SumT_Batt_ADC_H,w
BATTERY_CalculateDataC01:
				BNC	BATTERY_CalculateDataC02
;  ADC (BatteryTemperature) > _ADC_BatteryTempMin
; ADC-=_ADC_BatteryTempMin
				MOVLW	LOW	_ADC_BatteryTempMin
				SUBWF	SumT_Batt_ADC_H,f
				MOVLW	HIGH	_ADC_BatteryTempMin
				SUBWFB	SumT_Batt_ADC_G,f
; continue
				BRA	BATTERY_CalculateDataC03
BATTERY_CalculateDataC02:
; ADC (BatteryTemperature) <= _ADC_BatteryTempMin
; set ADC to 0x0000
				MOVLW	0x00
				MOVWF	SumT_Batt_ADC_G
				MOVWF	SumT_Batt_ADC_H
;				BRA	BATTERY_CalculateDataC03
BATTERY_CalculateDataC03:

; get result from table
			MOVLW	HIGH	ADC_BattTempBCD_Data
			MOVWF	TBLPTRH
			MOVLW	LOW	ADC_BattTempBCD_Data
			MOVWF	TBLPTRL
; *1 (element size)
			MOVF	SumT_Batt_ADC_H,w
			ADDWF	TBLPTRL,f
			MOVF	SumT_Batt_ADC_G,w
			ADDWFC	TBLPTRH,f

; test - get table data
			TBLRD	*		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVFF	WREG,BatteryTemperatureI
; we have valid result
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	BATTERY_CalculateDataC
		MOVLW	' '
		CALL	QT_SendChar
		MOVLW	'T'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar
			MOVFF	BatteryTemperatureI,WREG
		CALL	DisplayHexValue

		MOVLW	' '
		CALL	QT_SendChar
BATTERY_CalculateDataD:
;%%%%%%%%%%%%%
; convert BatteryInVoltageI, BatteryInVoltageD to binary (BatteryInVoltageBinH, BatteryInVoltageBinL)
		MOVFF	BatteryInVoltageI,BCD_H
		MOVFF	BatteryInVoltageD,BCD_L
		CALL	BCD2BIN
		MOVFF	BinH,BatteryInVoltageBinH
		MOVFF	BinL,BatteryInVoltageBinL
; convert BatteryVoltageI, BatteryVoltageD to binary (BatteryVoltageBinH, BatteryVoltageBinL)
		MOVFF	BatteryVoltageI,BCD_H
		MOVFF	BatteryVoltageD,BCD_L
		CALL	BCD2BIN
		MOVFF	BinH,BatteryVoltageBinH
		MOVFF	BinL,BatteryVoltageBinL
; Calculate charge current = (BatteryInVoltageBin-BatteryVoltageBin)/(0.5) (*10mA)
; A=B-C			
		MOVF	BatteryVoltageBinH,w		;  Process the High Byte First
		SUBWF	BatteryInVoltageBinH,w		;
		MOVWF	ChargeCurrentH		;  Store the Result
		MOVF	BatteryVoltageBinL,w	;  Process the Low Byte
		SUBWF	BatteryInVoltageBinL,w	;
		MOVWF	ChargeCurrentL
		BTFSS	STATUS,C		;  If "subwf"
		DECF	ChargeCurrentH,f	; 
; *2
			BCF	STATUS,C
			RLCF	ChargeCurrentL,f
			RLCF	ChargeCurrentH,f
; if charge current<0 then set it to zero
			BTFSS	ChargeCurrentH,7
			BRA	ValidChargeCurrentResult
			CLRF	ChargeCurrentL
			CLRF	ChargeCurrentH
ValidChargeCurrentResult:
			BTFSS	TraceToTerminalFlag,_TraceBatteryParametersFlag
			BRA	BATTERY_CalculateDataE
		MOVLW	' '
		CALL	QT_SendChar
		MOVLW	'C'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar
		MOVF	ChargeCurrentH,w
		CALL	DisplayHexValue
		MOVLW	'.'
		CALL	QT_SendChar
		MOVF	ChargeCurrentL,w
		CALL	DisplayHexValue
#if 1
; display battery capacity
		MOVLW	' '
		CALL	QT_SendChar
		MOVLW	'c'
		CALL	QT_SendChar
		MOVLW	':'
		MOVFF	BatteryCapacity,WREG
		CALL	DisplayHexValue
#endif

		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
BATTERY_CalculateDataE:

; init variables
			MOVLW	0x00	; D'256'
			MOVWF	ADC_SampleCounter

; Subprocess
			CALL	ProcessBatteryMain

			CALL	ClearBatteryDataSum
; change state
			MOVLW	_BATTERY_ConnectAN0
			MOVWF	BATTERY_ProcessState
			BRA	BATTERY_CalculateDataRet
BATTERY_CalculateData01:
; change state
			MOVLW	_BATTERY_ConnectAN0
			MOVWF	BATTERY_ProcessState
BATTERY_CalculateDataRet:
			RETURN

;--------------------------------------------------------------------
; Maximum time allowed for ReplaceBattery mode
_ReplaceBatteryTimeout	EQU	D'3600'*D'10'	; for about 10 hours
;--------------------------------------------------------------------
SetBatteryChargeTimerRpl:
			MOVLW	HIGH	_ReplaceBatteryTimeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ReplaceBatteryTimeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode 1
_ChargeMode1_Timeout	EQU	D'3600'*D'6'
;--------------------------------------------------------------------
SetBatteryChargeTimerMode1:
			MOVLW	HIGH	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeMode1_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode T
_ChargeModeT_Timeout	EQU	D'3600'*D'3'
;--------------------------------------------------------------------
SetBatteryChargeTimerModeT:
			MOVLW	HIGH	_ChargeModeT_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeModeT_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; Maximum time allowed for charge mode 2
_ChargeMode2_Timeout	EQU	D'3600'
;--------------------------------------------------------------------
SetBatteryChargeTimerMode2:
			MOVLW	HIGH	_ChargeMode2_Timeout
			MOVWF	BatteryChargeTimerH
			MOVLW	LOW	_ChargeMode2_Timeout
			MOVWF	BatteryChargeTimerL
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if countdown finished
DecBatteryChargeTimer:
; check for 0xFFFF
			INCF	BatteryChargeTimerH,w
			BNZ	DecBatteryChargeTimerRet
			INCF	BatteryChargeTimerH,w
			BNZ	DecBatteryChargeTimerRet
; counting finished
			BSF	STATUS,Z
			RETURN
			DECF	BatteryChargeTimerL,f
			INCF	BatteryChargeTimerL,w
			BTFSC	STATUS,Z
			DECF	BatteryChargeTimerH,f
DecBatteryChargeTimerRet:
			BCF	STATUS,Z
			RETLW	0xFF
			
;--------------------------------------------------------------------
; in: BCD_L,BCD_H
; out: BinH, BinL
BCD2BIN:
			CLRF	BinH
			CLRF	BinL
			SWAPF	BCD_H,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH
; *10
			RCALL	Multiply10

			MOVF	BCD_H,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH
; *10
			RCALL	Multiply10

			SWAPF	BCD_L,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH
; *10
			RCALL	Multiply10

			MOVF	BCD_L,w
			ANDLW	0x0F
; +
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH

			RETURN
;--------------------------------------------------------------------
; in: BinH,BinL
; out: BinH,BinL
; mod: temp, temp1
Multiply10:
			MOVFF	BinH,temp
			MOVFF	BinL,temp1
; *2
			BCF	STATUS,C
			RLCF	BinL,f
			RLCF	BinH,f
; *2
			BCF	STATUS,C
			RLCF	BinL,f
			RLCF	BinH,f
; +1
			MOVF	temp1,w
			ADDWF	BinL,f
			BTFSC	STATUS,C
			INCF	BinH,f
			MOVF	temp,w
			ADDWF	BinH,f
; *2
			BCF	STATUS,C
			RLCF	BinL,f
			RLCF	BinH,f

			RETURN

;--------------------------------------------------------------------
; Fixed Timing:
; Battery Main process (subprocess)
ProcessBatteryMain:
#if 1
; check process state change
			MOVF	BatteryMainProcessStatePrev,w
			SUBWF	BatteryMainProcessState,w
			BZ	ProcessBatterySame
; process state changed
		BTFSS	TraceToTerminalFlag,_TraceBatteryProcessChangeFlag
		BRA	ProcessBatterySame
; trace this event
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'B'
		CALL	QT_SendChar
		MOVF	BatteryMainProcessStatePrev,w
		CALL	DisplayHexValue
		MOVLW	'>'
		CALL	QT_SendChar
		MOVF	BatteryMainProcessState,w
		CALL	DisplayHexValue
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar

		MOVFF	BatteryMainProcessState,BatteryMainProcessStatePrev
ProcessBatterySame:
#endif
				MOVLW	_NumberOfBatteryMainProcStates
				SUBWF	BatteryMainProcessState,w			; W:=State-nn
				BC	BATTERY_MainBranchError		; C=0 if (-)
				MOVF	BatteryMainProcessState,w
#if _NEXT_CMD_REL==2
				ADDWF	BatteryMainProcessState,w
#else
		ERROR
#endif
				MOVWF	OffsetL

				MOVLW	LOW BATTERY_MainBranch_Table	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH BATTERY_MainBranch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
BATTERY_MainBranch_Table:
_BatteryMainInitState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryMainInitState		; 0
_BatteryMainChkSrcVoltageState	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryMainChkSrcVoltageState	; 1
_CheckBatteryVoltageIdleState	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	CheckBatteryVoltageIdleState	; 2
_BatteryChargeMode1_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode1_State	; 3
_BatteryChargeMode2_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeMode2_State
_BatteryChargeModeT_State	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeModeT_State
_BatteryCharged			EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryCharged
_BatteryChargeErrorState	EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryChargeErrorState
_BatteryOverheatState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	BatteryOverheatState
_ReplaceBatteryState		EQU	($-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
				BRA	ReplaceBatteryState
BATTERY_MainBranchTable_End		EQU	$
_NumberOfBatteryMainProcStates	EQU	(BATTERY_MainBranchTable_End-BATTERY_MainBranch_Table)/_NEXT_CMD_REL
BATTERY_MainBranchError:		
; System error
				MOVLW	_BATTERY_MainBranchError	; error code
				GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
ProcessBatteryMainInit:
				MOVLW	_BatteryMainInitState
				MOVWF	BatteryMainProcessState
				RETURN
;--------------------------------------------------------------------
; in: BatteryVoltageI, BatteryVoltageD
; out: BatteryCapacity
CalculateBatteryCapacity:
				MOVF	BatteryVoltageI,w
				SUBLW	D'3'-1
				BC	CalculateBatteryCapacity00	;	<3
				MOVF	BatteryVoltageI,w
				SUBLW	D'4'-1
				BC	CalculateBatteryCapacityNN	;	<4
				MOVLW	D'99'
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacity00:
ResetBatteryCapacity:		; external entry
				MOVLW	0x00
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacityNN:
				MOVF	BatteryVoltageD,w
				MOVWF	BCD_L
				CLRF	BCD_H
				CALL	BCD2BIN
				MOVF	BinL,w
				BRA	CalculateBatteryCapacityFin
CalculateBatteryCapacityFin:
				MOVFF	WREG,BatteryCapacity
				RETURN
;--------------------------------------------------------------------
BatteryMainInitState:
				CALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryMainInitStateRet

				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
BatteryMainInitStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryMainChkSrcVoltageState:
				CALL	CheckInputVoltageValidity
				BNZ	BatteryMainChkSrcVoltageState00a
; external entry
PowerLossEntryPoint:
; power loss
				CALL	ClearSourcePowerPresenseFlag
				CALL	PWM_LevelInit

				CALL	CalculateBatteryCapacity
; check battery capacity
				MOVFF	BatteryCapacity,WREG
				SUBLW	D'50'
				BC	BatteryMainChkSrcVoltageState00d
; Battery capacity >= 50%
				MOVLW	_BATTERY_LED_OnBatteryOk
				MOVWF	BATTERY_LED_State
				BRA	BatteryMainChkSrcVoltageStateRet
BatteryMainChkSrcVoltageState00d:
; Battery capacity < 50%
				MOVLW	_BATTERY_LED_OnBatteryLow
				MOVWF	BATTERY_LED_State
				BRA	BatteryMainChkSrcVoltageStateRet

BatteryMainChkSrcVoltageState00a:
				CALL	CheckInputVoltageRange
				BNZ	BatteryMainChkSrcVoltageState00b
; source voltage is out of specified range
InvalidPowerEntryPoint:
				CALL	ClearSourcePowerPresenseFlag
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				CALL	CalculateBatteryCapacity
				BRA	BatteryMainChkSrcVoltageStateRet
; Source voltage is OK.
BatteryMainChkSrcVoltageState00b:
				CALL	SetSourcePowerPresenseFlag
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State

				MOVLW	_CheckBatteryVoltageIdleState
				MOVWF	BatteryMainProcessState
				BRA	BatteryMainChkSrcVoltageStateRet
BatteryMainChkSrcVoltageStateRet:
				RETURN
;--------------------------------------------------------------------
; out: zero flag is set if not valid range (7..15.99V)
CheckInputVoltageRange:
; Check for undervoltage
				MOVLW	0x07	;
				SUBWF	SourceVoltageI,w
				BC	CheckInputVoltageRange01
; Overvoltage (SourceVoltageI < 7V)
				BRA	CheckInputVoltageRangeErr
CheckInputVoltageRange01:
; Check for overvoltage
				MOVLW	0x16	;
				SUBWF	SourceVoltageI,w
				BNC	CheckInputVoltageRange02
; Overvoltage (SourceVoltageI >= 16V)
				CALL	PWM_LevelInit
				BRA	CheckInputVoltageRangeErr
; Input power is OK
CheckInputVoltageRange02:
				BCF	STATUS,Z
				RETLW	0xFF
CheckInputVoltageRangeErr:
				CALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
;--------------------------------------------------------------------
; out: zero flag is set if power loss
CheckInputVoltageValidity:
				MOVLW	0x05
				SUBWF	SourceVoltageI,w
				BC	CheckInputVoltageValidityRetOk
; SourceVoltageI < 5V
				CALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
CheckInputVoltageValidityRetOk:
				BCF	STATUS,Z
				RETLW	0xFF
				
;--------------------------------------------------------------------
CheckBatteryVoltageIdleState:
				CALL	CalculateBatteryCapacity
_ChargeCurrentIdle		EQU	0x0002+1
				MOVLW	HIGH	_ChargeCurrentIdle
				SUBWF	ChargeCurrentH,w
				BNZ	CheckBatteryVoltageIdleState01
				MOVLW	LOW	_ChargeCurrentIdle
				SUBWF	ChargeCurrentL,w
CheckBatteryVoltageIdleState01:
				BNC	CheckBatteryVoltageIdleState01e
; Charge current actually present however it should be none
; HARDWARE ERROR
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
ChargeErrorEntryPoint:
				CALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleState01e:
; zero ChargeCurrent confirmed OK
; check battery voltage low
_BatteryVoltageOverdischarge	EQU	0x0290
				MOVLW	HIGH	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageIdleState02
				MOVLW	LOW	_BatteryVoltageOverdischarge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState02:
				BNC	CheckBatteryVoltageIdleState02e
; Battery voltage > 2.9V
; check battery voltage high
_BatteryVoltageOvercharge	EQU	0x0420
				MOVLW	HIGH	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageIdleState03
				MOVLW	LOW	_BatteryVoltageOvercharge
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageIdleState03:
				BNC	CheckBatteryVoltageIdleState03e
; Battery voltage > 4.2V
; Overcharged
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	CheckBatteryVoltageIdleStateR
; Battery voltage < 2.9V
CheckBatteryVoltageIdleState02e:
; Overdischarged
				MOVLW	_BatteryChargeMode2_State
				MOVWF	BatteryMainProcessState
				MOVLW	_BATTERY_LED_Overdischarged
				MOVWF	BATTERY_LED_State
				CALL	ResetBatteryCapacity
				CALL	SetBatteryChargeTimerMode2
				BRA	CheckBatteryVoltageIdleStateR
; Battery voltage < 4.2V
CheckBatteryVoltageIdleState03e:
; battery voltage OK, prepare to charge mode 1
				CALL	SetBatteryChargeTimerMode1
				MOVLW	_BatteryChargeMode1_State
				MOVWF	BatteryMainProcessState
				CALL	PWM_LevelInit
; update LED
				MOVLW	_BATTERY_LED_ChargingHigh
				MOVWF	BATTERY_LED_State
				BRA	CheckBatteryVoltageIdleStateR
CheckBatteryVoltageIdleStateR:
				RETURN
;--------------------------------------------------------------------
; Returns zero flag set if overheat
CheckBatteryTemperature:
				CALL	CheckBatteryTempMaxAllowed
				BNZ	CheckBatteryTemperatureRet
; battery overheat
				CALL	PWM_LevelInit
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
				MOVLW	_BatteryOverheatState	; _BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

				MOVLW	HIGH	BatteryOverheatErrorMessage
				MOVWF	TBLPTRH
				MOVLW	LOW	BatteryOverheatErrorMessage
				MOVWF	TBLPTRL
				CALL	DisplayMessage
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTemperatureRet:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
BatteryChargeMode1_State:
				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BZ	BatteryChargeMode1_StateRet	; if overheat
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryChargeMode1_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeMode1_State00s:
				CALL	CheckInputVoltageRange
				BNZ	BatteryChargeMode1_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
BatteryChargeMode1_State01s:
;=========
_ChargeCurrentMode1max		EQU	_LiIonBatteryCapacity*7/D'10'/D'10' ; 0.7C *10mA
; if Current<_ChargeCurrentMode1max
				MOVLW	HIGH	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode1_State01b
				MOVLW	LOW	_ChargeCurrentMode1max
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1_State01b:
				BNC	BatteryChargeMode1_State01be
; Charge current is more then expected
;				CALL	PWM_LevelInit
;				CALL	BatteryChargeErrorStateInit
;				MOVLW	_BatteryChargeErrorState
;				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
;				BRA	BatteryChargeMode1_StateRet
; charge current is less than absolute maximum
BatteryChargeMode1_State01be:
;========
; check battery voltage
_BatteryVoltageChargeMode1Fin	EQU	0x0415
				MOVLW	HIGH	_BatteryVoltageChargeMode1Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeMode1_State00
				MOVLW	LOW	_BatteryVoltageChargeMode1Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode1_State00:
				BNC	BatteryChargeMode1_State00a
; Battery voltage > 4.15V
; High current charging finished - handover to constant voltage charging
				RCALL	DecPWM_Level
; 				CALL	PWM_LevelInit	; do not reset - just handover
; switch to small current charge
				MOVLW	_BatteryChargeModeT_State
				MOVWF	BatteryMainProcessState

				RCALL	SetBatteryChargeTimerModeT
; 
				MOVLW	_BATTERY_LED_ChargingLow
				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeMode1_StateRet
BatteryChargeMode1_State00a:

_ChargeCurrentMode1		EQU	_LiIonBatteryCapacity*4/D'10'/D'10' ; 0.4C *10mA
; if Current<_ChargeCurrentMode1
				MOVLW	HIGH	_ChargeCurrentMode1
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode1_State01
				MOVLW	LOW	_ChargeCurrentMode1
				SUBWF	ChargeCurrentL,w
BatteryChargeMode1_State01:
				BNC	BatteryChargeMode1_State01e
; Charge current is more then expected
				RCALL	DecPWM_Level
; check allowed time
		CALL	DecBatteryChargeTimer
		BZ	BatteryChargeMode1_Timeout
				BRA	BatteryChargeMode1_StateRet
; charge current is less than expected
BatteryChargeMode1_State01e:
				RCALL	IncPWM_Level
; check allowed time
		CALL	DecBatteryChargeTimer
		BZ	BatteryChargeMode1_Timeout
#if 0
				BNZ	BatteryChargeMode1_StateRet
; error
				CALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
#endif
				BRA	BatteryChargeMode1_StateRet
BatteryChargeMode1_Timeout:
				RCALL	SetReplaceBatteryState
				BRA	BatteryChargeMode1_StateRet
BatteryChargeMode1_StateRet:
				RETURN
;--------------------------------------------------------------------
; Replace Battery
SetReplaceBatteryState:
				MOVLW	_BATTERY_LED_ChargeError
				MOVWF	BATTERY_LED_State
				RCALL	SetBatteryChargeTimerRpl
				MOVLW	_ReplaceBatteryState
				MOVWF	BATTERY_ProcessState
				RETURN
;--------------------------------------------------------------------
BatteryOverheatState:
				CALL	CalculateBatteryCapacity
; do nothing
				RCALL	CheckBatteryTempNormal
				BNZ	BatteryOverheatStateRet
; battery temperature is OK now
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode1_StateRet
BatteryOverheatStateRet:
				RETURN

;--------------------------------------------------------------------
_BatteryTemperatureMaxAllowed	EQU	D'60'
; out: zero flag is set if overheat
CheckBatteryTempMaxAllowed:
				MOVFF	BatteryTemperatureI,WREG
				SUBLW	_BatteryTemperatureMaxAllowed+D'55'	; to use unsigned data
				BC	CheckBatteryTempMaxAllowed01
; Battery temp > max
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTempMaxAllowed01:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
_BatteryTemperatureNormal	EQU	D'30'
; out: zero flag is set if normal
CheckBatteryTempNormal:
				MOVFF	BatteryTemperatureI,WREG
				SUBLW	_BatteryTemperatureNormal+D'55'	; to use unsigned data
				BNC	CheckBatteryTempNormal01
; Battery temp <= normal
				BSF	STATUS,Z
				RETLW	0x00
CheckBatteryTempNormal01:
				BCF	STATUS,Z
				RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if overvoltage
CheckBatteryVoltageMaxAllowed:
; check battery voltage max allowed
_BatteryVoltageChargeModeMax	EQU	0x0420
				MOVLW	HIGH	_BatteryVoltageChargeModeMax
				SUBWF	BatteryVoltageI,w
				BNZ	CheckBatteryVoltageMaxAllowed0
				MOVLW	LOW	_BatteryVoltageChargeModeMax
				SUBWF	BatteryVoltageD,w
CheckBatteryVoltageMaxAllowed0:
				BNC	CheckBatteryVoltageMaxAllowed1
; Battery voltage > maximum allowed
				CALL	PWM_LevelInit
				BSF	STATUS,Z
				RETLW	0x00
; Battery voltage <= max
CheckBatteryVoltageMaxAllowed1:
				BCF	STATUS,Z
				RETLW	0xFF
;--------------------------------------------------------------------
BatteryChargeModeT_State:
				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BZ	BatteryChargeModeT_StateRet	; if overheat
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryChargeModeT_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryChargeModeT_State00s:
				CALL	CheckInputVoltageRange
				BNZ	BatteryChargeModeT_State01s
; source voltage is out of range
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	InvalidPowerEntryPoint
BatteryChargeModeT_State01s:
				CALL	CheckBatteryVoltageMaxAllowed
;				BZ	BatteryChargeModeT_Err
				BTFSC	STATUS,Z
				GOTO	BatteryOverchargedEntryPoint
; check battery voltage
_BatteryVoltageChargeModeT_Fin	EQU	0x0415
				MOVLW	HIGH	_BatteryVoltageChargeModeT_Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeModeT_State00
				MOVLW	LOW	_BatteryVoltageChargeModeT_Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeModeT_State00:
				BNC	BatteryChargeModeT_State00a
; Battery voltage > 4.15V
				RCALL	DecPWM_Level
				BRA	BatteryChargeModeT_State02
; Battery voltage <= 4.15V
BatteryChargeModeT_State00a:
				RCALL	IncPWM_Level
BatteryChargeModeT_State00b:
_ChargeCurrentModeT_max		EQU	_LiIonBatteryCapacity*6/D'10'/D'10' ; 0.6C *10mA
; if Current<_ChargeCurrentModeT
				MOVLW	HIGH	_ChargeCurrentModeT_max
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeModeT_State01
				MOVLW	LOW	_ChargeCurrentModeT_max
				SUBWF	ChargeCurrentL,w
BatteryChargeModeT_State01:
				BNC	BatteryChargeModeT_State01e
; Charge current is more then expected maximum
; error
BatteryChargeModeT_Err:
				MOVLW	_BATTERY_LED_Off
				MOVWF	BATTERY_LED_State
				GOTO	ChargeErrorEntryPoint
; charge current is less than expected maximum
BatteryChargeModeT_State01e:
; check allowed time
		CALL	DecBatteryChargeTimer
		BZ	BatteryChargeModeT_Timeout

				BRA	BatteryChargeModeT_StateRet
BatteryChargeModeT_State02:
; check if current reduced to 0.1C
; if OK then battery charged
; Finished
_ChargeCurrentModeT_FinHigh	EQU	_LiIonBatteryCapacity/D'10'/D'10'	; 0.1C *10mA
; if Current<_ChargeCurrentModeT
				MOVLW	HIGH	_ChargeCurrentModeT_FinHigh
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeModeT_State03
				MOVLW	LOW	_ChargeCurrentModeT_FinHigh
				SUBWF	ChargeCurrentL,w
BatteryChargeModeT_State03:
				BNC	BatteryChargeModeT_State03e
; Charge current is more then specified
; - charging in process
				BRA	BatteryChargeModeT_State00b
; charge current is less than expected
BatteryChargeModeT_State03e:
				CALL	PWM_LevelInit
				MOVLW	_BatteryCharged
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Ready
				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeModeT_StateRet
BatteryChargeModeT_Timeout:
				RCALL	SetReplaceBatteryState
;				BRA	BatteryChargeModeT_StateRet
BatteryChargeModeT_StateRet:
				RETURN
;--------------------------------------------------------------------
BatteryChargeMode2_State:
				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BZ	BatteryChargeMode2_StateRet	; if overheat
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryChargeMode2_State00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
; We have source power connected
BatteryChargeMode2_State00s:
				CALL	CheckInputVoltageRange
				BNZ	BatteryChargeMode2_State01s
; source voltage is out of range
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode2_StateRet
; source voltage is OK
BatteryChargeMode2_State01s:
				CALL	CheckBatteryVoltageMaxAllowed
				BZ	BatteryChargeMode2_Err

; check battery voltage
_BatteryVoltageChargeMode2Fin	EQU	0x0300
				MOVLW	HIGH	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargeMode2_State00
				MOVLW	LOW	_BatteryVoltageChargeMode2Fin
				SUBWF	BatteryVoltageD,w
BatteryChargeMode2_State00:
				BNC	BatteryChargeMode2_State00a
; Battery voltage > 3.0V
; Charging Finished
				CALL	PWM_LevelInit
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_State00a:

_ChargeCurrentMode2		EQU	D'13'	; *10mA
; if Current<_ChargeCurrentMode1
				MOVLW	HIGH	_ChargeCurrentMode2
				SUBWF	ChargeCurrentH,w
				BNZ	BatteryChargeMode2_State01
				MOVLW	LOW	_ChargeCurrentMode2
				SUBWF	ChargeCurrentL,w
BatteryChargeMode2_State01:
				BNC	BatteryChargeMode2_State01e
; Charge current is more then expected
				RCALL	DecPWM_Level
; check timer
			CALL	DecBatteryChargeTimer
			BZ	BatteryChargeMode2_Repl
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_Repl:
				CALL	SetReplaceBatteryState
				BRA	BatteryChargeMode2_StateRet
; charge current is less than expected
BatteryChargeMode2_State01e:
				RCALL	IncPWM_Level
; check timer
			CALL	DecBatteryChargeTimer
			BZ	BatteryChargeMode2_Repl
#if 0
; useful in checking power supply quality
				BNZ	BatteryChargeMode2_StateRet
; error
				CALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
#endif
;				MOVLW	_BATTERY_LED_Overdischarged
;				MOVWF	BATTERY_LED_State
				BRA	BatteryChargeMode2_StateRet
BatteryChargeMode2_Err:
BatteryOverchargedEntryPoint:
;				CALL	PWM_LevelInit
				CALL	BatteryChargeErrorStateInit
				MOVLW	_BatteryChargeErrorState
				MOVWF	BatteryMainProcessState
;
				MOVLW	_BATTERY_LED_Overcharged
				MOVWF	BATTERY_LED_State

				BRA	BatteryChargeMode1_StateRet
BatteryChargeMode2_StateRet:
				RETURN
;--------------------------------------------------------------------
ReplaceBatteryState:
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	ReplaceBatteryState00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
ReplaceBatteryState00s:

				CALL	DecBatteryChargeTimer
				BZ	ReplaceBatteryStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
ReplaceBatteryStateRet:
				RETURN

;--------------------------------------------------------------------
BatteryCharged:
				CALL	CalculateBatteryCapacity

				CALL	CheckBatteryTemperature
				BZ	BatteryChargedStateRet		; if overheat
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryCharged00s
; power loss
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
				GOTO	PowerLossEntryPoint
BatteryCharged00s:
; check battery voltage
_BatteryVoltageChargeBegin	EQU	0x0400
				MOVLW	HIGH	_BatteryVoltageChargeBegin
				SUBWF	BatteryVoltageI,w
				BNZ	BatteryChargedState01
				MOVLW	LOW	_BatteryVoltageChargeBegin
				SUBWF	BatteryVoltageD,w
BatteryChargedState01:
				BNC	BatteryChargedState01a
; Battery voltage > 4.0V
				CALL	PWM_LevelInit
				BRA	BatteryChargedStateRet
; Battery voltage <= 4.0V
BatteryChargedState01a:
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState

				BRA	BatteryChargedStateRet
BatteryChargedStateRet:
				RETURN
;--------------------------------------------------------------------
PWM_LevelInit:
				CLRF	PWM_Level
PWM_LevelUpdate:
				MOVF	PWM_Level,w
				MOVWF	CCPR2L
				RETURN

;-------------------------------------------------------------------
DecPWM_Level:
				DECF	PWM_Level,f
				MOVF	PWM_Level,w
				SUBLW	0xFF
				MOVLW	0x00
				BTFSC	STATUS,Z
				MOVWF	PWM_Level
				BRA	PWM_LevelUpdate
;--------------------------------------------------------------------
_MaxPWM_Level			EQU	0x7F
; out: zero flag is set if maximum reached
IncPWM_Level:
				INCF	PWM_Level,f
				MOVF	PWM_Level,w
				SUBLW	_MaxPWM_Level
				MOVLW	_MaxPWM_Level
				BTFSS	STATUS,C
				MOVWF	PWM_Level
			MOVF	PWM_Level,w
			MOVWF	CCPR2L
				SUBLW	_MaxPWM_Level
				RETLW	0x00

;--------------------------------------------------------------------
BatteryChargeErrorStateInit:
; set timeout
				MOVLW	D'32'
				MOVWF	BatteryTimeoutCounter
				RETURN

;--------------------------------------------------------------------
BatteryChargeErrorState:
; check source voltage
				CALL	CheckInputVoltageValidity
				BNZ	BatteryChargeErrorState00s
; power loss
				GOTO	PowerLossEntryPoint
BatteryChargeErrorState00s:
				DECF	BatteryTimeoutCounter,f
				BNZ	BatteryChargeErrorStateRet
; change state
				MOVLW	_BatteryMainChkSrcVoltageState
				MOVWF	BatteryMainProcessState
BatteryChargeErrorStateRet:
				RETURN

;--------------------------------------------------------------------
#INCLUDE	"butt_one.asm"


;--------------------------------------------------------------------
ProcessBATTERY_LED_Init:
			MOVLW	_BATTERY_LED_Off
			MOVWF	BATTERY_LED_State
			CALL	SetBATTERY_LED_OnTimeout
			CALL	ClearBATTERY_LED_ElapsedTime
			RETURN

;--------------------------------------------------------------------
ProcessME_LED_Init:
			RCALL	UpdateME_LED_Init
			RETURN
;--------------------------------------------------------------------
ProcessME_LED:
			CALL	UpdateME_LED
			RETURN
;--------------------------------------------------------------------
UpdateME_LED_Init:
			RCALL	SetME_LED_OnTimeout
			RCALL	ClearME_LED_ElapsedTime
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetME_LED_OffTimeout:
; check ME_LED_State range
			MOVLW	_MaxME_LED_State
			SUBWF	ME_LED_State,w
;			BTFSC	STATUS,C
			BC	SetME_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	ME_LED_OFF_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_LED_OFF_Table
			MOVWF	TBLPTRL
			BRA	SetME_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetME_LED_OnTimeout:
; check ME_LED_State range
			MOVLW	_MaxME_LED_State
			SUBWF	ME_LED_State,w
;			BTFSC	STATUS,C
			BC	SetME_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	ME_LED_ON_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_LED_ON_Table
			MOVWF	TBLPTRL
SetME_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
			MOVF	ME_LED_State,w
		ADDWF	ME_LED_State,w
		ADDWF	ME_LED_State,w
		ADDWF	ME_LED_State,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	ME_LED_TimeoutL

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	ME_LED_TimeoutH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	ME_LED_TimeoutG
			RETURN
;--------------------------------------------------------------------
SetME_LED_OnTimeout_Err:
		MOVLW	_ME_LED_StateOutOfRangeError
		CALL	CriticalErrorNQT
			RETURN
;--------------------------------------------------------------------
#if USE_PLL
_ME_LED_Unit100ms	EQU	0x00E8*D'4'
#else
_ME_LED_Unit100ms	EQU	0x00E8
#endif
ME_LED_ON_Table:
; 0
			DW	D'1'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 1
			DW	D'49'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'5'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'1'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'50'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'1'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'2'*_ME_LED_Unit100ms
			DB	0x00,0x00
;--------------------------------------------------------------------
ME_LED_OFF_Table:
; 0
			DW	0xFFFF
			DB	0xFF,0x00
; 1
			DW	D'1'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'5'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'1'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'10'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'50'*_ME_LED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'2'*_ME_LED_Unit100ms
			DB	0x00,0x00
			
;--------------------------------------------------------------------
UpdateME_LED:
			MOVF	ME_LED_StatePrev,w
			SUBWF	ME_LED_State,w
;			BTFSS	STATUS,Z
			BNZ	UpdateME_LED_01

			RCALL	IncME_LED_ElapsedTime
			RCALL	ME_LED_TimeoutCheck
;			BTFSC	STATUS,Z
			BZ	ToggleME_LED_T
			RETURN
; force immediate update on status change
UpdateME_LED_01:
			MOVFF	ME_LED_State,ME_LED_StatePrev
;--------------------------------------------------------------------
ToggleME_LED_T:
			RCALL	ClearME_LED_ElapsedTime
			BTG	LATB,_WhiteLED

			BTFSS	LATB,_WhiteLED
			RCALL	SetME_LED_OffTimeout
			BTFSC	LATB,_WhiteLED
			RCALL	SetME_LED_OnTimeout
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearME_LED_ElapsedTime:
			CLRF	ME_LED_ElapsedTimeG
			CLRF	ME_LED_ElapsedTimeH
			CLRF	ME_LED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncME_LED_ElapsedTime:
			INCFSZ	ME_LED_ElapsedTimeL,f
			BRA	ME_LED_IE0
			INCFSZ	ME_LED_ElapsedTimeH,f
			BRA	IncME_LED_ElapsedTimeRet
			INCF	ME_LED_ElapsedTimeG,f
			RETURN
ME_LED_IE0:
			BRA	IncME_LED_ElapsedTimeRet
IncME_LED_ElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_LED_TimeoutG,w		;
			SUBWF	ME_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	ME_LED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ME_LED_TimeoutH,w		;
			SUBWF	ME_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	ME_LED_TE_TimeoutL
; Compare lower bytes
			MOVF	ME_LED_TimeoutL,W		;
			SUBWF	ME_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	ME_LED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
ME_LED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_LED_TE_TimeoutG:
			BRA	ME_LED_TE_TimeoutG1
ME_LED_TE_TimeoutG1:
			NOP
ME_LED_TE_TimeoutL:
			NOP
			BNC	ME_LED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_LED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
ProcessUser_Init:
; clear flags
		MOVLB	(AlarmSensorFlags>>8)
			BCF	AlarmSensorFlags,_Sensor0_Event,BANKED
			BCF	AlarmSensorFlags,_Sensor1_Event,BANKED
			BCF	AlarmSensorFlags,_Sensor2_Event,BANKED
			MOVLW	((1<<_ActivateAlarmSMS0)|(1<<_ActivateAlarmSMS1)|(1<<_ActivateAlarmSMS2)|(1<<_AlarmSMS0_Sent)|(1<<_AlarmSMS1_Sent)|(1<<_AlarmSMS2_Sent))^0xFF
			ANDWF	AlarmMessageFlags,f,BANKED
		MOVLB	0x00
			CALL	SetUSER_InitState
			RETURN
;--------------------------------------------------------------------
; Fixed Timing:
; USER process
ProcessUser:
				MOVLW	_NumberOfUSER_ProcessStates
				SUBWF	USER_ProcessState,w			; W:=State-nn
;				BTFSC	STATUS,C
				BC	USER_BranchError		; C=0 if (-)
				MOVF	USER_ProcessState,w
#if _NEXT_CMD_REL==2
				ADDWF	USER_ProcessState,w
#else
		ERROR
#endif
				MOVWF	OffsetL

				MOVLW	LOW USER_Branch_Table	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH USER_Branch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
USER_Branch_Table:
_USER_InitState			EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_InitState		; 0
_USER_ReadyState		EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_ReadyState		; 
_USER_ActivatedState		EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_ActivatedState	; 
_USER_ArmedState		EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_ArmedState	; 
_USER_PreAlarmState		EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_PreAlarmState	; 
_USER_AlarmState		EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_AlarmState	; 
USER_BranchTable_End		EQU	$
_NumberOfUSER_ProcessStates	EQU	(USER_BranchTable_End-USER_Branch_Table)/_NEXT_CMD_REL
USER_BranchError:		
; System error
				MOVLW	_USER_BranchError	; error code
				GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
SetUSER_InitState:
				MOVLW	_USER_InitState
				MOVWF	USER_ProcessState
; disable calls for ME process
			BCF	AlarmFlags,_EnableCalls
				RETURN
;--------------------------------------------------------------------
USER_InitState:
#if 0
; for testing
				CALL	InitArmDisarmButton

				BCF	Flag,_ArmDisarmButtonEntry

				MOVLW	_USER_ReadyState
				MOVWF	USER_ProcessState

				MOVLW	_USER_LED_Ready
				MOVWF	USER_LED_State
				RETURN
#else
				GOTO	USER_PrepareToClear
#endif
;--------------------------------------------------------------------
USER_ReadyState:
				CALL	CheckArmDisarmButton
				BTFSS	ArmDisarmButtonFlags,_ButtonCurrentlyPressed
				BRA	USER_ReadyState01
; check flag
				BTFSC	Flag,_ArmDisarmButtonEntry
				BRA	USER_ReadyStateRet
				BSF	Flag,_ArmDisarmButtonEntry
; change state on
				MOVLW	_USER_ActivatedState
				MOVWF	USER_ProcessState

				MOVLW	_USER_LED_Activated
				MOVWF	USER_LED_State
				CALL	USER_ActivatedTimeout
				CALL	USER_ClearElapsedTime
				BRA	USER_ReadyStateRet
USER_ReadyState01:
				BCF	Flag,_ArmDisarmButtonEntry
				BRA	USER_ReadyStateRet
USER_ReadyStateRet:
				RETURN
;--------------------------------------------------------------------
USER_ActivatedState:
			CALL	CheckArmDisarmButton
			BTFSS	ArmDisarmButtonFlags,_ButtonCurrentlyPressed
			BRA	USER_ActivatedState01
; check flag
			BTFSC	Flag,_ArmDisarmButtonEntry
			BRA	USER_ActivatedState02
			BSF	Flag,_ArmDisarmButtonEntry
; change state on
			MOVLW	_USER_ReadyState
			MOVWF	USER_ProcessState

			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			BRA	USER_ActivatedStateRet
USER_ActivatedState01:
			BCF	Flag,_ArmDisarmButtonEntry
;			BRA	USER_ActivatedState02
USER_ActivatedState02:
			CALL	USER_IncElapsedTime
			CALL	USER_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	USER_ActivatedStateRet	; continue to wait
; timeout
			RCALL	USER_PrepareToArm

USER_ActivatedStateRet:
			RETURN
;--------------------------------------------------------------------
; called from ProcessME ('ARM' SMS command)
USER_PrepareToArm:
; activate sensors
			RCALL	DisableINT0
			RCALL	DisableINT1
			RCALL	DisableINT2

			RCALL	ClearINT0
			RCALL	ClearINT1
			RCALL	ClearINT2

			MOVLB	(AlarmSensorFlags>>8)
			BCF	AlarmSensorFlags,_Sensor0_Event
			BCF	AlarmSensorFlags,_Sensor1_Event
			BCF	AlarmSensorFlags,_Sensor2_Event
			MOVLB	0x00

			RCALL	EnableINT0
			RCALL	EnableINT1
			RCALL	EnableINT2
; change to Armed
			MOVLW	_USER_ArmedState
			MOVWF	USER_ProcessState

			MOVLW	_USER_LED_Armed
			MOVWF	USER_LED_State
			RETURN

;--------------------------------------------------------------------
; called from ProcessME ("DISARM" SMS command)
USER_PrepareToDisarm:
				RCALL	DisableINT0
				RCALL	DisableINT1
				RCALL	DisableINT2

				CALL	InitArmDisarmButton

				BCF	Flag,_ArmDisarmButtonEntry

				MOVLW	_USER_ReadyState
				MOVWF	USER_ProcessState

				MOVLW	_USER_LED_Ready
				MOVWF	USER_LED_State
				RETURN
;--------------------------------------------------------------------
; called from ProcessME ("CLEAR" SMS command)
USER_PrepareToClear:
				RCALL	DisableINT0
				RCALL	DisableINT1
				RCALL	DisableINT2

				CALL	InitArmDisarmButton

				BCF	Flag,_ArmDisarmButtonEntry

				MOVLW	_USER_ActivatedState
				MOVWF	USER_ProcessState

				MOVLW	_USER_LED_Activated
				MOVWF	USER_LED_State

				CALL	USER_ActivatedTimeout
				CALL	USER_ClearElapsedTime
				RETURN
;--------------------------------------------------------------------
EnableINT0:
		MOVLB	(AlarmSensorFlags1>>8)
		BTFSC	AlarmSensorFlags1,_Sensor0_ActiveLevel
		BSF	INTCON2,INTEDG0		; interrupt on rising edge (for INT0)
		BTFSS	AlarmSensorFlags1,_Sensor0_ActiveLevel
		BCF	INTCON2,INTEDG0		; interrupt on falling edge (for INT0)
		MOVLB	0x00
			BSF	INTCON,INT0IE
			RETURN
;--------------------------------------------------------------------
DisableINT0:
			BCF	INTCON,INT0IE
			RETURN
;--------------------------------------------------------------------
ClearINT0:
			BCF	INTCON,INT0IF
			RETURN
;--------------------------------------------------------------------
EnableINT1:
		MOVLB	(AlarmSensorFlags1>>8)
		BTFSC	AlarmSensorFlags1,_Sensor1_ActiveLevel
		BSF	INTCON2,INTEDG1		; interrupt on rising edge (for INT1)
		BTFSS	AlarmSensorFlags1,_Sensor1_ActiveLevel
		BCF	INTCON2,INTEDG1		; interrupt on falling edge (for INT1)
		MOVLB	0x00
			BSF	INTCON3,INT1IE
			RETURN
;--------------------------------------------------------------------
DisableINT1:
			BCF	INTCON3,INT1IE
			RETURN
;--------------------------------------------------------------------
ClearINT1:
			BCF	INTCON3,INT1IF
			RETURN
;--------------------------------------------------------------------
EnableINT2:
		MOVLB	(AlarmSensorFlags1>>8)
		BTFSC	AlarmSensorFlags1,_Sensor2_ActiveLevel
		BSF	INTCON2,INTEDG2		; interrupt on rising edge (for INT2)
		BTFSS	AlarmSensorFlags1,_Sensor2_ActiveLevel
		BCF	INTCON2,INTEDG2		; interrupt on falling edge (for INT2)
		MOVLB	0x00
			BSF	INTCON3,INT2IE
			RETURN
;--------------------------------------------------------------------
DisableINT2:
			BCF	INTCON3,INT2IE
			RETURN
;--------------------------------------------------------------------
ClearINT2:
			BCF	INTCON3,INT2IF
			RETURN

;--------------------------------------------------------------------
; if active level detected then set Event flag for Sensor0
USR_CheckSensor0_Level:
			MOVLB	(AlarmSensorFlags1>>8)
			MOVLW	0x00
			BTFSC	AlarmSensorFlags1,_Sensor0_ActiveLevel
			XORLW	0xFF
			BTFSC	PORTB,INT0
			XORLW	0xFF
			MOVLB	0x00
			BNZ	USR_CheckSensor0_LevelRet
			MOVLB	(AlarmSensorFlags>>8)
			BSF	AlarmSensorFlags,_Sensor0_Event,BANKED
			MOVLB	0x00
USR_CheckSensor0_LevelRet:
			RETURN

;--------------------------------------------------------------------
; if active level detected then set Event flag for Sensor1
USR_CheckSensor1_Level:
			MOVLB	(AlarmSensorFlags1>>8)
			MOVLW	0x00
			BTFSC	AlarmSensorFlags1,_Sensor1_ActiveLevel
			XORLW	0xFF
			BTFSC	PORTB,INT1
			XORLW	0xFF
			MOVLB	0x00
			BNZ	USR_CheckSensor1_LevelRet
			MOVLB	(AlarmSensorFlags>>8)
			BSF	AlarmSensorFlags,_Sensor1_Event,BANKED
			MOVLB	0x00
USR_CheckSensor1_LevelRet:
			RETURN

;--------------------------------------------------------------------
; if active level detected then set Event flag for Sensor2
USR_CheckSensor2_Level:
			MOVLB	(AlarmSensorFlags1>>8)
			MOVLW	0x00
			BTFSC	AlarmSensorFlags1,_Sensor2_ActiveLevel
			XORLW	0xFF
			BTFSC	PORTB,INT2
			XORLW	0xFF
			MOVLB	0x00
			BNZ	USR_CheckSensor2_LevelRet
			MOVLB	(AlarmSensorFlags>>8)
			BSF	AlarmSensorFlags,_Sensor2_Event,BANKED
			MOVLB	0x00
USR_CheckSensor2_LevelRet:
			RETURN

;--------------------------------------------------------------------
; checks Sensor0 (if Enabled)
; out: zero flag is set if sensor Activated
USR_CheckSensor0:
; check Sensor 0
			MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor0_Enabled)
			ANDWF	AlarmSensorFlags,w,BANKED
			MOVLB	0x00
				BZ	USR_CheckSensor0_N
			MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor0_Event)
			ANDWF	AlarmSensorFlags,w,BANKED
			MOVLB	0x00
			BZ	USR_CheckSensor0_RetNone
; sensor on INT0 activated
; enable SMS sending for Sensor0
			MOVLB	(AlarmMessageFlags>>8)
			BSF	AlarmMessageFlags,_ActivateAlarmSMS0,BANKED
			MOVLB	0x00

			BSF	STATUS,Z
			RETLW	0x00
; Sensor 0 is not enabled - update flags
USR_CheckSensor0_N:
			MOVLB	(AlarmMessageFlags>>8)
			BCF	AlarmMessageFlags,_ActivateAlarmSMS0,BANKED
			BSF	AlarmMessageFlags,_AlarmSMS0_Sent,BANKED
			MOVLB	0x00
USR_CheckSensor0_RetNone:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; checks Sensor1 (if Enabled)
; out: zero flag is set if sensor Activated
USR_CheckSensor1:
; check Sensor 1
			MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor1_Enabled)
			ANDWF	AlarmSensorFlags,w,BANKED
			MOVLB	0x00
				BZ	USR_CheckSensor1_N
			MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor1_Event)
			ANDWF	AlarmSensorFlags,w,BANKED
			MOVLB	0x00
			BZ	USR_CheckSensor1_RetNone
; sensor on INT1 activated
; enable SMS sending for Sensor1
			MOVLB	(AlarmMessageFlags>>8)
			BSF	AlarmMessageFlags,_ActivateAlarmSMS1,BANKED
			MOVLB	0x00

			BSF	STATUS,Z
			RETLW	0x00
; Sensor 1 is not enabled - update flags
USR_CheckSensor1_N:
			MOVLB	(AlarmMessageFlags>>8)
			BCF	AlarmMessageFlags,_ActivateAlarmSMS1,BANKED
			BSF	AlarmMessageFlags,_AlarmSMS1_Sent,BANKED
			MOVLB	0x00
USR_CheckSensor1_RetNone:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; checks Sensor2 (if Enabled)
; out: zero flag is set if sensor Activated
USR_CheckSensor2:
; check Sensor 2
			MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor2_Enabled)
			ANDWF	AlarmSensorFlags,w,BANKED
			MOVLB	0x00
				BZ	USR_CheckSensor2_N
			MOVLB	(AlarmSensorFlags>>8)
			MOVLW	(1<<_Sensor2_Event)
			ANDWF	AlarmSensorFlags,w,BANKED
			MOVLB	0x00
			BZ	USR_CheckSensor2_RetNone
; sensor on INT2 activated
; enable SMS sending for Sensor2
			MOVLB	(AlarmMessageFlags>>8)
			BSF	AlarmMessageFlags,_ActivateAlarmSMS2,BANKED
			MOVLB	0x00

			BSF	STATUS,Z
			RETLW	0x00
; Sensor 2 is not enabled - update flags
USR_CheckSensor2_N:
			MOVLB	(AlarmMessageFlags>>8)
			BCF	AlarmMessageFlags,_ActivateAlarmSMS2,BANKED
			BSF	AlarmMessageFlags,_AlarmSMS2_Sent,BANKED
			MOVLB	0x00
USR_CheckSensor2_RetNone:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
USER_ArmedState:
; checks active level presense
		RCALL	USR_CheckSensor0_Level
		RCALL	USR_CheckSensor1_Level
		RCALL	USR_CheckSensor2_Level

; check Sensor 0
				RCALL	USR_CheckSensor0
				BNZ	USER_ArmedState01_0C
; sensor on INT0 activated
				MOVLW	_USER_LED_PreAlarm
				MOVWF	USER_LED_State

				CALL	USER_AlarmTimeout
				CALL	USER_ClearElapsedTime
; change state
				MOVLW	_USER_PreAlarmState
				MOVWF	USER_ProcessState
				BRA	USER_ArmedStateRet
USER_ArmedState01_0C:
; check Sensor 1
				RCALL	USR_CheckSensor1
				BNZ	USER_ArmedState02_0C
; sensor on INT1 activated
				MOVLW	_USER_LED_Alarm
				MOVWF	USER_LED_State

				CALL	USER_ClearElapsedTime
; change state
				MOVLW	_USER_AlarmState
				MOVWF	USER_ProcessState
				BRA	USER_ArmedStateRet
USER_ArmedState02_0C:
; check Sensor 2
				RCALL	USR_CheckSensor2
				BNZ	USER_ArmedState03_0C
; sensor on INT1 activated
				MOVLW	_USER_LED_Alarm
				MOVWF	USER_LED_State

				CALL	USER_ClearElapsedTime
; change state
				MOVLW	_USER_AlarmState
				MOVWF	USER_ProcessState
				BRA	USER_ArmedStateRet
USER_ArmedState03_0C:

;USER_ArmedState01:
				CALL	CheckArmDisarmButton
				BTFSS	ArmDisarmButtonFlags,_ButtonCurrentlyPressed
				BRA	USER_ArmedState02
; check flag
				BTFSC	Flag,_ArmDisarmButtonEntry
				BRA	USER_ArmedStateRet
				BSF	Flag,_ArmDisarmButtonEntry
; change state on
				MOVLW	_USER_ReadyState
				MOVWF	USER_ProcessState
;	MOVLW	'R'
;	CALL	QT_SendChar
				MOVLW	_USER_LED_Ready
				MOVWF	USER_LED_State
				BRA	USER_ArmedStateRet
USER_ArmedState02:
				BCF	Flag,_ArmDisarmButtonEntry
				BRA	USER_ArmedStateRet
USER_ArmedStateRet:
				RETURN
;--------------------------------------------------------------------
USER_PreAlarmState:
				CALL	CheckArmDisarmButton
				BTFSS	ArmDisarmButtonFlags,_ButtonCurrentlyPressed
				BRA	USER_PreAlarmState01
; check flag
				BTFSC	Flag,_ArmDisarmButtonEntry
				BRA	USER_PreAlarmState02
				BSF	Flag,_ArmDisarmButtonEntry
; change state on
				MOVLW	_USER_ReadyState
				MOVWF	USER_ProcessState

				MOVLW	_USER_LED_Ready
				MOVWF	USER_LED_State
				BRA	USER_PreAlarmState02
USER_PreAlarmState01:
				BCF	Flag,_ArmDisarmButtonEntry
;				BRA	USER_PreAlarmState02
USER_PreAlarmState02:
			CALL	USER_IncElapsedTime
			CALL	USER_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	USER_PreAlarmStateRet	; continue to wait
; timeout
; ALARM CONDITION
; change state
			MOVLW	_USER_AlarmState
			MOVWF	USER_ProcessState
; enable SMS sending for Sensor0
		MOVLB	(AlarmMessageFlags>>8)
		BSF	AlarmMessageFlags,_ActivateAlarmSMS0,BANKED
		MOVLB	0x00

#if 0
; enable calls for ME process
			BSF	AlarmFlags,_EnableCalls
; set number of attempts to call
	MOVLW	_NumberOfAttemptsToCall
	MOVWF	NumberOfAttemptsToCall
;;	BCF	AlarmFlags,_StatusSMS_SentOK
#endif
			MOVLW	_USER_LED_Alarm
			MOVWF	USER_LED_State
USER_PreAlarmStateRet:
			RETURN

;--------------------------------------------------------------------
USER_AlarmState:
; checks active level presense
		RCALL	USR_CheckSensor0_Level
		RCALL	USR_CheckSensor1_Level
		RCALL	USR_CheckSensor2_Level
; check Sensor 0
				RCALL	USR_CheckSensor0
; check Sensor 1
				RCALL	USR_CheckSensor1
; check Sensor 2
				RCALL	USR_CheckSensor2

			RETURN
;--------------------------------------------------------------------
; button check routine
; out: corresponding bit is set if button pressed
#if 0
HW_ButtonCheck:
			MOVLW	0xFF
			XORWF	PORTB,w
			ANDLW	(1<<_ArmDisarmButton)
			RETURN
#endif
;--------------------------------------------------------------------
ProcessUserLED_Init:
			CALL	UpdateUSER_LED_Init
			RETURN
;--------------------------------------------------------------------
ProcessUserLED:
			CALL	UpdateUSER_LED
			RETURN
;--------------------------------------------------------------------
ProcessME_Init:
		MOVLW	_NoME_Response
		MOVWF	ME_LED_State
			RCALL	SetME_InitState
			RETURN
;--------------------------------------------------------------------
; Fixed Timing:	??
; ME process
ProcessME:
; check process state change
			MOVF	ME_ProcessStatePrev,w
			SUBWF	ME_ProcessState,w
			BZ	ProcessME_same
; process state changed
		BTFSS	TraceToTerminalFlag,_TraceME_ProcessChangeFlag
		BRA	ProcessME_same
; trace this event
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'M'
		CALL	QT_SendChar
		MOVF	ME_ProcessStatePrev,w
		CALL	DisplayHexValue
		MOVLW	'>'
		CALL	QT_SendChar
		MOVF	ME_ProcessState,w
		CALL	DisplayHexValue
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
ProcessME_same:
			MOVFF	ME_ProcessState,ME_ProcessStatePrev

				MOVLW	_NumberOfME_ProcessStates
				SUBWF	ME_ProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	ME_BranchError		; C=0 if (-)
				MOVF	ME_ProcessState,w
				MOVWF	OffsetL
				CLRF	OffsetH
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	OffsetL,f
				RLCF	OffsetH,f
				RLCF	OffsetL,f
				RLCF	OffsetH,f
#else
		ERROR
#endif
				MOVLW	LOW ME_BranchTable	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH ME_BranchTable
				ADDWFC	OffsetH,w
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
ME_BranchTable:
_ME_InitState			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_InitState				; 0
_ME_CheckIfAvail01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIfAvail01			; 1
_ME_CheckIfAvail02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIfAvail02			; 
_ME_CheckIfSiemens01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIfSiemens01			; 
_ME_CheckIfSiemens02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIfSiemens02			; 
_ME_CheckModel01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckModel01				; 
_ME_CheckModel02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckModel02				; 
_ME_CheckSW_Rev01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckSW_Rev01			; 
_ME_CheckSW_Rev02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckSW_Rev02			; 
_ME_CheckIMEI_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIMEI_01				; 
_ME_CheckIMEI_02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIMEI_02				; 
_ME_CheckPIN_Status01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckPIN_Status01			; 
_ME_CheckPIN_Status02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckPIN_Status02			; 
_ME_ReadSIM_CardID_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadSIM_CardID_01			; 
_ME_ReadSIM_CardID_02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadSIM_CardID_02			; 
_ME_CheckSMS_Format01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckSMS_Format01			; 
_ME_CheckSMS_Format02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckSMS_Format02			; 
_ME_SetSMS_PDU_Mode01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SetSMS_PDU_Mode01			; 
_ME_SetSMS_PDU_Mode02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SetSMS_PDU_Mode02			; 
_ME_CheckPrefSMS_Storage01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckPrefSMS_Storage01		; 
_ME_CheckPrefSMS_Storage02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckPrefSMS_Storage02		; 
_ME_SetPrefSMS_Storage01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SetPrefSMS_Storage01			; 
_ME_SetPrefSMS_Storage02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SetPrefSMS_Storage02			; 
_ME_CheckAT_01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckAT_01				; 
_ME_CheckAT_02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckAT_02				; 
_ME_SetNetworkReg01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SetNetworkReg01			; 
_ME_SetNetworkReg02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SetNetworkReg02			; 
_ME_CheckNetworkReg01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckNetworkReg01			; 
_ME_CheckNetworkReg02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckNetworkReg02			; 
_ME_CheckBatteryStatus01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckBatteryStatus01			; 
_ME_CheckBatteryStatus02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckBatteryStatus02			; 
_ME_GetEnvTemperature01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetEnvTemperature01			; 
_ME_GetEnvTemperature02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetEnvTemperature02			; 
_ME_ReadCurrentTime01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadCurrentTime01			; 
_ME_ReadCurrentTime02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadCurrentTime02			; 
_ME_PrepareNotToGetCallerID_01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_PrepareNotToGetCallerID_01		; 
_ME_PrepareNotToGetCallerID_02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_PrepareNotToGetCallerID_02		; 
_ME_PrepareToGetCallerID_01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_PrepareToGetCallerID_01		; 
_ME_PrepareToGetCallerID_02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_PrepareToGetCallerID_02		; 
_ME_CheckStatus01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckStatus01			; 
_ME_CheckStatus02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckStatus02			; 
_ME_RingDetect01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_RingDetect01				; 
_ME_RingDetect02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_RingDetect02				; 
_ME_TerminateIncomingCall01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_TerminateIncomingCall01		; 
_ME_TerminateIncomingCall02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_TerminateIncomingCall02		; 
_ME_CheckIncomingSMS_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIncomingSMS_01			; 
_ME_CheckIncomingSMS_02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckIncomingSMS_02			; 
_ME_ReadSMS_01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadSMS_01				; 
_ME_ReadSMS_02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadSMS_02				; 
_ME_DecodeIncomingSMS_01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DecodeIncomingSMS_01			; 
_ME_DecodeIncomingSMS_02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DecodeIncomingSMS_02			; 
_ME_GetTimeString01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetTimeString01
_ME_GetTimeString02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetTimeString02
_ME_SendStatusSMS_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendStatusSMS_01
_ME_SendStatusSMS_01A		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendStatusSMS_01A
_ME_SendStatusSMS_01B		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendStatusSMS_01B
_ME_SendSMS_01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_01
_ME_SendSMS_02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_02
_ME_SendSMS_02W			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_02W
_ME_SendSMS_03			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_03
_ME_SendSMS_03A			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_03A
_ME_SendSMS_04			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_04
_ME_SendSMS_04W			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SendSMS_04W
_ME_DeleteIncomingSMS_01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DeleteIncomingSMS_01			; 
_ME_DeleteIncomingSMS_02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DeleteIncomingSMS_02			; 
_ME_DeleteIncomingSMS_03	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DeleteIncomingSMS_03			; 
_ME_ReadCurrentTime20		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_ReadCurrentTime20
_ME_Sensor0_Monitor		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_Sensor0_Monitor
_ME_Sensor0_Monitor01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_Sensor0_Monitor01
_ME_Sensor1_Monitor		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_Sensor1_Monitor
_ME_Sensor1_Monitor01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_Sensor1_Monitor01
_ME_Sensor2_Monitor		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_Sensor2_Monitor
_ME_Sensor2_Monitor01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_Sensor2_Monitor01
_ME_SourcePowerMonitor		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SourcePowerMonitor
_ME_SourcePowerMonitor01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SourcePowerMonitor01
_ME_BatteryPowerMonitor		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_BatteryPowerMonitor
_ME_BatteryPowerMonitor01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_BatteryPowerMonitor01
_ME_BatteryMonitor		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_BatteryMonitor
_ME_BatteryMonitor01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_BatteryMonitor01
_ME_EnvTemperatureMonitor	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_EnvTemperatureMonitor
_ME_EnvTemperatureMonitor01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_EnvTemperatureMonitor01
_ME_MakeCall01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_MakeCall01			; 
_ME_MakeCall02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_MakeCall02			; 
_ME_CheckCallStatus01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckCallStatus01		; 
_ME_CheckCallStatus02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckCallStatus02		; 
_ME_OutCallInProgress01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_OutCallInProgress01
_ME_OutCallInProgress02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_OutCallInProgress02
_ME_TerminateOutgoingCall01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_TerminateOutgoingCall01
_ME_TerminateOutgoingCall02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_TerminateOutgoingCall02
_ME_DeleteLastNumberRedialMem01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DeleteLastNumberRedialMem01
_ME_DeleteLastNumberRedialMem02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DeleteLastNumberRedialMem02
_ME_SelectPrefMessageStorage01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SelectPrefMessageStorage01		; 
_ME_SelectPrefMessageStorage02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_SelectPrefMessageStorage02		; 
_ME_PreFlightCheck		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_PreFlightCheck
_ME_PreFlightCheckWait		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_PreFlightCheckWait
ME_BranchTable_End		EQU	$
_NumberOfME_ProcessStates	EQU	(ME_BranchTable_End-ME_BranchTable)/_NEXT_CMD
ME_BranchError:		
; System error
			MOVLW	_ME_BranchError	; error code
			GOTO	CriticalErrorNQT
;--------------------------------------------------------------------
SetME_InitState:
			MOVLW	_ME_PreFlightCheck
;--------------------------------------------------------------------
SetME_ProcessState:
			MOVWF	ME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_InitState:
			MOVLW	_NoME_Response
			MOVWF	ME_LED_State
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_PreFlightCheck:
; check configuration
			MOVLW	_ME_ConfigError
			MOVWF	ME_LED_State

; verify if Service center number and report number are set (not empty)
			MOVLW	HIGH	_EEe_ServiceCenterNumber
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ServiceCenterNumber
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BZ	ME_PreFlightCheckNS	; SC number not set

			MOVLW	HIGH	_EEe_ReportNumber
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ReportNumber
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
			IORLW	0x00
			BZ	ME_PreFlightCheckRet	; report number not set

; continue operations
			MOVLW	_ME_InitState
			CALL	SetME_ProcessState
			BRA	ME_PreFlightCheckRet
ME_PreFlightCheckNS:
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
			MOVLW	_ME_PreFlightCheckWait
			CALL	SetME_ProcessState
ME_PreFlightCheckRet:
			RETURN
;--------------------------------------------------------------------
ME_PreFlightCheckWait:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_PreFlightCheckWaitRet	; continue to wait
; timeout
			MOVLW	_ME_PreFlightCheck
			CALL	SetME_ProcessState
ME_PreFlightCheckWaitRet:
			RETURN

;--------------------------------------------------------------------
ME_CheckIfAvail01:
; Check if ME is available
; send "AT" command
		MOVLW	D'01'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckIfAvail01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckIfAvail02
			CALL	SetME_ProcessState

			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckIfAvail01_Ret
ME_CheckIfAvail01_Err:
			MOVLW	_Me_Error02A
			CALL	CriticalError
ME_CheckIfAvail01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckIfAvail02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckIfAvail02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; 'OK' detected

ME_CheckIfAvail02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckIfAvail02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckIfAvail02_Nothing
			BTFSS	ME_Flags,_Passed
			BRA	ME_CheckIfAvail02_Err
; OK received
; change state
			MOVLW	_ME_CheckIfSiemens01
			CALL	SetME_ProcessState
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
			BRA	ME_CheckIfAvail02_Ret
ME_CheckIfAvail02_Err:
ME_CheckIfAvail02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckIfAvail02_Ret
ME_CheckIfAvail02_Ret:
			RETURN
;--------------------------------------------------------------------
NoME_Response:
; no response at all
			MOVLW	_NoME_Response
			MOVWF	ME_LED_State
; change state
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_CheckIfSiemens01:
; Issue manufacturer ID code
		MOVLW	D'06'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckIfSiemens01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckIfSiemens02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerSIEMENS
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_CheckIfSiemens01_Ret
ME_CheckIfSiemens01_Err:
			MOVLW	_Me_Error02B
			CALL	CriticalError
ME_CheckIfSiemens01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckIfSiemens02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckIfSiemens02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed

			BRA	ME_CheckIfSiemens02t
ME_CheckIfSiemensOk:
; change state
; $$$
		MOVLW	_ME_CheckPIN_Status01
;			MOVLW	_ME_CheckModel01
			CALL	SetME_ProcessState
			BRA	ME_CheckIfSiemens02_Ret
ME_CheckIfSiemens02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckIfSiemens02_Ret
ME_CheckIfSiemens02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckIfSiemens02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckIfSiemens02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckIfSiemensOk

			CALL	ME_Unsupported
			BRA	ME_CheckIfSiemens02_Ret
ME_CheckIfSiemens02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_Unsupported:
			MOVLW	_UnsupportedME
			MOVWF	ME_LED_State
; change state
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_CheckModel01:
; Issue model ID code
		MOVLW	D'08'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckModel01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckModel02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerC35i
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_CheckModel01_Ret
ME_CheckModel01_Err:
			MOVLW	_Me_Error02C
			CALL	CriticalError
ME_CheckModel01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckModel02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckModel02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed

			BRA	ME_CheckModel02t
ME_CheckModel02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckIfSiemens02_Ret
ME_CheckModelOK:
; change state
			MOVLW	_ME_CheckSW_Rev01
			CALL	SetME_ProcessState
			BRA	ME_CheckModel02_Ret
ME_CheckModel02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckModel02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckModel02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckModelOK

			CALL	ME_Unsupported
			BRA	ME_CheckModel02_Ret
ME_CheckModel02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckSW_Rev01:
; Issue software revision
		MOVLW	D'34'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckSW_Rev01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckSW_Rev02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_Answer18	; _Answer24
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_CheckSW_Rev01_Ret
ME_CheckSW_Rev01_Err:
			MOVLW	_Me_Error02O
			CALL	CriticalError
ME_CheckSW_Rev01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckSW_Rev02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckSW_Rev02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed

			BRA	ME_CheckSW_Rev02t
ME_CheckSW_Rev02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckSW_Rev02_Ret
ME_CheckSW_RevOK:
; change state
			MOVLW	_ME_CheckIMEI_01
			CALL	SetME_ProcessState
			BRA	ME_CheckSW_Rev02_Ret
ME_CheckSW_Rev02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckSW_Rev02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckSW_Rev02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckSW_RevOK

			CALL	ME_Unsupported
			BRA	ME_CheckSW_Rev02_Ret
ME_CheckSW_Rev02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckIMEI_01:
; Output phone serial number
		MOVLW	D'18'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckIMEI_01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckIMEI_02
			CALL	SetME_ProcessState
; expected answer
;			RCALL	ME_VerifyIMEI_Init
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckIMEI_01_Ret
ME_CheckIMEI_01_Err:
			MOVLW	_Me_Error02D
			CALL	CriticalError
ME_CheckIMEI_01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckIMEI_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckIMEI_02t	; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
;			RCALL	ME_VerifyIMEI
;			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; string detected

;			BRA	ME_CheckIMEI_02t
ME_CheckIMEI_02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckIMEI_02_Ret	; continue to wait

; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckIMEI_02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckIMEI_OK

			CALL	ME_Unsupported
			BRA	ME_CheckModel02_Ret
ME_CheckIMEI_02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckModel02_Ret
ME_CheckIMEI_OK:
; change state
			MOVLW	_ME_CheckPIN_Status01
			CALL	SetME_ProcessState
			BRA	ME_CheckIMEI_02_Ret
ME_CheckIMEI_02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckPIN_Status01:
; Check if ME is available
; send "AT+CPIN?" command
		MOVLW	D'28'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckPIN_Status01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckPIN_Status02
			CALL	SetME_ProcessState

			MOVLW	_AnswerCPIN_READY
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			BRA	ME_CheckPIN_Status01_Ret
ME_CheckPIN_Status01_Err:
			MOVLW	_Me_Error02E
			CALL	CriticalError
ME_CheckPIN_Status01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckPIN_Status02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckPIN_Status02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; '+CPIN: READY' detected
			BRA	ME_CheckPIN_Status02t
ME_CheckPIN_Status02_OK:
; READY received
; change state
			MOVLW	_ME_ReadSIM_CardID_01
			CALL	SetME_ProcessState

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
			BRA	ME_CheckPIN_Status02_Ret
ME_CheckPIN_Status_02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckPIN_Status02_Ret
ME_CheckPIN_Status02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckPIN_Status02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckPIN_Status_02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckPIN_Status02_OK
; Waiting PIN
			MOVLW	_WaitingPIN
			MOVWF	ME_LED_State
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			
			BRA	ME_CheckPIN_Status02_Ret
ME_CheckPIN_Status02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_ReadSIM_CardID_01:
; send "AT^SCID" command
		MOVLW	D'32'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_ReadSIM_CardID_01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_ReadSIM_CardID_02
			CALL	SetME_ProcessState

			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			BRA	ME_ReadSIM_CardID_01_Ret
ME_ReadSIM_CardID_01_Err:
			MOVLW	_Me_Error02F
			CALL	CriticalError
ME_ReadSIM_CardID_01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_ReadSIM_CardID_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_ReadSIM_CardID_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
;			CALL	ME_VerifyAnswer
;			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; OK detected
			BRA	ME_ReadSIM_CardID_02t
ME_ReadSIM_CardID_02_OK:
; change state
			MOVLW	_ME_CheckSMS_Format01
			CALL	SetME_ProcessState
			BRA	ME_ReadSIM_CardID_02_Ret
ME_ReadSIM_CardID_02_Nothing:
			CALL	NoME_Response
			BRA	ME_ReadSIM_CardID_02_Ret
ME_ReadSIM_CardID_02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_ReadSIM_CardID_02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_ReadSIM_CardID_02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_ReadSIM_CardID_02_OK
;
			CALL	ME_Unsupported
			BRA	ME_ReadSIM_CardID_02_Ret
ME_ReadSIM_CardID_02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckSMS_Format01:
; Check SMS format
; send "AT+CMGF?" command
		MOVLW	D'35'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckSMS_Format01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckSMS_Format02
			CALL	SetME_ProcessState

			MOVLW	_AnswerPDU_Mode
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckSMS_Format01_Ret
ME_CheckSMS_Format01_Err:
			MOVLW	_Me_Error02P
			CALL	CriticalError
ME_CheckSMS_Format01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckSMS_Format02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckSMS_Format02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; answer detected

ME_CheckSMS_Format02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckSMS_Format02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckSMS_Format02_Nothing
			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckSMS_Format02_OK
; other result
		MOVLW	_ME_SetSMS_PDU_Mode01
		CALL	SetME_ProcessState
		BRA	ME_CheckSMS_Format02_Ret
; PDU mode
ME_CheckSMS_Format02_OK:
			MOVLW	_ME_CheckPrefSMS_Storage01
			CALL	SetME_ProcessState
			BRA	ME_CheckSMS_Format02_Ret
ME_CheckSMS_Format02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckSMS_Format02_Ret
ME_CheckSMS_Format02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SetSMS_PDU_Mode01:
			MOVLW	_ME_SetSMS_PDU_Mode02
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_SetSMS_PDU_Mode02:
			MOVLW	_ME_CheckPrefSMS_Storage01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_CheckPrefSMS_Storage01:
; W: AT+CPMS?<CR>
; R: +CPMS: <mem1>,<used1>,<total1>,<mem2>,<used2>,<total2>,<mem3>,<used3>,<total3>
		MOVLW	D'29'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckPrefSMS_Storage01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckPrefSMS_Storage02
			CALL	SetME_ProcessState

			CALL	ME_ParseSMS_StorageInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckPrefSMS_Storage01_Ret
ME_CheckPrefSMS_Storage01_Err:
			MOVLW	_Me_Error02Q
			CALL	CriticalError
ME_CheckPrefSMS_Storage01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckPrefSMS_Storage02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckPrefSMS_Storage02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_ParseSMS_Storage
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; 'OK' detected

ME_CheckPrefSMS_Storage02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckPrefSMS_Storage02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckPrefSMS_Storage02_No
			BTFSS	ME_Flags,_Passed
			BRA	ME_CheckPrefSMS_Storage02_Err
; OK received
; change state
			MOVLW	_ME_SetNetworkReg01
			CALL	SetME_ProcessState
			BRA	ME_CheckPrefSMS_Storage02_Ret
ME_CheckPrefSMS_Storage02_Err:
			MOVLW	_ME_SetPrefSMS_Storage01
			CALL	SetME_ProcessState
			BRA	ME_CheckPrefSMS_Storage02_Ret
ME_CheckPrefSMS_Storage02_No:
			CALL	NoME_Response
			BRA	ME_CheckPrefSMS_Storage02_Ret
ME_CheckPrefSMS_Storage02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SetPrefSMS_Storage01:
			MOVLW	_ME_SetPrefSMS_Storage02
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_SetPrefSMS_Storage02:
			MOVLW	_ME_SetNetworkReg01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_CheckAT_01:
; Check if ME is available
; send "AT" command
		MOVLW	D'01'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckAT_01_Err

			CALL	ME_SetWaitDataTimeoutShort
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckAT_02
			CALL	SetME_ProcessState

			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckAT_01_Ret
ME_CheckAT_01_Err:
			MOVLW	_Me_Error02G
			CALL	CriticalError
ME_CheckAT_01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckAT_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckAT_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; 'OK' detected

			BRA	ME_CheckAT_02t
ME_CheckAT_02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckAT_02_Ret
ME_CheckAT_02_OK:
; change state
			MOVLW	_ME_SetNetworkReg01
			CALL	SetME_ProcessState
			BRA	ME_CheckAT_02_Ret
ME_CheckAT_02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckAT_02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckAT_02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_CheckAT_02_OK
; change state
			MOVLW	_ME_CheckAT_01
			CALL	SetME_ProcessState
			BRA	ME_CheckAT_02_Ret
ME_CheckAT_02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_SetNetworkReg01:
; Set Network registration mode (enable extra information about LAC and CID)
		MOVLW	D'21'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_SetNetworkReg01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_SetNetworkReg02
			CALL	SetME_ProcessState
; parse answer
			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit

			CALL	ParseNetworkRegInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			BRA	ME_SetNetworkReg01_Ret
ME_SetNetworkReg01_Err:
			MOVLW	_Me_Error03A
			CALL	CriticalError
ME_SetNetworkReg01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_SetNetworkReg02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SetNetworkReg02t	; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar

			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BRA	ME_SetNetworkReg02ok	; OK string detected

			BRA	ME_SetNetworkReg02t
ME_SetNetworkReg02ok:
			BSF	ME_Flags,_Passed
ME_SetNetworkReg02b1:
			BRA	ME_SetNetworkReg02t

ME_SetNetworkReg02_Nothing:
			CALL	NoME_Response
			BRA	ME_SetNetworkReg02_Ret
ME_SetNetworkReg02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SetNetworkReg02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_SetNetworkReg02_Nothing

		BTFSS	ME_Flags,_Passed
		BRA	ME_SetNetworkReg02noreg

			MOVLW	_ME_CheckNetworkReg01
			CALL	SetME_ProcessState
			BRA	ME_SetNetworkReg02_Ret
ME_SetNetworkReg02noreg:
; change state
		MOVLW	_ME_CheckAT_01
		CALL	SetME_ProcessState
			BRA	ME_SetNetworkReg02_Ret

ME_SetNetworkReg02err:
			BCF	ME_Flags,_Passed
			BRA	ME_SetNetworkReg02t
ME_SetNetworkReg02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckNetworkReg01:
; Check Network registration
		MOVLW	D'20'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckNetworkReg01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckNetworkReg02
			CALL	SetME_ProcessState
; parse answer
			MOVLW	_AnswerERROR
			CALL	ME_VerifyAnswerInit

			CALL	ParseNetworkRegInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckNetworkReg01_Ret
ME_CheckNetworkReg01_Err:
			MOVLW	_Me_Error02H
			CALL	CriticalError
ME_CheckNetworkReg01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckNetworkReg02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckNetworkReg02t	; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
		CALL	ParseNetworkReg
		BZ	ME_CheckNetworkReg02b	; registered in network

			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BRA	ME_CheckNetworkReg02err	; ERROR string detected

			BRA	ME_CheckNetworkReg02t
ME_CheckNetworkReg02b:
		BTFSC	ME_Flags,_Passed
		BRA	ME_CheckNetworkReg02b1
; update last valid LAC and CID
		CALL	UpdateLastValidCID
; print LAC and CID if available
	CALL	PrintLAC_CID
		BSF	ME_Flags,_Passed
ME_CheckNetworkReg02b1:
			BRA	ME_CheckNetworkReg02t

ME_CheckNetworkReg02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckNetworkReg02_Ret
ME_CheckNetworkReg02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckNetworkReg02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckNetworkReg02_Nothing

		BTFSS	ME_Flags,_Passed
		BRA	ME_CheckNetworkReg02noreg

		MOVLW	_ConnectedToNetwork
		MOVWF	ME_LED_State
			MOVLW	_ME_CheckBatteryStatus01		; _ME_PrepareNotToGetCallerID_01
			CALL	SetME_ProcessState
			BRA	ME_CheckNetworkReg02_Ret
ME_CheckNetworkReg02noreg:
; change state
		MOVLW	_WaitingNetwork
		MOVWF	ME_LED_State
		MOVLW	_ME_CheckAT_01
		CALL	SetME_ProcessState
			BRA	ME_CheckNetworkReg02_Ret

ME_CheckNetworkReg02err:
			BCF	ME_Flags,_Passed
			BRA	ME_CheckNetworkReg02t
ME_CheckNetworkReg02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckBatteryStatus01:
; Check ME battery status
; AT+CBC
		MOVLW	D'12'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckBatteryStatus01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckBatteryStatus02
			CALL	SetME_ProcessState
; parse answer
			MOVLW	_AnswerERROR
			CALL	ME_VerifyAnswerInit

			CALL	ParseCBC_Init
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_CheckBatteryStatus01_Ret
ME_CheckBatteryStatus01_Err:
			MOVLW	_Me_Error02Y
			CALL	CriticalError
ME_CheckBatteryStatus01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckBatteryStatus02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckBatteryStatus02t	; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
		CALL	ParseCBC
		BZ	ME_CheckBatteryStatus02b	; OK

			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BRA	ME_CheckBatteryStatus02err	; ERROR string detected

			BRA	ME_CheckBatteryStatus02t
ME_CheckBatteryStatus02b:
		BTFSC	ME_Flags,_Passed
		BRA	ME_CheckBatteryStatus02b1
;
		BSF	ME_Flags,_Passed
ME_CheckBatteryStatus02b1:
			BRA	ME_CheckBatteryStatus02t

ME_CheckBatteryStatus02_Nothing:
			CALL	NoME_Response
			BRA	ME_CheckBatteryStatus02_Ret
ME_CheckBatteryStatus02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckBatteryStatus02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckBatteryStatus02_Nothing

		BTFSS	ME_Flags,_Passed
		BRA	ME_CheckBatteryStatus02NA

; print ME_BatteryStatus and ME_ChargeLevel
			CALL	PrintME_BatteryStatus

			MOVLW	_ME_GetEnvTemperature01
			CALL	SetME_ProcessState
			BRA	ME_CheckBatteryStatus02_Ret
ME_CheckBatteryStatus02NA:
; change state
			MOVLW	_ME_GetEnvTemperature01
			CALL	SetME_ProcessState
			BRA	ME_CheckBatteryStatus02_Ret

ME_CheckBatteryStatus02err:
			BCF	ME_Flags,_Passed
			BRA	ME_CheckBatteryStatus02t
ME_CheckBatteryStatus02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_GetEnvTemperature01:
; Send all characters from the queue to terminal
			CALL	TTX_QueueStatus
			BNZ	ME_GetEnvTemperature01_Ret
; send/receive
			CALL	RX_TX
			CALL	RX_QeueStatus
			BNZ	ME_GetEnvTemperature01_Ret
		BSF	AlarmFlags,_DoNotDisableInterrupts
; nothing in queues
			CALL	ME_SetWaitEnvTemperatureTimeout
			CALL	ME_ClearElapsedTime

;			CALL	DisableHW_RX_TX
; init result string
			LFSR	FSR2,EnvTemperatureText
			CLRF	INDF2		; set empty string
; initialize DS1820 process
			CALL	DS1820_Init
; change state
			MOVLW	_ME_GetEnvTemperature02
			CALL	SetME_ProcessState
ME_GetEnvTemperature01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_GetEnvTemperature02:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_GetEnvTemperature02_Ret	; continue to wait
; timeout
		BCF	AlarmFlags,_DoNotDisableInterrupts
; re-enable RX/TX interrupts
;			CALL	InitHW_SerialTX_RX
; check DS1820 result
			BTFSS	Flag,_DS1820_TemperatureValid
			BRA	ME_GetEnvTemperature02a
; Store temperature value (in Degrees)
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRCF	DSMAG,w
		MOVLB	0x01
		MOVWF	EnvTemperature,BANKED
		MOVLB	0x00

; Display temperature on terminal and place to [FSR1]
			LFSR	FSR1,EnvTemperatureText
			CALL	ConvertTemperatureToText
#if 0
			MOVLW	'T'
			CALL	QT_SendChar
			MOVLW	'E'
			CALL	QT_SendChar
			MOVF	DSSIGN,w
			CALL	DisplayHexValue
			MOVF	DSMAG,W
			CALL	DisplayHexValue
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
#endif
ME_GetEnvTemperature02a:
; change state
			MOVLW	_ME_ReadCurrentTime01	;_ME_PrepareNotToGetCallerID_01
			CALL	SetME_ProcessState
ME_GetEnvTemperature02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_ReadCurrentTime01:
; prepare where to go after
			MOVLW	_ME_ReadCurrentTime02
#if 1
; OK
			MOVFF	WREG,ME_StateNext
; start process
			MOVLW	_ME_GetTimeString01
#endif
			CALL	SetME_ProcessState

			RETURN

;--------------------------------------------------------------------
ME_ReadCurrentTime02:
			MOVLW	_ME_PrepareNotToGetCallerID_01
			CALL	SetME_ProcessState
			RETURN

;--------------------------------------------------------------------
ME_PrepareNotToGetCallerID_01:
; Check if have Caller ID detection enabled
		BTFSS	Flag,_DisplayCallingPartyNumber
		BRA	ME_PrepareNotToGetCallerID_02c
; only then we need to disable it (to make it easier to detect RING) (?)
		BCF	Flag,_DisplayCallingPartyNumber

; Do not display telephone number of calling party (disable unsolicited messages)
		MOVLW	D'22'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_PrepareNotToGetCallerID01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_PrepareNotToGetCallerID_02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_PrepareNotToGetCallerID01_Ret
ME_PrepareNotToGetCallerID01_Err:
			MOVLW	_Me_Error02I
			CALL	CriticalError
ME_PrepareNotToGetCallerID01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_PrepareNotToGetCallerID_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_PrepareNotToGetCallerID_02a		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; string detected
ME_PrepareNotToGetCallerID_02a:
			BRA	ME_PrepareNotToGetCallerID_02r
ME_PrepareNotToGetCallerID_02b:
; change state
;			MOVLW	_ME_CheckStatus01
;			CALL	SetME_ProcessState

;			BRA	ME_PrepareNotToGetCallerID02_Ret
ME_PrepareNotToGetCallerID_02r:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_PrepareNotToGetCallerID02_Ret	; continue to wait
; timeout
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_PrepareNotToGetCallerID_02d
			BTFSS	ME_Flags,_Passed	; string detected
			BRA	ME_PrepareNotToGetCallerID_02c
; cannot deactivate Caller ID functionality
; continue anyway
; change state
ME_PrepareNotToGetCallerID_02c:		; external entry 
			MOVLW	_ME_CheckStatus01
			CALL	SetME_ProcessState
			BRA	ME_PrepareNotToGetCallerID02_Ret
ME_PrepareNotToGetCallerID_02d:
			CALL	NoME_Response
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			BRA	ME_PrepareNotToGetCallerID02_Ret
ME_PrepareNotToGetCallerID02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_PrepareToGetCallerID_01:
; Display telephone number of calling party (enable unsolicited messages)
		MOVLW	D'17'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_PrepareToGetCallerID_01_Err

			CALL	ME_SetWaitDataTimeoutShort
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_PrepareToGetCallerID_02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerOK
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_PrepareToGetCallerID_01_Ret
ME_PrepareToGetCallerID_01_Err:
			MOVLW	_Me_Error02J
			CALL	CriticalError
ME_PrepareToGetCallerID_01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_PrepareToGetCallerID_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_PrepareToGetCallerID_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerOK	; string detected
;			BRA	ME_PrepareToGetCallerID_02t

ME_PrepareToGetCallerID_02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_PrepareToGetCallerID_02_Ret	; continue to wait
; timeout
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_PrepareToGetCallerID_02d
; cannot activate Caller ID functionality
; continue anyway
; change state
			MOVLW	_ME_RingDetect01
			CALL	SetME_ProcessState
			CALL	ME_WaitRingTimeout
			BCF	Flag,_ME_AnswerRing
			CALL	ClearElapsedTime
; Set flag
		BSF	Flag,_DisplayCallingPartyNumber

		CALL	RingDetectInit
		CALL	ClearRingsCounter
		CALL	GetNumberOfCallingPartyInit
			BRA	ME_PrepareToGetCallerID_02_Ret

ME_PrepareToGetCallerID_02d:
			CALL	NoME_Response
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			BRA	ME_PrepareToGetCallerID_02_Ret
ME_PrepareToGetCallerID_02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckStatus01:
; Query the telephone status
		MOVLW	D'09'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckStatus01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckStatus02
			CALL	SetME_ProcessState
; expected answer
		CALL	RingDetectInit
		CALL	ClearRingsCounter
			MOVLW	_AnswerIncomingCall
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerRing
			BCF	ME_Flags,_ResponseReceived
			BRA	ME_CheckStatus01_Ret
ME_CheckStatus01_Err:
			MOVLW	_Me_Error02K
			CALL	CriticalError
ME_CheckStatus01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckStatus02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckStatus02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	RingDetect
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerRing	; RING detected
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerRing	; status string detected

			BRA	ME_CheckStatus02t
ME_CheckStatus02_OK:
; Status is "Incoming call"
; change state
			MOVLW	_ME_PrepareToGetCallerID_01
			CALL	SetME_ProcessState

			BRA	ME_CheckStatus02_Ret
ME_CheckStatus02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckStatus02_Ret	; continue to wait
; timeout
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckStatus02d
; check if incoming ring detected
			BTFSC	Flag,_ME_AnswerRing
			BRA	ME_CheckStatus02_OK
; continue anyway
; change state
			MOVLW	_ME_CheckIncomingSMS_01	;
			CALL	SetME_ProcessState
			BRA	ME_CheckStatus02_Ret
ME_CheckStatus02d:
			CALL	NoME_Response
			MOVLW	_ME_CheckIfAvail01
			CALL	SetME_ProcessState
			BRA	ME_CheckStatus02_Ret
ME_CheckStatus02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_RingDetect01:
; ring detection routine
; waits for <CR><LF>RING<CR><LF> from ME
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_RingDetect01ae		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	GetNumberOfCallingParty
			CALL	RingDetect
			BTFSC	STATUS,Z
			BRA	ME_RingDetect01b	; ring detected

			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_RingDetect02_Ret	; continue to wait
; timeout
			MOVLW	_ME_TerminateIncomingCall01
			CALL	SetME_ProcessState
			BRA	ME_RingDetect01_Ret	;_Ret
ME_RingDetect01b:
; change ME status LED
		MOVLW	_Ring
		MOVWF	ME_LED_State
; change state
			MOVLW	_ME_RingDetect02
			CALL	SetME_ProcessState
			CALL	ME_RingLED_Timeout
			CALL	ME_ClearElapsedTime
			CALL	RingDetectInit
#if 1
			BTFSS	ME_Flags,_AnswerNeeded
			BRA	ME_RingDetect01_None
; print number if available
;	MOVLW	'Y'
;	CALL	QT_SendChar
;	LFSR	FSR1,CallingPartyNumberBuffer
;	MOVF	INDF1,w
;	CALL	DisplayHexValue
;	MOVLW	CR
;	CALL	QT_SendChar
		BTFSC	ME_Flags,_CallingPartyIdentified
		CALL	PrintCallingPartyNumber
			MOVLW	_ME_TerminateIncomingCall01
			CALL	SetME_ProcessState
			BRA	ME_CheckStatus02_Ret
ME_RingDetect01_None:
#endif
ME_RingDetect01ae:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_RingDetect01_Ret	; continue to wait
; timeout
; debug info here
; change state
			MOVLW	_ME_CheckIncomingSMS_01	;
			CALL	SetME_ProcessState
			BRA	ME_CheckStatus02_Ret
ME_RingDetect01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_RingDetect02:
; ring detection routine and getting the number of calling party
; waits for <CR><LF>RING<CR><LF> from ME
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_RingDetect02a		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar

			CALL	GetNumberOfCallingParty
			CALL	RingDetect
			BTFSC	STATUS,Z
			BRA	ME_RingDetect02b	; ring detected
ME_RingDetect02a:
			BRA	ME_RingDetect02r
ME_RingDetect02b:
		CALL	RingDetectInit
;		CALL	ClearRingsCounter
ME_RingDetect02r:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_RingDetect02_Ret	; continue to wait
; timeout
; change ME status LED
		MOVLW	_ConnectedToNetwork	; $$$ change later
		MOVWF	ME_LED_State
; change state
			MOVLW	_ME_RingDetect01
			CALL	SetME_ProcessState

			CALL	RingDetectInit
			CALL	ME_WaitRingTimeout
			CALL	ME_ClearElapsedTime
ME_RingDetect02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_TerminateIncomingCall01:
; Terminate call
		MOVLW	D'16'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_TerminateIncomingCall01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_TerminateIncomingCall02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerOK
			GOTO	ME_TerminateIncomingCall01_Ret
ME_TerminateIncomingCall01_Err:
			MOVLW	_Me_Error02L
			CALL	CriticalError
ME_TerminateIncomingCall01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_TerminateIncomingCall02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_TerminateIncomingCall02t	; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerOK	; answer is 'OK'
;			BRA	ME_TerminateIncomingCall02t
ME_TerminateIncomingCall02_OK:
; change state
			MOVLW	_ME_CheckIncomingSMS_01	;
			CALL	SetME_ProcessState
			BRA	ME_TerminateIncomingCall02_Ret
ME_TerminateIncomingCall02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_TerminateIncomingCall02_Ret	; continue to wait
; timeout
			BTFSS	Flag,_ME_AnswerOK
			BRA	ME_TerminateIncomingCall02_OK
; change state
		CALL	PrintCallingPartyNumber

			MOVLW	_ME_CheckIncomingSMS_01	;
			CALL	SetME_ProcessState
			BRA	ME_TerminateIncomingCall02_Ret
ME_TerminateIncomingCall02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckIncomingSMS_01:
			CALL	RX_TX
; do nothing
			MOVLW	_ME_CheckIncomingSMS_02
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_CheckIncomingSMS_02:
			CALL	RX_TX
; init variables
			MOVLW	0x01
			MOVWF	SMS_ReadIndex
			MOVLW	_ME_ReadSMS_01
			CALL	SetME_ProcessState
			RETURN

;--------------------------------------------------------------------
; in: SMS_ReadIndex: 0x01..0x0A
; out: zero flag is set if error
SendSMS_ReadIndex:
		MOVF	SMS_ReadIndex,w
		BZ	SendSMS_IndexError
		MOVLW	D'10'+1
		SUBWF	SMS_ReadIndex,w
		BC	SendSMS_IndexError	; >=(D'10'+1)
; check if '10'
		MOVLW	D'10'
		SUBWF	SMS_ReadIndex,w
		BZ	SendSMS_Index01
; send <index> (single char)
		MOVLW	'0'
		ADDWF	SMS_ReadIndex,w
		CALL	AddByteToTX_Queue
		BZ	SendSMS_IndexError
		BRA	SendSMS_IndexOk
; send '1','0'
SendSMS_Index01:
		MOVLW	'1'
		CALL	AddByteToTX_Queue
		BZ	SendSMS_IndexError
		MOVLW	'0'
		CALL	AddByteToTX_Queue
		BZ	SendSMS_IndexError
SendSMS_IndexOk:
		BCF	STATUS,Z
		RETURN
SendSMS_IndexError:
		BSF	STATUS,Z
		RETLW	0x00
;--------------------------------------------------------------------
ME_ReadSMS_01:
; Read in an SMS
; AT+CMGR=<index>
		MOVLW	D'38'
		CALL	SendCommandToME
		BTFSC	STATUS,Z
		BRA	ME_ReadSMS_01_Err
; send index
		RCALL	SendSMS_ReadIndex
		BZ	ME_ReadSMS_01_Err
; send <CR>
		MOVLW	CR
		CALL	AddByteToTX_Queue
		BTFSC	STATUS,Z
		BRA	ME_ReadSMS_01_Err


			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_ReadSMS_02
			CALL	SetME_ProcessState
			CALL	ParseReadSMS_ResponseInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_ReadSMS_01_Ret
ME_ReadSMS_01_Err:
			MOVLW	_Me_Error02R
			CALL	CriticalError
ME_ReadSMS_01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_ReadSMS_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_ReadSMS_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ParseReadSMS_Response
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; SMS detected (non-zero length)

			BRA	ME_ReadSMS_02t
ME_ReadSMS_02_Nothing:
			CALL	NoME_Response
			BRA	ME_ReadSMS_02_Ret
ME_ReadSMS_02_OK:
; verify length
		MOVF	SMS_Length,w
		BNZ	ME_ReadSMS_02_OKa
; Current SMS is empty
		GOTO	ME_DeleteIncomingSMS_03_OK
ME_ReadSMS_02_OKa:
; current SMS is not empty
; change state
	CALL	PrintSMSC_Number
	CALL	PDU_Decode
	BZ	ME_ReadSMS_02_OK1	; unsuccessful decoding - delete SMS
; print details if successful SMS decoding
	CALL	PrintSenderNumber
	CALL	PrintSMS_Text

; check if source of SMS-command is the number from EEPROM
		CALL	VerifySenderNumber
		MOVLW	_ME_DecodeIncomingSMS_01	; authorized source number
		BTFSS	STATUS,Z
		MOVLW	_ME_DeleteIncomingSMS_01	; not authorized source number
		CALL	SetME_ProcessState
			BRA	ME_ReadSMS_02_Ret
; unsuccessful SMS decoding
ME_ReadSMS_02_OK1:
			MOVLW	_ME_DeleteIncomingSMS_01
			CALL	SetME_ProcessState
			BRA	ME_ReadSMS_02_Ret
ME_ReadSMS_02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_ReadSMS_02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_ReadSMS_02_Nothing

	CALL	PrintPDU_DataBuffer
			BTFSC	ME_Flags,_Passed
			BRA	ME_ReadSMS_02_OK
; zero-length SMS (???)
; change state
			MOVLW	_ME_DeleteIncomingSMS_01
			CALL	SetME_ProcessState
			BRA	ME_ReadSMS_02_Ret
ME_ReadSMS_02_Ret:
			RETURN

;--------------------------------------------------------------------
; Verify SMS_SenderNumber and ReportNumber (from EEPROM) - both are zero-terminated strings
; out: zero flag is set if compare successful
VerifySenderNumber:
			LFSR	FSR1,SMS_SenderNumber
			MOVLW	HIGH	_EEe_ReportNumber
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ReportNumber
			MOVFF	WREG,EE_AddressL
VerifySenderNumber01:
			CALL	ExtEE_Read
			SUBWF	INDF1,w
			BNZ	VerifySenderNumberRetNone
			MOVF	INDF1,w
			BZ	VerifySenderNumberRetOk		; finished OK
; compare next char
			MOVF	POSTINC1,w	; dummy read
			CALL	IncEE_Address
			BRA	VerifySenderNumber01

VerifySenderNumberRetOk:
			BSF	STATUS,Z
			RETLW	0x00
VerifySenderNumberRetNone:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
ME_DecodeIncomingSMS_01:
		BCF	Flag,_Exit

		LFSR	FSR1,SMS_MessageData
;ME_DecodeIncomingSMS_01nxt:
		CALL	ChkActivateOutput0
		BNZ	ME_DecodeIncomingSMS_01a_n1
; enable Out0
			BSF	LATC,_Out0
;;		BTFSS	Flag,_Exit
;;		BRA	ME_DecodeIncomingSMS_01nxt
		BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01a_n1:
		LFSR	FSR1,SMS_MessageData
		CALL	ChkActivateOutput1
		BNZ	ME_DecodeIncomingSMS_01a_n2
; enable Out1
			BSF	LATC,_Out1
;;		BTFSS	Flag,_Exit
;;		BRA	ME_DecodeIncomingSMS_01nxt
		BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01a_n2:
		LFSR	FSR1,SMS_MessageData
		CALL	ChkActivateOutput2
		BNZ	ME_DecodeIncomingSMS_01a_n
; enable Out2
			BSF	LATC,_Out2
;;		BTFSS	Flag,_Exit
;;		BRA	ME_DecodeIncomingSMS_01nxt
		BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01a_n:
		LFSR	FSR1,SMS_MessageData
		CALL	ChkDeactivateOutput0
		BNZ	ME_DecodeIncomingSMS_01b_n1
; disable Out0
			BCF	LATC,_Out0
;;		BTFSS	Flag,_Exit
;;		BRA	ME_DecodeIncomingSMS_01nxt
		BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01b_n1:
		LFSR	FSR1,SMS_MessageData
		CALL	ChkDeactivateOutput1
		BNZ	ME_DecodeIncomingSMS_01b_n2
; disable Out1
			BCF	LATC,_Out1
;;		BTFSS	Flag,_Exit
;;		BRA	ME_DecodeIncomingSMS_01nxt
		BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01b_n2:
		LFSR	FSR1,SMS_MessageData
		CALL	ChkDeactivateOutput2
		BNZ	ME_DecodeIncomingSMS_01b_n
; disable Out2
			BCF	LATC,_Out2
;;		BTFSS	Flag,_Exit
;;		BRA	ME_DecodeIncomingSMS_01nxt
		BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01b_n:
; check for "STATUS"
		LFSR	FSR1,SMS_MessageData
		CALL	ChkStatus
		BNZ	ME_DecodeIncomingSMS_01c_n
; "STATUS" detected
; set retry counter
		MOVLW	0x03
		MOVFF	WREG,SMS_SendAttemptsCounter
; change state
			MOVLW	_ME_SendStatusSMS_01
			CALL	SetME_ProcessState
			BRA	ME_DecodeIncomingSMS_Ret
ME_DecodeIncomingSMS_01c_n:
; check for "Arm"
			LFSR	FSR1,SMS_MessageData
			CALL	ChkArm
			BNZ	ME_DecodeIncomingSMS_01d_n
; "Arm" detected
; modify USER process
			CALL	USER_PrepareToArm
			BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01d_n:
; check for "Disarm"
			LFSR	FSR1,SMS_MessageData
			CALL	ChkDisarm
			BNZ	ME_DecodeIncomingSMS_01e_n
; "Disarm" detected
; modify USER process
			CALL	USER_PrepareToDisarm
			BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01e_n:
			LFSR	FSR1,SMS_MessageData
			CALL	ChkClear
			BNZ	ME_DecodeIncomingSMS_01f_n
; "Clear" detected
; modify USER process
			CALL	USER_PrepareToClear
			BRA	ME_DecodeIncomingSMS_01_Exit
ME_DecodeIncomingSMS_01f_n:
; try to decode next command
; $$$
; change state
ME_DecodeIncomingSMS_01_Exit:
			MOVLW	_ME_DecodeIncomingSMS_02
			CALL	SetME_ProcessState
ME_DecodeIncomingSMS_Ret:
			RETURN

;--------------------------------------------------------------------
ME_DecodeIncomingSMS_02:
			MOVLW	_ME_DeleteIncomingSMS_01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
; in: ME_StateNext
; out: ME_TimeString (zero-terminated)
ME_GetTimeString01:
; Get time string from ME:
; AT+CCLK?<CR>
		MOVLW	D'44'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_GetTimeString01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_GetTimeString02
			CALL	SetME_ProcessState
; parse answer
			CALL	ParseTimeStringInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_GetTimeString01_Ret
ME_GetTimeString01_Err:
			MOVLW	_Me_Error02A1
			CALL	CriticalError
ME_GetTimeString01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_GetTimeString02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_GetTimeString02t	; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
		CALL	ParseTimeString
		BZ	ME_GetTimeString02b	; got time string

			BRA	ME_GetTimeString02t
ME_GetTimeString02b:
		BTFSC	ME_Flags,_Passed
		BRA	ME_GetTimeString02b1
		BSF	ME_Flags,_Passed
ME_GetTimeString02b1:
			BRA	ME_GetTimeString02t

ME_GetTimeString02_Nothing:
			CALL	NoME_Response
			BRA	ME_GetTimeString02_Ret
ME_GetTimeString02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_GetTimeString02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_GetTimeString02_Nothing

		BTFSS	ME_Flags,_Passed
		BRA	ME_GetTimeString02none
; print time string
	CALL	PrintTimeString
; return to the specified state
		MOVFF	ME_StateNext,WREG
			CALL	SetME_ProcessState
			BRA	ME_GetTimeString02_Ret
ME_GetTimeString02none:
; no response
		MOVLW	_ME_CheckAT_01
		CALL	SetME_ProcessState
			BRA	ME_GetTimeString02_Ret

ME_GetTimeString02err:
			BCF	ME_Flags,_Passed
			BRA	ME_GetTimeString02t
ME_GetTimeString02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SendStatusSMS_01:
; give up if necessary
	MOVFF	SMS_SendAttemptsCounter,WREG
	IORLW	0x00
	BZ	ME_SendStatusSMS_01_Exit
	DECF	WREG,f
	MOVFF	WREG,SMS_SendAttemptsCounter

; prepare where to go after
			MOVLW	_ME_SendStatusSMS_01A
#if 1
; OK
			MOVFF	WREG,ME_StateNext
; start process
			MOVLW	_ME_GetTimeString01
#endif
			CALL	SetME_ProcessState
			BRA	ME_SendStatusSMS_01_Ret
ME_SendStatusSMS_01_Exit:
		MOVLW	_ME_DeleteIncomingSMS_01
			CALL	SetME_ProcessState
			BRA	ME_SendStatusSMS_01_Ret
ME_SendStatusSMS_01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_SendStatusSMS_01A:
; prepare SMS text
		LFSR	FSR1,SMS_MessageData
; Add DeviceID
			LFSR	FSR1,SMS_MessageData
			CALL	CopyDeviceID_ToINDF1
; Add "Status: "
		MOVLW	'S'
		MOVWF	POSTINC1
		MOVLW	't'
		MOVWF	POSTINC1
		MOVLW	'a'
		MOVWF	POSTINC1
		MOVLW	't'
		MOVWF	POSTINC1
		MOVLW	'u'
		MOVWF	POSTINC1
		MOVLW	's'
		MOVWF	POSTINC1
		MOVLW	':'
		MOVWF	POSTINC1
		MOVLW	' '
		MOVWF	POSTINC1

			CALL	CopyUserProcessStatusToINDF1
; Add current LAC
; H
		SWAPF	CurrentLAC+1,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1

		MOVF	CurrentLAC+1,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1
; L
		SWAPF	CurrentLAC+0,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1

		MOVF	CurrentLAC+0,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1

		MOVLW	':'
		MOVWF	POSTINC1
; show current CID
; H
		SWAPF	CurrentCID+1,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1

		MOVF	CurrentCID+1,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1
; L
		SWAPF	CurrentCID+0,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1

		MOVF	CurrentCID+0,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	ME_SendStatusSMS_01A_Err
		MOVWF	POSTINC1
; show ME battery charge level
		MOVLW	' '
		MOVWF	POSTINC1
		MOVLW	'M'
		MOVWF	POSTINC1
		MOVLW	'B'
		MOVWF	POSTINC1
		MOVLW	':'
		MOVWF	POSTINC1
			MOVFF	ME_BatteryChargeLevelTemp,temp
			SWAPF	temp,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			BZ	ME_SendStatusSMS_01A_Err
			MOVWF	POSTINC1

			MOVFF	ME_BatteryChargeLevelTemp,WREG
			ANDLW	0x0F
			CALL	ConvertHexToChar
			BZ	ME_SendStatusSMS_01A_Err
			MOVWF	POSTINC1
; Add Env.temperature string
		CALL	CopyTemperatureToINDF1

; Add Timestamp
			CALL	CopyTimeStampToINDF1
; zero-terminated string
		CLRF	INDF1

; 
; prepare where to go after
		MOVLW	_ME_SendStatusSMS_01B
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_SendStatusSMS_01A_Ret
ME_SendStatusSMS_01A_Err:
			MOVLW	_Me_Error02Z
			CALL	CriticalError
			BRA	ME_SendStatusSMS_01_Ret
ME_SendStatusSMS_01A_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SendStatusSMS_01B:
#if 0
; verify send result
			BTFSC	AlarmFlags,_SMS_SentOK
			BRA	ME_SendStatusSMS_01Ba
; retry sending SMS
			MOVLW	_ME_SendStatusSMS_01
			CALL	SetME_ProcessState
			BRA	ME_SendStatusSMS_01B_Ret
ME_SendStatusSMS_01Ba:
#endif
			MOVLW	_ME_DeleteIncomingSMS_01
			CALL	SetME_ProcessState
ME_SendStatusSMS_01B_Ret:
			RETURN
;--------------------------------------------------------------------
; sends SMS
; in: SMS_MessageData - message text
; in: ME_StateNext - where to return on exit
; out: AlarmFlags,_SMS_SentOK
ME_SendSMS_01:
#if 1
; TEST -works OK
; print outgoing message text
		CALL	PrintSMS_Text
#endif
; for debugging purposes
		BTFSC	ME_Flags,_DoNotSendSMS
		BRA	ME_SendSMS_ExitOK

			BCF	AlarmFlags,_SMS_SentOK
			CALL	SendSMS_Command
			BZ	ME_SendSMS_01_Err

			CALL	ME_WaitSMS_CMD_PromptTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_SendSMS_02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerPrompt
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived
			GOTO	ME_SendSMS_01_Ret
ME_SendSMS_ExitErr:
			BCF	AlarmFlags,_SMS_SentOK
			BRA	ME_SendSMS_Exit
ME_SendSMS_ExitOK:
			BSF	AlarmFlags,_SMS_SentOK
ME_SendSMS_Exit:
			MOVFF	ME_StateNext,WREG
			CALL	SetME_ProcessState
			BRA	ME_SendSMS_01_Ret
ME_SendSMS_01_Err:
			MOVLW	_Me_Error02V
			CALL	CriticalError
ME_SendSMS_01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SendSMS_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SendSMS_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed
	BTFSS	ME_Flags,_Passed
	BRA	ME_SendSMS_02t
; prompt detected
		CALL	ME_SetWaitDataTimeout
		CALL	ME_ClearElapsedTime
		MOVLW	_ME_SendSMS_02W
		CALL	SetME_ProcessState
		BRA	ME_SendSMS_02_Ret
ME_SendSMS_02_Ok:
; got prompt ok
; change state
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
			MOVLW	_ME_SendSMS_03
			CALL	SetME_ProcessState
			BRA	ME_SendSMS_02_Ret
ME_SendSMS_02_Nothing:
; no ME response
			GOTO	ME_SendSMS_ExitErr
ME_SendSMS_02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SendSMS_02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_SendSMS_02_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_SendSMS_02_Ok
; unsuccessful sending
			BRA	ME_SendSMS_ExitErr
ME_SendSMS_02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SendSMS_02W:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SendSMS_02Wt		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
ME_SendSMS_02Wt:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SendSMS_02W_Ret	; continue to wait
		CALL	ME_SetWaitDataTimeout
		CALL	ME_ClearElapsedTime
		MOVLW	_ME_SendSMS_03
		CALL	SetME_ProcessState
ME_SendSMS_02W_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SendSMS_03:
; prepare SMS header
			CALL	SendSMS_Header
			BZ	ME_SendSMS_03_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_SendSMS_03A
			CALL	SetME_ProcessState
; expected answer
			GOTO	ME_SendSMS_03_Ret
ME_SendSMS_03_Err:
			MOVLW	_Me_Error02W
			CALL	CriticalErrorNQT
			GOTO	ME_SendSMS_ExitErr
ME_SendSMS_03_Ret:
			RETURN
;--------------------------------------------------------------------
ME_SendSMS_03A:
; Just send first portion of data
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SendSMS_03At		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			BRA	ME_SendSMS_03At
			BRA	ME_SendSMS_03A_Ret
ME_SendSMS_03At:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SendSMS_03A_Ret	; continue to wait
; timeout
			CALL	SendSMS_UserData
			BZ	ME_SendSMS_03A_Err

; expected answer
			MOVLW	_AnswerCMGS
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_Passed
			BCF	ME_Flags,_ResponseReceived

			CALL	ME_WaitSMS_CMD_ResponseTimeout
			CALL	ME_ClearElapsedTime
			MOVLW	_ME_SendSMS_04
			CALL	SetME_ProcessState
			BRA	ME_SendSMS_03A_Ret
ME_SendSMS_03A_Err:
			MOVLW	_Me_Error02A2
			CALL	CriticalErrorNQT
			GOTO	ME_SendSMS_ExitErr
ME_SendSMS_03A_Ret:
			RETURN

;--------------------------------------------------------------------
ME_SendSMS_04:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SendSMS_04t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed

			BTFSS	ME_Flags,_Passed
			BRA	ME_SendSMS_04t
; got answer
		CALL	ClearElapsedTime
		CALL	ME_SetWaitDataTimeout
		MOVLW	_ME_SendSMS_04W
		CALL	SetME_ProcessState
		BRA	ME_SendSMS_04_Ret
;			BRA	ME_SendSMS_04t
ME_SendSMS_04_Ok:
; change state
			GOTO	ME_SendSMS_ExitOK
ME_SendSMS_04_Nothing:
			CALL	NoME_Response
			BRA	ME_SendSMS_04_Ret
ME_SendSMS_04t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SendSMS_04_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_SendSMS_04_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_SendSMS_04_Ok
; unsuccessful sending
			BCF	AlarmFlags,_SMS_SentOK
			GOTO	ME_SendSMS_ExitErr
ME_SendSMS_04_Ret:
			RETURN

;--------------------------------------------------------------------
ME_SendSMS_04W:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SendSMS_04Wt		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
ME_SendSMS_04Wt:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SendSMS_04W_Ret	; continue to wait
; change state on timeout
			GOTO	ME_SendSMS_ExitOK
ME_SendSMS_04W_Ret:
			RETURN

;--------------------------------------------------------------------
ME_DeleteIncomingSMS_01:
; $$$
;		MOVLW	_ME_MakeCall01
			MOVLW	_ME_DeleteIncomingSMS_02
			CALL	SetME_ProcessState
; $$$ HALT HERE
			RETURN

;--------------------------------------------------------------------
ME_DeleteIncomingSMS_02:
; Delete an SMS
; AT+CMGD=<index>
; Prepare SMS index (1..10)
		MOVLW	D'42'
		CALL	SendCommandToME
		BTFSC	STATUS,Z
		BRA	ME_DeleteIncomingSMS_02_Err
; send index
		CALL	SendSMS_ReadIndex
		BZ	ME_DeleteIncomingSMS_02_Err
; send <CR>
		MOVLW	CR
		CALL	AddByteToTX_Queue
		BTFSC	STATUS,Z
		BRA	ME_DeleteIncomingSMS_02_Err


			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_DeleteIncomingSMS_03
			CALL	SetME_ProcessState

			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_DeleteIncomingSMS_02_Ret
ME_DeleteIncomingSMS_02_Err:
			MOVLW	_Me_Error02X
			CALL	CriticalError
ME_DeleteIncomingSMS_02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_DeleteIncomingSMS_03:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_DeleteIncomingSMS_03t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; 'OK' detected

			BRA	ME_DeleteIncomingSMS_03t
ME_DeleteIncomingSMS_03_Nothing:
			CALL	NoME_Response
			BRA	ME_DeleteIncomingSMS_03_Ret
; also external entry
ME_DeleteIncomingSMS_03_OK:
; increment SMS index. if index>max then finish
		INCF	SMS_ReadIndex,f
		MOVF	SMS_ReadIndex,w
		SUBLW	D'10'
		MOVLW	0x01
		BTFSS	STATUS,C
		MOVWF	SMS_ReadIndex
		BRA	ME_DeleteIncomingSMS_03_Fin

ME_DeleteIncomingSMS_03t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_DeleteIncomingSMS_03_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_DeleteIncomingSMS_03_Nothing

			BTFSC	ME_Flags,_Passed
			BRA	ME_DeleteIncomingSMS_03_OK
; other condition
ME_DeleteIncomingSMS_03_Fin:
; change state
			MOVLW	0x01
			SUBWF	SMS_ReadIndex,w

			MOVLW	_ME_ReadSMS_01		; 
			BTFSC	STATUS,Z
			MOVLW	_ME_ReadCurrentTime20 	;
			CALL	SetME_ProcessState
			BRA	ME_DeleteIncomingSMS_03_Ret
ME_DeleteIncomingSMS_03_Ret:

			RETURN
;--------------------------------------------------------------------
ME_ReadCurrentTime20:
; prepare where to go after
			MOVLW	_ME_Sensor0_Monitor 	;
			MOVFF	WREG,ME_StateNext
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_Sensor0_Monitor:
; check if we need to send an alarm SMS for this sensor
		MOVLB	(AlarmMessageFlags>>8)
			MOVLW	(1<<_ActivateAlarmSMS0)
			ANDWF	AlarmMessageFlags,w,BANKED
		MOVLB	0x00
			BZ	ME_Sensor0_Monitor20	; no further checking
; check if we already sent an SMS
		MOVLB	(AlarmMessageFlags>>8)
			MOVLW	(1<<_AlarmSMS0_Sent)
			ANDWF	AlarmMessageFlags,w,BANKED
		MOVLB	0x00
			BNZ	ME_Sensor0_Monitor20		; sent already
; we need to send an SMS
; set flag to avoid duplicate messages
		MOVLB	(AlarmMessageFlags>>8)
			BSF	AlarmMessageFlags,_AlarmSMS0_Sent,BANKED
		MOVLB	0x00
; notify ("Sensor0" event)
; Add DeviceID
			LFSR	FSR1,SMS_MessageData
			CALL	CopyDeviceID_ToINDF1
; Add user-defined message for sensor 0
			MOVLW	HIGH	_EEe_Sensor0_Message
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor0_Message
			MOVFF	WREG,EE_AddressL
			CALL	CopyExtEE_MsgToINDF1
; Add Timestamp
			CALL	CopyTimeStampToINDF1
; zero-terminate
			CLRF	POSTINC1
; 
; prepare where to go after
		MOVLW	_ME_Sensor0_Monitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_Sensor0_MonitorRet
ME_Sensor0_Monitor20:
			MOVLW	_ME_Sensor1_Monitor
			CALL	SetME_ProcessState
;			BRA	ME_Sensor0_MonitorRet
ME_Sensor0_MonitorRet:
			RETURN
;--------------------------------------------------------------------
ME_Sensor0_Monitor01:
			MOVLW	_ME_Sensor1_Monitor
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_Sensor1_Monitor:
; check if we need to send an alarm SMS for this sensor
		MOVLB	(AlarmMessageFlags>>8)
			MOVLW	(1<<_ActivateAlarmSMS1)
			ANDWF	AlarmMessageFlags,w,BANKED
		MOVLB	0x00
			BZ	ME_Sensor1_Monitor20	; no further checking
; check if we already sent an SMS
		MOVLB	(AlarmMessageFlags>>8)
			MOVLW	(1<<_AlarmSMS1_Sent)
			ANDWF	AlarmMessageFlags,w,BANKED
		MOVLB	0x00
			BNZ	ME_Sensor1_Monitor20		; sent already
; we need to send an SMS
; set flag to avoid duplicate messages
		MOVLB	(AlarmMessageFlags>>8)
			BSF	AlarmMessageFlags,_AlarmSMS1_Sent,BANKED
		MOVLB	0x00
; Add DeviceID
			LFSR	FSR1,SMS_MessageData
			CALL	CopyDeviceID_ToINDF1

; Add user-defined message for sensor 1
			MOVLW	HIGH	_EEe_Sensor1_Message
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor1_Message
			MOVFF	WREG,EE_AddressL
			CALL	CopyExtEE_MsgToINDF1
; Add Timestamp
			CALL	CopyTimeStampToINDF1
; zero-terminate
			CLRF	POSTINC1
;
; prepare where to go after
		MOVLW	_ME_Sensor1_Monitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_Sensor1_MonitorRet
ME_Sensor1_Monitor20:
			MOVLW	_ME_Sensor2_Monitor
			CALL	SetME_ProcessState
;			BRA	ME_Sensor1_MonitorRet
ME_Sensor1_MonitorRet:
			RETURN
;--------------------------------------------------------------------
ME_Sensor1_Monitor01:
			MOVLW	_ME_Sensor2_Monitor
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_Sensor2_Monitor:
; check if we need to send an alarm SMS for this sensor
		MOVLB	(AlarmMessageFlags>>8)
			MOVLW	(1<<_ActivateAlarmSMS2)
			ANDWF	AlarmMessageFlags,w,BANKED
		MOVLB	0x00
			BZ	ME_Sensor2_Monitor20	; no further checking
; check if we already sent an SMS
		MOVLB	(AlarmMessageFlags>>8)
			MOVLW	(1<<_AlarmSMS2_Sent)
			ANDWF	AlarmMessageFlags,w,BANKED
		MOVLB	0x00
			BNZ	ME_Sensor2_Monitor20		; sent already
; we need to send an SMS
; set flag to avoid duplicate messages
		MOVLB	(AlarmMessageFlags>>8)
			BSF	AlarmMessageFlags,_AlarmSMS2_Sent,BANKED
		MOVLB	0x00
; notify ("Sensor2" event)
; Add DeviceID
			LFSR	FSR1,SMS_MessageData
			CALL	CopyDeviceID_ToINDF1

; Add user-defined message for sensor 2
			MOVLW	HIGH	_EEe_Sensor2_Message
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_Sensor2_Message
			MOVFF	WREG,EE_AddressL
			CALL	CopyExtEE_MsgToINDF1

; Add Timestamp
			CALL	CopyTimeStampToINDF1
; zero-terminate
			CLRF	POSTINC1
 
; 
; prepare where to go after
		MOVLW	_ME_Sensor2_Monitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_Sensor2_MonitorRet
ME_Sensor2_Monitor20:
			MOVLW	_ME_SourcePowerMonitor
			CALL	SetME_ProcessState
;			BRA	ME_Sensor2_MonitorRet
ME_Sensor2_MonitorRet:
			RETURN
;--------------------------------------------------------------------
ME_Sensor2_Monitor01:
			MOVLW	_ME_SourcePowerMonitor
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_SourcePowerMonitorInit:
#if (PowerMonitorFlag>>8)!=0x01
	ERROR	"Should be in RAM page 01"
#endif
			MOVLB	PowerMonitorFlag>>8
			BCF	PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
; set flag to avoid "Power restored" message on power-up
			BSF	PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED
			MOVLB	0x00
			MOVFF	PowerLossCountdown,PowerLossCountdownTemp
			MOVFF	PowerRestoreCountdown,PowerRestoreCountdownTemp
			RETURN
;--------------------------------------------------------------------
ME_SourcePowerMonitor:
			RCALL	CheckSourcePowerPresenseFlag
			BNZ	ME_SourcePowerMonitor01a
; source power is not present
		MOVLB	PowerMonitorFlag>>8
			BTFSC	PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
			BRA	ME_SourcePowerMonitor50		; already notified, skip
; 
			DECF	PowerLossCountdownTemp,f,BANKED
			BNZ	ME_SourcePowerMonitor50		; interval not verified

			BSF	PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
			BCF	PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED

			BTFSS	PowerMonitorFlag,_NotifyOnPowerLoss,BANKED
			BRA	ME_SourcePowerMonitor02
		MOVLB	0x00
; notify ("Power Loss" event)
; $$$
			LFSR	FSR1,SMS_MessageData
			MOVLW	HIGH	SMS_PowerLostMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	SMS_PowerLostMessage
			MOVWF	TBLPTRL
			CALL	CopyProgMemDataToINDF1Z
; 
; prepare where to go after
		MOVLW	_ME_SourcePowerMonitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_SourcePowerMonitorRetOnly

;
			BRA	ME_SourcePowerMonitor50
ME_SourcePowerMonitor02:
			BRA	ME_SourcePowerMonitor50
ME_SourcePowerMonitor01a:
; source power present
			MOVFF	PowerLossCountdown,PowerLossCountdownTemp
;			BRA	ME_SourcePowerMonitor50

ME_SourcePowerMonitor50:
			RCALL	CheckSourcePowerPresenseFlag
			BZ	ME_SourcePowerMonitor51
; source power is present
		MOVLB	PowerMonitorFlag>>8
			BTFSC	PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED
			BRA	ME_SourcePowerMonitor90		; already notified, skip
; 
			DECF	PowerRestoreCountdownTemp,f,BANKED
			BNZ	ME_SourcePowerMonitor90		; interval not verified

		MOVLB	PowerMonitorFlag>>8
			BSF	PowerMonitorFlag,_NotifyOnPowerRestoreDone,BANKED
			BCF	PowerMonitorFlag,_NotifyOnPowerLossDone,BANKED
			BTFSS	PowerMonitorFlag,_NotifyOnPowerRestore,BANKED
			BRA	ME_SourcePowerMonitor52
		MOVLB	0x00
; notify ("Power Restored" event)
; $$$
			LFSR	FSR1,SMS_MessageData
			MOVLW	HIGH	SMS_PowerRestoredMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	SMS_PowerRestoredMessage
			MOVWF	TBLPTRL
			CALL	CopyProgMemDataToINDF1Z
; 
; prepare where to go after
		MOVLW	_ME_SourcePowerMonitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_SourcePowerMonitorRetOnly
;
			BRA	ME_SourcePowerMonitor90
ME_SourcePowerMonitor52:
			BRA	ME_SourcePowerMonitor50
ME_SourcePowerMonitor51:
; source power is not present
			MOVFF	PowerRestoreCountdown,PowerRestoreCountdownTemp
			BRA	ME_SourcePowerMonitor90
ME_SourcePowerMonitor90:
		MOVLB	0x00

ME_SourcePowerMonitorRet:
			MOVLW	_ME_SourcePowerMonitor01
			CALL	SetME_ProcessState
ME_SourcePowerMonitorRetOnly:
			RETURN
;--------------------------------------------------------------------
ME_SourcePowerMonitor01:
			MOVLW	_ME_BatteryPowerMonitor
			CALL	SetME_ProcessState
			RETURN

;--------------------------------------------------------------------
SetSourcePowerPresenseFlag:
#if (PowerMonitorFlag>>8)!=0x01
	ERROR	"Should be in RAM page 01"
#endif
			MOVLB	PowerMonitorFlag>>8
			BSF	PowerMonitorFlag,_SourcePowerPresent,BANKED
			MOVLB	0x00
			RETURN
;--------------------------------------------------------------------
ClearSourcePowerPresenseFlag:
#if (PowerMonitorFlag>>8)!=0x01
	ERROR	"Should be in RAM page 01"
#endif
			MOVLB	PowerMonitorFlag>>8
			BCF	PowerMonitorFlag,_SourcePowerPresent,BANKED
			MOVLB	0x00
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if flag is clear (power not present)
CheckSourcePowerPresenseFlag:
#if (PowerMonitorFlag>>8)!=0x01
	ERROR	"Should be in RAM page 01"
#endif
			MOVLB	PowerMonitorFlag>>8
			BCF	STATUS,Z
			BTFSS	PowerMonitorFlag,_SourcePowerPresent,BANKED
			BSF	STATUS,Z
			MOVLB	0x00
			RETURN
;--------------------------------------------------------------------
ME_BatteryPowerMonitorInit:
#if (PowerMonitorFlag>>8)!=0x01
	ERROR	"Should be in RAM page 01"
#endif
			MOVLB	BatteryPowerMonitorFlag>>8
			BCF	BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
			MOVLB	0x00
			RETURN
;--------------------------------------------------------------------
ME_BatteryPowerMonitor:
		MOVLB	BatteryPowerMonitorFlag>>8
			BTFSC	BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
			BRA	ME_BatteryPowerMonitor50		; already notified, skip
; check if battery capacity is low
			MOVF	BatteryLevelLow,w,BANKED
			SUBWF	BatteryCapacity,w,BANKED
			BC	ME_BatteryPowerMonitor10	; Capacity>=LowLevel,OK
; Capacity is less
			BSF	BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
		MOVLB	0x00
; notify ("Low battery" event)
; $$$
			LFSR	FSR1,SMS_MessageData
			MOVLW	HIGH	SMS_LowBatteryMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	SMS_LowBatteryMessage
			MOVWF	TBLPTRL
			CALL	CopyProgMemDataToINDF1Z
; 
; prepare where to go after
		MOVLW	_ME_BatteryPowerMonitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_BatteryPowerMonitorRetOnly

ME_BatteryPowerMonitor10:
			BRA	ME_BatteryPowerMonitor90
; already notified
ME_BatteryPowerMonitor50:
; check if battery capacity is more than minimum OK level
			MOVF	BatteryLevelMinOk,w,BANKED
			SUBWF	BatteryCapacity,w,BANKED
			BC	ME_BatteryPowerMonitor20	; Capacity>=MinOkLevel

			BRA	ME_BatteryPowerMonitor90
ME_BatteryPowerMonitor20:
; reset flag
			BCF	BatteryPowerMonitorFlag,_NotifyOnLowBatteryDone,BANKED
			BRA	ME_BatteryPowerMonitor90
ME_BatteryPowerMonitor90:
		MOVLB	0x00
			MOVLW	_ME_BatteryPowerMonitor01
			CALL	SetME_ProcessState
ME_BatteryPowerMonitorRetOnly:
			RETURN
;--------------------------------------------------------------------
ME_BatteryPowerMonitor01:
			MOVLW	_ME_BatteryMonitor
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_BatteryMonitorInit:
#if (ME_BatteryMonitorFlag>>8)!=0x01
	ERROR	"Should be in RAM page 01"
#endif
			MOVLB	ME_BatteryMonitorFlag>>8
			BCF	ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
			MOVLB	0x00
			RETURN
;--------------------------------------------------------------------
ME_BatteryMonitor:
; source power is not present
		MOVLB	ME_BatteryMonitorFlag>>8
			BTFSC	ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
			BRA	ME_BatteryMonitor50		; already notified, skip
; check if battery capacity is low
			MOVF	ME_BatteryLevelLow,w,BANKED
			SUBWF	ME_BatteryChargeLevel,w,BANKED
			BC	ME_BatteryMonitor10	; Capacity>=LowLevel,OK
; Capacity is less
			BSF	ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
; Check configuration flag
			BTFSS	ME_BatteryMonitorFlag,_NotifyOnLowME_Battery,BANKED
			BRA	ME_BatteryMonitor90	; notification disabled in configuration
		MOVLB	0x00

; notify ("Low ME battery" event)
			LFSR	FSR1,SMS_MessageData
			MOVLW	HIGH	SMS_LowME_BatteryMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	SMS_LowME_BatteryMessage
			MOVWF	TBLPTRL
			CALL	CopyProgMemDataToINDF1Z
; 
; prepare where to go after
		MOVLW	_ME_BatteryMonitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_BatteryMonitorRetOnly

ME_BatteryMonitor10:
			BRA	ME_BatteryMonitor90
; already notified
ME_BatteryMonitor50:
; check if battery capacity is more than minimum OK level
			MOVF	ME_BatteryLevelMinOk,w,BANKED
			SUBWF	ME_BatteryChargeLevel,w,BANKED
			BC	ME_BatteryMonitor20	; Charge>=MinOkLevel

			BRA	ME_BatteryMonitor90
ME_BatteryMonitor20:
; reset flag
			BCF	ME_BatteryMonitorFlag,_NotifyOnLowME_BatteryDone,BANKED
			BRA	ME_BatteryMonitor90
ME_BatteryMonitor90:
		MOVLB	0x00
			MOVLW	_ME_BatteryMonitor01
			CALL	SetME_ProcessState
ME_BatteryMonitorRetOnly:
			RETURN
;--------------------------------------------------------------------
ME_BatteryMonitor01:
			MOVLW	_ME_EnvTemperatureMonitor
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_EnvTemperatureMonitorInit:
		MOVLB	EnvTemperatureMonitorFlag>>8
			BSF	EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone,BANKED
			BSF	EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone,BANKED
		MOVLB	0x00
			RETURN
;--------------------------------------------------------------------
ME_EnvTemperatureMonitor:
; LOW temperature checking
		MOVLB	EnvTemperatureMonitorFlag>>8
			BTFSC	EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone,BANKED
			BRA	ME_EnvTemperatureMonitor20		; already notified, skip
; check if EnvTemperature is less than low threshold
; compare LOW threshold
			MOVFF	TemperatureThresholdLow,WREG
			MOVLB	EnvTemperatureMonitorFlag>>8
			SUBWF	EnvTemperature,w,BANKED
		MOVLB	0x00
			BNN	ME_EnvTemperatureMonitor10	; temperature is not too low
		MOVLB	EnvTemperatureMonitorFlag>>8
; ME_EnvTemperatureMonitorTooLow
			BSF	EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone,BANKED
		MOVLB	0x00
; notify ("Temperature is below lower threshold" event)
; $$$
			LFSR	FSR1,SMS_MessageData
			MOVLW	HIGH	SMS_LowTemperatureMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	SMS_LowTemperatureMessage
			MOVWF	TBLPTRL
			CALL	CopyProgMemDataToINDF1Z
; 
; prepare where to go after
		MOVLW	_ME_EnvTemperatureMonitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_EnvTemperatureMonitorRetOnly
; already notified
ME_EnvTemperatureMonitor20:
; check if EnvTemperature is more than (low threshold+delta)
; compare LOW threshold
			MOVFF	TemperatureThresholdLow,WREG
			ADDWF	TemperatureDelta,w,BANKED
		MOVLB	EnvTemperature>>8
			SUBWF	EnvTemperature,w,BANKED
		MOVLB	0x00
			BN	ME_EnvTemperatureMonitor10	; temperature is less
		MOVLB	EnvTemperatureMonitorFlag>>8
			BCF	EnvTemperatureMonitorFlag,_NotifyOnLowEnvTemperatureDone
			BRA	ME_EnvTemperatureMonitor50
; temperature is not too low
ME_EnvTemperatureMonitor10:
			BRA	ME_EnvTemperatureMonitor50
; already notified
ME_EnvTemperatureMonitor50:
; HIGH temperature checking
		MOVLB	EnvTemperatureMonitorFlag>>8
			BTFSC	EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone,BANKED
			BRA	ME_EnvTemperatureMonitor20a		; already notified, skip
; check if EnvTemperature is more than high threshold
; compare LOW threshold
			MOVFF	TemperatureThresholdHigh,WREG
		MOVLB	EnvTemperatureMonitorFlag>>8
			SUBWF	EnvTemperature,w,BANKED
		MOVLB	0x00
			BN	ME_EnvTemperatureMonitor10a	; temperature is not too high
		MOVLB	EnvTemperatureMonitorFlag>>8
; ME_EnvTemperatureMonitorTooHigh
			BSF	EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone,BANKED
		MOVLB	0x00
; notify ("Temperature is above upper threshold" event)
; $$$
			LFSR	FSR1,SMS_MessageData
			MOVLW	HIGH	SMS_HighTemperatureMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	SMS_HighTemperatureMessage
			MOVWF	TBLPTRL
			CALL	CopyProgMemDataToINDF1Z
; 
; prepare where to go after
		MOVLW	_ME_EnvTemperatureMonitor01
		MOVFF	WREG,ME_StateNext
; start send process
			MOVLW	_ME_SendSMS_01
			CALL	SetME_ProcessState
			BRA	ME_EnvTemperatureMonitorRetOnly
; already notified
ME_EnvTemperatureMonitor20a:
; check if EnvTemperature is less than (high threshold-delta)
; compare LOW threshold
			MOVFF	TemperatureDelta,WREG
			SUBWF	TemperatureThresholdHigh,w,BANKED
		MOVLB	ME_BatteryMonitorFlag>>8
			SUBWF	EnvTemperature,w,BANKED
		MOVLB	0x00
			BNN	ME_EnvTemperatureMonitor10a	; temperature is more
		MOVLB	EnvTemperatureMonitorFlag>>8
			BCF	EnvTemperatureMonitorFlag,_NotifyOnHighEnvTemperatureDone
			BRA	ME_EnvTemperatureMonitor50a
; temperature is not too low
ME_EnvTemperatureMonitor10a:
;			BRA	ME_EnvTemperatureMonitor50a
ME_EnvTemperatureMonitor50a
;			BRA	ME_EnvTemperatureMonitor90
ME_EnvTemperatureMonitor90:
#if 0
		MOVLB	0x01
		MOVLW	-D'3'
		MOVWF	TemperatureThresholdLow,BANKED
		MOVLW	D'30'
		MOVWF	TemperatureThresholdHigh,BANKED
		MOVLB	0x00
; compare HIGH threshold
		MOVFF	TemperatureThresholdHigh,WREG
		MOVLB	ME_BatteryMonitorFlag>>8
		SUBWF	EnvTemperature,w
		MOVLB	0x00
		BNN	ME_EnvTemperatureMonitorTooHigh
; compare LOW threshold
		MOVFF	TemperatureThresholdLow,WREG
		MOVLB	ME_BatteryMonitorFlag>>8
		SUBWF	EnvTemperature,w
		MOVLB	0x00
		BN	ME_EnvTemperatureMonitorTooLow
		BRA	$
ME_EnvTemperatureMonitorTooLow:
		BRA	$	
ME_EnvTemperatureMonitorTooHigh:
		BRA	$	
ME_EnvTemperatureMonitor90:
#endif
		MOVLB	0x00
			MOVLW	_ME_EnvTemperatureMonitor01
			CALL	SetME_ProcessState
ME_EnvTemperatureMonitorRetOnly:
			RETURN
;--------------------------------------------------------------------
ME_EnvTemperatureMonitor01:
			MOVLW	_ME_MakeCall01
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_MakeCall01:
#if 0
; do not make any calls (for testing)
			BTFSC	AlarmFlags,_EnableCalls
			BRA	ME_MakeCall01a
#endif
ME_MakeCall01x:
; change state
			MOVLW	_ME_CheckNetworkReg01
			CALL	SetME_ProcessState
			BRA	ME_MakeCall01_Ret
ME_MakeCall01a:
			MOVF	NumberOfAttemptsToCall,f
			BZ	ME_MakeCall01x

			MOVLW	'A'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'T'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'D'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'T'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
#if 1
; get number to dial from EEPROM
; Read Report Number from EEPROM
			MOVLW	HIGH	_EEe_ReportNumberToCall
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ReportNumberToCall
			MOVFF	WREG,EE_AddressL
ME_MakeCall01b:
			CALL	ExtEE_Read
			MOVFF	WREG,CharTemp1
			IORLW	0x00
			BZ	ME_MakeCall01c
				CALL	AddByteToTX_Queue
				BZ	ME_MakeCall01_Err
			CALL	IncEE_Address
			BRA	ME_MakeCall01b
ME_MakeCall01c:

#endif
#if 0
; for testing only
			MOVLW	'5'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'5'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'5'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'8'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'5'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'6'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	'4'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
#endif
			MOVLW	';'
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
			MOVLW	CR
			CALL	AddByteToTX_Queue
			BZ	ME_MakeCall01_Err
; expected answer
			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerOK
			CALL	ME_WaitOutgoinCallTimeout	; ME_SetWaitDataTimeout
; change state
			MOVLW	_ME_MakeCall02
			CALL	SetME_ProcessState
			BRA	ME_MakeCall01_Ret
ME_MakeCall01_Err:
			MOVLW	_Me_Error02S
			CALL	CriticalError
			BRA	ME_MakeCall01_Ret
ME_MakeCall01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_MakeCall02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_MakeCall02t	; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerOK	; answer is 'OK'
			BRA	ME_MakeCall02t
ME_MakeCall02_OK:
; initialize counter
			MOVLW	HIGH	_OutCallLength
			MOVWF	CallLengthH
			MOVLW	LOW	_OutCallLength
			MOVWF	CallLengthL
; change state
			MOVLW	_ME_CheckCallStatus01	;
			CALL	SetME_ProcessState
			BRA	ME_MakeCall02_Ret
ME_MakeCall02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_MakeCall02_Ret	; continue to wait
; timeout
			BTFSS	Flag,_ME_AnswerOK
			BRA	ME_MakeCall02_OK
; change state
; 
			BRA	ME_MakeCall02_OK
ME_MakeCall02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckCallStatus01:
; Query the telephone status
		MOVLW	D'09'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_CheckCallStatus01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_CheckCallStatus02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_CallInProgress
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerRing
			BCF	ME_Flags,_ResponseReceived
			BRA	ME_CheckCallStatus01_Ret
ME_CheckCallStatus01_Err:
			MOVLW	_Me_Error02K
			CALL	CriticalError
ME_CheckCallStatus01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_CheckCallStatus02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_CheckCallStatus02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerRing	; status string detected

			BRA	ME_CheckCallStatus02t
; call in progress
ME_CheckCallStatus02_OK:
; change state
			MOVLW	_ME_OutCallInProgress01
			CALL	SetME_ProcessState
			BRA	ME_CheckCallStatus02_Ret
ME_CheckCallStatus02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_CheckCallStatus02_Ret	; continue to wait
; timeout
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_CheckCallStatus02d
; check if call in progress
			BTFSC	Flag,_ME_AnswerRing
			BRA	ME_CheckCallStatus02_OK
; continue anyway
; change state
			MOVLW	_ME_CheckNetworkReg01	;
			CALL	SetME_ProcessState
			BRA	ME_CheckCallStatus02_Ret
ME_CheckCallStatus02d:
; if no answer from ME
;			CALL	NoME_Response
;			MOVLW	_ME_CheckIfAvail01
			MOVLW	_ME_TerminateOutgoingCall01
			CALL	SetME_ProcessState
			BRA	ME_CheckCallStatus02_Ret
ME_CheckCallStatus02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_OutCallInProgress01:
			DECF	CallLengthL,f
			MOVLW	0xFF
			SUBWF	CallLengthL,w
			BNZ	ME_OutCallInProgress01a
;
			DECF	CallLengthH,f
			MOVLW	0xFF
			SUBWF	CallLengthH,w
			BNZ	ME_OutCallInProgress01a
; timeout
			CLRF	CallLengthH
			CLRF	CallLengthL
; decrement number of call attempts (zero if gave up)
			MOVF	NumberOfAttemptsToCall,f
			BTFSS	STATUS,Z
			DECF	NumberOfAttemptsToCall,f
; change state
			MOVLW	_ME_TerminateOutgoingCall01
			CALL	SetME_ProcessState
ME_OutCallInProgress01a:
			RETURN
;--------------------------------------------------------------------
ME_OutCallInProgress02:
; not used
			RETURN
;--------------------------------------------------------------------
ME_TerminateOutgoingCall01:
; Terminate call
		MOVLW	D'16'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_TerminateOutgoingCall01_Err

			CALL	ME_TerminateCallTimeout	; ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_TerminateOutgoingCall02
			CALL	SetME_ProcessState
; expected answer
			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerOK
			GOTO	ME_TerminateOutgoingCall01_Ret
ME_TerminateOutgoingCall01_Err:
			MOVLW	_Me_Error02T
			CALL	CriticalError
ME_TerminateOutgoingCall01_Ret:
			RETURN
;--------------------------------------------------------------------
ME_TerminateOutgoingCall02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_TerminateOutgoingCall02t	; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	Flag,_ME_AnswerOK	; answer is 'OK'
			BRA	ME_TerminateOutgoingCall02t
ME_TerminateOutgoingCall02_OK:
; change state
			MOVLW	_ME_DeleteLastNumberRedialMem01	; _ME_CheckNetworkReg01	;
			CALL	SetME_ProcessState
			BRA	ME_TerminateOutgoingCall02_Ret
ME_TerminateOutgoingCall02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_TerminateOutgoingCall02_Ret	; continue to wait
; timeout
			BTFSS	Flag,_ME_AnswerOK
			BRA	ME_TerminateOutgoingCall02_OK
; change state
			MOVLW	_ME_DeleteLastNumberRedialMem01
			CALL	SetME_ProcessState
			BRA	ME_TerminateOutgoingCall02_Ret
ME_TerminateOutgoingCall02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_DeleteLastNumberRedialMem01:
; send "AT^SDLD" command
		MOVLW	D'40'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_DeleteLastNumberRedialMem01_E

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_DeleteLastNumberRedialMem02
			CALL	SetME_ProcessState

			MOVLW	_AnswerOK
			CALL	ME_VerifyAnswerInit
			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_Passed
			GOTO	ME_DeleteLastNumberRedialMem01_Ret
ME_DeleteLastNumberRedialMem01_E:
			MOVLW	_Me_Error02U
			CALL	CriticalError
ME_DeleteLastNumberRedialMem01_R:
			RETURN
;--------------------------------------------------------------------
ME_DeleteLastNumberRedialMem02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_DeleteLastNumberRedialMem02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; 'OK' detected

			BRA	ME_DeleteLastNumberRedialMem02t
ME_DeleteLastNumberRedialMem02_N:
			CALL	NoME_Response
			BRA	ME_DeleteLastNumberRedialMem02_R
ME_DeleteLastNumberRedialMem02_K:
; change state
			MOVLW	_ME_CheckNetworkReg01
			CALL	SetME_ProcessState
			BRA	ME_DeleteLastNumberRedialMem02_R
ME_DeleteLastNumberRedialMem02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_DeleteLastNumberRedialMem02_R	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_DeleteLastNumberRedialMem02_N

			BTFSC	ME_Flags,_Passed
			BRA	ME_DeleteLastNumberRedialMem02_K
; change state
			MOVLW	_ME_CheckAT_01
			CALL	SetME_ProcessState
			BRA	ME_DeleteLastNumberRedialMem02_R
ME_DeleteLastNumberRedialMem02_R:
			RETURN

;--------------------------------------------------------------------
ME_SelectPrefMessageStorage01:
		MOVLW	D'29'
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_SelectPrefMsgStorage01_Err

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
			MOVLW	_ME_SelectPrefMessageStorage02
			CALL	SetME_ProcessState
; 
			BRA	ME_SelectPrefMsgStorage01_Ret
ME_SelectPrefMsgStorage01_Err:
			MOVLW	_Me_Error02N
			CALL	CriticalError
ME_SelectPrefMsgStorage01_Ret:
			RETURN

;--------------------------------------------------------------------
ME_SelectPrefMessageStorage02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	ME_SelectPrefMessageStorage02a		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_ResponsesFlag
		CALL	QT_SendChar
;			CALL	ME_VerifyAnswer
;			BTFSC	STATUS,Z
;			BRA	ME_SelectPrefMessageStorage02b	; string detected
ME_SelectPrefMessageStorage02a:
			BRA	ME_SelectPrefMessageStorage02r
ME_SelectPrefMessageStorage02b:
; change state
;			MOVLW	_ME_ParseSMS_01
;			CALL	SetME_ProcessState

			BRA	ME_SelectPrefMsgStorage02_Ret
ME_SelectPrefMessageStorage02r:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SelectPrefMsgStorage02_Ret	; continue to wait
; timeout
; continue anyway
; change state
			MOVLW	_ME_SetNetworkReg01	; $$$
			CALL	SetME_ProcessState
			BRA	ME_SelectPrefMsgStorage02_Ret
ME_SelectPrefMsgStorage02_Ret:
			RETURN

;--------------------------------------------------------------------
; copies CurrentLAC and CurrentCID values (if they are read from ME)
;  to LastValidLAC and LastValidCID
UpdateLastValidCID:
; check current LAC and CID for validity
			MOVF	CurrentLAC+0,w
			IORWF	CurrentLAC+1,w
			IORWF	CurrentCID+0,w
			IORWF	CurrentCID+1,w
			BZ	UpdateLastValidCID_NA
; valid values - update
			MOVFF	CurrentLAC+0,LastValidLAC+0
			MOVFF	CurrentLAC+1,LastValidLAC+1
			MOVFF	CurrentCID+0,LastValidCID+0
			MOVFF	CurrentCID+1,LastValidCID+1
UpdateLastValidCID_NA:
			RETURN

;--------------------------------------------------------------------
; in: CurrentLAC (word), CurrentCID (word)
PrintLAC_CID:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintLAC_CID_Ret
; check for zero
			MOVF	CurrentLAC+0,w
			IORWF	CurrentLAC+1,w
			IORWF	CurrentCID+0,w
			IORWF	CurrentCID+1,w
			BZ	PrintLAC_CID_NotAvailable
; LAC
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
			MOVF	CurrentLAC+1,w
			CALL	DisplayHexValue
			MOVF	CurrentLAC+0,w
			CALL	DisplayHexValue
			MOVLW	':'
			CALL	QT_SendChar
			MOVF	CurrentCID+1,w
			CALL	DisplayHexValue
			MOVF	CurrentCID+0,w
			CALL	DisplayHexValue
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
PrintLAC_CID_NotAvailable:
PrintLAC_CID_Ret:
			RETURN

;--------------------------------------------------------------------
; in: ME_BatteryStatus, ME_BatteryChargeLevel
; mod: temp
PrintME_BatteryStatus:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintME_BatteryStatusRet
; check for zero
			MOVFF	ME_BatteryStatus,WREG
			MOVWF	temp
			MOVFF	ME_BatteryChargeLevel,WREG
			IORWF	temp,w
			BZ	PrintME_BatteryStatusNA
; 
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
			MOVFF	ME_BatteryStatus,WREG
			CALL	DisplayHexValue
			MOVLW	':'
			CALL	QT_SendChar
			MOVFF	ME_BatteryChargeLevel,WREG
			CALL	DisplayHexValue
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
PrintME_BatteryStatusNA:
PrintME_BatteryStatusRet:
			RETURN

;--------------------------------------------------------------------
; in: CallingPartyNumberBuffer - zero-terminated string
PrintCallingPartyNumber:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintCallingPartyNumberRet
		LFSR	FSR1,CallingPartyNumberBuffer
		MOVF	INDF1,f
		BZ	PrintCallingPartyNumberRet
		MOVLW	'>'
		CALL	QT_SendChar
PrintCallingPartyNumber01:
		MOVF	POSTINC1,w
		BZ	PrintCallingPartyNumberRet
		CALL	QT_SendChar
		BRA	PrintCallingPartyNumber01

		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
PrintCallingPartyNumberRet:
		RETURN
;--------------------------------------------------------------------
; in: SMS_ServCenterNumber
PrintSMSC_Number:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintSMSC_NumberRet
		LFSR	FSR1,SMS_ServCenterNumber
		MOVF	INDF1,f
		BZ	PrintSMSC_NumberRet	; nothing to print

		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'S'
		CALL	QT_SendChar
		MOVLW	'C'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar

PrintSMSC_Number01:
		MOVF	POSTINC1,w
		BZ	PrintSMSC_Number02	
		CALL	QT_SendChar
; $$$ insert range check here
		BRA	PrintSMSC_Number01
PrintSMSC_Number02:
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
PrintSMSC_NumberRet:
		RETURN

;--------------------------------------------------------------------
; in: SMS_SenderNumber
PrintSenderNumber:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintSenderNumberRet
		LFSR	FSR1,SMS_SenderNumber
		MOVF	INDF1,f
		BZ	PrintSenderNumberRet	; nothing to print

		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'N'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar

PrintSenderNumber01:
		MOVF	POSTINC1,w
		BZ	PrintSenderNumber02	
		CALL	QT_SendChar
; $$$ insert range check here
		BRA	PrintSenderNumber01
PrintSenderNumber02:
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
PrintSenderNumberRet:
		RETURN

;--------------------------------------------------------------------
; in: SMS_MessageData (zero-terminated string)
PrintSMS_Text:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintSMS_TextRet
		LFSR	FSR1,SMS_MessageData
		MOVF	INDF1,f
		BZ	PrintSMS_TextRet	; nothing to print

		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'T'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar

PrintSMS_Text01:
		MOVF	POSTINC1,w
		BZ	PrintSMS_Text02
		CALL	QT_SendChar
; $$$ insert range check here
		BRA	PrintSMS_Text01
PrintSMS_Text02:
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
PrintSMS_TextRet:
		RETURN

;--------------------------------------------------------------------
; in: PDU_DataBuffer (zero-terminated string)
PrintPDU_DataBuffer:
#if 0
		MOVLW	'*'
		CALL	QT_SendChar

		MOVLW	HIGH	PDU_BinaryDataBuffer
		MOVWF	FSR1H
		MOVLW	LOW	PDU_BinaryDataBuffer
		MOVWF	FSR1L

PrintPDU_DataBuffer01:
		MOVF	POSTINC1,w
		BZ	PrintPDU_DataBuffer02	
		CALL	QT_SendChar
; $$$ insert range check here
		BRA	PrintPDU_DataBuffer01
PrintPDU_DataBuffer02:
		MOVLW	'*'
		CALL	QT_SendChar
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
#endif
			RETURN

;--------------------------------------------------------------------
; print ME RX buffer (also clears RX buffer)
PrintME_RX_Buffer:
#if 0
; Print number of bytes in RX buffer
			MOVLW	':'
			CALL	QT_SendChar
			MOVF	RX_ByteCounterH,w
			CALL	QT_SendChar
			MOVF	RX_ByteCounterL,w
			CALL	QT_SendChar
			MOVLW	' '
			CALL	QT_SendChar
#endif
PrintRX_Buffer01:
			CLRWDT
			CALL	RX_QeueStatus
			BTFSC	STATUS,Z
			BRA	PrintRX_Buffer02		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
			CALL	QT_SendChar
			GOTO	PrintRX_Buffer01
PrintRX_Buffer02:
			RETURN

;--------------------------------------------------------------------
; in: W: StringNumber
ME_VerifyAnswerInit:
			MOVWF	StringNumber
			CLRF	CharOffset
			MOVLW	HIGH	ME_AnswerTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_AnswerTable
			MOVWF	TBLPTRL
; *2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringLength

			RETURN
;--------------------------------------------------------------------
ME_VerifyAnswer:
; in: current char from RX buffer
; in: StringNumber
; out: zero flag is set if specified char string is detected
			MOVWF	ME_TempChar
; verify Status
			MOVF	StringLength,w
			SUBWF	CharOffset,w
			BTFSC	STATUS,C
			BRA	ME_VerifyAnswerOk	; OK_DetectStatus>=_OK_DataLength

			RCALL	GetVerifyChar
			SUBWF	ME_TempChar,w
			BTFSS	STATUS,Z
			BRA	ME_VerifyAnswerNoneC
; 
ME_VerifyAnswer01:
			INCF	CharOffset,f
; check if we have verified all buffer
			MOVF	StringLength,w
			SUBWF	CharOffset,w
			BTFSC	STATUS,C
			BRA	ME_VerifyAnswerOk

			BRA	ME_VerifyAnswerNone
ME_VerifyAnswerOk:
; string detected
			MOVF	ME_TempChar,w
			BSF	STATUS,Z
			RETURN
ME_VerifyAnswerNoneC:
			CLRF	CharOffset
; try to verify as the first char
			RCALL	GetVerifyChar
			SUBWF	ME_TempChar,w
			BTFSC	STATUS,Z
			BRA	ME_VerifyAnswer01
;			CLRF	CharOffset
ME_VerifyAnswerNone:
			MOVF	ME_TempChar,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; in: StringLength, CharOffset
; out: W: expected char
GetVerifyChar:
			MOVF	StringLength,w
			SUBWF	CharOffset,w
			BC	GetVerifyCharError

; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
		INCF	StringAddressL,w
			ADDWF	CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetVerifyCharError:
			RETLW	0xFF

;--------------------------------------------------------------------
ParseNetworkRegInit:
			MOVLW	0x00
			MOVWF	CurrentLAC+0
			MOVWF	CurrentLAC+1
			MOVWF	CurrentCID+0
			MOVWF	CurrentCID+1

			MOVLW	_PNR_ParsePrefix
			MOVWF	PNR_State
			CLRF	PNR_CharOffset
			CLRF	FirstParam
			CLRF	NetRegStatus
			CLRF	QuoteCount
			RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: CurrentLAC, CurrentCID (they are 0x0000 if not available)
; out: zero flag is set if ME is successfully registered
;  (NetRegStatus==1 [Checked in] or NetRegStatus==5 [Registered, roaming])
ParseNetworkReg:
; keep char
			MOVWF	PNR_TempChar
			RCALL	ParseNetworkRegBr
; verify result
			MOVLW	_PNR_ParseFinished
			SUBWF	PNR_State,w
			BZ	ParseNetworkReg01
			MOVLW	_PNR_ParseFinishedAll
			SUBWF	PNR_State,w
			BZ	ParseNetworkReg01
ParseNetworkRegNA:
; restore char
			MOVF	PNR_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseNetworkReg01:
; verify NetRegStatus
			MOVLW	0x01		; Checked in
			SUBWF	NetRegStatus,w
			BZ	ParseNetworkRegRetOk
			MOVLW	0x05		; Registered, roaming
			SUBWF	NetRegStatus,w
			BZ	ParseNetworkRegRetOk
			BRA	ParseNetworkRegNA
ParseNetworkRegRetOk:
			MOVF	PNR_TempChar,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ParseNetworkRegBr:
			MOVLW	_NumberOfPNR_ProcessStates
			SUBWF	PNR_State,w			; W:=State-nn
;			BTFSC	STATUS,C
			BC	PNR_BranchError		; C=0 if (-)
			MOVF	PNR_State,w
#if _NEXT_CMD_REL==2
			ADDWF	PNR_State,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW PNR_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH PNR_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
PNR_Branch_Table:
_PNR_ParsePrefix	EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParsePrefix
_PNR_ParseFirstParam	EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseFirstParam
_PNR_ParseNetRegStatus	EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseNetRegStatus
_PNR_ParseLAC		EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseLAC
_PNR_ParseCID		EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseCID
_PNR_ParseFinishedErr	EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseFinishedErr
_PNR_ParseFinished	EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseFinished
_PNR_ParseFinishedAll	EQU	($-PNR_Branch_Table)/_NEXT_CMD_REL
			BRA	PNR_ParseFinishedAll
PNR_BranchTableEnd	EQU	$
_NumberOfPNR_ProcessStates	EQU	(PNR_BranchTableEnd-PNR_Branch_Table)/_NEXT_CMD_REL
PNR_BranchError:		
; System error
			MOVLW	_PNR_BranchError	; error code
			GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
PNR_ParsePrefix:
; verify current char
			RCALL	GetPNR_Char
			IORLW	0x00
			BZ	PNR_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	PNR_TempChar,w
			BNZ	PNR_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PNR_ParsePrefixFinOk0:
			INCF	PNR_CharOffset,f
			BRA	PNR_ParsePrefixRet
PNR_ParsePrefixFinErr:
; try to verify as the first
			CLRF	PNR_CharOffset
			RCALL	GetPNR_Char
			SUBWF	PNR_TempChar,w
			BZ	PNR_ParsePrefixFinOk0
			BRA	PNR_ParsePrefixRet
PNR_ParsePrefixFinOk:
			MOVLW	_PNR_ParseFirstParam
			MOVWF	PNR_State
			BRA	PNR_ParseFirstParam
PNR_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
; in: PNR_CharOffset
; out: W: expected char (depending on PNR_CharOffset)
; <CR><LF>+CREG:' '
GetPNR_Char:
			MOVF	PNR_CharOffset,w
			SUBLW	_GetPNR_DataLength	; 
			BNC	GetPNR_CharError
			MOVLW	HIGH	ME_GetPNR_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetPNR_CharTable
			ADDWF	PNR_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetPNR_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetPNR_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'R','E'
			DB	'G',':'
			DB	' ',0x00
_GetPNR_DataLength	EQU	0x09

;--------------------------------------------------------------------
PNR_ParseFirstParam:
			MOVF	PNR_TempChar,w
			SUBLW	CR
			BZ	PNR_ParseFirstParamFinAll
			MOVF	PNR_TempChar,w
			SUBLW	','
			BZ	PNR_ParseFirstParamFin

			MOVFF	FirstParam,Digit8
			MOVF	PNR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	PNR_ParseFirstParamErr
			MOVFF	Digit8,FirstParam
; continue to parse next char
			BRA	PNR_ParseFirstParamRet
; all parsing finished
PNR_ParseFirstParamFinAll:
			MOVLW	_PNR_ParseFinished
			MOVWF	PNR_State
			BRA	PNR_ParseFirstParamRet
; parsing of current parameter finished
PNR_ParseFirstParamFin:
			MOVLW	_PNR_ParseNetRegStatus
			MOVWF	PNR_State
			BRA	PNR_ParseFirstParamRet
; incorrect parameter value (not decimal digit)
PNR_ParseFirstParamErr:
			MOVLW	_PNR_ParseFinishedErr
			MOVWF	PNR_State
			BRA	PNR_ParseFirstParamRet
PNR_ParseFirstParamRet:
			RETURN
;--------------------------------------------------------------------
PNR_ParseNetRegStatus:
			MOVF	PNR_TempChar,w
			SUBLW	CR
			BZ	PNR_ParseNetRegStatusFinAll
			MOVF	PNR_TempChar,w
			SUBLW	','
			BZ	PNR_ParseNetRegStatusFin

			MOVFF	NetRegStatus,Digit8
			MOVF	PNR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	PNR_ParseNetRegStatusErr
			MOVFF	Digit8,NetRegStatus
; continue to parse next char
			BRA	PNR_ParseNetRegStatusRet
; all parsing finished
PNR_ParseNetRegStatusFinAll:
			MOVLW	_PNR_ParseFinished
			MOVWF	PNR_State
			BRA	PNR_ParseNetRegStatusRet
; parsing of current parameter finished
PNR_ParseNetRegStatusFin:
			MOVLW	_PNR_ParseLAC
			MOVWF	PNR_State
			BRA	PNR_ParseNetRegStatusRet
; incorrect parameter value (not decimal digit)
PNR_ParseNetRegStatusErr:
			MOVLW	_PNR_ParseFinishedErr
			MOVWF	PNR_State
			BRA	PNR_ParseNetRegStatusRet
PNR_ParseNetRegStatusRet:
			RETURN
;--------------------------------------------------------------------
ParseTimeStringInit:
			LFSR	FSR1,ME_TimeString
			MOVFF	FSR1H,GPN_TextAddrH
			MOVFF	FSR1L,GPN_TextAddrL
			CLRF	POSTINC1
			MOVF	POSTDEC1,w
			MOVLW	_PTS_ParsePrefix
			MOVWF	PTS_State
			CLRF	PTS_CharOffset
			CLRF	QuoteCount
			RETURN

;--------------------------------------------------------------------
PrintTimeString:
			BTFSS	TraceToTerminalFlag,_TraceDebugMessagesFlag
			BRA	PrintTimeStringRet
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'T'
		CALL	QT_SendChar
		MOVLW	'S'
		CALL	QT_SendChar
		MOVLW	':'
		CALL	QT_SendChar
			LFSR	FSR1,ME_TimeString
PrintTimeString01:
			MOVF	POSTINC1,w
			BZ	PrintTimeStringFin
			CALL	QT_SendChar
			BRA	PrintTimeString01
PrintTimeStringFin:
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
PrintTimeStringRet:
			RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_TimeString
; out: zero flag is set if ok
; mod: FSR1
ParseTimeString:
; keep char
			MOVWF	PTS_TempChar
			RCALL	ParseTimeStringBr
; verify result
			MOVLW	_PTS_ParseFinished
			SUBWF	PTS_State,w
			BZ	ParseTimeString01
ParseTimeStringNA:
; restore char
			MOVF	PTS_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseTimeString01:
			BRA	ParseTimeStringOk
;			BRA	ParseTimeStringNA
ParseTimeStringOk:
			MOVF	PNR_TempChar,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ParseTimeStringBr:
			MOVLW	_NumberOfPTS_ProcessStates
			SUBWF	PTS_State,w			; W:=State-nn
;			BTFSC	STATUS,C
			BC	PTS_BranchError		; C=0 if (-)
			MOVF	PTS_State,w
#if _NEXT_CMD_REL==2
			ADDWF	PTS_State,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW PTS_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH PTS_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
PTS_Branch_Table:
_PTS_ParsePrefix	EQU	($-PTS_Branch_Table)/_NEXT_CMD_REL
			BRA	PTS_ParsePrefix
_PTS_ParseQuoteBegin	EQU	($-PTS_Branch_Table)/_NEXT_CMD_REL
			BRA	PTS_ParseQuoteBegin
_PTS_ParseTime		EQU	($-PTS_Branch_Table)/_NEXT_CMD_REL
			BRA	PTS_ParseTime
_PTS_ParseFinishedErr	EQU	($-PTS_Branch_Table)/_NEXT_CMD_REL
			BRA	PTS_ParseFinishedErr
_PTS_ParseFinished	EQU	($-PTS_Branch_Table)/_NEXT_CMD_REL
			BRA	PTS_ParseFinished
_PTS_ParseFinishedAll	EQU	($-PTS_Branch_Table)/_NEXT_CMD_REL
			BRA	PTS_ParseFinishedAll
PTS_BranchTableEnd	EQU	$
_NumberOfPTS_ProcessStates	EQU	(PTS_BranchTableEnd-PTS_Branch_Table)/_NEXT_CMD_REL
PTS_BranchError:		
; System error
			MOVLW	_PTS_BranchError	; error code
			GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
PTS_ParsePrefix:
; verify current char
			RCALL	GetPTS_Char
			IORLW	0x00
			BZ	PTS_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	PTS_TempChar,w
			BNZ	PTS_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PTS_ParsePrefixFinOk0:
			INCF	PTS_CharOffset,f
			BRA	PTS_ParsePrefixRet
PTS_ParsePrefixFinErr:
; try to verify as the first
			CLRF	PTS_CharOffset
			RCALL	GetPTS_Char
			SUBWF	PTS_TempChar,w
			BZ	PTS_ParsePrefixFinOk0
			BRA	PTS_ParsePrefixRet
PTS_ParsePrefixFinOk:
			MOVLW	_PTS_ParseQuoteBegin
			MOVWF	PTS_State
			BRA	PTS_ParseQuoteBegin
PTS_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
PTS_ParseQuoteBegin:
			MOVF	PTS_TempChar,w
			SUBLW	'"'
			BZ	PTS_ParseQuoteBeginFin
; continue to parse next char
			BRA	PTS_ParseQuoteBeginErr
; parsing of current parameter finished
PTS_ParseQuoteBeginFin:
			MOVLW	_PTS_ParseTime
			MOVWF	PTS_State
			BRA	PTS_ParseQuoteBeginRet
; incorrect parameter value (not quote)
PTS_ParseQuoteBeginErr:
			MOVLW	_PTS_ParseFinishedErr
			MOVWF	PTS_State
			BRA	PTS_ParseQuoteBeginRet
PTS_ParseQuoteBeginRet:
			RETURN

;--------------------------------------------------------------------
; in: PTS_CharOffset
; out: W: expected char (depending on PNR_CharOffset)
; <CR><LF>+CCLK:' '
GetPTS_Char:
			MOVF	PTS_CharOffset,w
			SUBLW	_GetPTS_DataLength	; 
			BNC	GetPTS_CharError
			MOVLW	HIGH	ME_GetPTS_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetPTS_CharTable
			ADDWF	PTS_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetPTS_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetPTS_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'C','L'
			DB	'K',':'
			DB	' ',0x00
_GetPTS_DataLength	EQU	0x09

;--------------------------------------------------------------------
PTS_ParseTime:
			MOVF	PTS_TempChar,w
			SUBLW	'"'
			BZ	PTS_ParseTimeFin
; place to buffer
			MOVFF	GPN_TextAddrH,FSR1H
			MOVFF	GPN_TextAddrL,FSR1L
			MOVFF	PTS_TempChar,POSTINC1
			MOVFF	FSR1H,GPN_TextAddrH
			MOVFF	FSR1L,GPN_TextAddrL
; verify range
; $$$
; continue to parse next char
			BRA	PTS_ParseTimeRet
; parsing of current parameter finished
PTS_ParseTimeFin:
; zero-terminate buffer
			CLRF	POSTINC1
			MOVLW	_PTS_ParseFinished
			MOVWF	PTS_State
			BRA	PTS_ParseTimeRet
PTS_ParseTimeErr:
			MOVLW	_PTS_ParseFinishedErr
			MOVWF	PTS_State
			BRA	PTS_ParseTimeRet
PTS_ParseTimeRet:
			RETURN
;--------------------------------------------------------------------
PTS_ParseFinishedAll:
PTS_ParseFinishedErr:
PTS_ParseFinished:
			RETURN

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
			CALL	ConvertCharToHex
			BZ	PNR_ParseParamDecimal8_Err
			MOVWF	temp
; check range
			MOVLW	D'9'+1
			SUBWF	temp,w
			BNC	PNR_ParseParamDecimal8_Nxt	; temp<10 (0..9)
; range error
			BRA	PNR_ParseParamDecimal8_Err
PNR_ParseParamDecimal8_Nxt:
; Param*=D'10'
			MOVF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			ADDWF	Digit8,w
			MOVWF	Digit8
; + detected digit
			ADDWF	temp,w
			ADDWF	Digit8,f
; overflow check
			BC	PNR_ParseParamDecimal8_Overflow
; OK
			BCF	STATUS,Z
			RETLW	0x00
PNR_ParseParamDecimal8_Overflow:
			MOVLW	_PNR_ParseParamDecimal8_Overflow
			CALL	CriticalError
			BRA	PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; in: current char ('0'..'9', 'A','F' expected)
; out: zero flag is set if error
; in/out: Hex16H, Hex16L
ParseParamHex16:
			CALL	ConvertCharToHex
			BZ	PNR_ParseParamHex16_Err
			MOVWF	temp
; check range
PNR_ParseParamHex16_Nxt:
; overflow check
			MOVLW	0xF0
			ANDWF	Hex16H,w
			BNZ	PNR_ParseParamHex16_Overflow
; Param*=D'16'
			SWAPF	Hex16H,f
			MOVLW	0xF0
			ANDWF	Hex16H,f
			SWAPF	Hex16L,f
			MOVLW	0x0F
			ANDWF	Hex16L,w
			IORWF	Hex16H,f
			MOVLW	0xF0
			ANDWF	Hex16L,f
; + detected digit
			MOVF	temp,w
			ADDWF	Hex16L,f
; OK
			BCF	STATUS,Z
			RETLW	0x00
PNR_ParseParamHex16_Overflow:
			MOVLW	_PNR_ParseParamHex16_Overflow
			CALL	CriticalError
			BRA	PNR_ParseParamHex16_Err
; incorrect parameter value (not hex digit)
PNR_ParseParamHex16_Err:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
PNR_ParseLAC:
			MOVF	PNR_TempChar,w
			SUBLW	CR
			BZ	PNR_ParseLAC_FinAll
			MOVF	PNR_TempChar,w
			SUBLW	','
			BZ	PNR_ParseLAC_Fin
; ignore quote mark
; needs correction sometime later
			MOVF	PNR_TempChar,w
			SUBLW	'"'
			BZ	PNR_ParseLAC_Next
			MOVFF	CurrentLAC+0,Hex16L
			MOVFF	CurrentLAC+1,Hex16H
			MOVF	PNR_TempChar,w
			CALL	ParseParamHex16
			BZ	PNR_ParseLAC_Err
			MOVFF	Hex16L,CurrentLAC+0
			MOVFF	Hex16H,CurrentLAC+1
PNR_ParseLAC_Next:
; continue to parse next char
			BRA	PNR_ParseLAC_Ret
; all parsing finished
PNR_ParseLAC_FinAll:
			MOVLW	_PNR_ParseFinished
			MOVWF	PNR_State
			BRA	PNR_ParseLAC_Ret
; parsing of current parameter finished
PNR_ParseLAC_Fin:
			MOVLW	_PNR_ParseCID
			MOVWF	PNR_State
			BRA	PNR_ParseLAC_Ret
; incorrect parameter value (not hex digit)
PNR_ParseLAC_Err:
			MOVLW	_PNR_ParseFinishedErr
			MOVWF	PNR_State
			BRA	PNR_ParseLAC_Ret
PNR_ParseLAC_Ret:
			RETURN
;--------------------------------------------------------------------
PNR_ParseCID:
			MOVF	PNR_TempChar,w
			SUBLW	CR
			BZ	PNR_ParseCID_FinAll
			MOVF	PNR_TempChar,w
			SUBLW	','
			BZ	PNR_ParseCID_Fin
; ignore quote mark
; needs correction sometime later
			MOVF	PNR_TempChar,w
			SUBLW	'"'
			BZ	PNR_ParseCID_Next
			MOVFF	CurrentCID+0,Hex16L
			MOVFF	CurrentCID+1,Hex16H
			MOVF	PNR_TempChar,w
			CALL	ParseParamHex16
			BZ	PNR_ParseCID_Err
			MOVFF	Hex16L,CurrentCID+0
			MOVFF	Hex16H,CurrentCID+1
PNR_ParseCID_Next:
; continue to parse next char
			BRA	PNR_ParseCID_Ret
; all parsing finished
PNR_ParseCID_FinAll:
			MOVLW	_PNR_ParseFinished
			MOVWF	PNR_State
			BRA	PNR_ParseCID_Ret
; parsing of current parameter finished
PNR_ParseCID_Fin:
			MOVLW	_PNR_ParseFinished	; no more parameters expected
			MOVWF	PNR_State
			BRA	PNR_ParseCID_Ret
; incorrect parameter value (not hex digit)
PNR_ParseCID_Err:
			MOVLW	_PNR_ParseFinishedErr
			MOVWF	PNR_State
			BRA	PNR_ParseCID_Ret
PNR_ParseCID_Ret:
			RETURN
;--------------------------------------------------------------------
PNR_ParseFinishedErr:
			RETURN
;--------------------------------------------------------------------
PNR_ParseFinished:
; do nothing
			RETURN
;--------------------------------------------------------------------
PNR_ParseFinishedAll:
			RETURN

;--------------------------------------------------------------------
ParseCBC_Init:
			MOVLW	0x00
			MOVFF	WREG,ME_BatteryStatus
			MOVFF	WREG,ME_BatteryChargeLevelTemp

			CLRF	PCBC_CharOffset
			MOVLW	_PCBC_ParsePrefix
			MOVWF	PCBC_State

			RETURN

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_BatteryStatus,ME_BatteryChargeLevelTemp
; out: ME_BatteryChargeLevel (when finished OK)
; out: zero flag is set if we have a valid result
ParseCBC:
; keep char
			MOVWF	PCBC_TempChar
			RCALL	ParseCBC_Br
; verify result
			MOVLW	_PCBC_ParseFinished
			SUBWF	PCBC_State,w
			BZ	ParseCBC_01
			MOVLW	_PCBC_ParseFinishedAll
			SUBWF	PCBC_State,w
			BZ	ParseCBC_01
ParseCBC_NA:
; restore char
			MOVF	PCBC_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseCBC_01:
; verify ME_BatteryStatus
			MOVFF	ME_BatteryStatus,WREG
			SUBLW	0x00		; ME is supplied from battery
			BZ	ParseCBC_01a	;ParseCBC_RetOk
			MOVFF	ME_BatteryStatus,WREG
			SUBLW	0x01		; ME has battery but is not supplied from there
			BZ	ParseCBC_01a	;ParseCBC_RetOk
			BRA	ParseCBC_NA
; ME_BatteryStatusOk
ParseCBC_01a:
; verify ME_BatteryChargeLevelTemp
			MOVFF	ME_BatteryChargeLevelTemp,WREG
			SUBLW	D'100'+1	; ME is supplied from battery
			BC	ParseCBC_RetOk
			BRA	ParseCBC_NA	; out of range
ParseCBC_RetOk:
		MOVFF	ME_BatteryChargeLevelTemp,ME_BatteryChargeLevel
			MOVF	PCBC_TempChar,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ParseCBC_Br:
			MOVLW	_NumberOfPCBC_ProcessStates
			SUBWF	PCBC_State,w			; W:=State-nn
;			BTFSC	STATUS,C
			BC	PCBC_BranchError		; C=0 if (-)
			MOVF	PCBC_State,w
#if _NEXT_CMD_REL==2
			ADDWF	PCBC_State,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW PCBC_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH PCBC_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
PCBC_Branch_Table:
_PCBC_ParsePrefix	EQU	($-PCBC_Branch_Table)/_NEXT_CMD_REL
			BRA	PCBC_ParsePrefix
_PCBC_ParseFirstParam	EQU	($-PCBC_Branch_Table)/_NEXT_CMD_REL
			BRA	PCBC_ParseFirstParam
_PCBC_ParseSecondParam	EQU	($-PCBC_Branch_Table)/_NEXT_CMD_REL
			BRA	PCBC_ParseSecondParam
_PCBC_ParseFinishedErr	EQU	($-PCBC_Branch_Table)/_NEXT_CMD_REL
			BRA	PCBC_ParseFinishedErr
_PCBC_ParseFinished	EQU	($-PCBC_Branch_Table)/_NEXT_CMD_REL
			BRA	PCBC_ParseFinished
_PCBC_ParseFinishedAll	EQU	($-PCBC_Branch_Table)/_NEXT_CMD_REL
			BRA	PCBC_ParseFinishedAll
PCBC_BranchTableEnd	EQU	$
_NumberOfPCBC_ProcessStates	EQU	(PCBC_BranchTableEnd-PCBC_Branch_Table)/_NEXT_CMD_REL
PCBC_BranchError:		
; System error
			MOVLW	_PCBC_BranchError	; error code
			GOTO	CriticalErrorNQT

;--------------------------------------------------------------------
PCBC_ParsePrefix:
; verify current char
			RCALL	GetPCBC_Char
			IORLW	0x00
			BZ	PCBC_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	PCBC_TempChar,w
			BNZ	PCBC_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PCBC_ParsePrefixFinOk0:
			INCF	PCBC_CharOffset,f
			BRA	PCBC_ParsePrefixRet
PCBC_ParsePrefixFinErr:
; try to verify as the first
			CLRF	PCBC_CharOffset
			RCALL	GetPCBC_Char
			SUBWF	PCBC_TempChar,w
			BZ	PCBC_ParsePrefixFinOk0
			BRA	PCBC_ParsePrefixRet
PCBC_ParsePrefixFinOk:
			MOVLW	_PCBC_ParseFirstParam
			MOVWF	PCBC_State
			BRA	PCBC_ParseFirstParam
PCBC_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
; in: PCBC_CharOffset
; out: W: expected char (depending on PCBC_CharOffset)
; <CR><LF>+CBC:' '
GetPCBC_Char:
			MOVF	PCBC_CharOffset,w
			SUBLW	_GetPCBC_DataLength	; 
			BNC	GetPCBC_CharError
			MOVLW	HIGH	ME_GetPCBC_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetPCBC_CharTable
			ADDWF	PCBC_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetPCBC_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetPCBC_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'B','C'
			DB	':',' '
			DB	0x00,0x00
_GetPCBC_DataLength	EQU	0x08

;--------------------------------------------------------------------
PCBC_ParseFirstParam:
			MOVF	PCBC_TempChar,w
			SUBLW	CR
			BZ	PCBC_ParseFirstParamFinAll
			MOVF	PCBC_TempChar,w
			SUBLW	','
			BZ	PCBC_ParseFirstParamFin

			MOVFF	ME_BatteryStatus,Digit8
			MOVF	PCBC_TempChar,w
			CALL	ParseParamDecimal8
			BZ	PCBC_ParseFirstParamErr
			MOVFF	Digit8,ME_BatteryStatus
; continue to parse next char
			BRA	PCBC_ParseFirstParamRet
; all parsing finished
PCBC_ParseFirstParamFinAll:
			MOVLW	_PCBC_ParseFinished
			MOVWF	PCBC_State
			BRA	PCBC_ParseFirstParamRet
; parsing of current parameter finished
PCBC_ParseFirstParamFin:
			MOVLW	_PCBC_ParseSecondParam
			MOVWF	PCBC_State
			BRA	PCBC_ParseFirstParamRet
; incorrect parameter value (not decimal digit)
PCBC_ParseFirstParamErr:
			MOVLW	_PCBC_ParseFinishedErr
			MOVWF	PCBC_State
			BRA	PCBC_ParseFirstParamRet
PCBC_ParseFirstParamRet:
			RETURN

;--------------------------------------------------------------------
PCBC_ParseSecondParam:
			MOVF	PCBC_TempChar,w
			SUBLW	CR
			BZ	PCBC_ParseSecondParamFinAll
			MOVF	PCBC_TempChar,w
			SUBLW	','
			BZ	PCBC_ParseSecondParamFin

			MOVFF	ME_BatteryChargeLevelTemp,Digit8
			MOVF	PCBC_TempChar,w
			CALL	ParseParamDecimal8
			BZ	PCBC_ParseSecondParamErr
			MOVFF	Digit8,ME_BatteryChargeLevelTemp
; continue to parse next char
			BRA	PCBC_ParseSecondParamRet
; all parsing finished
PCBC_ParseSecondParamFinAll:
			MOVLW	_PCBC_ParseFinished
			MOVWF	PCBC_State
			BRA	PCBC_ParseSecondParamRet
; parsing of current parameter finished
PCBC_ParseSecondParamFin:
			MOVLW	_PCBC_ParseFinished
			MOVWF	PCBC_State
			BRA	PCBC_ParseSecondParamRet
; incorrect parameter value (not decimal digit)
PCBC_ParseSecondParamErr:
			MOVLW	_PCBC_ParseFinishedErr
			MOVWF	PCBC_State
			BRA	PCBC_ParseSecondParamRet
PCBC_ParseSecondParamRet:
			RETURN

;--------------------------------------------------------------------
PCBC_ParseFinishedErr:
			RETURN
;--------------------------------------------------------------------
PCBC_ParseFinished:
; do nothing
			RETURN
;--------------------------------------------------------------------
PCBC_ParseFinishedAll:
			RETURN

;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:	w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
			MOVWF	temp
			SUBLW	0x0F
			BNC	ConvertHexToCharErr

			MOVF	temp,w
			SUBLW	0x09
			BNC	ConvertHexToChar1
			MOVLW	'0'
ConvertHexToChar0:
			ADDWF	temp,w
ConvertHexToCharRet:
			BCF	STATUS,Z
			RETURN
ConvertHexToChar1:
			MOVLW	'A'-0x0A
			BRA	ConvertHexToChar0			
ConvertHexToCharErr:
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; in: W [0x00..0x09]
; out: zero flag is set if error (W is out of range)
ConvertDigitToChar:
			MOVWF	temp
; check for allowable '0'..'9'
			MOVLW	0x09+1
			SUBWF	temp,w
			BC	ConvertDigitToCharErr
			MOVLW	'0'
			ADDWF	temp,w
; number char verified ok
			BCF	STATUS,Z
			RETURN
ConvertDigitToCharErr:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
ParseReadSMS_ResponseInit:
			MOVLW	_SMSR_ParsePrefix
			MOVWF	SMSR_ParseState
			CLRF	SMSR_CharOffset
			CLRF	SMS_Stat
			CLRF	SMS_Alpha
			CLRF	SMS_Length
;
			CLRF	SMS_LengthOfSMSC_Info
			CLRF	SMS_TypeOfAddressOfSenderNumber
; init SMS_ServCenterNumber
			LFSR	FSR1,SMS_ServCenterNumber
			CLRF	INDF1
			RETURN
;--------------------------------------------------------------------
; Parse answer of this type:
; +CMGR: <stat>,,<length><CR><LF>PDU<CR>
; out: 
;  SMS_ServCenterNumber
;  PDU_BinaryDataBuffer
ParseReadSMS_Response:
; keep char
			MOVWF	SMSR_TempChar
			CALL	ME_ParseSMSR_Br
; verify result
			MOVLW	_SMSR_ParseFinished
			SUBWF	SMSR_ParseState,w
			BZ	ParseSMSR_01
			MOVLW	_SMSR_ParseFinishedAll
			SUBWF	SMSR_ParseState,w
			BZ	ParseSMSR_01
; result is unsuccessful
ParseSMSR_NA:
; restore char
			MOVF	SMSR_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseSMSR_01:
; verify parameters
#if 0
; display parameters
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
		MOVLW	'['
		CALL	QT_SendChar
		MOVF	SMS_Stat,w
		CALL	DisplayHexValue

		MOVLW	'-'
		CALL	QT_SendChar
		MOVF	SMS_Alpha,w
		CALL	DisplayHexValue

		MOVLW	'-'
		CALL	QT_SendChar
		MOVF	SMS_Length,w
		CALL	DisplayHexValue

		MOVLW	']'
		CALL	QT_SendChar
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
#endif
;			BRA	ParseSMSR_NA
ParseSMSR_RetOk:
			MOVF	SMSR_TempChar,w
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
ME_ParseSMSR_Br:
			MOVLW	_NumberOfSMSR_ProcessStates
			SUBWF	SMSR_ParseState,w			; W:=State-nn
			BTFSC	STATUS,C
			BRA	SMSR_BranchError		; C=0 if (-)
			MOVF	SMSR_ParseState,w
#if _NEXT_CMD_REL==2
			ADDWF	SMSR_ParseState,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW SMSR_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH SMSR_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
SMSR_Branch_Table:
_SMSR_ParsePrefix	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParsePrefix
_SMSR_ParseStat		EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseStat
_SMSR_ParseAlpha	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseAlpha
_SMSR_ParseLength	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseLength
_SMSR_ParsePDU_ExpectLF	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParsePDU_ExpectLF
_SMSR_ParseSMSC_Len	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseSMSC_Len
_SMSR_ParseSMSC_TOA	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseSMSC_TOA
_SMSR_ParseSMSC_Number	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseSMSC_Number
_SMSR_ParsePDU		EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParsePDU
_SMSR_ParseFinished	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseFinished
_SMSR_ParseFinishedErr	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseFinishedErr
_SMSR_ParseFinishedAll	EQU	($-SMSR_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSR_ParseFinishedAll
SMSR_BranchTableEnd	EQU	$
_NumberOfSMSR_ProcessStates	EQU	(SMSR_BranchTableEnd-SMSR_Branch_Table)/_NEXT_CMD_REL
SMSR_BranchError:		
; System error
			MOVLW	_SMSR_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SMSR_ParsePrefix:
; verify current char
			CALL	GetSMSR_Char
			IORLW	0x00
			BZ	SMSR_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	SMSR_TempChar,w
			BNZ	SMSR_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
SMSR_ParsePrefixFinOk0:
			INCF	SMSR_CharOffset,f
			BRA	SMSR_ParsePrefixRet
SMSR_ParsePrefixFinErr:
; try to verify as the first
			CLRF	SMSR_CharOffset
			CALL	GetSMSR_Char
			SUBWF	SMSR_TempChar,w
			BZ	SMSR_ParsePrefixFinOk0
			BRA	SMSR_ParsePrefixRet
SMSR_ParsePrefixFinOk:
			MOVLW	_SMSR_ParseStat
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseStat
SMSR_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
; in: SMSR_CharOffset
; out: W: expected char (depending on SMSR_CharOffset)
; <CR><LF>+CMGR:' '
GetSMSR_Char:
			MOVF	SMSR_CharOffset,w
			SUBLW	_GetSMSR_DataLength	; 
			BNC	GetSMSR_CharError
			MOVLW	HIGH	ME_GetSMSR_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetSMSR_CharTable
			ADDWF	SMSR_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetSMSR_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetSMSR_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'M','G'
			DB	'R',':'
			DB	' ',0x00
_GetSMSR_DataLength	EQU	0x09
;--------------------------------------------------------------------
; in/out: SMS_Stat
SMSR_ParseStat:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
			BZ	SMSR_ParseStatFinAll
			MOVF	SMSR_TempChar,w
			SUBLW	','
			BZ	SMSR_ParseStatFin

			MOVFF	SMS_Stat,Digit8
			MOVF	SMSR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSR_ParseStatErr
			MOVFF	Digit8,SMS_Stat
; continue to parse next char
			BRA	SMSR_ParseStatRet
; all parsing finished
SMSR_ParseStatFinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseStatRet
; parsing of current parameter finished
SMSR_ParseStatFin:
			MOVLW	_SMSR_ParseAlpha
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseStatRet
; incorrect parameter value (not decimal digit)
SMSR_ParseStatErr:
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseStatRet
SMSR_ParseStatRet:
			RETURN
;--------------------------------------------------------------------
; in/out: SMS_Alpha
SMSR_ParseAlpha:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
			BZ	SMSR_ParseAlphaFinAll
			MOVF	SMSR_TempChar,w
			SUBLW	','
			BZ	SMSR_ParseAlphaFin

			MOVFF	SMS_Alpha,Digit8
			MOVF	SMSR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSR_ParseAlphaErr
			MOVFF	Digit8,SMS_Alpha
; continue to parse next char
			BRA	SMSR_ParseAlphaRet
; all parsing finished
SMSR_ParseAlphaFinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseAlphaRet
; parsing of current parameter finished
SMSR_ParseAlphaFin:
			MOVLW	_SMSR_ParseLength
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseAlphaRet
; incorrect parameter value (not decimal digit)
SMSR_ParseAlphaErr:
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseAlphaRet
SMSR_ParseAlphaRet:
			RETURN
;--------------------------------------------------------------------
; in/out: SMS_Length
SMSR_ParseLength:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
;			BZ	SMSR_ParseLengthFinAll
;			MOVF	SMSR_TempChar,w
;			SUBLW	','
			BZ	SMSR_ParseLengthFin
; verify length
			MOVFF	SMS_Length,Digit8
			MOVF	SMSR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSR_ParseLengthErr
			MOVFF	Digit8,SMS_Length
; continue to parse next char
			BRA	SMSR_ParseLengthRet
; all parsing finished
SMSR_ParseLengthFinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseLengthRet
; parsing of current parameter finished
SMSR_ParseLengthFin:
			MOVLW	_SMSR_ParsePDU_ExpectLF
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseLengthRet
; incorrect parameter value (not decimal digit)
SMSR_ParseLengthErr:
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseLengthRet
SMSR_ParseLengthRet:
			RETURN
;--------------------------------------------------------------------
SMSR_ParsePDU_ExpectLF:
			MOVF	SMSR_TempChar,w
			SUBLW	LF
			BNZ	SMSR_ParsePDU_ExpectLF_FinAll
; change state
			MOVLW	_SMSR_ParseSMSC_Len
			MOVWF	SMSR_ParseState
; init variables
			BSF	ME_Flags,_LowOrHigh
			CLRF	SMSR_TempLength
			MOVF	SMSR_TempChar,w
			BRA	SMSR_ParsePDU_ExpectLF_Ret
; all parsing finished
SMSR_ParsePDU_ExpectLF_FinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParsePDU_ExpectLF_Ret
SMSR_ParsePDU_ExpectLF_Ret:
			RETURN
;--------------------------------------------------------------------
; in/out: SMS_LengthOfSMSC_Info
SMSR_ParseSMSC_Len:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
			BZ	SMSR_ParseSMSC_LenFinAll
;			MOVF	SMSR_TempChar,w
;			SUBLW	','
;			BZ	SMSR_ParseSMSC_LenFin

			MOVFF	SMS_LengthOfSMSC_Info,Digit8
			MOVF	SMSR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSR_ParseSMSC_LenErr
			MOVFF	Digit8,SMS_LengthOfSMSC_Info

			INCF	SMSR_TempLength,f
			MOVLW	D'2'
			SUBWF	SMSR_TempLength,w
			BC	SMSR_ParseSMSC_LenFin	; >=2
; continue to parse next char
			BRA	SMSR_ParseSMSC_LenRet
; all parsing finished
SMSR_ParseSMSC_LenFinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseSMSC_LenRet
; parsing of current parameter finished
SMSR_ParseSMSC_LenFin:
			MOVLW	_SMSR_ParseSMSC_TOA
			MOVWF	SMSR_ParseState
;
			CLRF	SMSR_TempLength
			BRA	SMSR_ParseSMSC_LenRet
; incorrect parameter value (not decimal digit)
SMSR_ParseSMSC_LenErr:
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseSMSC_LenRet
SMSR_ParseSMSC_LenRet:
			RETURN
;--------------------------------------------------------------------
; in/out: SMS_TypeOfAddressOfSenderNumber
SMSR_ParseSMSC_TOA:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
			BZ	SMSR_ParseSMSC_TOA_FinAll
;			MOVF	SMSR_TempChar,w
;			SUBLW	','
;			BZ	SMSR_ParseSMSC_TOA_Fin

			MOVFF	SMS_TypeOfAddressOfSenderNumber,Digit8
			MOVF	SMSR_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSR_ParseSMSC_TOA_Err
			MOVFF	Digit8,SMS_TypeOfAddressOfSenderNumber

			INCF	SMSR_TempLength,f
			MOVLW	D'2'
			SUBWF	SMSR_TempLength,w
			BC	SMSR_ParseSMSC_TOA_Fin	; >=2
; continue to parse next char
			BRA	SMSR_ParseSMSC_TOA_Ret
; all parsing finished
SMSR_ParseSMSC_TOA_FinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseSMSC_TOA_Ret
; parsing of current parameter finished
SMSR_ParseSMSC_TOA_Fin:
; verify TOA value (should be D'91'???)
			MOVLW	D'91'
			SUBWF	SMS_TypeOfAddressOfSenderNumber,w
			BNZ	SMSR_ParseSMSC_TOA_Err01
; init variables
			CLRF	SMSR_SC_NumLength
			CLRF	SMSR_TempLength
			BSF	ME_Flags,_LowOrHigh

			MOVLW	_SMSR_ParseSMSC_Number
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseSMSC_TOA_Ret
; incorrect parameter value (not decimal digit)
SMSR_ParseSMSC_TOA_Err:
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseSMSC_TOA_Ret
; incorrect parameter value (not expected '91')
SMSR_ParseSMSC_TOA_Err01:
		MOVLW	_SMSR_ParseFinishedErr01
		CALL	CriticalError
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseSMSC_TOA_Ret
SMSR_ParseSMSC_TOA_Ret:
			RETURN
;--------------------------------------------------------------------
; out: SMS_ServCenterNumber (zero-terminated string)
SMSR_ParseSMSC_Number:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
			BZ	SMSR_ParseSMSC_NumberFinAll
;			MOVF	SMSR_TempChar,w
;			SUBLW	','
;			BZ	SMSR_ParseSMSC_NumberFin

; verify current char
			MOVF	SMSR_TempChar,w
			CALL	ConvertCharToHex
			BZ	SMSR_ParseSMSC_NumberErr
; place current char to NumberBuffer
	LFSR	FSR1,SMS_ServCenterNumber
;		MOVLW	HIGH	SMS_ServCenterNumber
;		MOVWF	FSR1H
;		MOVLW	LOW	SMS_ServCenterNumber
;		MOVWF	FSR1L
		MOVF	SMSR_SC_NumLength,w
		ADDWF	FSR1L,f
		BTFSC	STATUS,C
		INCF	FSR1H,f

; check low/high position
		BTFSS	SMSR_SC_NumLength,0
		BRA	SMSR_ParseSMSC_Number01
;
;		DECF	FSR1,f		; does not work
		MOVF	POSTDEC1,f	; do nothing just dec FSR1
		MOVF	INDF1,w
		MOVFF	SMSR_TempChar,INDF1
		MOVFF	WREG,PREINC1
		BRA	SMSR_ParseSMSC_Number02	
SMSR_ParseSMSC_Number01:
		MOVF	SMSR_TempChar,w
		MOVWF	INDF1
SMSR_ParseSMSC_Number02:
		BTFSC	SMSR_SC_NumLength,0
		INCF	SMSR_TempLength,f

		INCF	SMSR_SC_NumLength,f
; compare with length of SMSC information
			DECF	SMS_LengthOfSMSC_Info,w
			SUBWF	SMSR_TempLength,w
			BC	SMSR_ParseSMSC_NumberFin	; >=len
; continue to parse next char
			BRA	SMSR_ParseSMSC_NumberRet
; all parsing finished
SMSR_ParseSMSC_NumberFinAll:
			MOVLW	_SMSR_ParseFinishedAll
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParseSMSC_NumberRet
; parsing of current parameter finished
SMSR_ParseSMSC_NumberFin:
; zero-terminate number
		CLRF	INDF1
			MOVLW	_SMSR_ParsePDU
			MOVWF	SMSR_ParseState
; init variables
			BSF	ME_Flags,_LowOrHigh

			MOVLW	HIGH	PDU_BinaryDataBuffer
			MOVWF	PDU_DataBufferPointerH
			MOVLW	LOW	PDU_BinaryDataBuffer
			MOVWF	PDU_DataBufferPointerL

			CLRF	SMSR_TempLength

			MOVF	SMSR_TempChar,w
			BRA	SMSR_ParseSMSC_NumberRet
; incorrect parameter value (not decimal digit)
SMSR_ParseSMSC_NumberErr:
		MOVLW	_SMSR_ParseSMSC_NumberErr
		CALL	CriticalError
			MOVLW	_SMSR_ParseFinishedErr
			MOVWF	SMSR_ParseState
;			BRA	SMSR_ParseSMSC_NumberRet
SMSR_ParseSMSC_NumberRet:
			RETURN
;--------------------------------------------------------------------
; reads PDU and places it to PDU_DataBuffer
SMSR_ParsePDU:
			MOVF	SMSR_TempChar,w
			SUBLW	CR
			BZ	SMSR_ParsePDU_FinAll
;
			MOVF	PDU_DataBufferPointerH,w
			MOVWF	FSR2H
			MOVF	PDU_DataBufferPointerL,w
			MOVWF	FSR2L
			MOVF	SMSR_TempChar,w

; place current char to PDU buffer (as a hex digit)
	MOVF	SMSR_TempChar,w
	CALL	ConvertCharToHex
	BZ	SMSR_ParsePDU_NotHEX_Error
	MOVWF	temp

; 
; check where to place current hex digit (bits 7..4 or 3..0)
; prepare '0' bits
	MOVLW	0xF0
	BTFSC	ME_Flags,_LowOrHigh
	MOVLW	0x0F
	ANDWF	INDF2,f
; 
	BTFSC	ME_Flags,_LowOrHigh
	SWAPF	temp,f
	MOVF	temp,w
	IORWF	INDF2,f

	BTG	ME_Flags,_LowOrHigh

	BTFSS	ME_Flags,_LowOrHigh
	BRA	SMSR_ParsePDU_00
			INCF	PDU_DataBufferPointerL,f
			BTFSC	STATUS,Z
			INCF	PDU_DataBufferPointerH,f
SMSR_ParsePDU_00:
; compare
			MOVLW	HIGH	(PDU_BinaryDataBuffer+_PDU_BinaryDataBufferLength)
			SUBWF	PDU_DataBufferPointerH,w
			BNZ	PDU_NotZ
			MOVLW	LOW	(PDU_BinaryDataBuffer+_PDU_BinaryDataBufferLength)
			SUBWF	PDU_DataBufferPointerL,w
PDU_NotZ:		BNC	SMSR_ParsePDU_01
;
		DECF	PDU_DataBufferPointerL,f
			MOVLW	_PDU_ReadBufferOverflow
			CALL	CriticalError
			BRA	SMSR_ParsePDU_Ret
SMSR_ParsePDU_NotHEX_Error:
			MOVLW	_SMSR_ParsePDU_NotHEX_Error
			CALL	CriticalError
			BRA	SMSR_ParsePDU_Ret
SMSR_ParsePDU_01:
			BRA	SMSR_ParsePDU_Ret
; all parsing finished
SMSR_ParsePDU_FinAll:
; zero-terminate buffer
			MOVF	PDU_DataBufferPointerH,w
			MOVWF	FSR2H
			MOVF	PDU_DataBufferPointerL,w
			MOVWF	FSR2L
			MOVLW	0x00
			MOVWF	INDF2

			MOVLW	_SMSR_ParseFinished
			MOVWF	SMSR_ParseState
			BRA	SMSR_ParsePDU_Ret
SMSR_ParsePDU_Ret:
			RETURN
;--------------------------------------------------------------------
SMSR_ParseFinished:
			RETURN
;--------------------------------------------------------------------
SMSR_ParseFinishedAll:
			RETURN
;--------------------------------------------------------------------
SMSR_ParseFinishedErr:
			RETURN
;--------------------------------------------------------------------
ME_ParseSMS_StorageInit:
			MOVLW	_SMSS_ParsePrefix
			MOVWF	SMSS_ParseState
			CLRF	SMSS_CharOffset
			CLRF	SMSS_Mem1_Used
			CLRF	SMSS_Mem1_Total
			CLRF	SMSS_Mem2_Used
			CLRF	SMSS_Mem2_Total
			CLRF	SMSS_Mem3_Used
			CLRF	SMSS_Mem3_Total
			RETURN
;--------------------------------------------------------------------
; Parse answer of this type:
; +CPMS: "SM",4,10,"SM",4,10,"SM",4,10
ME_ParseSMS_Storage:
; keep char
			MOVWF	SMSS_TempChar
			CALL	ME_ParseSMSS_Br
; verify result
			MOVLW	_SMSS_ParseFinished
			SUBWF	SMSS_ParseState,w
			BZ	ParseSMSS_01
			MOVLW	_SMSS_ParseFinishedAll
			SUBWF	SMSS_ParseState,w
			BZ	ParseSMSS_01
; result is unsuccessful
ParseSMSS_NA:
; restore char
			MOVF	SMSS_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseSMSS_01:
; verify parameters
; for the case of "SM" type memory for Mem1,Mem2,Mem3
; SMSS_Mem1_Used==SMSS_Mem2_Used==SMSS_Mem3_Used
			MOVF	SMSS_Mem1_Used,w
			SUBWF	SMSS_Mem2_Used,w
			BNZ	ParseSMSS_NA
			MOVF	SMSS_Mem1_Used,w
			SUBWF	SMSS_Mem3_Used,w
			BNZ	ParseSMSS_NA
; SMSS_Mem1_Total==SMSS_Mem2_Total==SMSS_Mem3_Total==D'10
			MOVF	SMSS_Mem1_Total,w
			SUBWF	SMSS_Mem2_Total,w
			BNZ	ParseSMSS_NA
			MOVF	SMSS_Mem1_Total,w
			SUBWF	SMSS_Mem3_Total,w
			BNZ	ParseSMSS_NA
; capacity of "SM"
_SIM_CardSMS_Capacity	EQU	D'10'
			MOVLW	_SIM_CardSMS_Capacity
			SUBWF	SMSS_Mem1_Total,w
			BNZ	SMSS_UnsupportedSIM_Capacity
; MemUsed<=MemTotal
			MOVF	SMSS_Mem1_Used,w
			SUBWF	SMSS_Mem1_Total,w
			BNC	ParseSMSS_RangeError
			BRA	ParseSMSS_RetOk
SMSS_UnsupportedSIM_Capacity:
			MOVLW	_SMSS_UnsupportedSIM_Capacity
			CALL	CriticalError
			BRA	ParseSMSS_NA
ParseSMSS_RangeError:
			MOVLW	_ParseSMSS_RangeError
			CALL	CriticalError
			BRA	ParseSMSS_NA
ParseSMSS_RetOk:
			MOVF	SMSS_TempChar,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ME_ParseSMSS_Br:
			MOVLW	_NumberOfSMSS_ProcessStates
			SUBWF	SMSS_ParseState,w			; W:=State-nn
			BTFSC	STATUS,C
			BRA	SMSS_BranchError		; C=0 if (-)
			MOVF	SMSS_ParseState,w
#if _NEXT_CMD_REL==2
			ADDWF	SMSS_ParseState,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW SMSS_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH SMSS_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
SMSS_Branch_Table:
_SMSS_ParsePrefix	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParsePrefix
_SMSS_ParseMem1_Type	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem1_Type
_SMSS_ParseMem1_Used	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem1_Used
_SMSS_ParseMem1_Total	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem1_Total
_SMSS_ParseMem2_Type	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem2_Type
_SMSS_ParseMem2_Used	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem2_Used
_SMSS_ParseMem2_Total	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem2_Total
_SMSS_ParseMem3_Type	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem3_Type
_SMSS_ParseMem3_Used	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem3_Used
_SMSS_ParseMem3_Total	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseMem3_Total
_SMSS_ParseFinished	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseFinished
_SMSS_ParseFinishedErr	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseFinishedErr
_SMSS_ParseFinishedAll	EQU	($-SMSS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMSS_ParseFinishedAll
SMSS_BranchTableEnd	EQU	$
_NumberOfSMSS_ProcessStates	EQU	(SMSS_BranchTableEnd-SMSS_Branch_Table)/_NEXT_CMD_REL
SMSS_BranchError:		
; System error
			MOVLW	_SMSS_BranchError	; error code
			GOTO	CriticalErrorNQT
;--------------------------------------------------------------------
SMSS_ParsePrefix:
; verify current char
			CALL	GetSMSS_Char
			IORLW	0x00
			BZ	SMSS_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
SMSS_ParsePrefixFinOk0:
			INCF	SMSS_CharOffset,f
			BRA	SMSS_ParsePrefixRet
SMSS_ParsePrefixFinErr:
; try to verify as the first
			CLRF	SMSS_CharOffset
			CALL	GetSMSS_Char
			SUBWF	SMSS_TempChar,w
			BZ	SMSS_ParsePrefixFinOk0
			BRA	SMSS_ParsePrefixRet
SMSS_ParsePrefixFinOk:
			CLRF	SMSS_StringLength
;			CLRF	SMSS_String+0
;			CLRF	SMSS_String+1
			MOVLW	_SMSS_ParseMem1_Type
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_Type
SMSS_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
; in: SMSS_CharOffset
; out: W: expected char (depending on SMSS_CharOffset)
; <CR><LF>+CPMS:' '
GetSMSS_Char:
			MOVF	SMSS_CharOffset,w
			SUBLW	_GetSMSS_DataLength	; 
			BNC	GetSMSS_CharError
			MOVLW	HIGH	ME_GetSMSS_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetSMSS_CharTable
			ADDWF	SMSS_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetSMSS_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetSMSS_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'P','M'
			DB	'S',':'
			DB	' ',0x00
_GetSMSS_DataLength	EQU	0x09
;--------------------------------------------------------------------
; should be "SM", otherwise error
SMSS_ParseMem1_Type:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem1_TypeFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem1_TypeFin
; ignore quote mark
; needs correction sometime later
			MOVF	SMSS_TempChar,w
			SUBLW	'"'
			BZ	SMSS_ParseMem1_TypeNext
; verify that memory is "SM"
			MOVLW	D'2'
			SUBWF	SMSS_StringLength,w
			BC	SMSS_ParseMem1_TypeErr
; check if this is first char
			MOVF	SMSS_StringLength,f
			BNZ	SMSS_ParseMem1_CheckSecond
			MOVLW	'S'
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParseMem1_TypeErr
			BRA	SMSS_ParseMem1_CheckNext
SMSS_ParseMem1_CheckSecond:
			DECF	SMSS_StringLength,w
			BNZ	SMSS_ParseMem1_TypeErr
			MOVLW	'M'
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParseMem1_TypeErr
;			BRA	SMSS_ParseMem1_CheckNext
SMSS_ParseMem1_CheckNext:
			INCF	SMSS_StringLength,f
SMSS_ParseMem1_TypeNext:
; continue to parse next char
			BRA	SMSS_ParseMem1_TypeRet
; all parsing finished
SMSS_ParseMem1_TypeFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_TypeRet
; parsing of current parameter finished
SMSS_ParseMem1_TypeFin:
			MOVLW	_SMSS_ParseMem1_Used
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_TypeRet
; incorrect parameter value (not hex digit)
SMSS_ParseMem1_TypeErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_TypeRet
SMSS_ParseMem1_TypeRet:
			RETURN
;--------------------------------------------------------------------
SMSS_ParseMem1_Used:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem1_UsedFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem1_UsedFin

			MOVFF	SMSS_Mem1_Used,Digit8
			MOVF	SMSS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSS_ParseMem1_UsedErr
			MOVFF	Digit8,SMSS_Mem1_Used
; continue to parse next char
			BRA	SMSS_ParseMem1_UsedRet
; all parsing finished
SMSS_ParseMem1_UsedFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_UsedRet
; parsing of current parameter finished
SMSS_ParseMem1_UsedFin:
			MOVLW	_SMSS_ParseMem1_Total
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_UsedRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem1_UsedErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_UsedRet
SMSS_ParseMem1_UsedRet:
			RETURN
;--------------------------------------------------------------------
SMSS_ParseMem1_Total:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem1_TotalFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem1_TotalFin

			MOVFF	SMSS_Mem1_Total,Digit8
			MOVF	SMSS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSS_ParseMem1_TotalErr
			MOVFF	Digit8,SMSS_Mem1_Total
; continue to parse next char
			BRA	SMSS_ParseMem1_TotalRet
; all parsing finished
SMSS_ParseMem1_TotalFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_TotalRet
; parsing of current parameter finished
SMSS_ParseMem1_TotalFin:
			CLRF	SMSS_StringLength
			MOVLW	_SMSS_ParseMem2_Type
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_TotalRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem1_TotalErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem1_TotalRet
SMSS_ParseMem1_TotalRet:
			RETURN
;--------------------------------------------------------------------
; should be "SM", otherwise error
SMSS_ParseMem2_Type:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem2_TypeFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem2_TypeFin
; ignore quote mark
; needs correction sometime later
			MOVF	SMSS_TempChar,w
			SUBLW	'"'
			BZ	SMSS_ParseMem2_TypeNext
; verify that memory is "SM"
			MOVLW	D'2'
			SUBWF	SMSS_StringLength,w
			BC	SMSS_ParseMem2_TypeErr
; check if this is first char
			MOVF	SMSS_StringLength,f
			BNZ	SMSS_ParseMem2_CheckSecond
			MOVLW	'S'
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParseMem2_TypeErr
			BRA	SMSS_ParseMem2_CheckNext
SMSS_ParseMem2_CheckSecond:
			DECF	SMSS_StringLength,w
			BNZ	SMSS_ParseMem2_TypeErr
			MOVLW	'M'
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParseMem2_TypeErr
			BRA	SMSS_ParseMem2_CheckNext
SMSS_ParseMem2_CheckNext:
			INCF	SMSS_StringLength,f
SMSS_ParseMem2_TypeNext:
; continue to parse next char
			BRA	SMSS_ParseMem2_TypeRet
; all parsing finished
SMSS_ParseMem2_TypeFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_TypeRet
; parsing of current parameter finished
SMSS_ParseMem2_TypeFin:
			MOVLW	_SMSS_ParseMem2_Used
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_TypeRet
; incorrect parameter value (not hex digit)
SMSS_ParseMem2_TypeErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_TypeRet
SMSS_ParseMem2_TypeRet:
			RETURN
;--------------------------------------------------------------------
; in: SMSS_TempChar
; out: SMSS_Mem2_Used
SMSS_ParseMem2_Used:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem2_UsedFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem2_UsedFin

			MOVFF	SMSS_Mem2_Used,Digit8
			MOVF	SMSS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSS_ParseMem2_UsedErr
			MOVFF	Digit8,SMSS_Mem2_Used
; continue to parse next char
			BRA	SMSS_ParseMem2_UsedRet
; all parsing finished
SMSS_ParseMem2_UsedFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_UsedRet
; parsing of current parameter finished
SMSS_ParseMem2_UsedFin:
			MOVLW	_SMSS_ParseMem2_Total
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_UsedRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem2_UsedErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_UsedRet
SMSS_ParseMem2_UsedRet:
			RETURN
;--------------------------------------------------------------------
SMSS_ParseMem2_Total:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem2_TotalFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem2_TotalFin

			MOVFF	SMSS_Mem2_Total,Digit8
			MOVF	SMSS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSS_ParseMem2_TotalErr
			MOVFF	Digit8,SMSS_Mem2_Total
; continue to parse next char
			BRA	SMSS_ParseMem2_TotalRet
; all parsing finished
SMSS_ParseMem2_TotalFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_TotalRet
; parsing of current parameter finished
SMSS_ParseMem2_TotalFin:
			CLRF	SMSS_StringLength
			MOVLW	_SMSS_ParseMem3_Type
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_TotalRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem2_TotalErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem2_TotalRet
SMSS_ParseMem2_TotalRet:
			RETURN
;--------------------------------------------------------------------
; should be "SM", otherwise error
SMSS_ParseMem3_Type:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem3_TypeFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem3_TypeFin
; ignore quote mark
; needs correction sometime later
			MOVF	SMSS_TempChar,w
			SUBLW	'"'
			BZ	SMSS_ParseMem3_TypeNext
; verify that memory is "SM"
			MOVLW	D'2'
			SUBWF	SMSS_StringLength,w
			BC	SMSS_ParseMem3_TypeErr
; check if this is first char
			MOVF	SMSS_StringLength,f
			BNZ	SMSS_ParseMem3_CheckSecond
			MOVLW	'S'
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParseMem3_TypeErr
			BRA	SMSS_ParseMem3_CheckNext
SMSS_ParseMem3_CheckSecond:
			DECF	SMSS_StringLength,w
			BNZ	SMSS_ParseMem3_TypeErr
			MOVLW	'M'
			SUBWF	SMSS_TempChar,w
			BNZ	SMSS_ParseMem3_TypeErr
			BRA	SMSS_ParseMem3_CheckNext
SMSS_ParseMem3_CheckNext:
			INCF	SMSS_StringLength,f
SMSS_ParseMem3_TypeNext:
; continue to parse next char
			BRA	SMSS_ParseMem3_TypeRet
; all parsing finished
SMSS_ParseMem3_TypeFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_TypeRet
; parsing of current parameter finished
SMSS_ParseMem3_TypeFin:
			MOVLW	_SMSS_ParseMem3_Used
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_TypeRet
; incorrect parameter value (not hex digit)
SMSS_ParseMem3_TypeErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_TypeRet
SMSS_ParseMem3_TypeRet:
			RETURN
;--------------------------------------------------------------------
; in: SMSS_TempChar
; out: SMSS_Mem3_Used
SMSS_ParseMem3_Used:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem3_UsedFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem3_UsedFin

			MOVFF	SMSS_Mem3_Used,Digit8
			MOVF	SMSS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSS_ParseMem3_UsedErr
			MOVFF	Digit8,SMSS_Mem3_Used
; continue to parse next char
			BRA	SMSS_ParseMem3_UsedRet
; all parsing finished
SMSS_ParseMem3_UsedFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_UsedRet
; parsing of current parameter finished
SMSS_ParseMem3_UsedFin:
			MOVLW	_SMSS_ParseMem3_Total
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_UsedRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem3_UsedErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_UsedRet
SMSS_ParseMem3_UsedRet:
			RETURN
;--------------------------------------------------------------------
; in: SMSS_TempChar
; out: SMSS_Mem3_Total
SMSS_ParseMem3_Total:
			MOVF	SMSS_TempChar,w
			SUBLW	CR
			BZ	SMSS_ParseMem3_TotalFinAll
			MOVF	SMSS_TempChar,w
			SUBLW	','
			BZ	SMSS_ParseMem3_TotalFin

			MOVFF	SMSS_Mem3_Total,Digit8
			MOVF	SMSS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMSS_ParseMem3_TotalErr
			MOVFF	Digit8,SMSS_Mem3_Total
; continue to parse next char
			BRA	SMSS_ParseMem3_TotalRet
; all parsing finished
SMSS_ParseMem3_TotalFinAll:
			MOVLW	_SMSS_ParseFinished
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_TotalRet
; parsing of current parameter finished
SMSS_ParseMem3_TotalFin:
			MOVLW	_SMSS_ParseFinishedAll	; all done
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_TotalRet
; incorrect parameter value (not decimal digit)
SMSS_ParseMem3_TotalErr:
			MOVLW	_SMSS_ParseFinishedErr
			MOVWF	SMSS_ParseState
			BRA	SMSS_ParseMem3_TotalRet
SMSS_ParseMem3_TotalRet:
			RETURN
;--------------------------------------------------------------------
SMSS_ParseFinished:
			RETURN
;--------------------------------------------------------------------
SMSS_ParseFinishedAll:
			RETURN
;--------------------------------------------------------------------
SMSS_ParseFinishedErr:
			RETURN
;--------------------------------------------------------------------
GetNumberOfCallingPartyInit:
			BCF	ME_Flags,_CallingPartyIdentified
			MOVWF	GNCP_CharOffset
			MOVLW	_GNCP_PrefixDet
			MOVWF	GNCP_ProcessState
			RETURN
;--------------------------------------------------------------------
_GNCP_PrefixDet		EQU	0x00
_GNCP_GetNumber		EQU	0x01
_GNCP_Success		EQU	0x02
_GNCP_Fail		EQU	0x03
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: CallingPartyNumberBuffer
; in/out: ME_Flags(_CallingPartyIdentified) - sets if needed
GetNumberOfCallingParty:
; keep W
			MOVWF	GNCP_Temp

			MOVLW	_NumberOfGNCP_ProcessStates
			SUBWF	GNCP_ProcessState,w		; W:=State-nn
			BTFSC	STATUS,C
			BRA	GNCP_BranchError		; C=0 if (-)
			MOVF	GNCP_ProcessState,w
#if _NEXT_CMD==4
			ADDWF	GNCP_ProcessState,w
			ADDWF	GNCP_ProcessState,w
			ADDWF	GNCP_ProcessState,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW GNCP_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH GNCP_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
GNCP_Branch_Table:
_GNCP_PrefixDet			EQU	($-GNCP_Branch_Table)/_NEXT_CMD
				GOTO	GNCP_PrefixDetState
_GNCP_GetNumber			EQU	($-GNCP_Branch_Table)/_NEXT_CMD
				GOTO	GNCP_GetNumberState
_GNCP_Success			EQU	($-GNCP_Branch_Table)/_NEXT_CMD
				GOTO	GNCP_SuccessState
_GNCP_Fail			EQU	($-GNCP_Branch_Table)/_NEXT_CMD
				GOTO	GNCP_FailState
GNCP_BranchTable_End		EQU	$
_NumberOfGNCP_ProcessStates	EQU	(GNCP_BranchTable_End-GNCP_Branch_Table)/_NEXT_CMD
#if _NumberOfGNCP_ProcessStates>=(256/4)
	ERROR	"Need corrections"
#endif
GNCP_BranchError:		
; System error
			MOVLW	_GNCP_BranchError	; error code
			CALL	CriticalErrorNQT
			BRA	GNCP_FailState
;--------------------------------------------------------------------
GNCP_PrefixDetState:
; verify prefix <CR><LF>+CLIP:<Space>
; verify Status
			MOVLW	_GNCP_DataLength
			SUBWF	GNCP_CharOffset,w
			BNC	GNCP_PrefixDetState01	; <_length

			MOVLW	_GNCP_GetNumber
			MOVWF	GNCP_ProcessState
			BRA	GNCP_PrefixDetStateRet
GNCP_PrefixDetState01:
			RCALL	GetNCP_Char
			SUBWF	GNCP_Temp,w
			BZ	GNCP_PrefixDetState02	; current char verified
; current char not verified
			CLRF	GNCP_CharOffset
; try to verify as the first char
			RCALL	GetNCP_Char
			SUBWF	GNCP_Temp,w
			BZ	GNCP_PrefixDetState02
			CLRF	GNCP_CharOffset
			BRA	GNCP_PrefixDetStateRet
GNCP_PrefixDetState02:
			INCF	GNCP_CharOffset,f
; check if we have verified all buffer
			MOVLW	_GNCP_DataLength
			SUBWF	GNCP_CharOffset,w
			BNC	GNCP_PrefixDetState03
; prefix detected OK, prepare to get the number
			MOVLW	_GNCP_GetNumber
			MOVWF	GNCP_ProcessState
			CLRF	GNCP_NumberLength
GNCP_PrefixDetState03:
GNCP_PrefixDetStateRet:
			MOVF	GNCP_Temp,w
			RETURN

;--------------------------------------------------------------------
GNCP_GetNumberState:
; verify number and place it to CallingPartyNumberBuffer
; (format is '+'apppnnnnnnn)
; check for CR
			MOVLW	CR
			SUBWF	GNCP_Temp,w
			BZ	GNCP_GetNumberFin
			MOVLW	','
			SUBWF	GNCP_Temp,w
			BZ	GNCP_GetNumberFin
; check for allowable '+','0'..'9'
			MOVLW	'+'
			SUBWF	GNCP_Temp,w
			BZ	GNCP_GetNumber02
			MOVLW	'0'
			SUBWF	GNCP_Temp,w
			BNC	GNCP_GetNumber02_Fin
			MOVLW	'9'+1
			SUBWF	GNCP_Temp,w
			BC	GNCP_GetNumber02_Fin
; number char verified ok
; place it to memory
GNCP_GetNumber02:
			INCF	GNCP_NumberLength,f
; verify number buffer length
			MOVLW	_CallingPartyNumberBufferLength+1
			SUBWF	GNCP_NumberLength,w
			BNC	GNCP_GetNumber02_OK	; <
; number buffer overflow
			DECF	GNCP_NumberLength,f
		MOVLW	_GNCP_NumberBufferOverflow
		CALL	CriticalError
			BRA	GNCP_GetNumberRet
GNCP_GetNumber02_OK:
	LFSR	FSR2,CallingPartyNumberBuffer
			DECF	GNCP_NumberLength,w
			ADDWF	FSR2L,f
			MOVLW	0x00
			ADDWFC	FSR2H,f
; place char
			MOVF	GNCP_Temp,w
			MOVWF	INDF2
			BRA	GNCP_GetNumberRet
GNCP_GetNumberFin:
;  check number length
			MOVF	GNCP_NumberLength,f
			BZ	GNCP_GetNumber02_Fin
; zero-terminate string
		LFSR	FSR2,CallingPartyNumberBuffer
			MOVF	GNCP_NumberLength,w
			ADDWF	FSR2L,f
			MOVLW	0x00
			ADDWFC	FSR2H,f
			CLRF	INDF2

			MOVLW	_GNCP_Success
			MOVWF	GNCP_ProcessState
			BSF	ME_Flags,_CallingPartyIdentified
			BRA	GNCP_GetNumberRet
GNCP_GetNumber02_Fin:
			MOVLW	_GNCP_Fail
			MOVWF	GNCP_ProcessState
;			BRA	GNCP_GetNumberRet
GNCP_GetNumberRet:
			MOVF	GNCP_Temp,w
			RETURN
;--------------------------------------------------------------------
GNCP_SuccessState:
			MOVF	GNCP_Temp,w
			RETURN
;--------------------------------------------------------------------
GNCP_FailState:
			MOVF	GNCP_Temp,w
			RETURN
;--------------------------------------------------------------------
; in: GNCP_CharOffset
; out: W: expected char
GetNCP_Char:
			MOVF	GNCP_CharOffset,w
			SUBLW	_GNCP_DataLength-1
			BNC	GetNCP_CharError
			MOVLW	HIGH	ME_GetNCP_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetNCP_CharTable
			ADDWF	GNCP_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetNCP_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetNCP_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'L','I'
			DB	'P',':'
			DB	' ',0x00
_GNCP_DataLength	EQU	0x09

;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_Flags(_RingDetected,_AnswerNeeded) - sets if needed
; out: zero flag is set if ring detected
RingDetect:
			MOVWF	RingDataTemp
; verify Status
			MOVLW	_RingDataLength
			SUBWF	RingDetectStatus,w
			BC	RingDetectOk	; RingDetectStatus>=_RingDataLength

			RCALL	GetRingChar
			SUBWF	RingDataTemp,w
			BNZ	RingDetectNoneC
; 
RingDetect01:
			INCF	RingDetectStatus,f
; check if we have verified all buffer
			MOVLW	_RingDataLength
			SUBWF	RingDetectStatus,w
			BC	RingDetectOk

			BRA	RingDetectNone
RingDetectOk:
			BSF	ME_Flags,_RingDetected
			INCF	RingsCounter,f
			MOVLW	_NumberOfRingsBeforeAnswer
			SUBWF	RingsCounter,w
			BTFSC	STATUS,C
			BSF	ME_Flags,_AnswerNeeded	; RingsCounter>=
; ring detected
			MOVF	RingDataTemp,w
			BSF	STATUS,Z
			RETURN
RingDetectNoneC:
			CLRF	RingDetectStatus
; try to verify as the first char
			RCALL	GetRingChar
			SUBWF	RingDataTemp,w
			BC	RingDetect01
			CLRF	RingDetectStatus
RingDetectNone:
			MOVF	RingDataTemp,w
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
_RingDataLength		EQU	0x08

;--------------------------------------------------------------------
; in: RingDetectStatus
; out: W: expected char
GetRingChar:
			MOVF	RingDetectStatus,w
			SUBLW	_ME_GetRingCharTableLength-1
			BNC	GetRingCharError
			MOVLW	HIGH	ME_GetRingCharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetRingCharTable
			ADDWF	RingDetectStatus,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetRingCharError:
			RETLW	0xFF
ME_GetRingCharTable:
			DB	CR,LF
			DB	'R','I'
			DB	'N','G'
			DB	CR,LF
_ME_GetRingCharTableLength	EQU	D'8'

;--------------------------------------------------------------------
ClearRingsCounter:
			BCF	ME_Flags,_AnswerNeeded
			CLRF	RingsCounter
			RETURN
;--------------------------------------------------------------------
RingDetectInit:
			CLRF	RingDetectStatus
			BCF	ME_Flags,_RingDetected
			RETURN

;--------------------------------------------------------------------
; ignores data if busy on DS1820 processing
QT_SendChar:
			BTFSC	AlarmFlags,_BusyOnDS1820
			BRA	QT_SendCharRet			; do nothing
			CALL	AddByteToTTX_Queue
			BNZ	QT_SendCharRet
			MOVLW	_TTX_QueueOverflowError01
			CALL	CriticalErrorNQT
QT_SendCharRet:
			RETURN
;--------------------------------------------------------------------
;#include		"ser_hw02.asm"
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'19200'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

#if	USE_PLL
; 7372800*4/19200/16-1=95
#define SPBRG_VALUE	D'95'
#else
; 7372800/19200/16-1=23
#define SPBRG_VALUE	D'23'
#endif
;--------------------------------------------------------------------
InitHW_SerialTX_RX:
; initialize SPBRG
		BSF	TXSTA,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG
; enable async. serial port:
; RC7 as RX and RC6 as TX
		BCF	TXSTA,SYNC	; async. mode
		BCF	TRISC,6		; TRISCC6 must be cleared
		BSF	TRISC,7		; TRISC7 must be set
; disable address detection
		BCF	RCSTA,ADDEN
		BCF	RCSTA,RX9	; select 8-bit reception
; select 8-bit reception
		BCF	RCSTA,RX9
; set serial port enable bit (configures port bits as serial RX/TX)
		BSF	RCSTA,SPEN	

; if interrupts used
; set RCIE
#if HW_RX_INTERRUPT
; hardware interrupts
		BSF	PIE1,RCIE
		BSF	INTCON,PEIE
; set high priority
;		BSF	IPR1,RCIP
#else
		BCF	PIE1,RCIE
		BCF	INTCON,PEIE
#endif

; enable reception (Continuous Receive Enable bit)
		BSF	RCSTA,CREN	;

; if interrupts used
; set TXIE
#if HW_TX_INTERRUPT
; hardware interrupts
		BSF	PIE1,TXIE
		BSF	INTCON,PEIE
; set high priority
		BSF	IPR1,TXIP
#else
		BCF	PIE1,TXIE
#endif
; enable transmission
; set TXEN
		BSF	TXSTA,TXEN
; init variables
		MOVLW	HIGH	TX_DataBuffer
		MOVWF	TX_DataPointerH
		MOVLW	LOW	TX_DataBuffer
		MOVWF	TX_DataPointerL
;
		CLRF	TX_ByteCounterH
		CLRF	TX_ByteCounterL

; init variables
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	RX_DataPointerH
		MOVLW	LOW	RX_DataBuffer
		MOVWF	RX_DataPointerL
;
		CLRF	RX_ByteCounterH
		CLRF	RX_ByteCounterL
		BCF	Flag,_ME_RX_Performance
		RETURN
;--------------------------------------------------------------------
DisableHW_RX_TX:
; clear serial port enable bit (configures port bits as serial RX/TX)
		BCF	RCSTA,SPEN	

		BCF	INTCON,PEIE
#if HW_RX_INTERRUPT
; hardware interrupts
		BCF	PIE1,RCIE
; clear	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		MOVF	RCREG,w
#endif
#if HW_TX_INTERRUPT
; hardware interrupts
		BCF	PIE1,TXIE
#endif
			RETURN
;--------------------------------------------------------------------
RX_TX_IntHandle:
#if HW_RX_INTERRUPT
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	iRX_DataNotReceived
; data received
		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
	MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			RCALL	AddByteToRX_Queue
			BZ	RX_TX_Err01
		BTFSC	Flag,_RX_Error
		BRA	iRX_TX_Error
iRX_DataNotReceived:
; reset flag
		BCF	Flag,_ME_RX_Performance
			BCF	STATUS,Z
			RETLW	0x01
#endif
iRX_TX_Error:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; sends/receives data
; should be called often enough
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX:
#if 1
; check if we have something to send
			CALL	TX_QeueStatus
			BZ	RX_TX_NothingToSend
; send current byte from TX_Queue if we can
			CALL	HW_SerialCheckTX_Status
			BNZ	RX_TX_01
			CALL	GetByteFromTX_Queue
			BZ	RX_TX_Err01
;			CALL	HW_SerialSendByte
			MOVWF	TXREG
		BTFSC	TraceToTerminalFlag,_TraceME_CommandsFlag
		CALL	QT_SendChar
#if 0
; Wait while current byte is sent - not a good idea to use
SendWait:
			CALL	HW_SerialCheckTSR_Status
			BNZ	SendWait
#endif
			BRA	RX_TX_01
RX_TX_Err01:
; should never happen
		MOVLW	_RX_TX_ShouldNeverHappenError
		CALL	CriticalErrorNQT
			BRA	RX_TX_Error
;			BRA	RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif

#if !HW_RX_INTERRUPT
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
		BTFSS	Flag,_ME_RX_Performance
		BRA	RX_TX_01ss
		MOVLW	_ME_RX_PossibleDataLoss
		CALL	CriticalError
RX_TX_01ss:
		BSF	Flag,_ME_RX_Performance

		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
;		CALL	HW_SerialReceiveByte
	MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			RCALL	AddByteToRX_Queue
			BZ	RX_TX_Err01
		BTFSC	Flag,_RX_Error
		BRA	RX_TX_Error
RX_DataNotReceived:
;reset flag
		BCF	Flag,_ME_RX_Performance
			BCF	STATUS,Z
			RETLW	0x01
#endif
RX_TX_Error:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
		MOVWF	TXREG
		RETURN
#if 0
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
		MOVWF	KeepW_Send
		RCALL	HW_SerialSendByte
HW_SerialSendByteW_01:
		RCALL	HW_SerialCheckTX_Status
		BNZ	HW_SerialSendByteW_01
; data sent
		MOVF	KeepW_Send,w
		RETURN
#endif
;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
		ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;		BTFSS	TXSTA,TRMT

		BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
		ADDLW	0x01
		RETURN
#if 0
;--------------------------------------------------------------------
; out: zero flag is set if data can be sent (TSR is empty)
; out: W: {0,1}
HW_SerialCheckTSR_Status:
; check if TX register is empty (data sent)
		ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
		BTFSS	TXSTA,TRMT
		ADDLW	0x01
		RETURN
#endif
;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
HW_SerialReceiveByte:
; read USART receive buffer
		MOVF	RCREG,w
		RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX_QeueStatus:
		MOVF	TX_ByteCounterH,w
		IORWF	TX_ByteCounterL,w
		RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
; mod: FSR2
AddByteToTX_Queue:
;	BCF	INTCON,GIEH
		MOVWF	temp
; check if we have available space in the TX queue
		MOVF	TX_ByteCounterH,w
		SUBLW	HIGH	(_TX_DataBufferLength-1)
		BNZ	Add_QT01
		MOVF	TX_ByteCounterL,w
		SUBLW	LOW	(_TX_DataBufferLength-1)
Add_QT01:
		BNC	AddByteToTX_QueueErr	; _TX_BufferLength-1<length
; calculate address
		MOVF	TX_DataPointerL,w
		ADDWF	TX_ByteCounterL,w
		MOVWF	FSR2L
		MOVF	TX_DataPointerH,w
		ADDWFC	TX_ByteCounterH,w
		MOVWF	FSR2H
; check buffer circle
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BNC	Add_QT02
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_QT02:
		BNC	AddByteToTX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	LOW	_TX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_TX_DataBufferLength
		SUBWFB	FSR2H,f
AddByteToTX_Queue02:
; place data there
		MOVF	temp,w
		MOVWF	INDF2
; increment counter
		INCF	TX_ByteCounterL,f
		BTFSC	STATUS,Z
		INCF	TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
;	BSF	INTCON,GIEH
		MOVF	temp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToTX_QueueErr:
#if 0
	MOVLW	_TX_QueueOverflowError
	CALL	CriticalErrorNQT
#endif
;	BSF	INTCON,GIEH
		MOVF	temp,w
		BSF	STATUS,Z
		RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromTX_Queue:
; check if have something in the RX queue
		CALL	TX_QeueStatus
;		BTFSS	STATUS,Z
		BNZ	GetByteFromTX_Queue01
; error (empty queue)
GetByteFromTX_Error:
		ANDLW	0x00
		BRA	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:
		MOVF	TX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	TX_DataPointerL,w
		MOVWF	FSR2L
; check buffer circle
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2H,w
;		BTFSS	STATUS,Z
		BNZ	ChkTX01
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkTX01:
;		BTFSS	STATUS,C
		BNC	GetByteFromTX_Queue02	; FSR<(TX_Buffer+_RX_BufferLength)
; select desired position
		MOVLW	LOW	_TX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_TX_DataBufferLength
		SUBWFB	FSR2H,f
GetByteFromTX_Queue02:
; update Data pointer
; update pointer
		INCF	TX_DataPointerL,f
		BTFSC	STATUS,Z
		INCF	TX_DataPointerH,f
		
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	TX_DataPointerH,w
;		BTFSS	STATUS,Z
		BNZ	ChkTX02
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	TX_DataPointerL,w
ChkTX02:
;		BTFSS	STATUS,C
		BNC	GetByteFromTX_Queue03	; TX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	HIGH	TX_DataBuffer
		MOVWF	TX_DataPointerH
		MOVLW	LOW	TX_DataBuffer
		MOVWF	TX_DataPointerL
GetByteFromTX_Queue03:
; decrement counter
		DECF	TX_ByteCounterL,f
		MOVLW	0xFF
		SUBWF	TX_ByteCounterL,w
		BTFSC	STATUS,Z
		DECF	TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
		MOVLW	0xFF
		SUBWF	TX_ByteCounterH,w
		BTFSS	STATUS,Z
		BRA	GetByteFromTX_Ok
		MOVLW	0xFF
		SUBWF	TX_ByteCounterL,w
		BTFSC	STATUS,Z
		BRA	GetByteFromTX_Error
GetByteFromTX_Ok:
#endif
; get current char
		MOVF	INDF2,w
		BCF	STATUS,Z
GetByteFromTX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QeueStatus:
		MOVF	RX_ByteCounterH,w
		IORWF	RX_ByteCounterL,w
		RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToRX_Queue:
		MOVWF	InterruptTemp
; check if we have available space in the RX queue
		MOVF	RX_ByteCounterH,w
		SUBLW	HIGH	(_RX_DataBufferLength-1)
		BNZ	Add_Q01
		MOVF	RX_ByteCounterL,w
		SUBLW	LOW	(_RX_DataBufferLength-1)
Add_Q01:
		BNC	AddByteToRX_QueueErr	; _RX_BufferLength-1<length
; calculate address
		MOVF	RX_DataPointerL,w
		ADDWF	RX_ByteCounterL,w
		MOVWF	FSR2L
		MOVF	RX_DataPointerH,w
		ADDWFC	RX_ByteCounterH,w
		MOVWF	FSR2H
; check buffer circle
		MOVLW	HIGH	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BNZ	Add_Q02
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_Q02:
;		BTFSS	STATUS,C
		BNC	AddByteToRX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	LOW	_RX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_RX_DataBufferLength
		SUBWFB	FSR2H,f
AddByteToRX_Queue02:
; place data there
		MOVF	InterruptTemp,w
		MOVWF	INDF2
; increment counter
		INCF	RX_ByteCounterL,f
		BTFSC	STATUS,Z
		INCF	RX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
		MOVF	InterruptTemp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToRX_QueueErr:
#if 1
; remove this later
	MOVLW	_RX_QueueOverflowError
	CALL	CriticalErrorNQT
#endif
		MOVF	InterruptTemp,w
		BSF	STATUS,Z
		RETLW	0x00

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromRX_Queue:
; check if have something in the RX queue
		CALL	RX_QeueStatus
		BNZ	GetByteFromRX_Queue01
; error (empty queue)
GetByteFromRX_Error:
		MOVLW	0x00
		BSF	STATUS,Z
		BRA	GetByteFromRX_QueueRet
GetByteFromRX_Queue01:
		MOVF	RX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	RX_DataPointerL,w
		MOVWF	FSR2L
; check buffer circle
		MOVLW	HIGH	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BNZ	ChkRX01
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkRX01:
		BNC	GetByteFromRX_Queue02	; FSR<(RX_Buffer+_RX_BufferLength)
; select desired position
		MOVLW	LOW	_RX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_RX_DataBufferLength
		SUBWFB	FSR2H,f
GetByteFromRX_Queue02:
; update Data pointer
; update pointer
		INCF	RX_DataPointerL,f
		BTFSC	STATUS,Z
		INCF	RX_DataPointerH,f
		
		MOVLW	HIGH	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	RX_DataPointerH,w
		BNZ	ChkRX02
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	RX_DataPointerL,w
ChkRX02:
		BTFSS	STATUS,C
		BRA	GetByteFromRX_Queue03	; RX_DataPointer<
; set RX_DataPointer to the beginning of the RX buffer
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	RX_DataPointerH
		MOVLW	LOW	RX_DataBuffer
		MOVWF	RX_DataPointerL
GetByteFromRX_Queue03:
; decrement counter
		DECF	RX_ByteCounterL,f
		MOVLW	0xFF
		SUBWF	RX_ByteCounterL,w
		BTFSC	STATUS,Z
		DECF	RX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
		MOVLW	0xFF
		SUBWF	RX_ByteCounterH,w
		BNZ	GetByteFromRX_Ok
		MOVLW	0xFF
		SUBWF	RX_ByteCounterL,w
		BZ	GetByteFromRX_Error
GetByteFromRX_Ok:
#endif
; get current char
		MOVF	INDF2,w
		BCF	STATUS,Z
GetByteFromRX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; end of ser_hw02.asm

;--------------------------------------------------------------------
UpdateUSER_LED_Init:
			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			RCALL	SetUSER_LED_OnTimeout
			RCALL	ClearUSER_LED_ElapsedTime
			RETURN

;--------------------------------------------------------------------
UserLEDon:
			BCF	LATB,_NotBlueLED
			RETURN
;--------------------------------------------------------------------
UserLEDoff:
			BSF	LATB,_NotBlueLED
			RETURN

;--------------------------------------------------------------------
ME_LEDon:
			BSF	LATB,_WhiteLED
			RETURN
;--------------------------------------------------------------------
ME_LEDoff:
			BCF	LATB,_WhiteLED
			RETURN

;--------------------------------------------------------------------
BatteryLEDon:
			BSF	LATB,_BatteryLED
			RETURN
;--------------------------------------------------------------------
BatteryLEDoff:
			BCF	LATB,_BatteryLED
			RETURN

;--------------------------------------------------------------------
;#include		"timeout.asm"

;--------------------------------------------------------------------
; Sets timing value depending on BATTERY_LED_State
SetBATTERY_LED_OffTimeout:
; check USER_LED_State range
			MOVLW	_MaxBATTERY_LED_State
			SUBWF	BATTERY_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetBATTERY_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	BATTERY_LED_OFF_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	BATTERY_LED_OFF_Table
			MOVWF	TBLPTRL
			BRA	SetBATTERY_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on BATTERY_LED_State
SetBATTERY_LED_OnTimeout:
; check BATTERY_LED_State range
			MOVLW	_MaxBATTERY_LED_State
			SUBWF	BATTERY_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetBATTERY_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	BATTERY_LED_ON_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	BATTERY_LED_ON_Table
			MOVWF	TBLPTRL
SetBATTERY_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
			MOVF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
		ADDWF	BATTERY_LED_State,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BATTERY_LED_TimeoutL

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BATTERY_LED_TimeoutH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	BATTERY_LED_TimeoutG
			RETURN
SetBATTERY_LED_OnTimeout_Err:
		MOVLW	_BATTERY_LED_StateOutOfRangeErr
		CALL	CriticalErrorNQT
			RETURN
;--------------------------------------------------------------------
#if USE_PLL
_BatteryLED_Unit100ms	EQU	0x00E8*D'4'
#else
_BatteryLED_Unit100ms	EQU	0x00E8
#endif

BATTERY_LED_ON_Table:
; 0
			DB	0x01,0x00
			DB	0x00,0x00
; 1
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'04'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'30'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'10'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 7
			DW	D'29'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 8
			DW	D'09'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 9
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
;--------------------------------------------------------------------
BATTERY_LED_OFF_Table:
; 0
			DB	0xFF,0xFF
			DB	0xFF,0x00
; 1
			DW	D'29'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'04'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'30'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'10'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 7
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 8
			DW	D'01'*_BatteryLED_Unit100ms
			DB	0x00,0x00
; 9
			DW	D'03'*_BatteryLED_Unit100ms
			DB	0x00,0x00
			
;--------------------------------------------------------------------
ProcessBatteryLED:
			CALL	UpdateBATTERY_LED
			RETURN
;--------------------------------------------------------------------
UpdateBATTERY_LED:
			MOVF	BATTERY_LED_StatePrev,w
			SUBWF	BATTERY_LED_State,w
			BNZ	UpdateBATTERY_LED_01

			RCALL	IncBATTERY_LED_ElapsedTime
			RCALL	BATTERY_LED_TimeoutCheck
			BZ	ToggleBATTERY_LED_T
			RETURN
; force immediate update on status change
UpdateBATTERY_LED_01:
			MOVFF	BATTERY_LED_State,BATTERY_LED_StatePrev
;--------------------------------------------------------------------
ToggleBATTERY_LED_T:
			CALL	ClearBATTERY_LED_ElapsedTime
			BTG	LATB,_BatteryLED

			BTFSS	LATB,_BatteryLED
			CALL	SetBATTERY_LED_OffTimeout
			BTFSC	LATB,_BatteryLED
			CALL	SetBATTERY_LED_OnTimeout
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearBATTERY_LED_ElapsedTime:
			CLRF	BATTERY_LED_ElapsedTimeG
			CLRF	BATTERY_LED_ElapsedTimeH
			CLRF	BATTERY_LED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncBATTERY_LED_ElapsedTime:
			INCFSZ	BATTERY_LED_ElapsedTimeL,f
			BRA	BatteryLED_IE0
			INCFSZ	BATTERY_LED_ElapsedTimeH,f
			BRA	IncBatteryLED_ElapsedTimeRet
			INCF	BATTERY_LED_ElapsedTimeG,f
			RETURN
BatteryLED_IE0:
			BRA	IncBatteryLED_ElapsedTimeRet
IncBatteryLED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
BATTERY_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	BATTERY_LED_TimeoutG,w		;
			SUBWF	BATTERY_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	BatteryLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	BATTERY_LED_TimeoutH,w		;
			SUBWF	BATTERY_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	BatteryLED_TE_TimeoutL
; Compare lower bytes
			MOVF	BATTERY_LED_TimeoutL,W		;
			SUBWF	BATTERY_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	BatteryLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
BatteryLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
BatteryLED_TE_TimeoutG:
			BRA	BatteryLED_TE_TimeoutG1
BatteryLED_TE_TimeoutG1:
			NOP
BatteryLED_TE_TimeoutL:
			NOP
			BNC	BatteryLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
BatteryLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
; Sets timing value depending on USER_LED_State
SetUSER_LED_OffTimeout:
; check USER_LED_State range
			MOVLW	_MaxUSER_LED_State
			SUBWF	USER_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetUSER_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	USER_LED_OFF_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	USER_LED_OFF_Table
			MOVWF	TBLPTRL
			BRA	SetUSER_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetUSER_LED_OnTimeout:
; check ME_LED_State range
			MOVLW	_MaxUSER_LED_State
			SUBWF	USER_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetUSER_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	USER_LED_ON_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	USER_LED_ON_Table
			MOVWF	TBLPTRL
SetUSER_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
			MOVF	USER_LED_State,w
		ADDWF	USER_LED_State,w
		ADDWF	USER_LED_State,w
		ADDWF	USER_LED_State,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutL

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutG
			RETURN
SetUSER_LED_OnTimeout_Err:
		MOVLW	_USER_LED_StateOutOfRangeError
		CALL	CriticalErrorNQT
			RETURN
;--------------------------------------------------------------------
#if USE_PLL
_UserLED_Unit100ms	EQU	0x00E8*D'4'
#else
_UserLED_Unit100ms	EQU	0x00E8
#endif
USER_LED_ON_Table:
; 0
			DB	0x01,0x00
			DB	0x00,0x00
; 1
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'10'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'25'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'2'*_UserLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
;--------------------------------------------------------------------
USER_LED_OFF_Table:
; 0
			DB	0xFF,0xFF
			DB	0xFF,0x00
; 1
			DW	D'50'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'25'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'2'*_UserLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
			
;--------------------------------------------------------------------
UpdateUSER_LED:
			MOVF	USER_LED_StatePrev,w
			SUBWF	USER_LED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateUSER_LED_01

			CALL	IncUSER_LED_ElapsedTime
			CALL	USER_LED_TimeoutCheck
			BTFSC	STATUS,Z
			BRA	ToggleUSER_LED_T
			RETURN
; force immediate update on status change
UpdateUSER_LED_01:
			MOVFF	USER_LED_State,USER_LED_StatePrev
;--------------------------------------------------------------------
ToggleUSER_LED_T:
			CALL	ClearUSER_LED_ElapsedTime
			BTG	LATB,_NotBlueLED

			BTFSC	LATB,_NotBlueLED
			CALL	SetUSER_LED_OffTimeout
			BTFSS	LATB,_NotBlueLED
			CALL	SetUSER_LED_OnTimeout
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearUSER_LED_ElapsedTime:
			CLRF	USER_LED_ElapsedTimeG
			CLRF	USER_LED_ElapsedTimeH
			CLRF	USER_LED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncUSER_LED_ElapsedTime:
			INCFSZ	USER_LED_ElapsedTimeL,f
			GOTO	UserLED_IE0
			INCFSZ	USER_LED_ElapsedTimeH,f
			GOTO	IncUserLED_ElapsedTimeRet
			INCF	USER_LED_ElapsedTimeG,f
			RETURN
UserLED_IE0:
			GOTO	IncUserLED_ElapsedTimeRet
IncUserLED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
USER_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	USER_LED_TimeoutG,w		;
			SUBWF	USER_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	UserLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	USER_LED_TimeoutH,w		;
			SUBWF	USER_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	UserLED_TE_TimeoutL
; Compare lower bytes
			MOVF	USER_LED_TimeoutL,W		;
			SUBWF	USER_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	UserLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
UserLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
UserLED_TE_TimeoutG:
			BRA	UserLED_TE_TimeoutG1
UserLED_TE_TimeoutG1:
			NOP
UserLED_TE_TimeoutL:
			NOP
			BNC	UserLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
UserLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			BRA	IE0
			INCFSZ	ElapsedTimeH,f
			BRA	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			BRA	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	TE_TimeoutL
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_TimeoutG:
			BRA	TE_TimeoutG1
TE_TimeoutG1:
			NOP
TE_TimeoutL:
			NOP
			BNC	TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
#if USE_PLL
_ME_WaitDataTimeoutShort	EQU	D'4'*D'3000'		;
_ME_WaitDataTimeoutShortG	EQU	D'0'
#else
_ME_WaitDataTimeoutShort	EQU	D'3000'		;
_ME_WaitDataTimeoutShortG	EQU	D'0'
#endif
ME_SetWaitDataTimeoutShort:
			MOVLW	_ME_WaitDataTimeoutShortG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeoutShort
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeoutShort
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
#if USE_PLL
_ME_WaitDataTimeout		EQU	D'4'*D'15000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
#else
_ME_WaitDataTimeout		EQU	D'15000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
#endif
ME_SetWaitDataTimeout:
			MOVLW	_ME_WaitDataTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
#if USE_PLL
_ME_RingLED_Timeout		EQU	D'4'*D'12000'		;
_ME_RingLEDTimeoutG		EQU	D'0'
#else
_ME_RingLED_Timeout		EQU	D'12000'		;
_ME_RingLEDTimeoutG		EQU	D'0'
#endif
ME_RingLED_Timeout:
			MOVLW	_ME_RingLEDTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_RingLED_Timeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_RingLED_Timeout
			MOVWF	ME_TimeoutL
			RETURN

;--------------------------------------------------------------------
#if USE_PLL
_ME_WaitRingTimeout		EQU	D'0000'		;
_ME_WaitRingTimeoutG		EQU	D'4'*D'3'
#else
_ME_WaitRingTimeout		EQU	D'0000'		;
_ME_WaitRingTimeoutG		EQU	D'3'
#endif
ME_TerminateCallTimeout:
ME_WaitOutgoinCallTimeout:
ME_WaitRingTimeout:
			MOVLW	_ME_WaitRingTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitRingTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitRingTimeout
			MOVWF	ME_TimeoutL
			RETURN

;--------------------------------------------------------------------
#if USE_PLL
_ME_WaitSMS_PromptTimeout	EQU	(D'4'*D'40000') & 0xFFFF	;
_ME_WaitSMS_PromptTimeoutG	EQU	(D'4'*D'40000')>>16
#else
_ME_WaitSMS_PromptTimeout	EQU	D'40000'		;
_ME_WaitSMS_PromptTimeoutG	EQU	D'0'
#endif
ME_WaitSMS_CMD_PromptTimeout:
			MOVLW	_ME_WaitSMS_ResponseTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitSMS_ResponseTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitSMS_ResponseTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
#if USE_PLL
_ME_WaitSMS_ResponseTimeout	EQU	0xFFFF		;
_ME_WaitSMS_ResponseTimeoutG	EQU	0x04
#else
_ME_WaitSMS_ResponseTimeout	EQU	0xFFFF		;
_ME_WaitSMS_ResponseTimeoutG	EQU	0x01
#endif
ME_WaitSMS_CMD_ResponseTimeout:
			MOVLW	_ME_WaitSMS_ResponseTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitSMS_ResponseTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitSMS_ResponseTimeout
			MOVWF	ME_TimeoutL
			RETURN

; end of timeout.asm

;--------------------------------------------------------------------
; should be about 1 second
ME_SetWaitEnvTemperatureTimeout:
#if USE_PLL
_ME_WaitDS1820_Timeout		EQU	0x0000		;
_ME_WaitDS1820_TimeoutG		EQU	0x02
#else
_ME_WaitDS1820_Timeout		EQU	0x8000		;
_ME_WaitDS1820_TimeoutG		EQU	0x00
#endif
ME_WaitEnvTemperatureTimeout:
			MOVLW	_ME_WaitDS1820_TimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDS1820_Timeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDS1820_Timeout
			MOVWF	ME_TimeoutL
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
			CLRF	ME_ElapsedTimeG
			CLRF	ME_ElapsedTimeH
			CLRF	ME_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
			INCFSZ	ME_ElapsedTimeL,f
			BRA	ME_IE0
			INCFSZ	ME_ElapsedTimeH,f
			BRA	ME_IncElapsedTimeRet
			INCF	ME_ElapsedTimeG,f
			RETURN
ME_IE0:
			BRA	ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_TimeoutG,w		;
			SUBWF	ME_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	ME_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ME_TimeoutH,w		;
			SUBWF	ME_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	ME_TE_TimeoutL
; Compare lower bytes
			MOVF	ME_TimeoutL,W		;
			SUBWF	ME_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	ME_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_TimeoutG:
			BRA	ME_TE_TimeoutG1
ME_TE_TimeoutG1:
			NOP
ME_TE_TimeoutL:
			NOP
			BNC	ME_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
#if USE_PLL
	ERROR	"Not Supported"
#endif
; in: Sensor0_AlarmDelay
; Delay 0x0nnFFF, where nn=Sensor0_AlarmDelay
USER_ActivatedTimeout:
			MOVFF	ActivationDelay,WREG
			SWAPF	WREG,W
			ANDLW	0x0F
			MOVWF	USER_TimeoutG
			MOVFF	ActivationDelay,WREG
			SWAPF	WREG,W
			ANDLW	0xF0
			IORLW	0x0F
			MOVWF	USER_TimeoutH
			MOVLW	0xFF
			MOVWF	USER_TimeoutL
			RETURN

;--------------------------------------------------------------------
#if USE_PLL
	ERROR	"Not Supported"
#endif
; in: Sensor0_AlarmDelay
; Delay 0x0nnFFF, where nn=Sensor0_AlarmDelay
USER_AlarmTimeout:
			MOVFF	Sensor0_AlarmDelay,WREG
			SWAPF	WREG,W
			ANDLW	0x0F
			MOVWF	USER_TimeoutG
			MOVFF	Sensor0_AlarmDelay,WREG
			SWAPF	WREG,W
			ANDLW	0xF0
			IORLW	0x0F
			MOVWF	USER_TimeoutH
			MOVLW	0xFF
			MOVWF	USER_TimeoutL
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
USER_ClearElapsedTime:
			CLRF	USER_ElapsedTimeG
			CLRF	USER_ElapsedTimeH
			CLRF	USER_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
USER_IncElapsedTime:
			INCFSZ	USER_ElapsedTimeL,f
			BRA	USER_IE0
			INCFSZ	USER_ElapsedTimeH,f
			BRA	USER_IncElapsedTimeRet
			INCF	USER_ElapsedTimeG,f
			RETURN
USER_IE0:
			BRA	USER_IncElapsedTimeRet
USER_IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
USER_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	USER_TimeoutG,w		;
			SUBWF	USER_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	USER_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	USER_TimeoutH,w		;
			SUBWF	USER_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	USER_TE_TimeoutL
; Compare lower bytes
			MOVF	USER_TimeoutL,W		;
			SUBWF	USER_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	USER_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
USER_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
USER_TE_TimeoutG:
			BRA	USER_TE_TimeoutG1
USER_TE_TimeoutG1:
			NOP
USER_TE_TimeoutL:
			NOP
			BNC	USER_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
USER_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
; Check if it is powerup or 'warm' reset condition
; Flash the LED accordingly:
; cold: (..), warm: (-...)
CheckStartupType:
			MOVLW	HIGH	_RAM_Checksum
			SUBWF	RAM_ChecksumH,w
			BNZ	CheckStartupTypeCold
			MOVLW	LOW	_RAM_Checksum
			SUBWF	RAM_ChecksumL,w
			BNZ	CheckStartupTypeCold
; RAM checksum OK - it it warm reset (WDT or BOR etc).
; display warm start message
			MOVLW	HIGH	WarmPowerupMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	WarmPowerupMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage

			BRA	StartupErrorFlashLED
; incorrect checksum - update it
CheckStartupTypeCold:
			MOVLW	HIGH	_RAM_Checksum
			MOVWF	RAM_ChecksumH
			MOVLW	LOW	_RAM_Checksum
			MOVWF	RAM_ChecksumL
; display cold start message
			MOVLW	HIGH	ColdPowerupMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	ColdPowerupMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage

			BRA	StartupOkFlashLED

;--------------------------------------------------------------------
StartupOkFlashLED:
			RCALL	ShortFlash
			RCALL	ShortFlash
			RETURN
;--------------------------------------------------------------------
StartupErrorFlashLED:
			RCALL	LongFlash
			RCALL	ShortFlash
			RCALL	ShortFlash
			RCALL	ShortFlash
			RETURN

;--------------------------------------------------------------------
ShortFlash:
			RCALL	UserLEDoff
			RCALL	ME_LEDoff
			RCALL	BatteryLEDoff
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	UserLEDon
			RCALL	ME_LEDon
			RCALL	BatteryLEDon
			RCALL	Delay200ms
			RCALL	UserLEDoff
			RCALL	ME_LEDoff
			RCALL	BatteryLEDoff
			RCALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
LongFlash:
			RCALL	UserLEDon
			RCALL	ME_LEDon
			RCALL	BatteryLEDon
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	UserLEDoff
			RCALL	ME_LEDoff
			RCALL	BatteryLEDoff
			RCALL	Delay200ms
			RETURN

;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			BRA	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			RCALL	Delay5ms
			DECFSZ	DelayValueH,f
			BRA	PowerupDelayLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
#if USE_PLL
			RCALL	Delay5ms_01
			RCALL	Delay5ms_01
			RCALL	Delay5ms_01
#endif
			BRA	Delay5ms_01
Delay5ms_01:
#if CLOCK==D'7372800'
; 9216 commands
			MOVLW	D'230'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay5msLoop		; *40

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	ERROR
#endif
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
#if 1
; this is to avoid many duplicate error messages
; compare with previous value
			MOVLB	(ErrorCodePrev>>8)
			SUBWF	ErrorCodePrev,w,BANKED
			MOVLB	0x00
			BZ	CriticalErrorRet
			MOVFF	ErrorCode,ErrorCodePrev
#endif
; log error to terminal
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
			MOVLW	'E'
			CALL	QT_SendChar
			MOVLW	'r'
			CALL	QT_SendChar
			MOVLW	'r'
			CALL	QT_SendChar
			MOVLW	'o'
			CALL	QT_SendChar
			MOVLW	'r'
			CALL	QT_SendChar
			MOVLW	':'
			CALL	QT_SendChar
			MOVF	ErrorCode,w
			CALL	DisplayHexValue
			MOVLW	CR
			CALL	QT_SendChar
			MOVLW	LF
			CALL	QT_SendChar
CriticalErrorRet:
			RETURN
;--------------------------------------------------------------------
CriticalErrorNQT:
			MOVWF	ErrorCode
#if 1
; this is to avoid many duplicate error messages
; compare with previous value
			MOVLB	(ErrorCodePrev>>8)
			SUBWF	ErrorCodePrev,w,BANKED
			MOVLB	0x00
			BZ	CriticalErrorNQT_Ret
			MOVFF	ErrorCode,ErrorCodePrev
#endif
; log error to terminal
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
			MOVLW	'E'
			CALL	T_SendChar
			MOVLW	'r'
			CALL	T_SendChar
			MOVLW	'r'
			CALL	T_SendChar
			MOVLW	'o'
			CALL	T_SendChar
			MOVLW	'r'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	ErrorCode,w
			CALL	DisplayHexValueT
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
CriticalErrorNQT_Ret:
			RETURN

;--------------------------------------------------------------------
; critical error that makes no sense to continue operations
CriticalErrorReboot:
; log error number to terminal
			RCALL	CriticalErrorNQT

			CALL	PWM_LevelInit
; flash all LEDs
			MOVLW	D'50'
			MOVWF	ByteCounter
CriticalErrorReboot01:
			RCALL	UserLEDoff
			RCALL	ME_LEDoff
			RCALL	BatteryLEDoff
			RCALL	Delay200ms
			RCALL	UserLEDon
			RCALL	ME_LEDon
			RCALL	BatteryLEDon
			RCALL	Delay200ms
			DECFSZ	ByteCounter,f
			BRA	CriticalErrorReboot01

			RESET
;			GOTO	0x0000	; StartBoot

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValueT:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			RCALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			RCALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			BRA	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			BRA	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendChar

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			RCALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			RCALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
;			BTFSC	STATUS,C
			BC	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			BRA	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	QT_SendChar

#if 0
;--------------------------------------------------------------------
; Program memory write routine
			MOVLW D'64 ; number of bytes in erase block
			MOVWF COUNTER
			MOVLW BUFFER_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW BUFFER_ADDR_LOW
			MOVWF FSR0L
			MOVLW CODE_ADDR_UPPER ; Load TBLPTR with the base
			MOVWF TBLPTRU ; address of the memory block
			MOVLW CODE_ADDR_HIGH
			MOVWF TBLPTRH
			MOVLW CODE_ADDR_LOW
			MOVWF TBLPTRL
READ_BLOCK:
			TBLRD*+ ; read into TABLAT, and inc
			MOVF TABLAT, W ; get data
			MOVWF POSTINC0 ; store data
			DECFSZ COUNTER ; done?
			BRA READ_BLOCK ; repeat
			MODIFY_WORD
			MOVLW DATA_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW DATA_ADDR_LOW
			MOVWF FSR0L
			MOVLW NEW_DATA_LOW ; update buffer word
			MOVWF POSTINC0
			MOVLW NEW_DATA_HIGH
			MOVWF INDF0
ERASE_BLOCK:
			MOVLW CODE_ADDR_UPPER ; load TBLPTR with the base
			MOVWF TBLPTRU ; address of the memory block
			MOVLW CODE_ADDR_HIGH
			MOVWF TBLPTRH
			MOVLW CODE_ADDR_LOW
			MOVWF TBLPTRL
			BSF EECON1,EEPGD ; point to FLASH program memory
			BCF EECON1,CFGS ; access FLASH program memory
			BSF EECON1,WREN ; enable write to memory
			BSF EECON1,FREE ; enable Row Erase operation
			BCF INTCON,GIE ; disable interrupts
			MOVLW 55h
			MOVWF EECON2 ; write 55h
			MOVLW AAh
			MOVWF EECON2 ; write AAh
			BSF EECON1,WR ; start erase (CPU stall)
			BSF INTCON,GIE ; re-enable interrupts
			TBLRD*- ; dummy read decrement
WRITE_BUFFER_BACK:
			MOVLW 8 ; number of write buffer groups of 8 bytes
			MOVWF COUNTER_HI
			MOVLW BUFFER_ADDR_HIGH ; point to buffer
			MOVWF FSR0H
			MOVLW BUFFER_ADDR_LOW
			MOVWF FSR0L
PROGRAM_LOOP:
			MOVLW 8 ; number of bytes in holding register
			MOVWF COUNTER
WRITE_WORD_TO_HREGS:
			MOVF POSTINC0, W ; get low byte of buffer data
			MOVWF TABLAT ; present data to table latch
			TBLWT+* ; write data, perform a short write
			; to internal TBLWT holding register.
			DECFSZ COUNTER ; loop until buffers are full
			BRA WRITE_WORD_TO_HREGS
PROGRAM_MEMORY
			BSF EECON1,EEPGD ; point to FLASH program memory
			BCF EECON1,CFGS ; access FLASH program memory
			BSF EECON1,WREN ; enable write to memory
			BCF INTCON,GIE ; disable interrupts
			MOVLW 55h
			MOVWF EECON2 ; write 55h
			MOVLW AAh
			MOVWF EECON2 ; write AAh
			BSF EECON1,WR ; start program (CPU stall)
			BSF INTCON,GIE ; re-enable interrupts
			DECFSZ COUNTER_HI ; loop until done
			BRA PROGRAM_LOOP
			BCF EECON1,WREN ; disable write to memory
#endif

;--------------------------------------------------------------------
; puts (adds) command to TX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
SendCommandToME:
			MOVWF	CommandNumber
; check command number range
			MOVLW	_MaxCommandNumber
			SUBWF	CommandNumber,w
			BC	SendCommandToME_Err	; CommandNumber>=

			MOVLW	HIGH	ME_CMD_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_CMD_Table
			MOVWF	TBLPTRL
; *2 (ME_CMD_TableSize)
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; test - get table data
SendCommandToME_Nxt:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			BZ	SendCommandToME_End
; process current char
			RCALL	AddByteToTX_Queue
			BZ	SendCommandToME_Err

			BRA	SendCommandToME_Nxt
SendCommandToME_End:
; Result is OK
			BCF	STATUS,Z
			RETLW	0x01
SendCommandToME_RetErr:
			BSF	STATUS,Z
			RETLW	0x00
SendCommandToME_Err:
			MOVLW	_SendError01
			RCALL	CriticalError
			BRA	SendCommandToME_RetErr

;--------------------------------------------------------------------
ME_CMD_Table:
			DW	ME_Cmd000
			DW	ME_Cmd001
			DW	ME_Cmd002
			DW	ME_Cmd003
			DW	ME_Cmd004
			DW	ME_Cmd005
			DW	ME_Cmd006
			DW	ME_Cmd007
			DW	ME_Cmd008
			DW	ME_Cmd009
			DW	ME_Cmd010
			DW	ME_Cmd011
			DW	ME_Cmd012
			DW	ME_Cmd013
			DW	ME_Cmd014
			DW	ME_Cmd015
			DW	ME_Cmd016
			DW	ME_Cmd017
			DW	ME_Cmd018
			DW	ME_Cmd019
			DW	ME_Cmd020
			DW	ME_Cmd021
			DW	ME_Cmd022
			DW	ME_Cmd023
			DW	ME_Cmd024
			DW	ME_Cmd025
			DW	ME_Cmd026
			DW	ME_Cmd027
			DW	ME_Cmd028
			DW	ME_Cmd029
			DW	ME_Cmd030
			DW	ME_Cmd031
			DW	ME_Cmd032
			DW	ME_Cmd033
			DW	ME_Cmd034
			DW	ME_Cmd035
			DW	ME_Cmd036
			DW	ME_Cmd037
			DW	ME_Cmd038
			DW	ME_Cmd039
			DW	ME_Cmd040
			DW	ME_Cmd041
			DW	ME_Cmd042
			DW	ME_Cmd043
			DW	ME_Cmd044
			DW	ME_Cmd045
_MaxCommandNumber	EQU	D'46'	; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
; AT command (the same as cmd #001)
ME_Cmd000:
			DB	'A','T'
			DB	CR,0x00
;--------------------------------------------------------------------
; AT command
ME_Cmd001:
			DB	'A','T'
			DB	CR,0x00
;--------------------------------------------------------------------
; Activate command echo
ME_Cmd002:
			DB	'A','T'
			DB	'E','1'
			DB	CR,0x00
;--------------------------------------------------------------------
; Display acknowledgements
; ATQ0
ME_Cmd003:
			DB	'A','T'
			DB	'Q','0'
			DB	CR,0x00
;--------------------------------------------------------------------
; Output acknowledgements as text
; ATV1
ME_Cmd004:
			DB	'A','T'
			DB	'V','1'
			DB	CR,0x00
;--------------------------------------------------------------------
; Issue manufacturer ID code (Test)
; AT+CGMI=?
ME_Cmd005:
			DB	'A','T'
			DB	'+','C'
			DB	'G','M'
			DB	'I','='
			DB	'?',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Issue manufacturer ID code
; AT+CGMI
ME_Cmd006:
			DB	'A','T'
			DB	'+','C'
			DB	'G','M'
			DB	'I',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Issue model ID code (Test)
; AT+CGMM=?
ME_Cmd007:
			DB	'A','T'
			DB	'+','C'
			DB	'G','M'
			DB	'M','='
			DB	'?',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Issue model ID code
; AT+CGMM
ME_Cmd008:
			DB	'A','T'
			DB	'+','C'
			DB	'G','M'
			DB	'M',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Query the telephone status
; AT+CPAS
ME_Cmd009:
			DB	'A','T'
			DB	'+','C'
			DB	'P','A'
			DB	'S',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Enter PIN and query lock (Test command)
; AT+CPIN=?
ME_Cmd010:
			DB	'A','T'
			DB	'+','C'
			DB	'P','I'
			DB	'N','='
			DB	'?',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Enter PIN and query lock (Read Command)
; W:AT+CPIN?<CR>
; R:<CR><LF>+CPIN: READY<CR><LF>OK<CR><LF>        (No further input necessary)
; R:<CR><LF>+CPIN: SIM PIN<CR><LF><CR><LF>OK<CR><LF> (SIM PIN input necessary)
ME_Cmd028:
			DB	'A','T'
			DB	'+','C'
			DB	'P','I'
			DB	'N','?'
			DB	CR,0x00

;--------------------------------------------------------------------
; Enter PIN and query lock (Write command)
; AT+CPIN=
ME_Cmd011:
			DB	'A','T'
			DB	'+','C'
			DB	'P','I'
			DB	'N','='
			DB	CR,0x00
;--------------------------------------------------------------------
; Battery charge
; AT+CBC<CR>
ME_Cmd012:
			DB	'A','T'
			DB	'+','C'
			DB	'B','C'
			DB	CR,0x00
;--------------------------------------------------------------------
; Set the volume (parameter needed)
; W:AT^SNFV=<vol><CR>	(0..4)
; R:<CR><LF>OK<CR><LF>
ME_Cmd013:
			DB	'A','T'
			DB	'^','S'
			DB	'N','F'
			DB	'V','='
			DB	0x00,0x00
;--------------------------------------------------------------------
; Dial the dialing string with voice utility (Parameter needed)
; W:ATDT<number>;<CR>
; R:<CR><LF>OK<CR><LF>
ME_Cmd014:
			DB	'A','T'
			DB	'D','T'
			DB	0x00,0x00
;--------------------------------------------------------------------
; Terminate call (Test command)
; W:AT+CHUP=?<CR>	(Test command)
; R:<CR><LF>OK<CR><LF>
ME_Cmd015:
			DB	'A','T'
			DB	'+','C'
			DB	'H','U'
			DB	'P','='
			DB	'?',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Terminate call
; W:AT+CHUP<CR>
; R:<CR><LF>OK<CR><LF>
ME_Cmd016:
			DB	'A','T'
			DB	'+','C'
			DB	'H','U'
			DB	'P',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Display telephone number of calling party
; W:AT+CLIP=1<CR>
; 
ME_Cmd017:
			DB	'A','T'
			DB	'+','C'
			DB	'L','I'
			DB	'P','='
			DB	'1',CR
			DB	0x00,0X00

;--------------------------------------------------------------------
; Output the serial number (IMEI)
; W:AT+CGSN<CR>
; 
ME_Cmd018:
			DB	'A','T'
			DB	'+','C'
			DB	'G','S'
			DB	'N',CR
			DB	0x00,0X00

;--------------------------------------------------------------------
; Network registration (Test command)
; AT+CREG=?<CR>
ME_Cmd019:
			DB	'A','T'
			DB	'+','C'
			DB	'R','E'
			DB	'G','='
			DB	'?',CR
			DB	0x00,0X00

;--------------------------------------------------------------------
; Network registration (Read command)
; AT+CREG?<CR>
ME_Cmd020:
			DB	'A','T'
			DB	'+','C'
			DB	'R','E'
			DB	'G','?'
			DB	CR,0x00
;--------------------------------------------------------------------
; Network registration (Write command) - parameter required ('2' supplied here)
; AT+CREG=2
ME_Cmd021:
			DB	'A','T'
			DB	'+','C'
			DB	'R','E'
			DB	'G','='
			DB	'2',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Do not display telephone number of calling party
; W:AT+CLIP=0<CR>
; 
ME_Cmd022:
			DB	'A','T'
			DB	'+','C'
			DB	'L','I'
			DB	'P','='
			DB	'0',CR
			DB	0x00,0X00
;--------------------------------------------------------------------
; Send an SMS command (Test command)
; Response OK
; W:AT+CMGC=?<CR>
; 
ME_Cmd023:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'C','='
			DB	'?',CR
			DB	0x00,0X00
;--------------------------------------------------------------------
; Send an SMS command (Write command) - parameter needed
; If PDU mode (+CMGF=0)
; AT+CMGS=<length><CR>
; PDU is given:
; <ctrl-Z/ESC>
; 
; 
ME_Cmd024:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'S','='
			DB	0x00,0X00
;--------------------------------------------------------------------
; List SMS
; Lists ALL SMS
; AT+CMGL=4<CR>
ME_Cmd025:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'L','='
			DB	'4',CR
			DB	0x00,0X00
;--------------------------------------------------------------------
; SMS Format (Test command)
; W: AT+CMGF=?<CR>
; +CMGF: (list of supported <mode>s)
;  Parameter
;  <mode> 0 PDU mode
ME_Cmd026:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'F','='
			DB	'?',CR
			DB	0x00,0X00
;--------------------------------------------------------------------
; SMS Format (Read command)
; W: AT+CMGF?<CR>
; +CMGF: <mode>
;  Parameter
;  <mode> 0 PDU mode
ME_Cmd035:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'F','?'
			DB	CR,0X00
;--------------------------------------------------------------------
; SMS Format (Write command) - Set PDU mode
; W: AT+CMGF=[<mode>]<CR>
; AT+CMGF=0<CR>
;  Parameter
;  <mode> 0 PDU mode
; Response: OK/ERROR
ME_Cmd036:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'F','='
			DB	'0',CR
			DB	0x00,0X00
;--------------------------------------------------------------------
; Preferred SMS message storage (Test command)
; W:AT+CPMS=?<CR>
; Response
; +CPMS: (list of supported <mem1>s),( list of supported <mem2>s),(list of supported <mem3>s)
; Parameter
; <mem1>	Memory from which messages are read and deleted
;	SM - SIM message storage
; 	ME - Mobile Equipment message storage
;	MT - Any of the storages associated with ME
; <mem2>	Messages will be written and sent to this memory storage:
;	SM - SIM message storage
; 	ME - Mobile Equipment message storage
;	MT - Any of the storages associated with ME
; <mem3> - Memory in which received messages are stored, if routing to TE is not
; set (see AT+CNMI command with parameter <mt>=2)
;	MT Any of the storages associated with ME
ME_Cmd027:
			DB	'A','T'
			DB	'+','C'
			DB	'P','M'
			DB	'S','='
			DB	'?',CR
			DB	0x00,0X00
; 28 *

;--------------------------------------------------------------------
; Preferred SMS message storage (Read command)
; W: AT+CPMS?<CR>
; R: +CPMS: <mem1>,<used1>,<total1>,<mem2>,<used2>,<total2>,<mem3>,<used3>,<total3>
; Parameter
; <memx> - Memory from which messages are read and deleted
; <usedx> - Number of messages currently in <memx>
; <totalx> - Total number of messages that can be stored in <memx>
ME_Cmd029:
			DB	'A','T'
			DB	'+','C'
			DB	'P','M'
			DB	'S','?'
			DB	CR,0x00

;--------------------------------------------------------------------
; Preferred SMS message storage (Write command)
; W:AT+CPMS= <mem1>[,<mem2>[,<mem3>]]
; We use: AT+CPMS="SM","SM","SM"<CR>
ME_Cmd030:
			DB	'A','T'
			DB	'+','C'
			DB	'P','M'
			DB	'S','='
			DB	'"','S'
			DB	'M','"'
			DB	',','"'
			DB	'S','M'
			DB	'"',','
			DB	'"','S'
			DB	'M','"'
			DB	CR,0x00

;--------------------------------------------------------------------
; Output card ID (Test command)
; W:AT^SCID=?<CR>
; Response: OK/ERROR/+CME ERROR
ME_Cmd031:
			DB	'A','T'
			DB	'^','S'
			DB	'C','I'
			DB	'D','='
			DB	'?',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Output card ID (Execute command)
; W:AT^SCID<CR>
; Response: 
; ^SCID: <cid> 
; OK/ERROR/+CME ERROR
; Parameter <cid> - Number of SIM card
ME_Cmd032:
			DB	'A','T'
			DB	'^','S'
			DB	'C','I'
			DB	'D',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Output the GSM telephone version (Test command)
; W:AT+CGMR=?<CR>
; Response: OK
ME_Cmd033:
			DB	'A','T'
			DB	'+','C'
			DB	'G','M'
			DB	'R','='
			DB	'?',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Output the GSM telephone version (Execute command)
; W:AT+CGMR<CR>
; Response: 
; <revision> - Version of the telephone software
ME_Cmd034:
			DB	'A','T'
			DB	'+','C'
			DB	'G','M'
			DB	'R',CR
			DB	0x00,0x00
; 35 *
; 36 *
;--------------------------------------------------------------------
; Read in an SMS (Test Command)
; W:AT+CMGR=?
; Response: OK
ME_Cmd037:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'R','='
			DB	'?',CR
			DB	0x00,0x00
;--------------------------------------------------------------------
; Read in an SMS (Write Command) - parameter needed
; W:AT+CMGR=<index>
ME_Cmd038:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'R','='
			DB	0x00,0x00
;--------------------------------------------------------------------
; Delete the Фlast number redialФ memory (test command)
; W:AT^SDLD=?<CR>
; Response: OK
ME_Cmd039:
			DB	'A','T'
			DB	'^','S'
			DB	'D','L'
			DB	'D','='
			DB	'?',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Delete the Фlast number redialФ memory
; W:AT^SDLD<CR>
; Response: OK/ERROR/+CME ERROR
ME_Cmd040:
			DB	'A','T'
			DB	'^','S'
			DB	'D','L'
			DB	'D',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Delete an SMS in the SMS memory (Test command)
; W:AT+CMGD=?<CR>
; Response: OK
ME_Cmd041:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'D','='
			DB	'?',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Delete an SMS in the SMS memory (Write command)
; W:AT+CMGD=<index>
; Response: OK/ERROR/+CMS ERROR
ME_Cmd042:
			DB	'A','T'
			DB	'+','C'
			DB	'M','G'
			DB	'D','='
			DB	0x00,0x00

;--------------------------------------------------------------------
; Clock (test command)
; W:AT+CCLK=?<CR>
; Response: OK
ME_Cmd043:
			DB	'A','T'
			DB	'+','C'
			DB	'C','L'
			DB	'K','='
			DB	'?',CR
			DB	0x00,0x00

;--------------------------------------------------------------------
; Clock (read command)
; W:AT+CCLK?<CR>
; Response: +CCLK: <time>
; 	OK/ERROR/+CME ERROR
; <time>: string type value; format is "yy/MM/dd,hh:mm:ss",
;  where characters indicate year (two last digits), month, day,
;  hour, minutes; E.g. 6th of May 1994, 22:10:00 hours equals
;  to Д94/05/06,22:10:00"
ME_Cmd044:
			DB	'A','T'
			DB	'+','C'
			DB	'C','L'
			DB	'K','?'
			DB	CR,0x00

;--------------------------------------------------------------------
; Clock (write command) - parameter needed
; W:AT+CCLK=<time>
; Response: OK/ERROR/+CME ERROR
; <time>: see read command
ME_Cmd045:
			DB	'A','T'
			DB	'+','C'
			DB	'C','L'
			DB	'K','='
			DB	0x00,0x00

;--------------------------------------------------------------------
ME_AnswerTable:
_AnswerOK		EQU	0x00
			DW	AnswerOK
_AnswerERROR		EQU	0x01
			DW	AnswerERROR
_AnswerRING		EQU	0x02
			DW	AnswerRING
_AnswerSIEMENS		EQU	0x03
			DW	AnswerSIEMENS
_AnswerC35i		EQU	0x04
			DW	AnswerC35i
_Answer18		EQU	0x05		; 18, 24
			DW	Answer24
_AnswerIncomingCall	EQU	0x06
			DW	IncomingCall
_CallInProgress		EQU	0x07
			DW	CallInProgress
_NetworkReg		EQU	0x08
			DW	NetworkReg
_AnswerCPIN_READY	EQU	0x09
			DW	AnswerCPIN_READY
_AnswerPDU_Mode		EQU	0x0A
			DW	AnswerPDU_Mode
_AnswerCMGS		EQU	0x0B
			DW	AnswerCMGS
_AnswerPrompt		EQU	0x0C
			DW	AnswerPrompt
;--------------------------------------------------------------------
; length first, then data
AnswerOK:
			DB	D'6',CR
			DB	LF,'O'
			DB	'K',CR
			DB	LF,0x00
AnswerERROR:
			DB	D'6',CR
			DB	LF,'E'
			DB	'R','R'
			DB	'O','R'
			DB	CR,LF
AnswerRING:
			DB	D'8',CR
			DB	LF,'R'
			DB	'I','N'
			DB	'G',CR
			DB	LF,0x00
AnswerSIEMENS:
			DB	D'11',CR
			DB	LF,'S'
			DB	'I','E'
			DB	'M','E'
			DB	'N','S'
			DB	CR,LF
AnswerC35i:
#if 1
; C55
			DB	D'7',CR
			DB	LF,'A'
			DB	'5','0'
			DB	CR,LF
			DB	0x00,0x00
#else
; C35i
			DB	D'8',CR
			DB	LF,'C'
			DB	'3','5'
			DB	'i',CR
			DB	LF,0x00
#endif
Answer24:
			DB	D'6',CR
			DB	LF,'2'	;LF,'1'
			DB	'4',CR	;'8',CR
			DB	LF,0x00
IncomingCall:
			DB	D'12',CR
			DB	LF,'+'
			DB	'C','P'
			DB	'A','S'
			DB	':',' '
			DB	'3',CR
			DB	LF,0x00
CallInProgress:
			DB	D'12',CR
			DB	LF,'+'
			DB	'C','P'
			DB	'A','S'
			DB	':',' '
			DB	'4',CR
			DB	LF,0x00
NetworkReg:
			DB	D'28',CR
			DB	LF,'+'
			DB	'C','R'
			DB	'E','G'
			DB	':',' '
			DB	'*',','
			DB	'*','*'
			DB	'"','*'
			DB	'*','*'
			DB	'*','"'
			DB	',','"'
			DB	'*','*'
			DB	'*','*'
			DB	'"',CR
			DB	LF,0x00
; R:<CR><LF>+CPIN: READY<CR><LF>
AnswerCPIN_READY:
			DB	D'16',CR
			DB	LF,'+'
			DB	'C','P'
			DB	'I','N'
			DB	':',' '
			DB	'R','E'
			DB	'A','D'
			DB	'Y',CR
			DB	LF,0x00
AnswerPDU_Mode:
; R:<CR><LF>+CMGF: 0<CR><LF>
			DB	D'12',CR
			DB	LF,'+'
			DB	'C','M'
			DB	'G','F'
			DB	':',' '
			DB	'0',CR
			DB	LF,0x00
AnswerCMGS:
; R:<CR><LF>+CMGS:
			DB	D'8',CR
			DB	LF,'+'
			DB	'C','M'
			DB	'G','S'
			DB	':',0x00

AnswerPrompt:
; R:<CR><LF>'>'
			DB	D'3',CR
			DB	LF,'>'
			DB	0x00,0x00

;--------------------------------------------------------------------
ParseSMS_Init:
			MOVLW	_SMS_ParsePrefix
			MOVWF	SMS_ParseState
			CLRF	SMS_CharOffset
; clear variables
			CLRF	SMS_Index
			CLRF	SMS_Stat
			CLRF	SMS_Alpha
			CLRF	SMS_Length
			RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: 
; out: zero flag is set if SMS is successfully parsed
; except PDU???
ParseSMS:
; keep char
			MOVWF	SMS_TempChar
			RCALL	ParseSMS_Br
; verify results
			MOVLW	_SMS_ParseFinished
			SUBWF	SMS_ParseState,w
			BZ	ParseSMS_01
			MOVLW	_SMS_ParseFinishedAll
			SUBWF	SMS_ParseState,w
			BZ	ParseSMS_01
ParseSMS_NA:
; restore char
			MOVF	SMS_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseSMS_01:
; verify ranges of parameters
; $$$
;		BZ	ParseSMS_RetOk
;		BRA	ParseSMS_NA
ParseSMS_RetOk:
; restore char
			MOVF	SMS_TempChar,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ParseSMS_Br:
			MOVLW	_NumberOfSMS_ProcessStates
			SUBWF	SMS_ParseState,w		; W:=State-nn
;			BTFSC	STATUS,C
			BC	SMS_BranchError		; C=0 if (-)
			MOVF	SMS_ParseState,w
#if _NEXT_CMD_REL==2
			ADDWF	SMS_ParseState,w
#else
	ERROR
#endif
			MOVWF	OffsetL

			MOVLW	LOW SMS_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH SMS_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
SMS_Branch_Table:
_SMS_ParsePrefix	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParsePrefix
_SMS_ParseIndex		EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseIndex
_SMS_ParseStat		EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseStat
_SMS_ParseAlpha		EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseAlpha
_SMS_ParseLength	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseLength
_SMS_ParseFinished	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseFinished
_SMS_ParseFinishedErr	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseFinishedErr
_SMS_ParseFinishedAll	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_ParseFinishedAll
#if 0
_SMS_PDU_ParseSMSC_Len	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_PDU_ParseSMSC_Len
_SMS_PDU_ParseFinishedErr	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_PDU_ParseFinishedErr
_SMS_PDU_ParseFinished	EQU	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_PDU_ParseFinished
_SMS_PDU_ParseFinishedAll	($-SMS_Branch_Table)/_NEXT_CMD_REL
			BRA	SMS_PDU_ParseFinishedAll
#endif
SMS_BranchTableEnd	EQU	$
_NumberOfSMS_ProcessStates	EQU	(SMS_BranchTableEnd-SMS_Branch_Table)/_NEXT_CMD_REL
SMS_BranchError:		
; System error
			MOVLW	_SMS_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SMS_ParsePrefix:
; verify current char
			CALL	GetSMS_Char
			IORLW	0x00
			BZ	SMS_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	SMS_TempChar,w
			BNZ	SMS_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
SMS_ParsePrefixFinOk0:
			INCF	SMS_CharOffset,f
			BRA	SMS_ParsePrefixRet
SMS_ParsePrefixFinErr:
; try to verify as the first
			CLRF	SMS_CharOffset
			CALL	GetSMS_Char
			SUBWF	SMS_TempChar,w
			BZ	SMS_ParsePrefixFinOk0
			BRA	SMS_ParsePrefixRet
SMS_ParsePrefixFinOk:
			MOVLW	_SMS_ParseIndex
			MOVWF	SMS_ParseState
			BRA	SMS_ParseIndex
SMS_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
; in: SMS_CharOffset
; out: W: expected char (depending on SMS_CharOffset)
; <CR><LF>+CMGL:' '
GetSMS_Char:
			MOVF	SMS_CharOffset,w
			SUBLW	_GetSMS_DataLength	; 
			BNC	GetSMS_CharError
			MOVLW	HIGH	ME_GetSMS_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetSMS_CharTable
			ADDWF	SMS_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			RETURN
GetSMS_CharError:
			RETLW	0xFF
;--------------------------------------------------------------------
ME_GetSMS_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'M','G'
			DB	'L',':'
			DB	' ',0x00
_GetSMS_DataLength	EQU	0x09

;--------------------------------------------------------------------
SMS_ParseIndex:
			MOVF	SMS_TempChar,w
			SUBLW	CR
			BZ	SMS_ParseIndexFinAll
			MOVF	SMS_TempChar,w
			SUBLW	','
			BZ	SMS_ParseIndexFin

			MOVFF	SMS_Index,Digit8
			MOVF	SMS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMS_ParseIndexErr
			MOVFF	Digit8,SMS_Index
; continue to parse next char
			BRA	SMS_ParseIndexRet
; all parsing finished
SMS_ParseIndexFinAll:
			MOVLW	_SMS_ParseFinished
			MOVWF	SMS_ParseState
			BRA	SMS_ParseIndexRet
; parsing of current parameter finished
SMS_ParseIndexFin:
			MOVLW	_SMS_ParseStat
			MOVWF	SMS_ParseState
			BRA	SMS_ParseIndexRet
; incorrect parameter value (not decimal digit)
SMS_ParseIndexErr:
			MOVLW	_SMS_ParseFinishedErr
			MOVWF	SMS_ParseState
			BRA	SMS_ParseIndexRet
SMS_ParseIndexRet:
			RETURN
;--------------------------------------------------------------------
SMS_ParseStat:
			MOVF	SMS_TempChar,w
			SUBLW	CR
			BZ	SMS_ParseStatFinAll
			MOVF	SMS_TempChar,w
			SUBLW	','
			BZ	SMS_ParseStatFin

			MOVFF	SMS_Stat,Digit8
			MOVF	SMS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMS_ParseStatErr
			MOVFF	Digit8,SMS_Stat
; continue to parse next char
			BRA	SMS_ParseStatRet
; all parsing finished
SMS_ParseStatFinAll:
			MOVLW	_SMS_ParseFinished
			MOVWF	SMS_ParseState
			BRA	SMS_ParseStatRet
; parsing of current parameter finished
SMS_ParseStatFin:
			MOVLW	_SMS_ParseAlpha
			MOVWF	SMS_ParseState
			BRA	SMS_ParseStatRet
; incorrect parameter value (not decimal digit)
SMS_ParseStatErr:
			MOVLW	_SMS_ParseFinishedErr
			MOVWF	SMS_ParseState
			BRA	SMS_ParseStatRet
SMS_ParseStatRet:
			RETURN
;--------------------------------------------------------------------
SMS_ParseAlpha:
			MOVF	SMS_TempChar,w
			SUBLW	CR
			BZ	SMS_ParseAlphaFinAll
			MOVF	SMS_TempChar,w
			SUBLW	','
			BZ	SMS_ParseAlphaFin

			MOVFF	SMS_Alpha,Digit8
			MOVF	SMS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMS_ParseAlphaErr
			MOVFF	Digit8,SMS_Alpha
; continue to parse next char
			BRA	SMS_ParseAlphaRet
; all parsing finished
SMS_ParseAlphaFinAll:
			MOVLW	_SMS_ParseFinished
			MOVWF	SMS_ParseState
			BRA	SMS_ParseAlphaRet
; parsing of current parameter finished
SMS_ParseAlphaFin:
			MOVLW	_SMS_ParseLength
			MOVWF	SMS_ParseState
			BRA	SMS_ParseAlphaRet
; incorrect parameter value (not decimal digit)
SMS_ParseAlphaErr:
			MOVLW	_SMS_ParseFinishedErr
			MOVWF	SMS_ParseState
			BRA	SMS_ParseAlphaRet
SMS_ParseAlphaRet:
			RETURN
;--------------------------------------------------------------------
SMS_ParseLength:
			MOVF	SMS_TempChar,w
			SUBLW	CR
			BZ	SMS_ParseLengthFinAll
			MOVF	SMS_TempChar,w
			SUBLW	','
			BZ	SMS_ParseLengthFin

			MOVFF	SMS_Length,Digit8
			MOVF	SMS_TempChar,w
			CALL	ParseParamDecimal8
			BZ	SMS_ParseLengthErr
			MOVFF	Digit8,SMS_Length
; continue to parse next char
			BRA	SMS_ParseLengthRet
; all parsing finished
SMS_ParseLengthFinAll:
			MOVLW	_SMS_ParseFinished
			MOVWF	SMS_ParseState
			BRA	SMS_ParseLengthRet
; parsing of current parameter finished
SMS_ParseLengthFin:
			MOVLW	_SMS_ParseFinished	; *
			MOVWF	SMS_ParseState
			BRA	SMS_ParseLengthRet
; incorrect parameter value (not decimal digit)
SMS_ParseLengthErr:
			MOVLW	_SMS_ParseFinishedErr
			MOVWF	SMS_ParseState
			BRA	SMS_ParseLengthRet
SMS_ParseLengthRet:
			RETURN
;--------------------------------------------------------------------
SMS_ParseFinished:
			RETURN
;--------------------------------------------------------------------
SMS_ParseFinishedAll:
			RETURN
;--------------------------------------------------------------------
SMS_ParseFinishedErr:
			RETURN

;--------------------------------------------------------------------
; in: SMS_Length, PDU_BinaryDataBuffer
; out: 
; 	SMS_SenderNumberLength
;	SMS_TypeOfAddressOfSenderNumber
;	SMS_SenderNumber (zero-terminated char)
;	SMS_TP_PID
;	SMS_TP_DCS
;	SMS_TP_UDL
;	SMS_TP_SCTS_YY
;	SMS_TP_SCTS_MM
;	SMS_TP_SCTS_DD
;	SMS_TP_SCTS_HH
;	SMS_TP_SCTS_MIN
;	SMS_TP_SCTS_SS
;	SMS_TP_SCTS_TZ
; out: SMS_MessageData - decoded SMS text (zero-terminated string)
; zero flag is set if error
PDU_Decode:
#if 0
; show PDU length information
		MOVF	SMS_Length,f
		BZ	PDU_DecodeRet	; nothing to decode
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
	MOVLW	'L'
	CALL	QT_SendChar
	MOVLW	':'
	CALL	QT_SendChar
		MOVF	SMS_Length,w
		CALL	DisplayHexValue
		MOVLW	'H'
		CALL	QT_SendChar
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
#endif
; init variables
		CLRF	PDU_Offset
; check first octet of PDU
; TP-Message-Type-Indicator (TP-MTI)
;	bit1	bit0	Message type
;	0	0	SMS-DELIVER (in the direction SC to MS)	
;	0	0	SMS-DELIVER REPORT (in the direction MS to SC)	
;	1	0	SMS-STATUS-REPORT (in the direction SC to MS)		
;	1	0	SMS-COMMAND (in the direction MS to SC)	
;	0	1	SMS-SUBMIT (in the direction MS to SC)	
;	0	1	SMS-SUBMIT-REPORT (in the direction SC to MS)	
;	1	1	Reserved
; TP-More-Messages-to-Send (TP-MMS)
; Bit no 2:
;	0		More messages are waiting for the MS in this SC
;	1		No more messages are waiting for the MS in this SC
		CALL	PDU_DecodeGetCurrentByte
; $$$ do not process first byte of PDU so far

; second byte - Address-Length. Length of the sender number (hex)
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_SenderNumberLength
; Type-of-address of the sender number
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TypeOfAddressOfSenderNumber
; Sender number (if present)
		LFSR	FSR2,SMS_SenderNumber
; check if we have no sender number (length is zero)
		MOVF	SMS_SenderNumberLength,f
		BTFSC	STATUS,Z
		GOTO	PDU_Decode01r

		MOVF	SMS_SenderNumberLength,w
		MOVWF	ByteCounter
PDU_Decode01:
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	TempChar
; process bits 3..0
		ANDLW	0x0F
		CALL	ConvertDigitToChar
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	POSTINC2
		DECF	ByteCounter,f
		BZ	PDU_Decode01r
		SWAPF	TempChar,w
; process bits 7..4
		ANDLW	0x0F
		CALL	ConvertDigitToChar
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	POSTINC2
		DECF	ByteCounter,f
		BZ	PDU_Decode01r
		BRA	PDU_Decode01
PDU_Decode01r:
; zero-terminate string
		CLRF	POSTINC2

; decode TP-PID
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_PID
; $$$ verify TP-PID
; decode TP-DCS
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_DCS
; $$$ verify TP-DCS
; decode timestamp
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_YY
		SWAPF	SMS_TP_SCTS_YY,f

		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_MM
		SWAPF	SMS_TP_SCTS_MM,f

		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_DD
		SWAPF	SMS_TP_SCTS_DD,f

		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_HH
		SWAPF	SMS_TP_SCTS_HH,f

		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_MIN
		SWAPF	SMS_TP_SCTS_MIN,f

		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_SS
		SWAPF	SMS_TP_SCTS_SS,f

		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_SCTS_TZ
		SWAPF	SMS_TP_SCTS_TZ,f

; get user data length (hex)
		CALL	PDU_DecodeGetCurrentByte
		BTFSC	STATUS,Z
		GOTO	PDU_DecodeRetErr
		MOVWF	SMS_TP_UDL
; decode user data
; calculate user data length:
; =SMS_Length-(SMS_SenderNumberLength+1)/2-D'13'
;
		INCF	SMS_SenderNumberLength,w
		RRNCF	WREG,w
		ANDLW	0x7F
		ADDLW	D'13'
		SUBWF	SMS_Length,w
		MOVWF	SMS_UserDataLength

		MOVF	SMS_TP_UDL,w
		MOVWF	PDU_DecUDL_Counter
		LFSR	FSR2,SMS_MessageData
; Decode SMS text by blocks of 7
#if _PDU_BinaryDataBlockLength!=D'7'
	ERROR	"Unsupported value"
#endif
		BCF	Flag,_Exit
PDU_Decode02:
		CALL	PDU_DecodeDataInit

		CALL	PDU_DecodeGetCurrentByte	; 0
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+0
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		CALL	PDU_DecodeGetCurrentByte	; 1
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+1
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		CALL	PDU_DecodeGetCurrentByte	; 2
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+2
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		CALL	PDU_DecodeGetCurrentByte	; 3
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+3
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		CALL	PDU_DecodeGetCurrentByte	; 4
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+4
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		CALL	PDU_DecodeGetCurrentByte	; 5
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+5
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		CALL	PDU_DecodeGetCurrentByte	; 6
		BZ	PDU_DecodeRetErr
		MOVWF	PDU_BinaryDataBlock+6
		DECF	SMS_UserDataLength,f
		BZ	PDU_Decode02fe
		BRA	PDU_Decode02f
PDU_Decode02fe:
		BSF	Flag,_Exit
; 
; process last block of data
PDU_Decode02f:
		CALL	PDU_DecodeData
		MOVF	PDU_CharDataBlock+0,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+1,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+2,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+3,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+4,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+5,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+6,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		MOVF	PDU_CharDataBlock+7,w
		MOVWF	POSTINC2
		DECF	PDU_DecUDL_Counter,f
		BZ	PDU_Decode02r
		BTFSS	Flag,_Exit
		BRA	PDU_Decode02
PDU_Decode02r:
; zero-terminate string
		CLRF	POSTINC2
		BRA	PDU_DecodeRet
PDU_DecodeRetErr:
			BSF	STATUS,Z
			RETLW	0x00
PDU_DecodeRet:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; mod: FSR1
; in/out: PDU_Offset++, SMS_Length
; out: W: byte
; out: zero flag is set if PDU_Offset>SMS_Length
PDU_DecodeGetCurrentByte:
; verify range
			MOVF	PDU_Offset,w
			SUBWF	SMS_Length,w
			BTFSS	STATUS,C
			GOTO	PDU_DecodeGetCurrentByteRetZ	; PDU_Offset>SMS_Length
; set pointer to data area
		LFSR	FSR1,PDU_BinaryDataBuffer
; add offset
			MOVF	PDU_Offset,w
			ADDWF	FSR1L,f
			BTFSC	STATUS,C
			INCF	FSR1H,f
			MOVF	INDF1,w
; ++
			INCF	PDU_Offset,f
; return success
			BCF	STATUS,Z
			RETURN
PDU_DecodeGetCurrentByteRetZ:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
PDU_DecodeDataInit:
			CLRF	PDU_BinaryDataBlock+0
			CLRF	PDU_BinaryDataBlock+1
			CLRF	PDU_BinaryDataBlock+2
			CLRF	PDU_BinaryDataBlock+3
			CLRF	PDU_BinaryDataBlock+4
			CLRF	PDU_BinaryDataBlock+5
			CLRF	PDU_BinaryDataBlock+6
			RETURN
;--------------------------------------------------------------------
; in: PDU_BinaryDataBlock - Buffer of 7 bytes (x8 bits)
; out: PDU_CharDataBlock (8 chars of 7-bit each)
;-	eight characters in seven octets:
;-	bits number:	
;	7	6	5	4	3	2	1	0
;	2g	1a	1b	1c	1d	1e	1f	1g
;	3f	3g	2a	2b	2c	2d	2e	2f
;	4e	4f	4g	3a	3b	3c	3d	3e
;	5d	5e	5f	5g	4a	4b	4c	4d
;	6c	6d	6e	6f	6g	5a	5b	5c
;	7b	7c	7d	7e	7f	7g	6a	6b
;	8a	8b	8c	8d	8e	8f	8g	7a
PDU_DecodeData:
; Keep FSR2
			MOVFF	FSR2H,PDU_DecKeepFSR2H
			MOVFF	FSR2L,PDU_DecKeepFSR2L

			LFSR	FSR2,PDU_CharDataBlock+0
			MOVLW	_PDU_CharDataBlockLength
			MOVWF	ByteCounter
PDU_DecodeData01:
			MOVF	PDU_BinaryDataBlock+0,w
			ANDLW	0x7F
			MOVWF	POSTINC2
			RCALL	ShiftPDU_Data
			DECFSZ	ByteCounter,f
			BRA	PDU_DecodeData01
; restore FSR2
			MOVFF	PDU_DecKeepFSR2H,FSR2H
			MOVFF	PDU_DecKeepFSR2L,FSR2L
			RETURN

;--------------------------------------------------------------------
; shift PDU buffer 7 times to get next char (7 bits in PDU_Buffer+0)
ShiftPDU_Data:
			MOVLW	_PDU_BinaryDataBlockLength
			MOVWF	temp
ShiftPDU_Data01:
			BCF	STATUS,C
			RRCF	PDU_BinaryDataBlock+6,f
			RRCF	PDU_BinaryDataBlock+5,f
			RRCF	PDU_BinaryDataBlock+4,f
			RRCF	PDU_BinaryDataBlock+3,f
			RRCF	PDU_BinaryDataBlock+2,f
			RRCF	PDU_BinaryDataBlock+1,f
			RRCF	PDU_BinaryDataBlock+0,f
			DECFSZ	temp,f
			BRA	ShiftPDU_Data01
			RETURN

;--------------------------------------------------------------------
; in: PDU_CharDataBlock (8 chars of 7-bit each)
; out: PDU_BinaryDataBlock - Buffer of 7 bytes (x8 bits)
;-	eight characters in seven octets:
;-	bits number:	
;	7	6	5	4	3	2	1	0
;	2g	1a	1b	1c	1d	1e	1f	1g
;	3f	3g	2a	2b	2c	2d	2e	2f
;	4e	4f	4g	3a	3b	3c	3d	3e
;	5d	5e	5f	5g	4a	4b	4c	4d
;	6c	6d	6e	6f	6g	5a	5b	5c
;	7b	7c	7d	7e	7f	7g	6a	6b
;	8a	8b	8c	8d	8e	8f	8g	7a
PDU_EncodeData:
			CLRF	PDU_BinaryDataBlock+0
			CLRF	PDU_BinaryDataBlock+1
			CLRF	PDU_BinaryDataBlock+2
			CLRF	PDU_BinaryDataBlock+3
			CLRF	PDU_BinaryDataBlock+4
			CLRF	PDU_BinaryDataBlock+5
			CLRF	PDU_BinaryDataBlock+6
; Keep FSR2
			MOVFF	FSR2H,PDU_DecKeepFSR2H
			MOVFF	FSR2L,PDU_DecKeepFSR2L

			LFSR	FSR2,PDU_CharDataBlock+0
			MOVLW	0x08
			MOVWF	ByteCounter
PDU_EncodeData01:
			RCALL	ShiftPDU_Data

			RLCF	POSTINC2,w
			ANDLW	0xFE			; allow only 7-bit chars
			IORWF	PDU_BinaryDataBlock+6,f

			DECFSZ	ByteCounter,f
			BRA	PDU_EncodeData01
; restore FSR2
			MOVFF	PDU_DecKeepFSR2H,FSR2H
			MOVFF	PDU_DecKeepFSR2L,FSR2L
			RETURN

;--------------------------------------------------------------------
; Binary to BCD converter
; in: BinH, BinL
; out: bcd1, bcd2, bcd3 (MSB to LSB)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
Bin2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			GOTO	BIN2BCD_Start
adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlcf BinL,f
			rlcf BinH,f
			rlcf bcd3,f
			rlcf bcd2,f
			rlcf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1,bcd2,bcd3
#if 0
			MOVF	bcd1,f
			BTFSS	STATUS,Z
			GOTO	DisplayTT_03
			MOVF	bcd2,f
			BTFSS	STATUS,Z
			GOTO	DisplayTT_02
			GOTO	DisplayTT_01
DisplayTT_03:
			MOVF	bcd1,w
			CALL	DisplayHexValue
DisplayTT_02:
			MOVF	bcd2,w
			CALL	DisplayHexValue
DisplayTT_01:
			MOVF	bcd3,w
			GOTO	DisplayHexValue
#endif
			RETURN
;--------------------------------------------------------------------
; in: SMS_MessageData (zero-terminated string)
; sends AT+CMGS=len<CR> (14+text_length)
; len=length in hex pairs after SMSC PDU header (calculated)
; out: SMS_Length: Text length
SendSMS_Command:
; calculate SMS text length
			CLRF	SMS_Length
			LFSR	FSR1,SMS_MessageData
SendSMS_Command01:
			MOVF	POSTINC1,f
			BZ	SendSMS_Command02
			INCF	SMS_Length,f
			BZ	SendSMS_CommandErr
			BRA	SendSMS_Command01
SendSMS_Command02:
; check string length
			MOVF	SMS_Length,f
			BZ	SendSMS_CommandErr	; nothing to send
;< send command 'AT+CMGS='
			MOVLW	D'24'
			CALL	SendCommandToME
			BZ	SendSMS_CommandErr

; calculate length of PDU user data
; considering 8 chars packed to 7 bytes

; calculate number of 7-byte blocks to encode SMS text
; Len/8+1
		MOVF	SMS_Length,w
		RRCF	WREG,w
		RRCF	WREG,w
		RRCF	WREG,w
		ANDLW	0x1F
		INCF	WREG,w
		MOVWF	temp
; *7
		ADDWF	temp,w	; *2
		ADDWF	WREG,w	; *4
		ADDWF	temp,w	
		ADDWF	temp,w
		ADDWF	temp,w
; now we have number of bytes to encode SMS text (rounded by 7-byte block size)

; length in bytes for TP-
;#if	TP_VALIDITY_USED
;		ADDLW	D'8'
;#else
		ADDLW	D'7'
;#endif
		MOVWF	temp

		MOVFF	WREG,CMGS_MessageLength
; add length of DA (DestinationNimber) in bytes (not digits)
; (n+1)/2
		CALL	CalculateReportNumberLength
			BZ	SendSMS_CommandErr
		INCF	WREG,W
		RRCF	WREG,W
		ANDLW	0x7F
		MOVWF	temp

		MOVFF	CMGS_MessageLength,WREG
		ADDWF	temp,w
		MOVFF	WREG,CMGS_MessageLength

		MOVWF	BinL

		CLRF	BinH
		CALL	Bin2BCD

		MOVF	bcd2,w
		ANDLW	0x0F
		BZ	SendSMS_Command03a
			CALL	ConvertDigitToChar
			BZ	SendSMS_CommandErr
			RCALL	SendSMS_CommandAdd
			BZ	SendSMS_CommandErr
SendSMS_Command03a:
		SWAPF	bcd3,w
		ANDLW	0x0F
		BZ	SendSMS_Command03b
			CALL	ConvertDigitToChar
			BZ	SendSMS_CommandErr
			RCALL	SendSMS_CommandAdd
			BZ	SendSMS_CommandErr
SendSMS_Command03b:
		MOVF	bcd3,w
		ANDLW	0x0F
			CALL	ConvertDigitToChar
			BZ	SendSMS_CommandErr
			RCALL	SendSMS_CommandAdd
			BZ	SendSMS_CommandErr

			MOVLW	CR
			RCALL	SendSMS_CommandAdd
			BZ	SendSMS_CommandErr
			BCF	STATUS,Z
			RETLW	0xFF
SendSMS_CommandErr:
			BSF	STATUS,Z
			RETLW	0x00
SendSMS_CommandAdd:
			CALL	AddByteToTX_Queue
			RETURN

;--------------------------------------------------------------------
; out: W: length in chars
CalculateReportNumberLength:
; Read Report Number from EEPROM
				MOVLW	HIGH	_EEe_ReportNumber
				MOVFF	WREG,EE_AddressH
				MOVLW	LOW	_EEe_ReportNumber
				MOVFF	WREG,EE_AddressL

				MOVLW	0x00
				MOVFF	WREG,ReportNumberLength
CalculateReportNumberLength01:
				CALL	ExtEE_Read
				IORLW	0x00
				BZ	CalculateReportNumberLengthFin
				CALL	IncEE_Address
				MOVFF	ReportNumberLength,WREG
				INCF	WREG,W
				MOVFF	WREG,ReportNumberLength
				BRA	CalculateReportNumberLength01
CalculateReportNumberLengthFin:
				MOVFF	ReportNumberLength,WREG
				IORLW	0x00
				RETURN
;--------------------------------------------------------------------
; out: zero flag is set if error
; sends [SC],DA,TP-PID,TP-DCS,TP-Validity
SendSMS_Header:
; $$$ need corrections
#if 1
; optional field - SERVICE CENTER NUMBER
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BTFSC	STATUS,Z
			BRA	SendSMS_HeaderErr	; BZ
			MOVLW	'7'
			RCALL	SendSMS_HeaderAdd
			BTFSC	STATUS,Z
			BRA	SendSMS_HeaderErr	; BZ
; SMSC number format
			MOVLW	'9'
			RCALL	SendSMS_HeaderAdd
			BTFSC	STATUS,Z
			BRA	SendSMS_HeaderErr	; BZ
			MOVLW	'1'
			RCALL	SendSMS_HeaderAdd
			BTFSC	STATUS,Z
			BRA	SendSMS_HeaderErr
; Service center number
#if 1
; Read Service center number from EEPROM
			MOVLW	HIGH	_EEe_ServiceCenterNumber
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ServiceCenterNumber
			MOVFF	WREG,EE_AddressL
SendSMS_Hdr00s:
			CALL	ExtEE_Read
			MOVFF	WREG,CharTemp1
			CALL	IncEE_Address
			CALL	ExtEE_Read
			MOVFF	WREG,CharTemp2
			CALL	IncEE_Address

			MOVFF	CharTemp1,WREG
			IORLW	0x00
			BZ	SendSMS_Hdr01s
			MOVFF	CharTemp2,WREG
			IORLW	0x00
			BNZ	SendSMS_Hdr02s
			MOVLW	'F'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVFF	CharTemp1,WREG
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			BRA	SendSMS_Hdr01s
SendSMS_Hdr02s:
			MOVFF	CharTemp2,WREG
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVFF	CharTemp1,WREG
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			BRA	SendSMS_Hdr00s
; finished
SendSMS_Hdr01s:
#else
			MOVLW	'3'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'7'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'3'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'3'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'9'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'7'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'7'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'F'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
#endif
#else
; if no SC number used then send "00" (zero-length)
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
#endif

; TP-MTI (TP-Message-Type-Indicator)
; bits 1,0={10} - SMS-COMMAND (in the direction MS to SC)
; TP-RD (TP-Reject-Duplicates)
; bit 2={1} - Parameter indicating whether or not the SC shall accept an SMS-SUBMIT 
; for an SM still held in the SC which has the sam TP-MR and the same TP-DA as a previously submitted SM from the same OA
; TP-VPF (TP-Validity-Period-Format)
; bit 4,3={00} (00)=TP-VP field not present
; bit 5={0} (0)=A status report is not requested
; bit 6={0} (0)=The TP-UD field contains only the short message
; bit 7={0} (0)=TP-Reply-Path parameter is not set in this SMS-SUBMIT/DELIVER
#define 		TP_VALIDITY_USED 	0

; 0x05 - ME answers "ERROR" - no idea why :(
; looks like needs to request status report
			MOVLW	'2'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'5'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
; message reference (auto-select)
; (?) not clear which is auto-select
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr

			CALL	CalculateReportNumberLength
; length of destination number
			MOVFF	ReportNumberLength,WREG
			SWAPF	WREG,W
			ANDLW	0x0F
			CALL	ConvertHexToChar
			BZ	SendSMS_HeaderErr	; should never happen
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVFF	ReportNumberLength,WREG
			ANDLW	0x0F
			CALL	ConvertHexToChar
			BZ	SendSMS_HeaderErr	; should never happen
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
; number format
			MOVLW	'9'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'1'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
; TP-DA
#if 1
; Destination number
; Read Report Number from EEPROM
			MOVLW	_EEe_ReportNumber
			MOVFF	WREG,EE_AddressL
SendSMS_Hdr00:
			CALL	ExtEE_Read
			MOVFF	WREG,CharTemp1
			CALL	IncEE_Address
			CALL	ExtEE_Read
			MOVFF	WREG,CharTemp2
			CALL	IncEE_Address

			MOVFF	CharTemp1,WREG
			IORLW	0x00
			BZ	SendSMS_Hdr01
			MOVFF	CharTemp2,WREG
			IORLW	0x00
			BNZ	SendSMS_Hdr02
			MOVLW	'F'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVFF	CharTemp1,WREG
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			BRA	SendSMS_Hdr01
SendSMS_Hdr02:
			MOVFF	CharTemp2,WREG
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVFF	CharTemp1,WREG
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			BRA	SendSMS_Hdr00
; finished
SendSMS_Hdr01:
#else
; set Report number manually
			MOVLW	'3'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'7'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'3'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'3'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'5'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'5'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'8'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'5'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'6'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'5'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'F'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'4'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
#endif
; TP-PID (TP-Protocol-Identifier)
; 000xxxxx = SME-to-SME protocol
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
; TP-DCS
; The special case of bits 7..0 being 0000 0000 indicates the Default Alphabet as in Phase 2
; (as described in 0338-700.doc)
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
#if TP_VALIDITY_USED
; TP-Validity Period
			MOVLW	'0'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
			MOVLW	'F'
			RCALL	SendSMS_HeaderAdd
			BZ	SendSMS_HeaderErr
#endif
SendSMS_HeaderOk:
			BCF	STATUS,Z
			RETURN
SendSMS_HeaderErr:
			BSF	STATUS,Z
			RETURN
SendSMS_HeaderAdd:
			CALL	AddByteToTX_Queue
			RETURN

;--------------------------------------------------------------------
; Sends TP-UDL, USER data (PDU mode), ^Z
; in: SMS_MessageData (zero-terminated string)
; in: SMS_Length
; mod: FSR0, FSR1, HexValue
; out: zero flag is set if error
SendSMS_UserData:
;< send user data
; UDL (in septets)
		MOVF	SMS_Length,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr

			BCF	ME_Flags,_Exit
			LFSR	FSR1,SMS_MessageData
SendSMS_UserData00:
			LFSR	FSR0,PDU_CharDataBlock
			MOVLW	0x08
			MOVWF	ByteCounter
SendSMS_UserData01:
			MOVF	POSTINC1,w
			MOVWF	POSTINC0
			BZ	SendSMS_UserData01fin
			DECF	ByteCounter,f
			BNZ	SendSMS_UserData01
; filled one block of chars
SendSMS_UserData01c:
		CALL	PDU_EncodeData
; 0
		MOVF	PDU_BinaryDataBlock+0x00,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr
; 1
		MOVF	PDU_BinaryDataBlock+0x01,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr
; 2
		MOVF	PDU_BinaryDataBlock+0x02,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr
; 3
		MOVF	PDU_BinaryDataBlock+0x03,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr
; 4
		MOVF	PDU_BinaryDataBlock+0x04,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr
; 5
		MOVF	PDU_BinaryDataBlock+0x05,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr
; 6
		MOVF	PDU_BinaryDataBlock+0x06,w
		CALL	SendSMS_UserDataByte
		BZ	SendSMS_UserDataErr

; continue to send next data block
			BTFSS	ME_Flags,_Exit
			BRA	SendSMS_UserData00

			MOVLW	0x1A	; ^Z
			RCALL	SendSMS_UserDataAdd
			BZ	SendSMS_UserDataErr
;> user data fin
			BCF	STATUS,Z
			RETLW	0xFF
SendSMS_UserDataErr:
			BSF	STATUS,Z
			RETLW	0x00
; fill remaining positions with zeroes
SendSMS_UserData01fin:
			CLRF	POSTINC0
			DECF	ByteCounter,f
			BNZ	SendSMS_UserData01fin
; set flag
			BSF	ME_Flags,_Exit
; encode and send final data block
			BRA	SendSMS_UserData01c
;--------------------------------------------------------------------
; sends byte as chars (hex)
SendSMS_UserDataByte:
		MOVWF	HexValue
		SWAPF	HexValue,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	SendSMS_UserDataByteErr
		CALL	SendSMS_UserDataAdd

		BZ	SendSMS_UserDataByteErr
		MOVF	HexValue,w
		ANDLW	0x0F
		CALL	ConvertHexToChar
		BZ	SendSMS_UserDataByteErr
		CALL	SendSMS_UserDataAdd
		BZ	SendSMS_UserDataByteErr
			BCF	STATUS,Z
			RETLW	0xFF
SendSMS_UserDataByteErr:
			BSF	STATUS,Z
			RETLW	0x00

SendSMS_UserDataAdd:
			GOTO	AddByteToTX_Queue
;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
			MOVWF	temp
			MOVLW	'a'
			SUBWF	temp,w
			BNC	ToUpperErr
			MOVLW	'z'+1
			SUBWF	temp,w
			BC	ToUpperErr
			MOVLW	'a'-'A'
			SUBWF	temp,w
			RETURN
ToUpperErr:
			MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
			BCF	INTCON,GIEH	; DisableInterrupts
; disable all tasks
			CALL	PWM_LevelInit	; turn off battery charger
			CALL	UserLEDon
			CALL	BatteryLEDoff
			CALL	ME_LEDoff
; Display welcome message
			MOVLW	HIGH	TerminalStartMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalStartMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
TerminalActivityDetected00:
; Display prompt
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
; enter user text to buffer
			LFSR	FSR2,TerminalTextBuffer
TerminalActivityDetected01:
;			CALL	T_GetChar
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinT
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinESC
			MOVF	TempChar,w
			SUBLW	CR
			BZ	TerminalActivityDetectedFinCR
			MOVF	TempChar,w
			SUBLW	BS
			BZ	TerminalActivityDetectedBS
			MOVF	TempChar,w
			CALL	VerifyChar
			BNZ	TerminalActivityDetected01

			CALL	T_SendChar
; place current char to buffer
			MOVF	TempChar,w
			MOVWF	POSTINC2
; verify range
		MOVLW	HIGH	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR2H,w
		BNZ	TerminalActivityDetected02
		MOVLW	LOW	(TerminalTextBuffer+_TerminalTextBufferLength)
		SUBWF	FSR2L,w
TerminalActivityDetected02:
		BNC	TerminalActivityDetected02a
; buffer overflow (>=max)
		MOVF	POSTDEC2,w
		CLRF	POSTINC2
		MOVF	POSTDEC2,w

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetected02a:
		
			BRA	TerminalActivityDetected01
TerminalActivityDetectedBS:
; verify range
		MOVLW	HIGH	(TerminalTextBuffer+0x00)
		SUBWF	FSR2H,w
		BNZ	TerminalActivityDetectedBS1
		MOVLW	LOW	(TerminalTextBuffer+0x00)
		SUBWF	FSR2L,w
		BZ	TerminalActivityDetectedBS2		; first position - do nothing
TerminalActivityDetectedBS1:
		MOVF	POSTDEC2,w

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetectedBS2:
			BRA	TerminalActivityDetected01
			
TerminalActivityDetectedFinCR:
			CLRF	POSTINC2
; display string number
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar

			LFSR	FSR2,TerminalTextBuffer
			CALL	GetCommandNumber
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BNZ	TAD_001
; unrecognized command
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
			BRA	TerminalActivityDetectedFin
; valid command detected
TAD_001:
			MOVLW	_HelpNum
			SUBWF	temp,w
			BNZ	TAD_002
; show help
			BRA	TAD_003a
TAD_002:
			MOVLW	_QuestionNum
			SUBWF	temp,w
			BNZ	TAD_003
; show help
TAD_003a:
			MOVLW	HIGH	HelpCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	HelpCommandMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
			BRA	TerminalActivityDetectedFin
TAD_003:
			MOVLW	_VerNum
			SUBWF	temp,w
			BNZ	TAD_004
; show version
			CALL	DisplayCRLF
			MOVLW	VERSION_STRING01
			CALL	T_SendChar
			MOVLW	VERSION_STRING02
			CALL	T_SendChar
			MOVLW	VERSION_STRING03
			CALL	T_SendChar
			MOVLW	VERSION_STRING04
			CALL	T_SendChar
			MOVLW	VERSION_STRING05
			CALL	T_SendChar
			MOVLW	VERSION_STRING06
			CALL	T_SendChar
			MOVLW	VERSION_STRING07
			CALL	T_SendChar
			CALL	DisplayCRLF
			BRA	TerminalActivityDetectedFin
TAD_004:
			MOVLW	_SetNum
			SUBWF	temp,w
			BNZ	TAD_005
; 'set' command
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter (' ')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	' '
		BNZ	TAD004a
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BZ	TAD004b
; parameter name successfully recognized
; 'set' command
#if 1
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter ('=')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	'='
		BNZ	TAD004c
; parse parameter value and write to EEPROM if success
;	MOVF	temp,w
;	CALL	DisplayHexValueT
		CALL	ParseTermParam
		BZ	TAD004d
#endif
;	MOVFF	EE_Address,WREG
;	CALL	DisplayHexValueT
;	MOVFF	ParameterType,WREG
;	CALL	DisplayHexValueT
			CALL	PrintOkMessage
			GOTO	TerminalActivityDetectedFin
TAD004d:	; error parsing command parameter name
TAD004c:	; '=' symbol expected
TAD004a:	; space symbol expected
TAD004b:	; unrecognized parameter
			CALL	PrintErrorMessage
			GOTO	TerminalActivityDetectedFin
TAD_005:
			MOVLW	_ShowNum
			SUBWF	temp,w
			BNZ	TAD_006
; 'show' command
;	update pointer to beginning address of the parameter
		MOVFF	StringAddressH,FSR2H
		MOVFF	StringAddressL,FSR2L
; check if we have valid delimeter (' ')
		MOVF	POSTDEC2,w
		MOVF	POSTINC2,w
		SUBLW	' '
		BNZ	TAD005a
			CALL	GetParameterProperties
			MOVWF	temp
			MOVLW	0xFF
			SUBWF	temp,w
			BZ	TAD005b
; parameter name successfully recognized
			MOVF	temp,w
			CALL	PrintParameterProperties

			GOTO	TerminalActivityDetectedFin
TAD005a:	; ' ' expected
TAD005b:	; error parsing command parameter name
			CALL	PrintErrorMessage
			GOTO	TerminalActivityDetectedFin
TAD_006:
			MOVLW	_ClearEEPROM
			SUBWF	temp,w
			BNZ	TAD_007
;
			RCALL	EraseExtEEPROM
			GOTO	TerminalActivityDetectedFin
TAD_007:
;	MOVLW	'U'
TerminalActivityDetectedFin:
;			CALL	DisplayHexValueT
			CALL	DisplayCRLF
			BRA	TerminalActivityDetected00
TerminalActivityDetectedFinT:
; Display timeout message
			MOVLW	HIGH	TerminalTimeoutMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalTimeoutMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
TerminalActivityDetectedFinESC:
;			RESET
			GOTO	Start		; 'reboot'
;--------------------------------------------------------------------
DisplayCRLF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	CR
			GOTO	T_SendChar

;--------------------------------------------------------------------
#INCLUDE	"ee_param.asm"

;--------------------------------------------------------------------
#INCLUDE	"ee24cxx.asm"
;--------------------------------------------------------------------
EraseExtEEPROM:
#if EEPROM_24LC16
			MOVLB	(EE_AddressL>>8)
			CLRF	EE_AddressH
			CLRF	EE_AddressL
			MOVLB	0x00
EraseExtEEPROM_01:
			CLRWDT
			MOVLW	0xFF
			CALL	ExtEE_Write
			BNZ	EraseExtEEPROM_Err
			CALL	IncEE_Address

			MOVLW	LOW	(_EE_MaxAddress+1)
			MOVLB	(EE_AddressL>>8)
			SUBWF	EE_AddressL,w
			MOVLB	0x00
			BNZ	EraseExtEEPROM_02
			MOVLW	HIGH	(_EE_MaxAddress+1)
			MOVLB	(EE_AddressL>>8)
			SUBWF	EE_AddressH,w
			MOVLB	0x00
			BZ	EraseExtEEPROM_03
		MOVLW	'.'
		CALL	T_SendChar
			BRA	EraseExtEEPROM_01
EraseExtEEPROM_02:
			BRA	EraseExtEEPROM_01
#else
	ERROR	"Not supported EEPROM"
#endif
EraseExtEEPROM_03:
			BRA	EraseExtEEPROM_Fin
EraseExtEEPROM_Err:
			MOVLW	_ExtEEPROM_EraseError
			CALL	CriticalErrorNQT
;			BRA	EraseExtEEPROM_Fin
EraseExtEEPROM_Fin:
			RETURN
;--------------------------------------------------------------------
; Print 'OK' message on terminal
PrintOkMessage:
			MOVLW	HIGH	TerminalOkMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalOkMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
			RETURN

;--------------------------------------------------------------------
; Print 'Error' message on terminal
PrintErrorMessage:
			MOVLW	HIGH	TerminalErrorMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalErrorMessage
			MOVWF	TBLPTRL
			CALL	DisplayMessage
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
			MOVWF	temp
			MOVLW	' '
			SUBWF	temp,w
			BNC	VerifyCharErr
			MOVLW	0x7F
			SUBWF	temp,w
			BC	VerifyCharErr
VerifyCharOk:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
VerifyCharErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
DisplayMessage:
DisplayMessage01:
			CLRWDT
			TBLRD	*+
			MOVF	TABLAT,w
			BZ	DisplayMessageRet
			CLRWDT
			CALL	T_SendChar
			BRA	DisplayMessage01
DisplayMessageRet:
			RETURN

;--------------------------------------------------------------------
#include		"rs232sw.asm"

;--------------------------------------------------------------------
WarmPowerupMessage:
			DB	CR,LF
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'o','n'
			DB	' ','('
			DB	'r','e'
			DB	's','e'
			DB	't',')'
			DB	CR,LF
			DB	0x00,0x00
;--------------------------------------------------------------------
ColdPowerupMessage:
			DB	CR,LF
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'O','N'
			DB	CR,LF
			DB	0x00,0x00
;--------------------------------------------------------------------
TerminalStartMessage:
			DB	CR,LF
			DB	'>',' '
			DB	'S','M'
			DB	'G','U'
			DB	'A','R'
			DB	'D',' '
			DB	'C','o'
			DB	'n','f'
			DB	'i','g'
			DB	'u','r'
			DB	'a','t'
			DB	'i','o'
			DB	'n',' '
			DB	'm','e'
			DB	'n','u'
			DB	' ','<'
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
TerminalTimeoutMessage:
			DB	CR,LF
			DB	' ','I'
			DB	'n','a'
			DB	'c','t'
			DB	'i','v'
			DB	'i','t'
			DB	'y',' '
			DB	't','i'
			DB	'm','e'
			DB	'o','u'
			DB	't',' '
			DB	'-',' '
			DB	'r','e'
			DB	'b','o'
			DB	'o','t'
			DB	' ',CR
			DB	LF,0x00

;--------------------------------------------------------------------
TerminalOkMessage:
			DB	CR,LF
			DB	'O','k'
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
TerminalErrorMessage:
			DB	CR,LF
			DB	'E','r'
			DB	'r','o'
			DB	'r',CR
			DB	LF,0x00

;--------------------------------------------------------------------
; in: FSR2: string address (delimeter is ' ' or CR, or 0x00)
; out: W: string number (position number from program memory table DeviceCommandsTable)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; mod: StringNumber
GetCommandNumber:
; Keep FSR2
			MOVFF	FSR2H,GPN_KeepFSR2H
			MOVFF	FSR2L,GPN_KeepFSR2L

			CLRF	StringNumber
GetCommandNumberNext00:
			MOVLW	HIGH	DeviceCommandsTable
			MOVWF	TBLPTRH
			MOVLW	LOW	DeviceCommandsTable
			MOVWF	TBLPTRL
; *2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; verify if end of table
			MOVF	StringAddressL,w
			IORWF	StringAddressH,w
			BZ	GetCommandNumberRetNone
; test - get table data
GetCommandNumberNext00a:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			CALL	ToUpper
			MOVWF	TempChar	; char from table
			MOVF	POSTINC2,w
			CALL	ToUpper
;@@@
			MOVWF	temp
			MOVF	temp,w
			BZ	GetCommandNumberRetOkP	; end of typed string
			MOVLW	' '
			SUBWF	temp,w
			BZ	GetCommandNumberRetOkP	; end of typed string
			MOVLW	CR
			SUBWF	temp,w
			BZ	GetCommandNumberRetOkP	; end of typed string
			MOVF	temp,w
			BRA	GetCommandNumberNext00b
GetCommandNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
			MOVF	TempChar,f
			BZ	GetCommandNumberRetOk
			GOTO	GetCommandNumberRetNone
GetCommandNumberNext00b:
;@@@
			CPFSEQ	TempChar
			BRA	GetCommandNumberNext01
; current char verified ok
; continue to verify next char
			BRA	GetCommandNumberNext00a
; current string not verified, try next
GetCommandNumberNext01:
			INCF	StringNumber,f
			BZ	GetCommandNumberRetNone	; overflow
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L
			BRA	GetCommandNumberNext00	; next string
GetCommandNumberRetNone:
; set current pointer position
			MOVLW	0xFF
			MOVWF	StringNumber
			BRA	GetCommandNumberRetOk
GetCommandNumberRetOk:
; set current pointer position
			MOVFF	FSR2H,StringAddressH
			MOVFF	FSR2L,StringAddressL
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L

			MOVF	StringNumber,w
			RETURN
;--------------------------------------------------------------------
; Device terminal commands
#define SIZEOF_WORD	2
DeviceCommandsTable:
_ShowNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Show
_SetNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Set
_VerNum			EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Ver
_HelpNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Help
_ClearEEPROM		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_ClearEEPROMtxt
_QuestionNum		EQU	($-DeviceCommandsTable)/SIZEOF_WORD
			DW	_Question
; End of table
			DW	0x0000

;--------------------------------------------------------------------
_Show:
			DB	's','h'
			DB	'o','w'
			DB	0x00,0x00
;--------------------------------------------------------------------
_Set:
			DB	's','e'
			DB	't',0x00
;--------------------------------------------------------------------
_Ver:
			DB	'v','e'
			DB	'r',0x00

;--------------------------------------------------------------------
_Help:
			DB	'h','e'
			DB	'l','p'
			DB	0x00,0x00

;--------------------------------------------------------------------
_ClearEEPROMtxt:
			DB	'C','l'
			DB	'e','a'
			DB	'r','E'
			DB	'E','P'
			DB	'R','O'
			DB	'M',0x00

;--------------------------------------------------------------------
_Question:
			DB	'?',0x00

;--------------------------------------------------------------------
; in: FSR2: string address
; out: W: string number (position number from program memory table)
; or 0xFF if not found
; out: StringAddressH, StringAddressL
; out: EE_AddressH, EE_AddressL, ParameterType (if string found)
; mod: StringNumber
GetParameterProperties:
; Keep FSR2
			MOVFF	FSR2H,GPN_KeepFSR2H
			MOVFF	FSR2L,GPN_KeepFSR2L

			CLRF	StringNumber
GetParameterNumberNext00:
			MOVLW	HIGH	DeviceConfigParamTable
			MOVWF	TBLPTRH
			MOVLW	LOW	DeviceConfigParamTable
			MOVWF	TBLPTRL
; +2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
; +2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
; +2 (ME_CMD_TableSize)
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	StringNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH

; get EEPROM address
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,EE_AddressL	; EE_AddressL
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,EE_AddressH	; EE_AddressH

; get parameter type
		TBLRD	*+		; get low byte of address from program memory
		MOVFF	TABLAT,ParameterType
;		TBLRD	*+		; get low byte of address from program memory
;
; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; verify if end of table
			MOVF	StringAddressL,w
			IORWF	StringAddressH,w
			BZ	GetParameterNumberRetNone
; test - get table data
GetParameterNumberNext00a:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			CALL	ToUpper
			MOVWF	TempChar	; char from table
			MOVF	POSTINC2,w
			CALL	ToUpper
; @@@
			MOVWF	temp
			MOVF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVLW	'='
			SUBWF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVLW	' '
			SUBWF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVLW	CR
			SUBWF	temp,w
			BZ	GetParameterNumberRetOkP	; end of typed string
			MOVF	temp,w
			BRA	GetParameterNumberNext00b
GetParameterNumberRetOkP:
; end of typed string should correspond to termination (0x00) of string in program memory
			MOVF	TempChar,f
			BZ	GetParameterNumberRetOk
			GOTO	GetParameterNumberRetNone
GetParameterNumberNext00b:
; @@@
			CPFSEQ	TempChar
			BRA	GetParameterNumberNext01
; current char verified ok
			MOVF	TempChar,f
			BZ	GetParameterNumberRetOk
; continue to verify next char
			BRA	GetParameterNumberNext00a
; current string not verified, try next
GetParameterNumberNext01:
			INCF	StringNumber,f
			BZ	GetParameterNumberRetNone	; overflow
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L

			BRA	GetParameterNumberNext00	; next string
GetParameterNumberRetNone:
			MOVLW	0xFF
			MOVWF	StringNumber
			BRA	GetParameterNumberRetOk
GetParameterNumberRetOk:
; set current pointer position
			MOVFF	FSR2H,StringAddressH
			MOVFF	FSR2L,StringAddressL
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L

			MOVF	StringNumber,w
			RETURN
#if 0
; get next string number (if wildcards used)
GetParameterNumberNext:
			RETURN
#endif

;--------------------------------------------------------------------
; in: w='0'..'9', 'A'..'F' (valid range)
; out:	w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToHex:
			MOVWF	temp
			SUBLW	'0'-1
			BC	ConvertDialCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BNC	ConvertDialCharToDigitErr
			MOVLW	'0'
			SUBWF	temp,w
ConvertDialCharToDigitRet:
			BCF	STATUS,Z
			RETURN
ConvertDialCharToDigitErr:
			MOVF	temp,w
			SUBLW	'A'-1
			BC	ConvertDialCharToDigitErr1
			MOVF	temp,w

			SUBLW	'F'
			BNC	ConvertDialCharToDigitErr1
			MOVLW	'A'
			SUBWF	temp,w
			ADDLW	0x0A
			BRA	ConvertDialCharToDigitRet
ConvertDialCharToDigitErr1:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; in: FSR2 - string address
; in: EE_Address
; in: ParameterType
; result: writes parsed value to EEPROM (if success)
; out: zero flag is set if error
ParseTermParam:
; check parameter type (bits 7..4)
			MOVFF	ParameterType,temp
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,f

			MOVLW	TYPE_BOOLEAN
			SUBWF	temp,w
			BZ	ParseTermParamBoolean
			MOVLW	TYPE_BYTE
			SUBWF	temp,w
			BZ	ParseTermParamByte
			MOVLW	TYPE_WORD
			SUBWF	temp,w
			BZ	ParseTermParamWord
			MOVLW	TYPE_STRING
			SUBWF	temp,w
			BZ	ParseTermParamString
			BRA	ParseTermParamRetErr
; not currently implemented
ParseTermParamBoolean:
; init
			CLRF	Digit8
ParseTermParamBooleanLoop:
			MOVF	POSTINC2,w
			BZ	ParseTermParamBooleanOk
			CALL	ParseParamDecimal8
			BZ	ParseTermParamRetErr
			BRA	ParseTermParamBooleanLoop
ParseTermParamBooleanOk:
			MOVLW	0xFF
			MOVF	Digit8,f
			BTFSS	STATUS,Z
			MOVWF	Digit8		; set to 0xFF if (0x01..0xFE)
			MOVF	Digit8,w
			CALL	ExtEE_Write

			BRA	ParseTermParamRetOk
ParseTermParamByte:
; init
			CLRF	Digit8
ParseTermParamByteLoop:
			MOVF	POSTINC2,w
			BZ	ParseTermParamByteOk
			CALL	ParseParamDecimal8
			BZ	ParseTermParamRetErr
			BRA	ParseTermParamByteLoop
ParseTermParamByteOk:
			MOVFF	Digit8,WREG
			CALL	ExtEE_Write
			BRA	ParseTermParamRetOk
; not currently implemented
ParseTermParamWord:
			BRA	ParseTermParamRetOk
ParseTermParamString:
; verify string length
			MOVFF	ParameterType,WREG
			ANDLW	0x0F
			MOVWF	StringLength
; Keep FSR2
			MOVFF	FSR2H,GPN_KeepFSR2H
			MOVFF	FSR2L,GPN_KeepFSR2L
ParseTermParamString01:
			MOVF	POSTINC2,W
			BZ	ParseTermParamString02
			DECF	StringLength,f
			BZ	ParseTermParamRetErr	; too long string
			BRA	ParseTermParamString01
; string length verified
ParseTermParamString02:
; Restore FSR2
			MOVFF	GPN_KeepFSR2H,FSR2H
			MOVFF	GPN_KeepFSR2L,FSR2L
; write string to EEPROM
ParseTermParamString03:	
			MOVF	POSTINC2,W
			CALL	ExtEE_Write
			IORLW	0x00
			BZ	ParseTermParamString04
; inc EE_Address
			CALL	IncEE_Address
			BRA	ParseTermParamString03
ParseTermParamString04:
			BRA	ParseTermParamRetOk
ParseTermParamRetErr:
			BSF	STATUS,Z
			RETLW	0x00
ParseTermParamRetOk:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; in: EE_Address
; in: ParameterType
; prints parameter value (from EEPROM) on terminal
PrintParameterProperties:
			MOVFF	ParameterType,temp
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,f

			MOVLW	TYPE_BOOLEAN
			SUBWF	temp,w
			BZ	PrintTermParamBoolean
			MOVLW	TYPE_BYTE
			SUBWF	temp,w
			BZ	PrintTermParamByte
			MOVLW	TYPE_WORD
			SUBWF	temp,w
			BZ	PrintTermParamWord
			MOVLW	TYPE_STRING
			SUBWF	temp,w
			BZ	PrintTermParamString
			BRA	PrintTermParamRetErr
; not currently implemented
PrintTermParamBoolean:
			CALL	ExtEE_Read
			CALL	DisplayHexValueT
			BRA	PrintTermParamRet
PrintTermParamByte:
			CALL	ExtEE_Read
			CALL	DisplayHexValueT
			BRA	PrintTermParamRet
; not currently implemented
PrintTermParamWord:
			BRA	PrintTermParamRet
PrintTermParamString:
PrintTermParamString01:
			CALL	ExtEE_Read
			IORLW	0x00
			BZ	PrintTermParamString02
			CALL	T_SendChar
			CALL	IncEE_Address
			
			BRA	PrintTermParamString01
PrintTermParamString02:
			BRA	PrintTermParamRet
PrintTermParamRetErr:
PrintTermParamRet:
			RETURN
;--------------------------------------------------------------------
IncEE_Address:
			MOVFF	EE_AddressL,WREG
			ADDLW	0x01
			MOVFF	WREG,EE_AddressL
			BNZ	IncEE_AddressRet
			MOVFF	EE_AddressH,WREG
			ADDLW	0x01
			MOVFF	WREG,EE_AddressH
IncEE_AddressRet:
			RETURN
;--------------------------------------------------------------------
ChkActivateOutput0:
			MOVLW	HIGH	_EEe_ActivateOutput0
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivateOutput0
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkActivateOutput1:
			MOVLW	HIGH	_EEe_ActivateOutput1
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivateOutput1
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkActivateOutput2:
			MOVLW	HIGH	_EEe_ActivateOutput2
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_ActivateOutput2
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkDeactivateOutput0:
			MOVLW	HIGH	_EEe_DeactivateOutput0
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeactivateOutput0
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkDeactivateOutput1:
			MOVLW	HIGH	_EEe_DeactivateOutput1
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeactivateOutput1
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkDeactivateOutput2:
			MOVLW	HIGH	_EEe_DeactivateOutput2
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeactivateOutput2
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkStatus:
			MOVLW	HIGH	_EEe_SMS_StringToGetStatus
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToGetStatus
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkArm:
			MOVLW	HIGH	_EEe_SMS_StringToArm
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToArm
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkDisarm:
			MOVLW	HIGH	_EEe_SMS_StringToDisarm
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToDisarm
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
ChkClear:
			MOVLW	HIGH	_EEe_SMS_StringToClear
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_SMS_StringToClear
			GOTO	ChkEE_Verify
;--------------------------------------------------------------------
; in: W=Ext. EEPROM address (low byte)
; in: FSR1 - String Address
; in: EE_Address - address of the string in EEPROM
; out: zero flag is set is strings are identical (end-of-string symbols
;  are ' ',CR,';',0x00)
; Flag,_Exit =1 if EOL (should be reset manually)
ChkEE_Verify:
			MOVFF	WREG,EE_AddressL
ChkEE_Verify1a:
			CALL	ExtEE_Read
			CALL	ToUpper
			MOVWF	temp1
			MOVF	POSTINC1,w
			CALL	ToUpper
			BZ	ChkEE_Verify1_VF02
; check for valid end symbols
			MOVWF	temp
			MOVLW	' '
			SUBWF	temp,w
			BZ	ChkEE_Verify1_VF00
			MOVLW	CR
			SUBWF	temp,w
			BZ	ChkEE_Verify1_VF00
			MOVLW	';'
			SUBWF	temp,w
			BZ	ChkEE_Verify1_VF00

			MOVF	temp,w
			SUBWF	temp1,w
			BNZ	ChkEE_Verify1_RetErr
			CALL	IncEE_Address
; $$$ insert range check here
			BRA	ChkEE_Verify1a
ChkEE_Verify1_VF00:
			MOVLW	0x00
ChkEE_Verify1_VF01:
			SUBWF	temp1,w
			BNZ	ChkEE_Verify1_RetErr
ChkEE_Verify1_RetOk:
			BSF	STATUS,Z
			RETLW	0x00
ChkEE_Verify1_VF02:
			BSF	Flag,_Exit
			BRA	ChkEE_Verify1_VF01
ChkEE_Verify1_RetErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; Device configuration parameters
; Table format:
;  String address
;  TypeOfParam (bits 7..4), Length of param (bits 3..0)
;  EEPROM address
; (!) if EEPROM address changed - update it in init (set defaults) and pre-flight check procedures
DeviceConfigParamTable:
			DW	_DeviceID			; S
		DW	_EEe_DeviceID
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_ServiceCenterNumber	; S
		DW	_EEe_ServiceCenterNumber
		DW	((TYPE_STRING<<4)|D'15')

			DW	_ReportNumber			; S
		DW	_EEe_ReportNumber
		DW	((TYPE_STRING<<4)|D'15')

			DW	_ActivateOutput0		; S
		DW	_EEe_ActivateOutput0
		DW	((TYPE_STRING<<4)|D'15')

			DW	_ActivateOutput1		; S
		DW	_EEe_ActivateOutput1
		DW	((TYPE_STRING<<4)|D'15')

			DW	_ActivateOutput2		; S
		DW	_EEe_ActivateOutput2
		DW	((TYPE_STRING<<4)|D'15')

			DW	_DeactivateOutput0		; S
		DW	_EEe_DeactivateOutput0
		DW	((TYPE_STRING<<4)|D'15')

			DW	_DeactivateOutput1		; S
		DW	_EEe_DeactivateOutput1
		DW	((TYPE_STRING<<4)|D'15')

			DW	_DeactivateOutput2		; S
		DW	_EEe_DeactivateOutput2
		DW	((TYPE_STRING<<4)|D'15')

			DW	_NotifyOnActivationByButton	; Boolean
		DW	_EEe_NotifyOnActivationByButton
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_NotifyOnActivationBySMS	; Boolean
		DW	_EEe_NotifyOnActivationBySMS
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_SMS_StringToArm		; S
		DW	_EEe_SMS_StringToArm
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_StringToDisarm		; S
		DW	_EEe_SMS_StringToDisarm
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_StringToClear		; S
		DW	_EEe_SMS_StringToClear
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_StringToGetStatus		; S
		DW	_EEe_SMS_StringToGetStatus
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_StringArmed		; S
		DW	_EEe_SMS_StringArmed
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_StringDisarmed		; S
		DW	_EEe_SMS_StringDisarmed
		DW	((TYPE_STRING<<4)|D'15')

			DW	_SMS_StringAlarm		; S
		DW	_EEe_SMS_StringAlarm
		DW	((TYPE_STRING<<4)|D'15')

			DW	_NumberOfCallsOnAlarm		; Byte
		DW	_EEe_NumberOfCallsOnAlarm
		DW	((TYPE_BYTE<<4)|D'1')

; additional (debugging) parameters
			DW	_TraceME_Commands		; Boolean
		DW	_EEe_TraceME_CommandsFlag
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_TraceDebugMessages		; Boolean
		DW	_EEe_TraceDebugMessagesFlag
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_TraceME_Responses		; Boolean
		DW	_EEe_TraceME_Responses
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_TraceME_ProcessChange		; Boolean
		DW	_EEe_TraceME_ProcessChange
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_TraceBatteryProcessChange	; Boolean
		DW	_EEe_TraceBatteryProcessChange
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_TraceBatteryParameters		; Boolean
		DW	_EEe_TraceBatteryParameters
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_NotifyOnLowBatteryData		; Boolean
		DW	_EEe_NotifyOnLowBattery
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_BatteryLevelLow		; Byte
		DW	_EEe_BatteryLevelLow
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_BatteryLevelMinOk		; Byte
		DW	_EEe_BatteryLevelMinOk
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_NotifyOnLowME_BatteryData		; Boolean
		DW	_EEe_NotifyOnLowME_Battery
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_ME_BatteryLevelLow		; byte
		DW	_EEe_ME_BatteryLevelLow
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_ME_BatteryLevelMinOk		; byte
		DW	_EEe_ME_BatteryLevelMinOk
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_NotifyOnLowTemperature		; Boolean
		DW	_EEe_NotifyOnLowTemperature
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_NotifyOnHighTemperature		; Boolean
		DW	_EEe_NotifyOnHighTemperature
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_TemperatureThresholdHigh		; Byte
		DW	_EEe_TemperatureThresholdHigh
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_TemperatureThresholdLow		; Byte
		DW	_EEe_TemperatureThresholdLow
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_TemperatureDelta			; Byte
		DW	_EEe_TemperatureDelta
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_NotifyOnPowerLossData		; Boolean
		DW	_EEe_NotifyOnPowerLoss
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_NotifyOnPowerRestoreData	; Boolean
		DW	_EEe_NotifyOnPowerRestore
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_ReportNumberToCall		; S
		DW	_EEe_ReportNumberToCall
		DW	((TYPE_STRING<<4)|D'15')

			DW	_UseOut0			; Boolean
		DW	_EEe_UseOut0
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_UseSensor0			; Boolean
		DW	_EEe_UseSensor0
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_UseSensor1			; Boolean
		DW	_EEe_UseSensor1
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_UseSensor2			; Boolean
		DW	_EEe_UseSensor2
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_DoNotSendSMS_Message		; Boolean
		DW	_EEe_DoNotSendSMS
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_Sensor0_ActiveLevelMsg		; Boolean
		DW	_EEe_Sensor0_ActiveLevel
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_Sensor1_ActiveLevelMsg		; Boolean
		DW	_EEe_Sensor1_ActiveLevel
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_Sensor2_ActiveLevelMsg		; Boolean
		DW	_EEe_Sensor2_ActiveLevel
		DW	((TYPE_BOOLEAN<<4)|D'1')

			DW	_Sensor0_Msg		; S
		DW	_EEe_Sensor0_Message
		DW	((TYPE_STRING<<4)|D'15')

			DW	_Sensor1_Msg		; S
		DW	_EEe_Sensor1_Message
		DW	((TYPE_STRING<<4)|D'15')

			DW	_Sensor2_Msg		; S
		DW	_EEe_Sensor2_Message
		DW	((TYPE_STRING<<4)|D'15')

			DW	_Sensor0_AlarmDelay			; Byte
		DW	_EEe_Sensor0_AlarmDelay
		DW	((TYPE_BYTE<<4)|D'1')

			DW	_ActivationDelay			; Byte
		DW	_EEe_ActivationDelay
		DW	((TYPE_BYTE<<4)|D'1')

; end of parameters
			DW	0x0000
		DW	0x0000
		DW	0x0000

;--------------------------------------------------------------------
; zero-terminated string
; DeviceID: {String}
_DeviceID:
			DB	'D','e'
			DB	'v','i'
			DB	'c','e'
			DB	'I','D'
			DB	0x00,0x00

; SMS_ServiceCenterNumber:  {String}
_SMS_ServiceCenterNumber:
			DB	'S','M'
			DB	'S','_'
			DB	'S','e'
			DB	'r','v'
			DB	'i','c'
			DB	'e','C'
			DB	'e','n'
			DB	't','e'
			DB	'r','N'
			DB	'u','m'
			DB	'b','e'
			DB	'r',0x00

; ReportNumber: {string}
_ReportNumber:
			DB	'R','e'
			DB	'p','o'
			DB	'r','t'
			DB	'N','u'
			DB	'm','b'
			DB	'e','r'
			DB	0x00,0x00

; ActivateOutput0: {string [ON0]}
_ActivateOutput0:
			DB	'A','c'
			DB	't','i'
			DB	'v','a'
			DB	't','e'
			DB	'O','u'
			DB	't','p'
			DB	'u','t'
			DB	'0',0x00

; DeactivateOutput0: {string [OFF0]}
_DeactivateOutput0:
			DB	'D','e'
			DB	'a','c'
			DB	't','i'
			DB	'v','a'
			DB	't','e'
			DB	'O','u'
			DB	't','p'
			DB	'u','t'
			DB	'0',0x00

; ActivateOutput1: {string [ON1]}
_ActivateOutput1:
			DB	'A','c'
			DB	't','i'
			DB	'v','a'
			DB	't','e'
			DB	'O','u'
			DB	't','p'
			DB	'u','t'
			DB	'1',0x00

; DeactivateOutput1: {string [OFF1]}
_DeactivateOutput1:
			DB	'D','e'
			DB	'a','c'
			DB	't','i'
			DB	'v','a'
			DB	't','e'
			DB	'O','u'
			DB	't','p'
			DB	'u','t'
			DB	'1',0x00

; ActivateOutput2: {string [ON2]}
_ActivateOutput2:
			DB	'A','c'
			DB	't','i'
			DB	'v','a'
			DB	't','e'
			DB	'O','u'
			DB	't','p'
			DB	'u','t'
			DB	'2',0x00

; DeactivateOutput2: {string [OFF2]}
_DeactivateOutput2:
			DB	'D','e'
			DB	'a','c'
			DB	't','i'
			DB	'v','a'
			DB	't','e'
			DB	'O','u'
			DB	't','p'
			DB	'u','t'
			DB	'2',0x00

; NotifyOnActivationByButton: {on/off}
_NotifyOnActivationByButton:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'A','c'
			DB	't','i'
			DB	'v','a'
			DB	't','i'
			DB	'o','n'
			DB	'B','y'
			DB	'B','u'
			DB	't','t'
			DB	'o','n'
			DB	0x00,0x00

; NotifyOnActivationBySMS: {on/off}
_NotifyOnActivationBySMS:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'A','c'
			DB	't','i'
			DB	'v','a'
			DB	't','i'
			DB	'o','n'
			DB	'B','y'
			DB	'S','M'
			DB	'S',0x00

; SMS_StringToArm: {string [ARM]}
_SMS_StringToArm:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'T','o'
			DB	'A','r'
			DB	'm',0x00

; SMS_StringToDisarm: {string [DISARM]}
_SMS_StringToDisarm:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'T','o'
			DB	'D','i'
			DB	's','a'
			DB	'r','m'
			DB	0x00,0x00

; SMS_StringToClear: {string [CLEAR]}
;  —брасывает состо€ние тревоги и переходит в режим Activated
_SMS_StringToClear:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'T','o'
			DB	'C','l'
			DB	'e','a'
			DB	'r',0x00

; SMS_StringToGetStatus: {string [STATUS]}
_SMS_StringToGetStatus:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'T','o'
			DB	'G','e'
			DB	't','S'
			DB	't','a'
			DB	't','u'
			DB	's',0x00

; SMS_StringArmed: {string [Armed]}
_SMS_StringArmed:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'A','r'
			DB	'm','e'
			DB	'd',0x00
; SMS_StringDisarmed: {string [Disarmed]}
_SMS_StringDisarmed:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'D','i'
			DB	's','a'
			DB	'r','m'
			DB	'e','d'
			DB	0x00,0x00
; SMS_StringAlarm: {string [ALARM!!!]}
_SMS_StringAlarm:
			DB	'S','M'
			DB	'S','_'
			DB	'S','t'
			DB	'r','i'
			DB	'n','g'
			DB	'A','l'
			DB	'a','r'
			DB	'm',0x00

; NumberOfCallsOnAlarm: {0..60}
;  „исло попыток набора номера хоз€ина 
;  (попыткой считаетс€ набор номера и ожидание около 30 секунд).
_NumberOfCallsOnAlarm:
			DB	'N','u'
			DB	'm','b'
			DB	'e','r'
			DB	'o','f'
			DB	'C','a'
			DB	'l','l'
			DB	's','O'
			DB	'n','A'
			DB	'l','a'
			DB	'r','m'
			DB	0x00,0x00

; NotifyOnLowBattery {on/off}
_NotifyOnLowBatteryData:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'L','o'
			DB	'w','B'
			DB	'a','t'
			DB	't','e'
			DB	'r','y'
			DB	0x00,0x00

; NotifyOnLowME_Battery {on/off}
_NotifyOnLowME_BatteryData:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'L','o'
			DB	'w','M'
			DB	'E','_'
			DB	'B','a'
			DB	't','t'
			DB	'e','r'
			DB	'y',0x00

; NotifyOnLowTemperature {on/off}
_NotifyOnLowTemperature:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'L','o'
			DB	'w','T'
			DB	'e','m'
			DB	'p','e'
			DB	'r','a'
			DB	't','u'
			DB	'r','e'
			DB	0x00,0x00
; NotifyOnHighTemperature {on/off}
_NotifyOnHighTemperature:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'H','i'
			DB	'g','h'
			DB	'T','e'
			DB	'm','p'
			DB	'e','r'
			DB	'a','t'
			DB	'u','r'
			DB	'e',0x00
; NotifyOnPowerLoss {on/off}
_NotifyOnPowerLossData:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'P','o'
			DB	'w','e'
			DB	'r','L'
			DB	'o','s'
			DB	's',0x00
; NotifyOnPowerRestore {on/off}
_NotifyOnPowerRestoreData:
			DB	'N','o'
			DB	't','i'
			DB	'f','y'
			DB	'O','n'
			DB	'P','o'
			DB	'w','e'
			DB	'r','R'
			DB	'e','s'
			DB	't','o'
			DB	'r','e'
			DB	0x00,0x00

; NumberOfRingsBeforeAnswer: {0..6}
;--------------------------------------------------------------------
; Additional parameters:
_TraceME_Commands:
			DB	'T','r'
			DB	'a','c'
			DB	'e','M'
			DB	'E','_'
			DB	'C','o'
			DB	'm','m'
			DB	'a','n'
			DB	'd','s'
			DB	0x00,0x00
_TraceDebugMessages:
			DB	'T','r'
			DB	'a','c'
			DB	'e','D'
			DB	'e','b'
			DB	'u','g'
			DB	'M','e'
			DB	's','s'
			DB	'a','g'
			DB	'e','s'
			DB	0x00,0x00
_TraceME_Responses:
			DB	'T','r'
			DB	'a','c'
			DB	'e','M'
			DB	'E','_'
			DB	'R','e'
			DB	's','p'
			DB	'o','n'
			DB	's','e'
			DB	's',0x00
_TraceME_ProcessChange:
			DB	'T','r'
			DB	'a','c'
			DB	'e','M'
			DB	'E','_'
			DB	'P','r'
			DB	'o','c'
			DB	'e','s'
			DB	's','C'
			DB	'h','a'
			DB	'n','g'
			DB	'e',0x00
_TraceBatteryProcessChange:
			DB	'T','r'
			DB	'a','c'
			DB	'e','B'
			DB	'a','t'
			DB	't','e'
			DB	'r','y'
			DB	'P','r'
			DB	'o','c'
			DB	'e','s'
			DB	's','C'
			DB	'h','a'
			DB	'n','g'
			DB	'e',0x00
_TraceBatteryParameters:
			DB	'T','r'
			DB	'a','c'
			DB	'e','B'
			DB	'a','t'
			DB	't','e'
			DB	'r','y'
			DB	'P','a'
			DB	'r','a'
			DB	'm','e'
			DB	't','e'
			DB	'r','s'
			DB	0x00,0x00
_BatteryLevelLow:
			DB	'B','a'
			DB	't','t'
			DB	'e','r'
			DB	'y','L'
			DB	'e','v'
			DB	'e','l'
			DB	'l','o'
			DB	'w',0x00
_BatteryLevelMinOk:
			DB	'B','a'
			DB	't','t'
			DB	'e','r'
			DB	'y','L'
			DB	'e','v'
			DB	'e','l'
			DB	'M','i'
			DB	'n','O'
			DB	'k',0x00
_ME_BatteryLevelLow:
			DB	'M','E'
			DB	'_','B'
			DB	'a','t'
			DB	't','e'
			DB	'r','y'
			DB	'L','e'
			DB	'v','e'
			DB	'l','L'
			DB	'o','w'
			DB	0x00,0x00
_ME_BatteryLevelMinOk:
			DB	'M','E'
			DB	'_','B'
			DB	'a','t'
			DB	't','e'
			DB	'r','y'
			DB	'L','e'
			DB	'v','e'
			DB	'l','M'
			DB	'i','n'
			DB	'O','k'
			DB	0x00,0x00
_TemperatureThresholdHigh:
			DB	'T','e'
			DB	'm','p'
			DB	'e','r'
			DB	'a','t'
			DB	'u','r'
			DB	'e','T'
			DB	'h','r'
			DB	'e','s'
			DB	'h','o'
			DB	'l','d'
			DB	'H','i'
			DB	'g','h'
			DB	0x00,0x00
_TemperatureThresholdLow:
			DB	'T','e'
			DB	'm','p'
			DB	'e','r'
			DB	'a','t'
			DB	'u','r'
			DB	'e','T'
			DB	'h','r'
			DB	'e','s'
			DB	'h','o'
			DB	'l','d'
			DB	'L','o'
			DB	'w',0x00
_TemperatureDelta:
			DB	'T','e'
			DB	'm','p'
			DB	'e','r'
			DB	'a','t'
			DB	'u','r'
			DB	'e','D'
			DB	'e','l'
			DB	't','a'
			DB	0x00,0x00
_ReportNumberToCall:
			DB	'R','e'
			DB	'p','o'
			DB	'r','t'
			DB	'N','u'
			DB	'm','b'
			DB	'e','r'
			DB	'T','o'
			DB	'C','a'
			DB	'l','l'
			DB	0x00,0x00
_UseOut0:
			DB	'U','s'
			DB	'e','O'
			DB	'u','t'
			DB	'0',0x00
_UseSensor0:
			DB	'U','s'
			DB	'e','S'
			DB	'e','n'
			DB	's','o'
			DB	'r','0'
			DB	0x00,0x00
_UseSensor1:
			DB	'U','s'
			DB	'e','S'
			DB	'e','n'
			DB	's','o'
			DB	'r','1'
			DB	0x00,0x00
_UseSensor2:
			DB	'U','s'
			DB	'e','S'
			DB	'e','n'
			DB	's','o'
			DB	'r','2'
			DB	0x00,0x00
_DoNotSendSMS_Message:
			DB	'D','o'
			DB	'N','o'
			DB	't','S'
			DB	'e','n'
			DB	'd','S'
			DB	'M','S'
			DB	0x00,0x00
_Sensor0_ActiveLevelMsg:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'0','_'
			DB	'A','c'
			DB	't','i'
			DB	'v','e'
			DB	'L','e'
			DB	'v','e'
			DB	'l',0x00
_Sensor1_ActiveLevelMsg:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'1','_'
			DB	'A','c'
			DB	't','i'
			DB	'v','e'
			DB	'L','e'
			DB	'v','e'
			DB	'l',0x00
_Sensor2_ActiveLevelMsg:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'2','_'
			DB	'A','c'
			DB	't','i'
			DB	'v','e'
			DB	'L','e'
			DB	'v','e'
			DB	'l',0x00
_Sensor0_Msg:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'0','_'
			DB	'M','e'
			DB	's','s'
			DB	'a','g'
			DB	'e',0x00
_Sensor1_Msg:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'1','_'
			DB	'M','e'
			DB	's','s'
			DB	'a','g'
			DB	'e',0x00
_Sensor2_Msg:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'2','_'
			DB	'M','e'
			DB	's','s'
			DB	'a','g'
			DB	'e',0x00

_Sensor0_AlarmDelay:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'0','_'
			DB	'A','l'
			DB	'a','r'
			DB	'm','D'
			DB	'e','l'
			DB	'a','y'
			DB	0x00,0x00
_ActivationDelay:
			DB	'A','c'
			DB	't','i'
			DB	'v','a'
			DB	't','i'
			DB	'o','n'
			DB	'D','e'
			DB	'l','a'
			DB	'y',0x00

;--------------------------------------------------------------------
UnrecognizedCommandMessage:
			DB	CR,LF
			DB	'U','n'
			DB	'r','e'
			DB	'c','o'
			DB	'g','n'
			DB	'i','z'
			DB	'e','d'
			DB	' ','c'
			DB	'o','m'
			DB	'm','a'
			DB	'n','d'
			DB	CR,LF
			DB	0x00,0x00
;--------------------------------------------------------------------
HelpCommandMessage:
			DB	CR,LF
			DB	's','h'
			DB	'o','w'
			DB	',',' '
			DB	's','e'
			DB	't',','
			DB	' ','v'
			DB	'e','r'
			DB	',',' '
			DB	'h','e'
			DB	'l','p'
			DB	CR,LF
			DB	0x00,0x00
;--------------------------------------------------------------------
EE_ChecksumErrorMessage:
			DB	CR,LF
			DB	'E','E'
			DB	'P','R'
			DB	'O','M'
			DB	' ','c'
			DB	'h','e'
			DB	'c','k'
			DB	's','u'
			DB	'm',' '
			DB	'e','r'
			DB	'r','o'
			DB	'r','-'
			DB	'l','o'
			DB	'a','d'
			DB	' ','d'
			DB	'e','f'
			DB	'a','u'
			DB	'l','t'
			DB	's',CR
			DB	LF,0x00
;--------------------------------------------------------------------
BatteryOverheatErrorMessage:
			DB	CR,LF
			DB	'B','a'
			DB	't','t'
			DB	'e','r'
			DB	'y',' '
			DB	'o','v'
			DB	'e','r'
			DB	'h','e'
			DB	'a','t'
			DB	'!',CR
			DB	LF,0x00
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; in: FSR1 - destination address
; out: [FSR1]-message from program memory
; mod: FSR1, TBLPTRH, TBLPTRL, WREG
CopyProgMemDataToINDF1:
			CLRWDT
CopyProgMemDataToINDF1_01:
			TBLRD	*+
			MOVF	TABLAT,w
			BZ	CopyProgMemDataToINDF1_Ret
			MOVWF	POSTINC1
			BRA	CopyProgMemDataToINDF1_01
CopyProgMemDataToINDF1_Ret:
			RETURN
;--------------------------------------------------------------------
CopyProgMemDataToINDF1Z:
			RCALL	CopyProgMemDataToINDF1
			CLRF	POSTINC1
			RETURN
;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL - beginning Address
; Copies String from ext. EEPROM to [FSR1]
CopyExtEE_MsgToINDF1:
			CALL	ExtEE_Read
; check for zero
			IORLW	0x00
			BZ	CopyExtEE_MsgToINDF1_Ret
; DeviceID string is not empty
CopyExtEE_MsgToINDF1_01:
			MOVWF	POSTINC1
			CALL	IncEE_Address
			CALL	ExtEE_Read
			IORLW	0x00
			BZ	CopyExtEE_MsgToINDF1_02
			BRA	CopyExtEE_MsgToINDF1_01
CopyExtEE_MsgToINDF1_02:
CopyExtEE_MsgToINDF1_Ret:
			RETURN
;--------------------------------------------------------------------
; Copies Device ID string (if it is not empty) from EEPROM to [FSR1]
CopyDeviceID_ToINDF1:
			MOVLW	HIGH	_EEe_DeviceID
			MOVFF	WREG,EE_AddressH
			MOVLW	LOW	_EEe_DeviceID
			MOVFF	WREG,EE_AddressL
			CALL	ExtEE_Read
; check for zero
			IORLW	0x00
			BZ	CopyDeviceID_ToINDF1_Ret
; DeviceID string is not empty
CopyDeviceID_ToINDF1_01:
			MOVWF	POSTINC1
			CALL	IncEE_Address
			CALL	ExtEE_Read
			IORLW	0x00
			BZ	CopyDeviceID_ToINDF1_02
			BRA	CopyDeviceID_ToINDF1_01
CopyDeviceID_ToINDF1_02:
			MOVLW	':'
			MOVWF	POSTINC1
			MOVLW	' '
			MOVWF	POSTINC1
CopyDeviceID_ToINDF1_Ret:
			RETURN
;--------------------------------------------------------------------
; in: EnvTemperatureText - zero-terminated string
CopyTemperatureToINDF1:
			LFSR	FSR2,EnvTemperatureText
			MOVF	INDF2,w
			BZ	CopyTemperatureToINDF1_Ret
; Add " T:"
			MOVLW	' '
			MOVWF	POSTINC1
			MOVLW	'T'
			MOVWF	POSTINC1
			MOVLW	':'
			MOVWF	POSTINC1
CopyTemperatureToINDF1_01:
			MOVF	POSTINC2,w
			BZ	CopyTemperatureToINDF1_02
			MOVWF	POSTINC1
			BRA	CopyTemperatureToINDF1_01
CopyTemperatureToINDF1_02:
CopyTemperatureToINDF1_Ret:
			RETURN
;--------------------------------------------------------------------
; src: ME_TimeString, dst: [FSR1]
; mod: FSR2
CopyTimeStampToINDF1:
			LFSR	FSR2,ME_TimeString
			MOVF	INDF2,w
			BZ	CopyTimeStampToINDF1_Ret
; Add " TS:"
			MOVLW	' '
			MOVWF	POSTINC1
			MOVLW	'T'
			MOVWF	POSTINC1
			MOVLW	'S'
			MOVWF	POSTINC1
			MOVLW	':'
			MOVWF	POSTINC1
CopyTimeStampToINDF1_01:
			MOVF	POSTINC2,w
			BZ	CopyTimeStampToINDF1_02
			MOVWF	POSTINC1
			BRA	CopyTimeStampToINDF1_01
CopyTimeStampToINDF1_02:
CopyTimeStampToINDF1_Ret:
			RETURN

;--------------------------------------------------------------------
CopyUserProcessStatusToINDF1:
			MOVLW	0x00
			SUBWF	USER_ProcessState,w
			BNZ	CUPT_01
			MOVLW	'I'
			MOVWF	POSTINC1
			MOVLW	'N'
			MOVWF	POSTINC1
			MOVLW	'I'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_01:
			MOVLW	0x01
			SUBWF	USER_ProcessState,w
			BNZ	CUPT_02
			MOVLW	'R'
			MOVWF	POSTINC1
			MOVLW	'D'
			MOVWF	POSTINC1
			MOVLW	'Y'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_02:
			MOVLW	0x02
			SUBWF	USER_ProcessState,w
			BNZ	CUPT_03
			MOVLW	'A'
			MOVWF	POSTINC1
			MOVLW	'C'
			MOVWF	POSTINC1
			MOVLW	'T'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_03:
			MOVLW	0x03
			SUBWF	USER_ProcessState,w
			BNZ	CUPT_04
			MOVLW	'A'
			MOVWF	POSTINC1
			MOVLW	'R'
			MOVWF	POSTINC1
			MOVLW	'M'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_04:
			MOVLW	0x04
			SUBWF	USER_ProcessState,w
			BNZ	CUPT_05
			MOVLW	'P'
			MOVWF	POSTINC1
			MOVLW	'R'
			MOVWF	POSTINC1
			MOVLW	'A'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_05:
			MOVLW	0x05
			SUBWF	USER_ProcessState,w
			BNZ	CUPT_06
			MOVLW	'A'
			MOVWF	POSTINC1
			MOVLW	'L'
			MOVWF	POSTINC1
			MOVLW	'R'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_06:
			MOVLW	'O'
			MOVWF	POSTINC1
			MOVLW	'T'
			MOVWF	POSTINC1
			MOVLW	'H'
			MOVWF	POSTINC1
			BRA	CUPT_Ret
CUPT_Ret:
			MOVLW	' '
			MOVWF	POSTINC1
			RETURN
;--------------------------------------------------------------------
SMS_PowerLostMessage:
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'L','o'
			DB	's','t'
			DB	'.',0x00
SMS_PowerRestoredMessage:
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'R','e'
			DB	's','t'
			DB	'o','r'
			DB	'e','d'
			DB	'.',0x00
SMS_LowBatteryMessage:			
			DB	'L','o'
			DB	'w',' '
			DB	'b','a'
			DB	't','t'
			DB	'e','r'
			DB	'y','!'
			DB	0x00,0x00
SMS_LowME_BatteryMessage:			
			DB	'L','o'
			DB	'w',' '
			DB	'M','E'
			DB	' ','b'
			DB	'a','t'
			DB	't','e'
			DB	'r','y'
			DB	'!',0x00
SMS_LowTemperatureMessage:			
			DB	'T','e'
			DB	'm','p'
			DB	'e','r'
			DB	'a','t'
			DB	'u','r'
			DB	'e',' '
			DB	'i','s'
			DB	' ','b'
			DB	'e','l'
			DB	'o','w'
			DB	' ','l'
			DB	'o','w'
			DB	'e','r'
			DB	' ','t'
			DB	'h','r'
			DB	'e','s'
			DB	'h','o'
			DB	'l','d'
			DB	'!',0x00
SMS_HighTemperatureMessage:			
			DB	'T','e'
			DB	'm','p'
			DB	'e','r'
			DB	'a','t'
			DB	'u','r'
			DB	'e',' '
			DB	'i','s'
			DB	' ','a'
			DB	'b','o'
			DB	'v','e'
			DB	' ','u'
			DB	'p','p'
			DB	'e','r'
			DB	' ','t'
			DB	'h','r'
			DB	'e','s'
			DB	'h','o'
			DB	'l','d'
			DB	'!',0x00
; change later
SMS_Sensor0_Message:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	' ','0'
			DB	0x00,0x00
SMS_Sensor1_Message:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	' ','1'
			DB	0x00,0x00
SMS_Sensor2_Message:
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	' ','2'
			DB	0x00,0x00

;--------------------------------------------------------------------
Sensor2_ConfigErrorMessage:
			DB	CR,LF
			DB	'S','e'
			DB	'n','s'
			DB	'o','r'
			DB	'2',' '
			DB	'c','o'
			DB	'n','f'
			DB	'i','g'
			DB	'u','r'
			DB	'a','t'
			DB	'i','o'
			DB	'n',' '
			DB	'e','r'
			DB	'r','o'
			DB	'r','!'
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
; '+' data table
#INCLUDE		"ds1820tp.asm"
;--------------------------------------------------------------------
; '-' data table
#INCLUDE		"ds1820tm.asm"
;--------------------------------------------------------------------
ADC_VoltageBCD_Data16:
#INCLUDE		"adc_16.asm"
;--------------------------------------------------------------------
ADC_VoltageBCD_Data05:
#INCLUDE		"adc_05.asm"
;--------------------------------------------------------------------
ADC_BattTempBCD_Data:
#INCLUDE		"batt_tk.asm"

;--------------------------------------------------------------------
; Fill remaining memory with RESET instruction

#if PIC18F252
;	FILL	(RESET), 0x4000*_NEXT_CMD_REL-$-0x20
#else
	ERROR	"Not supported PIC"
#endif
;
;--------------------------------------------------------------------
			END

