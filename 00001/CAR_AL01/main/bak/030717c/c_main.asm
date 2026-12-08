; Date: 2003-0715a
;------- Project 'CAR_AL01 main part' -------
; Status: in progress

#define CLOCK	D'7372800'
#define	PIC18F252	1

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H
	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
	__CONFIG	_CONFIG3H, _CCP2MX_ON_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L 
	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 
	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
	__CONFIG	_CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L
	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H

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
;--------------------------------------------------------------------

			ORG	0000h

			GOTO	Start		; 0000

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		bra	HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

		ORG	0x0018

		movff	STATUS,STATUS_TEMP	;save STATUS register
		movff	WREG,WREG_TEMP		;save working register
		movff	BSR,BSR_TEMP		;save BSR register

;	*** low priority interrupt code goes here ***


		movff	BSR_TEMP,BSR		;restore BSR register
		movff	WREG_TEMP,WREG		;restore working register
		movff	STATUS_TEMP,STATUS	;restore STATUS register
		retfie

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***


		retfie	FAST

;--------------------------------------------------------------------
; Main program
Start:
			CALL	PowerOnInit
			CALL	InitHW_SerialTX_RX
			CALL	BlueLEDoff
			CALL	ME_ChargeOn
#if !DEBUG
			CALL	PowerupDelay
; check start type (power-on, WDT reset, stack error etc)
; and show result by flashing LED
			CALL	CheckStartupType
#endif
			CALL	InitSerial

			CALL	ProcessME_Init
			CALL	ProcessME_LED_Init
			CALL	ProcessUser_Init
			CALL	ProcessUserLED_Init
			BSF	TraceToTerminalFlag,_TraceME_Commands
			BSF	TraceToTerminalFlag,_TraceME_Responses
			BCF	TraceToTerminalFlag,_TraceME_ProcessChange
#if	DEBUG
		CALL	ParseReadSMS_ResponseInit
		MOVLW	CR
		CALL	ParseReadSMS_Response
		MOVLW	LF
		CALL	ParseReadSMS_Response
		MOVLW	'+'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'M'
		CALL	ParseReadSMS_Response
		MOVLW	'G'
		CALL	ParseReadSMS_Response
		MOVLW	'R'
		CALL	ParseReadSMS_Response
		MOVLW	':'
		CALL	ParseReadSMS_Response
		MOVLW	' '
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	','
		CALL	ParseReadSMS_Response
		MOVLW	','
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	CR
		CALL	ParseReadSMS_Response
		MOVLW	LF
		CALL	ParseReadSMS_Response
; PDU data begin
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response

		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response

		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response

; TP-PID
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
; TP-DCS
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
; Timestamp
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response

		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response

		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
; TP-UDL
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
; PDU encoded data
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
;
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
;
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
;
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
;
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
;
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
;
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
;
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
;
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'8'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'2'
		CALL	ParseReadSMS_Response
;
		MOVLW	'2'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'A'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
;
		MOVLW	'E'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'B'
		CALL	ParseReadSMS_Response
		MOVLW	'3'
		CALL	ParseReadSMS_Response
		MOVLW	'C'
		CALL	ParseReadSMS_Response
		MOVLW	'0'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
;
		MOVLW	'6'
		CALL	ParseReadSMS_Response
		MOVLW	'5'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'9'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'F'
		CALL	ParseReadSMS_Response
		MOVLW	'D'
		CALL	ParseReadSMS_Response
		MOVLW	'7'
		CALL	ParseReadSMS_Response
		MOVLW	'4'
		CALL	ParseReadSMS_Response
		MOVLW	'1'
		CALL	ParseReadSMS_Response
; final <CR><LF>
		MOVLW	CR
		CALL	ParseReadSMS_Response
		MOVLW	LF
		CALL	ParseReadSMS_Response

;		CALL	DecodePDU_All
	BRA	$

	CALL	ME_ParseSMS_StorageInit
	MOVLW	CR
	CALL	ME_ParseSMS_Storage
	MOVLW	LF
	CALL	ME_ParseSMS_Storage
	MOVLW	'+'
	CALL	ME_ParseSMS_Storage
	MOVLW	'C'
	CALL	ME_ParseSMS_Storage
	MOVLW	'P'
	CALL	ME_ParseSMS_Storage
	MOVLW	'M'
	CALL	ME_ParseSMS_Storage
	MOVLW	'S'
	CALL	ME_ParseSMS_Storage
	MOVLW	':'
	CALL	ME_ParseSMS_Storage
	MOVLW	' '
	CALL	ME_ParseSMS_Storage
	MOVLW	'"'
	CALL	ME_ParseSMS_Storage
	MOVLW	'S'
	CALL	ME_ParseSMS_Storage
	MOVLW	'M'
	CALL	ME_ParseSMS_Storage
	MOVLW	'"'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'4'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'1'
	CALL	ME_ParseSMS_Storage
	MOVLW	'0'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'"'
	CALL	ME_ParseSMS_Storage
	MOVLW	'S'
	CALL	ME_ParseSMS_Storage
	MOVLW	'M'
	CALL	ME_ParseSMS_Storage
	MOVLW	'"'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'4'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'1'
	CALL	ME_ParseSMS_Storage
	MOVLW	'0'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'"'
	CALL	ME_ParseSMS_Storage
	MOVLW	'S'
	CALL	ME_ParseSMS_Storage
	MOVLW	'M'
	CALL	ME_ParseSMS_Storage
	MOVLW	'"'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'4'
	CALL	ME_ParseSMS_Storage
	MOVLW	','
	CALL	ME_ParseSMS_Storage
	MOVLW	'1'
	CALL	ME_ParseSMS_Storage
	MOVLW	'0'
	CALL	ME_ParseSMS_Storage
	MOVLW	CR
	CALL	ME_ParseSMS_Storage
	MOVLW	LF
	CALL	ME_ParseSMS_Storage
	MOVLW	CR
	CALL	ME_ParseSMS_Storage
	MOVLW	LF
	CALL	ME_ParseSMS_Storage
	MOVLW	'O'
	CALL	ME_ParseSMS_Storage
	MOVLW	'K'
	CALL	ME_ParseSMS_Storage

	CALL	ProcessUser_Init
aa0:
	CALL	ProcessUser
	BRA	aa0

	CALL	ParseSMS_Init
	MOVLW	CR
	CALL	ParseSMS
	MOVLW	LF
	CALL	ParseSMS
	MOVLW	'+'
	CALL	ParseSMS
	MOVLW	'C'
	CALL	ParseSMS
	MOVLW	'M'
	CALL	ParseSMS
	MOVLW	'G'
	CALL	ParseSMS
	MOVLW	'L'
	CALL	ParseSMS
	MOVLW	':'
	CALL	ParseSMS
	MOVLW	' '
	CALL	ParseSMS
	MOVLW	'2'
	CALL	ParseSMS
	MOVLW	','
	CALL	ParseSMS
	MOVLW	'1'
	CALL	ParseSMS
	MOVLW	','
	CALL	ParseSMS
	MOVLW	','
	CALL	ParseSMS
	MOVLW	'2'
	CALL	ParseSMS
	MOVLW	'5'
	CALL	ParseSMS
	MOVLW	CR
	CALL	ParseSMS
	MOVLW	LF
	CALL	ParseSMS
	BRA	$
#endif
;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
			CLRWDT
			RCALL	ProcessME
			RCALL	ProcessME_LED
			RCALL	ProcessUser
			RCALL	ProcessUserLED
			BRA	MainLoop
;--------------------------------------------------------------------
#INCLUDE	"butt_one.asm"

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
			CALL	SetME_LED_OnTimeout
			CALL	ClearME_LED_ElapsedTime
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetME_LED_OffTimeout:
; check ME_LED_State range
			MOVLW	_MaxME_LED_State
			SUBWF	ME_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetME_LED_OnTimeout_Err	; CommandNumber>=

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
			BTFSC	STATUS,C
			GOTO	SetME_LED_OnTimeout_Err	; CommandNumber>=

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
SetME_LED_OnTimeout_Err:
		MOVLW	_ME_LED_StateOutOfRangeError
		CALL	CriticalError
			RETURN
;--------------------------------------------------------------------
ME_LED_ON_Table:
; 0
			DB	0x00,0x80
			DB	0x00,0x00
; 1
			DB	0x00,0x20
			DB	0x00,0x00
; 2
			DB	0x00,0x04
			DB	0x00,0x00
; 3
			DB	0x00,0x80
			DB	0x00,0x00
; 4
			DB	0xFF,0x00
			DB	0x00,0x00
; 5
			DB	0xE0,0x00
			DB	0x00,0x00
;--------------------------------------------------------------------
ME_LED_OFF_Table:
; 0
			DB	0xFF,0x00
			DB	0x00,0x00
; 1
			DB	0x00,0x20
			DB	0x00,0x00
; 2
			DB	0x00,0x04
			DB	0x00,0x00
; 3
			DB	0xFF,0x00
			DB	0x00,0x00
; 4
			DB	0x00,0x80
			DB	0x00,0x00
; 5
			DB	0xE0,0x00
			DB	0x00,0x00
			
;--------------------------------------------------------------------
UpdateME_LED:
			MOVF	ME_LED_StatePrev,w
			SUBWF	ME_LED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateME_LED_01

			CALL	IncME_LED_ElapsedTime
			CALL	ME_LED_TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ToggleME_LED_T
			RETURN
; force immediate update on status change
UpdateME_LED_01:
			MOVFF	ME_LED_State,ME_LED_StatePrev
;--------------------------------------------------------------------
ToggleME_LED_T:
			CALL	ClearME_LED_ElapsedTime
			BTG	RAMportB,_WhiteLED

			BTFSS	RAMportB,_WhiteLED
			CALL	SetME_LED_OffTimeout
			BTFSC	RAMportB,_WhiteLED
			CALL	SetME_LED_OnTimeout
			GOTO	UpdatePortB
;--------------------------------------------------------------------
WhiteLEDon:
			BSF	LATB,_WhiteLED
			RETURN
;--------------------------------------------------------------------
WhiteLEDoff:
			BCF	LATB,_WhiteLED
			RETURN

;--------------------------------------------------------------------
ProcessUser_Init:
			CALL	SetUSER_InitState
			RETURN
;--------------------------------------------------------------------
; Fixed Timing:
; USER process
ProcessUser:
				MOVLW	_NumberOfUSER_ProcessStates
				SUBWF	USER_ProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				BRA	USER_BranchError		; C=0 if (-)
				MOVF	USER_ProcessState,w
#if _NEXT_CMD_REL==2
				ADDWF	USER_ProcessState,w
#else
		ERROR
#endif
				MOVWF	Offset

				MOVLW	LOW USER_Branch_Table	;
				ADDWF	Offset,f		;
				MOVLW	HIGH USER_Branch_Table
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	Offset,w		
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
_USER_WaitForDisarmState	EQU	($-USER_Branch_Table)/_NEXT_CMD_REL
				BRA	USER_WaitForDisarmState	; 
USER_BranchTable_End		EQU	$
_NumberOfUSER_ProcessStates	EQU	(USER_BranchTable_End-USER_Branch_Table)/_NEXT_CMD_REL
USER_BranchError:		
; System error
				MOVLW	_USER_BranchError	; error code
				GOTO	CriticalError

;--------------------------------------------------------------------
SetUSER_InitState:
				MOVLW	_USER_InitState
				MOVWF	USER_ProcessState
				RETURN
;--------------------------------------------------------------------
USER_InitState:
				CALL	InitArmDisarmButton

				BCF	Flag,_ArmDisarmButtonEntry

				MOVLW	_USER_ReadyState
				MOVWF	USER_ProcessState

				MOVLW	_USER_LED_Ready
				MOVWF	USER_LED_State
				RETURN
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
;	MOVLW	'A'
;	CALL	QT_SendChar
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
;	MOVLW	'R'
;	CALL	QT_SendChar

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
; change to Armed
			MOVLW	_USER_ArmedState
			MOVWF	USER_ProcessState

			MOVLW	_USER_LED_Armed
			MOVWF	USER_LED_State
USER_ActivatedStateRet:
			RETURN
;--------------------------------------------------------------------
USER_ArmedState:
; $$$ Check sensors here
				CALL	CheckArmDisarmButton
				BTFSS	ArmDisarmButtonFlags,_ButtonCurrentlyPressed
				BRA	USER_ArmedState01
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
USER_ArmedState01:
				BCF	Flag,_ArmDisarmButtonEntry
				BRA	USER_ArmedStateRet
USER_ArmedStateRet:
			RETURN
;--------------------------------------------------------------------
USER_WaitForDisarmState:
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
; sends current char to terminal from TTX_Buffer
			CALL	TTX_SendProcess

; check process state change
			MOVF	ME_ProcessStatePrev,w
			SUBWF	ME_ProcessState,w
			BTFSC	STATUS,Z
			BRA	ProcessME_same
; process state changed
		BTFSS	TraceToTerminalFlag,_TraceME_ProcessChange
		BRA	ProcessME_same
; trace this event
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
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
			BRA	ME_BranchError		; C=0 if (-)
			MOVF	ME_ProcessState,w
#if _NEXT_CMD==4
			ADDWF	ME_ProcessState,w
			ADDWF	ME_ProcessState,w
			ADDWF	ME_ProcessState,w
#else
	ERROR
#endif
			MOVWF	Offset

			MOVLW	LOW ME_Branch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH ME_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
ME_Branch_Table:
_ME_InitState			EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_InitState				; 0
_ME_CheckIfAvail01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIfAvail01			; 1
_ME_CheckIfAvail02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIfAvail02			; 
_ME_CheckIfSiemens01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIfSiemens01			; 
_ME_CheckIfSiemens02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIfSiemens02			; 
_ME_CheckModel01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckModel01				; 
_ME_CheckModel02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckModel02				; 
_ME_CheckSW_Rev01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckSW_Rev01			; 
_ME_CheckSW_Rev02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckSW_Rev02			; 
_ME_CheckIMEI_01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIMEI_01				; 
_ME_CheckIMEI_02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIMEI_02				; 
_ME_CheckPIN_Status01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckPIN_Status01			; 
_ME_CheckPIN_Status02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckPIN_Status02			; 
_ME_ReadSIM_CardID_01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_ReadSIM_CardID_01			; 
_ME_ReadSIM_CardID_02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_ReadSIM_CardID_02			; 
_ME_CheckSMS_Format01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckSMS_Format01			; 
_ME_CheckSMS_Format02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckSMS_Format02			; 
_ME_SetSMS_PDU_Mode01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_SetSMS_PDU_Mode01			; 
_ME_SetSMS_PDU_Mode02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_SetSMS_PDU_Mode02			; 
_ME_CheckPrefSMS_Storage01	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckPrefSMS_Storage01		; 
_ME_CheckPrefSMS_Storage02	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckPrefSMS_Storage02		; 
_ME_SetPrefSMS_Storage01	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_SetPrefSMS_Storage01			; 
_ME_SetPrefSMS_Storage02	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_SetPrefSMS_Storage02			; 
_ME_CheckAT_01			EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckAT_01				; 
_ME_CheckAT_02			EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckAT_02				; 
_ME_CheckNetworkReg01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckNetworkReg01			; 
_ME_CheckNetworkReg02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckNetworkReg02			; 
_ME_PrepareNotToGetCallerID_01	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_PrepareNotToGetCallerID_01		; 
_ME_PrepareNotToGetCallerID_02	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_PrepareNotToGetCallerID_02		; 
_ME_PrepareToGetCallerID_01	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_PrepareToGetCallerID_01		; 
_ME_PrepareToGetCallerID_02	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_PrepareToGetCallerID_02		; 
_ME_CheckStatus01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckStatus01			; 
_ME_CheckStatus02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckStatus02			; 
_ME_RingDetect01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_RingDetect01				; 
_ME_RingDetect02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_RingDetect02				; 
_ME_TerminateIncomingCall01	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_TerminateIncomingCall01		; 
_ME_TerminateIncomingCall02	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_TerminateIncomingCall02		; 
_ME_CheckIncomingSMS_01		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIncomingSMS_01			; 
_ME_CheckIncomingSMS_02		EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_CheckIncomingSMS_02			; 
_ME_ReadSMS_01			EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_ReadSMS_01				; 
_ME_ReadSMS_02			EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_ReadSMS_02				; 
_ME_SelectPrefMessageStorage01	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_SelectPrefMessageStorage01		; 
_ME_SelectPrefMessageStorage02	EQU	($-ME_Branch_Table)/_NEXT_CMD
				GOTO	ME_SelectPrefMessageStorage02		; 
ME_BranchTable_End		EQU	$
_NumberOfME_ProcessStates	EQU	(ME_BranchTable_End-ME_Branch_Table)/_NEXT_CMD
ME_BranchError:		
; System error
			MOVLW	_ME_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
SetME_InitState:
			MOVLW	_ME_InitState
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed

			BRA	ME_CheckIfSiemens02t
ME_CheckIfSiemensOk:
; change state
			MOVLW	_ME_CheckModel01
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
			MOVLW	_Answer24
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
;			CALL	ME_VerifyAnswer
;			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; OK detected
			BRA	ME_ReadSIM_CardID_02t
ME_ReadSIM_CardID_02_OK:
; change state
			MOVLW	_ME_CheckSMS_Format01
			CALL	SetME_ProcessState
; initialize variables
			MOVLW	0x01
			MOVWF	SMS_ReadIndex
			CALL	InitSMS_ReadBuffer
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
			MOVLW	_ME_CheckNetworkReg01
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
			MOVLW	_ME_CheckNetworkReg01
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

			CALL	ME_SetWaitDataTimeout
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
			MOVLW	_ME_CheckNetworkReg01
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

			RCALL	ParseNetworkRegInit
			BCF	Flag,_ME_NetworkRegOK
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
		RCALL	ParseNetworkReg
		BTFSC	STATUS,Z
		BRA	ME_CheckNetworkReg02b	; registered in network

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
			MOVLW	_ME_PrepareNotToGetCallerID_01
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
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
			CALL	ME_VerifyAnswer
			BTFSC	STATUS,Z
			BRA	ME_PrepareNotToGetCallerID_02b	; string detected
ME_PrepareNotToGetCallerID_02a:
			BRA	ME_PrepareNotToGetCallerID_02r
ME_PrepareNotToGetCallerID_02b:
; change state
;			MOVLW	_ME_CheckStatus01
;			CALL	SetME_ProcessState

;			BRA	ME_PrepareNotToGetCallerID02_Ret
		BRA	ME_PrepareNotToGetCallerID_02c
ME_PrepareNotToGetCallerID_02r:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_PrepareNotToGetCallerID02_Ret	; continue to wait
; timeout
; cannot deactivate Caller ID functionality
; continue anyway
; change state
ME_PrepareNotToGetCallerID_02c:		; external entry 
			MOVLW	_ME_CheckStatus01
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
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
			MOVLW	_AnswerIncomingCall
			CALL	ME_VerifyAnswerInit
			BCF	Flag,_ME_AnswerRing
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
			CALL	GetByteFromRX_Queue
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
; check if incoming ring detected
			BTFSC	Flag,_ME_AnswerRing
			BRA	ME_CheckStatus02_OK
; continue anyway
; change state
			MOVLW	_ME_CheckIncomingSMS_01	;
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
			CALL	GetNumberOfCallingParty
			BNZ	ME_RingDetect01c
; number detected
;		CALL	PrintCallingPartyNumber
ME_RingDetect01c:
			CALL	RingDetect
			BTFSC	STATUS,Z
			BRA	ME_RingDetect01b	; ring detected
;ME_RingDetect01a:
			BRA	ME_RingDetect01ae	;_Ret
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
		BTFSS	ME_Flags,_CallingPartyIdentified
		BRA	ME_RingDetect01x
; number detected
		CALL	PrintCallingPartyNumber
		CALL	GetNumberOfCallingPartyInit
ME_RingDetect01x:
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
		CALL	GetNumberOfCallingParty
		BNZ	ME_RingDetect02c
; number detected
;		CALL	PrintCallingPartyNumber
ME_RingDetect02c:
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
			MOVLW	_ME_CheckIncomingSMS_01	;
			CALL	SetME_ProcessState
			BRA	ME_TerminateIncomingCall02_Ret
ME_TerminateIncomingCall02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckIncomingSMS_01:
; do nothing
			MOVLW	_ME_CheckIncomingSMS_02
			CALL	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_CheckIncomingSMS_02:
			MOVLW	_ME_ReadSMS_01
			CALL	SetME_ProcessState
			RETURN

;--------------------------------------------------------------------
InitSMS_ReadBuffer:
			MOVLW	_SMS_Unknown
			MOVWF	SMS_StateBuffer+0
			MOVWF	SMS_StateBuffer+1
			MOVWF	SMS_StateBuffer+2
			MOVWF	SMS_StateBuffer+3
			MOVWF	SMS_StateBuffer+4
			MOVWF	SMS_StateBuffer+5
			MOVWF	SMS_StateBuffer+6
			MOVWF	SMS_StateBuffer+7
			MOVWF	SMS_StateBuffer+8
			MOVWF	SMS_StateBuffer+9
			RETURN
;--------------------------------------------------------------------
; in: SMS_ReadIndex
; out: W: SMS_State
GetSMS_ReadBufferState:
		LFSR	FSR2,SMS_StateBuffer
;			MOVLW	HIGH	SMS_StateBuffer
;			MOVWF	FSR2H
;			MOVLW	LOW	SMS_StateBuffer
;			MOVWF	FSR2L
			MOVF	SMS_ReadIndex,w
			ADDWF	FSR2L,f
			BTFSC	STATUS,C
			INCF	FSR2H,f
			MOVF	INDF2,w
			RETURN

;--------------------------------------------------------------------
; in: SMS_ReadIndex
; in: W: SMS_State
SetSMS_ReadBufferState:
			MOVWf	temp
		LFSR	FSR2,SMS_StateBuffer
;			MOVLW	HIGH	SMS_StateBuffer
;			MOVWF	FSR2H
;			MOVLW	LOW	SMS_StateBuffer
;			MOVWF	FSR2L
			MOVF	SMS_ReadIndex,w
			ADDWF	FSR2L,f
			BTFSC	STATUS,C
			INCF	FSR2H,f
			MOVF	temp,w
			MOVWF	INDF2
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
; Prepare SMS index (1..10)
;		MOVLW	0x05
;		MOVWF	SMS_Index
; increment byte. if byte>max then clear
	INCF	SMS_ReadIndex,f
	MOVF	SMS_ReadIndex,w
	SUBLW	D'10'
	MOVLW	0x01
	BTFSS	STATUS,C
	MOVWF	SMS_ReadIndex

		MOVLW	D'38'
		CALL	SendCommandToME
		BTFSC	STATUS,Z
		BRA	ME_ReadSMS_01_Err
; send index
		RCALL	SendSMS_ReadIndex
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
		CALL	QT_SendChar
			CALL	ParseReadSMS_Response
			BTFSC	STATUS,Z
			BSF	ME_Flags,_Passed	; SMS detected (non-zero length)

			BRA	ME_ReadSMS_02t
ME_ReadSMS_02_Nothing:
			CALL	NoME_Response
			BRA	ME_ReadSMS_02_Ret
ME_ReadSMS_02_OK:
; change state
	CALL	PrintSMSC_Number
	CALL	PDU_Decode
			MOVLW	_ME_CheckNetworkReg01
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
; change state
			MOVLW	_ME_CheckAT_01
			CALL	SetME_ProcessState
			BRA	ME_ReadSMS_02_Ret
ME_ReadSMS_02_Ret:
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
		BTFSC	TraceToTerminalFlag,_TraceME_Responses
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
			MOVLW	_ME_CheckNetworkReg01	; $$$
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
			RETURN

;--------------------------------------------------------------------
; in: CallingPartyNumberBuffer
; in: GNCP_NumberLength
PrintCallingPartyNumber:
		MOVLW	'>'
		CALL	QT_SendChar
	LFSR	FSR2,CallngPartyNumberBuffer
;		MOVLW	HIGH	CallngPartyNumberBuffer
;		MOVWF	FSR2H
;		MOVLW	LOW	CallngPartyNumberBuffer
;		MOVWF	FSR2L

		MOVF	GNCP_NumberLength,w
		MOVWF	ByteCounter
PrintCallingPartyNumber01:
		MOVF	POSTINC2,w
		CALL	QT_SendChar
		DECFSZ	ByteCounter,f
		BRA	PrintCallingPartyNumber01
		MOVLW	CR
		CALL	QT_SendChar
		MOVLW	LF
		CALL	QT_SendChar
			RETURN
;--------------------------------------------------------------------
; in: SMS_ServCenterNumber
PrintSMSC_Number:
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

		LFSR	FSR1,SMS_ServCenterNumber
;		MOVLW	HIGH	SMS_ServCenterNumber
;		MOVWF	FSR1H
;		MOVLW	LOW	SMS_ServCenterNumber
;		MOVWF	FSR1L
PrintSMSC_Number01:
		MOVF	POSTINC1,w
		IORLW	0x00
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
		IORLW	0x00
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
; Sends command to ME and gets response
; Returns on timeout (when no new data received) 
; or on error (RX queue overflow)
; in: W: ME command number
; out: zero flag is set if error
; out: RX char buffer
ME_SendCmdGetResp:
			CALL	SendCommandToME
			BTFSC	STATUS,Z
			BRA	ME_SendCmdGetRespErr

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
ME_SendCmdGetResp01:
			CLRWDT
; remember previous value of RX queue length
			MOVF	RX_ByteCounterH,w
			MOVWF	PrevRX_ByteCounterH
			MOVF	RX_ByteCounterL,w
			MOVWF	PrevRX_ByteCounterL
; *
; send/receive
			CALL	RX_TX
; check for new data
			MOVF	RX_ByteCounterL,w
			SUBWF	PrevRX_ByteCounterL,w
			BTFSS	STATUS,Z
			BRA	ME_SendCmdGetResp02
			MOVF	RX_ByteCounterH,w
			SUBWF	PrevRX_ByteCounterH,w
			BTFSS	STATUS,Z
			BRA	ME_SendCmdGetResp02
; no new data
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			BRA	ME_SendCmdGetResp01
; timeout
			BRA	ME_SendCmdGetRespFin
ME_SendCmdGetResp02:
;NewData
; reset time
			CALL	ME_ClearElapsedTime
			BRA	ME_SendCmdGetResp01
ME_SendCmdGetRespFin:
			BCF	STATUS,Z
			RETLW	0x01
ME_SendCmdGetRespErr:
		MOVLW	_SendError02
		CALL	CriticalError
			BSF	STATUS,Z
			RETLW	0x00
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
; in: OK_DetectStatus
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
			CALL	ParseNetworkRegBr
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
			BTFSC	STATUS,C
			BRA	PNR_BranchError		; C=0 if (-)
			MOVF	PNR_State,w
#if _NEXT_CMD_REL==2
			ADDWF	PNR_State,w
#else
	ERROR
#endif
			MOVWF	Offset

			MOVLW	LOW PNR_Branch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH PNR_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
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
			GOTO	CriticalError

;--------------------------------------------------------------------
PNR_ParsePrefix:
; verify current char
			CALL	GetPNR_Char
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
			CALL	GetPNR_Char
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
			MOVLW	0x00
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'+'
			MOVLW	0x03
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'C'
			MOVLW	0x04
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'R'
			MOVLW	0x05
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'E'
			MOVLW	0x06
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'G'
			MOVLW	0x07
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	':'
			MOVLW	0x08
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	' '
			MOVLW	0x09
			SUBWF	PNR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	0x00
			RETLW	0xFF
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
; in: w='0'..'9', 'A'..'F' (valid range)
; out:	w=0x00.. 0x09, 0x0A..0x0F
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertCharToHex:
			MOVWF	temp
			SUBLW	'0'-1
			BTFSC	STATUS,C
			BRA	ConvertDialCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			BRA	ConvertDialCharToDigitErr
			MOVLW	'0'
			SUBWF	temp,w
ConvertDialCharToDigitRet:
			BCF	STATUS,Z
			RETURN
ConvertDialCharToDigitErr:
			MOVF	temp,w
			SUBLW	'A'-1
			BTFSC	STATUS,C
			BRA	ConvertDialCharToDigitErr1
			MOVF	temp,w

			SUBLW	'F'
			BTFSS	STATUS,C
			BRA	ConvertDialCharToDigitErr1
			MOVLW	'A'
			SUBWF	temp,w
			ADDLW	0x0A
			BRA	ConvertDialCharToDigitRet
ConvertDialCharToDigitErr1:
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
			MOVWF	Offset

			MOVLW	LOW SMSR_Branch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH SMSR_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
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
; out: W: expected char (depending on PNR_CharOffset)
; <CR><LF>+CMGR:' '
GetSMSR_Char:
			MOVLW	0x00
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'+'
			MOVLW	0x03
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'C'
			MOVLW	0x04
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'M'
			MOVLW	0x05
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'G'
			MOVLW	0x06
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'R'
			MOVLW	0x07
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	':'
			MOVLW	0x08
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	' '
			MOVLW	0x09
			SUBWF	SMSR_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	0x00
			RETLW	0xFF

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
		MOVLW	HIGH	SMS_ServCenterNumber
		MOVWF	FSR1H
		MOVLW	LOW	SMS_ServCenterNumber
		MOVWF	FSR1L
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
; place current char to PDU buffer (as a hex digit)
	MOVF	SMSR_TempChar,w
	CALL	ConvertCharToHex
	BZ	SMSR_ParsePDU_NotHEX_Error
	MOVWF	HexValue

;
			MOVF	PDU_DataBufferPointerH,w
			MOVWF	FSR2H
			MOVF	PDU_DataBufferPointerL,w
			MOVWF	FSR2L
			MOVF	SMSR_TempChar,w
; 
; check where to place current hex digit (bits 7..4 or 3..0)
; prepare '0' bits
	MOVLW	0xF0
	BTFSC	ME_Flags,_LowOrHigh
	MOVLW	0x0F
	ANDWF	INDF2,f
; 
	BTFSC	ME_Flags,_LowOrHigh
	SWAPF	HexValue,f
	MOVF	HexValue,w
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
			MOVWF	Offset

			MOVLW	LOW SMSS_Branch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH SMSS_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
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
			GOTO	CriticalError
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
; out: W: expected char (depending on PNR_CharOffset)
; <CR><LF>+CPMS:' '
GetSMSS_Char:
			MOVLW	0x00
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'+'
			MOVLW	0x03
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'C'
			MOVLW	0x04
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'P'
			MOVLW	0x05
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'M'
			MOVLW	0x06
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'S'
			MOVLW	0x07
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	':'
			MOVLW	0x08
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	' '
			MOVLW	0x09
			SUBWF	SMSS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	0x00
			RETLW	0xFF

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
			MOVWF	GNCP_CharOffset
			BCF	ME_Flags,_CallingPartyIdentified
			MOVLW	_GNCP_PrefixDet
			MOVWF	GNCP_State
			BCF	ME_Flags,_CallingPartyIdentified
			RETURN
;--------------------------------------------------------------------
_GNCP_PrefixDet		EQU	0x00
_GNCP_GetNumber		EQU	0x01
_GNCP_Success		EQU	0x02
_GNCP_Fail		EQU	0x03
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_Flags(_CallingPartyIdentified) - sets if needed
; out: zero flag is set if calling party number detected
GetNumberOfCallingParty:
			MOVWF	GNCP_Temp
; check state
			MOVLW	_GNCP_PrefixDet
			SUBWF	GNCP_State,w
			BTFSS	STATUS,Z
			BRA	GetNumberOfCallingPartyC1
; verify prefix <CR><LF>+CLIP:<Space>
; verify Status
			MOVLW	_GNCP_DataLength
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,C
			BRA	GetNumberOfCallingPartyOk	; RingDetectStatus>=_RingDataLength

			RCALL	GetNCP_Char
			SUBWF	GNCP_Temp,w
			BTFSS	STATUS,Z
			BRA	GetNumberOfCallingPartyNC
; 
GetNumberOfCallingParty01:
			INCF	GNCP_CharOffset,f
; check if we have verified all buffer
			MOVLW	_GNCP_DataLength
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,C
			BRA	GetNumberOfCallingPartyOkP

			BRA	GetNumberOfCallingPartyNone
GetNumberOfCallingPartyC1:
; check state
			MOVLW	_GNCP_GetNumber
			SUBWF	GNCP_State,w
			BTFSS	STATUS,Z
			BRA	GetNumberOfCallingPartyC2
; verify number and place it to CallngPartyNumberBuffer
; (format is '+'apppnnnnnnn)
; check for allowable '+','0'..'9'
			MOVLW	'+'
			SUBWF	GNCP_Temp,w
			BZ	GNCP_02
			MOVLW	'0'
			SUBWF	GNCP_Temp,w
			BNC	GNCP_02_Fin
			MOVLW	'9'+1
			SUBWF	GNCP_Temp,w
			BC	GNCP_02_Fin
; number char verified ok
; place it to memory
GNCP_02:
			INCF	GNCP_NumberLength,f
; verify number buffer length
			MOVLW	_CallngPartyNumberBufferLength+1
			SUBWF	GNCP_NumberLength,w
			BNC	GNCP_02_OK	; <
; number buffer overflow
			DECF	GNCP_NumberLength,f
		MOVLW	_GNCP_NumberBufferOverflow
		CALL	CriticalError
			BRA	GNCP_02_Fin
GNCP_02_OK:
	LFSR	FSR2,CallngPartyNumberBuffer
;			MOVLW	HIGH	CallngPartyNumberBuffer
;			MOVWF	FSR2H
;			MOVLW	LOW	CallngPartyNumberBuffer
;			MOVWF	FSR2L
			DECF	GNCP_NumberLength,w
			ADDWF	FSR2L,f
			BTFSC	STATUS,C
			INCF	FSR2H,f
; place char
			MOVF	GNCP_Temp,w
			MOVWF	INDF2
			BRA	GetNumberOfCallingPartyNone
GNCP_02_Fin:
;  check number length
			MOVF	GNCP_NumberLength,f
			BTFSS	STATUS,Z
			BRA	GetNumberOfCallingPartyOk
			MOVLW	_GNCP_Fail
			MOVWF	GNCP_State
			BRA	GetNumberOfCallingPartyNone

GetNumberOfCallingPartyC2:
			MOVLW	_GNCP_Success
			SUBWF	GNCP_State,w
			BTFSS	STATUS,Z
			BRA	GetNumberOfCallingPartyC3
; success - return zero flag set
			BRA	GetNumberOfCallingPartyRetOk
GetNumberOfCallingPartyC3:
			MOVLW	_GNCP_Fail
			SUBWF	GNCP_State,w
			BTFSS	STATUS,Z
			BRA	GetNumberOfCallingPartyC4
; failure - return nothing
			BRA	GetNumberOfCallingPartyNone
GetNumberOfCallingPartyC4:
; incorrect GNCP State - should never happen
		MOVLW	_GNCP_StateOutOfRange
		CALL	CriticalError
			BRA	GetNumberOfCallingPartyNone
GetNumberOfCallingPartyOkP:
; prefix detected OK, prepare to get the number
			MOVLW	_GNCP_GetNumber
			MOVWF	GNCP_State
			CLRF	GNCP_NumberLength
			BRA	GetNumberOfCallingPartyNone
GetNumberOfCallingPartyOk:
		MOVLW	_GNCP_Success
		MOVWF	GNCP_State
; 
			BSF	ME_Flags,_CallingPartyIdentified
GetNumberOfCallingPartyRetOk:
			MOVF	GNCP_Temp,w	; return W
			BSF	STATUS,Z
			RETURN
GetNumberOfCallingPartyNC:
			CLRF	GNCP_CharOffset
; try to verify as the first char
			RCALL	GetNCP_Char
			SUBWF	GNCP_Temp,w
			BTFSC	STATUS,Z
			BRA	GetNumberOfCallingParty01
			CLRF	GNCP_CharOffset
GetNumberOfCallingPartyNone:
			MOVF	GNCP_Temp,w	; return W
			BCF	STATUS,Z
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
ME_GetNCP_CharTable:
			DB	CR,LF
			DB	'+','C'
			DB	'L','I'
			DB	'P',':'
			DB	' ',0x00
;--------------------------------------------------------------------
_GNCP_DataLength	EQU	0x09

#if 0
			MOVLW	0x00
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'+'
			MOVLW	0x03
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'C'
			MOVLW	0x04
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'L'
			MOVLW	0x05
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'I'
			MOVLW	0x06
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'P'
			MOVLW	0x07
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	':'
			MOVLW	0x08
			SUBWF	GNCP_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	' '
			RETLW	0xFF
#endif
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_Flags(_RingDetected,_AnswerNeeded) - sets if needed
; out: zero flag is set if ring detected
RingDetect:
			MOVWF	RingDataTemp
; verify Status
			MOVLW	_RingDataLength
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,C
			BRA	RingDetectOk	; RingDetectStatus>=_RingDataLength

			RCALL	GetRingChar
			SUBWF	RingDataTemp,w
			BTFSS	STATUS,Z
			BRA	RingDetectNoneC
; 
RingDetect01:
			INCF	RingDetectStatus,f
; check if we have verified all buffer
			MOVLW	_RingDataLength
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,C
			BRA	RingDetectOk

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
			BTFSC	STATUS,Z
			BRA	RingDetect01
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

#if 0
			MOVLW	0x00
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'R'
			MOVLW	0x03
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'I'
			MOVLW	0x04
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'N'
			MOVLW	0x05
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	'G'
			MOVLW	0x06
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x07
			SUBWF	RingDetectStatus,w
			BTFSC	STATUS,Z
			RETLW	LF
			RETLW	0xFF
#endif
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
#include		"rs232sw.asm"

;--------------------------------------------------------------------
;#include		"ser_hw02.asm"
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'19200'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
#define SPBRG_VALUE	D'23'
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
#if 0
; hardware interrupts
		BSF	PIE1,RCIE
#else
		BCF	PIE1,RCIE
#endif

; enable reception (Continuous Receive Enable bit)
		BSF	RCSTA,CREN	;

; if interrupts used
; set TXIE
#if 0
; hardware interrupts
		BSF	PIE1,TXIE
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
; sends/receives data
; should be called often enough
; out: zero flag is set if RX/TX buffer overflow (or error condition)
RX_TX:
#if 1
; check if we have something to send
			CALL	TX_QeueStatus
			BTFSC	STATUS,Z
			GOTO	RX_TX_NothingToSend
; send current byte from TX_Queue if we can
			CALL	HW_SerialCheckTX_Status
			BTFSS	STATUS,Z
			GOTO	RX_TX_01
			CALL	GetByteFromTX_Queue
			BTFSC	STATUS,Z
			GOTO	RX_TX_Err01
			CALL	HW_SerialSendByte
		BTFSC	TraceToTerminalFlag,_TraceME_Commands
		CALL	QT_SendChar
#if 0
; Wait while current byte is sent - not a good idea to use
SendWait:
			CALL	HW_SerialCheckTSR_Status
			BTFSS	STATUS,Z
			GOTO	SendWait
#endif
			GOTO	RX_TX_01
RX_TX_Err01:
; should never happen
		MOVLW	_RX_TX_ShouldNeverHappenError
		CALL	CriticalError
			GOTO	RX_TX_Error
;			GOTO	RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif
#if 1
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		GOTO	RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
		BTFSS	Flag,_ME_RX_Performance
		BRA	RX_TX_01ss
		MOVLW	_ME_RX_PossibleDataLoss
		CALL	CriticalError
RX_TX_01ss:
		BSF	Flag,_ME_RX_Performance

		MOVF	RCSTA,w
		MOVWF	ErrorCode
		CALL	HW_SerialReceiveByte
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			CALL	AddByteToRX_Queue
			BTFSC	STATUS,Z
			GOTO	RX_TX_Err01
		BTFSC	Flag,_RX_Error
		GOTO	RX_TX_Error
RX_DataNotReceived:
; reset flag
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
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
		MOVWF	KeepW_Send
		CALL	HW_SerialSendByte
HW_SerialSendByteW_01:
		CALL	HW_SerialCheckTX_Status
		BTFSS	STATUS,Z
		GOTO	HW_SerialSendByteW_01
; data sent
		MOVF	KeepW_Send,w
		RETURN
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
AddByteToTX_Queue:
		MOVWF	temp
; check if we have available space in the TX queue
		MOVF	TX_ByteCounterH,w
		SUBLW	HIGH	(_TX_DataBufferLength-1)
		BTFSS	STATUS,Z
		BRA	Add_QT01
		MOVF	TX_ByteCounterL,w
		SUBLW	LOW	(_TX_DataBufferLength-1)
Add_QT01:
		BTFSS	STATUS,C
		BRA	AddByteToTX_QueueErr	; _TX_BufferLength-1<length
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
		BTFSS	STATUS,Z
		BRA	Add_QT02
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_QT02:
		BTFSS	STATUS,C
		BRA	AddByteToTX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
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
		MOVF	temp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToTX_QueueErr:
#if 1
	MOVLW	_TX_QueueOverflowError
	CALL	CriticalError
#endif
		MOVF	temp,w
		BSF	STATUS,Z
		RETLW	0x00

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromTX_Queue:
; check if have something in the RX queue
		CALL	TX_QeueStatus
		BTFSS	STATUS,Z
		BRA	GetByteFromTX_Queue01
; error (empty queue)
GetByteFromTX_Error:
		MOVLW	0x00
		BSF	STATUS,Z
		BRA	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:
		MOVF	TX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	TX_DataPointerL,w
		MOVWF	FSR2L
; check buffer circle
		MOVLW	HIGH	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2H,w
		BTFSS	STATUS,Z
		BRA	ChkTX01
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkTX01:
		BTFSS	STATUS,C
		BRA	GetByteFromTX_Queue02	; FSR<(TX_Buffer+_RX_BufferLength)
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
		BTFSS	STATUS,Z
		BRA	ChkTX02
		MOVLW	LOW	(TX_DataBuffer+_TX_DataBufferLength)	; *
		SUBWF	TX_DataPointerL,w
ChkTX02:
		BTFSS	STATUS,C
		BRA	GetByteFromTX_Queue03	; TX_DataPointer<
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
;#in: W: data
; out: zero flag is set if error (queue overflow)
AddByteToRX_Queue:
		MOVWF	temp
; check if we have available space in the RX queue
		MOVF	RX_ByteCounterH,w
		SUBLW	HIGH	(_RX_DataBufferLength-1)
		BTFSS	STATUS,Z
		BRA	Add_Q01
		MOVF	RX_ByteCounterL,w
		SUBLW	LOW	(_RX_DataBufferLength-1)
Add_Q01:
		BTFSS	STATUS,C
		BRA	AddByteToRX_QueueErr	; _RX_BufferLength-1<length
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
		BTFSS	STATUS,Z
		BRA	Add_Q02
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2L,w
Add_Q02:
		BTFSS	STATUS,C
		BRA	AddByteToRX_Queue02	; FSR<RX_Buffer+_RX_BufferLength
; select desired position
		MOVLW	LOW	_RX_DataBufferLength
		SUBWF	FSR2L,f
		MOVLW	HIGH	_RX_DataBufferLength
		SUBWFB	FSR2H,f
AddByteToRX_Queue02:
; place data there
		MOVF	temp,w
		MOVWF	INDF2
; increment counter
		INCF	RX_ByteCounterL,f
		BTFSC	STATUS,Z
		INCF	RX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
		MOVF	temp,w
		BCF	STATUS,Z	; ok
		RETURN
AddByteToRX_QueueErr:
#if 1
	MOVLW	_RX_QueueOverflowError
	CALL	CriticalError
#endif
		MOVF	temp,w
		BSF	STATUS,Z
		RETLW	0x00

;--------------------------------------------------------------------
; out: W: data
; out: zero flag is set if error (empty queue)
GetByteFromRX_Queue:
; check if have something in the RX queue
		CALL	RX_QeueStatus
		BTFSS	STATUS,Z
		BRA	GetByteFromRX_Queue01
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
		BTFSS	STATUS,Z
		BRA	ChkRX01
		MOVLW	LOW	(RX_DataBuffer+_RX_DataBufferLength)	; *
		SUBWF	FSR2L,w
ChkRX01:
		BTFSS	STATUS,C
		BRA	GetByteFromRX_Queue02	; FSR<(RX_Buffer+_RX_BufferLength)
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
		BTFSS	STATUS,Z
		BRA	ChkRX02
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
		BTFSS	STATUS,Z
		BRA	GetByteFromRX_Ok
		MOVLW	0xFF
		SUBWF	RX_ByteCounterL,w
		BTFSC	STATUS,Z
		BRA	GetByteFromRX_Error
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
; Connects source voltage to ADC (resistors) (12VDC)
ConnectAN0:
			BSF	RAMportB,_VC
			GOTO	UpdatePortB
;--------------------------------------------------------------------
; Disconnects ADC resistors from source voltage (12VDC)
DisconnectAN0:
			BCF	RAMportB,_VC
			GOTO	UpdatePortB

;--------------------------------------------------------------------
; set ME charge voltage (+5V DC)
ME_ChargeOn:
			BSF	RAMportA,_ME_ChargeEnable
			GOTO	UpdatePortA
;--------------------------------------------------------------------
; turn off ME charge voltage (+5V DC)
ME_ChargeOff:
			BCF	RAMportA,_ME_ChargeEnable
			GOTO	UpdatePortA
;--------------------------------------------------------------------
UpdateUSER_LED_Init:
			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			RCALL	SetUSER_LED_OnTimeout
			RCALL	ClearUSER_LED_ElapsedTime
			RETURN

;--------------------------------------------------------------------
BlueLEDon:
			BCF	RAMportA,_NotBlueLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
BlueLEDoff:
			BSF	RAMportA,_NotBlueLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;#include		"timeout.asm"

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
		CALL	CriticalError
			RETURN
;--------------------------------------------------------------------
USER_LED_ON_Table:
; 0
			DB	0x01,0x00
			DB	0x00,0x00
; 1
			DB	0x02,0x00
			DB	0x00,0x00
; 2
			DB	0x01,0x13
			DB	0x00,0x00
; 3
			DB	0x00,0x14	; about 1 sec
			DB	0x00,0x00
; 4
			DB	0x00,0x20
			DB	0x00,0x00
; 5
			DB	0x00,0x10
			DB	0x00,0x00
; 6
			DB	0x00,0x04
			DB	0x00,0x00
;--------------------------------------------------------------------
USER_LED_OFF_Table:
; 0
			DB	0xFF,0xFF
			DB	0xFF,0x00
; 1
			DB	0xFF,0x1F
			DB	0x00,0x00
; 2
			DB	0xFE,0x00
			DB	0x00,0x00
; 3
			DB	0x00,0x28
			DB	0x00,0x00
; 4
			DB	0x00,0x40
			DB	0x00,0x00
; 5
			DB	0x00,0x10
			DB	0x00,0x00
; 6
			DB	0x00,0x04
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
			BTG	RAMportA,_NotBlueLED

			BTFSC	RAMportA,_NotBlueLED
			CALL	SetUSER_LED_OffTimeout
			BTFSS	RAMportA,_NotBlueLED
			CALL	SetUSER_LED_OnTimeout
			GOTO	UpdatePortA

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
; Fixed timing: 25 cycles (incl. CALL)
USER_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	USER_LED_TimeoutG,w		;
			SUBWF	USER_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	UserLED_TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	UserLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	USER_LED_TimeoutH,w		;
			SUBWF	USER_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	UserLED_TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	UserLED_CompareL
			GOTO	UserLED_Timeout01		; ElapsedTimeH>SpecifiedTimeH
UserLED_Timeout01:
			BRA	$+_NEXT_CMD_REL
			GOTO	UserLED_Timeout
UserLED_TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
UserLED_TE_ExitG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
UserLED_TE_Exit01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
			GOTO	UserLED_TE_Exit
UserLED_CompareL:
; Compare lower bytes
			MOVF	USER_LED_TimeoutL,W		;
			SUBWF	USER_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	UserLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
UserLED_Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
UserLED_TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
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
			GOTO	ME_LED_IE0
			INCFSZ	ME_LED_ElapsedTimeH,f
			GOTO	IncME_LED_ElapsedTimeRet
			INCF	ME_LED_ElapsedTimeG,f
			RETURN
ME_LED_IE0:
			GOTO	IncME_LED_ElapsedTimeRet
IncME_LED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
ME_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_LED_TimeoutG,w		;
			SUBWF	ME_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	ME_LED_TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	ME_LED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	ME_LED_TimeoutH,w		;
			SUBWF	ME_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	ME_LED_TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	ME_LED_CompareL
			GOTO	ME_LED_Timeout01		; ElapsedTimeH>SpecifiedTimeH
ME_LED_Timeout01:
			BRA	$+_NEXT_CMD_REL
			GOTO	ME_LED_Timeout
ME_LED_TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
ME_LED_TE_ExitG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
ME_LED_TE_Exit01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
			GOTO	ME_LED_TE_Exit
ME_LED_CompareL:
; Compare lower bytes
			MOVF	ME_LED_TimeoutL,W		;
			SUBWF	ME_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	ME_LED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
ME_LED_Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
ME_LED_TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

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
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			BRA	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			BRA	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			BRA	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			BRA	CompareL
			BRA	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			BRA	$+_NEXT_CMD_REL
			BRA	Timeout
TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
TE_ExitG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
TE_Exit01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
			BRA	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			BRA	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeoutShort	EQU	D'2000'		;
_ME_WaitDataTimeoutShortG	EQU	D'0'
ME_SetWaitDataTimeoutShort:
			MOVLW	_ME_WaitDataTimeoutShortG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeoutShort
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeoutShort
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeout		EQU	D'8000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
ME_SetWaitDataTimeout:
			MOVLW	_ME_WaitDataTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
_ME_RingLED_Timeout		EQU	D'12000'		;
_ME_RingLEDTimeoutG		EQU	D'0'
ME_RingLED_Timeout:
			MOVLW	_ME_RingLEDTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_RingLED_Timeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_RingLED_Timeout
			MOVWF	ME_TimeoutL
			RETURN

;--------------------------------------------------------------------
_ME_WaitRingTimeout		EQU	D'0000'		;
_ME_WaitRingTimeoutG		EQU	D'3'
ME_WaitRingTimeout:
			MOVLW	_ME_WaitRingTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitRingTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitRingTimeout
			MOVWF	ME_TimeoutL
			RETURN

; end of timeout.asm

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
; Fixed timing: 25 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_TimeoutG,w		;
			SUBWF	ME_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			BRA	ME_TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			BRA	ME_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	ME_TimeoutH,w		;
			SUBWF	ME_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			BRA	ME_TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			BRA	ME_CompareL
			BRA	ME_Timeout01		; ElapsedTimeH>SpecifiedTimeH
ME_Timeout01:
			BRA	$+_NEXT_CMD_REL
			BRA	ME_Timeout
ME_TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
ME_TE_ExitG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
ME_TE_Exit01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
			BRA	ME_TE_Exit
ME_CompareL:
; Compare lower bytes
			MOVF	ME_TimeoutL,W		;
			SUBWF	ME_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			BRA	ME_TE_Exit
			NOP
; If ME_ElapsedTime>ME_Timeout Value then we're here
ME_Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
ME_TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
_USER_ActivatedTimeout	EQU	D'2492'		;
_USER_ActivatedTimeoutG	EQU	D'2'
USER_ActivatedTimeout:
			MOVLW	_USER_ActivatedTimeoutG
			MOVWF	USER_TimeoutG
			MOVLW	HIGH	_USER_ActivatedTimeout
			MOVWF	USER_TimeoutH
			MOVLW	LOW	_USER_ActivatedTimeout
			MOVWF	USER_TimeoutL
			RETURN

;--------------------------------------------------------------------
_USER_AlarmTimeout	EQU	D'2492'		;
_USER_AlarmTimeoutG	EQU	D'2'
USER_AlarmTimeout:
			MOVLW	_USER_AlarmTimeoutG
			MOVWF	USER_TimeoutG
			MOVLW	HIGH	_USER_AlarmTimeout
			MOVWF	USER_TimeoutH
			MOVLW	LOW	_USER_AlarmTimeout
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
; Fixed timing: 25 cycles (incl. CALL)
USER_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	USER_TimeoutG,w		;
			SUBWF	USER_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			BRA	USER_TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			BRA	USER_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	USER_TimeoutH,w		;
			SUBWF	USER_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			BRA	USER_TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			BRA	USER_CompareL
			BRA	USER_Timeout01		; ElapsedTimeH>SpecifiedTimeH
USER_Timeout01:
			BRA	$+_NEXT_CMD_REL
			BRA	USER_Timeout
USER_TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
USER_TE_ExitG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
USER_TE_Exit01:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			NOP
			BRA	USER_TE_Exit
USER_CompareL:
; Compare lower bytes
			MOVF	USER_TimeoutL,W		;
			SUBWF	USER_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			BRA	USER_TE_Exit
			NOP
; If USER_ElapsedTime>USER_Timeout Value then we're here
USER_Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
USER_TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
; Check if it is powerup or 'warm' reset condition
; Flash the LED accordingly:
; cold: (..), warm: (-...)
CheckStartupType:
			MOVLW	HIGH	_RAM_Checksum
			SUBWF	RAM_ChecksumH,w
			BTFSS	STATUS,Z
			GOTO	CheckStartupTypeCold
			MOVLW	LOW	_RAM_Checksum
			SUBWF	RAM_ChecksumL,w
			BTFSS	STATUS,Z
			GOTO	CheckStartupTypeCold
; RAM checksum OK - it it warm reset (WDT or BOR etc).
			BRA	StartupErrorFlashLED
; incorrect checksum - update it
CheckStartupTypeCold:
			MOVLW	HIGH	_RAM_Checksum
			MOVWF	RAM_ChecksumH
			MOVLW	LOW	_RAM_Checksum
			MOVWF	RAM_ChecksumL
			BRA	StartupOkFlashLED

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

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
			RCALL	BlueLEDoff
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	BlueLEDon
			RCALL	Delay200ms
			RCALL	BlueLEDoff
			RCALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
LongFlash:
			RCALL	BlueLEDon
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	Delay200ms
			RCALL	BlueLEDoff
			RCALL	Delay200ms
			RETURN

;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			GOTO	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			BRA	PowerupDelayLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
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
			RETURN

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
			BTFSC	STATUS,C
			BRA	NumberL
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

;--------------------------------------------------------------------
PowerOnInit:
; initialize PORTA
				MOVLW	(1<<_NotBlueLED)
				MOVWF	LATA
; select AN0 as analogue input
; CHS2=0, CHS1=0, CHS0=0
; Fosc/8
; ADCS2=0,ADCS1=0,ADCS0=1
; Enable ADC
; ADON=1
				MOVLW	(1<<ADON)|(1<<ADCS0)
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

				RETURN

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

;--------------------------------------------------------------------
; puts (adds) command to TX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if error
SendCommandToME:
			MOVWF	CommandNumber
; check command number range
			MOVLW	_MaxCommandNumber
			SUBWF	CommandNumber,w
			BTFSC	STATUS,C
			GOTO	SendCommandToME_Err	; CommandNumber>=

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
nxt:
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			BTFSC	STATUS,Z
			BRA	SendCommandToME_End
; process current char
			RCALL	AddByteToTX_Queue
			BTFSC	STATUS,Z
			BRA	SendCommandToME_Err
			BRA	nxt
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
_MaxCommandNumber	EQU	D'39'	; max allowed+1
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
; Network registration (Write command) - parameter required
; AT+CREG=<n>
ME_Cmd021:
			DB	'A','T'
			DB	'+','C'
			DB	'R','E'
			DB	'G','='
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
; W:AT+CGMR=?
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
; W:AT+CGMR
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
			DB	'?',0x00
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
_Answer24		EQU	0x05
			DW	Answer24
_AnswerIncomingCall	EQU	0x06
			DW	IncomingCall
_NetworkReg		EQU	0x07
			DW	NetworkReg
_AnswerCPIN_READY	EQU	0x08
			DW	AnswerCPIN_READY
_AnswerPDU_Mode		EQU	0x09
			DW	AnswerPDU_Mode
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
			DB	D'8',CR
			DB	LF,'C'
			DB	'3','5'
			DB	'i',CR
			DB	LF,0x00
Answer24:
			DB	D'6',CR
			DB	LF,'2'
			DB	'4',CR
			DB	LF,0x00
IncomingCall:
			DB	D'12',CR
			DB	LF,'+'
			DB	'C','P'
			DB	'A','S'
			DB	':',' '
			DB	'3',CR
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
			CALL	ParseSMS_Br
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
			BTFSC	STATUS,C
			BRA	SMS_BranchError		; C=0 if (-)
			MOVF	SMS_ParseState,w
#if _NEXT_CMD_REL==2
			ADDWF	SMS_ParseState,w
#else
	ERROR
#endif
			MOVWF	Offset

			MOVLW	LOW SMS_Branch_Table	;
			ADDWF	Offset,f		;
			MOVLW	HIGH SMS_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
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
			MOVLW	0x00
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	CR
			MOVLW	0x01
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	LF
			MOVLW	0x02
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'+'
			MOVLW	0x03
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'C'
			MOVLW	0x04
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'M'
			MOVLW	0x05
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'G'
			MOVLW	0x06
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	'L'
			MOVLW	0x07
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	':'
			MOVLW	0x08
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	' '
			MOVLW	0x09
			SUBWF	SMS_CharOffset,w
			BTFSC	STATUS,Z
			RETLW	0x00
			RETLW	0xFF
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
PDU_Decode:
#if 1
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
		LFSR	FSR1,PDU_BinaryDataBuffer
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
		CALL	PDU_DecodeGetNextByte
PDU_DecodeRet:
			RETURN
;--------------------------------------------------------------------
; in/out: PDU_Offset, SMS_Length
; out: W: byte
; out: zero flag is set if PDU_Offset>SMS_Length
PDU_DecodeGetNextByte:
; verify range
;			MOVF	
			RETURN

;--------------------------------------------------------------------

			END

