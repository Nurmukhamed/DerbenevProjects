
#define PIC16F84	1

		TITLE	"PROJECT"
		LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC

		INCLUDE	"ram.asm"

		ORG	0x0000

Begin:
		clrf   STATUS
		movlw  0x00
		movwf  PCLATH
		goto   Start
;--------------------------------------------------------------------
Start:
		clrf   STATUS
		goto   L0x02A1

;--------------------------------------------------------------------
L0x028C:
		clrf   0x1E
		clrf   0x1F
L0x028E:
		bcf    STATUS,C
		rrf    0x1D,f
		rrf    0x1C,f
		btfss  STATUS,C
		goto   L0x0299
		movf   0x1A,W
		addwf  0x1E,f
		movf   0x1B,W
		btfsc  STATUS,C
		incf   0x1B,W
		addwf  0x1F,f
L0x0299:
		bcf    STATUS,C
		rlf    0x1A,f
		rlf    0x1B,f
		movf   0x1C,W
		iorwf  0x1D,W
		btfss  STATUS,Z
		goto   L0x028E
		retlw  0x00
;--------------------------------------------------------------------
L0x02A1:
		movlw  0x0A
		movwf  0x14
		movlw  0x02
		movwf  0x15
		movlw  ResultD+1
		movwf  0x1C
		movlw  0x00
		movwf  0x1D
		movf   0x15,W
		movwf  0x1B
		movf   0x14,W
		movwf  0x1A
		call   L0x028C
		movf   0x1E,W
		movwf  0x1A
		movf   0x1F,W
		movwf  0x1B
		movlw  0xFF
		movwf  0x1C
		movlw  0x03
		movwf  0x1D
		call   L0x0317
		movf   0x1E,W
		movwf  ResultS+0
		movf   0x1F,W
		movwf  ResultS+1
		movlw  0x0A
		movwf  0x10
		movlw  0x02
		movwf  0x11
		movlw  0x00
		movwf  0x12
		movlw  0x00
		movwf  0x13
		movlw  0x78
		movwf  ResultL+0
		movlw  0x56
		movwf  ResultL+1
		movlw  0x34
		movwf  ResultL+2
		movlw  0x12
		movwf  ResultL+3
		movlw  0xC4
		movwf  0x1E
		movlw  0x09
		movwf  0x1F
		movlw  0x00
		movwf  0x20
		movlw  0x00
		movwf  0x21
		movf   0x10,W
		movwf  0x1A
		movf   0x11,W
		movwf  0x1B
		movf   0x12,W
		movwf  0x1C
		movf   0x13,W
		movwf  0x1D
		call   L0x03C3		; *
		movlw  0xFF
		movwf  0x1E
		movlw  0x03
		movwf  0x1F
		movlw  0x00
		movwf  0x20
		movlw  0x00
		movwf  0x21
		call   L0x034E		; *
		movf   0x1A,W
		movwf  ResultL+0
		movf   0x1B,W
		movwf  ResultL+1
		movf   0x1C,W
		movwf  ResultL+2
		movf   0x1D,W
		movwf  ResultL+3
		movlw  0x64
		movwf  0x1C
		movlw  0x00
		movwf  0x1D
		movf   ResultS+1,W
		movwf  0x1B
		movf   ResultS+0,W
		movwf  0x1A
		call   L0x028C
		movf   ResultL+1,W
		movwf  0x1B
		movf   0xC,W
		movwf  0x1A
		movf   0x1E,W
		subwf  0x1A,f
		btfss  STATUS,C
		decf   0x1B,f
		movf   0x1F,W
		subwf  0x1B,f
		movf   0x1A,W
		movwf  ResultD+0
		movf   0x1B,W
		movwf  ResultD+1
		goto   L0x0315
;--------------------------------------------------------------------
L0305:
; got results here
		movf   ResultL+0,W
		movwf  ResultL+0
		movf   ResultL+1,W
		movwf  ResultL+1
		movf   ResultL+2,W
		movwf  ResultL+2
		movf   ResultL+3,W
		movwf  ResultL+3
		movf   ResultS+0,W
		movwf  ResultS+0
		movf   ResultS+1,W
		movwf  ResultS+1
		movf   ResultD+0,W
		movwf  ResultD+0
		movf   ResultD+1,W
		movwf  ResultD+1
L0x0315:
; finished here
;		goto   L0x0305
		goto   Start
;--------------------------------------------------------------------
L0x0317:
		clrf   0x20
		clrf   0x1E
		clrf   0x1F
		movf   0x1C,W
		iorwf  0x1D,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0x1F
		iorwf  0x20,f
		bcf    STATUS,C
L0x0321:
	 	incf   0x20,f
		rlf    0x1C,f
		rlf    0x1D,f
		btfss  STATUS,C
		goto   L0x0321
L0x0326:
		rrf    0x1D,f
		rrf    0x1C,f
		movf   0x1D,W
		subwf  0x1B,W
		btfss  STATUS,Z
		goto   L0x032E
		movf   0x1C,W
		subwf  0x1A,W
L0x032E:
		btfss  STATUS,C
		goto   L0x0336
		movf   0x1C,W
		subwf  0x1A,f
		movf   0x1D,W
		btfss  STATUS,C
		incf   0x1D,W
		subwf  0x1B,f
L0x0336:
		rlf    0x1E,f
		rlf    0x1F,f
		decfsz 0x20,f
		btfsc  0x20,0x5
		goto   L0x0326
		btfss  0x20,0x7
		goto   L0x0342
		comf   0x1E,f
		incf   0x1E,f
		btfsc  STATUS,Z
		decf   0x1F,f
		comf   0x1F,f
L0x0342:
		movf   0x1E,W
		movwf  0x1C
		movf   0x1F,W
		movwf  0x1D
		btfss  0x20,0x6
		retlw  0x00
		comf   0x1A,f
		incf   0x1A,f
		btfsc  STATUS,Z
		decf   0x1B,f
		comf   0x1B,f
		retlw  0x00
L0x034E:
		clrf   FSR
		clrf   0x26
		clrf   0x22
		clrf   0x23
		clrf   0x24
		clrf   0x25
		movf   0x1E,W
		iorwf  0x1F,W
		iorwf  0x20,W
		iorwf  0x21,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0xC0
		andwf  0x26,f
		goto   L0x0363
L0x035D:
		bcf    STATUS,C
		rlf    0x1E,f
		rlf    0x1F,f
		rlf    0x20,f
		rlf    0x21,f
		incf   0x26,f
L0x0363:
		btfss  0x21,0x7
		goto   L0x035D
		incf   0x26,f
L0x0366:
		bcf    STATUS,C
		rlf    0x22,f
		rlf    0x23,f
		rlf    0x24,f
		rlf    0x25,f
		movf   0x21,W
		subwf  0x1D,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   0x20,W
		subwf  0x1C,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   0x1F,W
		subwf  0x1B,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   0x1E,W
		subwf  0x1A,W
L0x0379:
		btfss  STATUS,C
		goto   L0x038A
		bsf    0x22,0x0
		movf   0x1E,W
		subwf  0x1A,f
		movf   0x1F,W
		btfss  STATUS,C
		incfsz 0x1F,W
		subwf  0x1B,f
		movf   0x20,W
		btfss  STATUS,C
		incfsz 0x20,W
		subwf  0x1C,f
		movf   0x21,W
		btfss  STATUS,C
		incfsz 0x21,W
		subwf  0x1D,f
L0x038A:
		bcf    STATUS,C
		rrf    0x21,f
		rrf    0x20,f
		rrf    0x1F,f
		rrf    0x1E,f
		decf   0x26,f
		movf   0x26,W
		andlw  0x3F
		btfss  STATUS,Z
		goto   L0x0366
		btfss  0x26,0x6
		goto   L0x03A3
		bcf    STATUS,C
		movlw  0xFF
		addwf  0x1A,f
		comf   0x1A,f
		btfss  STATUS,C
		addwf  0x1B,f
		comf   0x1B,f
		btfss  STATUS,C
		addwf  0x1C,f
		comf   0x1C,f
		btfss  STATUS,C
		addwf  0x1D,f
		comf   0x1D,f
L0x03A3:
		movf   0x1A,W
		movwf  0x1E
		movf   0x1B,W
		movwf  0x1F
		movf   0x1C,W
		movwf  0x20
		movf   0x1D,W
		movwf  0x21
		movf   0x22,W
		movwf  0x1A
		movf   0x23,W
		movwf  0x1B
		movf   0x24,W
		movwf  0x1C
		movf   0x25,W
		movwf  0x1D
		btfss  0x26,0x7
		goto   L0x03F1
		bcf    STATUS,C
		movlw  0xFF
		addwf  0x1A,f
		comf   0x1A,f
		btfss  STATUS,C
		addwf  0x1B,f
		comf   0x1B,f
		btfss  STATUS,C
		addwf  0x1C,f
		comf   0x1C,f
		btfss  STATUS,C
		addwf  0x1D,f
		comf   0x1D,f
		goto   L0x03F1
L0x03C3:
		clrf   FSR
		movf   0x1A,W
		movwf  0x22
		movf   0x1B,W
		movwf  0x23
		movf   0x1C,W
		movwf  0x24
		movf   0x1D,W
		movwf  0x25
		clrf   0x1C
		clrf   0x1D
		clrf   0x1A
		clrf   0x1B
L0x03D0:
		bcf    STATUS,C
		rrf    0x25,f
		rrf    0x24,f
		rrf    0x23,f
		rrf    0x22,f
		btfss  STATUS,C
		goto   L0x03E5
		movf   0x1E,W
		addwf  0x1A,f
		movf   0x1F,W
		btfsc  STATUS,C
		incfsz 0x1F,W
		addwf  0x1B,f
		movf   0x20,W
		btfsc  STATUS,C
		incfsz 0x20,W
		addwf  0x1C,f
		movf   0x21,W
		btfsc  STATUS,C
		incfsz 0x21,W
		addwf  0x1D,f
L0x03E5:
		movf   0x22,W
		iorwf  0x23,W
		iorwf  0x24,W
		iorwf  0x25,W
		btfsc  STATUS,Z
		goto   L0x03F1
		bcf    STATUS,C
		rlf    0x1E,f
		rlf    0x1F,f
		rlf    0x20,f
		rlf    0x21,f
		goto   L0x03D0
L0x03F1:
		movf   FSR,f
		btfsc  STATUS,Z
		retlw  0x00
		movf   0x1D,W
		movwf  INDF
		decf   FSR,f
		movf   0x1C,W
		movwf  INDF
		decf   FSR,f
		movf   0x1B,W
		movwf  INDF
		decf   FSR,f
		movf   0x1A,W
		movwf  INDF
		retlw  0x00
;--------------------------------------------------------------------

		END

