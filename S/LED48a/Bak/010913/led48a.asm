; Date: 12-Sep-2001 Rev. A
;
;------------------- Project 'LED48a' ---------------
; 48-channel LED controller (custom design)

; Status: seems ok, not tested reaaly
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		FALSE 	; TRUE	; removes delay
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
; page 01
; set initial values
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc2
; 02
		CLRF	WrkR0
		CALL	Proc2
; 03
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc2
; 04
		MOVLW	0x20
		MOVWF	WrkR0
		CALL	Proc2
; 05
		CLRF	WrkR0
		CALL	Proc2
; 06
		MOVLW	0x20
		MOVWF	WrkR0
		CALL	Proc2
; 07
		MOVLW	0x04
		MOVWF	WrkR0
		CALL	Proc2
; 08
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc2
; 09
		MOVLW	0x04
		MOVWF	WrkR0
		CALL	Proc2
; 10
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc2
; 11
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc2
; 12
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc2
; 13
		MOVLW	0x02
		MOVWF	WrkR0
		CALL	Proc2
; 14
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc2
; 15
		MOVLW	0x02
		MOVWF	WrkR0
		CALL	Proc2
; 16
		MOVLW	0x40
		MOVWF	WrkR0
		CALL	Proc2
; 17
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc2
; 18
		MOVLW	0x40
		MOVWF	WrkR0
		CALL	Proc2
; 19
		MOVLW	0x08
		MOVWF	WrkR0
		CALL	Proc2
; 20
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc2
; 21
		MOVLW	0x08
		MOVWF	WrkR0
		CALL	Proc2
; 22
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc2
; 23
		MOVLW	.46-.23
		MOVWF	Cycle
Loop23:
		CALL	RL_R0
		DECFSZ	Cycle,f
		GOTO	Loop23
; 46
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc2

		MOVLW	.54-.47
		MOVWF	Cycle
Loop46:
		CALL	RL_R0a
		DECFSZ	Cycle,f
		GOTO	Loop46
; 54
		MOVLW	.61-.54
		MOVWF	Cycle
Loop54:
		CALL	RL_R0b
		DECFSZ	Cycle,f
		GOTO	Loop54
; 61
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc2

		MOVLW	.69-.62
		MOVWF	Cycle
Loop61:
		CALL	RL_R0a
		DECFSZ	Cycle,f
		GOTO	Loop61
; 69
		MOVLW	.76-.69
		MOVWF	Cycle
Loop69:
		CALL	RL_R0b
		DECFSZ	Cycle,f
		GOTO	Loop69
; 76
		MOVLW	0x01
		MOVWF	WrkR0
		CALL	Proc2

		MOVLW	.83-.76
		MOVWF	Cycle
Loop76:
		CALL	RL_R0a
		DECFSZ	Cycle,f
		GOTO	Loop76
; 84
		MOVLW	0xB6
		MOVWF	WrkR0
		CALL	Proc2

		MOVLW	.12
		MOVWF	Cycle
Loop84:
		CALL	RL_R0
		CALL	RL_R0a
		CALL	RL_R0b
		DECFSZ	Cycle,f
		GOTO	Loop84
; 121
		CALL	RL_R0b
		CALL	RL_R0b
		CALL	RL_R0b
		CALL	RL_R0b
		CALL	RL_R0b
		CALL	RL_R0b
		CALL	RL_R0b

#endif
		GOTO	Begin0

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

;--------------------------------------------------------------------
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

