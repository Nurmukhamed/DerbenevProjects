	TITLE	"Phone pulses number analyzer"
	LIST 	P=16F84
;
STATUS		EQU	03h
Port_A		EQU	05h
Port_B		EQU	06h
TRISA		EQU	85h
TRISB		EQU	86h
;Indirect data memory address pointer 0
FSR		EQU	04h
;Definitions of variables
CounterA	EQU	0Ch
CounterB	EQU	0Dh

		ORG	0
START:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,6		;Clear bit 6 of STATUS Register
		BCF	STATUS,5		;Clear bit 5 of STATUS Register

		CLRF	CounterA
		CLRF	CounterB

		CLRW
;Set Bank 1 (80h -ffh)
		BSF	STATUS,5		;Set bit 5 of STATUS Register
		MOVWF	TRISA		;Program all bits of Port_A to output	
		MOVWF	TRISB
;Go back to Bank 0
		BCF	STATUS,5		;Clear bit 5 of STATUS Register

Begin:	
		INCF	CounterA,1	;CounterA:=CounterA+1
		MOVF	CounterA,0	;Move CounterA to W
		MOVWF	Port_A		;from W to PortA
		INCF	CounterB,1	;CounterB:=CounterB+1
		GOTO	Begin

	END

