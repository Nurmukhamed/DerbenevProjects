;--------------------------------------------------------------------
; Project: X\Lnchk03
; Date: 2005-0524
;--------------------------------------------------------------------
#define CLOCK D'7372800'

; For PIC18 family
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18

;******************************************************************************
;   This file is a basic template for assembly code for a PIC18F6720. Copy    *
;   this file into your project directory and modify or add to it as needed.  *
;                                                                             *
;   The PIC18FXXXX architecture allows two interrupt configurations. This     *
;   template code is written for priority interrupt levels and the IPEN bit   *
;   in the RCON register must be set to enable priority levels. If IPEN is    *
;   left in its default zero state, only the interrupt vector at 0x008 will   *
;   be used and the WREG_TEMP, BSR_TEMP and STATUS_TEMP variables will not    *
;   be needed.                                                                *
;                                                                             *
;   Refer to the MPASM User's Guide for additional information on the         *
;   features of the assembler.                                                *
;                                                                             *
;   Refer to the PIC18FXX20 Data Sheet for additional information on the      *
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
;    Files required:         P18F6720.INC                                     *
;                                                                             *
;******************************************************************************

	LIST P=18F6720, F=INHX32 ;directive to define processor and file format
#include <P18F6720.INC>	 ;processor specific variable definitions

;******************************************************************************
;Configuration bits
; The __CONFIG directive defines configuration data within the .ASM file.
; The labels following the directive are defined in the P18F6720.INC file.
; The PIC18FXX20 Data Sheet explains the functions of the configuration bits.
; Change the following lines to suit your application.

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
	__CONFIG	_CONFIG3L, _MC_MODE_3L
	__CONFIG	_CONFIG3H, _CCP2MX_ON_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_OFF_5L & _CP1_OFF_5L & _CP2_OFF_5L & _CP3_OFF_5L & _CP4_OFF_5L & _CP5_OFF_5L & _CP6_OFF_5L & _CP7_OFF_5L 
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L & _WRT4_OFF_6L & _WRT5_OFF_6L & _WRT6_OFF_6L & _WRT7_OFF_6L 
	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
	__CONFIG	_CONFIG7L, _EBTR0_OFF_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L &  _EBTR4_OFF_7L & _EBTR5_OFF_7L & _EBTR6_OFF_7L & _EBTR7_OFF_7L 
	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H

;--------------------------------------------------------------------
;Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.

		CBLOCK	0x060
		WREG_TEMP	;variable used for context saving 
		STATUS_TEMP	;variable used for context saving
		BSR_TEMP	;variable used for context saving
		ENDC

		CBLOCK	0x000
		EXAMPLE		;example of a variable in access RAM
		ENDC

;--------------------------------------------------------------------
;Reset vector
; This code will start executing when a reset occurs.

		ORG	0x0000

		goto	MainStart		;go to start of main code

;--------------------------------------------------------------------
#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"

;--------------------------------------------------------------------
;High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		bra	HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
;Low priority interrupt vector and routine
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
;High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***


		retfie	FAST

;--------------------------------------------------------------------
;Start of main program
; The main program code is placed here.
MainStart:
		CLRF	INTCON
		CLRWDT
		CALL	PoweronInit
	GOTO	TEST
Main:
;	*** main code goes here ***
MainLoop:
		CLRWDT
		GOTO	MainLoop

; used only temporary for testing purpose
TEST:
		CLRWDT
		CALL	ModemStatusLED_On
		CALL	Relay0_LED_On
		CALL	Relay1_LED_On
		CALL	Delay1s
		CALL	ModemStatusLED_Off
		CALL	Relay0_LED_Off
		CALL	Relay1_LED_Off
		CALL	Delay1s
		GOTO   TEST

;--------------------------------------------------------------------
#include "dly_p18.asm"
;--------------------------------------------------------------------
#include "serial18.asm"
;--------------------------------------------------------------------
PoweronInit:
; disable CCP
		CLRF	CCP1CON
		CLRF	CCP2CON
; initialize PORTG
		CLRF	PORTG
		MOVLW	_Init_G
		MOVWF	TRISG
;
		BCF	TRISG,_TX1
; initialize PORTD
		CLRF	PORTD
		MOVLW	_Init_D
		MOVWF	TRISD

		RETURN

;--------------------------------------------------------------------
ModemStatusLED_On:
		BSF	LATG,_ModemStatusLED
		RETURN
;--------------------------------------------------------------------
ModemStatusLED_Off:
		BCF	LATG,_ModemStatusLED
		RETURN
;--------------------------------------------------------------------
Relay0_LED_On:
		BSF	RELAY0_PORT,_Relay0_Bit
		RETURN
;--------------------------------------------------------------------
Relay0_LED_Off:
		BCF	RELAY0_PORT,_Relay0_Bit
		RETURN
;--------------------------------------------------------------------
Relay1_LED_On:
		BSF	RELAY1_PORT,_Relay1_Bit
		RETURN
;--------------------------------------------------------------------
Relay1_LED_Off:
		BCF	RELAY1_PORT,_Relay1_Bit
		RETURN

;--------------------------------------------------------------------

;--------------------------------------------------------------------
;End of program

		END
