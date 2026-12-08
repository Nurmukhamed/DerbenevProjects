; Date: 2004-0220
;------- Project 'LED48_10' -------
; 14 channels (used) of 48 total
; Status: not tested

#define CLOCK	D'4000000'
#define	PIC16F819	1
#define DEBUG	0
#define TEST	0

			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _XT_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CALL	Init
#if TEST
			CLRF	RAMportB
Loop01:
			CLRWDT
			MOVF	RAMportB,w
			MOVWF	PORTB
			INCF	RAMportB,f
			GOTO	Loop01
			
#endif
			
Begin0:
			CLRWDT
; page 1 of 6
; set initial values
; 01
			MOVLW	0xFE
			MOVWF	WrkR0
			MOVLW	0xFF
			MOVWF	WrkR1
			MOVWF	WrkR2
			MOVWF	WrkR3
			MOVWF	WrkR4
			MOVWF	WrkR5
			CALL	Proc01
; 02
			CALL	ShiftLeftZ
			CALL	Proc01
; 03
			CALL	ShiftLeftZ
			CALL	Proc01
; 04
			CALL	ShiftLeftZ
			CALL	Proc01
; 05
			CALL	ShiftLeftZ
			CALL	Proc01
; 06
			CALL	ShiftLeftZ
			CALL	Proc01
; 07
			CALL	ShiftLeftZ
			CALL	Proc01
; 08
			CALL	ShiftLeftZ
			CALL	Proc01
; 09
			CALL	ShiftLeftZ
			CALL	Proc01
; 10
			CALL	ShiftLeftZ
			CALL	Proc01
; 11
			CALL	ShiftLeftZ
			CALL	Proc01
; 12
			CALL	ShiftLeftZ
			CALL	Proc01
; 13
			CALL	ShiftLeftZ
			CALL	Proc01
; 14
			CALL	ShiftLeftZ
			CALL	Proc01
; 15
			CALL	Proc50
; 16
			CALL	ShiftLeft1
			CALL	Proc01
; 17
			CALL	ShiftLeft1
			CALL	Proc01
; 18
			CALL	ShiftLeft1
			CALL	Proc01
; 19
			CALL	ShiftLeft1
			CALL	Proc01
; 20
			CALL	ShiftLeft1
			CALL	Proc01
; 21
			CALL	ShiftLeft1
			CALL	Proc01
; 22
			CALL	ShiftLeft1
			CALL	Proc01
; 23
			CALL	ShiftLeft1
			CALL	Proc01
; 24
			CALL	ShiftLeft1
			CALL	Proc01
; 25
			CALL	ShiftLeft1
			CALL	Proc01
; 26
			CALL	ShiftLeft1
			CALL	Proc01
; 27
			CALL	ShiftLeft1
			CALL	Proc01
; 28
			CALL	ShiftLeft1
			CALL	Proc01
; 29
			CALL	ShiftLeft1
			CALL	Proc30
; 30
			CALL	ShiftRightZ
			CALL	Proc01
; 31
			CALL	ShiftRightZ
			CALL	Proc01
; 32
			CALL	ShiftRightZ
			CALL	Proc01
; 33
			CALL	ShiftRightZ
			CALL	Proc01
; 34
			CALL	ShiftRightZ
			CALL	Proc01
; 35
			CALL	ShiftRightZ
			CALL	Proc01
; 36
			CALL	ShiftRightZ
			CALL	Proc01
; 37
			CALL	ShiftRightZ
			CALL	Proc01
; 38
			CALL	ShiftRightZ
			CALL	Proc01
; 39
			CALL	ShiftRightZ
			CALL	Proc01
; 40
			CALL	ShiftRightZ
			CALL	Proc01
; 41
			CALL	ShiftRightZ
			CALL	Proc01
; 42
			CALL	ShiftRightZ
			CALL	Proc01
; 43
			CALL	ShiftRightZ
			CALL	Proc01
; page 2 of 2
; 01
			CALL	Proc50
; 02
			CALL	ShiftRight1
			CALL	Proc01
; 03
			CALL	ShiftRight1
			CALL	Proc01
; 04
			CALL	ShiftRight1
			CALL	Proc01
; 05
			CALL	ShiftRight1
			CALL	Proc01
; 06
			CALL	ShiftRight1
			CALL	Proc01
; 07
			CALL	ShiftRight1
			CALL	Proc01
; 08
			CALL	ShiftRight1
			CALL	Proc01
; 09
			CALL	ShiftRight1
			CALL	Proc01
; 10
			CALL	ShiftRight1
			CALL	Proc01
; 11
			CALL	ShiftRight1
			CALL	Proc01
; 12
			CALL	ShiftRight1
			CALL	Proc01
; 13
			CALL	ShiftRight1
			CALL	Proc01
; 14
			CALL	ShiftRight1
			CALL	Proc01
; 15
			CALL	ShiftRight1
			CALL	Proc30

; loop
			GOTO	Begin0


;--------------------------------------------------------------------
ShiftLeftZ:
			BCF	STATUS,C
			RLF	WrkR0,f
			RLF	WrkR1,f
			RETURN
;--------------------------------------------------------------------
ShiftLeft1:
			BSF	STATUS,C
			RLF	WrkR0,f
			RLF	WrkR1,f
			RETURN
;--------------------------------------------------------------------
ShiftRightZ:
			BCF	STATUS,C
			BCF	WrkR0,6
			RRF	WrkR1,f
			RRF	WrkR0,f
			RETURN
;--------------------------------------------------------------------
ShiftRight1:
			BSF	STATUS,C
			BSF	WrkR0,6
			RRF	WrkR1,f
			RRF	WrkR0,f
			RETURN

;--------------------------------------------------------------------
Proc01:
		MOVLW	D'1'
		GOTO	Proc
Proc02:
		MOVLW	D'2'
		GOTO	Proc
Proc03:
		MOVLW	D'3'
		GOTO	Proc
Proc05:
		MOVLW	D'5'
		GOTO	Proc
Proc30:
		MOVLW	D'30'
		GOTO	Proc
Proc40:
		MOVLW	D'40'
		GOTO	Proc
Proc50:
		MOVLW	D'60'
		GOTO	Proc

;--------------------------------------------------------------------
; delay W*100 ms
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay		; *50ms
		CALL	Delay		; *50ms
		RETURN

;--------------------------------------------------------------------
; 50ms
Proc005:
		MOVLW	0x01
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay		; *50ms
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
	BTFSS	PORTA,_Inversion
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
	BTFSS	PORTA,_Inversion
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
	BTFSS	PORTA,_Inversion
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
	BTFSS	PORTA,_Inversion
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
	BTFSS	PORTA,_Inversion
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
	BTFSS	PORTA,_Inversion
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
; initialize variables
Init:
		RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Delay:
#if CLOCK!=D'4000000'
	ERROR	"Unsupported clock value"
#endif
#if !DEBUG
; Delay nn*50ms
			MOVF	DelayValue,w
			MOVWF	DelayVal
DelayS1:
; Delay500ms
			MOVLW	D'100'
			MOVWF	DelayInt
DelayS2:
			MOVLW	D'100'
			MOVWF	Delay1
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	Delay1,f
			GOTO	Delay100ms01	; 10cmd for one cycle

			DECFSZ	DelayInt,f
			GOTO	DelayS2

			DECFSZ	DelayVal,f
			GOTO	DelayS1
#else
			CLRWDT
#endif
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; init ports
;				CLRF	PORTA		;
;				CLRF	PORTB		;
;				CLRF	RAMportA
;				CLRF	RAMportB
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
				BCF	STATUS,RP0
#if PIC16F819
; Set PORTA to digital operations
				BSF	STATUS,RP0
				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0
				RETURN
;--------------------------------------------------------------------

				END
