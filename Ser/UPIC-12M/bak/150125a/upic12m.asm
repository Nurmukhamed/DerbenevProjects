; Date: 
;------- Project '' -------
; Status: 

#define CLOCK	D'8000000'
#define	PIC18F252	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18

                CONFIG  OSC=HS
                CONFIG  PWRT=OFF
;                CONFIG  BOR=OFF
                CONFIG  BOR=ON
                CONFIG  BORV=20
		CONFIG	CCP2MUX = OFF

                CONFIG  WDT=ON
		CONFIG	WDTPS=128

		CONFIG	STVR=ON

                CONFIG  LVP=OFF

                CONFIG  CP0=OFF
                CONFIG  CP1=OFF
                CONFIG  CP2=OFF
                CONFIG  CP3=OFF
                CONFIG  CPB=OFF
		CONFIG	CPD=OFF

                CONFIG  WRT0=OFF
                CONFIG  WRT1=OFF
                CONFIG  WRT2=OFF
                CONFIG  WRT3=OFF
                CONFIG  WRTB=OFF
                CONFIG  WRTC=OFF
                CONFIG  WRTD=OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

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
			CALL	ProcessActLED_Init
			CALL	LED_RefreshInit
			CALL	SetActLED_Ready
; TEST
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


;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessActLED
			CALL	LED_Refresh
			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
CriticalErrorReboot:
			RESET

;--------------------------------------------------------------------
PowerOnInit:
				CLRF	LATA

				MOVLW	(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)  ; dital i/o for all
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

				RETURN

;--------------------------------------------------------------------
#include "actled.asm"
#include "led7seg.asm"
#include "refresh.asm"

;--------------------------------------------------------------------
				END

