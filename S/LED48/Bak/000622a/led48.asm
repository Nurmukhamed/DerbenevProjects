; Date: 20-June-2000 Rev. A
;
;------------------- Project 'LED48' ---------------
; 48-channel LED controller (custom design)

; Status: 
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

; PIC 16C54 (final version) or 16F84 (test version)

#define PIC16F84	TRUE
#define DEBUG		TRUE


		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54B
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_ON & _XT_OSC
#endif

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
#if PIC16F84
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE
#endif

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

Begin0:
		CLRWDT
#if 1
; page 01
; set initial values
		MOVLW	0xFF
		MOVWF	WrkR0
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.50
		CALL	Proc
; 51
		BSF	WrkR5,5
		MOVLW	.2
		CALL	Proc
; 53
		BCF	WrkR5,5
		BSF	WrkR5,6
		MOVLW	.2
		CALL	Proc

; 55
		BCF	WrkR5,6
		BSF	WrkR5,7
		MOVLW	.2
		CALL	Proc

; 57
		BCF	WrkR5,7
		BSF	WrkR5,5
		MOVLW	.2
		CALL	Proc
; 59
		BCF	WrkR5,5
		BSF	WrkR5,6
		MOVLW	.2
		CALL	Proc
; page 02
; 01
		BCF	WrkR5,6
		BSF	WrkR5,7
		MOVLW	.2
		CALL	Proc
; 03
		BCF	WrkR5,7
		BSF	WrkR5,5
		MOVLW	.2
		CALL	Proc

; 05
		BCF	WrkR5,5
		BSF	WrkR5,6
		MOVLW	.2
		CALL	Proc
; 07
		BCF	WrkR5,6
		BSF	WrkR5,7
		MOVLW	.2
		CALL	Proc

; 09
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 11
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 13
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 15
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 17
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 19
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 21
		MOVLW	0xFF
		MOVWF	WrkR4
		MOVLW	0x7F
		MOVWF	WrkR5
		MOVLW	.2
		CALL	Proc

; 23
		MOVLW	0x00
		MOVWF	WrkR4
		MOVWF	WrkR5
		MOVLW	.20
		CALL	Proc

; 43
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.59-.44
		MOVWF	temp
Fill0_44:
		CALL	RL_Regs0_3
		DECFSZ	temp,f
		GOTO	Fill0_44

; 59
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

; 60
		MOVLW	.71-.60
		MOVWF	temp
Fill0_60:
		CALL	RL_Regs0_2
		DECFSZ	temp,f
		GOTO	Fill0_60

; page 03
; 11
		MOVLW	B'11111111'
		MOVWF	WrkR2
		MOVLW	B'00111100'
		MOVWF	WrkR3
		CALL	Proc1

; 12
		MOVLW	B'00110011'
		MOVWF	WrkR3
		CALL	Proc1

; 13
		MOVLW	B'00001111'
		MOVWF	WrkR3
		CALL	Proc1

; 14
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.26-.15
		MOVWF	temp
Fill1_15:
		CALL	RL_Regs0_2
		DECFSZ	temp,f
		GOTO	Fill1_15

; 26
		MOVLW	B'11111111'
		MOVWF	WrkR2
		MOVLW	B'00001100'
		MOVWF	WrkR3
		CALL	Proc1

; 27
		MOVLW	B'00000011'
		MOVWF	WrkR2
		CALL	Proc1

; 28
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.40-.29
		MOVWF	temp
Fill1_29:
		CALL	RL_Regs0_2
		DECFSZ	temp,f
		GOTO	Fill1_29

; 40
		MOVLW	B'11111111'
		MOVWF	WrkR2
		MOVLW	B'00000000'
		MOVWF	WrkR3
		CALL	Proc1

; 41
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.49-.42
		MOVWF	temp
Fill1_42:
		CALL	RL_Regs0_1
		DECFSZ	temp,f
		GOTO	Fill1_42
; 49
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'11111100'
		MOVWF	WrkR2
		CALL	Proc1

; 50
		MOVLW	B'11110011'
		MOVWF	WrkR2
		CALL	Proc1

; 51
		MOVLW	B'11001111'
		MOVWF	WrkR2
		CALL	Proc1

; 52
		MOVLW	B'00111111'
		MOVWF	WrkR2
		CALL	Proc1

; 53
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.61-.54
		MOVWF	temp
Fill1_54:
		CALL	RL_Regs0_1
		DECFSZ	temp,f
		GOTO	Fill1_54

; page 04
; 01
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'00111100'
		MOVWF	WrkR2
		CALL	Proc1

; 02
		MOVLW	B'00110011'
		MOVWF	WrkR2
		CALL	Proc1

; 03
		MOVLW	B'00001111'
		MOVWF	WrkR2
		CALL	Proc1

; 04
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.12-.05
		MOVWF	temp
Fill4_05:
		CALL	RL_Regs0_1
		DECFSZ	temp,f
		GOTO	Fill4_05

; 12
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'00001100'
		MOVWF	WrkR2
		CALL	Proc1

; 13
		MOVLW	B'11111100'
		MOVWF	WrkR0
		MOVLW	B'00000011'
		MOVWF	WrkR2
		CALL	Proc1

		MOVLW	.21-.14
		MOVWF	temp
Fill4_14:
		CALL	RL_Regs0_1
		DECFSZ	temp,f
		GOTO	Fill4_14

; 21
		MOVLW	B'11111111'
		MOVWF	WrkR1
		MOVLW	B'00000000'
		MOVWF	WrkR2
		CALL	Proc1

; 22
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1

		MOVLW	.29-.23
		MOVWF	temp
Fill4_23:
		CALL	RL_Regs0_1
		DECFSZ	temp,f
		GOTO	Fill4_23

; 29
		MOVLW	B'11111100'
		MOVWF	WrkR0
		MOVLW	B'00111111'
		MOVWF	WrkR1
		CALL	Proc1

		MOVLW	.33-.30
		MOVWF	temp
Fill4_30:
		CALL	RL_Reg0
		DECFSZ	temp,f
		GOTO	Fill4_30

; 33
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00111100'
		MOVWF	WrkR1
		CALL	Proc1

; 34
		MOVLW	B'00110011'
		MOVWF	WrkR1
		CALL	Proc1

; 35
		MOVLW	B'11111100'
		MOVWF	WrkR0
		MOVLW	B'00001111'
		MOVWF	WrkR1
		CALL	Proc1

; 36
		CALL	RL_Reg0
; 37
		CALL	RL_Reg0
; 38
		CALL	RL_Reg0

; 39
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00001100'
		MOVWF	WrkR1
		CALL	Proc1

; 40
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00000011'
		MOVWF	WrkR1
		CALL	Proc1
; 41
		MOVLW	B'11111100'
		MOVWF	WrkR0
		CALL	Proc1
; 42
		CALL	RL_Reg0

; 43
		CALL	RL_Reg0
; 44
		CALL	RL_Reg0

; 45
		MOVLW	B'11111111'
		MOVWF	WrkR0
		MOVLW	B'00000000'
		MOVWF	WrkR1
		CALL	Proc1
		GOTO	Begin0

;--------------------------------------------------------------------
RL_Reg0:
; shift left reg 0 for 2 bits
		CALL	RL00
RL00:		BSF	STATUS,C
		RLF	WrkR0,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Regs0_1:
; shift left regs 0..1 for 2 bits
		CALL	RL01
RL01:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Regs0_2:
; shift left regs 0..2 for 2 bits
		CALL	RL02
RL02:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		GOTO	Proc1

;--------------------------------------------------------------------
RL_Regs0_3:
; shift left regs 0..3 for 2 bits
		CALL	RL03
RL03:		BSF	STATUS,C
		RLF	WrkR0,f
		RLF	WrkR1,f
		RLF	WrkR2,f
		RLF	WrkR3,f
		GOTO	Proc1

;--------------------------------------------------------------------
Proc1:
		MOVLW	.1
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
		RETURN

;--------------------------------------------------------------------
		CALL	SetTimeout01
		CALL	ClearElapsedTime
		MOVLW	_RotateLeft
		CALL	SetEffect
		CALL	Process
#endif
		CALL	SetInitialValue02
		CALL	SetDelayValue01
		CALL	SetTimeout02
		CALL	ClearElapsedTime
		MOVLW	_RotateRight
		CALL	SetEffect
		CALL	Process

;	goto $
		GOTO	Begin0

;--------------------------------------------------------------------
UpdateOutput:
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

#if PIC16F84
		RETURN
#else
		RETLW	0
#endif
		
;--------------------------------------------------------------------
Init:
; Initialize variables
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F84
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary
#else
; Set Program Page 0 (00h-1ffh)
		BCF	STATUS,PA1	; this seems to be unnecessary
		BCF	STATUS,PA0
#endif

#if PIC16F84
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0
#else
		MOVLW	_Init_A
		TRIS	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		TRIS	PORTB		; Set data direction for PORTB
#endif
; set prescaler to WDT, set 1:128 prescaler rate
; 
#if PIC16F84
		CLRWDT
		CLRF	TMR0
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
#else
		CLRWDT
		CLRF	TMR0
		MOVLW	(0<<T0CS)+(0<<T0SE)+(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		OPTION
#endif
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetInitialValue01:
		MOVLW	_PreloadA_01
		MOVWF	WrkA
		MOVLW	_PreloadB_01
		MOVWF	WrkB
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetInitialValue02:
		MOVLW	_PreloadA_02
		MOVWF	WrkA
		MOVLW	_PreloadB_02
		MOVWF	WrkB
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetTimeout01:
		MOVLW	_CountValueG_01
		MOVWF	TimeoutG
		MOVLW	_CountValueH_01
		MOVWF	TimeoutH
		MOVLW	_CountValueL_01
		MOVWF	TimeoutL
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetTimeout02:
		MOVLW	_CountValueG_02
		MOVWF	TimeoutG
		MOVLW	_CountValueH_02
		MOVWF	TimeoutH
		MOVLW	_CountValueL_02
		MOVWF	TimeoutL
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetDelayValue01:
		MOVLW	.2
		MOVWF	DelayValue
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetEffect:
		MOVWF	EffectNumber
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
_RotateLeft		EQU	0x00
_RotateRight		EQU	0x01
_MaxNumberOfEffects	EQU	0x02
;--------------------------------------------------------------------
Effect:
		MOVLW	_RotateLeft
		SUBWF	EffectNumber,w
		BTFSC	STATUS,Z
		GOTO	RotateLeft
		MOVLW	_RotateRight
		SUBWF	EffectNumber,w
		BTFSC	STATUS,Z
		GOTO	RotateRight
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
RotateLeft:
; shift (rotate) data right

		BCF	STATUS,C
		BTFSC	WrkA,1
		BSF	STATUS,C
		RLF	WrkB,f
		RLF	WrkA,f

		MOVLW	0x03
		ANDWF	WrkA,f
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
RotateRight:
; shift (rotate) data left
		RRF	WrkA,f
		RRF	WrkB,f
		BCF	WrkA,1
		BTFSC	STATUS,C
		BSF	WrkA,1
		MOVLW	0x03
		ANDWF	WrkA,f
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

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
		MOVWF	temp
Delay100ms01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		DECFSZ	temp,f
		GOTO	Delay100ms01	; 10mks for one cycle

		DECFSZ	DelayInt,f
		GOTO	DelayS2

		DECFSZ	DelayVal,f
		GOTO	DelayS1
#endif
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
Process:
		CLRWDT
; update ports
;		MOVF	WrkA,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
;		MOVWF	PORTA
;		MOVF	WrkB,w
;		BTFSC	PORTA,_Inversion
;		XORLW	0xFF
;		MOVWF	PORTB

		CALL	Effect
		CALL	Delay

;#if !DEBUG
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		GOTO	ProcessRet
;#endif
		GOTO	Process
ProcessRet:
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif


;------------------ Increment Elapsed Time --------------------------
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------- Timeout Check --------------------------
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,W		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		ANDLW	0
; Timeout has been reached
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

TE_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
#if PIC16F84
		RETURN
#else
		RETLW	1
#endif


;--------------------------------------------------------------------
		END

