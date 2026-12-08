
;			LCD

;	На дисплей выводятся в десятичном виде: две младшие цифры
;	Value1, пробел, три цифры Value2, пробел, три цифры Value3.

;	LCD_Value1
;	LCD_Value2
;	LCD_Value3
;	LCD_tmp

Display
		movf	LCD_Value1, w
		clrf	LCD_tmp
		call	Display_100
		mvi	LCD_tmp,	0x00
		call	OutDigit_
		movf	LCD_Value2, w
		clrf	LCD_tmp
		call	Display_100
		mvi	LCD_tmp,	0x00
		call	OutDigit_
		movf	LCD_Value3, w
		clrf	LCD_tmp
		call	Display_100
		return
Display_100
		incf	LCD_tmp
		addlw	.156		; == -100
		if_carry_then
			goto	Display_100
		decf	LCD_tmp
		addlw	.100
		call	OutDigit

		clrf	LCD_tmp
Display_10
		incf	LCD_tmp
		addlw	.246		; == -10
		if_carry_then
			goto	Display_10
		decf	LCD_tmp
		addlw	.10
		call	OutDigit

		movwf	LCD_tmp
		call	OutDigit
		return

OutDigit
		movf	LCD_tmp, f
		if_zero_then
			goto	OutDigit0
OutDigit_
		swapf	LCD_tmp
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		if_not_carry_then
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		if_not_carry_then
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		if_not_carry_then
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		if_not_carry_then
			call	DownDat
		call	DownClk
		call	DownDat
		return

OutDigit0
		call	RiseDat
		call	RiseClk
		call	DownClk

		call	DownDat
		call	RiseClk
		call	DownClk

		call	RiseDat
		call	RiseClk
		call	DownClk

		call	DownDat
		call	RiseClk
		call	DownClk
		return

RiseDat		bsf	Port_A, LCD_Dat
		return

RiseClk		bsf	Port_A, LCD_Clk
		return

DownDat		bcf	Port_A, LCD_Dat
		return

DownClk		bcf	Port_A, LCD_Clk
		return
