; Date: 25-May-2000 Rev. A
;
;------------------- Project 'Leasure' ---------------

; Status: 
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

; PIC 16C54 (final version) or 16F84 (test version)

#define PIC16F84	FALSE
#define DEBUG	TRUE


		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54B
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _XT_OSC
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
		CLRF	RAMportA
#if PIC16F84
		RETURN
#else
		RETLW	0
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

		CALL	SetInitialValue01
		CALL	SetDelayValue01
		CALL	SetTimeout01
		CALL	Process

		GOTO	Begin0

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
SetDelayValue01:
		MOVLW	.20
		MOVWF	DelayValue
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
SetCountValue01:
		MOVLW	.20
		MOVWF	DelayValue
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
Delay:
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

#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
Process:
; update ports
		MOVF	WrkA,w
		MOVWF	PORTA
		MOVF	WrkB,w
		MOVWF	PORTB
#if 0
; shift (rotate) data right
		RLF	WrkB,f
		RLF	WrkA,f
		BCF	WrkB,0
		BTFSC	WrkA,2	; for 10 bits total
		BSF	WrkB,0
		MOVLW	0x03	; for 10 bits total
		ANDWF	WrkA,f
#else
; shift (rotate) data left
		RRF	WrkA,f
		RRF	WrkB,f
		BCF	WrkA,1
		BTFSC	STATUS,C
		BSF	WrkA,1
		MOVLW	0x03
		ANDWF	WrkA,f
#endif

#if !DEBUG
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	ProcessRet
		CALL	Delay
#endif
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

