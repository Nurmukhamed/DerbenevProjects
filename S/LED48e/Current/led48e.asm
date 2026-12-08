; Date: 22-Mar-2002 Rev. A
;
;------------------- Project 'LED48e' ---------------
; 48-channel LED controller (custom design)
; princess2.xls

; Status: not tested
;
; F=8 MHz
; 1 command=1 mks or 2 mks

#define DEBUG		0	; removes delay
#define TEST		0	; test registers (moving '1')

		TITLE	"Project"

			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
Start:
 		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

Begin0:
		CLRWDT
#if TEST
; set initial values
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc1

		MOVLW	.47
		MOVWF	Cycle
Rotate:
		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		RLF	WrkR4,f
		RLF	WrkR5,f
		CALL	Proc1
		DECFSZ	Cycle,f
		GOTO	Rotate

#else
; set initial values
#if 0
; 01
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc1
; 02
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc1
; 03
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc1
#endif
; 04
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0x81
		MOVWF	WrkR3
		MOVLW	0x07
		MOVWF	WrkR4
		CALL	Proc1
; 05
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0xC2
		MOVWF	WrkR3
		CALL	Proc1
; 06
		MOVLW	0xE0
		MOVWF	WrkR0
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc1
; 07
		MOVLW	0xC0
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR2
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc1
; 08
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0xB0
		MOVWF	WrkR2
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc1
; 09
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0xFD
		MOVWF	WrkR3
		CALL	Proc1
; 10
		MOVLW	0xFE
		MOVWF	WrkR1
		MOVLW	0xFE
		MOVWF	WrkR3
		MOVLW	0x03
		MOVWF	WrkR4
		CALL	Proc1
; 11
		MOVLW	0xFC
		MOVWF	WrkR1
		MOVLW	0xFC
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 12
		MOVLW	0xF8
		MOVWF	WrkR1
		MOVLW	0x7F
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
; 13
		MOVLW	0xF0
		MOVWF	WrkR1
		MOVLW	0xBF
		MOVWF	WrkR2
		MOVLW	0x7C
		MOVWF	WrkR3
		CALL	Proc1
; 14
		MOVLW	0xE0
		MOVWF	WrkR1
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0x3D
		MOVWF	WrkR3
		CALL	Proc1
; 15
		MOVLW	0xC0
		MOVWF	WrkR1
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0x1E
		MOVWF	WrkR3
		CALL	Proc1
; 16
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0x0E
		MOVWF	WrkR3
		CALL	Proc1
; 17
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0x05
		MOVWF	WrkR3
		CALL	Proc1
; 18
		MOVLW	0xBE
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1
; 19
		MOVLW	0x7C
		MOVWF	WrkR2
		MOVLW	0x40
		MOVWF	WrkR3
		CALL	Proc1
; 20
		MOVLW	0xB4
		MOVWF	WrkR2
		MOVLW	0xA0
		MOVWF	WrkR3
		CALL	Proc1
; 21
		MOVLW	0x30
		MOVWF	WrkR2
		MOVLW	0x11
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 22
		MOVLW	0x20
		MOVWF	WrkR2
		MOVLW	0x4A
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 23
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0xA4
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 24
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		MOVLW	0xF3
		MOVWF	WrkR2
		MOVLW	0x13
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 25
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVLW	0xCC
		MOVWF	WrkR1
		MOVLW	0x0C
		MOVWF	WrkR2
		MOVLW	0x48
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 26
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		MOVLW	0xF3
		MOVWF	WrkR2
		MOVLW	0xA7
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 27
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVLW	0xCC
		MOVWF	WrkR1
		MOVLW	0x0C
		MOVWF	WrkR2
		MOVLW	0x10
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 28
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		MOVLW	0xF3
		MOVWF	WrkR2
		MOVLW	0x4B
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 29
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVLW	0xCC
		MOVWF	WrkR1
		MOVLW	0x0C
		MOVWF	WrkR2
		MOVLW	0xA4
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 30
		MOVLW	0x33
		MOVWF	WrkR0
		MOVLW	0x33
		MOVWF	WrkR1
		MOVLW	0x73
		MOVWF	WrkR2
		MOVLW	0x10
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 31
		MOVLW	0xCC
		MOVWF	WrkR0
		MOVLW	0xCC
		MOVWF	WrkR1
		MOVLW	0x8C
		MOVWF	WrkR2
		MOVLW	0x48
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 32
		MOVLW	0x00
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVLW	0xA5
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 33
		MOVLW	0x0C
		MOVWF	WrkR1
		MOVLW	0x12
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 34
		MOVLW	0x1E
		MOVWF	WrkR1
		MOVLW	0x48
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 35
		MOVLW	0x3F
		MOVWF	WrkR1
		MOVLW	0x40
		MOVWF	WrkR2
		MOVLW	0xE4
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 36
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR1
		MOVLW	0x80
		MOVWF	WrkR2
		MOVLW	0xF0
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 37
		MOVLW	0xC0
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0xF9
		MOVWF	WrkR3
		MOVLW	0x03
		MOVWF	WrkR4
		CALL	Proc1
; 38
		MOVLW	0xE0
		MOVWF	WrkR0
		MOVLW	0x01
		MOVWF	WrkR2
		MOVLW	0xFE
		MOVWF	WrkR3
		MOVLW	0x07
		MOVWF	WrkR4
		CALL	Proc1
; 39
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR2
		MOVLW	0xF8
		MOVWF	WrkR3
		MOVLW	0x03
		MOVWF	WrkR4
		CALL	Proc1
; 40
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x47
		MOVWF	WrkR2
		MOVLW	0xF0
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 41
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x8F
		MOVWF	WrkR2
		MOVLW	0xE0
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
; 42
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x1F
		MOVWF	WrkR2
		MOVLW	0x41
		MOVWF	WrkR3
		CALL	Proc1
; 43
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0x02
		MOVWF	WrkR3
		CALL	Proc1
; 44
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x1F
		MOVWF	WrkR2
		MOVLW	0x04
		MOVWF	WrkR3
		CALL	Proc1
; 45
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x4F
		MOVWF	WrkR2
		MOVLW	0x08
		MOVWF	WrkR3
		CALL	Proc1
; 46
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x87
		MOVWF	WrkR2
		MOVLW	0x10
		MOVWF	WrkR3
		CALL	Proc1
; 47
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR2
		MOVLW	0x25
		MOVWF	WrkR3
		CALL	Proc1
; 48
		MOVLW	0xE0
		MOVWF	WrkR0
		MOVLW	0x01
		MOVWF	WrkR2
		MOVLW	0x4A
		MOVWF	WrkR3
		CALL	Proc1
; 49
		MOVLW	0xC0
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0x90
		MOVWF	WrkR3
		CALL	Proc1
; 50
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR1
		MOVLW	0x40
		MOVWF	WrkR2
		MOVLW	0x24
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 51
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR1
		MOVLW	0x80
		MOVWF	WrkR2
		MOVLW	0x48
		MOVWF	WrkR3
		MOVLW	0x2
		MOVWF	WrkR4
		CALL	Proc1
; 52
		MOVLW	0x1E
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0x91
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 53
		MOVLW	0x0C
		MOVWF	WrkR1
		MOVLW	0x26
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 54
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0x48
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 55
		MOVLW	0x0C
		MOVWF	WrkR1
		MOVLW	0x40
		MOVWF	WrkR2
		MOVLW	0x90
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 56
		MOVLW	0x12
		MOVWF	WrkR1
		MOVLW	0x80
		MOVWF	WrkR2
		MOVLW	0x20
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 57
		MOVLW	0x21
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0x45
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 58
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0x4C
		MOVWF	WrkR1
		MOVLW	0x9A
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 59
		MOVLW	0x40
		MOVWF	WrkR0
		MOVLW	0x92
		MOVWF	WrkR1
		MOVLW	0x10
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 60
		MOVLW	0x20
		MOVWF	WrkR0
		MOVLW	0x21
		MOVWF	WrkR1
		MOVLW	0xC1
		MOVWF	WrkR2
		MOVLW	0x23
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 61
		MOVLW	0x90
		MOVWF	WrkR0
		MOVLW	0x4C
		MOVWF	WrkR1
		MOVLW	0x02
		MOVWF	WrkR2
		MOVLW	0x44
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 62
		MOVLW	0x48
		MOVWF	WrkR0
		MOVLW	0x92
		MOVWF	WrkR1
		MOVLW	0x04
		MOVWF	WrkR2
		MOVLW	0x8A
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
; 63
		MOVLW	0x24
		MOVWF	WrkR0
		MOVLW	0x21
		MOVWF	WrkR1
		MOVLW	0x09
		MOVWF	WrkR2
		MOVLW	0x11
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 64
		MOVLW	0x92
		MOVWF	WrkR0
		MOVLW	0x40
		MOVWF	WrkR1
		MOVLW	0x92
		MOVWF	WrkR2
		MOVLW	0x40
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 65
		MOVLW	0x49
		MOVWF	WrkR0
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0x64
		MOVWF	WrkR2
		MOVLW	0x44
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 66
		MOVLW	0x24
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0x89
		MOVWF	WrkR2
		MOVLW	0x88
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
; 67
		MOVLW	0x12
		MOVWF	WrkR0
		MOVLW	0x12
		MOVWF	WrkR2
		MOVLW	0x11
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 68
		MOVLW	0x09
		MOVWF	WrkR0
		MOVLW	0x24
		MOVWF	WrkR2
		MOVLW	0x22
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 69
		MOVLW	0x04
		MOVWF	WrkR0
		MOVLW	0x0C
		MOVWF	WrkR1
		MOVLW	0x08
		MOVWF	WrkR2
		MOVLW	0x25
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 70
		MOVLW	0x02
		MOVWF	WrkR0
		MOVLW	0x1E
		MOVWF	WrkR1
		MOVLW	0x90
		MOVWF	WrkR2
		MOVLW	0x88
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
; 71
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x3F
		MOVWF	WrkR1
		MOVLW	0x60
		MOVWF	WrkR2
		MOVLW	0x10
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 72
		MOVLW	0x80
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR1
		MOVLW	0x80
		MOVWF	WrkR2
		MOVLW	0x20
		MOVWF	WrkR3
		MOVLW	0x02
		MOVWF	WrkR4
		CALL	Proc1
; 73
		MOVLW	0xC0
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0x45
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 74
		MOVLW	0xE0
		MOVWF	WrkR0
		MOVLW	0x01
		MOVWF	WrkR2
		MOVLW	0x8A
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
; 75
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR2
		MOVLW	0x11
		MOVWF	WrkR3
		MOVLW	0x01
		MOVWF	WrkR4
		CALL	Proc1
; 76
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x87
		MOVWF	WrkR2
		MOVLW	0x24
		MOVWF	WrkR3
		MOVLW	0x2
		MOVWF	WrkR4
		CALL	Proc1
; 77
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x4F
		MOVWF	WrkR2
		MOVLW	0x48
		MOVWF	WrkR3
		MOVLW	0x04
		MOVWF	WrkR4
		CALL	Proc1
; 78
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x1F
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		CALL	Proc1
#endif
		GOTO	Begin0

#if 0
;--------------------------------------------------------------------
RL_R0:
; cyclic shift left reg 0
		BCF	STATUS,C
		RLF	WrkR0,f
		BTFSC	STATUS,C
		BSF	WrkR0,0
		GOTO	Proc2

;--------------------------------------------------------------------
RL_R0a:
; shift left reg 0 (non-zero fill)
		BSF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc2

;--------------------------------------------------------------------
RL_R0b:
; shift left reg 0 (zero fill)
		BCF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc2

#endif

;--------------------------------------------------------------------
Proc1:
		MOVLW	.1
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
		RETURN

;--------------------------------------------------------------------
UpdateOutput:
#if DEBUG
		RETURN
#endif
; 
		MOVLW	(1<<_EnableSelect)^0xFF
		MOVWF	PORTA		; deselect registers

; set data for reg0
		MOVF	WrkR0,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register0
		MOVLW	0x00
		MOVWF	RAMportA
		MOVWF	PORTA
; select register0
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
		
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg1
		MOVF	WrkR1,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register1
		MOVLW	0x01
		MOVWF	RAMportA
		MOVWF	PORTA
; select register1
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg2
		MOVF	WrkR2,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register2
		MOVLW	0x02
		MOVWF	RAMportA
		MOVWF	PORTA
; select register2
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg3
		MOVF	WrkR3,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register3
		MOVLW	0x03
		MOVWF	RAMportA
		MOVWF	PORTA
; select register3
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg4
		MOVF	WrkR4,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register4
		MOVLW	0x04
		MOVWF	RAMportA
		MOVWF	PORTA
; select register4
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg5
		MOVF	WrkR5,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register5
		MOVLW	0x05
		MOVWF	RAMportA
		MOVWF	PORTA
; select register5
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

		RETURN
		
;--------------------------------------------------------------------
Init:
; Initialize variables
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0

; set prescaler to WDT, set 1:128 prescaler rate
; 
		CLRWDT
		CLRF	TMR0
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		RETURN

;--------------------------------------------------------------------
Delay:
#if !DEBUG
; Delay nn*100ms
		MOVF	DelayValue,w
		MOVWF	DelayVal
DelayS1:
; Delay200ms
		MOVLW	.200
		MOVWF	DelayInt
DelayS2:
		MOVLW	.100
		MOVWF	Delay1
Delay100ms01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		CLRWDT
		DECFSZ	Delay1,f
		GOTO	Delay100ms01	; 10mks for one cycle

		DECFSZ	DelayInt,f
		GOTO	DelayS2

		DECFSZ	DelayVal,f
		GOTO	DelayS1
#else
		CLRWDT
#endif
		RETURN

;--------------------------------------------------------------------
		END

