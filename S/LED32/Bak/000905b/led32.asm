; Date: 05-Sep-2000 Rev. A
;
;------------------- Project 'LED32' ---------------
; 32-channel LED controller (custom design)

; Status: 
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG		FALSE	; TRUE	; removes delay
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
		CALL	Proc1

		MOVLW	.31
		MOVWF	Cycle
Rotate:
		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		CALL	Proc1
		DECFSZ	Cycle,f
		GOTO	Rotate

#else
; page 01
; set initial values
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		CALL	Proc1

; 02
		CALL	RL_Regs0_3Z

		MOVLW	.16-.03
		MOVWF	Cycle
Fill01_03:
		CALL	RL_Regs0_3N
		DECFSZ	Cycle,f
		GOTO	Fill01_03
; 16
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x0F
		MOVWF	WrkR3
		CALL	Proc1

; 17
		CALL	RL_Regs0_2Z

		MOVLW	.27-.17
		MOVWF	Cycle
Fill01_17:
		CALL	RL_Regs0_2N
		DECFSZ	Cycle,f
		GOTO	Fill01_17
; 28
		MOVLW	0x3F
		MOVWF	WrkR2
		MOVLW	0x0C
		MOVWF	WrkR3
		CALL	Proc1

; 29
		CALL	RL_Regs0_2Z
		MOVLW	0x00
		MOVWF	WrkR3

; 30
		CALL	RL_Regs0_2Z

		MOVLW	.41-.31
		MOVWF	Cycle
Fill01_31:
		CALL	RL_Regs0_2N
		DECFSZ	Cycle,f
		GOTO	Fill01_31

; page 02
; 01
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x0F
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

; 02
		CALL	RL_Regs0_1Z
; 03
		CALL	RL_Regs0_1N
; 04
		CALL	RL_Regs0_1N
; 05
		CALL	RL_Regs0_1N
; 06
		CALL	RL_Regs0_1N
; 07
		CALL	RL_Regs0_1N
; 08
		CALL	RL_Regs0_1N

; 09
		CALL	RL_Regs0_1N
		MOVLW	0x0C
		MOVWF	WrkR2
		CALL	Proc1

; 10
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		CALL	Proc1

; 11
		CALL	RL_Regs0_1Z
; 12
		CALL	RL_Regs0_1Z
; 13
		CALL	RL_Regs0_1N
; 14
		CALL	RL_Regs0_1N
; 15
		CALL	RL_Regs0_1N
; 16
		CALL	RL_Regs0_1N
; 17
		CALL	RL_Regs0_1N
; 18
		CALL	RL_Regs0_1N

; 19
		MOVLW	0xFC
		MOVWF	WrkR0
		MOVLW	0x0F
		MOVWF	WrkR1
		CALL	Proc1

; 20
		CALL	RL_Regs0_1Z
; 21
		CALL	RL_Regs0_1N
; 22
		CALL	RL_Regs0_1N
; 23
		MOVLW	0x3F
		MOVWF	WrkR0
		MOVLW	0x0C
		MOVWF	WrkR1
		CALL	Proc1
; 24
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		CALL	Proc1
; 25
		CALL	RL_Reg0Z
; 26
		CALL	RL_Reg0Z
; 27
		CALL	RL_Reg0Z
; 28
		CALL	RL_Reg0Z
; 29
		MOVLW	.40	; 4 sec
		CALL	Proc
; page 03
; 04
		MOVLW	0x01
		MOVWF	WrkR0
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0x00
		MOVWF	WrkR3
		CALL	Proc1

; 05

		MOVLW	.36-.05
		MOVWF	Cycle
Fill03_06:
		CALL	RL03N
		DECFSZ	Cycle,f
		GOTO	Fill03_06

; 35
		MOVLW	.15	; 1.5 sec
		CALL	Proc

; page 04
; 01
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVLW	0x7F
		MOVWF	WrkR1
		MOVLW	0xFE
		MOVWF	WrkR2
		MOVLW	0xFF
		MOVWF	WrkR3
		CALL	Proc1
; 02
		MOVLW	.17-.02
		MOVWF	Cycle
Fill04_03:
		CALL	RR_C
		DECFSZ	Cycle,f
		GOTO	Fill04_03

; 16 
		MOVLW	.40
		CALL	Proc
; page 05
; 06
		MOVLW	0x41
		MOVWF	WrkR0
		MOVLW	0x10
		MOVWF	WrkR1
		MOVLW	0x04
		MOVWF	WrkR2
		MOVLW	0x41
		MOVWF	WrkR3
		CALL	Proc1
; 07
		MOVLW	0xC3
		MOVWF	WrkR0
		MOVLW	0x30
		MOVWF	WrkR1
		MOVLW	0x0C
		MOVWF	WrkR2
		MOVLW	0xC3
		MOVWF	WrkR3
		CALL	Proc1
; 08
		MOVLW	0xC7
		MOVWF	WrkR0
		MOVLW	0x71
		MOVWF	WrkR1
		MOVLW	0x1C
		MOVWF	WrkR2
		MOVLW	0xC7
		MOVWF	WrkR3
		CALL	Proc1

; 09
		CALL	RL_Regs0_3Z
; 10
		CALL	RL_Regs0_3Z
; 11
		CALL	RL_Regs0_3Z
; 12
		CALL	RL_Regs0_3N
; 13
		CALL	RL_Regs0_3N
; 14
		CALL	RL_Regs0_3N
; 15
		CALL	RL_Regs0_3Z
; 16
		CALL	RL_Regs0_3Z
; 17
		CALL	RL_Regs0_3Z
; 18
		CALL	RL_Regs0_3N
; 19
		CALL	RL_Regs0_3N
; 20
		CALL	RL_Regs0_3N
; 21
		CALL	RL_Regs0_3Z
; 22
		CALL	RL_Regs0_3Z
; 23
		CALL	RL_Regs0_3Z
; 24
		CALL	RL_Regs0_3N
; 25
		CALL	RL_Regs0_3N
; 26
		CALL	RL_Regs0_3N
; 27
		CALL	RL_Regs0_3Z
; 28
		CALL	RL_Regs0_3Z
; 29
		CALL	RL_Regs0_3Z
; 30
		CALL	RL_Regs0_3N
; 31
		CALL	RL_Regs0_3N
; 32
		CALL	RL_Regs0_3N
; 33
		CALL	RL_Regs0_3Z
; 34
		CALL	RL_Regs0_3Z
; 35
		CALL	RL_Regs0_3Z
; 36
		CALL	RL_Regs0_3N
; 37
		CALL	RL_Regs0_3N
; 38
		CALL	RL_Regs0_3N
; 39
		CALL	RL_Regs0_3Z
; 40
		CALL	RL_Regs0_3Z
; 41
		MOVLW	0x18
		MOVWF	WrkR0
		MOVLW	0x86
		MOVWF	WrkR1
		MOVLW	0x61
		MOVWF	WrkR2
		MOVLW	0x18
		MOVWF	WrkR3
		CALL	Proc1
; 42
		MOVLW	0x10
		MOVWF	WrkR0
		MOVLW	0x04
		MOVWF	WrkR1
		MOVLW	0x21
		MOVWF	WrkR2
		MOVLW	0x10
		MOVWF	WrkR3
		CALL	Proc1

; 43
		MOVLW	0x00
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		CALL	Proc1
; 44
		MOVLW	.2
		CALL	Proc

; 46
		MOVLW	.62-.46
		MOVWF	Cycle
Fill05_46:
		CALL	RR_C1
		DECFSZ	Cycle,f
		GOTO	Fill05_46

; 61
		MOVLW	.15
		CALL	Proc
#endif
		GOTO	Begin0

#if 0
;--------------------------------------------------------------------
RL_Reg0N:
; shift left reg 0 for 2 bits
		CALL	RL00N_
RL00N:		CALL	RL00N_
		GOTO	Proc1

RL00N_:		BSF	STATUS,C
		RLF	WrkR0,f
		RETURN
#endif
;--------------------------------------------------------------------
RL_Reg0Z:
; shift left reg 0 for 2 bits
		CALL	RL00Z_
RL00Z:		CALL	RL00Z_
		GOTO	Proc1
RL00Z_:		BCF	STATUS,C
		RLF	WrkR0,f
		RETURN

;--------------------------------------------------------------------
RL_Regs0_1Z:
; shift left regs 0..1 for 2 bits
		CALL	RL01Z_
RL01Z:		CALL	RL01Z_
		GOTO	Proc1

RL01Z_:		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RETURN

;--------------------------------------------------------------------
RL_Regs0_1N:
; shift left regs 0..1 for 2 bits
		CALL	RL01N_
RL01N:		CALL	RL01N_
		GOTO	Proc1

RL01N_:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RETURN

;--------------------------------------------------------------------
RL_Regs0_2Z:
; shift left regs 0..2 for 2 bits with zero fill of 2 bits from LSB
		CALL	RL02_
RL02:		CALL	RL02_
		GOTO	Proc1

RL02_:		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RETURN

;--------------------------------------------------------------------
RL_Regs0_2N:
; shift left regs 0..2 for 2 bits with fill '1' of 2 bits from LSB
		CALL	RL02N_
RL02N:		CALL	RL02N_
		GOTO	Proc1

RL02N_:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RETURN

;--------------------------------------------------------------------
RL_Regs0_3Z:
; shift left regs 0..3 for 2 bits with zero fill of 2 bits from LSB
		CALL	RL03_
RL03:		CALL	RL03_
		GOTO	Proc1

RL03_:		BCF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		RETURN

;--------------------------------------------------------------------
RL_Regs0_3N:
; shift left regs 0..3 for 2 bits with non-zero fill of 2 bits from LSB
		CALL	RL03N_
RL03N:		CALL	RL03N_
		GOTO	Proc1

RL03N_:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		RETURN

;--------------------------------------------------------------------
RR_C:
		BCF	STATUS,C
		RRF	WrkR1,f
		RRF	WrkR0,f
		BCF	STATUS,C
		RLF	WrkR2,f
		RLF	WrkR3,f
		GOTO	Proc1

;--------------------------------------------------------------------
RR_C1:
		BSF	STATUS,C
		RRF	WrkR1,f
		RRF	WrkR0,f
		BSF	STATUS,C
		RRF	WrkR3,f
		RRF	WrkR2,f
		GOTO	Proc1

#if 0
;--------------------------------------------------------------------
RL_Reg3Z:
; shift left reg 3 with zero fill from LSB
		BCF	STATUS,C
RL_Reg3Za:	RLF	WrkR3,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Reg3N:
; shift left reg 3 with non-zero fill from LSB
		BSF	STATUS,C
		GOTO	RL_Reg3Za

#endif
;--------------------------------------------------------------------
RL_Reg1Z:
; shift left reg 1 with zero fill from LSB
		BCF	STATUS,C
RL_Reg1Za:	RLF	WrkR1,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Reg1N:
; shift left reg 1 with non-zero fill from LSB
		BSF	STATUS,C
		GOTO	RL_Reg1Za

;--------------------------------------------------------------------
RL_Reg2Z:
; shift left reg 2 with zero fill from LSB
		BCF	STATUS,C
RL_Reg2Za:	RLF	WrkR2,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Reg2N:
; shift left reg 2 with non-zero fill from LSB
		BSF	STATUS,C
		GOTO	RL_Reg2Za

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

