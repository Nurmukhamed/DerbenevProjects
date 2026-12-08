;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

