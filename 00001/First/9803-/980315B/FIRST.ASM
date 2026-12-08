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

;Bank select bits of STATUS register
PR0		EQU	5h
PR1		EQU	6h

		ORG	0
START:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,PR1		;Clear bit 6 of STATUS Register
		BCF	STATUS,PR0		;Clear bit 5 of STATUS Register


;Set Bank 1 (80h -ffh)
		BSF	STATUS,PR0		;Set bit 5 of STATUS Register
		CLRF	TRISA		;Program all bits of Port_A to output	
		CLRF	TRISB
;Go back to Bank 0
		BCF	STATUS,PR0		;Clear bit 5 of STATUS Register

		CLRF	CounterA
		CLRF	Port_B


Begin:	
		INCF	CounterA,1	;CounterA:=CounterA+1
		MOVF	CounterA,0	;Move CounterA to W
		MOVWF	Port_A		;from W to PortA

		INCF	Port_B,1	;Increment of Port_B
		GOTO	Begin

		END

