; Habarov original code (disassebled)
; Date: 15-July-1999 Rev. A
; F=7.15909MHz
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC
		TITLE	"Project 'ATV'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		goto   Begin

		ORG	0004h
		btfss  INTCON,INT_Flag
		goto   L0xA5
		bcf    INTCON,INT_Flag
		bcf    Port_A,0x3
		btfss  0x20,0x1
		goto   L0x8E
		btfss  0xC,0x2
		goto   L0x83
		decfsz 0x10
		goto   L0x74
		bsf    Port_A,0x3
		bsf    Port_B,0x1
		bcf    Port_B,0x1
		nop
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x11
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x12
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x13
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x14
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x15
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		rrf    Port_A,W
		rlf    0x16
		bsf    0x21,0x0
		retfie
L0x74:		bsf    Port_B,0x5
		movlw  0xB9
		movwf  TMR0
		bcf    0x20,0x1
		decfsz 0xF
		goto   L0x80
		bcf    0xC,0x2
		bcf    Port_A,0x2
		movlw  0xFE
		movwf  0x23
		movlw  0xE4
		movwf  0x22
L0x80:		bsf    Port_A,0x1
		bcf    Port_B,0x5
		retfie
L0x83:		bsf    Port_B,0x4
		movf   0xD,W
		iorwf  0xE,W
		andlw  0x4
		btfss  0x3,0x2
		bsf    Port_A,0x1
		movlw  0xC0
		movwf  TMR0
		bcf    0x20,0x1
		bcf    Port_B,0x4
		retfie
L0x8E:		movf   0x23,W
		btfss  0x3,0x2
		comf   0xD
		decf   0xF
		decf   0x10
		movlw  0xC0
		movwf  TMR0
		btfss  0xC,0x2
		goto   L0xA2
		btfss  Port_B,0x0
		bcf    Port_B,0x6
		btfsc  0x20,0x0
		goto   L0xA2
		btfss  Port_B,0x0
		goto   L0xA2
		bsf    Port_B,0x6
		movlw  0x14
		movwf  0x10
		movlw  0x17
		movwf  0xF
L0xA2:		movf   Port_B,W
		movwf  0x20
		retfie
L0xA5		bsf    Port_B,0x3
		movlw  0x98
		movwf  TMR0
		bsf    0x20,0x1
		incfsz 0x22
		goto   L0xB8
		incfsz 0x23
		goto   L0xBB
		nop
		bsf    0xC,0x2
		bsf    Port_A,0x2
L0xB0:		movf   0xC,W
		iorwf  0xD,W
		andlw  0x4
		btfsc  0x3,0x2
		bcf    Port_A,0x1
		bcf    INTCON,RTI_Flag
		bcf    Port_B,0x3
		retfie
L0xB8:		nop
		nop
		goto   L0xB0

L0xBB:		goto   L0xB0
L0xBC:		nop
		nop
		nop
		nop
		nop
		nop
		return
Begin:
		movlw  0x88
		bsf    0x3,0x5
		movwf  TMR0
		bcf    0x3,0x5
		movlw  0xE1
		bsf    0x3,0x5
		movwf  0x5
		bcf    0x3,0x5
		movlw  0x81
		bsf    0x3,0x5
		movwf  0x6
		bcf    0x3,0x5
		bcf    0xC,0x2
		bcf    0xD,0x2
		bcf    0xE,0x2
		bsf    0x20,0x0
		movlw  0xB0
		movwf  0xB
		movlw  0xC0
		movwf  TMR0
L0xD7:		btfss  0x21,0x0
		goto   L0xD7
		bsf    Port_B,0x1
		bcf    Port_B,0x1
		btfsc  0x11,0x7
		bsf    Port_B,0x1
		btfss  0x11,0x7
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x6
		bsf    Port_B,0x1
		btfss  0x11,0x6
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x5
		bsf    Port_B,0x1
		btfss  0x11,0x5
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x4
		bsf    Port_B,0x1
		btfss  0x11,0x4
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x3
		bsf    Port_B,0x1
		btfss  0x11,0x3
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x2
		bsf    Port_B,0x1
		btfss  0x11,0x2
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x1
		bsf    Port_B,0x1
		btfss  0x11,0x1
		bcf    Port_B,0x1
		call   L0xBC
		btfsc  0x11,0x0
		bsf    Port_B,0x1
		btfss  0x11,0x0
		bcf    Port_B,0x1
		call   L0xBC
		bcf    Port_B,0x1
		bsf    Port_B,0x1
		bcf    Port_B,0x1
		swapf  0x16,W
		andlw  0xF
		xorwf  0x11
		swapf  0x11,W
		xorwf  0x11,W
		btfss  0x3,0x2
		goto   L0x11D
		bsf    Port_A,0x4
		comf   0x12,W
		xorwf  0x14,W
		btfss  0x3,0x2
		goto   L0x11D
		comf   0x13,W
		xorwf  0x15,W
		btfss  0x3,0x2
		goto   L0x11D
		movf   0x12,W
		xorwf  0x16,W
		andlw  0x4
		iorlw  0x40
		movwf  0xE
		movwf  0x6
		goto   L0x11F
L0x11D:		bcf    Port_B,0x1
		bcf    Port_A,0x4
L0x11F:		bcf    0x21,0x0
		goto   L0xD7

;0121  3FFF          addlw  0xff
;0122  3FFF          addlw  0xff
;0123  3FFF          addlw  0xff

		END

