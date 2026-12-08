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
; in: FreqNumber: 0..d'170'
GetFreqTmrValue:
			CALL	FreqNumberRangeCheck

			MOVLW	HIGH	FREQ_TABLE
			MOVWF	TBLPTRH
			MOVLW	LOW	FREQ_TABLE
			MOVWF	TBLPTRL
; *2
			MOVF	FreqNumber,w
			ADDWF	TBLPTRL,f
			MOVLW	0x00
			ADDWFC	TBLPTRH,f

			MOVF	FreqNumber,w
			ADDWF	TBLPTRL,f
			MOVLW	0x00
			ADDWFC	TBLPTRH,f
; 

                        TBLRD   *+
                        MOVF    TABLAT,w
                        TBLRD   *+

		BCF	INTCON,GIE
			MOVWF	FreqTmrValueL
                        MOVF    TABLAT,w
			MOVWF	FreqTmrValueH
		BSF	INTCON,GIE

                        RETURN

;--------------------------------------------------------------------
SIN_GetCurrentDataInit:
                        MOVLW   D'48'	; nearest to zero level value to prevent click sound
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

;--------------------------------------------------------------------
#define ADJ	D'20'
;--------------------------------------------------------------------
FREQ_TABLE:
		DW	0xFFFF-D'2215'+ADJ		; 13.0
		DW	0xFFFF-D'2198'+ADJ		; 13.1
		DW	0xFFFF-D'2181'+ADJ		; 13.2
		DW	0xFFFF-D'2165'+ADJ		; 13.3
		DW	0xFFFF-D'2149'+ADJ		; 13.4
		DW	0xFFFF-D'2133'+ADJ		; 13.5
		DW	0xFFFF-D'2117'+ADJ		; 13.6
		DW	0xFFFF-D'2102'+ADJ		; 13.7
		DW	0xFFFF-D'2086'+ADJ		; 13.8
		DW	0xFFFF-D'2071'+ADJ		; 13.9

		DW	0xFFFF-D'2057'+ADJ		; 14.0
		DW	0xFFFF-D'2042'+ADJ		; 14.1
		DW	0xFFFF-D'2028'+ADJ		; 14.2
		DW	0xFFFF-D'2013'+ADJ		; 14.3
		DW	0xFFFF-D'2000'+ADJ		; 14.4
		DW	0xFFFF-D'1986'+ADJ		; 14.5
		DW	0xFFFF-D'1972'+ADJ		; 14.6
		DW	0xFFFF-D'1959'+ADJ		; 14.7
		DW	0xFFFF-D'1945'+ADJ		; 14.8
		DW	0xFFFF-D'1932'+ADJ		; 14.9

		DW	0xFFFF-D'1920'+ADJ		; 15.0
		DW	0xFFFF-D'1907'+ADJ		; 15.1
		DW	0xFFFF-D'1894'+ADJ		; 15.2
		DW	0xFFFF-D'1882'+ADJ		; 15.3
		DW	0xFFFF-D'1870'+ADJ		; 15.4
		DW	0xFFFF-D'1858'+ADJ		; 15.5
		DW	0xFFFF-D'1846'+ADJ		; 15.6
		DW	0xFFFF-D'1834'+ADJ		; 15.7
		DW	0xFFFF-D'1822'+ADJ		; 15.8
		DW	0xFFFF-D'1811'+ADJ		; 15.9

		DW	0xFFFF-D'1800'+ADJ		; 16.0
		DW	0xFFFF-D'1788'+ADJ		; 16.1
		DW	0xFFFF-D'1777'+ADJ		; 16.2
		DW	0xFFFF-D'1766'+ADJ		; 16.3
		DW	0xFFFF-D'1756'+ADJ		; 16.4
		DW	0xFFFF-D'1745'+ADJ		; 16.5
		DW	0xFFFF-D'1734'+ADJ		; 16.6
		DW	0xFFFF-D'1724'+ADJ		; 16.7
		DW	0xFFFF-D'1714'+ADJ		; 16.8
		DW	0xFFFF-D'1704'+ADJ		; 16.9

		DW	0xFFFF-D'1694'+ADJ		; 17.0
		DW	0xFFFF-D'1684'+ADJ		; 17.1
		DW	0xFFFF-D'1674'+ADJ		; 17.2
		DW	0xFFFF-D'1664'+ADJ		; 17.3
		DW	0xFFFF-D'1655'+ADJ		; 17.4
		DW	0xFFFF-D'1645'+ADJ		; 17.5
		DW	0xFFFF-D'1636'+ADJ		; 17.6
		DW	0xFFFF-D'1627'+ADJ		; 17.7
		DW	0xFFFF-D'1617'+ADJ		; 17.8
		DW	0xFFFF-D'1608'+ADJ		; 17.9

		DW	0xFFFF-D'1600'+ADJ		; 18.0
		DW	0xFFFF-D'1591'+ADJ		; 18.1
		DW	0xFFFF-D'1582'+ADJ		; 18.2
		DW	0xFFFF-D'1573'+ADJ		; 18.3
		DW	0xFFFF-D'1565'+ADJ		; 18.4
		DW	0xFFFF-D'1556'+ADJ		; 18.5
		DW	0xFFFF-D'1548'+ADJ		; 18.6
		DW	0xFFFF-D'1540'+ADJ		; 18.7
		DW	0xFFFF-D'1531'+ADJ		; 18.8
		DW	0xFFFF-D'1523'+ADJ		; 18.9

		DW	0xFFFF-D'1515'+ADJ		; 19.0
		DW	0xFFFF-D'1507'+ADJ		; 19.1
		DW	0xFFFF-D'1500'+ADJ		; 19.2
		DW	0xFFFF-D'1492'+ADJ		; 19.3
		DW	0xFFFF-D'1484'+ADJ		; 19.4
		DW	0xFFFF-D'1476'+ADJ		; 19.5
		DW	0xFFFF-D'1469'+ADJ		; 19.6
		DW	0xFFFF-D'1461'+ADJ		; 19.7
		DW	0xFFFF-D'1454'+ADJ		; 19.8
		DW	0xFFFF-D'1447'+ADJ		; 19.9

		DW	0xFFFF-D'1440'+ADJ		; 20.0
		DW	0xFFFF-D'1432'+ADJ		; 20.1
		DW	0xFFFF-D'1425'+ADJ		; 20.2
		DW	0xFFFF-D'1418'+ADJ		; 20.3
		DW	0xFFFF-D'1411'+ADJ		; 20.4
		DW	0xFFFF-D'1404'+ADJ		; 20.5
		DW	0xFFFF-D'1398'+ADJ		; 20.6
		DW	0xFFFF-D'1391'+ADJ		; 20.7
		DW	0xFFFF-D'1384'+ADJ		; 20.8
		DW	0xFFFF-D'1377'+ADJ		; 20.9

		DW	0xFFFF-D'1371'+ADJ		; 21.0
		DW	0xFFFF-D'1364'+ADJ		; 21.1
		DW	0xFFFF-D'1358'+ADJ		; 21.2
		DW	0xFFFF-D'1352'+ADJ		; 21.3
		DW	0xFFFF-D'1345'+ADJ		; 21.4
		DW	0xFFFF-D'1339'+ADJ		; 21.5
		DW	0xFFFF-D'1333'+ADJ		; 21.6
		DW	0xFFFF-D'1327'+ADJ		; 21.7
		DW	0xFFFF-D'1321'+ADJ		; 21.8
		DW	0xFFFF-D'1315'+ADJ		; 21.9

		DW	0xFFFF-D'1309'+ADJ		; 22.0
		DW	0xFFFF-D'1303'+ADJ		; 22.1
		DW	0xFFFF-D'1297'+ADJ		; 22.2
		DW	0xFFFF-D'1291'+ADJ		; 22.3
		DW	0xFFFF-D'1285'+ADJ		; 22.4
		DW	0xFFFF-D'1280'+ADJ		; 22.5
		DW	0xFFFF-D'1274'+ADJ		; 22.6
		DW	0xFFFF-D'1268'+ADJ		; 22.7
		DW	0xFFFF-D'1263'+ADJ		; 22.8
		DW	0xFFFF-D'1257'+ADJ		; 22.9

		DW	0xFFFF-D'1252'+ADJ		; 23.0
		DW	0xFFFF-D'1246'+ADJ		; 23.1
		DW	0xFFFF-D'1241'+ADJ		; 23.2
		DW	0xFFFF-D'1236'+ADJ		; 23.3
		DW	0xFFFF-D'1230'+ADJ		; 23.4
		DW	0xFFFF-D'1225'+ADJ		; 23.5
		DW	0xFFFF-D'1220'+ADJ		; 23.6
		DW	0xFFFF-D'1215'+ADJ		; 23.7
		DW	0xFFFF-D'1210'+ADJ		; 23.8
		DW	0xFFFF-D'1205'+ADJ		; 23.9

		DW	0xFFFF-D'1199'+ADJ		; 24.0
		DW	0xFFFF-D'1195'+ADJ		; 24.1
		DW	0xFFFF-D'1190'+ADJ		; 24.2
		DW	0xFFFF-D'1185'+ADJ		; 24.3
		DW	0xFFFF-D'1180'+ADJ		; 24.4
		DW	0xFFFF-D'1175'+ADJ		; 24.5
		DW	0xFFFF-D'1170'+ADJ		; 24.6
		DW	0xFFFF-D'1165'+ADJ		; 24.7
		DW	0xFFFF-D'1161'+ADJ		; 24.8
		DW	0xFFFF-D'1156'+ADJ		; 24.9

		DW	0xFFFF-D'1151'+ADJ		; 25.0
		DW	0xFFFF-D'1147'+ADJ		; 25.1
		DW	0xFFFF-D'1142'+ADJ		; 25.2
		DW	0xFFFF-D'1138'+ADJ		; 25.3
		DW	0xFFFF-D'1133'+ADJ		; 25.4
		DW	0xFFFF-D'1129'+ADJ		; 25.5
		DW	0xFFFF-D'1124'+ADJ		; 25.6
		DW	0xFFFF-D'1120'+ADJ		; 25.7
		DW	0xFFFF-D'1116'+ADJ		; 25.8
		DW	0xFFFF-D'1111'+ADJ		; 25.9

		DW	0xFFFF-D'1107'+ADJ		; 26.0
		DW	0xFFFF-D'1103'+ADJ		; 26.1
		DW	0xFFFF-D'1099'+ADJ		; 26.2
		DW	0xFFFF-D'1095'+ADJ		; 26.3
		DW	0xFFFF-D'1090'+ADJ		; 26.4
		DW	0xFFFF-D'1086'+ADJ		; 26.5
		DW	0xFFFF-D'1082'+ADJ		; 26.6
		DW	0xFFFF-D'1078'+ADJ		; 26.7
		DW	0xFFFF-D'1074'+ADJ		; 26.8
		DW	0xFFFF-D'1070'+ADJ		; 26.9

		DW	0xFFFF-D'1066'+ADJ		; 27.0
		DW	0xFFFF-D'1062'+ADJ		; 27.1
		DW	0xFFFF-D'1058'+ADJ		; 27.2
		DW	0xFFFF-D'1054'+ADJ		; 27.3
		DW	0xFFFF-D'1051'+ADJ		; 27.4
		DW	0xFFFF-D'1047'+ADJ		; 27.5
		DW	0xFFFF-D'1043'+ADJ		; 27.6
		DW	0xFFFF-D'1039'+ADJ		; 27.7
		DW	0xFFFF-D'1035'+ADJ		; 27.8
		DW	0xFFFF-D'1032'+ADJ		; 27.9

		DW	0xFFFF-D'1028'+ADJ		; 28.0
		DW	0xFFFF-D'1024'+ADJ		; 28.1
		DW	0xFFFF-D'1021'+ADJ		; 28.2
		DW	0xFFFF-D'1017'+ADJ		; 28.3
		DW	0xFFFF-D'1014'+ADJ		; 28.4
		DW	0xFFFF-D'1010'+ADJ		; 28.5
		DW	0xFFFF-D'1006'+ADJ		; 28.6
		DW	0xFFFF-D'1003'+ADJ		; 28.7
		DW	0xFFFF-D'0999'+ADJ		; 28.8
		DW	0xFFFF-D'0996'+ADJ		; 28.9

		DW	0xFFFF-D'0993'+ADJ		; 29.0
		DW	0xFFFF-D'0989'+ADJ		; 29.1
		DW	0xFFFF-D'0986'+ADJ		; 29.2
		DW	0xFFFF-D'0982'+ADJ		; 29.3
		DW	0xFFFF-D'0979'+ADJ		; 29.4
		DW	0xFFFF-D'0976'+ADJ		; 29.5
		DW	0xFFFF-D'0972'+ADJ		; 29.6
		DW	0xFFFF-D'0969'+ADJ		; 29.7
		DW	0xFFFF-D'0966'+ADJ		; 29.8
		DW	0xFFFF-D'0963'+ADJ		; 29.9

		DW	0xFFFF-D'0959'+ADJ		; 30.0
