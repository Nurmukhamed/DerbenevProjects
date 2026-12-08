; Rev: 2001-0407

; true if original code reading routine
#define ORIGINAL	0
#define	PIC16F84	1
#define DEBUG	0
#define SLEEP	1	; TRUE in original version

#if PIC16F84
#include <p16f84.inc>  ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _HS_OSC
#else
		LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ALL & _WDT_ON & _PWRTE_ON & _HS_OSC & _BODEN_OFF
#endif

#if	PIC16F84
; default is true
#define EEPROM		0
#else
; no EEPROM for 16C622A
#define EEPROM		0
#endif

		INCLUDE	"ram.asm"
		INCLUDE	"pins.asm"

		ORG	0x0000
#if PIC16F84
#else
; set comparators mode (turn the comparators off)
		MOVLW	((1<<CM0)|(1<<CM1)|(1<<CM2))
		MOVWF	CMCON
#endif

;Begin:
		bsf    STATUS,RP0
		movlw  (1<<NOT_RBPU)|(1<<INTEDG)|(1<<T0SE)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)	; 0xDF	; 1101 1111
		movwf  TMR0		; OPTION
		movlw  _InitA
;		ORG	0x0004
;IntHandle:
		movwf  PORTA	; TRISA
		movlw  _InitB
		movwf  PORTB	; TRISB
		bcf    STATUS,RP0
#if DEBUG
		MOVLW	0x00
		MOVWF	R0x0C
Debug01:
		CLRWDT
		MOVF	R0x0C,w
		MOVWF	PORTA
		MOVWF	PORTB
		INCF	R0x0C,f
		GOTO	Debug01

#endif
		movlw  0x36
		movwf  PORTB
		bsf    PORTA,_PA4
		call   L0x249
		call   L0x249
#if EEPROM
		clrf   EEADR
		bsf    STATUS,RP0
		bsf    EEDATA,0x0
		bcf    STATUS,RP0
		movf   EEDATA,W
#else
		GOTO	$+1
		GOTO	$+1
		MOVLW	0x00
#endif
		movwf  R0x12
L0x13:
		movlw  0x36
		movwf  PORTB
		movlw  0x2
		movwf  R0x0D
L0x17:
		clrwdt
		movlw  0x4
		movwf  R0x0F
L0x1A:
		btfsc  PORTB,_InputSignal
		goto   L0x1A
L0x1C:
		movlw  0x12
		movwf  R0x0E
L0x1E:
		btfsc  PORTB,_InputSignal
		goto   L0x17
		decfsz R0x0E,f
		goto   L0x1E
		call   L0x241
		movf   PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		andlw  (1<<_InputSignal)	; 0x01
		btfsc  STATUS,Z
		goto   L0x17
		decfsz R0x0F,f
		goto   L0x1C
		movlw  0x12
		movwf  R0x0E
		movf   PORTB,W
L0x35:
		iorwf  PORTB,W
		iorwf  PORTB,W
		decfsz R0x0E,f
		goto   L0x35
		andlw  (1<<_InputSignal)	; 0x1
		btfsc  STATUS,Z
		goto   L0x3F
		call   L0x243
		goto   L0x3E
L0x3E:
		goto   L0x50
L0x3F:
		nop
		movf   PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		iorwf  PORTB,W
		andlw  (1<<_InputSignal)	; 0x1
		btfsc  STATUS,Z
		goto   L0x50
		movlw  0x23
		call   Delay
		nop
L0x50:
		movlw  0xBB
		movwf  R0x0E
L0x52:
		call   L0x243
		call   L0x241
		clrwdt
		decfsz R0x0E,f
		goto   L0x52
		movlw  (1<<INTE)	; 0x10
		movwf  INTCON
#if SLEEP
		sleep
#else
	NOP
#endif
		call   GetCodes
		movlw  (1<<INTE)	; 0x10
		movwf  INTCON
#if SLEEP
		sleep
#else
	NOP
#endif
		call   L0x1E6
		btfss  R0x0C,0x4
		goto   L0x13
		decfsz R0x0D,f
		goto   L0x6A
		movlw  0xF0
		call   Delay
		goto   L0x66
L0x66:
		bsf    R0x0C,_Bit0
		movlw  0x5
		movwf  R0x0D
		goto   L0x75
L0x6A:
		movlw  0xFB
		call   Delay
		btfss  PORTB,_InputSignal
		goto   L0x13
		movlw  0xCB
		movwf  R0x0F
L0x70:
		movlw  0xD9
		call   Delay
		decfsz R0x0F,f
		goto   L0x70
		goto   L0x17

L0x75:
		call   L0x9F
		goto   L0x77
L0x77:
		movlw  0x34
		movwf  PORTB
		goto   L0x7A
L0x7A:
		nop
		movlw  0x34
		btfsc  PORTA,_PA0
		movlw  0x76
		movwf  PORTB
		movlw  0x34
		btfsc  PORTA,_PA0
		movlw  0x76
		movwf  PORTB
		bcf    PORTA,_PA2
		btfss  R0x0C,_Bit1
		bsf    PORTA,_PA2
		call   L0x247
		movlw  0x34
		movwf  PORTB
		bcf    PORTA,_PA4
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_PA4
		call   L0x243
		goto   L0x8E
L0x8E:
		movlw  0x34
		movwf  PORTB
		movlw  0x10
		call   Delay
		nop
		btfsc  R0x0C,_Bit0
		goto   L0x9B
		movlw  0x22
		call   Delay
		bsf    PORTA,_PA1
		btfsc  PORTA,_PA0
		bcf    PORTA,_PA1
		bsf    PORTA,_PA1
L0x9B:
		call   L0xCC
		movlw  (1<<_Bit0)
		xorwf  R0x0C,f
		goto   L0x75

L0x9F:
		movlw  0x01
		movwf  R0x11
		movlw  0x1C
		movwf  R0x10
L0xA3:
		clrwdt
		goto   L0xA5
L0xA5:
		movlw  0x5C
		movwf  PORTB
		goto   L0xA8
L0xA8:
		nop
		movlw  0x5C
		btfsc  PORTA,_PA0
		movlw  0x5E
		movwf  PORTB
		movlw  0x4C
		btfsc  PORTA,_PA0
		movlw  0x4E
		movwf  PORTB
		call   L0x248
		movlw  0x5C
		btfsc  PORTA,_PA0
		movlw  0x5E
		movwf  PORTB
		movlw  0x5C
		movwf  PORTB
		bcf    PORTA,_PA4
		btfss  PORTB,_InputSignal
		bsf    PORTA,_PA4
		call   L0x243
		movlw  0x1C
		btfss  R0x0C,_Bit1
		movlw  0x5C
		movwf  PORTB
		movlw  0x35
		call   Delay
		nop
		decf   R0x10,f
		comf   R0x10,W
		btfsc  STATUS,Z
		decf   R0x11,f
		movf   R0x10,W
		iorwf  R0x11,W
		btfss  STATUS,Z
		goto   L0xA3
		return

L0xCC:
		movlw  0x5
		movwf  R0x0F
L0xCE:
		call   L0x240
		call   L0x158
		call   L0x240
		movlw  0x34
		movwf  PORTB
		movlw  0x19
		call   Delay
		comf   R0x14,f
		bsf    PORTA,_PA4
		btfsc  R0x14,0x0
		bcf    PORTA,_PA4
		decfsz R0x0F,f
		goto   L0xCE
		goto   L0xDC
L0xDC:
		movlw  0x5
		movwf  R0x0F
L0xDE:
		goto   L0xDF
L0xDF:
		nop
		call   L0x158
		movlw  0x1B
		call   Delay
		nop
		comf   R0x14,f
		bsf    PORTA,_PA4
		btfsc  R0x14,0x0
		bcf    PORTA,_PA4
		movlw  0x34
		movwf  PORTB
		goto   L0xEB
L0xEB:
		decfsz R0x0F,f
		goto   L0xDE
		nop
		movlw  0x4
		movwf  R0x0F
L0xF0:
		nop
		call   L0x158
		call   L0x240
		movlw  0x34
		movwf  PORTB
		movlw  0x1A
		call   Delay
		goto   L0xF8
L0xF8:
		comf   R0x14,f
		bsf    PORTA,_PA4
		btfsc  R0x14,0x0
		bcf    PORTA,_PA4
		decfsz R0x0F,f
		goto   L0xF0
		goto   L0xFF
L0xFF:
		call   L0x158
		call   L0x240
		movlw  0x34
		movwf  PORTB
		movlw  0x1A
		call   Delay
		nop
		btfsc  R0x0C,_Bit0
		goto   L0x10B
		movlw  0x23
		call   Delay
		nop
L0x10B:
		movlw  0x0F
		movwf  R0x0F
L0x10D:
		call   L0x15E
		call   L0x243
		decfsz R0x0F,f
		goto   L0x10D
		goto   L0x112
L0x112:
		nop
		movlw  0x34
		movwf  PORTB
		goto   L0x116
L0x116:
		nop
		movlw  0x34
		btfsc  PORTA,_PA0
		movlw  0x76
		movwf  PORTB
		movlw  0x30
		btfsc  PORTA,_PA0
		movlw  0x72
		movwf  PORTB
		call   L0x240
		bsf    PORTA,_PA1
		btfss  PORTA,_PA0
		bcf    PORTA,_PA1
		bsf    PORTA,_PA1
		movlw  0x34
		movwf  PORTB
		nop
		bcf    PORTA,_PA4
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_PA4
		call   GetCodes
		movlw  (1<<INTE)	; 0x10
		movwf  INTCON
#if SLEEP
		sleep
#else
	NOP
#endif
		call   L0x1E6
		movlw  (1<<_PA3)
		btfss  R0x0C,_Bit4
		xorwf  PORTA,f
		movlw  0x17
		call   Delay
		goto   L0x135
L0x135:
		movlw  0x34
		btfsc  PORTA,_PA0
		movlw  0x76
		movwf  PORTB
		movlw  0x30
		btfsc  PORTA,_PA0
		movlw  0x72
		movwf  PORTB
		call   L0x245
		movlw  0x34
		movwf  PORTB
		nop
		bcf    PORTA,_PA4
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_PA4
		decf   R0x0D,f
		btfsc  STATUS,Z
		goto   L0x13
		movlw  0x5
		btfsc  R0x0C,_Bit4
		movwf  R0x0D
		movlw  0x34
		btfsc  R0x0C,_Bit1
		movlw  0x74
		movwf  PORTB
		movlw  0x3A
		call   Delay
		movlw  0x34
		movwf  PORTB
		call   L0x15E
		call   L0x245
		call   L0x241
		call   L0x15E
		goto   L0x157
L0x157:
		return

L0x158:
		nop
		movlw  0x34
		btfsc  PORTA,_PA0
		movlw  0x76
		movwf  PORTB
		return
L0x15E:
		movlw  0x34
		movwf  PORTB
		goto   L0x161
L0x161:
		nop
		movlw  0x34
		btfsc  PORTA,_PA0
		movlw  0x76
		movwf  PORTB
		movlw  0x30
		btfsc  PORTA,_PA0
		movlw  0x72
		movwf  PORTB
		call   L0x245
		movlw  0x34
		movwf  PORTB
		nop
		bcf    PORTA,_PA4
		btfsc  PORTB,_InputSignal
		bsf    PORTA,_PA4
		call   L0x245
		call   L0x242
		movlw  0x34
		movwf  PORTB
		movlw  0x33
		call   Delay
		return

GetCodes:
		bcf    PORTB,_InputSignal
		bsf    STATUS,RP0
		bcf    PORTB,_InputSignal	; TRISB
		goto   $+1
		movlw  (1<<INTE)			; 0x10
		movwf  INTCON			; 0xB
		bsf    PORTB,_InputSignal
#if SLEEP
		sleep
#else
	NOP
#endif
		bcf    STATUS,RP0
		goto   $+1
		nop
		rrf    PORTB,W
		rlf    Code00,f
		bsf    Code00,0x1
		nop
		rrf    PORTB,W
		rlf    Code00,f
#if ORIGINAL
		call   L0x1D1
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code00,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code00,f
		goto   $+1
		rrf    PORTB,W
		rlf    Code00,f
		nop
		rrf    PORTB,W
		rlf    Code00,f
#if ORIGINAL
		call   L0x1D1
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code00,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code01,f
#if ORIGINAL
		call   L0x1D4
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code01,f
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code01,f
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code01,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code01,f
#if ORIGINAL
		call   L0x1D4
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code01,f
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code01,f
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code01,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code02,f
		nop
		rrf    PORTB,W
		rlf    Code02,f
#if ORIGINAL
		call   L0x1DA
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code02,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code02,f
#if ORIGINAL
		call   L0x1DA
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code02,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code02,f
#if ORIGINAL
		call   L0x1DA
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code02,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code02,f
#if ORIGINAL
		call   L0x1DD
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code03,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code03,f
#if ORIGINAL
		call   L0x1DD
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code03,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code03,f
		nop
		rrf    PORTB,W
		rlf    Code03,f
#if ORIGINAL
		call   L0x1DD
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code03,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code03,f
#if ORIGINAL
		call   L0x1DD
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code03,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code04,f
#if ORIGINAL
		call   L0x1E0
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code04,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code04,f
#if ORIGINAL
		call   L0x1E0
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code04,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code04,f
#if ORIGINAL
		call   L0x1E0
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code04,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code04,f
		goto   L0x1C0
L0x1C0:
		rrf    PORTB,W
		rlf    Code04,f
		nop
		rrf    PORTB,W
		rlf    Code05,f
#if ORIGINAL
		call   L0x1E3
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code05,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code05,f
#if ORIGINAL
		call   L0x1E3
#else
		GOTO	$+1
		rrf    PORTB,W
		rlf    Code05,f
		GOTO	$+1
#endif
		rrf    PORTB,W
		rlf    Code05,f
		goto   $+1
		rrf    PORTB,W
		rlf    Code05,f
		call   L0x240
		goto   $+1
		return

#if ORIGINAL
L0x1D1:
		rrf    PORTB,W
		rlf    Code00,f
		return
L0x1D4:
		rrf    PORTB,W
		rlf    Code01,f
		call   L0x1D7
L0x1D7:
		rrf    PORTB,W
		rlf    Code01,f
		return
L0x1DA:
		rrf    PORTB,W
		rlf    Code02,f
		return
L0x1DD:
		rrf    PORTB,W
		rlf    Code03,f
		return
L0x1E0:
		rrf    PORTB,W
		rlf    Code04,f
		return
L0x1E3:
		rrf    PORTB,W
		rlf    Code05,f
		return
#endif

L0x1E6:
		rlf    Code05,f
		rlf    Code05,f
		movlw  0x0D
		call   Delay
		nop
#if EEPROM
		bsf    STATUS,RP0
		bcf    EECON1 & 0x7F ,WREN
		bcf    STATUS,RP0
#else
		GOTO	$+1
		NOP
#endif
		bsf    R0x0C,_Bit4
		comf   Code03,W
		xorwf  Code01,W
		btfss  STATUS,Z
		bcf    R0x0C,_Bit4
		comf   Code04,W
		xorwf  Code02,W
		btfss  STATUS,Z
		bcf    R0x0C,_Bit4
		btfss  R0x0C,_Bit4
		goto   L0x22E
		swapf  Code00,W
		xorwf  Code00,W
		xorwf  Code05,W
		andlw  0xF0
		btfss  STATUS,Z
		bcf    R0x0C,_Bit4
		btfss  R0x0C,_Bit4
		goto   L0x232
		swapf  R0x12,W
		movwf  R0x14
		rrf    R0x14,f
		rrf    R0x14,f
		xorwf  R0x14,W
		andlw  0x3
		addlw  Code01	; 0x16
		movwf  FSR
		bcf    R0x0C,_Bit1
		movf   0x0,W
		xorwf  Code05,W
		andlw  0x4
		btfss  STATUS,Z
		bsf    R0x0C,_Bit1
		movf   Code00,W
		andlw  0x1F
		xorlw  0x11
		movlw  0x2
		btfss  STATUS,Z
		movwf  R0x13
		movf   Code01,W
		xorlw  0x5
		movlw  0x2
		btfss  STATUS,Z
		movwf  R0x13
		decfsz R0x13,f
		goto   L0x23A
		movf   R0x12,W
		xorwf  Code02,W
		andlw  0xF0
		btfsc  STATUS,Z
		goto   L0x23B
#if EEPROM
		clrf   EEADR
#else
		NOP
#endif
		movf   Code02,W
		movwf  R0x12
#if EEPROM
		movwf  EEDATA
		bsf    STATUS,RP0
		bsf    EECON1 & 0x7F,WREN
		movlw  0x55
		movwf  EECON2 & 0x7F
		movlw  0xAA
		movwf  EECON2 & 0x7F
		bsf    EECON1 & 0x7F,WR
		bcf    STATUS,RP0
#else
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
#endif
		return

L0x22E:
		movlw  0x0E
		call   Delay
		goto   L0x231
L0x231:
		return
L0x232:
		xorwf  R0x12,W
		xorlw  0x10
		andlw  0xF0
		movlw  (1<<_Bit1)
		btfsc  STATUS,Z
		xorwf  R0x0C,f
		call   L0x244
		call   L0x245
L0x23A:
		call   L0x241
L0x23B:
		call   L0x244
		return
Delay:
		movwf  R0x0E
L0x23E:
		decfsz R0x0E,f
		goto   L0x23E
L0x240:
		nop
L0x241:
		nop
L0x242:
		return    
L0x243:
		nop
L0x244:
		nop
L0x245:
		nop
		nop
L0x247:
		nop
L0x248:
		goto   L0x241
L0x249:
		movlw  0x64	; D'100'
		movwf  R0x11
L0x24B:
		clrwdt
		movlw  0x64	; D'100'
		movwf  R0x10
L0x24E:
		movlw  0x70
		call   Delay
		decfsz R0x10,f
		goto   L0x24E
		decfsz R0x11,f
		goto   L0x24B
		return

;0255  3FFF          addlw  0xff

		END
