; Date: 17-Aug-1999 Rev. A
;------------------- Project 'PIC 16F877 test' -------
;
; F=4MHz
; 1 command=1 mks or 2.0 mks

;#include <p16F84.inc>        ; processor specific variable definitions
;	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC
		TITLE	"Project 'Panasonic PBX protocol analyzer'"
		LIST P=16F877

;		INCLUDE	"PicReg.equ"
;		INCLUDE	"Ram.asm"
;		INCLUDE	"Pins.asm"
;		INCLUDE "Const.asm"

TRUE	equ	1
FALSE	equ	0
#define DEBUG	FALSE

		ORG	0000h


		GOTO	Start		; 0000
Start:
		CLRWDT
		MOVLW	22h

		GOTO	Start



	END
