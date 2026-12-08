; Date: 
;------- Project 'Sample PIC16F819' -------
; Status: 

#define CLOCK	D'4000000' ;
#define	PIC16F819	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLR_OFF & _LVP_OFF
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_IO & _MCLR_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
		BSF	RAMportB,_PB3_Out
		MOVF	RAMportB,w
		MOVWF	PORTB
		CALL	Delay10ms

		BCF	RAMportB,_PB3_Out
		MOVF	RAMportB,w
		MOVWF	PORTB
		CALL	Delay10ms
		CALL	Delay10ms
		CALL	Delay10ms
		CALL	Delay10ms


			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include "delays.asm"
;--------------------------------------------------------------------
PowerOnInit:
			CLRF	INTCON
			CLRF	CCP1CON
; 
; clock adjust
			BSF	STATUS,RP0	; bank 1
			MOVLW	0x00
			MOVWF	OSCTUNE	& 0x7F
#if CLOCK==D'8000000'
			MOVLW	(1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)	; 8MHz
#else
#if CLOCK==D'4000000'
			MOVLW	(1<<IRCF2)|(1<<IRCF1)	; 4MHz
;			MOVLW	(1<<IRCF2)|(1<<IRCF0)	; 2MHz
#else
	ERROR	"Not supported clock"
#endif
#endif
			MOVWF	OSCCON	& 0x7F
			BCF	STATUS,RP0	; bank 0
#if PIC16F819
; Set PORTA to proper operations
			BSF	STATUS,RP0
;			MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
			MOVWF	ADCON1	& 0x7F
			BCF	STATUS,RP0
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
