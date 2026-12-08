; Date: 2003-1201
;------- Project 'Customized Voltmeter' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F819	1
#define DEBUG	0


				TITLE	"PROJECT"
				LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _HS_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_ON & _LVP_OFF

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
_TestData1	EQU	D'500'
		MOVLW	HIGH	_TestData1
		MOVWF	Multiplicand+1
		MOVLW	LOW	_TestData1
		MOVWF	Multiplicand+0
;
_TestData2	EQU	D'200'
		MOVLW	HIGH	_TestData2
		MOVWF	Multiplier+1
		MOVLW	LOW	_TestData2
		MOVWF	Multiplier+0

		CALL	Mul16x16
		MOVF	Product+3,f
		BTFSS	STATUS,Z
		GOTO	CriticalError
; Result=Product/1024
		MOVF	Product+2,w
		MOVWF	ResultH
		MOVF	Product+1,w
		MOVWF	ResultL
		BCF	STATUS,C
		RRF	ResultH,f
		RRF	ResultL,f
		BCF	STATUS,C
		RRF	ResultH,f
		RRF	ResultL,f
; 
				CLRWDT
				GOTO	MainCycle
;--------------------------------------------------------------------
CriticalError:
		GOTO	Start
;--------------------------------------------------------------------
; Multiply 16x16=32 (by Myke Predko)
; in: Multiplicand(2 bytes), Multiplier(2 bytes)
; out: Product(4 bytes)
; used memory: Mul_Temp(4 bytes)
Mul16x16:
		clrf	Product+0	;  "Product" will be the
		clrf	Product+1	;   Result of the Operation
		clrf	Product+2
		clrf	Product+3
		movf	Multiplicand,w	;  "Mul_Temp" is a 
		movwf	Mul_Temp	;   32 Bit Value to 
		movf	Multiplicand+1,w	;   allow the Multiplicand
		movwf	Mul_Temp+1	;   to be shifted a full 
		clrf	Mul_Temp+2	;   16 times without bits 
		clrf	Mul_Temp+3	;   being lost

		movlw	D'16'	;  Operating on 16 Bits
		movwf	BitCount
Mul16x16_Loop:                            ;  Loop Here for Each Bit
		rrf	Multiplier+1,f	;  Shift the Multiplier down
		rrf	Multiplier+0,f	;   by one
		btfss	STATUS,C	;  If the bit is set, add 
		goto	Mul16x16_Skip	;   the Multiplicand to the Product
		movf	Mul_Temp,W	;  Add the First (LS) Byte
		addwf	Product,f
		movf	Mul_Temp+1,w	;  Add the Second Byte
		btfsc	STATUS,C	;   Skip If Carry Set
		incfsz	Mul_Temp+1,w
		addwf	Product+1,f
		movf	Mul_Temp+2,w	;  Add the Third and Fourth Bytes
		btfsc	STATUS,C            
		incfsz	Mul_Temp+2,w
		addwf	Product+2,f
		movf	Mul_Temp+3,w       
		btfsc	STATUS,C             
		incfsz	Mul_Temp+3,w
		addwf	Product+3,f
Mul16x16_Skip:
;  Shift up Multiplicand and
		bcf	STATUS,C	;   Loop Around
		rlf	Mul_Temp+0,f
		rlf	Mul_Temp+1,f
		rlf	Mul_Temp+2,f
		rlf	Mul_Temp+3,f
		decfsz	BitCount,f
		goto 	Mul16x16_Loop
		RETURN

;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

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
