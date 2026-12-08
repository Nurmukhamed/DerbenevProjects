; Date: 30-Mar-2002 Rev. A
;
;------------------- Project 'LED48e' ---------------
; 48-channel LED controller (custom design)
; mercur.xls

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
; 01
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x1F
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc2
; 03
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc2
; 05
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc2
; 07
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc2
; 09
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc2
; 11
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc2
; 13
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc2
; 15
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc2
; 17
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc2
; 19
		MOVLW	0x1E
		MOVWF	WrkR1
		CALL	Proc2
; 21
		MOVLW	0x1C
		MOVWF	WrkR1
		CALL	Proc2
; 23
		MOVLW	0x18
		MOVWF	WrkR1
		CALL	Proc2
; 25
		MOVLW	0x10
		MOVWF	WrkR1
		CALL	Proc2
; 27
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	D'60'
		CALL	Proc
; 28
		MOVLW	0x10
		MOVWF	WrkR1
		CALL	Proc2
; 30
		MOVLW	0x18
		MOVWF	WrkR1
		CALL	Proc2
; 32
		MOVLW	0x1C
		MOVWF	WrkR1
		CALL	Proc2
; 34
		MOVLW	0x1E
		MOVWF	WrkR1
		CALL	Proc2
; 36
		MOVLW	0x1F
		MOVWF	WrkR1
		CALL	Proc2
; 38
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc2
; 40
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc2
; 42
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc2
; 44
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc2
; 46
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc2
; 48
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc2
; 50
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc2
; 52
		MOVLW	0xFF
		MOVWF	WrkR0
		CALL	Proc2

; 54
		MOVLW	D'30'
		CALL	Proc
; 55
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc2
; 57
		MOVLW	0x17
		MOVWF	WrkR1
		CALL	Proc2
; 59
		MOVLW	0x1B
		MOVWF	WrkR1
		CALL	Proc2
; 61
		MOVLW	0x1D
		MOVWF	WrkR1
		CALL	Proc2
; 63
		MOVLW	0x1E
		MOVWF	WrkR1
		CALL	Proc2
; 65
		MOVLW	0x1F
		MOVWF	WrkR1
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc2
; 67
		MOVLW	0xBF
		MOVWF	WrkR0
		CALL	Proc2
; 69
		MOVLW	0xDF
		MOVWF	WrkR0
		CALL	Proc2
; 71
		MOVLW	0xEF
		MOVWF	WrkR0
		CALL	Proc2
; 73
		MOVLW	0xF7
		MOVWF	WrkR0
		CALL	Proc2
; 75
		MOVLW	0xFB
		MOVWF	WrkR0
		CALL	Proc2
; 77
		MOVLW	0xFD
		MOVWF	WrkR0
		CALL	Proc2
; 79
		MOVLW	0xFE
		MOVWF	WrkR0
		CALL	Proc2
; 81
		MOVLW	0xFD
		MOVWF	WrkR0
		CALL	Proc2
; 83
		MOVLW	0xFB
		MOVWF	WrkR0
		CALL	Proc2
; 85
		MOVLW	0xF7
		MOVWF	WrkR0
		CALL	Proc2
; 87
		MOVLW	0xEF
		MOVWF	WrkR0
		CALL	Proc2
; 89
		MOVLW	0xDF
		MOVWF	WrkR0
		CALL	Proc2
; 91
		MOVLW	0xBF
		MOVWF	WrkR0
		CALL	Proc2
; 93
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc2
; 95
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x1E
		MOVWF	WrkR1
		CALL	Proc2
; 97
		MOVLW	0x1D
		MOVWF	WrkR1
		CALL	Proc2
; 99
		MOVLW	0x1B
		MOVWF	WrkR1
		CALL	Proc2
; 101
		MOVLW	0x17
		MOVWF	WrkR1
		CALL	Proc2
; 103
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc2
; 105
		MOVLW	0x1F
		MOVWF	WrkR1
		MOVLW	D'20'	; 2 sec
		CALL	Proc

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
Proc2:
		MOVLW	.2
		GOTO	Proc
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

