; Date: 2005-0414
;--------------------------------------------------------------------
;----------------------- Project 'L\ASSY'----------------------------
; Status: in progress

#define VERSION_STRING01        '2'
#define VERSION_STRING02        '0'
#define VERSION_STRING03        '0'
#define VERSION_STRING04        '5'
#define VERSION_STRING05        '-'
#define VERSION_STRING06        '0'
#define VERSION_STRING07        '4'
#define VERSION_STRING08        '1'
#define VERSION_STRING09        '4'
#define VERSION_STRING10        'a'

#define CLOCK	D'7372800'
#define	PIC18F452	1

#define HW_RX_INTERRUPT	0
#define HW_TX_INTERRUPT	0

#if PIC18F452
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0
#define DEBUG_NO_DS1820	0
#define	USE_SELF_DESTRUCT	0


			TITLE	"PROJECT"
			LIST P=18F452

#include <p18f452.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H

;__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_27_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
;	__CONFIG	_CONFIG2H, _WDT_OFF_2H & _WDTPS_128_2H
; enable PWM on RB3
	__CONFIG	_CONFIG3H, _CCP2MX_OFF_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
;	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_ON_5H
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
;				BSF	RCON,IPEN	; Enable priority levels on interrupts

				CLRF	LATA
				CLRF	LATB
				CLRF	LATC
				CLRF	LATD
; initialize PORTA
; set PORTA pins operationg mode as DIGITAL I/O
				MOVLW	(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1

				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				MOVLW	_Init_B
				MOVWF	TRISB
; initialized in bootloader code
; initialize PORTC
;				MOVLW	_Init_C
;				MOVWF	TRISC

				MOVLW	_Init_D
				MOVWF	TRISD

				MOVLW	_Init_E
				MOVWF	TRISE
; 
				CLRF	INTCON
; Disable Timer0 interrupt
;				BCF	INTCON,TMR0IE	; disabled by CLRF INTCON
; stop timer0
				BCF	T0CON,TMR0ON

; set low priority for INT1, INT2
				BCF	INTCON3,INT1IP
				BCF	INTCON3,INT2IP

				RETURN

;--------------------------------------------------------------------
StartBoot:
			CALL	PowerOnInit
; Reset all output registers
			CLRF	PORTD	; reset data bits
; Register 00
			MOVLW	0x00
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 01
			MOVLW	0x01
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 02
			MOVLW	0x02
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 03
			MOVLW	0x03
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 04
			MOVLW	0x04
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE

#include		"bootldr.asm"
			GOTO	Start_0x0500
#if $>=0x500
	Error	"Range error"
#endif
			FILL	(RESET), (Start_0x0500-$)
;--------------------------------------------------------------------
; Bootloader:
			ORG	0x0500
Start_0x0500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	IntHandleLow	; not used - should never occur
;--------------------------------------------------------------------
IntHandle:
; the following three lines needed when used priority interrupts
			MOVFF	STATUS,Int_KeepSTATUS	; save STATUS register
			MOVFF	WREG,Int_KeepWREG	; save working register
			MOVFF	BSR,Int_KeepBSR		; save BSR register

			MOVFF	PCLATU,Int_KeepPCLATU
			MOVFF	PCLATH,Int_KeepPCLATH

			MOVFF	FSR2H,Int_KeepFSR2H	; save FSR2
			MOVFF	FSR2L,Int_KeepFSR2L	;

			CLRF	PCLATU

; select RAM bank 0 for handling routines
			MOVLB	0x00

; check if have TMR0 overflow interrupt enabled
			BTFSS	INTCON,TMR0IE
			BRA	IntHandle01
; check if have TMR0 overflow interrupt
			BTFSS	INTCON,TMR0IF
			BRA	IntHandle01
; TMR0 overflow
; disable TMR0 and clear event
#if DEBUG_NO_DS1820
		MOVLW	_Trap01
		GOTO	CriticalErrorReboot
#else
;		RCALL	DS1820_ProcessHandler
		BCF	INTCON,TMR0IF
#endif
IntHandle01:
; check if we have RX interrupts enabled
;;			BTFSC	PIE1,RCIE
;;			GOTO	RX_IntHandle
IntHandle01C:
;IntHandle02:
;			GOTO	TX_IntHandle
;IntHandle02C:
; Restore registers
			MOVFF	Int_KeepFSR2L,FSR2L	; restore FSR
			MOVFF	Int_KeepFSR2H,FSR2H

			MOVFF	Int_KeepPCLATH,PCLATH
			MOVFF	Int_KeepPCLATU,PCLATU

			MOVFF	Int_KeepBSR,BSR		; restore BSR register
			MOVFF	Int_KeepWREG,WREG	; restore working register
			MOVFF	Int_KeepSTATUS,STATUS	; restore STATUS register
			RETFIE

;--------------------------------------------------------------------
IntHandleLow:
			MOVLW	_UnexpectedInt0x18
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***

		RESET	;		GOTO	Start
;		RETFIE	FAST

;--------------------------------------------------------------------
; Main program
Start:
			MOVLB	0x00
;			CLRWDT
			CALL	ResetAllOutputs
#if DEBUG
			CALL	PowerupDelay
			CALL	InitHW_SerialTX_RX
			CALL	T_ShowVersion
aa0:
	LFSR	FSR2,TerminalTextBuffer
	CLRF	POSTINC2
	CLRF	POSTINC2
	LFSR	FSR2,TerminalTextBuffer
	CLRWDT
	CALL	ParseCommandATRA
	CALL	T_DisplayCRLF
	GOTO	aa0
#endif
#if !DEBUG
			CALL	PowerupDelay
			CALL	InitHW_SerialTX_RX
			CALL	T_ShowVersion
; check start type (power-on, stack error etc)
; and show result by flashing LED
			CALL	CheckStartupType
#endif
WarmStart:

;--------------------------------------------------------------------

;			CALL	ProcessME_Init
;			CALL	ProcessME_LED_Init
;			CALL	DetectTerminalActivityInit

;			CALL	EnableInterrupts

;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
			CLRWDT
;			CALL	ProcessME
;			CALL	ProcessUserLED

TerminalActivityDetected00:
; Display prompt
			CALL	T_DisplayCRLF
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
; enter user text to buffer
			LFSR	FSR2,TerminalTextBuffer
TerminalActivityDetected01:
;			CALL	T_GetChar
			CALL	GetByteFromTerm
			BTFSS	STATUS,Z
			GOTO	TerminalActivityDetected00	; Error
; received OK
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetected00 ; TerminalActivityDetectedFinESC
			MOVF	TempChar,w
			SUBLW	CR
			BZ	TerminalActivityDetectedFinCR
			MOVF	TempChar,w
			SUBLW	BS
			BZ	TerminalActivityDetectedBS
			MOVF	TempChar,w
			RCALL	VerifyChar
			BNZ	TerminalActivityDetected01

		CALL	ActLEDon
			MOVF	TempChar,w
			CALL	T_SendChar
		CALL	ActLEDoff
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
;$$$$$$
		CALL	T_DisplayCRLF

			LFSR	FSR2,TerminalTextBuffer
			CALL	ParseCommand
#if 0
		MOVLW	'U'
 		CALL	HW_SerialSendByteW
Loop01:
	CLRWDT
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop01

LoopRX:	CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX		; data not ready
		CALL	ReceiveByte
#endif

			BRA	MainLoop

;--------------------------------------------------------------------
; in: FSR2-command buffer (zero-terminated)
ParseCommand:
; verify "AT" prefix
			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'A'
			BNZ	ParseCommandError
			MOVF	PREINC2,w
			CALL	ToUpper
			SUBLW	'T'
			BNZ	ParseCommandError

			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'I'
			BZ	ParseCommandATI

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'R'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATR

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'W'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATW

			BRA	ParseCommandRet
ParseCommandError:
; unrecognized command
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
ParseCommandRet:
			RETURN
;--------------------------------------------------------------------
; Show firmware version
ParseCommandATI:
			MOVF	PREINC2,w
			BNZ	ParseCommandATI_Ret
; This is "ATI"<CR> command
			CALL	T_ShowVersion
ParseCommandATI_Ret:
			RETURN

;--------------------------------------------------------------------
ParseCommandATR:
			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'A'
			BZ	ParseCommandATRA
			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'T'
			BZ	ParseCommandATRT
; check for digits
; $$$
			RETURN
;--------------------------------------------------------------------
ParseCommandATRA:
			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	0x00
			BZ	ParseCommandATRA_Fin
			RETURN
ParseCommandATRA_Fin:
; Read input registers
; deselect register
			BCF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; Register 05
			MOVLW	0x05
			MOVWF	LATE
			BSF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; read data
			MOVF	PORTC,w
			ANDLW	0x3F
			BTFSC	PORTB,7
			BSF	WREG,7
			BTFSC	PORTB,6
			BSF	WREG,6
; deselect register
			BCF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; Keep Result L
			MOVWF	InputDataL
; Register 06
			MOVLW	0x06
			MOVWF	LATE
			BSF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; read data
			MOVF	PORTC,w
			ANDLW	0x3F
			BTFSC	PORTB,7
			BSF	WREG,7
			BTFSC	PORTB,6
			BSF	WREG,6
; deselect register
			BCF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; Keep Result H
			MOVWF	InputDataH
; Register 07
			MOVLW	0x07
			MOVWF	LATE
			BSF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; read data
			MOVF	PORTC,w
			ANDLW	0x3F
			BTFSC	PORTB,7
			BSF	WREG,7
			BTFSC	PORTB,6
			BSF	WREG,6
; deselect register
			BCF	PORTB,_DC_ENABLE
			CALL	ReadDelay
; Keep Result G
			MOVWF	InputDataG
; Clear port
			MOVLW	0x00
			MOVWF	LATE
; Display Result
			MOVLW	'0'
			CALL	T_SendChar
			MOVLW	'x'
			CALL	T_SendChar
			MOVF	InputDataG,w
			CALL	T_DisplayHexValue
			MOVF	InputDataH,w
			CALL	T_DisplayHexValue
			MOVF	InputDataL,w
			CALL	T_DisplayHexValue

			BCF	PORTB,_DC_ENABLE
			
			RETURN
;--------------------------------------------------------------------
ReadDelay:
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			RETURN
;--------------------------------------------------------------------
ParseCommandATRT:
			MOVF	PREINC2,w
			CALL	ToUpper
			SUBLW	'0'
			BZ	ParseCommandATRT0
			MOVF	INDF2,w
			SUBLW	'1'
			BZ	ParseCommandATRT1
			MOVF	INDF2,w
			SUBLW	'2'
			BZ	ParseCommandATRT2
			MOVF	INDF2,w
			SUBLW	'3'
			BZ	ParseCommandATRT3
			CALL	T_DisplayError
			RETURN
ParseCommandATRT0:
			GOTO	MeasureTemperatureT0
ParseCommandATRT1:
			GOTO	MeasureTemperatureT1
ParseCommandATRT2:
			GOTO	MeasureTemperatureT2
ParseCommandATRT3:
			GOTO	MeasureTemperatureT3
;--------------------------------------------------------------------
ParseCommandATW:
			MOVF	POSTINC2,w

			MOVF	INDF2,w
			CALL	ToUpper
			SUBLW	'C'
			BZ	ParseCommandATWC
; expect ATW<nn>=<b><CR>
			CALL	ParseOutputPortNumberInit
; $$$
ParseCommandATW_Loop:
			MOVF	INDF2,w
			CALL	ParseOPN
			BZ	ParseCommandATW_xx	; OK
			MOVF	INDF2,w
			BZ	ParseCommandATW_xxErr
			MOVF	POSTINC2,w		; select next position
			BRA	ParseCommandATW_Loop
ParseCommandATW_xxErr:
; Display 'ERROR'
			CALL	T_DisplayError
			BRA	ParseCommandATWC_Ret
; Perform output update
ParseCommandATW_xx:
#if 0
; $$$
	MOVF	PortNumber,w
	CALL	T_DisplayHexValue
	MOVF	BitValue,w
	CALL	T_DisplayHexValue
		CALL	T_DisplayCRLF
#endif
		CALL	UpdateSelectedOutput
		CALL	T_DisplayOK
			BRA	ParseCommandATWC_Ret
ParseCommandATWC:
			MOVF	PREINC2,w
			BNZ	ParseCommandATWC_Ret
; This is "ATWC"<CR> command
; Reset all outputs
			CALL	ResetAllOutputs
			CALL	T_DisplayOK
ParseCommandATWC_Ret:
			RETURN
;--------------------------------------------------------------------
ParseOutputPortNumberInit:
			CLRF	PortNumber
			CLRF	BitValue
			MOVLW	_POPN_ParseFirstParam
			MOVWF	POPN_State
			RETURN
;--------------------------------------------------------------------
; in: W: current char
; out: 
;  PortNumber
;  W: 0x00 if OK(success), 0xFF - error
ParseOPN:
; keep char
			MOVWF	POPN_TempChar
			RCALL	ParseOPN_Br
; verify result
			MOVLW	_POPN_ParseFinished
			SUBWF	POPN_State,w
			BZ	ParseOPN_01
			MOVLW	_POPN_ParseFinishedAll
			SUBWF	POPN_State,w
			BZ	ParseOPN_01
ParseOPN_NA:
; restore char
			MOVF	POPN_TempChar,w
			BCF	STATUS,Z
			RETURN
ParseOPN_01:
; verify PortNumber range
#if 1
			MOVF	PortNumber,w
			SUBLW	D'39'		; maximum number of output ports
			BC	ParseOPN_01a	; OK, check next parameter
			BRA	ParseOPN_NA	; out of range
ParseOPN_01a:
; verify BitValue range
			MOVF	BitValue,w
			SUBLW	D'1'
			BC	ParseOPN_RetOk
			BRA	ParseOPN_NA	; out of range
ParseOPN_RetOk:
#endif
			MOVF	POPN_TempChar,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ParseOPN_Br:
			MOVLW	_NumberOfPOPN_ProcessStates
			SUBWF	POPN_State,w			; W:=State-nn
;			BTFSC	STATUS,C
			BC	POPN_BranchError		; C=0 if (-)
			MOVF	POPN_State,w
#if _NEXT_CMD_REL==2
			ADDWF	POPN_State,w
#else
	ERROR
#endif
			MOVWF	POPN_Offset

			MOVLW	LOW POPN_Branch_Table	;
			ADDWF	POPN_Offset,f		;
			MOVLW	HIGH POPN_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	POPN_Offset,w		
			MOVWF	PCL			; load computed offset in PCL
POPN_Branch_Table:
_POPN_ParseFirstParam	EQU	($-POPN_Branch_Table)/_NEXT_CMD_REL
			BRA	POPN_ParseFirstParam
_POPN_ParseSecondParam	EQU	($-POPN_Branch_Table)/_NEXT_CMD_REL
			BRA	POPN_ParseSecondParam
_POPN_ParseFinishedErr	EQU	($-POPN_Branch_Table)/_NEXT_CMD_REL
			BRA	POPN_ParseFinishedErr
_POPN_ParseFinished	EQU	($-POPN_Branch_Table)/_NEXT_CMD_REL
			BRA	POPN_ParseFinished
_POPN_ParseFinishedAll	EQU	($-POPN_Branch_Table)/_NEXT_CMD_REL
			BRA	POPN_ParseFinishedAll
POPN_BranchTableEnd	EQU	$
_NumberOfPOPN_ProcessStates	EQU	(POPN_BranchTableEnd-POPN_Branch_Table)/_NEXT_CMD_REL
POPN_BranchError:		
; System error
			MOVLW	_POPN_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
POPN_ParseFirstParam:
			MOVF	POPN_TempChar,w
			SUBLW	0x00	; CR
			BZ	POPN_ParseFirstParamFinAll
			MOVF	POPN_TempChar,w
			SUBLW	'='
			BZ	POPN_ParseFirstParamFin

			MOVFF	PortNumber,Digit8
			MOVF	POPN_TempChar,w
			CALL	ParseParamDecimal8
			BZ	POPN_ParseFirstParamErr
			MOVFF	Digit8,PortNumber
; continue to parse next char
			BRA	POPN_ParseFirstParamRet
; all parsing finished
POPN_ParseFirstParamFinAll:
			MOVLW	_POPN_ParseFinished
			MOVWF	POPN_State
			BRA	POPN_ParseFirstParamRet
; parsing of current parameter finished
POPN_ParseFirstParamFin:
			MOVLW	_POPN_ParseSecondParam
			MOVWF	POPN_State
			BRA	POPN_ParseFirstParamRet
; incorrect parameter value (not decimal digit)
POPN_ParseFirstParamErr:
			MOVLW	_POPN_ParseFinishedErr
			MOVWF	POPN_State
			BRA	POPN_ParseFirstParamRet
POPN_ParseFirstParamRet:
			RETURN

;--------------------------------------------------------------------
POPN_ParseSecondParam:
			MOVF	POPN_TempChar,w
			SUBLW	0x00	;CR
			BZ	POPN_ParseSecondParamFinAll
;			MOVF	POPN_TempChar,w
;			SUBLW	','
;			BZ	POPN_ParseSecondParamFin

			MOVFF	BitValue,Digit8
			MOVF	POPN_TempChar,w
			CALL	ParseParamDecimal8
			BZ	POPN_ParseSecondParamErr
			MOVFF	Digit8,BitValue
; continue to parse next char
			BRA	POPN_ParseSecondParamRet
; all parsing finished
POPN_ParseSecondParamFinAll:
			MOVLW	_POPN_ParseFinished
			MOVWF	POPN_State
			BRA	POPN_ParseSecondParamRet
; parsing of current parameter finished
POPN_ParseSecondParamFin:
			MOVLW	_POPN_ParseFinished
			MOVWF	POPN_State
			BRA	POPN_ParseSecondParamRet
; incorrect parameter value (not decimal digit)
POPN_ParseSecondParamErr:
			MOVLW	_POPN_ParseFinishedErr
			MOVWF	POPN_State
			BRA	POPN_ParseSecondParamRet
POPN_ParseSecondParamRet:
			RETURN

;--------------------------------------------------------------------
POPN_ParseFinishedErr:
			RETURN
;--------------------------------------------------------------------
POPN_ParseFinished:
; do nothing
			RETURN
;--------------------------------------------------------------------
POPN_ParseFinishedAll:
; do nothing
			RETURN

;--------------------------------------------------------------------
; in: current char ('0'..'9' expected)
; out: zero flag is set if error
; in/out: Digit8
ParseParamDecimal8:
			CALL	ConvertCharToDigit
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
; clear result on error
			CLRF	Digit8
			BRA	PNR_ParseParamDecimal8_Err
; incorrect parameter value (not decimal digit)
PNR_ParseParamDecimal8_Err:
			BSF	STATUS,Z
			RETLW	0x00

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
; in: w='0'..'9' (valid range)
; out:	w=0x00.. 0x09
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToDigit:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSS	STATUS,C
			SUBLW	('0'-1-('9'+1))
; C=0 if W='0'..'9'
			BC	ConvertCharToDigitErr
			MOVLW	'0'
			SUBWF	temp,w
; result is SUCCESS
			BCF	STATUS,Z
			RETURN
ConvertCharToDigitErr:
; result is FAILURE
			BSF	STATUS,Z
			RETLW	0x00	; return 0x00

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
; no change otherwise
ToUpperErr:
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
ActLEDon:
			BSF	LATB,_ActLED
			RETURN
;--------------------------------------------------------------------
ActLEDoff:
			BCF	LATB,_ActLED
			RETURN

;--------------------------------------------------------------------
; Check if it is powerup or 'warm' reset condition
; Flash the LED accordingly:
; cold: (..), warm: (-...)
CheckStartupType:
; check RCON register

; check stack overflow
	BTFSC	STKPTR,STKFUL
	CALL	DisplayStackFullMsg

			MOVLW	HIGH	_RAM_Checksum
			SUBWF	RAM_ChecksumH,w
			BNZ	CheckStartupTypeCold
			MOVLW	LOW	_RAM_Checksum
			SUBWF	RAM_ChecksumL,w
			BNZ	CheckStartupTypeCold
; RAM checksum OK - it it warm reset (WDT or BOR etc).
#if 1
; display RAM dump on soft reset
; set error code
			MOVLW	_UnexpectedReset
			MOVWF	ErrorCode
;;			CALL	RAM_Dump
; clear RAM
			LFSR	FSR1,0x0000
ClearRAM_01:
			CLRF	POSTINC1
			MOVLW	0x06		; 0x0000..0x05FF
			SUBWF	FSR1H,w
			BNZ	ClearRAM_01

			RCALL	InitRAM_Checksum
#endif
; set flag to disable notification on warm poweron
		BSF	Flag,_DoNotNotifyOnStartup
; display warm start message
			MOVLW	HIGH	WarmPowerupMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	WarmPowerupMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			BRA	StartupErrorFlashLED
;--------------------------------------------------------------------
; incorrect checksum - update it
CheckStartupTypeCold:
; set flag to disable notification on cold poweron
		BSF	Flag,_DoNotNotifyOnStartup
; display cold start message
			MOVLW	HIGH	ColdPowerupMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	ColdPowerupMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			RCALL	StartupOkFlashLED
; initialize RAM checksum
InitRAM_Checksum:
			MOVLW	HIGH	_RAM_Checksum
			MOVWF	RAM_ChecksumH
			MOVLW	LOW	_RAM_Checksum
			MOVWF	RAM_ChecksumL
			RETURN
;--------------------------------------------------------------------
DisplayStackFullMsg:
; display Stack Overflow message
			MOVLW	HIGH	StackOverflowMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	StackOverflowMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			RETURN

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
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	ActLEDon
			RCALL	Delay200ms
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
LongFlash:
			RCALL	ActLEDon
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	ActLEDoff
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
			CLRWDT
#else
	ERROR
#endif
			RETURN
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
T_DisplayMessage:
			MOVLW	0xFF
			MOVWF	ByteCounter
T_DisplayMessage01:
			TBLRD	*+
			MOVF	TABLAT,w
			BZ	T_DisplayMessageRet
			CLRWDT
			RCALL	T_SendChar
			DECF	ByteCounter,f
			BZ	T_DisplayMessageRetErr
			BRA	T_DisplayMessage01
T_DisplayMessageRet:
			RETURN
T_DisplayMessageRetErr:
			MOVLW	_NoEndOfDataDetected
			CALL	CriticalErrorReboot
			BRA	T_DisplayMessageRet
;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			RCALL	T_SendChar
			MOVLW	LF
			BRA	T_SendChar
;--------------------------------------------------------------------
T_DisplayOK:
			MOVLW	'O'
			RCALL	T_SendChar
			MOVLW	'K'
			BRA	T_SendChar
;--------------------------------------------------------------------
T_DisplayError:
			MOVLW	'E'
			RCALL	T_SendChar
			MOVLW	'R'
			RCALL	T_SendChar
			MOVLW	'R'
			RCALL	T_SendChar
			MOVLW	'O'
			RCALL	T_SendChar
			MOVLW	'R'
			BRA	T_SendChar
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'9600'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/D'16')-1
; considering BRGH=1

#define SPBRG_VALUE	((CLOCK/HW_BAUD_RATE)/D'16')-1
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
#if 0	;HW_RX_INTERRUPT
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
#if 0	;HW_TX_INTERRUPT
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
		RETURN

;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
			MOVWF	KeepW_Send
			RCALL	HW_SerialSendByte
HW_SerialSendByteW_01:
			CLRWDT
			RCALL	HW_SerialCheckTX_Status
			BNZ	HW_SerialSendByteW_01
; data sent
			MOVF	KeepW_Send,w
			RETURN
;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
			MOVWF	TXREG
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data sent
; out: W: {0,1}
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
			ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
;			BTFSS	TXSTA,TRMT

			BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
			ADDLW	0x01
			RETURN
;--------------------------------------------------------------------
GetByteFromTerm:
GetByteFromTermWait:
		CLRWDT
		RCALL	HW_SerialCheckRX_Status
		BNZ	GetByteFromTermWait
		BRA	HW_SerialReceiveByte

;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
; out: zero flag is set if no errors
HW_SerialReceiveByte:
		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
; read USART receive buffer
			MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
; reset error condition using these instructions
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN

		BTFSS	STATUS,Z
		BSF	Flag,_RX_Error
; load received byte to WREG
			MOVF	ReceivedByte,w
	BTFSS	Flag,_RX_Error
	BSF	STATUS,Z	; OK
	BTFSC	Flag,_RX_Error
	BCF	STATUS,Z	; Error
	RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if Serial data received
HW_SerialCheckRX_Status:
		BSF	STATUS,Z	; assume that data received
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BCF	STATUS,Z	; not received
		RETURN
; data received

;--------------------------------------------------------------------
; critical error that makes no sense to continue operations
CriticalErrorReboot:
; set RAM bank0
			MOVLB	0x00
			MOVWF	ErrorCode
			CALL	DisableInterrupts
; log error number to terminal
			RCALL	DisplayCriticalError

; flash all LEDs
			MOVLW	D'50'
			MOVWF	ByteCounter
CriticalErrorReboot01:
			RCALL	ActLEDoff
			RCALL	Delay200ms
			RCALL	ActLEDon
			RCALL	Delay200ms
			DECFSZ	ByteCounter,f
			BRA	CriticalErrorReboot01

			CALL	PowerOnInit
			GOTO	WarmStart
;			RESET
;			GOTO	0x0000	; StartBoot
;--------------------------------------------------------------------
CriticalError:
; log error number to terminal
			RCALL	DisplayCriticalError
			RETURN

;--------------------------------------------------------------------
DisplayCriticalError:
			MOVWF	ErrorCode
			RCALL	CheckDuplicateErrors
			BZ	CriticalErrorRet
	CALL	DisableInterrupts	; 
		CALL	T_DisplayCRLF
		MOVLW	HIGH	ErrorMessage
		MOVWF	TBLPTRH
		MOVLW	LOW	ErrorMessage
		MOVWF	TBLPTRL
		CALL	T_DisplayMessage
			MOVF	ErrorCode,w
			CALL	T_DisplayHexValue
		CALL	T_DisplayCRLF
CriticalErrorRet:
			RETURN
;--------------------------------------------------------------------
; in: W: Error Code
; out: zero flag is set if current Error code is equal one of the two previous
; mod: ErrorCodePrev, ErrorCodePrev0
CheckDuplicateErrors:
#if 1
; this is to avoid many duplicate error messages
; compare with previous value
			MOVLB	(ErrorCodePrev>>8)
			SUBWF	ErrorCodePrev,w,BANKED
			MOVLB	0x00
			BZ	CriticalErrorRetZ
; compare with another previous value
			MOVF	ErrorCode,w
			MOVLB	(ErrorCodePrev0>>8)
			SUBWF	ErrorCodePrev0,w,BANKED
			MOVLB	0x00
			BZ	CriticalErrorRetZ
; copy 
			MOVFF	ErrorCodePrev,ErrorCodePrev0
			MOVFF	ErrorCode,ErrorCodePrev
#endif
			BCF	STATUS,Z
			RETLW	0xFF
CriticalErrorRetZ:
;			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,PEIE	; disable peripheral interrupts
			BCF	INTCON,GIEH
			BTFSC	INTCON,GIEH
			BRA	DisableInterrupts
			RETURN

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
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
T_SendChar:
			GOTO	HW_SerialSendByteW
;--------------------------------------------------------------------
T_ShowVersion:
			MOVLW	HIGH	VersionMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	VersionMessage
			MOVWF	TBLPTRL
			GOTO	T_DisplayMessage

;--------------------------------------------------------------------
; in: PortNumber: [0..D'39'], BitValue: [0/1]
; Return: zero flag is set if OK
UpdateSelectedOutput:
; $$$ range check
; calculate register number
			RRNCF	PortNumber,w
			RRNCF	WREG,w
			RRNCF	WREG,w
			ANDLW	0x0F
			MOVWF	RegisterNumber
; Select corresponding memory latch
		
			MOVLW	0x07
			ANDWF	PortNumber,w
			CALL	GetBitMask

			CALL	UpdateRegisterLatch

; set data
			MOVF	CurrentLatchValue,w
			MOVWF	LATD
; Select required HW register
			MOVF	RegisterNumber,w
			BCF	LATB,_DC_ENABLE
			MOVWF	LATE
; Enable hardware latch
			BSF	LATB,_DC_ENABLE
			NOP
			NOP
			BCF	LATB,_DC_ENABLE
; clear data port (for future)
			CLRF	LATD

			RETURN
;--------------------------------------------------------------------
; in: RegisterNumber, BitMask, BitValue
; out: CurrentLatchValue
UpdateRegisterLatch:
			CLRF	CurrentLatchValue

			MOVLW	_NumberOfURL_ProcessStates
			SUBWF	RegisterNumber,w			; W:=State-nn
;			BTFSC	STATUS,C
			BC	URL_BranchError		; C=0 if (-)
			MOVF	RegisterNumber,w
#if _NEXT_CMD_REL==2
			ADDWF	RegisterNumber,w
#else
	ERROR
#endif
			MOVWF	Offset

			MOVLW	LOW URL_Branch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH URL_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
URL_Branch_Table:
			BRA	UpdateLatch00
			BRA	UpdateLatch01
			BRA	UpdateLatch02
			BRA	UpdateLatch03
			BRA	UpdateLatch04
URL_BranchTableEnd	EQU	$
_NumberOfURL_ProcessStates	EQU	(URL_BranchTableEnd-URL_Branch_Table)/_NEXT_CMD_REL
URL_BranchError:		
; System error
			MOVLW	_URL_BranchError	; error code
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
UpdateLatch00:
			MOVF	BitValue,f
			BZ	UpdateLatch00_Clear
; Set corresponding bit
			MOVF	BitMask,w
			IORWF	OutputReg00,f

			GOTO	UpdateLatch00_Ret
UpdateLatch00_Clear:
			MOVF	BitMask,w
			XORLW	0xFF
			ANDWF	OutputReg00,f
;			GOTO	UpdateLatch00_Ret
UpdateLatch00_Ret:
			MOVF	OutputReg00,w
			MOVWF	CurrentLatchValue
			RETURN
;--------------------------------------------------------------------
UpdateLatch01:
			MOVF	BitValue,f
			BZ	UpdateLatch01_Clear
; Set corresponding bit
			MOVF	BitMask,w
			IORWF	OutputReg01,f

			GOTO	UpdateLatch01_Ret
UpdateLatch01_Clear:
			MOVF	BitMask,w
			XORLW	0xFF
			ANDWF	OutputReg01,f
;			GOTO	UpdateLatch01_Ret
UpdateLatch01_Ret:
			MOVF	OutputReg01,w
			MOVWF	CurrentLatchValue
			RETURN
;--------------------------------------------------------------------
UpdateLatch02:
			MOVF	BitValue,f
			BZ	UpdateLatch02_Clear
; Set corresponding bit
			MOVF	BitMask,w
			IORWF	OutputReg02,f

			GOTO	UpdateLatch02_Ret
UpdateLatch02_Clear:
			MOVF	BitMask,w
			XORLW	0xFF
			ANDWF	OutputReg02,f
;			GOTO	UpdateLatch02_Ret
UpdateLatch02_Ret:
			MOVF	OutputReg02,w
			MOVWF	CurrentLatchValue
			RETURN
;--------------------------------------------------------------------
UpdateLatch03:
			MOVF	BitValue,f
			BZ	UpdateLatch03_Clear
; Set corresponding bit
			MOVF	BitMask,w
			IORWF	OutputReg03,f

			GOTO	UpdateLatch03_Ret
UpdateLatch03_Clear:
			MOVF	BitMask,w
			XORLW	0xFF
			ANDWF	OutputReg03,f
;			GOTO	UpdateLatch03_Ret
UpdateLatch03_Ret:
			MOVF	OutputReg03,w
			MOVWF	CurrentLatchValue
			RETURN
;--------------------------------------------------------------------
UpdateLatch04:
			MOVF	BitValue,f
			BZ	UpdateLatch04_Clear
; Set corresponding bit
			MOVF	BitMask,w
			IORWF	OutputReg04,f

			GOTO	UpdateLatch04_Ret
UpdateLatch04_Clear:
			MOVF	BitMask,w
			XORLW	0xFF
			ANDWF	OutputReg04,f
;			GOTO	UpdateLatch04_Ret
UpdateLatch04_Ret:
			MOVF	OutputReg04,w
			MOVWF	CurrentLatchValue
			RETURN
;--------------------------------------------------------------------
; in: W
; Out: BitMask
; mod: W
GetBitMask:
			MOVWF	temp
			INCF	temp,f

			MOVLW	0x01
			MOVWF	BitMask
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x02
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x04
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x08
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x10
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x20
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x40
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			RLNCF	BitMask,f	; 0x80
			DECF	temp,f
			BTFSC	STATUS,Z
			RETURN
			CLRF	BitMask		; Error
			RETURN

;--------------------------------------------------------------------
ResetAllOutputs:
; Reset all output registers
			CLRF	PORTD	; reset data bits
; Register 00
			CLRF	OutputReg00	; reset Latch
			MOVLW	0x00
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 01
			CLRF	OutputReg01	; reset Latch
			MOVLW	0x01
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 02
			CLRF	OutputReg02	; reset Latch
			MOVLW	0x02
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 03
			CLRF	OutputReg03	; reset Latch
			MOVLW	0x03
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
; Register 04
			CLRF	OutputReg04	; reset Latch
			MOVLW	0x04
			MOVWF	PORTE
			BSF	PORTB,_DC_ENABLE
			BCF	PORTB,_DC_ENABLE
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT0:
			CALL	ReadDS1820_0
			BNZ	MeasureTemperatureT0_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'0'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRCF	DSMAG,w

; Display temperature on terminal and place to [FSR1]
			LFSR	FSR1,EnvTemperatureText
			CALL	ConvertTemperatureToText
			CALL	T_DisplayMessageFSR1

#endif
			GOTO	MeasureTemperatureT0_Ret
MeasureTemperatureT0_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BRA	MeasureTemperatureT0_Ret
MeasureTemperatureT0_Ret:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_0:
			CALL	DisableInterrupts
; initialize ports (High-Z)
			BSF	DSPORT0_OUT,DSBIT0
			BSF	DSTRIS0,DSBIT0
			CALL	Delay720us
; Generate "START"
			BCF	DSTRIS0,DSBIT0
			BCF	DSPORT0_OUT,DSBIT0
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS0,DSBIT0
			BSF	DSPORT0_OUT,DSBIT0
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
; 

			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_0

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_0

			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_0
			SUBLW	0xFF
			BNZ	ReadDS1820_0_NR
; Device is READY

; Generate "START"
			BCF	DSTRIS0,DSBIT0
			BCF	DSPORT0_OUT,DSBIT0
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS0,DSBIT0
			BSF	DSPORT0_OUT,DSBIT0
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_0

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_0

			CALL	ReadDataFromDS1820_0
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_0
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	DSTRIS0,DSBIT0

			BRA	ReadDS1820_0_OK
; Sensor not present
ReadDS1820_0_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_0_NR:
			MOVFF	DS1820_ReadData,WREG
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_0_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_0:
			MOVLW	0x00
			MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
ReadDataFromDS1820_0a:
; Set LOW level
			BCF	DSPORT0_OUT,DSBIT0
			BCF	DSTRIS0,DSBIT0
; delay 1us min
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
; set HighZ
			BSF	DSTRIS0,DSBIT0

				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT0_IN,DSBIT0
				BSF	STATUS,C

				MOVFF	DS1820_ReadData,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_ReadData
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	ReadDataFromDS1820_0a
; Place result to WREG
			MOVFF	DS1820_ReadData,WREG
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_0:
			MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
SendCmdToDS1820_0a:
; Set LOW level
			BCF	DSPORT0_OUT,DSBIT0
			BCF	DSTRIS0,DSBIT0
; Delay 1us min (7us here)
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
; check if data=1 then set HIGH-Z
				MOVFF	DS1820_Command,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_Command
				BTFSC	STATUS,C
				BSF	DSTRIS0,DSBIT0
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
				BSF	DSTRIS0,DSBIT0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	SendCmdToDS1820_0a
;
			RETURN
#if 1
;--------------------------------------------------------------------
MeasureTemperatureT1:
			CALL	ReadDS1820_1
			BNZ	MeasureTemperatureT1_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'1'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRCF	DSMAG,w

; Display temperature on terminal and place to [FSR1]
			LFSR	FSR1,EnvTemperatureText
			CALL	ConvertTemperatureToText
			CALL	T_DisplayMessageFSR1

#endif
			GOTO	MeasureTemperatureT1_Ret
MeasureTemperatureT1_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BRA	MeasureTemperatureT1_Ret
MeasureTemperatureT1_Ret:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_1:
			CALL	DisableInterrupts
; initialize ports (High-Z)
			BSF	DSPORT1_OUT,DSBIT1
			BSF	DSTRIS1,DSBIT1
			CALL	Delay720us
; Generate "START"
			BCF	DSTRIS1,DSBIT1
			BCF	DSPORT1_OUT,DSBIT1
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS1,DSBIT1
			BSF	DSPORT1_OUT,DSBIT1
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
; 

			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_1

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_1

			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_1
			SUBLW	0xFF
			BNZ	ReadDS1820_1_NR
; Device is READY

; Generate "START"
			BCF	DSTRIS1,DSBIT1
			BCF	DSPORT1_OUT,DSBIT1
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS1,DSBIT1
			BSF	DSPORT1_OUT,DSBIT1
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_1

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_1

			CALL	ReadDataFromDS1820_1
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_1
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	DSTRIS1,DSBIT1

			BRA	ReadDS1820_1_OK
; Sensor not present
ReadDS1820_1_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_1_NR:
			MOVFF	DS1820_ReadData,WREG
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_1_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_1:
			MOVLW	0x00
			MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
ReadDataFromDS1820_1a:
; Set LOW level
			BCF	DSPORT1_OUT,DSBIT1
			BCF	DSTRIS1,DSBIT1
; delay 1us min
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
; set HighZ
			BSF	DSTRIS1,DSBIT1

				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT1_IN,DSBIT1
				BSF	STATUS,C

				MOVFF	DS1820_ReadData,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_ReadData
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	ReadDataFromDS1820_1a
; Place result to WREG
			MOVFF	DS1820_ReadData,WREG
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_1:
			MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
SendCmdToDS1820_1a:
; Set LOW level
			BCF	DSPORT1_OUT,DSBIT1
			BCF	DSTRIS1,DSBIT1
; Delay 1us min (7us here)
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
; check if data=1 then set HIGH-Z
				MOVFF	DS1820_Command,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_Command
				BTFSC	STATUS,C
				BSF	DSTRIS1,DSBIT1
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
				BSF	DSTRIS1,DSBIT1
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	SendCmdToDS1820_1a
;
			RETURN
#endif
#if 1
;--------------------------------------------------------------------
MeasureTemperatureT2:
			CALL	ReadDS1820_2
			BNZ	MeasureTemperatureT2_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'2'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRCF	DSMAG,w

; Display temperature on terminal and place to [FSR1]
			LFSR	FSR1,EnvTemperatureText
			CALL	ConvertTemperatureToText
			CALL	T_DisplayMessageFSR1

#endif
			GOTO	MeasureTemperatureT2_Ret
MeasureTemperatureT2_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BRA	MeasureTemperatureT2_Ret
MeasureTemperatureT2_Ret:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_2:
			CALL	DisableInterrupts
; initialize ports (High-Z)
			BSF	DSPORT2_OUT,DSBIT2
			BSF	DSTRIS2,DSBIT2
			CALL	Delay720us
; Generate "START"
			BCF	DSTRIS2,DSBIT2
			BCF	DSPORT2_OUT,DSBIT2
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS2,DSBIT2
			BSF	DSPORT2_OUT,DSBIT2
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA
; DS1820 PRESENSE verified OK
; 

			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_2

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_2

			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_2
			SUBLW	0xFF
			BNZ	ReadDS1820_2_NR
; Device is READY

; Generate "START"
			BCF	DSTRIS2,DSBIT2
			BCF	DSPORT2_OUT,DSBIT2
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS2,DSBIT2
			BSF	DSPORT2_OUT,DSBIT2
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_2

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_2

			CALL	ReadDataFromDS1820_2
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_2
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	DSTRIS2,DSBIT2

			BRA	ReadDS1820_2_OK
; Sensor not present
ReadDS1820_2_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_2_NR:
			MOVFF	DS1820_ReadData,WREG
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_2_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_2:
			MOVLW	0x00
			MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
ReadDataFromDS1820_2a:
; Set LOW level
			BCF	DSPORT2_OUT,DSBIT2
			BCF	DSTRIS2,DSBIT2
; delay 1us min
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
; set HighZ
			BSF	DSTRIS2,DSBIT2

				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT2_IN,DSBIT2
				BSF	STATUS,C

				MOVFF	DS1820_ReadData,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_ReadData
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	ReadDataFromDS1820_2a
; Place result to WREG
			MOVFF	DS1820_ReadData,WREG
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_2:
			MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
SendCmdToDS1820_2a:
; Set LOW level
			BCF	DSPORT2_OUT,DSBIT2
			BCF	DSTRIS2,DSBIT2
; Delay 1us min (7us here)
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
; check if data=1 then set HIGH-Z
				MOVFF	DS1820_Command,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_Command
				BTFSC	STATUS,C
				BSF	DSTRIS2,DSBIT2
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
				BSF	DSTRIS2,DSBIT2
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	SendCmdToDS1820_2a
;
			RETURN
#endif
#if 1
;--------------------------------------------------------------------
MeasureTemperatureT3:
			CALL	ReadDS1820_3
			BNZ	MeasureTemperatureT3_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'3'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRCF	DSMAG,w

; Display temperature on terminal and place to [FSR1]
			LFSR	FSR1,EnvTemperatureText
			CALL	ConvertTemperatureToText
			CALL	T_DisplayMessageFSR1

#endif
			GOTO	MeasureTemperatureT3_Ret
MeasureTemperatureT3_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BRA	MeasureTemperatureT3_Ret
MeasureTemperatureT3_Ret:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_3:
			CALL	DisableInterrupts
; initialize ports (High-Z)
			BSF	DSPORT3_OUT,DSBIT3
			BSF	DSTRIS3,DSBIT3
			CALL	Delay720us
; Generate "START"
			BCF	DSTRIS3,DSBIT3
			BCF	DSPORT3_OUT,DSBIT3
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS3,DSBIT3
			BSF	DSPORT3_OUT,DSBIT3
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA
; DS1820 PRESENSE verified OK
; 

			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_3

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_3

			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_3
			SUBLW	0xFF
			BNZ	ReadDS1820_3_NR
; Device is READY

; Generate "START"
			BCF	DSTRIS3,DSBIT3
			BCF	DSPORT3_OUT,DSBIT3
			CALL	Delay720us
; Deactivate RESET
			BSF	DSTRIS3,DSBIT3
			BSF	DSPORT3_OUT,DSBIT3
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_3

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_3

			CALL	ReadDataFromDS1820_3
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_3
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	DSTRIS3,DSBIT3

			BRA	ReadDS1820_3_OK
; Sensor not present
ReadDS1820_3_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_3_NR:
			MOVFF	DS1820_ReadData,WREG
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_3_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_3:
			MOVLW	0x00
			MOVFF	WREG,DS1820_ReadData
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
ReadDataFromDS1820_3a:
; Set LOW level
			BCF	DSPORT3_OUT,DSBIT3
			BCF	DSTRIS3,DSBIT3
; delay 1us min
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
; set HighZ
			BSF	DSTRIS3,DSBIT3

				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
				BRA	$+_NEXT_CMD_REL
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT3_IN,DSBIT3
				BSF	STATUS,C

				MOVFF	DS1820_ReadData,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_ReadData
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	ReadDataFromDS1820_3a
; Place result to WREG
			MOVFF	DS1820_ReadData,WREG
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_3:
			MOVFF	WREG,DS1820_Command
				MOVLW	0x08
				MOVFF	WREG,DS1820_BitCounter
SendCmdToDS1820_3a:
; Set LOW level
			BCF	DSPORT3_OUT,DSBIT3
			BCF	DSTRIS3,DSBIT3
; Delay 1us min (7us here)
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
; check if data=1 then set HIGH-Z
				MOVFF	DS1820_Command,WREG
				RRCF	WREG,f
				MOVFF	WREG,DS1820_Command
				BTFSC	STATUS,C
				BSF	DSTRIS3,DSBIT3
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
				BSF	DSTRIS3,DSBIT3
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				MOVFF	DS1820_BitCounter,WREG
				DECF	WREG,f
				MOVFF	WREG,DS1820_BitCounter
				BTFSS	STATUS,Z
				BRA	SendCmdToDS1820_3a
;
			RETURN
#endif
;--------------------------------------------------------------------
Delay60us:
#if CLOCK==D'7372800'
; 111cmd
			MOVLW	D'10'
			MOVWF	DelayValueL
Delay60us01:
			CLRWDT
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay60us01	; *10
			NOP

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN

;--------------------------------------------------------------------
Delay150us:
#if CLOCK==D'7372800'
; about 276 cmd
			MOVLW	D'1'
			MOVWF	DelayValueH
Delay150us01:
			MOVLW	D'26'
			MOVWF	DelayValueL
Delay150us02:
			CLRWDT
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay150us02	; *10
			NOP
			DECFSZ	DelayValueH,f
			BRA	Delay150us01	; *10
			NOP
; 5x cmd
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay720us:
#if CLOCK==D'7372800'
; about 1327 cmd
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay720us01:
			MOVLW	D'65'
			MOVWF	DelayValueL
Delay720us02:
			CLRWDT
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay720us02	; *10
			NOP

			DECFSZ	DelayValueH,f
			BRA	Delay720us01	; *10
			NOP
; 11x cmd
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay1000us:
#if CLOCK==D'7372800'
; about 1843 cmd
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay1000us01:
			MOVLW	D'91'
			MOVWF	DelayValueL
Delay1000us02:
			CLRWDT
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay1000us02	; *10
			NOP
			DECFSZ	DelayValueH,f
			BRA	Delay1000us01	; *10
			NOP
; 7x cmd
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay1000ms:
#if CLOCK==D'7372800'
; about 1843200 cmd
			MOVLW	D'245'
			MOVWF	DelayValueH
Delay1000ms01:
			MOVLW	D'245'
			MOVWF	DelayValueL
Delay1000ms02:
			CLRWDT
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
			BRA	Delay1000ms02	; *10
			NOP
			DECFSZ	DelayValueH,f
			BRA	Delay1000ms01	; *10
; $$$ 41219 cmd here to do
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
; also adds result text to display on terminal (if needed)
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

; show temperature (exclude leading zeroes)
		BCF	Flag,_Success
			MOVFF	EnvTemperatureI,WREG
			SWAPF	WREG,w
			ANDLW	0x0F
		BTFSS	STATUS,Z
		BSF	Flag,_Success
			BTFSS	Flag,_Success
			BRA	ConvertTemperatureToTextVP1	;"0"
			CALL	ConvertHexToChar
			MOVWF	POSTINC1
ConvertTemperatureToTextVP1:
			MOVFF	EnvTemperatureI,WREG
			ANDLW	0x0F
		BTFSS	STATUS,Z
		BRA	ConvertTemperatureToTextVP1a
; "00"
		BTFSS	Flag,_Success
			GOTO	ConvertTemperatureToTextVP2
ConvertTemperatureToTextVP1a:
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
ConvertTemperatureToTextSk:
; restore FSR again
			MOVFF	EnvKeepFSR1L,FSR1L
			MOVFF	EnvKeepFSR1H,FSR1H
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
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; Adds message to display on the terminal
; in: [FSR1] - zero -terminated message
T_DisplayMessageFSR1:

T_DisplayMessageFSR1_01:
				MOVF	POSTINC1,w
				BZ	T_DisplayMessageFSR1_Ret
				CALL	T_SendChar
				BRA	T_DisplayMessageFSR1_01
T_DisplayMessageFSR1_Ret:
				RETURN

;--------------------------------------------------------------------
; '+' data table
#INCLUDE		"ds1820tp.asm"
;--------------------------------------------------------------------
; '-' data table
#INCLUDE		"ds1820tm.asm"

;--------------------------------------------------------------------
VersionMessage:
			DB	'A','S'
			DB	'S','Y'
			DB	' ','C'
			DB	'o','n'
			DB	't','r'
			DB	'o','l'
			DB	'l','e'
			DB	'r',' '
			DB	VERSION_STRING01,VERSION_STRING02
			DB	VERSION_STRING03,VERSION_STRING04
			DB	VERSION_STRING05,VERSION_STRING06
			DB	VERSION_STRING07,VERSION_STRING08
			DB	VERSION_STRING09,VERSION_STRING10
;			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
WarmPowerupMessage:
			DB	CR,LF
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'o','n'
			DB	' ','('
			DB	'w','a'
			DB	'r','m'
			DB	' ','r'
			DB	'e','s'
			DB	'e','t'
			DB	')',CR
			DB	LF,0x00
;--------------------------------------------------------------------
ColdPowerupMessage:
			DB	CR,LF
			DB	'P','o'
			DB	'w','e'
			DB	'r',' '
			DB	'o','n'
			DB	' ','('
			DB	'c','o'
			DB	'l','d'
			DB	' ','r'
			DB	'e','s'
			DB	'e','t'
			DB	')',CR
			DB	LF,0x00

;--------------------------------------------------------------------
StackOverflowMessage:
			DB	CR,LF
			DB	'S','T'
			DB	'A','C'
			DB	'K',' '
			DB	'O','V'
			DB	'E','R'
			DB	'F','L'
			DB	'O','W'
			DB	'!',CR
			DB	LF,0x00

;--------------------------------------------------------------------
ErrorMessage:
			DB	'E','r'
			DB	'r','o'
			DB	'r',':'
			DB	0x00,0x00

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
			END
