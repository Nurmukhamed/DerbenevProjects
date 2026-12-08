;--------------------------------------------------------------------
; Binary to BCD converter

; in: BinG, BinH, BinL
; out: bcd1, bcd2, bcd3, bcd4 (from High to Low)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, bcd4, temp

BIN2BCD:
                        movlw D'24'
                        movwf temp
                        clrf bcd1
                        clrf bcd2
                        clrf bcd3
                        clrf bcd4
                        GOTO    BIN2BCD_Start

adjdec:
                        movlw 0x33
                        addwf bcd1,f
                        addwf bcd2,f
                        addwf bcd3,f
                        addwf bcd4,f

                        movlw 0x03
                        btfss bcd1,3
                        subwf bcd1,f
                        btfss bcd2,3
                        subwf bcd2,f
                        btfss bcd3,3
                        subwf bcd3,f
                        btfss bcd4,3
                        subwf bcd4,f

                        movlw 0x30
                        btfss bcd1,7
                        subwf bcd1,f
                        btfss bcd2,7
                        subwf bcd2,f
                        btfss bcd3,7
                        subwf bcd3,f
                        btfss bcd4,7
                        subwf bcd4,f

BIN2BCD_Start:
                        rlf BinL,f
                        rlf BinH,f
                        rlf BinG,f
                        rlf bcd4,f
                        rlf bcd3,f
                        rlf bcd2,f
                        rlf bcd1,f
                        decfsz temp,f
                        goto adjdec

; we have BCD result in bcd1,bcd2,bcd3,bcd4
                        RETURN
#if 0
                        MOVF    bcd1,f
                        BTFSS   STATUS,Z
                        GOTO    DisplayTT_03
                        MOVF    bcd2,f
                        BTFSS   STATUS,Z
                        GOTO    DisplayTT_02
                        MOVF    bcd3,f
                        BTFSS   STATUS,Z
                        GOTO    DisplayTT_01
                        GOTO    DisplayTT_00
DisplayTT_03:
                        MOVF    bcd1,w
                        CALL    DisplayHexValue
DisplayTT_02:
                        MOVF    bcd2,w
                        CALL    DisplayHexValue
DisplayTT_01:
                        MOVF    bcd3,w
                        CALL    DisplayHexValue
DisplayTT_00:
                        MOVF    bcd4,w
                        GOTO    DisplayHexValue
#endif
