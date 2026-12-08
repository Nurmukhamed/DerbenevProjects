;--------------------------------------------------------------------
; mod: SinCounter
SIN_GetCurrentData:
			MOVLW	HIGH	SIN_TABLE
			MOVWF	TBLPTRH
			MOVLW	LOW	SIN_TABLE
			MOVWF	TBLPTRL

			INCF	SinCounter,w
			ANDLW	0x3F		; 00..63 valid range
			MOVWF	SinCounter

;			ADDWF	SinCounter,w
			ADDWF	TBLPTRL,f
			MOVLW	0x00
			ADDWFC	TBLPTRH,f
; 

                        TBLRD   *+
                        MOVF    TABLAT,w
                        RETURN

;--------------------------------------------------------------------
SIN_GetCurrentDataInit:
                        MOVLW   0x00
                        MOVWF   SinCounter
			RETURN

;--------------------------------------------------------------------
SIN_TABLE:
		DB	D'140',D'153'
		DB	D'165',D'177'
		DB	D'188',D'199'
		DB	D'209',D'218'
		DB	D'226',D'234'

		DB	D'240',D'245'
		DB	D'250',D'253'
		DB	D'254',D'255'
		DB	D'254',D'253'
		DB	D'250',D'245'

		DB	D'240',D'234'
		DB	D'226',D'218'
		DB	D'209',D'199'
		DB	D'188',D'177'
		DB	D'165',D'153'

		DB	D'140',D'128'
		DB	D'116',D'103'
		DB	D'91',D'79'
		DB	D'68',D'57'
		DB	D'47',D'38'

		DB	D'30',D'22'
		DB	D'16',D'11'
		DB	D'6',D'3'
		DB	D'2',D'1'
		DB	D'2',D'3'

		DB	D'6',D'11'
		DB	D'16',D'22'
		DB	D'30',D'38'
		DB	D'47',D'57'
		DB	D'68',D'79'

		DB	D'91',D'103'
		DB	D'116',D'128'

