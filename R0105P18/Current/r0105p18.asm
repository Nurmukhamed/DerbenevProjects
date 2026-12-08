; 2001-1127

			LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
			 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _RC_OSC

		ORG	0x0000
		goto   L0x22

		ORG	0x0004
; IntHandle:
		movwf  0xC
		movf   STATUS,W
		movwf  0xD
		movf   FSR,W
		movwf  0xE
		clrf   PORTA
		movf   0x10,W
		movwf  FSR
		movf   INDF,W
		iorlw  0xF0
		movwf  PORTB
		movf   0x15,W
		movwf  PORTA
		incf   0x10,f
		bcf    STATUS,C
		rrf    0x15,f
		btfss  STATUS,C
		goto   L0x1A

		movlw  0x11
		movwf  0x10
		movlw  0x8
		movwf  0x15
L0x1A:		movf   0xE,W
		movwf  FSR
		movf   0xD,W
		movwf  STATUS
		swapf  0xC,f
		swapf  0xC,W
		bcf    INTCON,T0IF
		retfie

L0x22:
		clrf   PORTB
		comf   PORTB,f
		clrf   PORTA
		bsf    STATUS,RP0
		clrf   PORTA		; TRISA
		movlw  0xF0
		movwf  PORTB		; TRISB
		bcf    TMR0,0x7
		bcf    TMR0,0x5
		bcf    STATUS,RP0
		movlw  0x11
		movwf  0x10
		movlw  0x8
		movwf  0x15
		clrf   0x11
		clrf   0x12
		clrf   0x13
		clrf   0x14
		bsf    INTCON,T0IE
		bsf    INTCON,GIE
L0x36:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x20
		btfsc  STATUS,Z
		goto   L0x45
                          
		movf   0xF,W
		xorlw  0x10
		btfsc  STATUS,Z
		goto   L0x74
		movf   0xF,W
		xorlw  0x10
		btfsc  STATUS,Z
		goto   L0x74
		goto   L0x36
L0x45:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x30
		btfsc  STATUS,Z
		goto   L0x54
		movf   0xF,W
		xorlw  0x0
		btfsc  STATUS,Z
		goto   L0x36
		movf   0xF,W
		xorlw  0x0
		btfsc  STATUS,Z
		goto   L0x36
		goto   L0x45
L0x54:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x10
		btfsc  STATUS,Z
		goto   L0x63
		movf   0xF,W
		xorlw  0x20
		btfsc  STATUS,Z
		goto   L0x45
		movf   0xF,W
		xorlw  0x20
		btfsc  STATUS,Z
		goto   L0x45
		goto   L0x54

L0x63:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x0		; ?
		btfsc  STATUS,Z
		goto   L0x72
		movf   0xF,W
		xorlw  0x30
		btfsc  STATUS,Z
		goto   L0x54
		movf   0xF,W
		xorlw  0x30
		btfsc  STATUS,Z
		goto   L0x54
		goto   L0x63

L0x72:		call   L0xA3
		goto   L0x36
L0x74:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x30
		btfsc  STATUS,Z
		goto   L0x83
		movf   0xF,W
		xorlw  0x0		; ?
		btfsc  STATUS,Z
		goto   L0x36
		movf   0xF,W
		xorlw  0x0		; ?
		btfsc  STATUS,Z
		goto   L0x36
		goto   L0x74

L0x83:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x20
		btfsc  STATUS,Z
		goto   L0x92
		movf   0xF,W
		xorlw  0x10
		btfsc  STATUS,Z
		goto   L0x74
		movf   0xF,W
		xorlw  0x10
		btfsc  STATUS,Z
		goto   L0x74
		goto   L0x83

L0x92:		movf   PORTB,W
		andlw  0x30
		movwf  0xF
		xorlw  0x0
		btfsc  STATUS,Z
		goto   L0xA1
		movf   0xF,W
		xorlw  0x30
		btfsc  STATUS,Z
		goto   L0x83
		movf   0xF,W
		xorlw  0x30
		btfsc  STATUS,Z
		goto   L0x83
		goto   L0x92

L0xA1:		call   L0xC0
		goto   L0x36

L0xA3:		movf   0x14,W
		addlw  0xF7
		btfsc  STATUS,Z
		goto   L0xA9
		incf   0x14,f
		return

L0xA9:
		clrf   0x14
		movf   0x13,W
		addlw  0xF7
		btfsc  STATUS,Z
		goto   L0xB0
		incf   0x13,f
		return

L0xB0:		clrf   0x13
		movf   0x12,W
		addlw  0xF7
		btfsc  STATUS,Z
		goto   L0xB7
		incf   0x12,f
		return

L0xB7:		clrf   0x12
		movf   0x11,W
		addlw  0xF7
		btfsc  STATUS,Z
		goto   L0xBE
		incf   0x11,f
		return
L0xBE:		clrf   0x11
		return
L0xC0:		movf   0x14,f
		btfsc  STATUS,Z
		goto   L0xC5
		decf   0x14,f
		return

L0xC5:		movlw  0x9
		movwf  0x14
		movf   0x13,f
		btfsc  STATUS,Z
		goto   L0xCC
		decf   0x13,f
		return

L0xCC:		movlw  0x9
		movwf  0x13
		movf   0x12,f
		btfsc  STATUS,Z
		goto   L0xD3
		decf   0x12,f
		return

L0xD3:		movlw  0x9
		movwf  0x12
		movf   0x11,f
		btfsc  STATUS,Z
		goto   L0xDA
		decf   0x11,f
		return

L0xDA:		movlw  0x9
		movwf  0x11
		return

		END

