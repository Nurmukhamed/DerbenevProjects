; Date: 13-Dec-2001 Rev. A
;
;------------------- Project 'LED48a' ---------------
; 48-channel LED controller (custom design)

; Status: seems ok, not tested really
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		FALSE	; removes delay
#define TEST		FALSE	; test registers (moving '1')

		TITLE	"Project"

		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC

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
; page 00
; set initial values
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x0F
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc5
; 01
		MOVLW	0x07
		MOVWF	WrkR1
		CALL	Proc5
; 02
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc5
; 03
		MOVLW	0x01
		MOVWF	WrkR1
		CALL	Proc5
; 04
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc5
; 05
		MOVLW	0x7F
		MOVWF	WrkR0
		CALL	Proc5
; 06
		MOVLW	0x3F
		MOVWF	WrkR0
		CALL	Proc5
; 07
		MOVLW	0x1F
		MOVWF	WrkR0
		CALL	Proc5
; 08
		MOVLW	0x0F
		MOVWF	WrkR0
		CALL	Proc5
; 09
		MOVLW	0x07
		MOVWF	WrkR0
		CALL	Proc5
; 10
		MOVLW	0x03
		MOVWF	WrkR0
		CALL	Proc5
; 11
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc5
; 12
		MOVLW	0x00
		MOVWF	WrkR0
		MOVLW	(.33-.12)*5
		CALL	Proc

; 33
		MOVLW	0x40
		MOVWF	WrkR0
		CALL	Proc5
; 34
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc5
; 35
		MOVLW	0xF0
		MOVWF	WrkR0
		MOVLW	0x01
		MOVWF	WrkR1
		CALL	Proc5
; 36
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x03
		MOVWF	WrkR1
		CALL	Proc5
; 37
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x07
		MOVWF	WrkR1
		CALL	Proc5
; 38
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc5
; 39
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x0F
		MOVWF	WrkR2
		MOVLW	(.53-.39)*5
		CALL	Proc
; 53
		MOVLW	0xDF
		MOVWF	WrkR1
		CALL	Proc5

; 54
		MOVLW	0x9F
		MOVWF	WrkR1
		CALL	Proc5
; 55
		MOVLW	0x1F
		MOVWF	WrkR1
		CALL	Proc5
; 56
		MOVLW	0x0E
		MOVWF	WrkR2
		CALL	Proc5
; 57
		MOVLW	0x0C
		MOVWF	WrkR2
		CALL	Proc5
; 58
		MOVLW	0x08
		MOVWF	WrkR2
		CALL	Proc5
; 59
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc5
; 60
		MOVLW	0x08
		MOVWF	WrkR2
		CALL	Proc5
; 61
		MOVLW	0x0C
		MOVWF	WrkR2
		CALL	Proc5
; 62
		MOVLW	0x0E
		MOVWF	WrkR2
		CALL	Proc5
; 63
		MOVLW	0x0F
		MOVWF	WrkR2
		CALL	Proc5
; 64
		MOVLW	0x9F
		MOVWF	WrkR1
		CALL	Proc5
; 65
		MOVLW	0xDF
		MOVWF	WrkR1
		CALL	Proc5
; 66
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc5
; 67
		CALL	Proc5
; 68
		MOVLW	0x07
		MOVWF	WrkR2
		CALL	Proc5
; 69
		MOVLW	0x03
		MOVWF	WrkR2
		CALL	Proc5
; 70
		MOVLW	0x01
		MOVWF	WrkR2
		CALL	Proc5
; 71
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc5
; 72
		MOVLW	0x7F
		MOVWF	WrkR1
		CALL	Proc5
; 73
		MOVLW	0x3F
		MOVWF	WrkR1
		CALL	Proc5
; 74
		MOVLW	0x1F
		MOVWF	WrkR1
		CALL	Proc5
; 75
		MOVLW	0x3F
		MOVWF	WrkR1
		CALL	Proc5
; 76
		MOVLW	0x7F
		MOVWF	WrkR1
		CALL	Proc5
; 77
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc5
; 78
		MOVLW	0xDF
		MOVWF	WrkR1
		MOVLW	0x01
		MOVWF	WrkR2
		CALL	Proc5
; 79
		MOVLW	0x9F
		MOVWF	WrkR1
		MOVLW	0x03
		MOVWF	WrkR2
		CALL	Proc5
; 80
		MOVLW	0x1F
		MOVWF	WrkR1
		MOVLW	0x07
		MOVWF	WrkR2
		CALL	Proc5
; 81
		MOVLW	0x0E
		MOVWF	WrkR2
		CALL	Proc5
; 82
		MOVLW	0x0C
		MOVWF	WrkR2
		CALL	Proc5
; 83
		MOVLW	0x08
		MOVWF	WrkR2
		CALL	Proc5
; 84
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc40
; 85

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
Proc40:
		MOVLW	.40
		GOTO	Proc
Proc5:
		MOVLW	.5
		GOTO	Proc

Proc1:
		MOVLW	.1
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
		RETURN

Proc2:
		MOVLW	.2
		GOTO	Proc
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
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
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
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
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
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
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
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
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
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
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
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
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
; Delay100ms
		MOVLW	.100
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

