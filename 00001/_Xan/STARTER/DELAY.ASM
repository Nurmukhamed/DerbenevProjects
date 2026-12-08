
; --------------------------------- Delay ------------------------------------

;	DelayCnt -- внутренняя динамическая байтовая переменная
;	Параметр передаётся в регистре W
;	Пример:
;		movlw	0x55
;		call	Delay
;
;	Если параметр = 0, то задержка 24 мкс
;	Если параметр = 1, то задержка 40 мкс
;	Если параметр = 2, то задержка 56 мкс
;	Если параметр = 255, то задержка 4088 мкс
;
;	Возвращает значение счётчика (Tmr0) в Low_Byte & High_Byte.

Delay
		movwf	DelayCnt
		incf	DelayCnt
		clrf	High_Byte
		clrf	Tmr0
Delay_Loop
		nop
		nop
		nop
		movf	Tmr0, W
		movwf	Low_Byte
		btfsc	Low_Byte, MSB
			goto	Delay_1		; if D7=1 goto
		btfss	High_Byte, MSB
			goto	Delay_2		; if D7=0 & H7=0 goto
		bcf	High_Byte, MSB		; if D7=0 & H7=1 then H7=0
		incf	High_Byte
		goto	Delay_3
Delay_1
		bsf	High_Byte, MSB		; if D7=1 then H7=1
		nop
Delay_2
		nop
		nop
		nop
Delay_3
		decfsz	DelayCnt
			goto	Delay_Loop
		bcf	High_Byte, MSB
		return

