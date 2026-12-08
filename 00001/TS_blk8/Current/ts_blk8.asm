
#include <p16c5x.inc>        ; processor specific variable definitions

	TITLE	"Blocking long-distance calls sevice"

	LIST P=16c54B
	 __CONFIG   _CP_OFF & _WDT_ON  & _LP_OSC

; on PORTB
_Rcv_On	EQU	0x4	; receiver ON (simulation)

	ORG	0000h
	goto	Start
lx1:
	addwf  PCL,f
	retlw  0x6
	retlw  0x7
	retlw  0x8
	retlw  0x9
lx6:
	addwf  PCL,f
	retlw  0xFF
	retlw  0xFF
	retlw  0x83
	retlw  0x1
	retlw  0x63
	retlw  0x9
	retlw  0x25
	retlw  0x4
Start:
	clrwdt
	movlw  (1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)	;0x0F
	option
	movlw  0x0
	movwf  PORTA
	movlw  0x0
	movwf  PORTB
	movlw  0xFF
	tris    PORTA
	movlw  0x1
	tris    PORTB

; clear RAM locations from 0x08 to 0x3Fh (? 0x1F would be enough) 
	movlw  0x8
	movwf  FSR
lx1C:
	clrf   INDF
	incf   FSR,f
	btfss  FSR,0x6	; for 16C54x it's always 1
	goto   lx1C
	clrf   TMR0
lx21:
	btfss  STATUS,NOT_TO	; 0 if WDT timeout
	goto   Start
	btfss  STATUS,NOT_PD	; 0 if after sleep
	goto   Start
	clrwdt
lx26:
	btfsc  TMR0,0x7
	goto   lx26
	movlw  0x9D
	addwf  TMR0,f
	btfss  0xA,0x7
	goto   lx51
	btfsc  0xA,0x6
	goto   lx3F
	btfss  PORTB,0x0
	goto   lx40
	movf   0xF,W
	xorlw  0x7
	btfsc  STATUS,Z
	goto   lx3D
	btfsc  0x8,0x0
	bsf    PORTB,_Rcv_On	; occupy the line
	bsf    0xA,0x6
	bsf    0xA,0x5
	movlw  0xD
	movwf  0xF
	btfss  0xA,0x4
	incf   0xA,f
	goto   lx21
lx3D:
	bsf    0xA,0x6
	goto   lx41
lx3F:
	btfss  PORTB,0x0
lx40:
	bcf    0xA,0x6
lx41:
	btfss  0xA,0x5
	goto   lx21
	decfsz 0xF,f
	goto   lx4C
	btfss  PORTB,0x0
	goto   lx58
	clrf   0xC
	clrf   0xA
	clrf   0x9
	bcf    0x8,0x0
	goto   lx21
lx4C:
	movf   0xF,W
	xorlw  0x7
	btfsc  STATUS,Z
	bcf    PORTB,_Rcv_On	; free the line
	goto   lx21
lx51:
	btfsc  PORTB,0x0
	clrf   0xE
	incf   0xE,f
	btfss  0xE,0x5
	goto   lx21
	bsf    0xA,0x7
	goto   lx21
lx58:
	btfsc  0xA,0x4
	decf   0xA,f
	swapf  0xD,W
	andlw  0xF0
	iorwf  0xC,W
	movwf  0xD
	movf   0xA,W
	andlw  0xF
	movwf  0xC
	clrf   0xA
	btfss  0x9,0x3
	incf   0x9,f
	bsf    0xA,0x7
	movlw  0x1
	btfsc  PORTA,0x1
	movlw  0x2
	xorwf  0x9,W
	btfss  STATUS,Z
	goto   lx73
	movf   PORTA,W
	andlw  0x3
	iorlw  0x2
	call   lx1
	xorwf  0xC,W
	btfsc  STATUS,Z
	bsf    0x8,0x0
	goto   lx21
lx73:
	btfss  0x8,0x0
	goto   lx21
	movlw  0x4
	btfsc  PORTA,0x1
	movlw  0x5
	xorwf  0x9,W
	btfss  STATUS,Z
	goto   lx21
	rrf    PORTA,W
	andlw  0x6
	movwf  0xB
	call   lx6
	xorwf  0xD,W
	btfss  STATUS,Z
	goto   lx21
	incf   0xB,W
	call   lx6
	xorwf  0xC,W
	btfsc  STATUS,Z
	bcf    0x8,0x0
	goto   lx21

	ORG	01FFh
	goto	Start

	END

