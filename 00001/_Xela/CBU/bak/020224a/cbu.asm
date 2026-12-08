; Date: 24-Feb-2002 Rev. A
; <CBU Project>
; Status: 

; Schematics: n/a

; F=4MHz 
; 1 command=1 mks
#define CLOCK D'4000000'
#define DEBUG	0

			TITLE	"Project"
			LIST P=16F873
#include <p16F873.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _XT_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_ON & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

			ORG	0x0004
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
;			CALL	Init
; StartupLED_Flash
aaa:
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
	goto	aaa

;			CALL	CheckTerminalActivity
;			BTFSC	STATUS,Z
;			CALL	TerminalMenu	; data on PC serial port detected

			CALL	RedLEDon
;--------------------------------------------------------------------
; set initial state
;			CALL	SetInitState
;--------------------------------------------------------------------
Begin:
			CLRWDT
			CALL	Branch
			GOTO	Begin

;-------------- Branch - go to specified state ---------------------
Branch:
			MOVLW	_MaxNumberOfStates+1	;number of states
			SUBWF	State,w			;W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

	 		MOVLW	LOW Branch_Table1	;
			ADDWF	Offset,1		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
BranchError:
			MOVLW	0xE1		; 'E1' error code
			GOTO	CriticalError
Branch_Table1:

_Effect01		EQU	D'0'
			GOTO	Effect01_State
_Effect02		EQU	D'1'
			GOTO	Effect02_State
_Effect03		EQU	D'2'
			GOTO	Effect03_State
_ErrorState		EQU	D'3'
			GOTO	ErrorState
_MaxNumberOfStates	EQU	.4

; Set the state specified in W register
SetState:
			MOVWF	State
			RETURN
;--------------------------------------------------------------------
Effect01_State:
Effect02_State:
Effect03_State:
			RETURN
ErrorState:
			GOTO	CriticalError

;------------------ Initialization on power-on ----------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
;			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
;			MOVWF	CMCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		;Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for PORTB
			BCF	STATUS,RP0

			BCF	PIR1,EEIF
; initialize variables
			RETURN

;--------------------------------------------------------------------
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			MOVF	EE_Data,w
			BSF	STATUS,RP0
			MOVWF	EEDATA
			BCF	STATUS,RP0
; write procedure
			BSF	STATUS,RP0
			BSF	EECON1,WREN
;			BCF	INTCON,GIE
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
			BCF	STATUS,RP0	; set bank 0

;			BSF	INTCON,GIE
; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSS	PIR1,EEIF
			GOTO	EE_WriteW
; clear flag
			BCF	PIR1,EEIF
			RETURN

;--------------------------------------------------------------------
EE_Read:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			BSF	STATUS,RP0
			BSF	EECON1,RD
			NOP
			MOVF	EEDATA,w
			BCF	STATUS,RP0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
CriticalError:
			GOTO	CriticalError

;--------------------------------------------------------------------
_Delay500ms		EQU	D'10000'	; in 50-mks intervals
Delay500ms:
			MOVLW	HIGH	_Delay500ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay500ms
			MOVWF	DelayCounterL
Delay500ms01:
			CALL	Delay37mks
			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms03
			GOTO	Delay500msRet
Delay500ms02:
			GOTO	$+1
			GOTO	$+1
			NOP
Delay500ms03:
			GOTO	Delay500ms01
Delay500msRet:
			RETURN

;--------------------------------------------------------------------
; 50 cycles (including CALL)
Delay50mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			NOP
Delay37mks:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------


			END

